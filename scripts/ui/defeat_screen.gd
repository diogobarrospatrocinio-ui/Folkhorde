class_name DefeatScreen
extends CanvasLayer
## End screen: defeat, or the victory over the Cuca ("Amanhecer"). Run summary and "Jogar de
## novo". Works while the game is paused and with a controller (the button takes focus).

signal retry_requested()
signal legends_requested()
signal menu_requested()

const DEFEAT_DIM: Color = Color(0.02, 0.0, 0.03, 0.72)
const VICTORY_DIM: Color = Color(0.32, 0.13, 0.02, 0.5)
## Lines of the summary that can be a record (SaveSystem.RECORD_KEYS).
const RECORD_LINES: Dictionary[StringName, String] = {
	&"END_WAVE": "best_wave", &"END_MAX_FORCE": "max_force", &"END_BIGGEST_PURIFICATION": "biggest_purification"}

const FADE_SECONDS: float = 0.5

var _root: Control
var _names_label: Label
var _values_label: Label
var _records_label: Label
var _unlocked: Label
var _dim: ColorRect
var _title: Label
var _subtitle: Label
var _retry: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 50
	_build()
	visible = false


## [param broken] = records broken by this run; [param done] = challenges completed in it.
## [param delay]: the screen only appears (and takes the buttons) after so many real seconds.
func show_stats(stats: Dictionary, victory: bool = false, broken: Array[String] = [], done: Array[ChallengeData] = [], delay: float = 0.0) -> void:
	_title.text = tr(&"VICTORY_TITLE") if victory else tr(&"DEFEAT_TITLE")
	_title.add_theme_color_override(&"font_color", Color(1.0, 0.85, 0.4) if victory else Color(1.0, 0.35, 0.3))
	_subtitle.text = tr(&"VICTORY_SUBTITLE") if victory else tr(&"DEFEAT_SUBTITLE")
	_dim.color = VICTORY_DIM if victory else DEFEAT_DIM
	var names: PackedStringArray = PackedStringArray()
	var values: PackedStringArray = PackedStringArray()
	var records: PackedStringArray = PackedStringArray()
	for line: Array in summary_lines(stats):
		names.append(tr(line[0] as StringName))
		values.append(line[1] as String)
		records.append(tr(&"END_NEW_RECORD") if broken.has(RECORD_LINES.get(line[0], "")) else " ")
	_records_label.text = "\n".join(records)
	_records_label.visible = not broken.is_empty()
	var unlocked: PackedStringArray = PackedStringArray()
	for challenge: ChallengeData in done:
		unlocked.append(tr(challenge.reward_name_key))
	_unlocked.visible = not done.is_empty()
	_unlocked.text = tr(&"END_UNLOCKED") % ", ".join(unlocked)
	_names_label.text = "\n".join(names)
	_values_label.text = "\n".join(values)
	visible = true
	_open(delay)


## Fades in after [param delay]; until then no button can be pressed by accident.
func _open(delay: float) -> void:
	if delay <= 0.0:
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
	_root.process_mode = Node.PROCESS_MODE_INHERIT
	take_focus()


func take_focus() -> void:
	_retry.grab_focus()


## The summary, one [translation key, value] per line.
static func summary_lines(stats: Dictionary) -> Array[Array]:
	var kills: int = int(stats["kills_inside"]) + int(stats["kills_outside"])
	return [
		[&"END_WAVE", str(int(stats["wave"]))],
		[&"END_TIME", RunStats.format_time(float(stats["duration_s"]))],
		[&"END_MAX_FORCE", str(int(stats["max_force"]))],
		[&"END_BIGGEST_PURIFICATION", "+%d" % int(stats.get("biggest_purification", 0))],
		[&"END_KILLS", str(kills)],
		[&"END_CONVERSIONS", str(int(stats["conversions"]))],
		[&"END_BOSSES", str(int(stats.get("bosses_recruited", 0)))],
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
	_dim = ColorRect.new()
	_dim.color = DEFEAT_DIM
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_dim)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 18)
	center.add_child(box)
	_title = _label(tr(&"DEFEAT_TITLE"), 72, Color(1.0, 0.35, 0.3))
	box.add_child(_title)
	_subtitle = _label(tr(&"DEFEAT_SUBTITLE"), 26, Color(0.9, 0.9, 0.95))
	box.add_child(_subtitle)
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 48)
	box.add_child(row)
	_names_label = _label("", 28, Color(0.95, 0.93, 0.9))
	_names_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	row.add_child(_names_label)
	_values_label = _label("", 28, Color(1.0, 0.85, 0.45))
	_values_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(_values_label)
	_records_label = _label("", 28, Color(0.55, 1.0, 0.75))
	_records_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	row.add_child(_records_label)
	_unlocked = _label("", 26, Color(1.0, 0.85, 0.4))
	_unlocked.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_unlocked.custom_minimum_size = Vector2(900.0, 0.0)
	box.add_child(_unlocked)
	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override(&"separation", 20)
	box.add_child(buttons)
	_retry = Button.new()
	_retry.name = "Retry"
	_retry.text = tr(&"DEFEAT_RETRY")
	_retry.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_retry.add_theme_font_size_override(&"font_size", 32)
	_retry.custom_minimum_size = Vector2(360.0, 64.0)
	_retry.pressed.connect(press_retry)
	buttons.add_child(_retry)
	for extra: Array in [["Legends", tr(&"LEGENDS_TITLE"), legends_requested], ["Menu", tr(&"MENU_BACK_TO_TITLE"), menu_requested]]:
		var button: Button = UiStyle.button(extra[1] as String, 26, Vector2(320.0, 64.0))
		button.name = extra[0] as String
		var request: Signal = extra[2] as Signal
		button.pressed.connect(request.emit)
		buttons.add_child(button)


func _label(text: String, size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.add_theme_font_size_override(&"font_size", size)
	label.add_theme_color_override(&"font_color", color)
	label.add_theme_color_override(&"font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	label.add_theme_constant_override(&"outline_size", maxi(int(size / 8.0), 3))
	return label
