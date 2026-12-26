extends UnitTest
## Headless integration test of the main scene: the Guardian moves with the input
## actions, stays inside the arena and the camera follows at ~55°.

const MAIN_SCENE: String = "res://scenes/main/main.tscn"
const MOVE_ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"move_up", &"move_down"]

var _main: Node3D
var _guardian: Guardian
var _camera: FollowCamera


func _setup() -> void:
	# Enemies now fight back: keep the Guardian alive unless a test wants it to die.
	GameState.set_guardian_invincible(true)
	var scene: PackedScene = load(MAIN_SCENE) as PackedScene
	_main = scene.instantiate() as Node3D
	runner.add_child(_main)
	_guardian = _main.get_node("Guardian") as Guardian
	_camera = _main.get_node("FollowCamera") as FollowCamera
	await wait_physics_frames(2)


func _teardown() -> void:
	for action: StringName in MOVE_ACTIONS:
		Input.action_release(action)
	tree().paused = false
	_main.queue_free()
	await tree().process_frame
	GameState.start_run(0)
	GameState.set_guardian_invincible(false)


## Waits [param frames] physics frames of play, picking the first level-up card and closing
## the shop whenever they pause the game (like a player in a hurry).
func _play(frames: int) -> void:
	var main: Main = _main as Main
	for n: int in frames:
		if main.level_up.choosing:
			main.level_up.choose(0)
		if main.interlude.is_open():
			main.interlude.finish()
		await tree().physics_frame


func _hold(actions: Array[StringName], frames: int) -> void:
	for action: StringName in actions:
		Input.action_press(action)
	await wait_physics_frames(frames)
	for action: StringName in actions:
		Input.action_release(action)


func test_scene_structure() -> void:
	await _setup()
	assert_true(_guardian != null, "Guardian node missing")
	assert_true(_camera != null, "FollowCamera missing")
	assert_true(_main.get_node("Arena/WorldEnvironment") is WorldEnvironment, "WorldEnvironment missing")
	var light: DirectionalLight3D = _main.get_node("Arena/MoonLight") as DirectionalLight3D
	assert_true(light != null and not light.shadow_enabled, "moon light missing or casting shadows")
	assert_true(_main.get_node("Arena/Generated/Floor/Ground") is MeshInstance3D, "ground missing")
	var obstacles: Node = _main.get_node("Arena/Generated/Obstacles")
	assert_eq(obstacles.get_child_count(), (_main.get_node("Arena") as Arena).data.obstacles.size(), "obstacle count")
	var aura: MeshInstance3D = _guardian.get_node("Aura") as MeshInstance3D
	var disc: CylinderMesh = aura.mesh as CylinderMesh
	# Base aura + passive; Fury (5 starting allies < 10) is still blending in.
	assert_almost(disc.top_radius, _guardian.aura_radius(), 0.1, "aura disc radius")
	assert_true(disc.top_radius >= _guardian.data.aura_radius - 0.001, "the light has the radius of the data")
	assert_eq(_guardian.hp, _guardian.data.max_hp, "hp from data")
	await _teardown()


func test_a_run_never_starts_paused() -> void:
	tree().paused = true
	await _setup()
	assert_false(tree().paused, "the pause of the run before was kept")
	await _teardown()


func test_guardian_moves_in_eight_directions() -> void:
	await _setup()
	var cases: Array[Array] = [
		[[&"move_right"], Vector2(1, 0)], [[&"move_left"], Vector2(-1, 0)],
		[[&"move_up"], Vector2(0, -1)], [[&"move_down"], Vector2(0, 1)],
		[[&"move_right", &"move_up"], Vector2(1, -1)], [[&"move_left", &"move_up"], Vector2(-1, -1)],
		[[&"move_right", &"move_down"], Vector2(1, 1)], [[&"move_left", &"move_down"], Vector2(-1, 1)],
	]
	for case: Array in cases:
		var actions: Array[StringName] = []
		actions.assign(case[0])
		var expected: Vector2 = (case[1] as Vector2).normalized()
		_guardian.global_position = Vector3.ZERO
		_guardian.velocity = Vector3.ZERO
		await wait_physics_frames(1)
		var start: Vector3 = _guardian.global_position
		await _hold(actions, 30)
		var moved: Vector3 = _guardian.global_position - start
		var moved_2d: Vector2 = Vector2(moved.x, moved.z)
		assert_true(moved_2d.length() > 1.0, "%s: barely moved (%s)" % [actions, moved_2d])
		assert_true(moved_2d.normalized().dot(expected) > 0.99, "%s: wrong direction %s" % [actions, moved_2d])
		var facing: Vector3 = -Basis(Vector3.UP, _guardian.facing_yaw()).z
		assert_true(Vector2(facing.x, facing.z).dot(expected) > 0.9, "%s: not facing movement" % [actions])
		await wait_physics_frames(40)
	await _teardown()


func test_guardian_cannot_leave_arena() -> void:
	await _setup()
	var limit: float = _guardian.arena_half_size
	assert_almost(limit, 30.0, 0.0001, "arena half size")
	var pushes: Array[Array] = [
		[&"move_right", Vector3(limit - 2.0, 0, 0)], [&"move_left", Vector3(-limit + 2.0, 0, 0)],
		[&"move_up", Vector3(0, 0, -limit + 2.0)], [&"move_down", Vector3(0, 0, limit - 2.0)],
	]
	for push: Array in pushes:
		var action: StringName = push[0]
		_guardian.global_position = push[1]
		_guardian.velocity = Vector3.ZERO
		await _hold([action], 90)
		var p: Vector3 = _guardian.global_position
		assert_true(absf(p.x) <= limit and absf(p.z) <= limit, "%s: escaped to %s" % [action, p])
		assert_true(absf(p.x) > limit - 1.0 or absf(p.z) > limit - 1.0, "%s: did not reach the border (%s)" % [action, p])
	await _teardown()


func test_camera_follows_smoothly_at_55_degrees() -> void:
	await _setup()
	assert_almost(rad_to_deg(-_camera.rotation.x), 55.0, 0.01, "camera tilt")
	assert_true(_camera.current, "camera is not current")
	_guardian.global_position = Vector3(10.0, 0.0, 5.0)
	await wait_physics_frames(1)
	# One small step must not jump all the way (smoothing)...
	var before: Vector3 = _camera.focus_point()
	_camera.follow(1.0 / 60.0)
	var after_one: Vector3 = _camera.focus_point()
	var target: Vector3 = Vector3(10.0, 0.0, 5.0)
	assert_true(after_one.distance_to(target) < before.distance_to(target), "camera did not move toward target")
	assert_true(after_one.distance_to(target) > 1.0, "camera snapped instead of smoothing")
	# ...but it must arrive after a couple of seconds.
	for i: int in 180:
		_camera.follow(1.0 / 60.0)
	assert_true(_camera.focus_point().distance_to(target) < 0.05, "camera did not catch up")
	var to_camera: Vector3 = _camera.global_position - _camera.focus_point()
	assert_almost(to_camera.length(), _camera.zoom_distance, 0.01, "camera distance")
	assert_almost(rad_to_deg(asin(to_camera.y / to_camera.length())), 55.0, 0.01, "camera elevation")
	await _teardown()


func test_camera_zoom_eases_toward_target_zoom() -> void:
	await _setup()
	var start: float = _camera.zoom_distance
	_camera.set_target_zoom(start + 10.0)
	_camera.follow(1.0 / 60.0)
	assert_true(_camera.zoom_distance > start and _camera.zoom_distance < start + 10.0, "zoom did not ease")
	for i: int in 600:
		_camera.follow(1.0 / 60.0)
	assert_almost(_camera.zoom_distance, start + 10.0, 0.05, "zoom did not arrive")
	_camera.set_target_zoom(1000.0)
	assert_almost(_camera.target_zoom, _camera.max_zoom, 0.0001, "zoom not clamped")
	await _teardown()


func test_enemies_spawn_and_the_guardian_fights() -> void:
	await _setup()
	GameState.set_guardian_invincible(true)
	var crowd: CrowdManager = _main.get_node("Arena/CrowdManager") as CrowdManager
	assert_true(crowd != null, "CrowdManager missing")
	assert_eq(crowd.guardian, _guardian, "crowd knows the Guardian")
	var killed: Array[int] = [0]
	var on_killed: Callable = func(_t: StringName, _p: Vector3, _inside: bool) -> void: killed[0] += 1
	EventBus.enemy_killed.connect(on_killed)
	await _play(600)
	EventBus.enemy_killed.disconnect(on_killed)
	assert_true(crowd.enemy_count > 0, "the wave manager creates enemies")
	assert_true(killed[0] > 0, "the Zarabatana killed enemies")
	assert_true(crowd.ally_count > 0, "kills gave allies")
	assert_true(crowd.get_multimesh(0).visible_instance_count > 0, "units are drawn")
	await _teardown()


func test_run_starts_with_five_sapos_and_shows_the_crew() -> void:
	await _setup()
	var crowd: CrowdManager = _main.get_node("Arena/CrowdManager") as CrowdManager
	assert_eq(crowd.ally_count, 5, "5 starting allies")
	assert_eq(crowd.legion_force, 5, "force 5")
	var sapo: int = crowd.type_index_of(&"sapo")
	for i: int in crowd.unit_capacity():
		if crowd.is_alive(i) and crowd.get_team(i) == CrowdManager.TEAM_ALLY:
			assert_eq(crowd.get_type_index(i), sapo, "starting allies are Sapos")
	var hud: Hud = _main.get_node("Hud") as Hud
	hud.refresh()
	assert_eq(hud.crew_text(), "5/%d" % crowd.ally_cap, "the patch shows the allies and their limit")
	assert_false(_guardian.fury.unlocked, "Fury is locked at the start of the run")
	assert_false(_guardian.is_furious(), "5 allies at the start: no Fury (needs 15 allies once)")
	assert_false(hud.is_fury_shown(), "HUD does not show Fury at the start")
	await _teardown()


func test_guardian_death_shows_defeat_and_retry_restarts() -> void:
	await _setup()
	GameState.set_guardian_invincible(false)
	var ended: Array[Dictionary] = []
	var on_end: Callable = func(victory: bool, stats: Dictionary) -> void:
		assert_false(victory, "defeat")
		ended.append(stats)
	EventBus.run_ended.connect(on_end)
	# No hit takes more than 30% of the hp: this one is the last.
	_guardian.body_patches.patches = 0
	_guardian.hp = 1.0
	_guardian.take_damage(1000.0)
	EventBus.run_ended.disconnect(on_end)
	assert_eq(ended.size(), 1, "run_ended emitted once")
	if ended.size() == 1:
		for key: String in ["duration_s", "max_force", "conversions", "kills_inside", "kills_outside"]:
			assert_true(ended[0].has(key), "stats has %s" % key)
	var defeat: DefeatScreen = _main.get_node("DefeatScreen") as DefeatScreen
	assert_true(defeat.visible, "defeat screen shown")
	assert_true(tree().paused, "game paused")
	for key: StringName in [&"END_WAVE", &"END_TIME", &"END_MAX_FORCE", &"END_BIGGEST_PURIFICATION", &"END_KILLS", &"END_CONVERSIONS"]:
		assert_true(defeat.stats_text().contains(tr(key)), "the summary has %s" % key)
	var parent: Node = _main.get_parent()
	defeat.press_retry()
	await tree().process_frame
	assert_false(tree().paused, "unpaused")
	var fresh: Main = null
	for child: Node in parent.get_children():
		if child is Main and child != _main and not child.is_queued_for_deletion():
			fresh = child as Main
	assert_true(fresh != null, "a new run started")
	if fresh != null:
		await wait_physics_frames(2)
		var crowd: CrowdManager = fresh.get_node("Arena/CrowdManager") as CrowdManager
		assert_eq(crowd.ally_count, 5, "new run starts with 5 Sapos")
		assert_false(fresh.is_run_over(), "new run is running")
		_main = fresh
	await _teardown()


func test_formations_unlock_at_wave_4_and_escudo_use_is_tracked() -> void:
	await _setup()
	var main: Main = _main as Main
	var crowd: CrowdManager = _main.get_node("Arena/CrowdManager") as CrowdManager
	assert_false(main.formations_unlocked, "formations are locked at wave 1")
	assert_eq(crowd.active_formation().id, &"escudo", "Escudo is the default formation")
	main.cycle_formation(1)
	assert_eq(crowd.active_formation().id, &"escudo", "Q/E do nothing before wave 4")
	main.waves.wave_number = 2
	main.start_next_wave()
	assert_false(main.formations_unlocked, "still locked at wave 3")
	main.waves.wave_number = 3
	main.start_next_wave()
	assert_true(main.formations_unlocked, "unlocked at wave 4")
	assert_true(main.toast.current_text() == tr(&"TOAST_FORMATIONS") or main.toast._waiting.any(func(entry: Array) -> bool: return entry[0] == tr(&"TOAST_FORMATIONS")), "the unlock pop-up shows, after the one of the story")
	main.cycle_formation(1)
	assert_eq(crowd.active_formation().id, &"investida", "E goes to Investida")
	main.cycle_formation(1)
	assert_eq(crowd.active_formation().id, &"cacada", "then Caçada")
	main.cycle_formation(1)
	assert_eq(crowd.active_formation().id, &"escudo", "and back to Escudo")
	main.cycle_formation(-1)
	assert_eq(crowd.active_formation().id, &"cacada", "Q goes back")
	var stats: RunStats = RunStats.new()
	stats.track_formation(&"escudo", 2.0, 3.0)
	assert_false(stats.used_escudo, "2 s in Escudo is under the grace time")
	stats.track_formation(&"escudo", 1.5, 3.0)
	assert_true(stats.used_escudo, "3.5 s in Escudo counts as used")
	stats.free()
	await _teardown()
