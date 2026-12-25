extends UnitTest
## Grande Atualização, section 2: the 8 Truques, their upgrades and how they are unlocked.

const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const COMMON: GuardianData = preload("res://data/guardians/ibere.tres")
const GENERAL: GuardianData = preload("res://data/guardians/general.tres")
const HOLEY: GuardianData = preload("res://data/guardians/jaci.tres")
const BABY: GuardianData = preload("res://data/guardians/bebe.tres")
const JUMP: HazardData = preload("res://data/hazards/salto_da_elite.tres")
const ENEMY: int = CrowdManager.TEAM_ENEMY
const ALLY: int = CrowdManager.TEAM_ALLY
const DT: float = 1.0 / 60.0

var _main: Main
var _fallen: int = 0


func _play(sock: GuardianData, trick: TrickData) -> void:
	GameState.choose_run(GameState.RunKind.FREE)
	GameState.chosen_guardian = sock
	GameState.chosen_weapon = null
	GameState.chosen_mode = null
	GameState.chosen_trick = trick
	_main = MAIN_SCENE.instantiate() as Main
	runner.add_child(_main)
	await runner.get_tree().process_frame
	for node: Node in [_main, _main.waves, _main.arena.crowd, _main.guardian, _main.guardian.weapons, _main.threats, _main.hazards, _main.ability, _main.chime] as Array[Node]:
		node.set_physics_process(false)
	_main.guardian.global_position = Vector3(0.0, 0.0, 6.0)
	_main.arena.crowd.guardian_forward = Vector2(1.0, 0.0)


func _leave() -> void:
	_main.free()
	runner.get_tree().paused = false
	GameState.chosen_guardian = null
	GameState.chosen_trick = null
	GameState.stats.clear()


func _enemy(offset: Vector3) -> int:
	return _main.arena.crowd.spawn_unit(5, ENEMY, _main.guardian.global_position + offset)


func _tick(seconds: float) -> void:
	for k: int in ceili(seconds / DT):
		_main.guardian._physics_process(DT)
		_main.arena.crowd.step(DT)
		_main.ability.step(DT)


func _learn(id: StringName) -> void:
	var trick: TrickData = _main.ability.original()
	for upgrade: TrickUpgradeData in trick.first_upgrades + trick.second_upgrades:
		if upgrade.id == id:
			_main.ability.learn(upgrade)
			return
	fail("no upgrade %s" % id)


func _lost(index: int) -> float:
	var crowd: CrowdManager = _main.arena.crowd
	return crowd.get_max_hp(index) - crowd.get_hp(index) if crowd.is_alive(index) and crowd.get_team(index) == ENEMY else INF


func test_the_first_truque_is_free_and_wave_10_opens_the_second() -> void:
	SaveSystem.reset_progress()
	for sock: GuardianData in [COMMON, GENERAL, HOLEY, BABY] as Array[GuardianData]:
		assert_true(SaveSystem.is_trick_open(sock, sock.tricks[0]), "%s: the first one" % sock.id)
		assert_false(SaveSystem.is_trick_open(sock, sock.tricks[1]), "%s: the second one waits" % sock.id)
	SaveSystem.reach_wave(&"bebe", GameState.TRICKS.unlock_wave - 1)
	assert_false(SaveSystem.is_trick_open(BABY, BABY.tricks[1]), "one wave less is not enough")
	SaveSystem.reach_wave(&"bebe", GameState.TRICKS.unlock_wave)
	assert_eq(GameState.TRICKS.unlock_wave, 10, "wave 10")
	assert_true(SaveSystem.is_trick_open(BABY, BABY.tricks[1]), "open")
	assert_false(SaveSystem.is_trick_open(COMMON, COMMON.tricks[1]), "only for that sock")
	SaveSystem.reset_progress()


func test_chule_stuns_and_cuts_the_weak_ones() -> void:
	await _play(COMMON, COMMON.tricks[0])
	var crowd: CrowdManager = _main.arena.crowd
	var strong: int = _enemy(Vector3(3.0, 0.0, 0.0))
	var weak: int = _enemy(Vector3(3.0, 0.0, 1.0))
	crowd.damage_unit(weak, crowd.get_max_hp(weak) * 0.8, ALLY)
	crowd.rebuild_grid()
	assert_true(_main.ability.use(), "used")
	assert_false(_main.ability.use(), "recharging")
	_tick(0.5)
	assert_eq(crowd.get_team(weak), ALLY, "below 30% the thread is cut, far from the light too")
	assert_true(crowd.status_left(strong, CrowdManager.Status.STUN) > 0.0, "the others are stunned")
	_tick(COMMON.tricks[0].cooldown)
	assert_true(_main.ability.is_ready(), "ready again")
	_leave()


func test_elastico_throws_her_ahead_through_everybody() -> void:
	SaveSystem.unlock_everything()
	await _play(COMMON, COMMON.tricks[1])
	var trick: StretchTrick = _main.ability.data() as StretchTrick
	assert_true(trick != null, "the second Truque of the common sock")
	var from: Vector3 = _main.guardian.global_position
	var hit: int = _enemy(Vector3(3.5, 0.0, 0.0))
	var aside: int = _enemy(Vector3(3.5, 0.0, 6.0))
	_main.arena.crowd.rebuild_grid()
	_main.ability.use()
	_tick(trick.duration + 0.05)
	assert_almost(_main.guardian.global_position.x - from.x, trick.distance, 0.7, "metres away")
	assert_true(_lost(hit) > 0.0, "whoever was in the way is hurt")
	assert_almost(_lost(aside), 0.0, 0.001, "the one aside is not")
	SaveSystem.reset_progress()
	_leave()


func test_atacar_and_trincheira_use_the_army() -> void:
	SaveSystem.unlock_everything()
	for trick: TrickData in GENERAL.tricks:
		await _play(GENERAL, trick)
		var crowd: CrowdManager = _main.arena.crowd
		for k: int in 24:
			crowd.spawn_unit(0, ALLY, _main.guardian.global_position + Vector3(-1.0 + 0.2 * float(k % 5), 0.0, -2.4 + 0.2 * float(k)))
		_fallen = 0
		EventBus.ally_died.connect(_on_fallen)
		var allies: int = crowd.ally_count
		var enemies: Array[int] = [_enemy(Vector3(4.0, 0.0, 0.0)), _enemy(Vector3(4.2, 0.0, 1.5))]
		crowd.rebuild_grid()
		_main.ability.use()
		_tick(trick.duration + 0.1)
		assert_true(_main.ability.last_hits >= 1, "%s hits (%d)" % [trick.id, _main.ability.last_hits])
		assert_true(_lost(enemies[0]) > 0.0 or _lost(enemies[1]) > 0.0, "%s hurts" % trick.id)
		assert_true(crowd.ally_count + _fallen >= allies, "%s costs nobody" % trick.id)
		EventBus.ally_died.disconnect(_on_fallen)
		_leave()
	SaveSystem.reset_progress()


func test_puxao_gathers_them_and_the_shots_are_stronger() -> void:
	await _play(HOLEY, HOLEY.tricks[0])
	var crowd: CrowdManager = _main.arena.crowd
	var trick: PullTrick = _main.ability.data() as PullTrick
	var some: Array[int] = [_enemy(Vector3(5.0, 0.0, 0.0)), _enemy(Vector3(-4.0, 0.0, 2.0)), _enemy(Vector3(0.0, 0.0, -5.0))]
	crowd.rebuild_grid()
	var usual: float = _main.guardian.weapons.damage_multiplier()
	_main.ability.use()
	assert_almost(_main.guardian.weapons.damage_multiplier(), usual * trick.shots_factor, 0.001, "double damage")
	_tick(trick.pull_seconds + 0.1)
	for a: int in some:
		assert_true(crowd.get_unit_position(a).distance_to(crowd.get_unit_position(some[0])) < 2.6, "together")
	_tick(trick.duration)
	assert_almost(_main.guardian.weapons.damage_multiplier(), usual, 0.001, "over")
	_leave()


func test_linha_solta_cuts_whoever_is_inside_the_circle() -> void:
	SaveSystem.unlock_everything()
	await _play(HOLEY, HOLEY.tricks[1])
	var crowd: CrowdManager = _main.arena.crowd
	var center: Vector3 = _main.guardian.global_position
	var inside: int = _enemy(Vector3(0.3, 0.0, 0.0))
	var outside: int = _enemy(Vector3(6.0, 0.0, 0.0))
	crowd.rebuild_grid()
	_main.guardian.global_position = center + Vector3(2.0, 0.0, 0.0)
	_main.ability.use()
	for k: int in 130:
		var a: float = float(k) * TAU / 120.0
		_main.guardian.global_position = center + Vector3(cos(a), 0.0, sin(a)) * 2.0
		_main.ability.step(DT)
	assert_true(_main.ability.active_left <= 0.0, "it closed by itself when she crossed it")
	assert_false(crowd.is_alive(inside), "the one inside lost its thread and went home")
	assert_true(crowd.is_alive(outside), "the one outside stays")
	assert_eq(_main.freed.count, 1, "counted for her weapons")
	SaveSystem.reset_progress()
	_leave()


func test_cambalhota_through_an_attack_is_ready_again() -> void:
	await _play(BABY, BABY.tricks[0])
	var from: Vector3 = _main.guardian.global_position
	_main.ability.use()
	_main.guardian.take_damage(50.0)
	assert_almost(_main.guardian.hp, _main.guardian.max_hp(), 0.001, "nothing hurts her meanwhile")
	_tick(BABY.tricks[0].duration + 0.05)
	assert_true(from.distance_to(_main.guardian.global_position) > 3.0, "metres away")
	assert_false(_main.ability.is_ready(), "recharging")
	_main.ability.cooldown_left = 0.01
	_tick(0.05)
	assert_true(_main.ability.is_ready(), "the recharge is over")
	_main.hazards.mark(JUMP, _main.guardian.global_position)
	_main.ability.use()
	_tick(BABY.tricks[0].duration + 0.05)
	assert_true(_main.ability.is_ready(), "she rolled out of an attack: ready at once")
	_leave()


func test_chupeta_bomba_calls_them_and_explodes() -> void:
	SaveSystem.unlock_everything()
	await _play(BABY, BABY.tricks[1])
	var trick: LureTrick = _main.ability.data() as LureTrick
	var enemies: Array[int] = [_enemy(Vector3(trick.distance + 5.0, 0.0, 0.0)), _enemy(Vector3(trick.distance, 0.0, 5.0))]
	_main.arena.crowd.rebuild_grid()
	_main.ability.use()
	_tick(trick.duration + 0.05)
	for j: int in enemies:
		assert_true(_lost(j) >= trick.damage * 0.9, "it came and was hurt (%.1f)" % _lost(j))
	SaveSystem.reset_progress()
	_leave()


## Every upgrade, alone, plays to the end with enemies around: no error, no ally lost.
func test_every_upgrade_runs() -> void:
	SaveSystem.unlock_everything()
	EventBus.ally_died.connect(_on_fallen)
	for sock: GuardianData in [COMMON, GENERAL, HOLEY, BABY] as Array[GuardianData]:
		await _play(sock, null)
		GameState.set_guardian_invincible(true)
		var crowd: CrowdManager = _main.arena.crowd
		for trick: TrickData in sock.tricks:
			for upgrade: TrickUpgradeData in trick.first_upgrades + trick.second_upgrades:
				crowd.despawn_team(ENEMY)
				_main.ability.wear(trick)
				_learn(upgrade.id)
				for k: int in 16:
					_enemy(Vector3(1.5 + float(k % 4), 0.0, floorf(float(k) * 0.25) - 1.5))
				crowd.rebuild_grid()
				_fallen = 0
				var allies: int = crowd.ally_count
				assert_true(_main.ability.use(), "%s starts" % upgrade.id)
				_tick(_main.ability.data().duration + 0.1)
				assert_true(crowd.ally_count + _fallen >= allies, "%s costs no ally" % upgrade.id)
				assert_true(_main.ability.active_left <= 2.1, "%s ends" % upgrade.id)
				_main.ability.cancel()
		GameState.set_guardian_invincible(false)
		_leave()
	EventBus.ally_died.disconnect(_on_fallen)
	SaveSystem.reset_progress()


## Allies the enemies beat meanwhile.
func _on_fallen(_unit_type: StringName, _position: Vector3) -> void:
	_fallen += 1


func test_the_original_never_changes() -> void:
	await _play(COMMON, COMMON.tricks[0])
	var before: float = COMMON.tricks[0].duration
	for upgrade: TrickUpgradeData in COMMON.tricks[0].first_upgrades:
		_main.ability.learn(upgrade)
	assert_almost(COMMON.tricks[0].duration, before, 0.001, "the run plays with a copy")
	_leave()


func test_the_upgrades_come_before_waves_4_and_8() -> void:
	await _play(COMMON, COMMON.tricks[0])
	assert_eq([GameState.TRICKS.first_upgrade_wave, GameState.TRICKS.second_upgrade_wave], [4, 8], "waves 4 and 8")
	for wave: int in range(1, 16):
		var pair: int = _main.ability.upgrades_for(wave).size()
		assert_eq(pair, 2 if wave == 4 or wave == 8 else 0, "wave %d" % wave)
	assert_true(_main.trick_screen.open_for(_main.ability, 4), "the screen opens")
	_main.trick_screen.choose(1)
	assert_eq(_main.ability.learned[0], COMMON.tricks[0].first_upgrades[1], "the one chosen")
	assert_false(_main.trick_screen.visible, "closed")
	assert_true(_main.ability.upgrades_for(4).is_empty(), "only once")
	assert_eq(_main.ability.upgrades_for(8), COMMON.tricks[0].second_upgrades, "then the second pair")
	_leave()
