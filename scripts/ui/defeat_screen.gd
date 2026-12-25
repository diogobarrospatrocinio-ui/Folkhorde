class_name DefeatScreen
extends CanvasLayer
## End screen: defeat, or the victory over the Cuca ("Amanhecer"). Run summary, the replay of
## the best moment in slow motion, the Card da Partida and "Jogar de novo". Works while the
## game is paused and with a controller (the button takes focus). While it is open, the game
## behind it is a still picture: only the small replay is drawn in 3D.

signal retry_requested()
signal legends_requested()
signal menu_requested()

const DEFEAT_DIM: Color = Color(0.03, 0.01, 0.06, 0.8)
const VICTORY_DIM: Color = Color(0.2, 0.08, 0.05, 0.66)
## The numbers stand on an almost solid dark board, whatever is behind them.
const BOARD: Color = Color(0.05, 0.03, 0.095, 0.97)
## Lines of the summary that can be a record (SaveSystem.RECORD_KEYS).
const RECORD_LINES: Dictionary[StringName, String] = {
	&"END_WAVE": "best_wave", &"END_MAX_FORCE": "max_force", &"END_BIGGEST_PURIFICATION": "biggest_purification"}

const FADE_SECONDS: float = 0.5

## Set by Main before show_stats: what the replay and the card are made of.
var arena: Arena
var guardian: Guardian
var replay_config: ReplayConfig
var juice_config: JuiceConfig
## The best moment, or null (no replay then).
var clip: ReplayClip
var preview: ReplayPreview
var card_panel: CardPanel

var _root: Control
var _names_label: Label
var _values_label: Label
var _records_label: Label
var _unlocked: Label
var _dim: ColorRect
var _title: Label
var _subtitle: Label
var _retry: Button
var _stats: Dictionary = {}
var _row: HBoxContainer
var _board: PanelContainer
var _daily: Label
## Who dealt the damage of the run.
var damage: DamagePanel = DamagePanel.new()
var _code: Button
var _card: Button
var _still: TextureRect
## The 3D of the game is off (see _freeze_game).
var _frozen: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 50
	_build()
	visible = false


## [param broken] = records broken by this run; [param done] = challenges completed in it.
## [param delay]: the screen only appears (and takes the buttons) after so many real seconds.
func show_stats(stats: Dictionary, victory: bool = false, broken: Array[String] = [], done: Array[ChallengeData] = [], delay: float = 0.0) -> void:
	_title.text = tr(&"VICTORY_TITLE") if victory else tr(&"DEFEAT_TITLE")
	_title.add_theme_color_override(&"font_color", UiStyle.GOLD if victory else UiStyle.RED)
	_subtitle.text = tr(&"VICTORY_SUBTITLE") if victory else tr(&"DEFEAT_SUBTITLE")
	_dim.color = VICTORY_DIM if victory else DEFEAT_DIM
	var names: PackedStringArray = PackedStringArray()
	var values: PackedStringArray = PackedStringArray()
	var records: PackedStringArray = PackedStringArray()
	for line: Array in summary_lines(stats):
		names.append(tr(line[0] as StringName))
		values.append(line[1] as String)
		records.append(tr(&"END_RECORD") if broken.has(RECORD_LINES.get(line[0], "")) else " ")
	_records_label.text = "\n".join(records)
	_records_label.visible = not broken.is_empty()
	var unlocked: PackedStringArray = PackedStringArray()
	for challenge: ChallengeData in done:
		unlocked.append(tr(challenge.reward_name_key))
	_unlocked.text = tr(&"END_UNLOCKED") % ", ".join(unlocked) if not done.is_empty() else ""
	var opened: int = int(stats.get("night_opened", 0))
	if opened > 0:
		var news: String = tr(&"END_NIGHT_OPENED") % [opened, tr(GuardianSelect.NIGHTS.night(opened).name_key)]
		_unlocked.text = news if _unlocked.text == "" else news + "\n" + _unlocked.text
	_unlocked.visible = _unlocked.text != ""
	_names_label.text = "\n".join(names)
	_values_label.text = "\n".join(values)
	_stats = stats
	var bars: Array[DamagePanel.Line] = []
	bars.assign(stats.get("damage_lines", []) as Array)
	damage.visible = not bars.is_empty()
	damage.show_lines(bars)
	var code: String = stats.get("code", "") as String
	_code.visible = code != ""
	_code.text = tr(&"END_CODE") % code
	_daily.visible = stats.has("daily_date")
	if _daily.visible:
		_daily.text = daily_text(stats)
	_open_preview()
	visible = true
	_open(delay)


## "Desafio Diário de 22/12 · recorde do dia: 512 (novo!)"
func daily_text(stats: Dictionary) -> String:
	var date: String = stats["daily_date"] as String
	var text: String = tr(&"END_DAILY") % [DailyChallenge.short_date(date), SaveSystem.daily_record(date)]
	return text + " " + tr(&"END_NEW_RECORD") if bool(stats.get("daily_record", false)) else text


func _open_preview() -> void:
	if preview != null:
		preview.queue_free()
		preview = null
	if clip == null or arena == null:
		return
	preview = ReplayPreview.new()
	preview.name = "Replay"
	_row.add_child(preview)
	preview.open(clip, replay_config, arena, guardian, juice_config)


## The last picture of the game stays behind the menu and its 3D stops being drawn.
func _freeze_game() -> void:
	if preview == null or _frozen:
		return
	var view: Viewport = get_viewport()
	var image: Image = view.get_texture().get_image() if DisplayServer.get_name() != "headless" else null
	if image != null and not image.is_empty():
		_still.texture = ImageTexture.create_from_image(image)
	_frozen = true
	view.disable_3d = true


func _exit_tree() -> void:
	if _frozen:
		_frozen = false
		get_viewport().disable_3d = false


## Card da Partida: both pictures and the buttons that save them.
func press_card() -> void:
	if card_panel == null:
		card_panel = CardPanel.new()
		card_panel.name = "CardPanel"
		card_panel.closed.connect(_on_card_closed)
		add_child(card_panel)
	var type_index: int = arena.crowd.type_index_of(_stats.get("mvp", &"") as StringName) if arena != null else -1
	var portrait: UnitPortrait = UnitPortrait.create(arena.crowd, type_index, RunCard.PORTRAIT_PIXELS) if type_index >= 0 and card_panel.cards.is_empty() else null
	card_panel.open(_stats, preview, portrait)
	_root.visible = false


func _on_card_closed() -> void:
	_root.visible = true
	if preview != null:
		preview.hold_peak(false)
	_card.grab_focus()


func press_code() -> void:
	DisplayServer.clipboard_set(_stats.get("code", "") as String)
	_code.text = tr(&"END_CODE_COPIED") % (_stats.get("code", "") as String)


## Fades in after [param delay]; until then no button can be pressed by accident.
func _open(delay: float) -> void:
	if delay <= 0.0:
		_freeze_game()
		_root.modulate.a = 1.0
		take_focus()
		return
	_root.modulate.a = 0.0
	_root.process_mode = Node.PROCESS_MODE_DISABLED
	var fade: Tween = create_tween()
	fade.set_ignore_time_scale(true)
	fade.tween_interval(delay)
	fade.tween_callback(_unlock)
	fade.tween_property(_root, ^"modulate:a", 1.0, FADE_SECONDS)


func _unlock() -> void:
	_freeze_game()
	_root.process_mode = Node.PROCESS_MODE_INHERIT
	take_focus()


func take_focus() -> void:
	if card_panel != null and card_panel.visible:
		return
	_retry.grab_focus()


## The summary, one [translation key, value] per line.
static func summary_lines(stats: Dictionary) -> Array[Array]:
	var kills: int = int(stats["kills_inside"]) + int(stats["kills_outside"])
	return [
		[&"END_WAVE", str(int(stats["wave"]))],
		[&"END_TIME", RunStats.format_time(float(stats["duration_s"]))],
		[&"END_MAX_FREED", str(int(stats.get("max_freed", 0)))] if stats.get("no_allies", false) else [&"END_MAX_FORCE", str(int(stats["max_force"]))],
		[&"END_BIGGEST_PURIFICATION", "+%d" % int(stats.get("biggest_purification", 0))],
		[&"END_KILLS", str(kills)],
		[&"END_CONVERSIONS", str(int(stats["conversions"]))],
		[&"END_BOSSES", str(int(stats.get("bosses_recruited", 0)))],
		[&"END_MVP", stats["mvp_name"] if (stats.get("mvp_name", "") as String) != "" else "-"],
	] as Array[Array]


func stats_text() -> String:
	return "%s\n%s" % [_names_label.text, _values_label.text]


func title_text() -> String:
	return _title.text


func press_retry() -> void:
	retry_requested.emit()


func _build() -> void:
	_root = Control.new()
	_root.name = "Root"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	_still = TextureRect.new()
	_still.set_anchors_preset(Control.PRESET_FULL_RECT)
	_still.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_still.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_still.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_still)
	_dim = ColorRect.new()
	_dim.color = DEFEAT_DIM
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_dim)
	var box: VBoxContainer = UiStyle.column(18)
	_root.add_child(UiStyle.fit(box))
	_title = UiStyle.heading("", 116)
	box.add_child(_title)
	_subtitle = _label("", 32, UiStyle.BONE)
	box.add_child(_subtitle)
	_row = UiStyle.row(30)
	box.add_child(_row)
	_board = PanelContainer.new()
	_board.name = "Board"
	_board.add_theme_stylebox_override(&"panel", UiStyle.panel_style(UiStyle.EDGE, BOARD))
	_row.add_child(_board)
	damage.add_theme_stylebox_override(&"panel", UiStyle.panel_style(UiStyle.EDGE, BOARD))
	damage.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_row.add_child(damage)
	var column: VBoxContainer = UiStyle.column(18)
	_board.add_child(column)
	var row: HBoxContainer = UiStyle.row(20)
	column.add_child(row)
	_names_label = _label("", 29, UiStyle.BONE)
	_names_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	row.add_child(_names_label)
	_values_label = _label("", 29, UiStyle.GOLD)
	_values_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(_values_label)
	_records_label = _label("", 29, UiStyle.MOSS)
	_records_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	row.add_child(_records_label)
	_code = UiStyle.button("", 28, Vector2(460.0, 62.0))
	_code.name = "Code"
	_code.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_code.pressed.connect(press_code)
	column.add_child(_code)
	_daily = _label("", 30, Color(0.6, 0.9, 1.0))
	box.add_child(_daily)
	_unlocked = _label("", 28, UiStyle.GOLD)
	_unlocked.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_unlocked.custom_minimum_size = Vector2(1100.0, 0.0)
	box.add_child(_unlocked)
	var buttons: HBoxContainer = UiStyle.row(18)
	box.add_child(buttons)
	_retry = _add_button(buttons, "Retry", &"DEFEAT_RETRY", press_retry)
	_card = _add_button(buttons, "Card", &"CARD_TITLE", press_card)
	_add_button(buttons, "Legends", &"LEGENDS_TITLE", legends_requested.emit)
	_add_button(buttons, "Menu", &"MENU_BACK_TO_TITLE", menu_requested.emit, &"ui_back")


func _add_button(row: HBoxContainer, node_name: String, key: StringName, action: Callable, sound: StringName = &"ui_click") -> Button:
	var button: Button = UiStyle.button_key(key, 30, Vector2(370.0, 72.0), sound)
	button.name = node_name
	button.pressed.connect(action)
	row.add_child(button)
	return button


## The dark board behind the numbers (tests, pictures).
func board_rect() -> Rect2:
	return _board.get_global_rect()


func _label(text: String, size: int, color: Color) -> Label:
	var label: Label = UiStyle.label(text, size, color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label
