extends UnitTest
## CrowdManager: grid queries, conversion, caps, free list, steering and rendering.

const CONFIG: CrowdConfig = preload("res://data/crowd_config.tres")
const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const SAPO: UnitData = preload("res://data/units/sapo.tres")
const MORCEGO: UnitData = preload("res://data/units/morcego.tres")
const DT: float = 1.0 / 60.0
const ALLY: int = CrowdManager.TEAM_ALLY
const ENEMY: int = CrowdManager.TEAM_ENEMY

var _converted: Array[StringName] = []
var _killed_inside: Array[bool] = []


func _make_crowd() -> CrowdManager:
	var crowd: CrowdManager = CrowdManager.new()
	crowd.config = CONFIG
	crowd.arena_data = ARENA
	var types: Array[UnitData] = [SAPO, MORCEGO]
	crowd.unit_types = types
	crowd.setup()
	GameState.start_run(7)
	return crowd


func _on_converted(_unit_type: StringName, _at: Vector3, source: StringName) -> void:
	_converted.append(source)


func _on_killed(_unit_type: StringName, _at: Vector3, inside_aura: bool) -> void:
	_killed_inside.append(inside_aura)


func _random_point(rng: RandomNumberGenerator) -> Vector3:
	return Vector3(rng.randf_range(-29.0, 29.0), 0.0, rng.randf_range(-29.0, 29.0))


func _fill_random(crowd: CrowdManager, rng: RandomNumberGenerator) -> void:
	crowd.set_ally_cap(CONFIG.ally_cap_hard)
	for n: int in CONFIG.ally_cap_hard:
		crowd.spawn_unit(n % 2, ALLY, _random_point(rng))
	for n: int in 200:
		crowd.spawn_unit(n % 2, ENEMY, _random_point(rng))
	crowd.rebuild_grid()


func test_grid_radius_query_matches_brute_force() -> void:
	var crowd: CrowdManager = _make_crowd()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 99
	_fill_random(crowd, rng)
	var out: PackedInt32Array = PackedInt32Array()
	out.resize(crowd.unit_capacity())
	for q: int in 60:
		var center: Vector3 = _random_point(rng)
		var radius: float = rng.randf_range(0.3, 14.0)
		var team: int = q % 2
		var found: int = crowd.get_units_in_radius(center, radius, team, out)
		var grid_set: Dictionary = {}
		for k: int in found:
			grid_set[out[k]] = true
		var brute: Dictionary = {}
		for i: int in crowd.unit_capacity():
			if crowd.is_alive(i) and crowd.get_team(i) == team:
				var p: Vector3 = crowd.get_unit_position(i)
				if Vector2(p.x - center.x, p.z - center.z).length() <= radius:
					brute[i] = true
		assert_eq(grid_set.size(), found, "query %d returned duplicates" % q)
		assert_eq(grid_set.keys().size(), brute.keys().size(), "query %d count (center %s, r %.2f)" % [q, center, radius])
		for i: int in brute:
			assert_true(grid_set.has(i), "query %d missed unit %d" % [q, i])
	crowd.free()


func test_radius_query_respects_output_size() -> void:
	var crowd: CrowdManager = _make_crowd()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	_fill_random(crowd, rng)
	var small: PackedInt32Array = PackedInt32Array()
	small.resize(3)
	assert_eq(crowd.get_units_in_radius(Vector3.ZERO, 100.0, ENEMY, small), 3, "stops at out.size()")
	crowd.free()


func test_get_nearest_matches_brute_force() -> void:
	var crowd: CrowdManager = _make_crowd()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 123
	_fill_random(crowd, rng)
	for q: int in 80:
		var center: Vector3 = _random_point(rng)
		var max_r: float = rng.randf_range(0.5, 40.0)
		var team: int = q % 2
		var got: int = crowd.get_nearest(center, team, max_r)
		var best: int = -1
		var best_d: float = max_r
		for i: int in crowd.unit_capacity():
			if crowd.is_alive(i) and crowd.get_team(i) == team:
				var p: Vector3 = crowd.get_unit_position(i)
				var d: float = Vector2(p.x - center.x, p.z - center.z).length()
				if d < best_d:
					best_d = d
					best = i
		if best < 0:
			assert_eq(got, -1, "query %d should find nothing" % q)
		else:
			assert_true(got >= 0, "query %d found nothing (expected %d at %.2f)" % [q, best, best_d])
			if got >= 0:
				var gp: Vector3 = crowd.get_unit_position(got)
				assert_almost(Vector2(gp.x - center.x, gp.z - center.z).length(), best_d, 0.0001, "query %d distance" % q)
	crowd.free()


func test_conversion_keeps_index_and_changes_team() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.aura_center = Vector3.ZERO
	crowd.aura_radius = 4.0
	_converted.clear()
	EventBus.unit_converted.connect(_on_converted)
	var index: int = crowd.spawn_unit(0, ENEMY, Vector3(2.0, 0.0, 1.0), 3)
	var slot: int = crowd.get_render_slot(index)
	crowd.damage_unit(index, 5.0, ALLY)
	assert_eq(crowd.get_team(index), ENEMY, "still an enemy after partial damage")
	crowd.kill_unit(index, ALLY)
	EventBus.unit_converted.disconnect(_on_converted)
	assert_true(crowd.is_alive(index), "converted unit must stay alive")
	assert_eq(crowd.get_team(index), ALLY, "team after conversion")
	assert_eq(crowd.get_level(index), 1, "level resets to 1")
	assert_almost(crowd.get_hp(index), SAPO.max_hp, 0.0001, "hp reset to UnitData max_hp")
	assert_almost(crowd.get_max_hp(index), SAPO.max_hp, 0.0001, "max_hp from UnitData, no wave bonus")
	assert_eq(crowd.get_render_slot(index), slot, "same MultiMesh slot")
	assert_eq(crowd.ally_count, 1, "ally count")
	assert_eq(crowd.enemy_count, 0, "enemy count")
	assert_eq(crowd.get_flags(index) & CrowdManager.FLAG_CONVERTIBLE, 0, "no longer convertible")
	assert_eq(_converted, [&"aura"] as Array[StringName], "unit_converted emitted once with source aura")
	crowd.free()


func test_kill_outside_aura_frees_slot_and_drops_luz_on_the_ground() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.aura_center = Vector3.ZERO
	crowd.aura_radius = 4.0
	_killed_inside.clear()
	EventBus.enemy_killed.connect(_on_killed)
	var free_before: int = crowd.free_slot_count()
	var index: int = crowd.spawn_unit(1, ENEMY, Vector3(10.0, 0.0, 0.0))
	var luz_before: int = GameState.luz
	crowd.damage_unit(index, 1000.0, ALLY)
	EventBus.enemy_killed.disconnect(_on_killed)
	assert_false(crowd.is_alive(index), "unit must be gone")
	assert_eq(crowd.free_slot_count(), free_before, "slot returned to the free list")
	# Etapa 4: the drop is a pickup on the ground (LuzPickups listens to enemy_killed).
	assert_eq(GameState.luz, luz_before, "no Luz added directly")
	assert_eq(_killed_inside, [false] as Array[bool], "enemy_killed(inside_aura = false)")
	assert_eq(crowd.enemy_count, 0, "enemy count")
	crowd.free()


func test_caps_are_respected() -> void:
	var crowd: CrowdManager = _make_crowd()
	var made_allies: int = 0
	for n: int in CONFIG.ally_cap_base + 30:
		if crowd.spawn_unit(0, ALLY, Vector3(0.0, 0.0, 5.0)) >= 0:
			made_allies += 1
	assert_eq(made_allies, CONFIG.ally_cap_base, "allies limited by the base cap")
	crowd.set_ally_cap(10000)
	assert_eq(crowd.ally_cap, CONFIG.ally_cap_hard, "ally cap never above the hard cap")
	var made_enemies: int = 0
	for n: int in CONFIG.enemy_cap + 40:
		if crowd.spawn_unit(1, ENEMY, Vector3(20.0, 0.0, 0.0)) >= 0:
			made_enemies += 1
	assert_eq(made_enemies, CONFIG.enemy_cap, "enemies limited by the enemy cap")
	assert_eq(crowd.enemy_count, CONFIG.enemy_cap, "enemy count")
	assert_true(crowd.unit_capacity() >= CONFIG.ally_cap_hard + CONFIG.enemy_cap, "capacity covers both caps")
	crowd.free()


func test_with_the_crew_full_a_toy_leaves_only_its_scraps() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.aura_center = Vector3.ZERO
	crowd.aura_radius = 4.0
	crowd.set_ally_cap(4)
	# 2 + 2 of different types: no type has 3 of one level, so no fusion can make room.
	for n: int in 4:
		crowd.spawn_unit(n % 2, ALLY, Vector3(-10.0, 0.0, float(n)))
	var index: int = crowd.spawn_unit(0, ENEMY, Vector3(1.0, 0.0, 0.0))
	var luz_before: int = GameState.luz
	crowd.kill_unit(index, ALLY)
	assert_false(crowd.is_alive(index), "enemy removed when the ally cap is full")
	assert_eq(crowd.ally_count, 4, "ally count unchanged")
	assert_eq(GameState.luz - luz_before, 0, "its Retalhos are on the ground (LuzPickups), nothing goes to the pocket")
	crowd.free()


func test_free_list_reuses_slots_without_growing() -> void:
	var crowd: CrowdManager = _make_crowd()
	var first: int = crowd.spawn_unit(0, ENEMY, Vector3(5.0, 0.0, 5.0))
	crowd.despawn_unit(first)
	var second: int = crowd.spawn_unit(1, ENEMY, Vector3(-5.0, 0.0, 5.0))
	assert_eq(second, first, "freed index is reused")
	crowd.despawn_unit(second)
	var capacity: int = crowd.unit_capacity()
	var positions: PackedVector3Array = crowd.get("_position")
	var size_before: int = positions.size()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	var live: PackedInt32Array = PackedInt32Array()
	for cycle: int in 2000:
		if live.size() < 200 and rng.randf() < 0.6:
			var i: int = crowd.spawn_unit(cycle % 2, ENEMY, _random_point(rng))
			if i >= 0:
				live.append(i)
		elif not live.is_empty():
			var k: int = rng.randi_range(0, live.size() - 1)
			crowd.despawn_unit(live[k])
			live.remove_at(k)
	for i: int in live:
		crowd.despawn_unit(i)
	assert_eq(crowd.alive_count(), 0, "all units removed")
	assert_eq(crowd.free_slot_count(), capacity, "every slot back in the free list")
	var positions_after: PackedVector3Array = crowd.get("_position")
	assert_eq(positions_after.size(), size_before, "arrays did not grow")
	assert_eq(crowd.get_multimesh(0).instance_count, capacity, "MultiMesh size unchanged")
	crowd.free()


func test_kills_during_a_tick_are_resolved_after_it() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.guardian_active = true
	crowd.guardian_position = Vector3.ZERO
	crowd.aura_center = Vector3.ZERO
	crowd.aura_radius = 4.0
	# A ring of allies surrounding one weak enemy inside the aura.
	var enemy: int = crowd.spawn_unit(1, ENEMY, Vector3(2.0, 0.0, 0.0))
	for n: int in 6:
		var a: float = TAU * float(n) / 6.0
		crowd.spawn_unit(0, ALLY, Vector3(2.0 + cos(a) * 1.0, 0.0, sin(a) * 1.0))
	var converted: bool = false
	for t: int in 240:
		crowd.step(DT)
		if crowd.get_team(enemy) == ALLY:
			converted = true
			break
	assert_true(converted, "allies killed the enemy inside the aura and it converted")
	assert_true(crowd.is_alive(enemy), "converted at the same index")
	assert_eq(crowd.ally_count, 7, "ally count after conversion")
	crowd.free()


func test_enemies_chase_the_guardian() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.guardian_active = true
	crowd.guardian_position = Vector3.ZERO
	var walker: int = crowd.spawn_unit(0, ENEMY, Vector3(15.0, 0.0, 3.0))
	var flyer: int = crowd.spawn_unit(1, ENEMY, Vector3(-15.0, 0.0, -3.0))
	for t: int in 60:
		crowd.step(DT)
	var pw: Vector3 = crowd.get_unit_position(walker)
	var pf: Vector3 = crowd.get_unit_position(flyer)
	assert_true(Vector2(pw.x, pw.z).length() < 15.3 - SAPO.move_speed * 0.6, "sapo moved toward the Guardian (%s)" % pw)
	assert_true(Vector2(pf.x, pf.z).length() < 15.3 - MORCEGO.move_speed * 0.6, "morcego moved toward the Guardian (%s)" % pf)
	assert_true(pf.y > pw.y + 0.5, "morcego flies above the sapo")
	assert_eq(crowd.get_target(walker), CrowdManager.TARGET_GUARDIAN, "target is the Guardian")
	crowd.free()


func test_enemies_prefer_a_closer_ally() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.guardian_active = true
	crowd.guardian_position = Vector3.ZERO
	var enemy: int = crowd.spawn_unit(0, ENEMY, Vector3(20.0, 0.0, 0.0))
	var ally: int = crowd.spawn_unit(0, ALLY, Vector3(16.0, 0.0, 0.0))
	for t: int in 20:
		crowd.step(DT)
	assert_eq(crowd.get_target(enemy), ally, "enemy targets the nearer ally")
	crowd.free()


func test_ground_units_stay_out_of_obstacles() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.guardian_active = true
	var rock: ArenaObstacle = ARENA.obstacles[0]
	# The Guardian stands behind the rock, so the enemies must walk around it.
	var behind: Vector2 = rock.center + rock.center.normalized() * (rock.radius + 4.0)
	crowd.guardian_position = Vector3(behind.x, 0.0, behind.y)
	var front: Vector2 = rock.center - rock.center.normalized() * (rock.radius + 4.0)
	for n: int in 40:
		crowd.spawn_unit(0, ENEMY, Vector3(front.x + float(n % 8) * 0.3, 0.0, front.y + float(n) * 0.05))
	var worst: float = 1000.0
	for t: int in 240:
		crowd.step(DT)
		for i: int in crowd.unit_capacity():
			if not crowd.is_alive(i):
				continue
			var p: Vector3 = crowd.get_unit_position(i)
			for obstacle: ArenaObstacle in ARENA.obstacles:
				var gap: float = Vector2(p.x, p.z).distance_to(obstacle.center) - obstacle.radius - SAPO.body_radius
				worst = minf(worst, gap)
	assert_true(worst > -0.05, "a unit went %.2f m inside a rock or log" % -worst)
	crowd.free()


func test_separation_spreads_stacked_units() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.guardian_active = false
	var spot: Vector3 = Vector3(5.0, 0.0, -5.0)
	for n: int in 30:
		crowd.spawn_unit(0, ALLY, spot)
	for t: int in 180:
		crowd.step(DT)
	var closest: float = 1000.0
	var alive: PackedInt32Array = PackedInt32Array()
	for i: int in crowd.unit_capacity():
		if crowd.is_alive(i):
			alive.append(i)
	for a: int in alive.size():
		for b: int in range(a + 1, alive.size()):
			var pa: Vector3 = crowd.get_unit_position(alive[a])
			var pb: Vector3 = crowd.get_unit_position(alive[b])
			closest = minf(closest, Vector2(pa.x - pb.x, pa.z - pb.z).length())
	assert_true(closest > SAPO.separation_radius, "units still stacked (closest pair %.2f m)" % closest)
	crowd.free()


func test_units_stay_inside_the_arena() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.guardian_active = true
	crowd.guardian_position = Vector3(29.9, 0.0, 29.9)
	for n: int in 20:
		crowd.spawn_unit(n % 2, ENEMY, Vector3(40.0, 0.0, float(n) - 10.0))
	for t: int in 120:
		crowd.step(DT)
	for i: int in crowd.unit_capacity():
		if crowd.is_alive(i):
			var p: Vector3 = crowd.get_unit_position(i)
			assert_true(absf(p.x) <= ARENA.half_size() and absf(p.z) <= ARENA.half_size(), "unit %d outside at %s" % [i, p])
	crowd.free()


func test_render_buffer_holds_team_colours() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.aura_center = Vector3.ZERO
	crowd.aura_radius = 4.0
	var enemy: int = crowd.spawn_unit(0, ENEMY, Vector3(1.0, 0.0, 0.0))
	var other: int = crowd.spawn_unit(0, ENEMY, Vector3(12.0, 0.0, 0.0))
	crowd.step(DT)
	var mm: MultiMesh = crowd.get_multimesh(0)
	assert_eq(mm.visible_instance_count, 2, "visible instances")
	var buf: PackedFloat32Array = mm.buffer
	var o: int = crowd.get_render_slot(enemy) * CrowdManager.FLOATS_PER_INSTANCE
	assert_almost(buf[o + 12], SAPO.base_color.r, 0.001, "enemy colour red")
	assert_almost(buf[o + 17], 1.0, 0.001, "enemy flag in custom data")
	var p: Vector3 = crowd.get_unit_position(enemy)
	assert_almost(buf[o + 3], p.x, 0.001, "instance x")
	assert_almost(buf[o + 11], p.z, 0.001, "instance z")
	crowd.kill_unit(enemy, ALLY)
	crowd.step(DT)
	buf = mm.buffer
	assert_almost(buf[o + 12], CONFIG.ally_color.r, 0.001, "ally colour after conversion")
	assert_almost(buf[o + 17], 0.0, 0.001, "ally flag after conversion")
	crowd.despawn_unit(enemy)
	crowd.step(DT)
	buf = mm.buffer
	assert_eq(mm.visible_instance_count, 1, "a unit that leaves costs no triangle")
	assert_eq(crowd.get_render_slot(other), 0, "the last unit takes the place that was left")
	assert_almost(buf[3], crowd.get_unit_position(other).x, 0.001, "and is drawn where it stands")
	assert_almost(buf[0], 1.0, 0.001, "in its size")
	crowd.free()


func test_level_scales_the_unit() -> void:
	var crowd: CrowdManager = _make_crowd()
	var index: int = crowd.spawn_unit(0, ENEMY, Vector3(10.0, 0.0, 10.0), 3)
	crowd.step(DT)
	var buf: PackedFloat32Array = crowd.get_multimesh(0).buffer
	var o: int = crowd.get_render_slot(index) * CrowdManager.FLOATS_PER_INSTANCE
	assert_almost(buf[o], 1.0 + CONFIG.size_per_level * 2.0, 0.0001, "level 3 is +50% size")
	crowd.free()


func test_wave_spawns_are_deterministic_with_the_seed() -> void:
	var wave_set: WaveSet = preload("res://data/waves/wave_set.tres")
	var runs: Array[PackedVector3Array] = []
	for run: int in 2:
		var crowd: CrowdManager = _make_crowd()
		GameState.start_run(4242)
		var waves: WaveManager = WaveManager.new()
		waves.wave_set = wave_set
		waves.crowd = crowd
		waves.arena_data = ARENA
		waves.start_wave(1)
		var spots: PackedVector3Array = PackedVector3Array()
		for n: int in 20:
			var i: int = waves.spawn_one()
			if i >= 0:
				spots.append(crowd.get_unit_position(i) * Vector3(1, 0, 1) + Vector3(0, crowd.get_type_index(i), 0))
		runs.append(spots)
		waves.free()
		crowd.free()
	assert_eq(runs[0].size(), 20, "spawned 20 enemies")
	assert_eq(runs[0], runs[1], "same seed, same spawns")


func test_no_forbidden_nodes_for_common_units() -> void:
	# CLAUDE.md section 5: no physics bodies, areas or navigation for common units.
	var forbidden: PackedStringArray = ["RigidBody3D", "Area3D", "NavigationAgent3D", "AnimationPlayer", "AnimationTree", "Skeleton3D"]
	var files: PackedStringArray = _gd_files("res://scripts")
	assert_true(files.size() > 5, "found scripts to scan")
	for path: String in files:
		var text: String = FileAccess.get_file_as_string(path)
		for word: String in forbidden:
			assert_false(text.contains(word), "%s uses %s" % [path, word])
		if not path.ends_with("guardian.gd"):
			assert_false(text.contains("CharacterBody3D"), "%s uses CharacterBody3D (only the Guardian may)" % path)
	var crowd_text: String = FileAccess.get_file_as_string("res://scripts/systems/crowd_manager.gd")
	assert_false(crowd_text.contains("Timer"), "CrowdManager must not use Timers")


func _gd_files(dir_path: String) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for file_name: String in DirAccess.get_files_at(dir_path):
		if file_name.ends_with(".gd"):
			result.append(dir_path.path_join(file_name))
	for sub: String in DirAccess.get_directories_at(dir_path):
		result.append_array(_gd_files(dir_path.path_join(sub)))
	return result
