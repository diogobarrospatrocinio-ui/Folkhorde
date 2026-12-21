class_name DefeatScreen
extends CanvasLayer
## Placeholder end screen: defeat (Etapa 3) or, after wave 15, the victory placeholder
## "Amanhecer" (Etapa 4). Run summary and "Tentar de novo". Works while the game is paused
## and with a controller (the button takes focus).

signal retry_requested()

var _stats_label: Label
var _title: Label
var _subtitle: Label
var _retry: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 50
	_build()
	visible = false


func show_stats(stats: Dictionary, victory: bool = false) -> void:
	_title.text = tr(&"VICTORY_TITLE") if victory else tr(&"DEFEAT_TITLE")
	_title.add_theme_color_override(&"font_color", Color(1.0, 0.85, 0.4) if victory else Color(1.0, 0.35, 0.3))
	_subtitle.text = tr(&"VICTORY_SUBTITLE") if victory else tr(&"DEFEAT_SUBTITLE")
	var kills: int = int(stats["kills_inside"]) + int(stats["kills_outside"])
	var lines: PackedStringArray = PackedStringArray([
		tr(&"DEFEAT_TIME") % RunStats.format_time(float(stats["duration_s"])),
		tr(&"DEFEAT_WAVE") % int(stats["wave"]),
		tr(&"DEFEAT_MAX_FORCE") % int(stats["max_force"]),
		tr(&"DEFEAT_CONVERSIONS") % int(stats["conversions"]),
		tr(&"DEFEAT_KILLS") % [kills, int(stats["kills_inside"]), int(stats["kills_outside"])],
	])
	_stats_label.text = "\n".join(lines)
	visible = true
	_retry.grab_focus()


func stats_text() -> String:
	return _stats_label.text


func title_text() -> String:
	return _title.text


func press_retry() -> void:
	retry_requested.emit()


func _build() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.02, 0.0, 0.03, 0.7)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 18)
	center.add_child(box)
	_title = _label(tr(&"DEFEAT_TITLE"), 72, Color(1.0, 0.35, 0.3))
	box.add_child(_title)
	_subtitle = _label(tr(&"DEFEAT_SUBTITLE"), 26, Color(0.9, 0.9, 0.95))
	box.add_child(_subtitle)
	_stats_label = _label("", 24, Color(1.0, 0.85, 0.45))
	box.add_child(_stats_label)
	_retry = Button.new()
	_retry.name = "Retry"
	_retry.text = tr(&"DEFEAT_RETRY")
	_retry.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_retry.add_theme_font_size_override(&"font_size", 32)
	_retry.custom_minimum_size = Vector2(360.0, 64.0)
	_retry.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_retry.pressed.connect(press_retry)
	box.add_child(_retry)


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
