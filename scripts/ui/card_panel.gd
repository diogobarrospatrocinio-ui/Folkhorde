class_name CardPanel
extends Control
## The Card da Partida on the result screen: both formats side by side and the buttons that
## save them. On a computer the pictures go to user://cards/ (the path is shown and a button
## opens the folder); in the browser they are downloaded.

signal closed()

const FOLDER: String = "user://cards"
const PREVIEW_HEIGHT: float = 560.0
const BACKGROUND: Color = UiStyle.NIGHT
const GOOD: Color = UiStyle.MOSS
const BAD: Color = UiStyle.RED

## Where the pictures are saved (the tests use another folder).
var folder: String = FOLDER
var cards: Array[RunCard] = []

var _status: Label
var _save_buttons: Array[Button] = []
var _back: Button
var _open_folder: Button


## [param summary]: see RunCard.create. [param portrait]: the MVP, or null.
func open(summary: Dictionary, preview: ReplayPreview, portrait: UnitPortrait) -> void:
	if cards.is_empty():
		_build(summary, preview, portrait)
	if preview != null:
		preview.hold_peak(true)
	visible = true
	_save_buttons[0].grab_focus()
	await _draw_cards()


func close() -> void:
	visible = false
	closed.emit()


func status_text() -> String:
	return _status.text


## "meia-noite-MEIA-4821-16x9.png"
static func file_name(summary: Dictionary, card: RunCard) -> String:
	var code: String = summary.get("code", "") as String
	return "%s-%s-%s.png" % [game_slug(), code if code != "" else "seed-%d" % int(summary.get("seed", 0)), card.suffix()]


## The name of the game in a file name (letters and digits only).
static func game_slug() -> String:
	var out: String = ""
	for letter: String in String(TranslationServer.translate(&"GAME_TITLE")).to_lower():
		if (letter >= "a" and letter <= "z") or (letter >= "0" and letter <= "9"):
			out += letter
		elif letter != "'" and out != "" and not out.ends_with("-"):
			out += "-"
	return out.trim_suffix("-")


## Saves or downloads one card. Returns false if there is no picture (headless) or no place.
func save_card(index: int) -> bool:
	var card: RunCard = cards[index]
	var image: Image = card.get_texture().get_image()
	if image == null or image.is_empty():
		_say(tr(&"CARD_SAVE_FAILED"), BAD)
		return false
	var file: String = file_name(card.info, card)
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(image.save_png_to_buffer(), file, "image/png")
		_say(tr(&"CARD_DOWNLOADED") % file, GOOD)
		return true
	var made: Error = DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var path: String = "%s/%s" % [folder, file]
	if made != OK or image.save_png(path) != OK:
		_say(tr(&"CARD_SAVE_FAILED"), BAD)
		return false
	_say(tr(&"CARD_SAVED") % ProjectSettings.globalize_path(path), GOOD)
	print("[card] saved %s" % ProjectSettings.globalize_path(path))
	return true


func open_folder() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	OS.shell_open(ProjectSettings.globalize_path(folder))


## Renders both cards once. The portrait was drawn a frame before, with the panel.
func _draw_cards() -> void:
	for frame: int in 2:
		await get_tree().process_frame
	for card: RunCard in cards:
		card.render_target_update_mode = SubViewport.UPDATE_ONCE


func _say(text: String, color: Color) -> void:
	_status.text = text
	_status.add_theme_color_override(&"font_color", color)


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")):
		get_viewport().set_input_as_handled()
		AudioManager.play_sfx(&"ui_back")
		close()


func _build(summary: Dictionary, preview: ReplayPreview, portrait: UnitPortrait) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim: ColorRect = UiStyle.dim()
	dim.color = BACKGROUND
	add_child(dim)
	if portrait != null:
		add_child(portrait)
	var box: VBoxContainer = UiStyle.column(18)
	add_child(UiStyle.fit(box))
	box.add_child(UiStyle.heading_key(&"CARD_TITLE", 76))
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 56)
	box.add_child(row)
	for format: RunCard.Format in [RunCard.Format.WIDE, RunCard.Format.TALL]:
		var card: RunCard = RunCard.create(format, summary, preview.stage if preview != null else null, portrait.get_texture() if portrait != null else null)
		add_child(card)
		cards.append(card)
		var column: VBoxContainer = VBoxContainer.new()
		column.add_theme_constant_override(&"separation", 14)
		row.add_child(column)
		var picture: TextureRect = TextureRect.new()
		picture.texture = card.get_texture()
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(PREVIEW_HEIGHT * float(card.size.x) / float(card.size.y), PREVIEW_HEIGHT)
		column.add_child(picture)
		var save: Button = UiStyle.button(tr(&"CARD_SAVE") % ("16:9" if format == RunCard.Format.WIDE else "9:16"), 28, Vector2(300.0, 66.0))
		save.name = "Save%s" % card.suffix()
		save.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		save.pressed.connect(save_card.bind(cards.size() - 1))
		column.add_child(save)
		_save_buttons.append(save)
	_status = UiStyle.label(tr(&"CARD_HINT_WEB") if OS.has_feature("web") else tr(&"CARD_HINT"), 24, UiStyle.MUTED)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size = Vector2(1300.0, 0.0)
	box.add_child(_status)
	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override(&"separation", 20)
	box.add_child(buttons)
	_open_folder = UiStyle.button_key(&"CARD_OPEN_FOLDER", 26, Vector2(300.0, 62.0))
	_open_folder.name = "OpenFolder"
	_open_folder.visible = not OS.has_feature("web")
	_open_folder.pressed.connect(open_folder)
	buttons.add_child(_open_folder)
	_back = UiStyle.button_key(&"LEGENDS_BACK", 26, Vector2(300.0, 62.0), &"ui_back")
	_back.name = "Back"
	_back.pressed.connect(close)
	buttons.add_child(_back)
	_link_focus()


## Controller and keyboard: the two "Salvar" buttons side by side, the others below them.
func _link_focus() -> void:
	var below: Button = _open_folder if _open_folder.visible else _back
	_save_buttons[0].focus_neighbor_right = _save_buttons[0].get_path_to(_save_buttons[1])
	_save_buttons[1].focus_neighbor_left = _save_buttons[1].get_path_to(_save_buttons[0])
	_save_buttons[0].focus_neighbor_bottom = _save_buttons[0].get_path_to(below)
	_save_buttons[1].focus_neighbor_bottom = _save_buttons[1].get_path_to(_back)
	below.focus_neighbor_top = below.get_path_to(_save_buttons[0])
	_back.focus_neighbor_top = _back.get_path_to(_save_buttons[1])
