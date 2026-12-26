extends UnitTest
## Etapa 6, blocks 9-11: Boitatá, the Cuca (cauldrons, mirror army) and the sunrise.

const CONFIG: CrowdConfig = preload("res://data/crowd_config.tres")
const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const WAVES: WaveSet = preload("res://data/waves/wave_set.tres")
const BOITATA: SerpentBossData = preload("res://data/bosses/boitata.tres")
const CUCA: CucaBossData = preload("res://data/bosses/cuca.tres")
const GUARDIAN_SCENE: PackedScene = preload("res://scenes/main/guardian.tscn")
const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const DT: float = 1.0 / 60.0
const ALLY: int = CrowdManager.TEAM_ALLY
const ENEMY: int = CrowdManager.TEAM_ENEMY
const T_SAPO: int = 0
const T_ONCA: int = 1

var _crowd: CrowdManager
var _guardian: Guardian
var _projectiles: ProjectileSystem
var _boss: Boss


func _begin(data: BossData, at: Vector3) -> void:
	GameState.start_run(77)
	_crowd = CrowdManager.new()
	_crowd.config = CONFIG
	_crowd.arena_data = ARENA
	_crowd.unit_types = [preload("res://data/units/sapo.tres"), preload("res://data/units/onca.tres")] as Array[UnitData]
	_crowd.setup()
	_guardian = GUARDIAN_SCENE.instantiate() as Guardian
	runner.add_child(_guardian)
	_guardian.set_physics_process(false)
	_guardian.weapons.set_physics_process(false)
	_guardian.crowd = _crowd
	_crowd.guardian = _guardian
	_projectiles = ProjectileSystem.new()
	runner.add_child(_projectiles)
	_projectiles.set_physics_process(false)
	_projectiles.crowd = _crowd
	_projectiles.guardian = _guardian
	_crowd.projectiles = _projectiles
	_boss = data.scene.instantiate() as Boss
	_boss.data = data
	runner.add_child(_boss)
	_boss.set_physics_process(false)
	_boss.setup(_crowd, _guardian, 30.0, null)
	_boss.global_position = at
	_crowd.boss = _boss
	_boss._physics_process(DT)
	_boss.start_fight()


func _end() -> void:
	_boss.free()
	_projectiles.free()
	_guardian.free()
	_crowd.free()


func _attack(kind: StringName) -> BossAttackData:
	for attack: BossAttackData in _boss.data.attacks:
		if attack.id == kind:
			return attack
	return null


# --- Boitatá ---------------------------------------------------------------------------

func test_waves_10_and_15_have_their_bosses() -> void:
	assert_eq(WAVES.wave(10).boss, BOITATA as BossData, "wave 10: Boitatá")
	assert_almost(WAVES.wave(10).duration_seconds, 90.0, 0.001, "at most 90 s")
	assert_eq(WAVES.wave(15).boss, CUCA as BossData, "wave 15: Cuca")
	assert_true(WAVES.wave(15).until_the_end, "wave 15 has no time limit")
	assert_true(BOITATA.recruitable, "the Boitatá joins the legion")
	assert_false(CUCA.recruitable, "the Cuca does not")


func test_boitata_body_follows_the_head_and_surrounds_the_guardian() -> void:
	_begin(BOITATA, Vector3(0.0, 0.0, -9.0))
	var serpent: SerpentBoss = _boss as SerpentBoss
	assert_eq(serpent.parts.size(), BOITATA.segment_count + 1, "head and segments are parts")
	var encircle: BossEncircleAttack = _attack(&"encircle") as BossEncircleAttack
	GameState.set_guardian_invincible(true)
	serpent._start_attack(encircle)
	var best: float = 0.0
	for n: int in roundi(encircle.seconds / DT):
		serpent._physics_process(DT)
		best = maxf(best, serpent.encircled_fraction(Vector3.ZERO, encircle.end_radius))
	assert_true(best >= 0.7, "the body closes most of the circle (%.2f)" % best)
	for k: int in range(1, serpent.parts.size()):
		var gap: float = Vector2(serpent.parts[k].x - serpent.parts[k - 1].x, serpent.parts[k].z - serpent.parts[k - 1].z).length()
		assert_true(gap <= BOITATA.segment_spacing + 0.05, "segment %d stays attached (%.2f m)" % [k, gap])
	# Any segment can be hit.
	var hp: float = serpent.hp
	assert_true(serpent.hit_at(serpent.parts[10], 0.1, 50.0), "a segment is hit")
	assert_almost(serpent.hp, hp - 50.0, 0.001, "and the boss loses the hp")
	GameState.set_guardian_invincible(false)
	_end()


func test_boitata_spits_in_a_line_and_allies_block_it() -> void:
	_begin(BOITATA, Vector3(0.0, 0.0, -9.0))
	var spit: BossSpitAttack = _attack(&"fire_spit") as BossSpitAttack
	_crowd.spawn_unit(T_ONCA, ALLY, Vector3(0.0, 0.0, -4.0), 3)
	_crowd.rebuild_grid()
	_boss._start_attack(spit)
	assert_true(_boss.is_line_telegraph_visible(), "the line is marked first")
	assert_eq(_projectiles.fired_total, 0, "nothing fired during the warning")
	for n: int in roundi((spit.telegraph_seconds + spit.shot_interval * float(spit.shots) + 1.0) / DT):
		if _boss.current_attack_id() == spit.id:
			_boss._physics_process(DT)
		_projectiles.step(DT)
	assert_eq(_projectiles.fired_total, spit.shots, "every shot fired")
	assert_true(_projectiles.blocked_total > 0, "an ally in the line blocks shots")
	assert_eq(_projectiles.guardian_hits_total, 0, "the Guardian behind it is safe")
	_end()


func test_boitata_dives_and_comes_up_under_the_guardian() -> void:
	_begin(BOITATA, Vector3(0.0, 0.0, -12.0))
	var dive: BossDiveAttack = _attack(&"dive") as BossDiveAttack
	GameState.set_guardian_invincible(true)
	var ally: int = _crowd.spawn_unit(T_ONCA, ALLY, Vector3(1.0, 0.0, 0.0), 3)
	_crowd.rebuild_grid()
	var hp: float = _crowd.get_hp(ally)
	_boss._start_attack(dive)
	var hidden: bool = false
	var marked: bool = false
	var ticks: int = 0
	while _boss.current_attack_id() == dive.id and ticks < 900:
		_boss._physics_process(DT)
		ticks += 1
		if _boss.part_open[0] == 0:
			hidden = true
			assert_almost(_boss.part_distance(0, _boss.parts[0]), INF, 0.0, "the head cannot be hit under the ground")
		marked = marked or _boss.is_telegraph_visible()
	assert_true(hidden, "it went under the ground")
	assert_true(marked, "the place is marked before it comes up")
	assert_eq(_boss.part_open[0], 1, "it is back")
	assert_almost(_boss.global_position.y, 0.0, 0.001, "on the ground")
	assert_true(_crowd.get_hp(ally) < hp, "an ally on the marked place was hit")
	GameState.set_guardian_invincible(false)
	_end()


func test_boitata_as_an_ally_orbits_and_burns() -> void:
	_begin(BOITATA, Vector3(0.0, 0.0, -9.0))
	_boss.take_damage(BOITATA.max_hp * 2.0)
	_boss.become_ally()
	var enemies: Array[int] = []
	for k: int in 6:
		var a: float = TAU * float(k) / 6.0
		enemies.append(_crowd.spawn_unit(T_SAPO, ENEMY, Vector3(cos(a), 0.0, sin(a)) * _guardian.aura_radius() * 0.95))
	_crowd.step(DT)
	for n: int in 6 * 60:
		_boss._physics_process(DT)
	var distance: float = Vector2(_boss.global_position.x, _boss.global_position.z).length()
	assert_almost(distance, maxf(_guardian.aura_radius() * BOITATA.ally_orbit_aura, BOITATA.ally_orbit_min), 0.8, "orbits on the edge of the aura")
	var converted: int = 0
	for i: int in enemies:
		if _crowd.is_alive(i) and _crowd.get_team(i) == ALLY:
			converted += 1
	assert_eq(converted, 6, "what it burns inside the aura joins the legion")
	_end()


# --- Cuca --------------------------------------------------------------------------------

func test_mirror_army_size_formula_and_cap() -> void:
	var force: PackedInt32Array = PackedInt32Array([1, 3, 9])
	# 50 of level 1, 20 of level 2, 10 of level 3 = 200 of Force -> 120.
	var army: PackedInt32Array = MirrorArmy.plan(PackedInt32Array([50, 20, 10]), force, 200, 0.6, 150)
	assert_eq(MirrorArmy.force_of(army, force), 120, "60% of the Force")
	assert_eq(army, PackedInt32Array([30, 12, 6]), "the same mix")
	# 400 level 1 bodies: the cap of 150 wins.
	army = MirrorArmy.plan(PackedInt32Array([400, 100, 0]), force, 700, 0.6, 150)
	assert_eq(MirrorArmy.bodies_of(army), 150, "at most 150 bodies")
	assert_true(army[0] > army[1] * 3, "still the same mix")
	# Never above the budget, whatever the mix.
	for seed_value: int in 40:
		var counts: PackedInt32Array = PackedInt32Array([seed_value * 7 % 60, seed_value * 5 % 40, seed_value * 3 % 25])
		var total: int = counts[0] + counts[1] * 3 + counts[2] * 9
		army = MirrorArmy.plan(counts, force, total, 0.6, 150)
		assert_true(MirrorArmy.force_of(army, force) <= int(float(total) * 0.6), "within the budget")
		assert_true(MirrorArmy.bodies_of(army) <= 150, "within the cap")
	assert_eq(MirrorArmy.bodies_of(MirrorArmy.plan(PackedInt32Array([0, 0, 0]), force, 0, 0.6, 150)), 0, "no horde, no army")
	assert_almost(CUCA.mirror_force_fraction, 0.6, 0.0001, "60% in the data")
	assert_eq(CUCA.mirror_max_bodies, 150, "150 bodies in the data")


func test_cauldron_takes_allies_back_at_the_same_index() -> void:
	_begin(CUCA, Vector3(0.0, 0.0, -13.0))
	var cuca: CucaBoss = _boss as CucaBoss
	var pot: Vector3 = CUCA.cauldron_positions[0]
	var near: Array[int] = []
	for k: int in CUCA.corrupt_count:
		near.append(_crowd.spawn_unit(T_ONCA, ALLY, pot + Vector3(2.0, 0.0, float(k) * 0.5), 2))
	var farther: int = _crowd.spawn_unit(T_SAPO, ALLY, pot + Vector3(4.5, 0.0, 0.0))
	var outside: int = _crowd.spawn_unit(T_SAPO, ALLY, pot + Vector3(9.0, 0.0, 0.0))
	_crowd.rebuild_grid()
	var alive: int = _crowd.alive_count()
	var slots: Array[int] = []
	for i: int in near:
		slots.append(_crowd.get_render_slot(i))
	var stolen: Array[StringName] = []
	var on_stolen: Callable = func(unit_type: StringName, _at: Vector3) -> void: stolen.append(unit_type)
	EventBus.ally_corrupted.connect(on_stolen)
	assert_eq(cuca.corrupt_around(pot), CUCA.corrupt_count, "takes corrupt_count allies")
	EventBus.ally_corrupted.disconnect(on_stolen)
	assert_eq(stolen.size(), CUCA.corrupt_count, "ally_corrupted for each one")
	assert_eq(_crowd.alive_count(), alive, "nothing created or destroyed")
	for k: int in near.size():
		assert_eq(_crowd.get_team(near[k]), ENEMY, "the nearest ones turned")
		assert_eq(_crowd.get_level(near[k]), 2, "with their level")
		assert_eq(_crowd.get_render_slot(near[k]), slots[k], "same place in the MultiMesh")
	assert_eq(_crowd.get_team(farther), ALLY, "the farther one stays")
	assert_eq(_crowd.get_team(outside), ALLY, "outside the radius: safe")
	assert_eq(_crowd.legion_force, 2, "their Force left the legion")
	assert_eq(_crowd.recompute_legion_force(), 2, "and the count agrees")
	# The player can purify them again, level included.
	assert_true(_crowd.convert_unit(near[0], &"aura"), "purified again")
	assert_eq(_crowd.get_level(near[0]), 2, "comes back a veteran")
	_end()


func test_breaking_the_cauldrons_purifies_the_mirror_army() -> void:
	_begin(CUCA, Vector3(0.0, 0.0, -13.0))
	var cuca: CucaBoss = _boss as CucaBoss
	for k: int in 40:
		_crowd.spawn_unit(T_ONCA if k % 2 == 0 else T_SAPO, ALLY, Vector3(float(k % 8) - 4.0, 0.0, 16.0 + floorf(float(k) / 8.0)))
	assert_eq(cuca.cauldrons_lit(), 3, "3 cauldrons")
	# Phase 1: a broken cauldron only stops stealing.
	cuca.hit_part(1, CUCA.cauldron_hp + 1.0)
	assert_eq(cuca.cauldrons_lit(), 2, "one is out")
	assert_eq(cuca.part_open[1], 0, "and cannot be hit any more")
	assert_eq(cuca.phase, 1, "phase 1")
	cuca.take_damage(CUCA.max_hp * 0.5)
	assert_eq(cuca.phase, 2, "phase 2 at half of her hp")
	assert_eq(cuca.cauldrons_lit(), 3, "the cauldrons light up again")
	for n: int in 60:
		cuca._spawn_mirror_units()
	assert_eq(cuca.mirror_alive(), 24, "60% of 40 of Force")
	assert_eq(_crowd.enemy_count, 24, "on her side")
	var waves: Array[int] = []
	var on_wave: Callable = func(_at: Vector3, count: int) -> void: waves.append(count)
	EventBus.purification_wave.connect(on_wave)
	cuca.hit_part(1, CUCA.cauldron_hp + 1.0)
	assert_eq(cuca.mirror_alive(), 16, "a third purified")
	cuca.hit_part(2, CUCA.cauldron_hp + 1.0)
	assert_eq(cuca.mirror_alive(), 8, "another third")
	cuca.hit_part(3, CUCA.cauldron_hp + 1.0)
	assert_eq(cuca.mirror_alive(), 0, "the last cauldron purifies the rest")
	EventBus.purification_wave.disconnect(on_wave)
	assert_eq(waves, [8, 8, 8] as Array[int], "one Onda de Purificação each")
	assert_eq(_crowd.ally_count, 64, "they fight for the legion now")
	_end()


## Parte 3B: a sock that lost her crew before the end always has a way back.
func test_the_boxes_throw_loose_toys_to_a_sock_without_crew() -> void:
	_begin(CUCA, Vector3(0.0, 0.0, -13.0))
	var cuca: CucaBoss = _boss as CucaBoss
	assert_true(cuca.needs_rescue(), "nobody left")
	cuca._tick_rescue(DT)
	assert_eq(_crowd.enemy_count, 3 * CUCA.rescue_count, "every box throws")
	assert_eq(cuca.rescued_total, _crowd.enemy_count, "and they are counted")
	cuca._tick_rescue(DT)
	assert_eq(_crowd.enemy_count, 3 * CUCA.rescue_count, "with some seconds between them")
	var freed: int = 0
	for i: int in _crowd.unit_capacity():
		if _crowd.is_alive(i) and _crowd.get_team(i) == ENEMY:
			assert_eq(_crowd.get_level(i), CUCA.rescue_level, "big ones")
			_crowd.damage_unit(i, 10.0, ALLY)
			assert_eq(_crowd.get_team(i), ALLY, "free at a touch, far from the light too")
			assert_eq(_crowd.get_level(i), CUCA.rescue_level, "with their level")
			freed += 1
	assert_eq(_crowd.ally_count, freed, "a crew again")
	while _crowd.ally_count <= CUCA.rescue_crew:
		_crowd.spawn_unit(T_SAPO, ALLY, Vector3(5.0, 0.0, 15.0))
	assert_true(not cuca.needs_rescue(), "with a crew they stop")
	cuca._tick_rescue(CUCA.rescue_interval + 1.0)
	assert_eq(_crowd.enemy_count, 0, "nothing thrown")
	# A broken box throws too: breaking them never closes the way back.
	cuca.hit_part(1, CUCA.cauldron_hp + 1.0)
	_end()


## Parte 3B: no final fight lasts more than four minutes.
func test_her_threads_snap_by_themselves_in_a_long_fight() -> void:
	_begin(CUCA, Vector3(0.0, 0.0, -13.0))
	var cuca: CucaBoss = _boss as CucaBoss
	cuca.fight_seconds = CUCA.snap_seconds - 1.0
	cuca._tick_snap(1.0)
	assert_almost(cuca.hp, CUCA.max_hp, 0.01, "not before its time")
	cuca.fight_seconds = CUCA.snap_seconds
	cuca._tick_snap(1.0)
	assert_almost(cuca.hp, CUCA.max_hp * (1.0 - CUCA.snap_per_second), 1.0, "a share of her life per second")
	var seconds: float = CUCA.snap_seconds
	while cuca.is_hostile() and seconds < 600.0:
		cuca._tick_snap(1.0)
		seconds += 1.0
	assert_true(seconds <= 240.0, "four minutes at most, even without a single blow: %.0f s" % seconds)
	assert_eq(cuca.phase, 2, "through the mirror crew")
	_end()


func test_cuca_spells_mark_the_ground_then_hit_and_slow() -> void:
	_begin(CUCA, Vector3(0.0, 0.0, -9.0))
	var spell: BossAreaSpellAttack = _attack(&"spell_circles") as BossAreaSpellAttack
	GameState.set_guardian_invincible(true)
	var ally: int = _crowd.spawn_unit(T_ONCA, ALLY, Vector3(0.8, 0.0, 0.0), 3)
	_crowd.rebuild_grid()
	var hp: float = _crowd.get_hp(ally)
	_boss._start_attack(spell)
	assert_eq(_boss.attack_points.size(), spell.circles, "one place per circle")
	assert_true(_boss.attack_points[0].length() < 0.1, "the first on the Guardian")
	for n: int in roundi(spell.telegraph_seconds / DT) - 2:
		_boss._physics_process(DT)
	assert_almost(_crowd.get_hp(ally), hp, 0.001, "nothing during the warning")
	for n: int in 6:
		_boss._physics_process(DT)
	assert_true(_crowd.get_hp(ally) < hp, "then it explodes")
	assert_true(_crowd.status_left(ally, CrowdManager.Status.SLOW) > 0.0, "and slows the allies")
	GameState.set_guardian_invincible(false)
	_end()


## Her death in the middle of a spell (seen in a robot run) must not read circles that are gone.
func test_a_boss_that_falls_during_its_own_spell_stops_casting() -> void:
	_begin(CUCA, Vector3(0.0, 0.0, -9.0))
	var spell: BossAreaSpellAttack = (_attack(&"spell_circles") as BossAreaSpellAttack).duplicate() as BossAreaSpellAttack
	var fatal: FatalAftermath = FatalAftermath.new()
	fatal.boss = _boss
	runner.add_child(fatal)
	_crowd.ground_effects = fatal
	spell.mark = null
	spell.warning = null
	spell.aftermath = load("res://data/ground/fogo_de_tocha.tres") as GroundEffectData
	fatal.circle = spell.aftermath
	GameState.set_guardian_invincible(true)
	_boss._start_attack(spell)
	for n: int in roundi((spell.telegraph_seconds + spell.stagger_seconds * 4.0) / DT) + 10:
		_boss._physics_process(DT)
	assert_true(_boss.hp <= 0.0, "she fell")
	assert_eq(fatal.count, 1, "nothing explodes after her fall")
	GameState.set_guardian_invincible(false)
	_crowd.ground_effects = null
	fatal.free()
	_end()


func test_cauldrons_stand_clear_of_rocks() -> void:
	for at: Vector3 in CUCA.cauldron_positions:
		for obstacle: ArenaObstacle in ARENA.obstacles:
			var d: float = Vector2(at.x, at.z).distance_to(obstacle.center)
			assert_true(d > obstacle.radius + CUCA.cauldron_radius + 1.0, "cauldron at %s is %.1f m from a rock" % [at, d])


# --- Victory -------------------------------------------------------------------------------

func test_final_wave_waits_for_the_cuca_and_her_fall_ends_the_run_in_victory() -> void:
	var main: Main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	await tree().physics_frame
	var data: CucaBossData = CUCA.duplicate() as CucaBossData
	data.entrance_seconds = 0.05
	data.recruit_freeze_seconds = 0.05
	var light: LightingConfig = main.arena.lighting.duplicate() as LightingConfig
	light.victory_scene_seconds = 0.6
	light.sunrise_seconds = 0.1
	light.sweep_seconds = 0.05
	main.arena.lighting = light
	main.waves.wave_number = 14
	main.waves.start_wave(15)
	main.start_boss(data)
	assert_true(main.waves.is_endless(), "no time limit")
	await tree().create_timer(0.15, true, false, true).timeout
	assert_true(main.boss != null and main.boss.is_hostile(), "the fight began")
	main.waves.time_in_wave = 500.0
	await tree().physics_frame
	await tree().physics_frame
	assert_true(main.waves.running, "still going after 500 s")
	for k: int in 30:
		main.arena.crowd.spawn_unit(0, ENEMY, Vector3(12.0 + float(k % 6), 0.0, float(k)))
	var ended: Array[bool] = []
	var on_end: Callable = func(victory: bool, _stats: Dictionary) -> void: ended.append(victory)
	EventBus.run_ended.connect(on_end)
	main.boss.take_damage(CUCA.max_hp * 3.0)
	await tree().create_timer(0.4, true, false, true).timeout
	assert_eq(main.arena.crowd.enemy_count, 0, "every enemy turned golden")
	await tree().create_timer(0.5, true, false, true).timeout
	EventBus.run_ended.disconnect(on_end)
	assert_eq(ended, [true] as Array[bool], "run_ended(victory)")
	assert_true(main.defeat_screen.visible, "victory screen")
	assert_eq(main.defeat_screen.title_text(), tr(&"VICTORY_TITLE"), "with the victory title")
	main.queue_free()
	await tree().process_frame
	tree().paused = false
	Engine.time_scale = 1.0


## Ground effects that bring the boss down with the first circle.
class FatalAftermath:
	extends GroundEffects
	var boss: Boss
	var circle: GroundEffectData
	var count: int = 0

	func spawn(effect: GroundEffectData, _any_at: Vector3, _any_team: int, _any_power: float = 1.0, _any_radius_mult: float = 1.0, _any_status_mult: float = 1.0, _any_extra_root: float = 0.0, _any_lifetime_mult: float = 1.0) -> bool:
		if effect != circle:
			return false
		count += 1
		boss.take_damage(boss.hp + 1.0)
		return true
