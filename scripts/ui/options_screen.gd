class_name OptionsScreen
extends CanvasLayer
## Options: volumes, full screen (computer versions), language, graphics quality, damage
## numbers, reduced shake and the FPS counter, and the credit of the instruments of the music. Everything changes at once and is kept
## (Settings → SaveSystem). Opened from the title and from the pause menu. One row per
## option: up and down choose the row, left and right (or the button) change it.

signal closed()

const ROW_SIZE: Vector2 = Vector2(1160.0, 66.0)
const CONTROL_SIZE: Vector2 = Vector2(480.0, 62.0)
const VOLUME_STEP: float = 5.0

var _rows: VBoxContainer
var _back: Button
var _sliders: Dictionary[StringName, HSlider] = {}
var _percents: Dictionary[StringName, Label] = {}
var _toggles: Dictionary[StringName, Button] = {}
var _languages: Dictionary[String, Button] = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 65
	_build()
	refresh()
	visible = false


func open_screen() -> void:
	refresh()
	visible = true
	UiStyle.focus(_sliders[&"master"])


func close_screen() -> void:
	if visible:
		visible = false
		closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel")):
		get_viewport().set_input_as_handled()
		AudioManager.play_sfx(&"ui_back")
		close_screen()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _back != null:
		refresh()


## Shows what Settings says.
func refresh() -> void:
	var volumes: Dictionary[StringName, float] = {
		&"master": Settings.master_volume, &"music": Settings.music_volume, &"sfx": Settings.sfx_volume}
	for id: StringName in volumes:
		_sliders[id].set_value_no_signal(volumes[id] * 100.0)
		_percents[id].text = "%d%%" % roundi(volumes[id] * 100.0)
	_show_toggle(&"fullscreen", Settings.fullscreen)
	_show_toggle(&"damage_numbers", Settings.show_damage_numbers)
	_show_toggle(&"reduced_shake", Settings.reduced_shake)
	_show_toggle(&"show_fps", Settings.show_fps)
	_toggles[&"quality"].text = tr(&"OPTION_LOW") if Settings.is_low_quality() else tr(&"OPTION_HIGH")
	for code: String in _languages:
		var chosen: bool = code == Settings.locale
		_languages[code].text = ("\u2022 %s \u2022" if chosen else "%s") % tr(StringName("LANGUAGE_%s" % code.to_upper()))
		_languages[code].modulate = Color.WHITE if chosen else Color(1.0, 1.0, 1.0, 0.72)


func _show_toggle(id: StringName, on: bool) -> void:
	_toggles[id].text = tr(&"OPTION_ON") if on else tr(&"OPTION_OFF")


func set_volume(id: StringName, percent: float) -> void:
	match id:
		&"master":
			Settings.set_master_volume(percent / 100.0)
		&"music":
			Settings.set_music_volume(percent / 100.0)
		&"sfx":
			Settings.set_sfx_volume(percent / 100.0)
	refresh()
	if id != &"music":
		AudioManager.play_sfx(&"conversion")


func press_toggle(id: StringName) -> void:
	match id:
		&"fullscreen":
			Settings.set_fullscreen(not Settings.fullscreen)
		&"damage_numbers":
			Settings.set_damage_numbers(not Settings.show_damage_numbers)
		&"reduced_shake":
			Settings.set_reduced_shake(not Settings.reduced_shake)
		&"show_fps":
			Settings.set_show_fps(not Settings.show_fps)
		&"quality":
			Settings.set_quality(Settings.Quality.HIGH if Settings.is_low_quality() else Settings.Quality.LOW)
	refresh()


func press_language(code: String) -> void:
	Settings.set_language(code)
	refresh()


func toggle_text(id: StringName) -> String:
	return _toggles[id].text


func has_row(id: StringName) -> bool:
	return _toggles[id].get_parent().visible


func _build() -> void:
	var back: ColorRect = UiStyle.dim()
	back.color = Color(UiStyle.NIGHT, 0.97)
	add_child(back)
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "Felt"
	panel.add_theme_stylebox_override(&"panel", Fabric.panel(UiStyle.GOLD, Fabric.FELT, 0.0, 36.0))
	add_child(UiStyle.fit(panel, 14.0))
	var box: VBoxContainer = UiStyle.column(16)
	panel.add_child(box)
	box.add_child(UiStyle.heading_key(&"OPTIONS_TITLE", 72))
	_rows = UiStyle.column(8)
	box.add_child(_rows)
	_add_volume(&"master", &"OPTION_MASTER")
	_add_volume(&"music", &"OPTION_MUSIC")
	_add_volume(&"sfx", &"OPTION_SFX")
	_add_languages()
	_add_toggle(&"fullscreen", &"OPTION_FULLSCREEN")
	_toggles[&"fullscreen"].get_parent().visible = Settings.can_change_window()
	_add_toggle(&"quality", &"OPTION_QUALITY")
	_add_toggle(&"damage_numbers", &"OPTION_DAMAGE_NUMBERS")
	_add_toggle(&"reduced_shake", &"OPTION_REDUCED_SHAKE")
	_add_toggle(&"show_fps", &"OPTION_FPS")
	_back = Fabric.sewing_button(UiStyle.button_key(&"LEGENDS_BACK", 36, Vector2(360.0, 76.0), &"ui_back"))
	_back.name = "Back"
	_back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_back.pressed.connect(close_screen)
	var foot: HBoxContainer = UiStyle.row(24)
	box.add_child(foot)
	foot.add_child(_back)
	# The licence of the instruments of the music asks for this credit: it must stay in sight.
	var credit: VBoxContainer = UiStyle.column(0)
	credit.name = "Credit"
	credit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(credit)
	for key: StringName in [&"CREDIT_INSTRUMENTS", &"CREDIT_INSTRUMENTS_LINK"] as Array[StringName]:
		var line: Label = UiStyle.label_key(key, 34, UiStyle.BONE)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		credit.add_child(line)


func _add_row(key: StringName) -> HBoxContainer:
	var row: HBoxContainer = UiStyle.row(24)
	row.custom_minimum_size = ROW_SIZE
	var name_label: Label = UiStyle.label_key(key, 34, Fabric.CREAM)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)
	_rows.add_child(row)
	return row


func _add_volume(id: StringName, key: StringName) -> void:
	var row: HBoxContainer = _add_row(key)
	var slider: HSlider = HSlider.new()
	slider.name = String(id).capitalize()
	slider.min_value = 0.0
	slider.max_value = 100.0
	slider.step = VOLUME_STEP
	slider.custom_minimum_size = Vector2(CONTROL_SIZE.x - 124.0, 54.0)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	Fabric.tape_slider(slider)
	UiStyle.follow_focus(slider)
	slider.value_changed.connect(func(percent: float) -> void: set_volume(id, percent))
	row.add_child(slider)
	var percent_label: Label = UiStyle.label("", 32, UiStyle.GOLD)
	percent_label.custom_minimum_size = Vector2(100.0, 0.0)
	percent_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(percent_label)
	_sliders[id] = slider
	_percents[id] = percent_label


func _add_toggle(id: StringName, key: StringName) -> void:
	var button: Button = Fabric.sewing_button(UiStyle.button("", 32, CONTROL_SIZE))
	button.name = String(id).to_pascal_case()
	button.pressed.connect(press_toggle.bind(id))
	_add_row(key).add_child(button)
	_toggles[id] = button


func _add_languages() -> void:
	var row: HBoxContainer = _add_row(&"OPTION_LANGUAGE")
	var pair: HBoxContainer = UiStyle.row(12)
	row.add_child(pair)
	for code: String in Settings.LOCALES:
		var button: Button = Fabric.sewing_button(UiStyle.button("", 28, Vector2((CONTROL_SIZE.x - 12.0) * 0.5, CONTROL_SIZE.y)), 22.0)
		button.name = "Language_%s" % code
		button.pressed.connect(press_language.bind(code))
		pair.add_child(button)
		_languages[code] = button
