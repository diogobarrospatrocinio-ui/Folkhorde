extends "res://tests/test_arsenal.gd"
## The weapons of docs/ARSENAL.md: every one attacks from its place and costs little to draw, the
## four new ones, what each brings at its last level, the attribute of each family, the damage
## numbers and who dealt the damage.

const JUICE: JuiceConfig = preload("res://data/juice_config.tres")
const MOST_TRIANGLES: int = 250


## A group of six in front of the sock, the nearest at [param distance].
func _group(distance: float = 2.6, hp: float = 100000.0) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	for k: int in 6:
		out.append(_enemy(Vector3(distance + 0.7 * float(k % 3), 0.0, 0.8 * float(k / 3.0 >= 1.0)), hp))
	return out


## The crowd moves too.
func _fight(id: String, seconds: float, level: int) -> WeaponRuntime:
	_crowd.rebuild_grid()
	_guardian.weapons.clear_weapons()
	_guardian.weapons.set_weapon_level(_weapon(id), level)
	for k: int in roundi(seconds * 60.0):
		_guardian.weapons._physics_process(1.0 / 60.0)
		_ground.step(1.0 / 60.0)
		_crowd.step(1.0 / 60.0)
	return _guardian.weapons.find_runtime(StringName(id))


func test_every_weapon_hurts_and_stays_small() -> void:
	for weapon: WeaponData in SHOP.weapons:
		assert_true(weapon.look != null and weapon.look.mesh != null, "%s has its own model" % weapon.id)
		_begin()
		_group()
		_run(weapon.id, 4.0)
		for k: int in 90:
			# The candle drips where the sock walks.
			_guardian.global_position.x += 0.04
			_ground.step(1.0 / 60.0)
			_guardian.weapons._physics_process(1.0 / 60.0)
		assert_true(_crowd.dealt[CrowdManager.Source.WEAPON] > 0.0, "%s hurts" % weapon.id)
		_guardian.weapons.ring._process(1.0 / 60.0)
		# With the outline, which is a second drawing of the same mesh.
		var triangles: int = _guardian.weapons.ring.triangle_count()
		assert_true(triangles > 0 and triangles <= MOST_TRIANGLES * 2, "%s: %d triangles" % [weapon.id, triangles])
		_end()


func test_the_numbers_of_weapons_never_grow_in_play() -> void:
	for mesh: Mesh in WeaponProps.MESHES:
		if mesh == null:
			continue
		var triangles: int = 0
		for surface: int in mesh.get_surface_count():
			triangles += roundi(float((mesh.surface_get_arrays(surface)[Mesh.ARRAY_INDEX] as PackedInt32Array).size()) / 3.0)
		assert_true(triangles <= 80, "a shot has at most 40 triangles and its outline (%d)" % triangles)
	assert_true(HitMarks.MOST <= 80, "at most 80 marks of hits")


func test_tape_unrolls_in_a_line_and_pulls_the_farthest() -> void:
	_begin()
	var line: PackedInt32Array = PackedInt32Array()
	for k: int in 3:
		line.append(_enemy(Vector3(2.5 + 1.5 * float(k), 0.0, 0.0)))
	var runtime: TapeWeaponRuntime = _fight("fita_metrica", 1.0, 1) as TapeWeaponRuntime
	assert_true(runtime.last_hits >= 2, "more than one in the way (%d)" % runtime.last_hits)
	assert_eq(runtime.pulled, 0, "nobody is pulled before the last level")
	assert_true(_fight("fita_metrica", 1.5, 4) is TapeWeaponRuntime, "level 4")
	assert_true((_guardian.weapons.runtimes[0] as TapeWeaponRuntime).pulled > 0, "the farthest comes closer")
	_end()


func test_marbles_bounce_and_grow() -> void:
	_begin()
	_guardian.global_position = Vector3(22.0, 0.0, 0.0)
	_enemy(Vector3(25.0, 0.0, 0.0))
	var runtime: MarbleWeaponRuntime = _run("bolinhas_de_gude", 2.0, 4) as MarbleWeaponRuntime
	assert_true(runtime.hits > 0, "they hurt")
	assert_true(runtime.bounces > 0, "they bounce on the edge of the arena")
	assert_true(runtime.grown > 0, "and grow at the last level")
	_end()


func test_music_box_stays_on_the_floor_and_makes_them_dance() -> void:
	_begin()
	_group(3.0)
	var runtime: MusicBoxWeaponRuntime = _fight("caixinha_de_musica", 2.0, 1) as MusicBoxWeaponRuntime
	assert_eq(runtime.openings, 1, "opened once")
	assert_eq(runtime.danced, 0, "nobody dances before the last level")
	runtime = _fight("caixinha_de_musica", 2.5, 4) as MusicBoxWeaponRuntime
	assert_true(runtime.danced > 0, "they dance")
	_end()


func test_water_pushes_and_the_wet_ones_slip() -> void:
	_begin()
	var foes: PackedInt32Array = _group(2.6)
	var before: float = _crowd.get_unit_position(foes[0]).x
	var runtime: JetWeaponRuntime = _fight("pistola_de_agua", 1.6, 4) as JetWeaponRuntime
	assert_true(runtime.jets >= 1, "a jet")
	assert_true(_crowd.get_unit_position(foes[0]).x > before, "pushed away")
	assert_true(runtime.slipped > 0, "they slip")
	_end()


func test_what_the_last_level_brings() -> void:
	_begin()
	_group()
	assert_true((_fight("arco_da_lua", 2.0, 4) as ArrowWeaponRuntime).tightened > 0, "needle: the thread tightens")
	assert_true((_fight("alfineteiro", 3.0, 4) as DartWeaponRuntime).bursts > 0, "pins: they burst")
	assert_true((_fight("zarabatana", 2.0, 4) as DartWeaponRuntime).jumps > 0, "slingshot: the button bounces")
	assert_true((_fight("cabide", 3.15, 4) as BoomerangWeaponRuntime).loops_flown >= 2, "hanger: two loops")
	assert_true((_fight("maraca", 14.0, 4) as PulseWeaponRuntime).strong > 0, "rattle: one of four stuns for double")
	_end()
	_begin()
	_group(2.0)
	assert_true((_fight("borduna", 2.0, 4) as SpinWeaponRuntime).bumps > 0, "spinning toy: they bump into each other")
	_end()
	_begin()
	for k: int in 6:
		_enemy(Vector3(4.0 + 0.4 * float(k), 0.0, 0.0))
	assert_true((_fight("boleadeira", 3.0, 4) as SnareWeaponRuntime).brought > 0, "yo-yo: brings one")
	_end()


func test_scissors_cut_off_the_weak_at_the_last_level() -> void:
	for level: int in [1, 4] as Array[int]:
		_begin()
		var weak: int = _enemy(Vector3(1.6, 0.0, 0.0))
		_crowd._hp[weak] = _crowd._max_hp[weak] * 0.1
		var runtime: ConeWeaponRuntime = _run("tesoura", 0.3, level) as ConeWeaponRuntime
		assert_eq(runtime.executed, 1 if level == 4 else 0, "level %d" % level)
		_end()


func test_drum_without_a_crew_beats_back() -> void:
	_begin()
	_group(2.0)
	_crowd.no_allies = true
	var runtime: PulseWeaponRuntime = _run("tambor_de_guerra", 2.0, 4) as PulseWeaponRuntime
	assert_true(runtime.landings > 0, "the floor beats back")
	_end()


func test_each_family_grows_with_its_attribute() -> void:
	var pairs: Dictionary[StringName, StatModifierData.Stat] = {
		&"alfaiataria": StatModifierData.Stat.WEAPON_CRIT,
		&"arremesso": StatModifierData.Stat.WEAPON_RANGE,
		&"bagunca": StatModifierData.Stat.EFFECTS,
	}
	for id: StringName in pairs:
		GameState.start_run(5)
		var family: WeaponFamilyData = WeaponFamilies.SET.find(id)
		assert_almost(family.bonus_now(), 0.0, 0.001, "%s starts at nothing" % id)
		GameState.stats.set_source(&"test", [StatModifierData.make(pairs[id], 0.2)] as Array[StatModifierData])
		assert_almost(family.bonus_now(), 0.2 * family.growth, 0.001, "%s follows its attribute" % id)
		GameState.stats.set_source(&"test", [StatModifierData.make(pairs[id], 9.0)] as Array[StatModifierData])
		assert_almost(family.bonus_now(), family.growth_most, 0.001, "%s has a limit" % id)
	GameState.start_run(5)
	var noise: WeaponFamilyData = WeaponFamilies.SET.find(&"barulho")
	GameState.crew_size = 40
	assert_almost(noise.bonus_now(), 4.0 * noise.growth, 0.001, "noise follows the size of the crew")
	GameState.start_run(0)


func test_the_card_shows_the_last_level_from_the_first() -> void:
	for weapon: WeaponData in SHOP.weapons:
		var first: Array[EffectLine] = WeaponPower.card_lines(weapon, 1, false)
		var last: Array[EffectLine] = WeaponPower.card_lines(weapon, 4, false)
		assert_eq(first[-1].mood, EffectLine.Mood.DIM, "%s: dimmed at level I" % weapon.id)
		assert_true(last[-1].mood != EffectLine.Mood.DIM, "%s: lit at level IV" % weapon.id)


func test_the_damage_of_each_weapon_adds_up() -> void:
	_begin()
	_group()
	_crowd.rebuild_grid()
	_guardian.weapons.clear_weapons()
	for id: String in ["tesoura", "zarabatana", "borduna", "geleca"]:
		_guardian.weapons.set_weapon_level(_weapon(id), 2)
	for k: int in 240:
		_guardian.weapons._physics_process(1.0 / 60.0)
		_ground.step(1.0 / 60.0)
		_crowd.step(1.0 / 60.0)
	var ledger: WeaponLedger = _guardian.weapons.ledger
	var sum: float = 0.0
	for row: int in ledger.rows.size():
		assert_true(ledger.dealt(row, _crowd) > 0.0, "%s has its own damage" % ledger.rows[row].id)
		sum += ledger.dealt(row, _crowd)
	assert_eq(ledger.rows.size(), 4, "four rows")
	var weapons: float = _crowd.dealt[CrowdManager.Source.WEAPON]
	assert_almost(sum, weapons, weapons * 0.0001, "together they are the damage of the weapons")
	var shares: float = 0.0
	var written: int = 0
	for line: DamagePanel.Line in DamagePanel.lines_of(_crowd, ledger):
		shares += line.share
		written += line.percent
	assert_almost(shares, 1.0, 0.001, "the bars make 100%")
	assert_eq(written, 100, "and what is written too")
	_end()


func test_numbers_merge_grow_and_say_what_is_critical() -> void:
	var before: bool = Settings.show_damage_numbers
	Settings.show_damage_numbers = true
	var numbers: DamageNumbers = DamageNumbers.new()
	numbers.config = JUICE
	runner.add_child(numbers)
	assert_true(JUICE.damage_number_pool <= 40, "at most 40 on the screen")
	for k: int in 5:
		numbers.add_steady(7, Vector3(3.0, 0.0, 0.0), 2.0, DamageNumbers.Kind.NORMAL)
	assert_eq(numbers.active_count(), 1, "damage that goes on is one number")
	assert_almost(numbers.amount_of(0), 10.0, 0.001, "that adds up")
	assert_true(numbers.size_of(200.0, DamageNumbers.Kind.NORMAL) > numbers.size_of(5.0, DamageNumbers.Kind.NORMAL), "more damage, larger")
	assert_true(numbers.size_of(5.0, DamageNumbers.Kind.CRITICAL) >= numbers.size_of(5.0, DamageNumbers.Kind.NORMAL) * 1.4, "critical: about 50% larger")
	assert_almost(numbers.size_of(1000000.0, DamageNumbers.Kind.NORMAL), numbers.size_of(2000000.0, DamageNumbers.Kind.NORMAL), 0.0001, "with a limit")
	numbers.queue_free()
	Settings.show_damage_numbers = before


func test_the_crew_shows_no_numbers() -> void:
	var before: bool = Settings.show_damage_numbers
	Settings.show_damage_numbers = true
	_begin()
	var numbers: DamageNumbers = DamageNumbers.new()
	numbers.config = JUICE
	runner.add_child(numbers)
	_crowd.numbers = numbers
	var foe: int = _enemy(Vector3(3.0, 0.0, 0.0))
	_crowd.damage_source = CrowdManager.Source.HORDE
	_crowd.damage_unit(foe, 5.0, CrowdManager.TEAM_ALLY)
	assert_eq(numbers.shown_total, 0, "nothing for the crew")
	_crowd.damage_source = CrowdManager.Source.TRICK
	_crowd.damage_unit(foe, 5.0, CrowdManager.TEAM_ALLY)
	assert_eq(numbers.shown_total, 1, "but the powers show theirs")
	_crowd.numbers = null
	numbers.queue_free()
	_end()
	Settings.show_damage_numbers = before


func test_many_weapons_make_groups_of_sound() -> void:
	var config: AudioConfig = AudioManager.config
	AudioManager._weapon_window_usec = 0
	var heard: int = 0
	for id: StringName in [&"bow", &"hanger", &"tape", &"marbles", &"water", &"music_box"] as Array[StringName]:
		heard += 1 if AudioManager.play_weapon(id, 6) else 0
	assert_true(heard <= config.weapon_sounds, "only the first few of those that go off together (%d)" % heard)
