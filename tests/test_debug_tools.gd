extends UnitTest
## Debug keys F1–F5 (CLAUDE.md section 13).

var _skip_requests: int = 0


func _on_skip_requested() -> void:
	_skip_requests += 1


func test_debug_keys() -> void:
	var scene: PackedScene = load("res://scenes/main/main.tscn") as PackedScene
	var main: Node = scene.instantiate()
	runner.add_child(main)
	await tree().process_frame
	var debug: DebugTools = main.get_node_or_null("DebugTools") as DebugTools
	assert_true(OS.is_debug_build(), "tests must run in a debug build")
	assert_true(debug != null, "DebugTools missing in debug build")
	if debug == null:
		main.queue_free()
		return
	GameState.start_run(0)
	GameState.set_guardian_invincible(false)

	# F1 toggles the overlay, which shows FPS and frame time.
	var was_visible: bool = debug.is_overlay_visible()
	assert_true(debug.handle_debug_key(KEY_F1), "F1 not handled")
	assert_ne(debug.is_overlay_visible(), was_visible, "F1 did not toggle")
	debug.handle_debug_key(KEY_F1)
	assert_eq(debug.is_overlay_visible(), was_visible, "F1 did not toggle back")
	assert_true(debug.overlay_text().contains("FPS"), "overlay has no FPS")
	assert_true(debug.overlay_text().contains("ms"), "overlay has no frame time")

	# F2 emits the skip-wave request.
	_skip_requests = 0
	EventBus.debug_skip_wave_requested.connect(_on_skip_requested)
	debug.handle_debug_key(KEY_F2)
	EventBus.debug_skip_wave_requested.disconnect(_on_skip_requested)
	assert_eq(_skip_requests, 1, "F2 skip-wave requests")

	# F3 adds 100 Luz.
	debug.handle_debug_key(KEY_F3)
	assert_eq(GameState.luz, 100, "Luz after F3")
	debug.handle_debug_key(KEY_F3)
	assert_eq(GameState.luz, 200, "Luz after F3 twice")
	assert_true(debug.overlay_text().contains("Luz: 200"), "overlay does not show Luz")

	# F4 spawns up to 100 allies + 100 enemies, never above the caps.
	var crowd: CrowdManager = main.get_node("Arena/CrowdManager") as CrowdManager
	var allies_before: int = crowd.ally_count
	var enemies_before: int = crowd.enemy_count
	assert_true(debug.handle_debug_key(KEY_F4), "F4 not handled")
	assert_eq(crowd.ally_count, mini(allies_before + 100, crowd.ally_cap), "allies after F4")
	assert_eq(crowd.enemy_count, mini(enemies_before + 100, crowd.enemy_cap), "enemies after F4")
	debug.handle_debug_key(KEY_F4)
	debug.handle_debug_key(KEY_F4)
	assert_true(crowd.ally_count <= crowd.ally_cap, "ally cap respected")
	assert_true(crowd.enemy_count <= crowd.enemy_cap, "enemy cap respected")
	assert_true(debug.overlay_text().contains("Allies"), "overlay has no ally count")
	assert_true(debug.overlay_text().contains("Crowd sim"), "overlay has no crowd time")

	# F5 toggles invincibility.
	debug.handle_debug_key(KEY_F5)
	assert_true(GameState.guardian_invincible, "F5 did not enable invincibility")
	debug.handle_debug_key(KEY_F5)
	assert_false(GameState.guardian_invincible, "F5 did not disable invincibility")

	# Other keys are not debug keys.
	assert_false(debug.handle_debug_key(KEY_F12), "F12 should not be handled")

	main.queue_free()
	await tree().process_frame
	GameState.start_run(0)
