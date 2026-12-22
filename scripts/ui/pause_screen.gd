class_name PauseScreen
extends CanvasLayer
## Pause menu (placeholder look, the final menus come in Etapa 10): continue, quality of the
## graphics, damage numbers and restart. Works with keyboard, controller and touch.

signal closed()
signal restart_requested()
signal legends_requested()
signal menu_requested()

const BUTTON_SIZE: Vector2 = Vector2(520.0, 62.0)

var _continue: Button
var _quality: Button
var _damage_numbers: Button
var _box: VBoxContainer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func open_screen() -> void:
	refresh()
	visible = true
	_continue.grab_focus.call_deferred()


func close_screen() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		close_screen()


func refresh() -> void:
	_quality.text = tr(&"OPTION_QUALITY_LOW") if Settings.is_low_quality() else tr(&"OPTION_QUALITY_HIGH")
	_damage_numbers.text = tr(&"OPTION_DAMAGE_NUMBERS_ON") if Settings.show_damage_numbers else tr(&"OPTION_DAMAGE_NUMBERS_OFF")


func press_quality() -> void:
	Settings.set_quality(Settings.Quality.HIGH if Settings.is_low_quality() else Settings.Quality.LOW)
	refresh()


func press_damage_numbers() -> void:
	Settings.set_damage_numbers(not Settings.show_damage_numbers)
	refresh()


func press_restart() -> void:
	visible = false
	restart_requested.emit()


func press_menu() -> void:
	visible = false
	menu_requested.emit()


## The focus comes back from the Caderno.
func take_focus() -> void:
	_continue.grab_focus.call_deferred()


func quality_text() -> String:
	return _quality.text


func _build() -> void:
	add_child(UiStyle.dim())
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override(&"separation", 18)
	center.add_child(_box)
	var title: Label = UiStyle.label(tr(&"PAUSE_TITLE"), 64, Color(1.0, 0.85, 0.4))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(title)
	_continue = _add_button("Continue", tr(&"PAUSE_CONTINUE"), close_screen)
	_quality = _add_button("Quality", "", press_quality)
	_damage_numbers = _add_button("DamageNumbers", "", press_damage_numbers)
	_add_button("Legends", tr(&"LEGENDS_TITLE"), legends_requested.emit)
	_add_button("Restart", tr(&"PAUSE_RESTART"), press_restart)
	_add_button("Menu", tr(&"MENU_BACK_TO_TITLE"), press_menu)


func _add_button(node_name: String, text: String, action: Callable) -> Button:
	var button: Button = UiStyle.button(text, 28, BUTTON_SIZE)
	button.name = node_name
	button.pressed.connect(action)
	_box.add_child(button)
	return button
