extends Node
## Readability pictures (Etapa 7): the real game at a given wave, with a set number of allies
## and enemies, saved as PNG. Run it with tools/screenshots.sh, or:
##   res://scenes/art/scene_shots.tscn -- --wave=8 --allies=100 --enemies=150 --out=/dir
##   [--boss] [--mirror] [--trick=chule] [--chime=birra] [--times=1,3] [--force=N] [--seed=N] [--clean] [--at=x,z]
##   [--threats] [--altars] [--golden] [--marked] [--curse] [--shop] [--legends=N] [--title] [--looks] [--end] [--quality=low] [--touch] [--toast=KEY] [--pause]
## --boss starts the wave's boss, --mirror also brings the Cuca's second phase, --clean hides
## the interface, --threats starts the marked attacks, hunters and first event of the wave.
## --altars raises the four altars around the Guardian, --golden brings an Elite Dourada,
## --marked gives one kind of enemy the mark of a poster (golden thread),
## --legends=N opens the Caderno de Lendas with N challenges done (and --recipes=N its page of the
## Remendados with N recipes found), --title takes the title and its menus,
## --looks wears the looks of the Caderno, --end shows the end screen,
## --curse the Maldição da Cuca and --shop opens the shop.
## --say=N shows the line N of the Cuca, --sunrise makes the Cuca fall (with --boss), --prank
## lets a top steal a key, --cards opens a level-up (--cards=long: the longest texts).
## --purify sets off an Onda de Purificação, --weapons=all (or ids separated by commas) gives
## weapons at their last level, --evolve shows the light of an evolution.
## --life=0.2 leaves that part of the life, --luz=N gives scraps, --scraps drops scraps of every
## shape around the Guardian, --socks takes the choice of each sock, what touching it tells and the
## options (with --touch, at the size of a phone), --names shows the names of the pieces of the panel.
## --touch turns the phone layout on, --toast shows a message, --pause opens the pause menu,
## --fight=S lets S seconds of battle go by first (with --weapons).
## --options opens the options and --upgrade the change of the Truque.

const MAIN: PackedScene = preload("res://scenes/main/main.tscn")
const RING_NEAR: float = 6.5
const RING_FAR: float = 19.0

var _wave: int = 1
var _allies: int = 5
var _enemies: int = 25
var _force: int = 0
var _out: String = "user://"
var _with_boss: bool = false
var _mirror: bool = false
var _clean: bool = false
var _threats: bool = false
var _touch: bool = false
var _pause: bool = false
## Seconds of real fight, with the weapons, before anything is opened.
var _fight: float = 0.0
var _altars: bool = false
var _golden: bool = false
var _marked: bool = false
var _curse: bool = false
## --between=tally|chest|gift|doors|credit|big: a screen between two waves (after --wave), or the shop with
## a credit asked for, a bargain and a debt, or with one offer more.
var _between: String = ""
## --finds=cartola,capa_de_heroi: finds the sock already has.
var _finds: PackedStringArray = PackedStringArray()
var _shop: bool = false
## --stats: with --shop, the 14 attributes open and one of them explained.
var _stats: bool = false
## The shop with this many weapons in hand and the five kinds of offers (0 = as it comes).
var _hands: int = 0
## Slot that is selected in the shop.
var _pick: int = -1
## The weapon in hand that was touched.
var _touched: int = -1
## --shop=armas: a build of that path half way through the run, with Luz to spend.
var _shop_path: String = ""
## --sewing=guide|table|new|show: the Mesa de Costura (with --shop): its tab with the first step
## of the guide, the page, a recipe never made, the sewing itself.
var _sewing: String = ""
var _legends: int = -1
var _recipes: int = -1
var _title: bool = false
var _socks: bool = false
## Moments of the power shown on the big sock (--socks=0.9,1.8; seconds of its scene).
var _demo: PackedFloat64Array = PackedFloat64Array()
var _life: float = 1.0
var _luz: int = 0
var _scraps: bool = false
var _names: bool = false
var _end: bool = false
var _toast: String = ""
var _say: int = -1
var _sunrise: bool = false
var _prank: bool = false
var _cards: bool = false
## --cards=long: the three cards with the longest texts, at a level with a sum.
var _long_cards: bool = false
var _trick: String = ""
var _chime: String = ""
var _options: bool = false
var _upgrade: bool = false
var _purify: bool = false
var _evolve: bool = false
var _weapons: String = ""
var _at: Vector3 = Vector3.INF
var _times: PackedFloat64Array = PackedFloat64Array([1.0, 3.0])
var _main: Main


func _ready() -> void:
	SaveSystem.use_memory()
	for arg: String in OS.get_cmdline_user_args():
		var value: String = arg.get_slice("=", 1)
		match arg.get_slice("=", 0):
			"--wave":
				_wave = value.to_int()
			"--allies":
				_allies = value.to_int()
			"--enemies":
				_enemies = value.to_int()
			"--force":
				_force = value.to_int()
			"--out":
				_out = value
			"--times":
				_times = value.split_floats(",")
			"--boss":
				_with_boss = true
			"--threats":
				_threats = true
			"--altars":
				_altars = true
			"--marked":
				_marked = true
			"--golden":
				_golden = true
			"--curse":
				_curse = true
			"--sewing":
				_sewing = value
			"--shop":
				_shop = true
				_shop_path = value
			"--between":
				_between = value
			"--finds":
				_finds = value.split(",")
			"--stats":
				_stats = true
			"--hands":
				_shop = true
				_hands = value.to_int()
			"--pick":
				_pick = value.to_int()
			"--touched":
				_touched = value.to_int()
			"--recipes":
				_recipes = value.to_int()
				for k: int in mini(_recipes, SaveSystem.PATCHWORKS.recipes.size()):
					SaveSystem.find_recipe(SaveSystem.PATCHWORKS.recipes[k].id)
			"--legends":
				_legends = value.to_int()
			"--title":
				_title = true
			"--socks":
				_socks = true
				if arg.contains("="):
					_demo = value.split_floats(",")
			"--life":
				_life = value.to_float()
			"--luz":
				_luz = value.to_int()
			"--scraps":
				_scraps = true
			"--names":
				_names = true
			"--end":
				_end = true
			"--looks":
				for id: StringName in [&"tribo_27", &"elite_dourada"]:
					SaveSystem.complete(SaveSystem.CHALLENGES.find(id))
			"--quality":
				Settings.set_quality(Settings.Quality.LOW if value == "low" else Settings.Quality.HIGH, false)
			"--touch":
				_touch = true
			"--fight":
				_fight = value.to_float()
			"--pause":
				_pause = true
			"--options":
				_options = true
			"--upgrade":
				_upgrade = true
			"--toast":
				_toast = value
			"--say":
				_say = value.to_int()
			"--sunrise":
				_sunrise = true
			"--prank":
				_prank = true
			"--cards":
				_cards = true
				_long_cards = value == "long"
			"--clean":
				_clean = true
			"--at":
				var xz: PackedFloat64Array = value.split_floats(",")
				_at = Vector3(xz[0], 0.0, xz[1])
			"--purify":
				_purify = true
			"--evolve":
				_evolve = true
			"--weapons":
				_weapons = value
			"--trick":
				_trick = value
			"--chime":
				_chime = value
			"--locale":
				Settings.locale = value
				Settings.apply_locale()
			"--mirror":
				_with_boss = true
				_mirror = true
	GameState.guardian_invincible = true
	SaveSystem.set_setting(Hud.NAMES_SEEN, not _names)
	if _socks:
		await _pictures_of_the_socks()
		get_tree().quit()
		return
	if _title:
		await _picture_of_the_title()
		get_tree().quit()
		return
	_main = MAIN.instantiate() as Main
	add_child(_main)
	await _set_the_scene()
	await _take_pictures()
	get_tree().quit()


func _set_the_scene() -> void:
	var crowd: CrowdManager = _main.arena.crowd
	# No menus and no extra enemies while the pictures are taken.
	EventBus.enemy_killed.disconnect(_main.level_up._on_enemy_killed)
	if not _cards:
		_main.level_up.hold()
	_main.waves.set_physics_process(false)
	_main.arena.light_wave(_wave, 0.0)
	_main.waves.wave_number = _wave
	_main.waves.current = _main.waves.wave_set.wave(_wave)
	GameState.wave = _wave
	if _at.is_finite():
		_main.guardian.global_position = _at
		_main.guardian.reset_physics_interpolation()
		_main.camera.snap_to_target()
	if _touch:
		_main.touch_controls.set_enabled(true)
		_main.hud.set_touch_layout(true)
	if _wave > 1 and not crowd.no_allies:
		_main.hud.formation = _main.current_formation()
	var center: Vector3 = _main.guardian.global_position
	# A clock almost full, except with the whole life (then it is ready).
	_main.chime.marks = 7.0 if _life < 1.0 else float(_main.chime.config.marks)
	GameState.add_luz(_luz)
	_main.guardian.hp = _main.guardian.max_hp() * _life
	crowd.set_ally_cap(maxi(_allies, crowd.ally_cap))
	var types: int = crowd.unit_types.size() if _wave > 5 else 2
	var wanted_force: int = maxi(_force, _allies)
	for k: int in _allies - crowd.ally_count:
		var level: int = 1
		var each: float = float(wanted_force - crowd.legion_force) / float(maxi(_allies - crowd.ally_count, 1))
		while level < crowd.config.max_level and float(crowd.force_for_level(level)) < each * 0.9:
			level += 1
		var a: float = float(k) * CrowdManager.GOLDEN_ANGLE
		crowd.spawn_unit(k % types, CrowdManager.TEAM_ALLY, center + Vector3(cos(a), 0.0, sin(a)) * (1.5 + 0.55 * sqrt(float(k))), level)
	if _with_boss:
		var boss: Boss = _main.start_boss(_main.waves.wave_set.wave(_wave).boss)
		await get_tree().create_timer(boss.data.entrance_seconds * 0.6, true, false, true).timeout
		await _picture("entrada")
		await EventBus.boss_entered
		if _mirror:
			boss.take_damage(boss.hp - boss.data.max_hp * boss.data.fury_threshold * 0.98)
	var limit: float = _main.arena.half_size() - 1.0
	var tries: int = 0
	while crowd.enemy_count < _enemies and tries < _enemies * 4:
		var a: float = float(tries) * CrowdManager.GOLDEN_ANGLE
		var r: float = lerpf(RING_NEAR, RING_FAR, fmod(float(tries) * 0.618, 1.0))
		var at: Vector3 = center + Vector3(cos(a), 0.0, sin(a)) * r
		at = Vector3(clampf(at.x, -limit, limit), 0.0, clampf(at.z, -limit, limit))
		var made: int = crowd.spawn_unit(tries % types, CrowdManager.TEAM_ENEMY, at)
		if _marked and made >= 0 and tries % types == 0:
			crowd.bless_unit(made)
		tries += 1
	if _threats:
		var threats: ThreatDirector = _main.threats
		var data: WaveData = _main.waves.wave_set.wave(_wave)
		for k: int in 2:
			crowd.spawn_elite(k, center + Vector3(-5.0 + 10.0 * float(k), 0.0, -5.0))
		await get_tree().physics_frame
		threats.begin(data)
		threats._line_volley(3)
		threats._elite_slams()
		for k: int in 3:
			threats.spawn_hunter_near(data.hunter_unit, Vector2(center.x, center.z) + Vector2.from_angle(TAU * float(k) / 3.0 + 0.5) * 9.0)
		if not data.events.is_empty():
			threats._start_event(0)
	if _altars:
		_main.altars.clear()
		for k: int in _main.altars.config.altars.size():
			var plan: AltarSystem.Plan = AltarSystem.Plan.new()
			plan.data = _main.altars.config.altars[k]
			plan.at = center + Vector3(-7.5 + 5.0 * float(k), 0.0, -3.0 if k % 3 == 0 else -5.5)
			_main.altars._raise(plan)
		var far: AltarSystem.Plan = AltarSystem.Plan.new()
		far.data = _main.altars.config.altars[0]
		far.at = center + Vector3(20.0, 0.0, 12.0)
		_main.altars._raise(far)
	if _golden:
		crowd.make_golden(crowd.spawn_elite(0, center + Vector3(4.5, 0.0, -4.0)))
	print("[shots] wave %d: %d allies, %d enemies, force %d" % [_wave, crowd.ally_count, crowd.enemy_count, crowd.legion_force])


func _take_pictures() -> void:
	for layer: Node in _main.find_children("*", "CanvasLayer", true, false):
		if _clean:
			(layer as CanvasLayer).visible = false
	var done: float = 0.0
	_main.toast.clear()
	if _toast != "":
		_main.toast.show_message(tr(StringName(_toast)), 30.0)
	if _say >= 0:
		_main.cuca_balloon.say(tr(_main.cuca_voice.config.lines[_say].text_key))
	if _sunrise:
		_main.boss.take_damage(_main.boss.data.max_hp * 3.0)
	if _prank:
		var crowd: CrowdManager = _main.arena.crowd
		var at: Vector3 = _main.guardian.global_position + Vector3(-2.5, 0.0, 2.5)
		crowd.spawn_unit(crowd.type_index_of(SaciPrank.SACI), CrowdManager.TEAM_ALLY, at)
		crowd.spawn_unit(0, CrowdManager.TEAM_ENEMY, at + Vector3(-2.0, 0.0, 0.5))
		await get_tree().physics_frame
		await get_tree().physics_frame
		print("[shots] prank: %s" % _main.saci_prank.try_prank())
	if _fight > 0.0:
		if _weapons != "":
			_give_weapons()
		# Frames that nobody sees are not drawn (needs --fixed-fps; remove it if the game gets GPU
		# particles).
		RenderingServer.render_loop_enabled = false
		await get_tree().create_timer(_fight).timeout
		RenderingServer.render_loop_enabled = true
	if _cards:
		_main.level_up.add_xp(_main.level_up.xp_to_next())
		if _long_cards:
			var long_ones: Array[LevelUpCard] = []
			for boon: BoonData in _main.level_up.config.boons:
				if [&"chama_que_convida", &"bencao_da_fusao", &"um_por_todos"].has(boon.id):
					long_ones.append(LevelUpCard.for_boon(boon, 2))
			_main.level_up_screen.show_cards(long_ones)
	if _curse:
		_main.curse.start()
	if _legends >= 0:
		_fill_save(_legends)
		_main.legends.open_screen()
		_main.legends.show_page(_recipes >= 0)
	for id: String in _finds:
		_main.level_up.build.add_relic(load("res://data/relics/%s.tres" % id) as RelicData, 20)
	if _end:
		_fill_save(2)
		await _play_and_end()
	if _shop:
		GameState.luz = 40
		if _shop_path == "":
			_main.altars.shop.gifts = 1
		else:
			_fill_build(StringName(_shop_path))
		_main.shop.open_shop(_wave, _main.level_up.build)
		if _hands > 0:
			_fill_hands(_hands)
		if _sewing != "":
			_ready_to_sew()
		_main.shop_screen.open_screen()
		if _pick >= 0:
			_main.shop_screen.press_card(_pick)
		if _touched >= 0:
			_main.shop_screen.press_weapon(_touched)
		if _stats:
			_main.shop_screen.press_see_all()
		get_tree().paused = true
		if _sewing != "" and _sewing != "guide":
			_main.shop_screen.press_tab(true)
		if _sewing == "show":
			_main.shop_screen.table.press_sew()
	if _between != "":
		_open_between()
	if _pause or _options:
		_main.open_pause()
	if _options:
		_main.pause_screen.options_requested.emit()
	if _upgrade:
		_main.trick_screen.open_for(_main.ability, GameState.TRICKS.first_upgrade_wave)
		get_tree().paused = true
	if _weapons != "" and _fight <= 0.0:
		_give_weapons()
	if _purify:
		# The grid of the crowd has to know the enemies first.
		await get_tree().create_timer(0.6).timeout
		_main.effects.conversion.queue_wave(_main.guardian.global_position + Vector3(4.0, 0.0, -1.5))
	if _scraps:
		_drop_scraps()
	if _evolve:
		EventBus.weapon_evolved.emit(&"zarabatana", &"dardo_da_coruja")
	if _trick != "":
		_main.ability.wear(load("res://data/tricks/%s.tres" % _trick) as TrickData)
		_main.ability.use()
	if _chime != "":
		_main.chime.wear(load("res://data/chimes/%s.tres" % _chime) as ChimeData)
		_main.chime.marks = float(_main.chime.config.marks)
		_main.chime.use()
	for t: float in _times:
		await get_tree().create_timer(t - done).timeout
		done = t
		await _picture("%02ds" % roundi(t) if is_equal_approx(t, roundf(t)) else "%.1fs" % t)
	if _end:
		await _pictures_of_the_card()


func _open_between() -> void:
	var tally: WaveTally = WaveTally.new()
	var build: RunBuild = _main.level_up.build
	var pair: Array[WaveDoor] = _main.interlude.plan.doors_before(_wave)
	GameState.luz = 96
	get_tree().paused = true
	match _between:
		"tally":
			tally.wave = _wave
			tally.freed = 64
			tally.dodges = 7
			for door: DoorData in Interlude.DOORS.doors:
				if door.bonus_scraps > 0.0:
					tally.door = WaveDoor.new(door, pair[0].toys, Interlude.DOORS)
			tally.door_scraps = 14
			tally.swept_found = 22
			tally.swept_given = 11
			tally.debt = ShopDebt.new(RelicOffer.new(load("res://data/relics/coroa_de_papel.tres") as RelicData), 48)
			tally.debt_outcome = ShopDebt.Outcome.PAID
			tally.charged = 48
			tally.total = 96
			tally.star = WaveTally.Star.new()
			tally.star.icon = build.weapons[0].data.icon
			tally.star.name = tr(build.weapons[0].data.name_key)
			tally.star.damage = 1840.0
			_main.tally_screen.open_for(tally)
		"chest", "gift":
			var chests: Array[ChestScreen.Chest] = []
			var seen: Array[StringName] = []
			for k: int in 2:
				var chest: ChestScreen.Chest = ChestScreen.Chest.new()
				chest.by_door = _between == "gift"
				for n: int in 2 if chest.by_door else 1:
					chest.finds.append(_main.shop.draw_find(_wave, build, seen))
				chests.append(chest)
			_main.chest_screen.open_for(chests, _main.shop, build)
		"doors":
			if _sewing != "":
				_ready_to_sew()
			_main.door_screen.open_for(pair, _wave, _main.patchworks)
		"credit", "big":
			_fill_build(&"armas")
			GameState.luz = 18
			_main.shop.extra_offers = 1 if _between == "big" else 0
			_main.shop.free_rerolls = _main.shop.extra_offers
			_main.shop.last_wave = 15
			_main.shop.open_shop(_wave, build)
			_main.shop_screen.open_screen()
			for k: int in _main.shop.offers.size():
				if _between == "credit" and _main.shop.can_credit(k) and _main.shop.offers[k].defect == null:
					_main.shop_screen.press_buy(k)
					if _pick == 1:
						_main.shop_screen.press_buy(k)
					break


## Squares as in the game, and a few bows and rolls .
func _drop_scraps() -> void:
	var pickups: LuzPickups = _main.luz_pickups
	var center: Vector3 = _main.guardian.global_position
	for k: int in 26:
		var way: Vector2 = Vector2.from_angle(float(k) * CrowdManager.GOLDEN_ANGLE) * (3.2 + 0.2 * float(k))
		pickups.drop(center + Vector3(way.x, 0.0, way.y), 10 if k % 9 == 4 else (3 if k % 5 == 2 else 1))


func _pictures_of_the_socks() -> void:
	var title: TitleScreen = (load("res://scenes/main/title.tscn") as PackedScene).instantiate() as TitleScreen
	add_child(title)
	if _touch:
		Settings.menu_scale = Settings.HANDHELD_MENU_SCALE
	await _wait(0.6)
	title.press_play()
	for sock: GuardianData in title.socks.socks:
		title.select.line.peg_of(sock).grab_focus()
		await _wait(1.8)
		await _picture("meia_%s" % sock.id)
		for moment: float in _demo:
			title.select.demo().clock = moment
			title.select.demo().step(0.0)
			await _picture("poder_%s_%d" % [sock.id, roundi(moment * 100.0)])
	if not _demo.is_empty():
		return
	# The rest of the last one: what touching the big sock and each button opens.
	title.select.open_details()
	await _wait(0.3)
	await _picture("meia_detalhes")
	title.select.close_details()
	for kind: GuardianSelect.Kind in GuardianSelect.Kind.values() as Array[GuardianSelect.Kind]:
		title.select.open_options(kind)
		await _wait(0.3)
		await _picture("trocar_%d" % (kind + 1))
		title.select.options.close()


## A crew that can sew, with two Remendados already in it.
func _ready_to_sew() -> void:
	var table: PatchworkSystem = _main.patchworks
	var crowd: CrowdManager = _main.arena.crowd
	SaveSystem.set_setting(SewingShow.SEEN, _sewing != "guide")
	if table.sews_parts():
		for type_index: int in crowd.unit_types.size():
			crowd.freed_by_type[type_index] = [9, 14, 4, 7, 0, 2][type_index] as int
		table.threads = 2
		if _sewing != "guide":
			table.sew_part(table.build.weapons[0], table.config.part_of(&"onca"))
		return
	var recipes: Array[PatchworkData] = table.recipes_now(_wave)
	var made: int = 0 if _sewing == "guide" else mini(recipes.size() - 1, 2)
	for k: int in made + 1:
		var recipe: PatchworkData = recipes[k]
		for unit: UnitData in recipe.toys():
			for n: int in table.cost() + 1:
				crowd.spawn_over_cap(crowd.type_index_of(unit.id), Vector3(-3.0 - 0.5 * float(n), 0.0, 4.0 + float(k)))
		table.threads = 1
		if k < made:
			table.sew(recipe)
			SaveSystem.find_recipe(recipe.id)
	if _sewing == "table" or _sewing == "show":
		SaveSystem.find_recipe(recipes[made].id)


## Weapons, relics and Dons of a path, as in the middle of a run.
func _fill_build(path: StringName) -> void:
	var build: RunBuild = _main.level_up.build
	GameState.luz = 210
	for weapon: WeaponData in _main.shop.guardian_weapons + _main.shop.config.weapons:
		if weapon.paths.has(path) and build.has_weapon_room():
			build.add_weapon(weapon, 2, 40)
	if not build.weapons.is_empty() and build.has_weapon_room():
		build.add_weapon(build.weapons[-1].data, 2, 40)
	for relic: RelicData in _main.shop.config.relics:
		if relic.paths.has(path) and build.relics.size() < 7:
			build.add_relic(relic, 40)
			if relic.rarity == RelicData.Rarity.COMMON:
				build.add_relic(relic, 40)


## Weapons in hand, a few Achados and one offer of each kind: one weapon that combines, a rare
## Achado, one with two effects, a Pôster and another weapon.
func _fill_hands(count: int) -> void:
	var build: RunBuild = _main.level_up.build
	var config: ShopConfig = _main.shop.config
	GameState.luz = 210
	var sling: WeaponData = load("res://data/weapons/zarabatana.tres") as WeaponData
	while not build.weapons.is_empty():
		build.remove_weapon(build.weapons[0])
	build.weapon_slots = maxi(build.weapon_slots, count)
	var other: PackedStringArray = PackedStringArray(["borduna", "tesoura", "corneta"])
	for k: int in count:
		match k:
			0:
				build.add_weapon(sling, 1, 14)
			1, 3:
				build.add_weapon(sling, 2, 40)
			_:
				build.add_weapon(load("res://data/weapons/%s.tres" % other[mini(floori(float(k) / 2.0), 2) if k != 2 else 0]) as WeaponData, 1 + k % 3, 40)
	if count > 1:
		for id: String in ["presa_de_onca", "corda_de_tucum", "cuia_de_farinha", "cuia_de_farinha", "colar_de_dentes", "figa_de_guine", "olho_da_coruja", "corda_de_tucum"]:
			var relic: RelicData = load("res://data/relics/%s.tres" % id) as RelicData
			if relic.fits(build):
				build.add_relic(relic, 20)
	var rare: String = "corda_de_pular" if build.guardian_id == &"jaci" else "colar_de_dentes"
	var two: String = "presa_de_onca" if build.no_allies else "esteira_de_palha"
	var offers: Array[ShopOffer] = [WeaponOffer.new(sling, 1), RelicOffer.new(load("res://data/relics/%s.tres" % rare) as RelicData),
		RelicOffer.new(load("res://data/relics/%s.tres" % two) as RelicData), TotemOffer.new(config.totems[0]),
		WeaponOffer.new(load("res://data/weapons/geleca.tres") as WeaponData, 1)]
	_main.shop.offers = offers
	for offer: ShopOffer in offers:
		offer.update_price(config, _wave, build)


func _give_weapons() -> void:
	var wanted: PackedStringArray = _weapons.split(",")
	var levels: LevelUpConfig = _main.level_up.config
	var found: Array[WeaponData] = _main.shop.config.weapons.duplicate()
	for evolution: EvolutionData in levels.evolutions:
		found.append(evolution.evolved)
	for weapon: WeaponData in found:
		if wanted.has(String(weapon.id)) or (_weapons == "all" and _main.shop.config.weapons.has(weapon)):
			_main.guardian.weapons.set_weapon_level(weapon, weapon.max_level)


## A real Onda de Purificação, a few more seconds of battle and the end of the run (a victory
## in the last wave), so that the replay has something to show; then the Card da Partida.
func _play_and_end() -> void:
	var crowd: CrowdManager = _main.arena.crowd
	await get_tree().create_timer(2.2).timeout
	var at: Vector3 = _main.guardian.global_position
	var elite: int = crowd.spawn_elite(0, at + Vector3(2.5, 0.0, -2.0))
	if elite >= 0:
		crowd.kill_unit(elite, CrowdManager.TEAM_ALLY)
	await get_tree().create_timer(2.8).timeout
	if _wave >= 15:
		_main._on_victory()
	else:
		_main._on_guardian_died()


func _pictures_of_the_card() -> void:
	var screen: DefeatScreen = _main.defeat_screen
	screen.press_card()
	screen.card_panel.folder = _out
	await get_tree().create_timer(0.6).timeout
	for k: int in 2:
		screen.card_panel.save_card(k)
	await get_tree().create_timer(0.2).timeout
	await _picture("card")


## A save with the first [param done] challenges and something in the others.
func _fill_save(done: int) -> void:
	for k: int in SaveSystem.CHALLENGES.challenges.size():
		var challenge: ChallengeData = SaveSystem.CHALLENGES.challenges[k]
		if k < done or (done > 2 and challenge.is_look()):
			SaveSystem.complete(challenge)
		else:
			SaveSystem.set_progress(challenge, floori(float(challenge.target) * 0.6))
	SaveSystem.record_run({"max_force": 64, "biggest_purification": 19, "wave": 8})
	SaveSystem.find_evolution(&"rede_da_iara")


func _picture_of_the_title() -> void:
	var title: TitleScreen = (load("res://scenes/main/title.tscn") as PackedScene).instantiate() as TitleScreen
	add_child(title)
	await _wait(1.0)
	await _picture("titulo_novo")
	title.press_play()
	await _wait(0.4)
	await _picture("guardioes_novo")
	# The clothesline with each of the other socks selected.
	for sock: GuardianData in title.socks.socks.slice(1):
		title.select.look_at_sock(sock)
		await _wait(1.5)
		await _picture("varal_%s" % sock.id)
	title.select.close_screen()
	_fill_save(9)
	SaveSystem.set_daily_record(DailyChallenge.today(), 512)
	title.press_code()
	title.code_screen.set_typed("CA")
	await _wait(0.3)
	await _picture("codigo_a")
	title.code_screen.set_typed(ChallengeCode.encode(4821, title.socks.socks[0]))
	await _wait(0.3)
	await _picture("codigo_b")
	title.code_screen.close_screen()
	title.press_options()
	await _wait(0.3)
	await _picture("opcoes_pt")
	title.options.press_language("en")
	await _wait(0.2)
	await _picture("opcoes_en")
	title.options.close_screen()
	await _wait(0.2)
	await _picture("titulo_en")
	title.press_legends()
	await _wait(0.3)
	await _picture("caderno_en")
	title.legends.close_screen()
	Settings.set_language("pt_BR")
	title.press_legends()
	await _wait(0.3)
	await _picture("caderno")
	title.legends.close_screen()
	title.press_play()
	await _wait(0.4)
	await _picture("guardioes")


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _picture(tag: String) -> void:
	await RenderingServer.frame_post_draw
	var path: String = "%s/onda-%02d_%s.png" % [_out, _wave, tag]
	get_viewport().get_texture().get_image().save_png(path)
	print("[shots] %s" % path)
