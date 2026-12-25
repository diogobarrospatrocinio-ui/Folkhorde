class_name PauseButton
extends HudPiece
## The orange button that pauses the game, for the mouse; on a touch screen TouchControls draws
## the same one. It never takes the focus: the controller pauses with Start.

signal pressed()

var key_text: String = ""


func _init() -> void:
	super()
	mouse_filter = Control.MOUSE_FILTER_STOP
	size = Fabric.PAUSE.get_size() * Fabric.SCALE


func show_key(value: String) -> void:
	if value != key_text:
		key_text = value
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var click: InputEventMouseButton = event as InputEventMouseButton
	if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		pressed.emit()


func _draw() -> void:
	draw_texture_rect(Fabric.PAUSE, Rect2(Vector2.ZERO, size), false)
	if key_text != "":
		SkillSlot.paint_key(self, key_text, Vector2(size.x * 0.5, 88.0))
