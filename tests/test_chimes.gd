extends UnitTest
## Grande Atualização, section 3: the Relógio and the 8 Badaladas.

const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const COMMON: GuardianData = preload("res://data/guardians/ibere.tres")
const HOLEY: GuardianData = preload("res://data/guardians/jaci.tres")
const CHIMES: ChimeConfig = preload("res://data/chime_config.tres")
const JUMP: HazardData = preload("res://data/hazards/salto_da_elite.tres")
const ENEMY: int = CrowdManager.TEAM_ENEMY
const ALLY: int = CrowdManager.TEAM_ALLY
const DT: float = 1.0 / 60.0

var _main: Main
var _fallen: int = 0


func _play(sock: GuardianData) -> void:
	GameState.choose_run(GameState.RunKind.FREE)
	GameState.chosen_guardian = sock
	GameState.chosen_weapon = null
	GameState.chosen_mode = null
	_main = MAIN_SCENE.instantiate() as Main
	runner.add_child(_main)
	await runner.get_tree().process_frame
	for node: Node in [_main, _main.waves, _main.arena.crowd, _main.guardian, _main.guardian.weapons, _main.threats, _main.hazards, _main.ability, _main.chime] as Array[Node]:
		node.set_physics_process(false)
	_main.guardian.global_position = Vector3(0.0, 0.0, 6.0)


func _leave() -> void:
	_main.free()
	runner.get_tree().paused = false
	GameState.chosen_guardian = null
	GameState.chosen_chime = null
	GameState.stats.clear()


func _enemy(offset: Vector3) -> int:
	return _main.arena.crowd.spawn_unit(5, ENEMY, _main.guardian.global_position + offset)


func _ring(id: String) -> void:
	_main.chime.wear(load("res://data/chimes/%s.tres" % id) as ChimeData)
	_main.chime.marks = float(CHIMES.marks)
	assert_true(_main.chime.use(), "%s rings" % id)


func _tick(seconds: float) -> void:
	for k: int in ceili(seconds / DT):
		_main.guardian._physics_process(DT)
		_main.arena.crowd.step(DT)
		_main.chime.step(DT)


func test_the_clock_fills_with_what_the_player_does() -> void:
	await _play(COMMON)
	var chime: ChimeSystem = _main.chime
	assert_eq([CHIMES.marks, chime.marks], [12, 0.0], "12 marks, empty at the start")
	EventBus.unit_converted.emit(&"sapo", Vector3.ZERO, &"aura")
	var freed: float = chime.marks
	assert_true(freed > 0.0, "a toy set free")
	chime.count_dodge(Vector3.ZERO)
	assert_almost(chime.marks - freed, CHIMES.per_dodge, 0.001, "a dodge at the last instant")
	var before: float = chime.marks
	EventBus.trick_landed.emit(&"chule", CHIMES.several - 1)
	assert_almost(chime.marks, before, 0.001, "a Truque that hits few does not count")
	EventBus.trick_landed.emit(&"chule", CHIMES.several)
	assert_almost(chime.marks - before, CHIMES.per_trick, 0.001, "one that hits several does")
	before = chime.marks
	chime._on_elite_defeated(&"sapo", Vector3.ZERO)
	assert_almost(chime.marks - before, CHIMES.per_elite, 0.001, "an elite")
	EventBus.wave_ended.emit(1)
	assert_true(chime.marks >= before, "it keeps its marks between waves")
	_leave()


func test_the_player_chooses_when_it_rings_and_it_starts_again() -> void:
	await _play(COMMON)
	assert_false(_main.chime.use(), "not before midnight")
	_main.chime.fill(100.0)
	assert_almost(_main.chime.marks, 12.0, 0.001, "never above 12")
	assert_true(_main.chime.is_ready(), "midnight: ready, and it waits for the player")
	assert_true(_main.chime.use(), "rings")
	assert_almost(_main.chime.marks, 0.0, 0.001, "from zero again")
	_main.chime.fill(3.0)
	assert_almost(_main.chime.marks, 0.0, 0.001, "it rests meanwhile")
	_tick(_main.chime.duration() + 0.1)
	assert_true(_main.chime.active_left <= 0.0, "over")
	_leave()


func test_clock_speed_fills_it_faster() -> void:
	await _play(COMMON)
	GameState.stats.set_source(&"test:clock", [StatModifierData.make(StatModifierData.Stat.CLOCK_SPEED, 0.5)] as Array[StatModifierData])
	_main.chime.fill(2.0)
	assert_almost(_main.chime.marks, 3.0, 0.001, "+50%")
	_leave()


## No Badalada costs an ally, for any sock, and everything goes back to normal.
func test_all_eight_run_with_and_without_a_crew() -> void:
	EventBus.ally_died.connect(_on_fallen)
	for sock: GuardianData in [COMMON, HOLEY] as Array[GuardianData]:
		await _play(sock)
		GameState.set_guardian_invincible(true)
		var crowd: CrowdManager = _main.arena.crowd
		for chime: ChimeData in CHIMES.chimes:
			crowd.despawn_team(ENEMY)
			for k: int in 20:
				_enemy(Vector3(2.0 + float(k % 5), 0.0, floorf(float(k) * 0.2) - 1.5))
			crowd.rebuild_grid()
			_fallen = 0
			var allies: int = crowd.ally_count
			_ring(String(chime.id))
			_tick(1.0)
			assert_true(crowd.ally_count + _fallen >= allies, "%s costs nobody" % chime.id)
			_main.chime.end_wave()
			assert_true(crowd.ally_count + _fallen >= allies, "%s: nobody left" % chime.id)
			assert_false(crowd.enemies_frozen or _main.hazards.frozen, "%s: time goes on" % chime.id)
			assert_almost(crowd.crew_factor * crowd.weapon_growth * crowd.weapon_factor, 1.0, 0.001, "%s: normal strength" % chime.id)
		GameState.set_guardian_invincible(false)
		_leave()
	EventBus.ally_died.disconnect(_on_fallen)


## Allies the enemies beat meanwhile.
func _on_fallen(_unit_type: StringName, _position: Vector3) -> void:
	_fallen += 1


func test_giant_crew_and_giant_weapons() -> void:
	await _play(COMMON)
	_ring("turma_gigante")
	assert_almost(_main.arena.crowd.crew_factor, 2.0, 0.001, "double damage")
	_leave()
	await _play(HOLEY)
	var before: float = _main.guardian.weapons.damage_multiplier()
	_ring("turma_gigante")
	assert_almost(_main.guardian.weapons.damage_multiplier(), before * 2.0, 0.001, "without a crew the weapons grow")
	_leave()


func test_time_stops_for_enemies_and_marks() -> void:
	await _play(COMMON)
	var crowd: CrowdManager = _main.arena.crowd
	var enemy: int = _enemy(Vector3(9.0, 0.0, 0.0))
	crowd.rebuild_grid()
	_ring("tempo_parado")
	var from: Vector3 = crowd.get_unit_position(enemy)
	_main.hazards.mark(JUMP, _main.guardian.global_position)
	for k: int in 120:
		crowd.step(DT)
		_main.chime.step(DT)
		_main.hazards._physics_process(DT)
	assert_true(crowd.get_unit_position(enemy).distance_to(from) < 0.05, "the enemy stands still")
	assert_almost(_main.guardian.hp, _main.guardian.max_hp(), 0.001, "the mark does not strike")
	assert_true(_main.hazards.is_marked(_main.guardian.global_position), "but it is still there to be seen")
	_leave()


func test_tantrum_makes_her_giant_and_safe() -> void:
	await _play(COMMON)
	_ring("birra")
	var near: int = _enemy(Vector3(2.0, 0.0, 0.0))
	var crowd: CrowdManager = _main.arena.crowd
	crowd.rebuild_grid()
	_main.guardian.take_damage(50.0)
	assert_almost(_main.guardian.hp, _main.guardian.max_hp(), 0.001, "nothing hurts her")
	_tick(1.0)
	assert_true(not crowd.is_alive(near) or crowd.get_team(near) == ALLY or crowd.get_hp(near) < crowd.get_max_hp(near), "the stomps hurt")
	_leave()


func test_toys_of_the_chest_leave_with_the_wave() -> void:
	await _play(COMMON)
	var crowd: CrowdManager = _main.arena.crowd
	var before: int = crowd.ally_count
	_ring("bau_virado")
	_tick(5.1)
	assert_true(crowd.ally_count > before + 5, "visitors (%d)" % (crowd.ally_count - before))
	_main.chime.end_wave()
	assert_eq(crowd.ally_count, before, "they go home with the end of the wave")
	_leave()


func test_the_lights_free_the_weak_ones_everywhere() -> void:
	await _play(HOLEY)
	var crowd: CrowdManager = _main.arena.crowd
	var weak: int = _enemy(Vector3(14.0, 0.0, 0.0))
	crowd.damage_unit(weak, crowd.get_max_hp(weak) * 0.75, ALLY)
	crowd.rebuild_grid()
	_ring("luz_acesa")
	_tick(0.4)
	assert_false(crowd.is_alive(weak), "free, far away")
	assert_eq(_main.freed.count, 2, "each one counts twice for the holey sock")
	_leave()


func test_the_other_four_open_with_a_victory_of_each_sock() -> void:
	SaveSystem.reset_progress()
	for chime: ChimeData in CHIMES.chimes:
		assert_eq(SaveSystem.is_chime_open(chime), chime.unlock_sock == &"", "%s" % chime.id)
	SaveSystem.win_night(1, &"bebe")
	for chime: ChimeData in CHIMES.chimes:
		assert_eq(SaveSystem.is_chime_open(chime), chime.unlock_sock == &"" or chime.unlock_sock == &"bebe", "%s after the victory" % chime.id)
	SaveSystem.reset_progress()


## The drawings of the event stay below the marks of the attacks.
func test_the_event_never_covers_a_mark() -> void:
	assert_true(Strikes.PRIORITY < 4, "drawings below the marks")
	await _play(COMMON)
	_ring("parada_militar")
	_tick(0.3)
	for node: Node in _main.effects.get_children():
		# Numbers are to be read: they stay over everything.
		if node != _main.effects.damage_numbers and node is GeometryInstance3D and (node as GeometryInstance3D).material_override != null:
			assert_true((node as GeometryInstance3D).material_override.render_priority < 4, "%s below the marks" % node.name)
	_leave()
