extends UnitTest
## Provisional touch controls and the on-screen FPS counter (phone playtest, Etapa 3).

const MOVE_ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"move_up", &"move_down"]
const MAIN_SCENE: String = "res://scenes/main/main.tscn"


func _make() -> TouchControls:
	var controls: TouchControls = TouchControls.new()
	runner.add_child(controls)
	return controls


func _free(controls: TouchControls) -> void:
	controls.set_enabled(false)
	controls.queue_free()
	for action: StringName in MOVE_ACTIONS:
		Input.action_release(action)
	Input.action_release(&"ability")
	await tree().process_frame


func _touch(index: int, pos: Vector2, pressed: bool) -> InputEventScreenTouch:
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.index = index
	event.position = pos
	event.pressed = pressed
	return event


func _drag(index: int, pos: Vector2) -> InputEventScreenDrag:
	var event: InputEventScreenDrag = InputEventScreenDrag.new()
	event.index = index
	event.position = pos
	return event


func test_disabled_without_a_touch_screen() -> void:
	var controls: TouchControls = _make()
	assert_eq(controls.enabled, DisplayServer.is_touchscreen_available(), "enabled only with a touch screen")
	controls.set_enabled(false)
	assert_false(controls.visible, "hidden when disabled")
	var used: bool = controls.handle_touch_event(_touch(0, controls.joystick_rest_center(), true))
	assert_false(used, "touches are ignored when disabled")
	for action: StringName in MOVE_ACTIONS:
		assert_almost(Input.get_action_strength(action), 0.0, 0.0001, "%s untouched" % action)
	await _free(controls)


func test_joystick_drives_the_move_actions_and_releases() -> void:
	var controls: TouchControls = _make()
	controls.set_enabled(true)
	var start: Vector2 = controls.joystick_rest_center()
	assert_true(controls.handle_touch_event(_touch(3, start, true)), "left-side touch starts the joystick")
	assert_true(controls.handle_touch_event(_drag(3, start + Vector2(controls.joystick_radius * 2.0, 0.0))), "drag moves it")
	assert_almost(Input.get_action_strength(&"move_right"), 1.0, 0.001, "full right (clamped)")
	assert_almost(Input.get_action_strength(&"move_left"), 0.0, 0.001, "no left")
	controls.handle_touch_event(_drag(3, start + Vector2(0.0, -controls.joystick_radius * 0.5)))
	assert_almost(Input.get_action_strength(&"move_up"), 0.5, 0.001, "half up (screen up = move_up)")
	assert_almost(Input.get_action_strength(&"move_right"), 0.0, 0.001, "right released when the finger moves")
	var v: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	assert_true(v.y < -0.3 and absf(v.x) < 0.01, "the same get_vector the Guardian reads sees the stick")
	controls.handle_touch_event(_touch(3, start, false))
	for action: StringName in MOVE_ACTIONS:
		assert_almost(Input.get_action_strength(action), 0.0, 0.0001, "%s released on lift" % action)
	assert_eq(controls.stick, Vector2.ZERO, "stick recentred")
	await _free(controls)


func test_ability_button_and_two_fingers() -> void:
	var controls: TouchControls = _make()
	controls.set_enabled(true)
	var stick_start: Vector2 = controls.joystick_rest_center()
	controls.handle_touch_event(_touch(0, stick_start, true))
	controls.handle_touch_event(_drag(0, stick_start + Vector2(0.0, controls.joystick_radius)))
	assert_true(controls.handle_touch_event(_touch(1, controls.button_center(), true)), "second finger on the button")
	assert_true(Input.is_action_pressed(&"ability"), "ability pressed")
	assert_almost(Input.get_action_strength(&"move_down"), 1.0, 0.001, "still moving while pressing the button")
	controls.handle_touch_event(_touch(1, controls.button_center(), false))
	assert_false(Input.is_action_pressed(&"ability"), "ability released")
	assert_almost(Input.get_action_strength(&"move_down"), 1.0, 0.001, "lifting the button finger keeps the stick")
	var right_empty: Vector2 = Vector2(controls.button_center().x, 120.0)
	assert_false(controls.handle_touch_event(_touch(2, right_empty, true)), "right side away from the button: not used")
	await _free(controls)


func test_ui_scale_only_while_enabled() -> void:
	var root_window: Window = tree().root
	var before: float = root_window.content_scale_factor
	var controls: TouchControls = _make()
	controls.set_enabled(true)
	assert_almost(root_window.content_scale_factor, controls.ui_scale_on_touch, 0.001, "UI enlarged on touch screens")
	controls.set_enabled(false)
	assert_almost(root_window.content_scale_factor, before, 0.001, "UI scale restored when off")
	await _free(controls)


func test_keyboard_and_controller_are_not_touched() -> void:
	Input.action_press(&"move_up")
	var controls: TouchControls = _make()
	controls.set_enabled(true)
	controls.set_enabled(false)
	assert_true(Input.is_action_pressed(&"move_up"), "enabling/disabling never releases a held key")
	controls.set_enabled(true)
	controls.handle_touch_event(_touch(0, Vector2(controls.button_center().x, 120.0), true))
	assert_true(Input.is_action_pressed(&"move_up"), "an unused touch never releases a held key")
	Input.action_release(&"move_up")
	await _free(controls)


func test_main_scene_has_touch_controls_and_an_fps_counter() -> void:
	GameState.set_guardian_invincible(true)
	var main: Node3D = (load(MAIN_SCENE) as PackedScene).instantiate() as Node3D
	runner.add_child(main)
	await wait_physics_frames(2)
	var controls: TouchControls = main.get_node("TouchControls") as TouchControls
	assert_true(controls != null, "TouchControls node in the main scene")
	assert_eq(controls.enabled, DisplayServer.is_touchscreen_available(), "follows the touch screen detection")
	var hud: Hud = main.get_node("Hud") as Hud
	assert_eq(hud.fps_text(), "", "the FPS counter is off by default")
	Settings.set_show_fps(true)
	hud._refresh_fps()
	assert_true(hud.fps_text().begins_with("FPS: "), "and visible when it is turned on: '%s'" % hud.fps_text())
	Settings.set_show_fps(false)
	main.queue_free()
	await tree().process_frame
	GameState.start_run(0)
	GameState.set_guardian_invincible(false)


func test_formation_button_taps_formation_next() -> void:
	var controls: TouchControls = _make()
	controls.set_enabled(true)
	var at: Vector2 = controls.formation_button_center()
	assert_true(controls.handle_touch_event(_touch(3, at, true)), "formation button used the touch")
	assert_true(Input.is_action_pressed(&"formation_next"), "formation_next pressed")
	controls.handle_touch_event(_touch(3, at, false))
	assert_false(Input.is_action_pressed(&"formation_next"), "released")
	await _free(controls)
