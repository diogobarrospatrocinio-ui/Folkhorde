class_name PauseScreen
extends CanvasLayer
## Pause menu (Esc, Start or the touch button): continue, options, Caderno de Lendas, restart
## and give up. Works with keyboard, mouse, controller and touch.

signal closed()
signal options_requested()
signal restart_requested()
signal legends_requested()
signal menu_requested()

const BUTTON_SIZE: Vector2 = Vector2(620.0, 84.0)

## Part of the width of the screen that the bars may take.
const DAMAGE_SHARE: float = 0.31
## Height of the tag of the wave, over the menu.
const TAG_ROOM: float = 116.0

## Who dealt the damage so far, at the left, under the pieces of the panel of the game.
var damage: DamagePanel = DamagePanel.new()

var _damage_room: FitBox
var _continue: Button
var _box: VBoxContainer
var _last: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


## The bars of the damage, below [param top] (the panel of the game stays in sight over them).
func show_damage(lines: Array[DamagePanel.Line], top: float, left: float = 0.0) -> void:
	damage.show_lines(lines)
	_damage_room.offset_top = top
	_damage_room.offset_left = left
	_damage_room.queue_sort()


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
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "Felt"
	panel.add_theme_stylebox_override(&"panel", Fabric.panel(UiStyle.GOLD, Fabric.FELT, 0.0, 32.0))
	var room: FitBox = UiStyle.fit(panel, 12.0)
	# The tag of the wave stays in sight, with its name.
	room.offset_top = TAG_ROOM
	add_child(room)
	_box = UiStyle.column(12)
	panel.add_child(_box)
	_box.add_child(UiStyle.heading_key(&"PAUSE_TITLE", 80))
	_continue = _add_button("Continue", &"PAUSE_CONTINUE", close_screen)
	_add_button("Options", &"OPTIONS_TITLE", options_requested.emit)
	_add_button("Legends", &"LEGENDS_TITLE", legends_requested.emit)
	_add_button("Restart", &"PAUSE_RESTART", press_restart)
	_add_button("Menu", &"PAUSE_GIVE_UP", press_menu, &"ui_back")
	_last = _continue
	_damage_room = UiStyle.fit(damage, 14.0)
	_damage_room.name = "DamageRoom"
	_damage_room.side = 0.0
	_damage_room.top = true
	_damage_room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_damage_room.anchor_right = DAMAGE_SHARE
	add_child(_damage_room)


func _add_button(node_name: String, key: StringName, action: Callable, sound: StringName = &"ui_click") -> Button:
	var button: Button = Fabric.sewing_button(UiStyle.button_key(key, 38, BUTTON_SIZE, sound), 60.0)
	button.name = node_name
	button.pressed.connect(func() -> void:
		_last = button
		action.call())
	_box.add_child(button)
	return button
