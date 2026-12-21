class_name Toast
extends CanvasLayer
## Short pop-up messages in the middle of the screen ("3 iguais = 1 veterano!",
## "Formações liberadas!"). One at a time; a new one replaces the old.

var _label: Label
var _time_left: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_label = UiStyle.label("", 46, Color(1.0, 0.9, 0.5))
	_label.name = "Message"
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_label.offset_left = -700.0
	_label.offset_right = 700.0
	_label.offset_top = -260.0
	_label.offset_bottom = -180.0
	add_child(_label)
	_label.visible = false


func show_message(text: String, seconds: float) -> void:
	_label.text = text
	_label.visible = true
	_label.modulate.a = 1.0
	_time_left = seconds
	print("[toast] %s" % text)


func current_text() -> String:
	return _label.text if _label.visible else ""


func _process(delta: float) -> void:
	if _time_left <= 0.0:
		return
	_time_left -= delta
	_label.modulate.a = clampf(_time_left / 0.3, 0.0, 1.0)
	if _time_left <= 0.0:
		_label.visible = false
