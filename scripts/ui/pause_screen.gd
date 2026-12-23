class_name PauseScreen
extends CanvasLayer
## Pause menu (Esc, Start or the touch button): continue, options, Caderno de Lendas, restart
## and give up. Works with keyboard, mouse, controller and touch.

signal closed()
signal options_requested()
signal restart_requested()
signal legends_requested()
signal menu_requested()

const BUTTON_SIZE: Vector2 = Vector2(560.0, 70.0)

var _continue: Button
var _box: VBoxContainer
var _last: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func open_screen() -> void:
	visible = true
	_last = _continue
	take_focus()


func close_screen() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel")):
		get_viewport().set_input_as_handled()
		AudioManager.play_sfx(&"ui_back")
		close_screen()


func press_restart() -> void:
	visible = false
	restart_requested.emit()


func press_menu() -> void:
	visible = false
	menu_requested.emit()


## The focus comes back from the Caderno or from the options.
func take_focus() -> void:
	UiStyle.focus(_last)


func _build() -> void:
	add_child(UiStyle.dim())
	_box = UiStyle.column(16)
	add_child(UiStyle.fit(_box))
	_box.add_child(UiStyle.heading_key(&"PAUSE_TITLE", 92))
	_continue = _add_button("Continue", &"PAUSE_CONTINUE", close_screen)
	_add_button("Options", &"OPTIONS_TITLE", options_requested.emit)
	_add_button("Legends", &"LEGENDS_TITLE", legends_requested.emit)
	_add_button("Restart", &"PAUSE_RESTART", press_restart)
	_add_button("Menu", &"PAUSE_GIVE_UP", press_menu, &"ui_back")
	_last = _continue


func _add_button(node_name: String, key: StringName, action: Callable, sound: StringName = &"ui_click") -> Button:
	var button: Button = UiStyle.button_key(key, 32, BUTTON_SIZE, sound)
	button.name = node_name
	button.pressed.connect(func() -> void:
		_last = button
		action.call())
	_box.add_child(button)
	return button
