extends UnitTest
## Input Map (CLAUDE.md section 12): every action has keyboard and controller bindings.

const ACTIONS: PackedStringArray = [
	"move_left", "move_right", "move_up", "move_down", "ability", "offering",
	"formation_prev", "formation_next", "choice_1", "choice_2", "choice_3", "pause", "photo_mode",
]
const MOVE_ACTIONS: PackedStringArray = ["move_left", "move_right", "move_up", "move_down"]


func _physical_keys(action: String) -> Array[Key]:
	var keys: Array[Key] = []
	for event: InputEvent in InputMap.action_get_events(action):
		var key: InputEventKey = event as InputEventKey
		if key != null:
			keys.append(key.physical_keycode)
	return keys


func _has_joypad(action: String) -> bool:
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventJoypadButton or event is InputEventJoypadMotion:
			return true
	return false


func test_every_action_has_keyboard_and_controller() -> void:
	for action: String in ACTIONS:
		assert_true(InputMap.has_action(action), "action %s missing" % action)
		if not InputMap.has_action(action):
			continue
		assert_false(_physical_keys(action).is_empty(), "%s has no keyboard key" % action)
		assert_true(_has_joypad(action), "%s has no controller binding" % action)


func test_bindings_work_for_any_device() -> void:
	for action: String in ACTIONS:
		for event: InputEvent in InputMap.action_get_events(action):
			assert_eq(event.device, -1, "%s binding %s is tied to one device" % [action, event.as_text()])


func test_movement_keys_and_stick() -> void:
	var expected: Dictionary = {
		"move_left": [KEY_A, KEY_LEFT, JOY_AXIS_LEFT_X, -1.0],
		"move_right": [KEY_D, KEY_RIGHT, JOY_AXIS_LEFT_X, 1.0],
		"move_up": [KEY_W, KEY_UP, JOY_AXIS_LEFT_Y, -1.0],
		"move_down": [KEY_S, KEY_DOWN, JOY_AXIS_LEFT_Y, 1.0],
	}
	for action: String in MOVE_ACTIONS:
		var spec: Array = expected[action]
		var keys: Array[Key] = _physical_keys(action)
		assert_true(keys.has(spec[0]), "%s missing WASD key" % action)
		assert_true(keys.has(spec[1]), "%s missing arrow key" % action)
		var found_axis: bool = false
		for event: InputEvent in InputMap.action_get_events(action):
			var motion: InputEventJoypadMotion = event as InputEventJoypadMotion
			if motion != null and motion.axis == spec[2] and signf(motion.axis_value) == signf(spec[3]):
				found_axis = true
		assert_true(found_axis, "%s missing left stick axis" % action)
		assert_almost(InputMap.action_get_deadzone(action), 0.2, 0.0001, "%s dead zone" % action)


func test_main_buttons() -> void:
	var expected: Dictionary = {
		"ability": [KEY_SPACE, JOY_BUTTON_A],
		"offering": [KEY_SHIFT, JOY_BUTTON_X],
		"formation_prev": [KEY_Q, JOY_BUTTON_LEFT_SHOULDER],
		"formation_next": [KEY_E, JOY_BUTTON_RIGHT_SHOULDER],
		"choice_1": [KEY_1, JOY_BUTTON_DPAD_LEFT],
		"choice_2": [KEY_2, JOY_BUTTON_DPAD_UP],
		"choice_3": [KEY_3, JOY_BUTTON_DPAD_RIGHT],
		"pause": [KEY_ESCAPE, JOY_BUTTON_START],
		"photo_mode": [KEY_F, JOY_BUTTON_BACK],
	}
	for action: String in expected:
		var spec: Array = expected[action]
		assert_true(_physical_keys(action).has(spec[0]), "%s keyboard key" % action)
		var found_button: bool = false
		for event: InputEvent in InputMap.action_get_events(action):
			var button: InputEventJoypadButton = event as InputEventJoypadButton
			if button != null and button.button_index == spec[1]:
				found_button = true
		assert_true(found_button, "%s controller button" % action)


func test_diagonal_input_is_normalised() -> void:
	Input.action_press(&"move_right")
	Input.action_press(&"move_up")
	var vector: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	Input.action_release(&"move_right")
	Input.action_release(&"move_up")
	assert_almost(vector.length(), 1.0, 0.001, "diagonal length")
	assert_true(vector.x > 0.0 and vector.y < 0.0, "diagonal direction")


## Godot gives no controller button to "accept" and "cancel": without these the menus would only
## work with the keyboard.
func test_menus_answer_to_a_and_b() -> void:
	for pair: Array in [[&"ui_accept", JOY_BUTTON_A, KEY_ENTER], [&"ui_cancel", JOY_BUTTON_B, KEY_ESCAPE]]:
		var button: InputEventJoypadButton = InputEventJoypadButton.new()
		button.button_index = pair[1] as JoyButton
		button.pressed = true
		assert_true(button.is_action_pressed(pair[0] as StringName), "%s on the controller" % pair[0])
		var key: InputEventKey = InputEventKey.new()
		key.keycode = pair[2] as Key
		key.pressed = true
		assert_true(key.is_action_pressed(pair[0] as StringName), "%s on the keyboard" % pair[0])
