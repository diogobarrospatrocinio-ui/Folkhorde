extends UnitTest
## Etapa 6, before the stage: the coordinator's fixes (Escudo holds, bodyguards, heal after a wave,
## the shop is never sold out, boss bar below the HUD, golden flash).

const CONFIG: CrowdConfig = preload("res://data/crowd_config.tres")
const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const SAPO: UnitData = preload("res://data/units/sapo.tres")
const ESCUDO: FormationData = preload("res://data/formations/escudo.tres")
const INVESTIDA: FormationData = preload("res://data/formations/investida.tres")
const CACADA: FormationData = preload("res://data/formations/cacada.tres")
const SHOP: ShopConfig = preload("res://data/shop_config.tres")
const JUICE: JuiceConfig = preload("res://data/juice_config.tres")
const GUARDIAN_SCENE: PackedScene = preload("res://scenes/main/guardian.tscn")
const DT: float = 1.0 / 60.0
const ALLY: int = CrowdManager.TEAM_ALLY
const ENEMY: int = CrowdManager.TEAM_ENEMY
const T_SAPO: int = 0
const GUARDS_WANTED: int = 8
const GUARD_DISTANCE: float = 3.0


func _make_crowd(formation: FormationData) -> CrowdManager:
	GameState.start_run(66)
	var crowd: CrowdManager = CrowdManager.new()
	crowd.config = CONFIG
	crowd.arena_data = ARENA
	var types: Array[UnitData] = [SAPO]
	crowd.unit_types = types
	crowd.setup()
	crowd.guardian_active = true
	crowd.guardian_position = Vector3.ZERO
	crowd.guardian_forward = Vector2(0.0, -1.0)
	crowd.set_formation(formation)
	return crowd


func _near_guardian(crowd: CrowdManager, distance: float) -> int:
	var found: PackedInt32Array = PackedInt32Array()
	found.resize(200)
	return crowd.get_units_in_radius(crowd.guardian_position, distance, ALLY, found)


func test_escudo_keeps_the_ring_with_enemies_around() -> void:
	var crowd: CrowdManager = _make_crowd(ESCUDO)
	for k: int in 40:
		var a: float = TAU * float(k) / 40.0
		crowd.spawn_unit(T_SAPO, ALLY, Vector3(cos(a), 0.0, sin(a)) * 3.0)
	# Enemies that stay out of reach (rooted by being far away and re-placed every step).
	for k: int in 120:
		crowd.step(DT)
	var far: int = crowd.spawn_unit(T_SAPO, ENEMY, Vector3(9.0, 0.0, 0.0))
	for k: int in 20:
		crowd.step(DT)
	for i: int in 40:
		assert_ne(crowd.get_target(i), far, "nobody leaves the ring for an enemy 9 m away")
	var close: int = crowd.spawn_unit(T_SAPO, ENEMY, Vector3(-5.0, 0.0, 0.0))
	for k: int in 18:
		crowd.step(DT)
	var chasing: int = 0
	for i: int in 40:
		if crowd.is_alive(i) and crowd.get_team(i) == ALLY and crowd.get_target(i) == close:
			chasing += 1
	assert_true(chasing > 0, "an enemy at the ring is attacked (%d allies)" % chasing)
	assert_true(chasing < 40, "but not by the whole horde (%d allies)" % chasing)
	crowd.free()


func test_escudo_small_horde_covers_more_ground() -> void:
	assert_almost(ESCUDO.hold_radius_for(5), ESCUDO.hold_radius_small, 0.001, "few allies: wide reach")
	assert_almost(ESCUDO.hold_radius_for(60), ESCUDO.hold_radius, 0.001, "big horde: tight ring")
	assert_true(ESCUDO.hold_radius_for(20) < ESCUDO.hold_radius_small and ESCUDO.hold_radius_for(20) > ESCUDO.hold_radius, "in between")


func test_investida_and_cacada_keep_eight_guards() -> void:
	for formation: FormationData in [INVESTIDA, CACADA]:
		assert_true(formation.guard_count >= GUARDS_WANTED, "%s has guards" % formation.id)
		var crowd: CrowdManager = _make_crowd(formation)
		for k: int in 40:
			var a: float = TAU * float(k) / 40.0
			crowd.spawn_unit(T_SAPO, ALLY, Vector3(cos(a), 0.0, sin(a)) * (2.0 + float(k % 4)))
		for k: int in 90:
			crowd.step(DT)
		# Enemies on every side try to pull the horde away.
		for k: int in 24:
			var a: float = TAU * float(k) / 24.0
			crowd.spawn_unit(T_SAPO, ENEMY, Vector3(cos(a), 0.0, sin(a)) * 11.0)
		var least: int = 1000
		for k: int in 240:
			crowd.step(DT)
			least = mini(least, _near_guardian(crowd, GUARD_DISTANCE))
		assert_true(least >= GUARDS_WANTED, "%s: at least 8 allies within 3 m (%d)" % [formation.id, least])
		crowd.free()


func test_a_fallen_guard_is_replaced() -> void:
	var crowd: CrowdManager = _make_crowd(CACADA)
	for k: int in 20:
		crowd.spawn_unit(T_SAPO, ALLY, Vector3(float(k % 5) - 2.0, 0.0, float(floori(float(k) / 5.0)) - 2.0))
	crowd.step(DT)
	assert_eq(crowd.guard_total(), CACADA.guard_count, "every seat taken")
	var killed: int = 0
	for i: int in 20:
		if killed < 4 and crowd.is_guard(i):
			crowd.despawn_unit(i)
			killed += 1
	assert_eq(killed, 4, "4 guards removed")
	for k: int in 30:
		crowd.step(DT)
	assert_eq(crowd.guard_total(), CACADA.guard_count, "the seats were filled again")
	crowd.set_formation(ESCUDO)
	assert_eq(crowd.guard_total(), 0, "Escudo has no separate guards")
	crowd.free()


func test_guardian_heals_a_quarter_after_a_wave() -> void:
	GameState.start_run(1)
	var guardian: Guardian = GUARDIAN_SCENE.instantiate() as Guardian
	runner.add_child(guardian)
	assert_almost(guardian.data.wave_end_heal_fraction, 0.25, 0.0001, "25% (data)")
	guardian.hp = 10.0
	guardian.heal_after_wave()
	assert_almost(guardian.hp, 10.0 + guardian.max_hp() * 0.25, 0.001, "+25% of the max hp")
	guardian.hp = guardian.max_hp() - 1.0
	guardian.heal_after_wave()
	assert_almost(guardian.hp, guardian.max_hp(), 0.001, "never above the max")
	guardian.free()


func test_shop_is_never_sold_out() -> void:
	GameState.start_run(9)
	var shop: ShopSystem = ShopSystem.new()
	shop.config = SHOP
	var build: RunBuild = RunBuild.new()
	GameState.luz = 1000000
	var bought: int = 0
	for wave: int in range(2, 16):
		shop.open_shop(wave, build)
		assert_false(shop.is_sold_out(), "wave %d opens with something to buy" % wave)
		var ok: bool = true
		for turn: int in 6:
			for slot: int in shop.offers.size():
				if shop.offers[slot] != null and shop.buy(slot):
					bought += 1
				ok = ok and not shop.is_sold_out()
		assert_true(ok, "wave %d: never all sold out (%d bought)" % [wave, bought])
	shop.free()
	GameState.start_run(0)


func test_totem_doubles_the_spawn_weight_and_blesses() -> void:
	GameState.start_run(21)
	var totem: TotemData = preload("res://data/totems/totem_sapo.tres")
	var build: RunBuild = RunBuild.new()
	assert_almost(build.spawn_multiplier(&"sapo"), 1.0, 0.0001, "no Totem: normal")
	assert_eq(build.add_totem(totem), 1, "first copy")
	assert_almost(build.spawn_multiplier(&"sapo"), 2.0, 0.0001, "one Totem: twice as frequent")
	assert_eq(build.add_totem(totem), 2, "second copy")
	assert_almost(build.spawn_multiplier(&"sapo"), 3.0, 0.0001, "stack rule: +1x per copy")
	assert_almost(build.spawn_multiplier(&"morcego"), 1.0, 0.0001, "other tribes unchanged")
	build.add_totem(totem)
	assert_almost(build.blessed_chance(&"sapo"), 1.0, 0.03, "3 copies: nearly all arrive glowing")
	# A blessed enemy converts outside the aura.
	var crowd: CrowdManager = _make_crowd(ESCUDO)
	crowd.aura_radius = 1.0
	var plain: int = crowd.spawn_unit(T_SAPO, ENEMY, Vector3(20.0, 0.0, 0.0))
	var blessed: int = crowd.spawn_unit(T_SAPO, ENEMY, Vector3(-20.0, 0.0, 0.0))
	crowd.bless_unit(blessed)
	crowd.kill_unit(plain, ALLY)
	crowd.kill_unit(blessed, ALLY)
	assert_eq(crowd.ally_count, 1, "only the blessed one joined")
	assert_eq(crowd.get_team(blessed), ALLY, "same index, new team")
	assert_eq(crowd.get_flags(blessed) & CrowdManager.FLAG_BLESSED, 0, "the glow is gone")
	crowd.free()


func test_boss_bar_stays_below_the_legion_force_block() -> void:
	GameState.start_run(1)
	var hud: Hud = Hud.new()
	var bar: BossBar = BossBar.new()
	runner.add_child(hud)
	runner.add_child(bar)
	await tree().process_frame
	await tree().process_frame
	hud._fury_label.visible = true
	await tree().process_frame
	var block: Rect2 = hud.top_block_rect()
	assert_true(block.end.y <= bar.place(true).position.y, "in its place at the top, the boss name starts below level and Fury (%.0f <= %.0f)" % [block.end.y, bar.place(true).position.y])
	hud.free()
	bar.free()


func test_purification_flash_is_golden_short_and_soft() -> void:
	assert_true(JUICE.flash_color.r > JUICE.flash_color.b + 0.4, "gold, not white or grey")
	assert_true(JUICE.flash_alpha <= 0.4, "transparent")
	assert_true(JUICE.flash_seconds <= 0.3, "short")
	assert_true(JUICE.recruit_flash_alpha <= 0.4, "the boss flash too")
