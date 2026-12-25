class_name Toast
extends CanvasLayer
## Short pop-up messages above the bottom of the HUD ("3 Sapos viraram 1 Sapo Grandão", "Formações
## liberadas!"). They never overlap anything (Etapa 8): one at a time, the next ones wait in a
## queue, and all of them wait while a menu, the giant text or a boss entrance is on screen.
## Warnings of the wave (urgent) pass in front and are dropped when they arrive too late.

const MAX_WIDTH: float = 920.0
const SIDE_MARGIN: float = 40.0
## The free band above the skill slots, the life and the bar of the boss.
const BAND_TOP: float = -238.0
const BAND_BOTTOM: float = -142.0
const FADE_SECONDS: float = 0.3
const GAP_SECONDS: float = 0.25
const MAX_WAITING: int = 4
## An urgent message older than this is no longer true.
const URGENT_LIFE_SECONDS: float = 6.0

## Its giant text, name card and letterbox make the messages wait. May be null.
var overlay: JuiceOverlay

var _label: Label
var _text: String = ""
var _urgent: bool = false
var _time_left: float = 0.0
var _gap_left: float = 0.0
## Waiting messages: [text, seconds, urgent, age].
var _waiting: Array[Array] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_label = UiStyle.label("", 36, UiStyle.GOLD)
	_label.name = "Message"
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_label.offset_top = BAND_TOP
	_label.offset_bottom = BAND_BOTTOM
	add_child(_label)
	_label.visible = false


func show_message(text: String, seconds: float, urgent: bool = false) -> void:
	if text == _text:
		_time_left = maxf(_time_left, seconds)
		return
	for entry: Array in _waiting:
		if (entry[0] as String) == text:
			return
	print("[toast] %s" % text)
	var message: Array = [text, seconds, urgent, 0.0]
	if urgent:
		if _text != "" and not _urgent and _time_left > 1.0:
			_waiting.push_front([_text, _time_left, false, 0.0])
			_text = ""
		_waiting.push_front(message)
	else:
		_waiting.append(message)
	if _waiting.size() > MAX_WAITING:
		_waiting.resize(MAX_WAITING)
	if _text == "" and not is_blocked():
		_next()


## The message on screen ("" while waiting).
func current_text() -> String:
	return _label.text if _label.visible else ""


func waiting_count() -> int:
	return _waiting.size()


func clear() -> void:
	_waiting.clear()
	_text = ""
	_label.visible = false


## A menu, the giant text or a cinematic is on screen.
func is_blocked() -> bool:
	return get_tree().paused or (overlay != null and overlay.is_busy())


func message_rect() -> Rect2:
	return _label.get_global_rect()


func _next() -> void:
	_text = ""
	_label.visible = false
	if _waiting.is_empty():
		return
	var message: Array = _waiting.pop_front()
	_text = message[0] as String
	_time_left = message[1] as float
	_urgent = message[2] as bool
	_label.text = _text
	_label.modulate.a = 1.0
	var half: float = minf(MAX_WIDTH, get_viewport().get_visible_rect().size.x - SIDE_MARGIN * 2.0) * 0.5
	_label.offset_left = -half
	_label.offset_right = half
	_label.visible = true


func _process(delta: float) -> void:
	advance(delta)


func advance(delta: float) -> void:
	if is_blocked():
		_label.visible = false
		for k: int in range(_waiting.size() - 1, -1, -1):
			_waiting[k][3] = (_waiting[k][3] as float) + (0.0 if get_tree().paused else delta)
			if (_waiting[k][2] as bool) and (_waiting[k][3] as float) > URGENT_LIFE_SECONDS:
				_waiting.remove_at(k)
		return
	if _text == "":
		_gap_left -= delta
		if _gap_left <= 0.0 and not _waiting.is_empty():
			_next()
		return
	_label.visible = true
	_time_left -= delta
	_label.modulate.a = clampf(_time_left / FADE_SECONDS, 0.0, 1.0)
	if _time_left <= 0.0:
		_text = ""
		_label.visible = false
		_gap_left = GAP_SECONDS
