extends UnitTest
## Data resources load with the values the stage asks for.


func test_ibere_guardian_data() -> void:
	var data: GuardianData = load("res://data/guardians/ibere.tres") as GuardianData
	assert_true(data != null, "ibere.tres is not a GuardianData")
	if data == null:
		return
	assert_eq(data.id, &"ibere", "id")
	assert_almost(data.max_hp, 42.0, 0.0001, "max_hp")
	assert_almost(data.aura_radius, 4.6, 0.0001, "aura_radius")
	assert_true(data.move_speed > 0.0, "move_speed")
	assert_ne(tr(data.display_name_key), String(data.display_name_key), "display name key not translated")


func test_arena_data_obstacles_are_valid_circles() -> void:
	var arena: ArenaData = load("res://data/arenas/arena_default.tres") as ArenaData
	assert_true(arena != null, "arena_default.tres is not an ArenaData")
	if arena == null:
		return
	assert_almost(arena.size, 60.0, 0.0001, "arena size")
	assert_true(arena.obstacles.size() >= 4, "too few obstacles")
	var kinds: Dictionary = {}
	for obstacle: ArenaObstacle in arena.obstacles:
		assert_true(obstacle != null, "null obstacle")
		if obstacle == null:
			continue
		kinds[obstacle.kind] = true
		assert_true(obstacle.radius > 0.0, "radius")
		var reach: float = maxf(absf(obstacle.center.x), absf(obstacle.center.y)) + obstacle.radius
		assert_true(reach < arena.half_size(), "obstacle at %s leaves the arena" % obstacle.center)
		# Keep the spawn point (centre) free.
		assert_true(obstacle.center.length() - obstacle.radius > 3.0, "obstacle at %s blocks the spawn" % obstacle.center)
	assert_true(kinds.has(ArenaObstacle.Kind.ROCK), "no rocks")
	assert_true(kinds.has(ArenaObstacle.Kind.LOG), "no logs")
