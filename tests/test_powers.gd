extends "res://tests/sock_test.gd"
## The power of each sock (docs/PODERES.md): the gold is the window of the dodge, the balloon stays
## where she was, the threads mend the holey sock, the General rises to posts, patches hold blows.

const LINE: HazardData = preload("res://data/hazards/raio_da_cuca.tres")
const SWEEP: HazardData = preload("res://data/hazards/galope_da_mula.tres")


## Runs a mark over the sock, who leaves it [param leaves] seconds before the blow. Returns
## [whether the ground was golden when she left, dodges].
func _leave_mark(data: HazardData, leaves: float) -> Array:
	var hazards: HazardSystem = _main.hazards
	var sock: Guardian = _main.guardian
	hazards.clear()
	sock.global_position = Vector3.ZERO
	_main.dodge_blast._physics_process(5.0)
	var before: int = _main.dodge_blast.blasts
	var along: bool = data.shape == HazardData.Shape.LINE
	hazards.mark(data, Vector3(-6.0, 0.0, 0.0) if along else Vector3.ZERO, Vector2.RIGHT if along else Vector2.ZERO)
	var time: float = 0.0
	var golden: bool = false
	var blow: float = -1.0
	for k: int in 240:
		_main.dodge_blast._physics_process(DT)
		hazards.step(DT)
		time += DT
		if blow < 0.0 and hazards.open_for() < INF:
			blow = time + hazards.open_for()
		if sock.global_position == Vector3.ZERO and (time >= data.warning() + (0.0 if blow < 0.0 else blow - data.warning()) - leaves):
			golden = hazards.open_for() < INF
			sock.global_position = Vector3(0.0, 0.0, 9.0)
			hazards.step(DT)
			break
	return [golden, _main.dodge_blast.blasts - before]


func test_the_gold_and_the_window_are_the_same_thing() -> void:
	await _play(BABY)
	_main.guardian.safe = true
	for data: HazardData in [JUMP, LINE, SWEEP] as Array[HazardData]:
		for leaves: float in [0.9, 0.64, 0.56, 0.3, 0.05] as Array[float]:
			var seen: Array = _leave_mark(data, leaves)
			assert_eq(seen[1], 1 if seen[0] else 0, "%s, %.2f s before: golden = dodge" % [data.id, leaves])
			if data != SWEEP:
				assert_eq(seen[0], leaves <= 0.6, "%s, %.2f s before: the last 0.6 s are golden" % [data.id, leaves])
	_leave()


func test_a_wider_window_widens_the_gold() -> void:
	await _play(BABY)
	_main.guardian.safe = true
	assert_false(_leave_mark(JUMP, 0.75)[0] as bool, "not golden yet")
	GameState.stats.set_source(&"test:window", [StatModifierData.make(StatModifierData.Stat.DODGE_WINDOW, 0.2)] as Array[StatModifierData])
	assert_eq(_leave_mark(JUMP, 0.75), [true, 1], "golden sooner, and it counts")
	_leave()


func test_the_blow_of_a_boss_turns_golden_too() -> void:
	await _play(BABY)
	var hazards: HazardSystem = _main.hazards
	_main.dodge_blast._physics_process(DT)
	hazards.watch_boss_circle(Vector3.ZERO, 4.0, 0.9)
	hazards.step(DT)
	assert_eq(hazards.open_for(), INF, "too early")
	hazards.watch_boss_circle(Vector3.ZERO, 4.0, 0.5)
	hazards.step(DT)
	assert_true(hazards.open_for() < INF, "golden")
	_main.guardian.global_position = Vector3(9.0, 0.0, 0.0)
	hazards.watch_boss_circle(Vector3.ZERO, 4.0, 0.45)
	assert_eq(_main.dodge_blast.blasts, 1, "and leaving it is a dodge")
	hazards.watch_boss_line(Vector3(5.0, 0.0, 0.0), Vector2(8.0, 0.0), 1.5, 0.4)
	_main.guardian.global_position = Vector3(9.0, 0.0, 6.0)
	_main.dodge_blast._physics_process(5.0)
	hazards.watch_boss_line(Vector3(5.0, 0.0, 0.0), Vector2(8.0, 0.0), 1.5, 0.35)
	assert_eq(_main.dodge_blast.blasts, 2, "the strip of a boss as well")
	_leave()


func test_the_balloon_bursts_where_she_was_and_pushes() -> void:
	await _play(BABY)
	var near: int = _enemy(Vector3(1.5, 0.0, 0.0))
	var far: int = _enemy(Vector3(0.0, 0.0, 12.0))
	_main.arena.crowd.rebuild_grid()
	var before: float = _main.arena.crowd.get_hp(far)
	_leave_mark(JUMP, 0.3)
	assert_eq([_main.dodge_blast.blasts, _main.dodge_blast.bursts], [1, 0], "it swells first")
	assert_true(_main.effects.words.last_word() != "", "she says UFA!")
	for k: int in 12:
		_main.dodge_blast._physics_process(DT)
	assert_eq(_main.dodge_blast.bursts, 1, "and then bursts")
	assert_true(not _main.arena.crowd.is_alive(near) or _main.arena.crowd.get_team(near) == ALLY or _main.arena.crowd.get_hp(near) < before, "the one near the place she left")
	assert_almost(_main.arena.crowd.get_hp(far), before, 0.001, "not the one near the place she went to")
	_main.hud.refresh()
	assert_true(_main.hud.power_text().contains("1"), "the meter counts: %s" % _main.hud.power_text())
	_main.dodge_blast._on_wave_ended(1)
	assert_eq(_main.dodge_blast.bonus(), 0.0, "until the wave ends")
	_leave()


func test_no_gold_for_the_other_socks() -> void:
	await _play(COMMON)
	assert_false(_main.hazards.shows_gold, "no golden mark")
	_leave()


func test_the_general_rises_to_posts_and_loses_them_late() -> void:
	await _play(GENERAL)
	var posts: CrewPosts = _main.crew_posts
	posts.set_physics_process(false)
	var crowd: CrowdManager = _main.arena.crowd
	crowd.set_ally_cap(150)
	crowd.despawn_team(ALLY)
	var got: Array[float] = []
	for many: int in [29, 30, 70, 120] as Array[int]:
		while crowd.ally_count < many:
			crowd.spawn_unit(0, ALLY, Vector3(float(crowd.ally_count % 12), 0.0, float(crowd.ally_count) * 0.1))
		posts.step(DT)
		got.append(snappedf(posts.bonus(), 0.001))
	assert_eq(got, [0.0, 0.04, 0.09, 0.15] as Array[float], "4%, 9% and 15% of damage of the crew")
	assert_eq(crowd.march_post, 3, "they march")
	var one: int = -1
	for k: int in crowd.unit_capacity():
		if crowd.is_alive(k) and crowd.get_team(k) == ALLY:
			one = k
			break
	crowd.kill_unit(one, ENEMY)
	assert_eq(posts.deserved(), 2, "one is missing")
	var lasted: float = 0.0
	while posts.post == 3 and lasted < 10.0:
		posts.step(DT)
		lasted += DT
		if posts.falling > 0.0:
			assert_almost(posts.bonus(), 0.15, 0.001, "the bonus stays while the flag falls")
	assert_true(lasted >= 3.0 and lasted < 4.0, "3 seconds to call them back (%.1f)" % lasted)
	assert_almost(posts.bonus(), 0.09, 0.001, "then the post before")
	_leave()


func test_patches_hold_whole_blows_and_stay_between_waves() -> void:
	await _play(COMMON)
	var patches: BodyPatches = _main.body_patches
	var sock: Guardian = _main.guardian
	assert_eq(patches.patches, 1, "she begins with one")
	var hp: float = sock.hp
	sock.take_damage(20.0)
	assert_almost(sock.hp, hp, 0.001, "the whole blow")
	assert_eq([patches.patches, patches.held], [0, 1], "the patch is gone")
	for k: int in patches.data.per_patch - 1:
		EventBus.unit_converted.emit(&"sapo", Vector3.ZERO, &"aura")
	assert_eq(patches.patches, 0, "not yet")
	EventBus.wave_ended.emit(1)
	EventBus.wave_started.emit(2)
	EventBus.unit_converted.emit(&"sapo", Vector3.ZERO, &"aura")
	assert_eq(patches.patches, 1, "a patch for every %d, from one wave to the next" % patches.data.per_patch)
	for k: int in patches.data.per_patch * 3:
		EventBus.unit_converted.emit(&"sapo", Vector3.ZERO, &"aura")
	assert_eq(patches.patches, 2, "never more than two")
	_leave()


func test_the_holey_sock_is_mended_and_her_weapons_grow() -> void:
	await _play(HOLEY)
	var weapons: WeaponSystem = _main.guardian.weapons
	var reach: float = GameState.stats.multiplier(StatModifierData.Stat.WEAPON_RANGE)
	var sent: int = _main.effects.bits.sent_total
	for k: int in 80:
		_main.freed._on_freed(&"sapo", Vector3(3.0, 0.0, 0.0), &"aura")
		_main.freed._physics_process(DT)
	assert_true(_main.effects.bits.sent_total >= sent + 80, "a thread each")
	for k: int in 120:
		_main.freed._physics_process(DT)
	assert_true(_main.freed.is_mended, "all sewn up")
	assert_almost(weapons.ring.grown, 1.0 + _main.freed.data.weapon_growth, 0.01, "half as big again")
	assert_almost(GameState.stats.multiplier(StatModifierData.Stat.WEAPON_RANGE), reach, 0.0001, "the reach is the same")
	_main.freed._on_wave_ended(1)
	assert_false(_main.freed.is_mended, "the holes open again")
	for k: int in 120:
		_main.freed._physics_process(DT)
	assert_almost(weapons.ring.grown, 1.0 + _main.freed.data.weapon_growth * 0.5, 0.05, "half of them")
	_leave()


func test_every_sock_has_a_meter_a_line_and_a_scene() -> void:
	for sock: GuardianData in [COMMON, GENERAL, HOLEY, BABY] as Array[GuardianData]:
		await _play(sock)
		_main.hud.refresh()
		assert_true(_main.hud.power_text() != "", "%s has a meter" % sock.id)
		_leave()
		var first: String = TranslationServer.translate(sock.lines_of(true, false)[0].key)
		assert_true(first.contains("[b]"), "%s: the power comes first (%s)" % [sock.id, first])
		assert_true(PowerDemo.scene_of(sock) != PowerDemo.Scene.NONE, "%s shows it in the choice" % sock.id)


func test_the_first_mark_waits_and_teaches() -> void:
	SaveSystem.set_setting(Main.GOLD_SEEN, false)
	await _play(BABY)
	var hazards: HazardSystem = _main.hazards
	assert_true(hazards.first_mark_extra > 0.5, "the first mark is slow")
	hazards.mark(JUMP, Vector3.ZERO)
	assert_almost(hazards.first_mark_extra, 0.0, 0.001, "only the first one")
	_leave()
