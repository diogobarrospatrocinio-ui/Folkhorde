extends UnitTest
## The Mesa de Costura (Grande Atualização, Parte 2): Linhas Douradas, the seven Remendados with
## their three levels, what happens when one falls, and the pieces of the holey sock.

const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const CONFIG: PatchworkConfig = preload("res://data/patchwork_config.tres")
const COMMON: GuardianData = preload("res://data/guardians/ibere.tres")
const GENERAL: GuardianData = preload("res://data/guardians/general.tres")
const HOLEY: GuardianData = preload("res://data/guardians/jaci.tres")
const BABY: GuardianData = preload("res://data/guardians/bebe.tres")
const DT: float = 1.0 / 60.0
const ALLY: int = CrowdManager.TEAM_ALLY
const ENEMY: int = CrowdManager.TEAM_ENEMY

var _main: Main


func _open(sock: GuardianData = BABY) -> void:
	GameState.chosen_guardian = sock
	GameState.chosen_weapon = null
	_main = MAIN_SCENE.instantiate() as Main
	tree().root.add_child(_main)
	await tree().process_frame
	_main.set_physics_process(false)
	_main.waves.running = false
	_main.arena.crowd.set_physics_process(false)
	_main.guardian.set_physics_process(false)
	_main.guardian.weapons.set_physics_process(false)
	_main.arena.crowd.despawn_team(ENEMY)
	_main.arena.crowd.despawn_team(ALLY)
	GameState.wave = 1


func _close() -> void:
	_main.queue_free()
	tree().paused = false
	GameState.chosen_guardian = null
	GameState.chosen_weapon = null
	await tree().process_frame
	await tree().process_frame


func _table() -> PatchworkSystem:
	return _main.patchworks


func _recipe(id: StringName) -> PatchworkData:
	return CONFIG.recipe(id)


func _give(recipe: PatchworkData, force: int = 6) -> void:
	for unit: UnitData in recipe.toys():
		_allies(unit, force)


func _allies(unit: UnitData, count: int, level: int = 1) -> void:
	var crowd: CrowdManager = _main.arena.crowd
	for k: int in count:
		crowd.spawn_over_cap(crowd.type_index_of(unit.id), Vector3(-4.0 - 0.6 * float(k % 6), 0.0, 5.0 + 0.6 * floorf(float(k) / 6.0)), level)


func _sew(id: StringName, level: int = 1) -> PatchworkToy:
	var recipe: PatchworkData = _recipe(id)
	for k: int in level:
		_table().threads = 1
		_give(recipe, _table().cost())
		_main.arena.crowd.recompute_legion_force()
		assert_true(_table().sew(recipe) != null, "%s: sewn" % id)
	var toy: PatchworkToy = _table().toy_of(id)
	toy.set_physics_process(false)
	_main.arena.crowd.recompute_legion_force()
	return toy


func _enemies(count: int, center: Vector3, spacing: float = 0.7, hp: float = 5000.0) -> PackedInt32Array:
	var crowd: CrowdManager = _main.arena.crowd
	var out: PackedInt32Array = PackedInt32Array()
	# Sturdy ones that do not hurt.
	crowd.night_hp = hp / crowd.unit_types[crowd.type_index_of(&"sapo")].max_hp
	crowd.night_damage = 0.0
	crowd.set_wave(1)
	for k: int in count:
		var a: float = TAU * float(k) / float(count)
		var i: int = crowd.spawn_unit(crowd.type_index_of(&"sapo"), ENEMY, center + Vector3(cos(a), 0.0, sin(a)) * spacing)
		out.append(i)
	crowd.step(DT)
	return out


func _run(toy: PatchworkToy, seconds: float) -> void:
	for k: int in ceili(seconds / DT):
		_main.arena.crowd.step(DT)
		_main.ground_effects._physics_process(DT)
		if _main.arena.crowd.is_sewn(toy.row):
			toy.step(DT)


func _use_power(toy: PatchworkToy, seconds: float) -> void:
	toy.rest_left = 0.0
	var before: int = toy.powers_total
	_run(toy, seconds)
	assert_true(toy.powers_total > before, "%s: it used its power" % toy.original.id)


func test_the_seven_recipes_of_the_design() -> void:
	var wanted: Dictionary[StringName, Array] = {
		&"sapo_bomba": [&"sapo", &"morcego", 3], &"pterodatilo": [&"morcego", &"onca", 4], &"helicoptero": [&"morcego", &"saci", 6],
		&"discoteca": [&"saci", &"curupira", 8], &"rei_do_barulho": [&"curupira", &"onca", 8], &"sapomovel": [&"sapo", &"mula", 11], &"dino_turbo": [&"onca", &"mula", 11]}
	assert_eq(CONFIG.recipes.size(), wanted.size(), "seven")
	for id: StringName in wanted:
		var recipe: PatchworkData = CONFIG.recipe_of(wanted[id][0] as StringName, wanted[id][1] as StringName)
		assert_true(recipe != null and recipe.id == id, "%s: its two toys" % id)
		assert_eq(CONFIG.recipe_of(wanted[id][1] as StringName, wanted[id][0] as StringName), recipe, "%s: in any order" % id)
		assert_eq(recipe.first_wave, wanted[id][2] as int, "%s: wave" % id)
		assert_eq(recipe.top_level(), 3, "%s: three levels" % id)
		assert_true(recipe.walks_as == recipe.toy_a or recipe.walks_as == recipe.toy_b, "%s: walks like one of them" % id)
		assert_ne(recipe.walks_as.id, &"mula", "%s: a second charge would start by itself" % id)
	assert_eq(CONFIG.recipe_of(&"sapo", &"sapo"), null, "never two equal toys")
	assert_eq(CONFIG.recipe_of(&"sapo", &"onca"), null, "a pair without a recipe")
	assert_eq(CONFIG.weapon_parts.size(), 6, "a piece of each toy")


func test_each_body_is_light_and_has_its_joints() -> void:
	for recipe: PatchworkData in CONFIG.recipes:
		var triangles: int = 0
		for s: int in recipe.mesh.get_surface_count():
			var arrays: Array = recipe.mesh.surface_get_arrays(s)
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			triangles += floori(float(indices.size()) / 3.0)
		assert_true(triangles > 400 and triangles <= 1500, "%s: %d triangles" % [recipe.id, triangles])
		var parts: int = recipe.rig.joints.size()
		assert_true(parts <= PatchworkRigData.MOST, "%s: %d parts" % [recipe.id, parts])
		for list: int in [recipe.rig.hangs_from.size(), recipe.rig.drives.size(), recipe.rig.axes.size(), recipe.rig.amounts.size(), recipe.rig.speeds.size(), recipe.rig.phases.size()]:
			assert_eq(list, parts, "%s: every list of the rig" % recipe.id)
		assert_eq(recipe.rig.drives.count(PatchworkRigData.Drive.EYE), 2, "%s: two eyes that open" % recipe.id)
		assert_true(recipe.icon != null, "%s: icon" % recipe.id)
		# About twice a common toy.
		var tall: float = recipe.mesh.get_aabb().size.y
		assert_true(tall > recipe.toy_a.body_height * 1.4 and tall > recipe.toy_b.body_height * 1.05, "%s: %.2f m tall" % [recipe.id, tall])


func test_an_elite_and_a_boss_leave_a_golden_thread() -> void:
	await _open()
	assert_eq(_table().threads, 0, "nothing in the beginning")
	EventBus.elite_defeated.emit(&"sapo", Vector3.ZERO)
	assert_eq(_table().threads, 1, "an elite")
	EventBus.boss_defeated.emit(&"nobody")
	assert_eq(_table().threads, 2, "a boss")
	await _close()
	var first: int = 0
	var waves: WaveSet = load("res://data/waves/wave_set.tres") as WaveSet
	for k: int in waves.waves.size():
		if first == 0 and (waves.waves[k].elite_count > 0 or waves.waves[k].is_boss_wave):
			first = k + 1
	assert_eq(first, 3, "the first one arrives in wave 3")
	await _open(COMMON)
	assert_eq(_table().threads, 1, "the common sock starts with one")
	assert_eq(_table().cost(), 4, "and pays less")
	await _close()


func test_the_cost_is_counted_in_force_and_the_change_comes_back() -> void:
	await _open(BABY)
	assert_eq(_table().cost(), 5, "the baby sock pays 5 of each")
	await _close()
	await _open(GENERAL)
	var crowd: CrowdManager = _main.arena.crowd
	var recipe: PatchworkData = _recipe(&"sapo_bomba")
	_table().threads = 1
	_allies(recipe.toy_a, 5)
	_allies(recipe.toy_b, 6)
	crowd.recompute_legion_force()
	assert_eq(_table().block_of(recipe), PatchworkSystem.Block.FORCE, "five are not enough")
	assert_eq(_table().sew(recipe), null, "refused")
	assert_eq(_table().threads, 1, "and nothing was taken")
	# 5 small ones and one Chefão (9): 14 of Force; it must be left with 8.
	_allies(recipe.toy_a, 1, 3)
	crowd.recompute_legion_force()
	assert_eq(_table().force_of(recipe.toy_a), 14, "a Grandão counts what it is worth")
	assert_eq(_table().block_of(recipe), PatchworkSystem.Block.NONE, "now it can")
	assert_true(_table().sew(recipe) != null, "sewn")
	crowd.recompute_legion_force()
	assert_eq(_table().threads, 0, "one Linha")
	assert_eq(_table().force_of(recipe.toy_a), 8, "exactly 6 were paid")
	assert_eq(_table().force_of(recipe.toy_b), 0, "and 6 of the other")
	await _close()


func test_paying_takes_the_small_ones_first() -> void:
	await _open()
	var crowd: CrowdManager = _main.arena.crowd
	var frog: UnitData = _recipe(&"sapo_bomba").toy_a
	_allies(frog, 7)
	_allies(frog, 1, 2)
	_table().pay(frog, 6)
	crowd.recompute_legion_force()
	var page: PackedInt32Array = PackedInt32Array()
	page.resize(20)
	var type_index: int = crowd.type_index_of(frog.id)
	assert_eq(crowd.list_common_allies(type_index, 1, page), 1, "one small one left")
	assert_eq(crowd.list_common_allies(type_index, 2, page), 1, "the Grandão stays")
	await _close()


func test_a_patchwork_is_an_ally_outside_the_cap_and_counts_for_both_tribes() -> void:
	await _open()
	var crowd: CrowdManager = _main.arena.crowd
	var toy: PatchworkToy = _sew(&"sapo_bomba")
	crowd.recompute_legion_force()
	assert_true(crowd.is_sewn(toy.row), "its row")
	assert_true(toy.body != null and toy.body.is_inside_tree(), "its own body")
	assert_eq(crowd.ally_count - crowd.sewn_count, 0, "it takes no place of the crew")
	for unit: UnitData in toy.original.toys():
		assert_eq(crowd.legion_force_of_type(crowd.type_index_of(unit.id)), CONFIG.tribe_force, "%s: 3 of Force" % unit.id)
		assert_eq(_table().force_of(unit), 0, "and it cannot be sewn again")
	await _close()


func test_sewing_again_raises_the_level_and_the_power_changes() -> void:
	await _open()
	var crowd: CrowdManager = _main.arena.crowd
	var toy: PatchworkToy = _sew(&"sapo_bomba")
	var hp: float = crowd.get_max_hp(toy.row)
	assert_eq(toy.level, 1)
	assert_eq((toy.data() as PuddlePatchwork).puddles, 1, "one puddle")
	assert_eq(_sew(&"sapo_bomba"), toy, "the same one")
	assert_eq(_table().living.size(), 1, "not another")
	assert_eq(toy.level, 2)
	assert_eq((toy.data() as PuddlePatchwork).puddles, 3, "three puddles")
	assert_true(crowd.get_max_hp(toy.row) > hp * 1.3, "stronger")
	_sew(&"sapo_bomba")
	assert_eq(toy.level, 3)
	assert_true((toy.data() as PuddlePatchwork).burst > 1.0, "they burst")
	_table().threads = 5
	_give(toy.original)
	crowd.recompute_legion_force()
	assert_eq(_table().block_of(toy.original), PatchworkSystem.Block.TOP, "level 3 is the last")
	assert_eq((_recipe(&"sapo_bomba") as PuddlePatchwork).puddles, 1, "the recipe itself never changes")
	await _close()


func test_four_at_most_and_six_for_the_general() -> void:
	for sock: GuardianData in [BABY, GENERAL] as Array[GuardianData]:
		await _open(sock)
		var most: int = 6 if sock == GENERAL else 4
		assert_eq(_table().cap(), most, "%s" % sock.id)
		for k: int in most:
			_sew(CONFIG.recipes[k].id)
		_table().threads = 1
		_give(CONFIG.recipes[most])
		_main.arena.crowd.recompute_legion_force()
		assert_eq(_table().block_of(CONFIG.recipes[most]), PatchworkSystem.Block.FULL, "%s: no place" % sock.id)
		assert_eq(_table().block_of(CONFIG.recipes[0]), PatchworkSystem.Block.FORCE if _table().force_of(CONFIG.recipes[0].toy_a) < 6 or _table().force_of(CONFIG.recipes[0].toy_b) < 6 else PatchworkSystem.Block.NONE, "%s: a living one can still be raised" % sock.id)
		await _close()


func test_a_fall_gives_the_toys_back_and_keeps_the_level() -> void:
	await _open()
	var crowd: CrowdManager = _main.arena.crowd
	var toy: PatchworkToy = _sew(&"pterodatilo", 2)
	assert_eq(toy.level, 2)
	crowd.despawn_team(ENEMY)
	var recipe: PatchworkData = toy.original
	crowd.damage_unit(toy.row, 1.0e7, ENEMY)
	for k: int in 30:
		crowd.step(DT)
	assert_eq(_table().living.size(), 0, "it fell")
	crowd.recompute_legion_force()
	for unit: UnitData in recipe.toys():
		assert_eq(_table().force_of(unit), CONFIG.toys_back, "%s: two small ones" % unit.id)
		assert_eq(crowd.legion_force_of_type(crowd.type_index_of(unit.id)), CONFIG.toys_back, "and nothing lent")
	assert_eq(_table().level_of(recipe.id), 2, "the level is remembered")
	assert_eq(_table().next_level(recipe), 2, "and comes back")
	assert_eq(_sew(&"pterodatilo").level, 2, "sewn again with it")
	await _close()


func test_every_power_hurts_at_every_level() -> void:
	for recipe: PatchworkData in CONFIG.recipes:
		for level: int in [1, 3]:
			await _open()
			var crowd: CrowdManager = _main.arena.crowd
			var toy: PatchworkToy = _sew(recipe.id, level)
			_enemies(9, toy.place() + Vector3(3.0, 0.0, 0.0), 1.0)
			var before: float = crowd.dealt[CrowdManager.Source.PATCHWORK]
			_use_power(toy, 4.0)
			assert_true(crowd.dealt[CrowdManager.Source.PATCHWORK] > before, "%s level %d: its own damage" % [recipe.id, level])
			assert_eq(crowd.dealt[CrowdManager.Source.HORDE], 0.0, "%s: not counted as the crew" % recipe.id)
			await _close()


func test_the_frog_bomb_glues_them() -> void:
	await _open()
	var crowd: CrowdManager = _main.arena.crowd
	var toy: PatchworkToy = _sew(&"sapo_bomba")
	var there: PackedInt32Array = _enemies(6, toy.place() + Vector3(4.0, 0.0, 0.0), 0.6)
	_use_power(toy, 1.2)
	var stuck: int = 0
	for j: int in there:
		if crowd.status_left(j, CrowdManager.Status.ROOT) > 0.0:
			stuck += 1
	assert_true(stuck >= 3, "%d of 6 stuck" % stuck)
	await _close()


func test_the_pterodactyl_and_the_helicopter_carry_and_let_go() -> void:
	for id: StringName in [&"pterodatilo", &"helicoptero"] as Array[StringName]:
		await _open()
		var crowd: CrowdManager = _main.arena.crowd
		var toy: PatchworkToy = _sew(id)
		_enemies(7, toy.place() + Vector3(1.5, 0.0, 0.0), 1.2)
		toy.rest_left = 0.0
		var highest: float = 0.0
		var most: int = 0
		for k: int in 240:
			_run(toy, DT)
			most = maxi(most, toy.held.size())
			for j: int in toy.held:
				highest = maxf(highest, crowd.get_lift(j))
			if toy.powers_total > 0 and not toy.is_busy():
				break
		assert_true(most >= 1, "%s: took %d" % [id, most])
		assert_true(highest > 1.0, "%s: %.1f m up" % [id, highest])
		assert_true(toy.held.is_empty(), "%s: let go" % id)
		for j: int in crowd.unit_capacity():
			if crowd.is_alive(j) and crowd.get_team(j) == ENEMY:
				assert_almost(crowd.get_lift(j), 0.0, 0.01, "%s: everybody on the ground" % id)
		await _close()


func test_a_fall_in_the_middle_of_a_flight_drops_whoever_was_carried() -> void:
	await _open()
	var crowd: CrowdManager = _main.arena.crowd
	var toy: PatchworkToy = _sew(&"helicoptero")
	_enemies(5, toy.place() + Vector3(1.0, 0.0, 0.0), 1.0)
	toy.rest_left = 0.0
	_run(toy, 0.6)
	assert_true(toy.held.size() > 0, "carrying")
	var held: PackedInt32Array = toy.held.duplicate()
	crowd.damage_unit(toy.row, 1.0e7, ENEMY)
	for k: int in 30:
		crowd.step(DT)
	for j: int in held:
		assert_almost(crowd.get_lift(j), 0.0, 0.01, "back on the ground")
	await _close()


func test_the_disco_stuns_and_the_king_strengthens() -> void:
	await _open()
	var crowd: CrowdManager = _main.arena.crowd
	var disco: PatchworkToy = _sew(&"discoteca")
	# At once, without waiting for the beat of the music that plays.
	crowd.drawing = false
	var there: PackedInt32Array = _enemies(5, disco.place(), 1.5)
	_use_power(disco, 0.3)
	assert_true(crowd.status_left(there[0], CrowdManager.Status.STUN) > 0.0, "stunned on the beat")
	await _close()
	await _open()
	crowd = _main.arena.crowd
	var king: PatchworkToy = _sew(&"rei_do_barulho")
	var friend: int = crowd.spawn_over_cap(crowd.type_index_of(&"sapo"), king.place() + Vector3(1.0, 0.0, 0.0))
	var calm: float = crowd.ally_blow(friend, 100.0)
	_enemies(4, king.place() + Vector3(4.0, 0.0, 0.0))
	_use_power(king, 0.6)
	assert_almost(crowd.ally_blow(friend, 100.0) / calm, 1.25, 0.01, "the crew hits 25% harder")
	await _close()


func test_the_frogmobile_lands_on_them_and_the_dino_leaves_fire() -> void:
	await _open()
	var toy: PatchworkToy = _sew(&"sapomovel")
	var target: Vector3 = toy.place() + Vector3(6.0, 0.0, 0.0)
	_enemies(8, target, 0.6)
	_use_power(toy, 0.9)
	assert_true(toy.place().distance_to(target) < 2.0, "it landed there")
	await _close()
	await _open()
	toy = _sew(&"dino_turbo")
	_enemies(8, toy.place() + Vector3(5.0, 0.0, 0.0), 0.6)
	toy.rest_left = 0.0
	_run(toy, 0.8)
	assert_true(_main.ground_effects.active_count() >= 4, "fire on the way: %d" % _main.ground_effects.active_count())
	await _close()


func test_the_carrinho_recipes_are_the_strongest() -> void:
	# Damage of one power on the same group, by the rest between two of them.
	var done: Dictionary[StringName, float] = {}
	for recipe: PatchworkData in CONFIG.recipes:
		await _open()
		var crowd: CrowdManager = _main.arena.crowd
		var toy: PatchworkToy = _sew(recipe.id)
		_enemies(16, toy.place() + Vector3(4.0, 0.0, 0.0), 1.4)
		toy.rest_left = 0.0
		_run(toy, 12.0)
		done[recipe.id] = crowd.dealt[CrowdManager.Source.PATCHWORK] / 12.0
		await _close()
	print("[patchworks] damage per second: %s" % done)
	for id: StringName in done:
		if id != &"sapomovel" and id != &"dino_turbo":
			assert_true(done[&"sapomovel"] > done[id] and done[&"dino_turbo"] > done[id], "%s is weaker than the ones with the Carrinho" % id)


func test_the_holey_sock_sews_pieces_onto_her_weapons() -> void:
	await _open(HOLEY)
	var crowd: CrowdManager = _main.arena.crowd
	var build: RunBuild = _main.level_up.build
	assert_true(_table().sews_parts(), "pieces, not Remendados")
	var weapon: OwnedWeapon = build.weapons[0]
	var part: WeaponPartData = CONFIG.part_of(&"morcego")
	_table().threads = 2
	crowd.freed_by_type[crowd.type_index_of(&"morcego")] = 5
	assert_eq(_table().part_block(weapon, part), PatchworkSystem.Block.FORCE, "five pieces are not enough")
	crowd.freed_by_type[crowd.type_index_of(&"morcego")] = 8
	var reach: float = _main.guardian.weapons.runtimes[0].reach_factor()
	assert_true(_table().sew_part(weapon, part), "sewn")
	assert_eq(_table().pieces(part.unit), 2, "six pieces")
	assert_eq(_table().threads, 1, "one Linha")
	assert_almost(_main.guardian.weapons.runtimes[0].reach_factor() / reach, 1.3, 0.001, "30% farther")
	assert_eq(_table().part_block(weapon, CONFIG.part_of(&"sapo")), PatchworkSystem.Block.TAKEN, "one piece each")
	build.add_weapon(weapon.data, weapon.level)
	build.combine(weapon)
	assert_eq(weapon.part, part, "the piece stays when two weapons become one")
	build.remove_weapon(weapon)
	assert_eq(_table().pieces(part.unit), 8, "and comes back when the weapon goes")
	await _close()


func test_what_each_piece_adds_to_a_blow() -> void:
	for part: WeaponPartData in CONFIG.weapon_parts:
		await _open(HOLEY)
		var crowd: CrowdManager = _main.arena.crowd
		var weapons: WeaponSystem = _main.guardian.weapons
		var here: PackedInt32Array = _enemies(3, _main.guardian.global_position + Vector3(4.0, 0.0, 0.0), 1.0)
		var hp: float = crowd.get_hp(here[1]) + crowd.get_hp(here[2])
		for k: int in 60:
			weapons.parts.apply(part, weapons, here[0], crowd.get_unit_position(here[0]), 10.0, true)
			weapons.parts.step(DT, weapons)
		var others: float = hp - crowd.get_hp(here[1]) - crowd.get_hp(here[2])
		match part.unit.id:
			&"sapo":
				assert_almost(others, 360.0, 1.0, "it jumps to another one with 60%")
			&"onca":
				assert_true(weapons.parts.wounds_total > 0 and crowd.get_hp(here[0]) < crowd.get_max_hp(here[0]), "a wound that hurts")
			&"curupira":
				assert_true(crowd.status_left(here[0], CrowdManager.Status.STUN) > 0.0, "stunned sooner or later")
			&"mula":
				assert_true(_main.ground_effects.active_count() > 0, "fire on the ground")
			&"saci":
				var far: float = crowd.get_unit_position(here[0]).distance_to(_main.guardian.global_position)
				for k: int in 12:
					crowd.step(DT)
				assert_true(crowd.get_unit_position(here[0]).distance_to(_main.guardian.global_position) < far - 0.3, "closer")
			&"morcego":
				assert_almost(part.reach_bonus, 0.3, 0.001, "reach")
		await _close()


func test_the_texts_have_the_numbers_of_the_data() -> void:
	for locale: String in ["pt_BR", "en"]:
		TranslationServer.set_locale(locale)
		for recipe: PatchworkData in CONFIG.recipes:
			var lines: PackedStringArray = recipe.texts(3)
			assert_eq(lines.size(), 3, "%s: a line per level" % recipe.id)
			for text: String in lines + PackedStringArray([tr_of(recipe.name_key), tr_of(recipe.hint_key)]):
				assert_false(text.contains("{") or text.contains("PATCH_") or text.contains("?"), "%s: %s" % [recipe.id, text])
		for part: WeaponPartData in CONFIG.weapon_parts:
			assert_false(part.rule_text().contains("{") or part.rule_text().contains("PART_"), part.rule_text())
	TranslationServer.set_locale("pt_BR")


func tr_of(key: StringName) -> String:
	return TranslationServer.translate(key)
