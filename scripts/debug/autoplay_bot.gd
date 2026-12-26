class_name AutoplayBot
extends Node
## Test robot (debug builds only): plays a run by itself so the cloud session can check
## waves 1–N for errors and record a video. Started by Main with the user argument
## --autoplay (after "--"). Options: --autoplay-invincible, --autoplay-still (does not
## walk), --autoplay-menu-delay=S (waits S seconds on each level-up and shop screen, for
## videos), --autoplay-waves=N (quit after
## wave N ends), --autoplay-seconds=S (quit after S seconds of play), --seed=N,
## --autoplay-perf (time every system with PerfProbe and print the breakdown at the end),
## --autoplay-report=S (status line every S seconds, default 10), --autoplay-digest (adds the
## digest of the whole fight to it, to prove that two versions play the same run), --autoplay-skip-to=N
## (skips waves with F2 until wave N, to reach a boss quickly; the horde stays small),
## --autoplay-force=N (once there, adds a mixed horde up to N of Legion Force),
## --autoplay-level=N (starts with the cards of N levels, so that a late wave is a fair fight),
## --autoplay-dodge (reads the marks on the ground and gets out of them, DodgePilot),
## --autoplay-title=S (starts on the title screen and opens the run through the menus after S
## seconds, for videos: run title.tscn), --autoplay-end=S (after the run, S seconds of the end screen and then the Card, for videos).
##
## --autoplay-blind (with --headless: skips all the drawing work, about a third of the time; same run),
## --film (with --write-movie: draws only the pieces of the run that go into the video, FilmCut).
## --path=ID (chooses like a player of that path, or at random: BuildPilot).
##
## It walks slow circles around the centre, picks level-up cards (an evolution first, then
## the first card; one reroll every third level-up; "Pular" when there is nothing to take),
## uses the Guardian ability whenever it is ready and enemies are near, uses the Oferenda when
## it is ready and the horde can spare it, buys what it can afford in the shop (rerolls once, locks an offer it cannot afford), and
## cycles the formations every few seconds after they unlock. It only uses the same input
## actions and public methods a player's clicks would use.

const ORBIT_RADIUS: float = 6.0
const ORBIT_SPEED: float = 0.35
const MOVE_STRENGTH: float = 0.75
const FORMATION_SECONDS: float = 9.0
const REPORT_SECONDS: float = 10.0
## The robot only gives an Oferenda with a horde and a fight big enough.
## The robot rings the Badalada with this many enemies in the arena, or against a boss.
const CHIME_MIN_ENEMIES: int = 25
## Ticks it keeps the stick on the enemies when a Truque goes where she walks.
const AIM_TICKS: int = 4
## It looks this far, in this many directions, and waits for this many enemies.
const AIM_REACH: float = 7.0
const AIM_WAYS: int = 12
const AIM_LEAST: int = 4
## The circle it walks with the Linha Solta.
const LOOP_AHEAD: float = 0.45
const LOOP_RADIUS: float = 2.6
## Against the Cuca the robot fights at this distance from a cauldron.
const CAULDRON_DISTANCE: float = 4.0
## How long the Card da Partida stays open with --autoplay-end.
const CARD_SECONDS: float = 6.0

var main: Main
## After the run: seconds on the end screen (replay) before the Card da Partida (videos).
var end_seconds: float = 0.0
var quit_after_wave: int = 0
var quit_after_seconds: float = 0.0
var stand_still: bool = false
## Steering of the robot that dodges (null = the old circles).
var pilot: DodgePilot
## Who shops and picks the cards (--path=ID; null = the first thing it can pay).
var chooser: BuildPilot
var menu_delay: float = 0.0
var report_seconds: float = REPORT_SECONDS
var skip_to_wave: int = 0
var wanted_force: int = 0
var wanted_level: int = 0

var _menu_wait: float = 0.0

var _time: float = 0.0
var _aim: Vector2 = Vector2.ZERO
var _aim_ticks: int = 0
var _found: PackedInt32Array = PackedInt32Array()
var _loop_center: Vector3 = Vector3.ZERO
var _loop_angle: float = 0.0
var _formation_timer: float = 0.0
var _report_timer: float = 0.0
var _digest: bool = false
var _choices: int = 0
var _shops: int = 0
## Buying on the screen, one thing at a time.
var _shopping: bool = false
var _perf: bool = false
## Hits taken per source.
var _hits: Dictionary[StringName, int] = {}
var _elites: PackedInt32Array = PackedInt32Array()
## How it moves among the enemies (StanceLog).
var _stance: StanceLog
var _perf_frames_start: int = 0
var _perf_ticks_start: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--autoplay-invincible":
			GameState.set_guardian_invincible(true)
		elif arg == "--autoplay-still":
			stand_still = true
		elif arg == "--autoplay-dodge":
			pilot = DodgePilot.new(main)
		elif arg.begins_with("--autoplay-menu-delay="):
			menu_delay = arg.trim_prefix("--autoplay-menu-delay=").to_float()
		elif arg.begins_with("--autoplay-waves="):
			quit_after_wave = arg.trim_prefix("--autoplay-waves=").to_int()
		elif arg.begins_with("--autoplay-seconds="):
			quit_after_seconds = arg.trim_prefix("--autoplay-seconds=").to_float()
		elif arg == "--autoplay-perf":
			_perf = true
		elif arg.begins_with("--autoplay-report="):
			report_seconds = maxf(arg.trim_prefix("--autoplay-report=").to_float(), 0.5)
		elif arg == "--autoplay-digest":
			_digest = true
		elif arg.begins_with("--autoplay-skip-to="):
			skip_to_wave = arg.trim_prefix("--autoplay-skip-to=").to_int()
		elif arg.begins_with("--autoplay-force="):
			wanted_force = arg.trim_prefix("--autoplay-force=").to_int()
		elif arg.begins_with("--autoplay-level="):
			wanted_level = arg.trim_prefix("--autoplay-level=").to_int()
		elif arg.begins_with("--autoplay-end="):
			end_seconds = arg.trim_prefix("--autoplay-end=").to_float()
		elif arg == "--autoplay-blind":
			_close_eyes()
		elif arg == "--film" or arg == "--film=between":
			var film: FilmCut = FilmCut.new()
			film.between = arg != "--film"
			film.main = main
			add_child(film)
	_found.resize(main.arena.crowd.unit_capacity())
	_stance = StanceLog.new(main)
	if BuildPilot.wanted() != &"":
		chooser = BuildPilot.new(BuildPilot.wanted(), main)
	if _perf:
		PerfProbe.enabled = true
		PerfProbe.reset()
		_perf_frames_start = Engine.get_process_frames()
		_perf_ticks_start = Engine.get_physics_frames()
		add_child(FrameProbe.new(FrameProbe.Role.START))
		add_child(FrameProbe.new(FrameProbe.Role.END))
	if DebugArgs.no_powers():
		main.ability.off = true
		main.chime.off = true
	EventBus.trick_landed.connect(_on_trick_landed)
	EventBus.wave_ended.connect(_on_wave_ended)
	EventBus.run_ended.connect(_on_run_ended)
	EventBus.guardian_damaged.connect(_on_guardian_damaged)
	print("[bot] autoplay on (quit after wave %d, %.0f s; invincible %s)" % [quit_after_wave, quit_after_seconds, GameState.guardian_invincible])


## --autoplay-blind: nobody is watching, so nothing that is only seen is worked out. The run is
## the same tick by tick (compare it with --autoplay-digest).
func _close_eyes() -> void:
	if DisplayServer.get_name() != "headless":
		return
	main.arena.crowd.drawing = false
	main.arena.crowd.set_process(false)
	var only_seen: Array[Node] = [main.hud, main.boss_bar, main.altar_markers, main.touch_controls, main.camera,
		main.ground_effects, main.hazards, main.actions, main.guardian.weapons.ring, main.guardian.weapons.props, main.guardian.weapons.marks, main.effects.particles,
		main.effects.damage_numbers, main.effects.elite_bars, main.effects.strikes, AudioManager.music, main]
	for node: Node in only_seen:
		node.set_process(false)
	# The poses, the screens, the replay and the 3D itself: nobody is there to see them. The big
	# texts stay, because the run waits for some of them.
	for node: Node in [main.guardian, main.patchworks, main.golden_elite, main.curse] as Array[Node]:
		node.set_process(false)
	for child: Node in main.get_children():
		if child is CanvasLayer:
			_rest(child)
	main.replay.recording = false
	main.replay.set_physics_process(false)
	main.get_viewport().disable_3d = true


func _rest(node: Node) -> void:
	node.set_process(false)
	for child: Node in node.get_children(true):
		_rest(child)


## Reads --seed=N (Main calls it before starting the run). Returns -1 when absent.
func _physics_process(delta: float) -> void:
	if main == null or main.is_run_over() or _shopping:
		return
	if main.level_up.choosing or main.interlude.is_open():
		_menu_wait += delta
		if _menu_wait < menu_delay:
			return
		_menu_wait = 0.0
		if main.level_up.choosing:
			_choose_card()
		elif main.trick_screen.visible:
			main.trick_screen.choose(chooser.choose_upgrade(main.trick_screen.upgrades()) if chooser != null else 0)
		elif main.tally_screen.visible:
			main.tally_screen.press()
		elif main.chest_screen.visible:
			_open_chest()
		elif main.door_screen.visible:
			main.door_screen.choose(chooser.best_door(main.door_screen.doors) if chooser != null else 0)
		elif main.shop.is_open:
			_use_shop()
		return
	if main.is_cinematic():
		return
	if main.level_up.level < wanted_level and main.waves.running:
		main.level_up.add_xp(main.level_up.xp_to_next() - main.level_up.xp)
		return
	if skip_to_wave > 0 and main.waves.running and GameState.wave < skip_to_wave and not _boss_is_leaving():
		EventBus.debug_skip_wave_requested.emit()
		return
	if wanted_force > 0 and main.waves.running and GameState.wave >= skip_to_wave:
		print("[bot] horde added: %d units, force %d" % [_add_horde(wanted_force), main.arena.crowd.legion_force])
		wanted_force = 0
	_time += delta
	_stance.watch(delta)
	_move()
	if main.formations_unlocked:
		_formation_timer += delta
		if _formation_timer >= FORMATION_SECONDS:
			_formation_timer = 0.0
			_tap(&"formation_next")
	_use_skills()
	_report_timer += delta
	if _report_timer >= report_seconds:
		_report_timer = 0.0
		_report()
	if quit_after_seconds > 0.0 and _time >= quit_after_seconds:
		_report()
		print("[bot] time limit reached")
		_print_perf()
		quit_after_seconds = 0.0
		AudioManager.quit_after_silence(0)


## A boss of a skipped wave still walks away: the next one must not enter over it.
func _boss_is_leaving() -> bool:
	return main.boss != null and is_instance_valid(main.boss) and main.boss.state == Boss.State.FLEEING


## A horde of every type around the Guardian, with the levels that the cap needs to reach
## [param force]. Returns how many units were added.
func _add_horde(force: int) -> int:
	var crowd: CrowdManager = main.arena.crowd
	var made: int = 0
	while crowd.legion_force < force and crowd.ally_count < crowd.ally_cap:
		var each: float = float(force - crowd.legion_force) / float(crowd.ally_cap - crowd.ally_count)
		var level: int = 1
		while level < crowd.config.max_level and float(crowd.force_for_level(level)) < each:
			level += 1
		var a: float = float(made) * CrowdManager.GOLDEN_ANGLE
		var at: Vector3 = main.guardian.global_position + Vector3(cos(a), 0.0, sin(a)) * (1.5 + 0.55 * sqrt(float(made)))
		if crowd.spawn_unit(made % crowd.unit_types.size(), CrowdManager.TEAM_ALLY, at, level) < 0:
			break
		made += 1
	return made


func _use_skills() -> void:
	var crowd: CrowdManager = main.arena.crowd
	var g: Vector3 = main.guardian.global_position
	var fighting: bool = crowd.get_nearest(g, CrowdManager.TEAM_ENEMY, 8.0) >= 0 or (main.boss != null and is_instance_valid(main.boss) and main.boss.is_hostile())
	if not fighting:
		return
	var trick: TrickData = main.ability.data()
	if main.ability.is_ready() and _wants_trick(trick):
		_aim_at_enemies(trick)
		_tap(&"ability")
	elif main.chime.is_ready() and (crowd.enemy_count >= CHIME_MIN_ENEMIES or (main.boss != null and is_instance_valid(main.boss) and main.boss.is_hostile())):
		_tap(&"offering")


## A roll is kept for the attacks; the rest waits for a few enemies where it goes.
func _wants_trick(trick: TrickData) -> bool:
	if trick is TumbleTrick:
		return pilot == null or pilot.wants_dash
	if main.boss != null and is_instance_valid(main.boss) and main.boss.is_hostile():
		return true
	if trick is PullTrick or trick is ThreadTrick:
		return main.arena.crowd.get_units_in_radius(main.guardian.global_position, AIM_REACH, CrowdManager.TEAM_ENEMY, _found) >= AIM_LEAST
	return _enemies_along(_thickest_way()) >= AIM_LEAST


## A Truque goes where she walks: like a player, the robot turns to where most enemies are.
func _aim_at_enemies(trick: TrickData) -> void:
	var way: Vector2 = _thickest_way()
	if trick is ThreadTrick:
		_loop_center = main.guardian.global_position + Vector3(way.x, 0.0, way.y) * LOOP_RADIUS
		_loop_angle = (-way).angle()
	elif not trick is TumbleTrick:
		_aim = way
		_aim_ticks = AIM_TICKS
		_set_axis(&"move_left", &"move_right", way.x)
		_set_axis(&"move_up", &"move_down", way.y)


func _thickest_way() -> Vector2:
	var best: Vector2 = main.ability.direction_to_enemies()
	var most: int = _enemies_along(best)
	for k: int in AIM_WAYS:
		var way: Vector2 = Vector2.from_angle(TAU * float(k) / float(AIM_WAYS))
		var count: int = _enemies_along(way)
		if count > most:
			most = count
			best = way
	return best


func _enemies_along(way: Vector2) -> int:
	var at: Vector3 = main.guardian.global_position + Vector3(way.x, 0.0, way.y) * AIM_REACH * 0.5
	return main.arena.crowd.get_units_in_band(at, way, 1.8, AIM_REACH * 0.5, CrowdManager.TEAM_ENEMY, _found)


func _move() -> void:
	if stand_still:
		return
	if _aim_ticks > 0:
		_aim_ticks -= 1
		_set_axis(&"move_left", &"move_right", _aim.x)
		_set_axis(&"move_up", &"move_down", _aim.y)
		return
	var g: Vector3 = main.guardian.global_position
	var angle: float = _time * ORBIT_SPEED
	var goal: Vector3 = Vector3(cos(angle), 0.0, sin(angle)) * ORBIT_RADIUS
	var threading: bool = main.ability.data() is ThreadTrick and main.ability.active_left > 0.0
	if threading:
		# Always half a metre ahead on the circle.
		var at: Vector2 = Vector2(g.x - _loop_center.x, g.z - _loop_center.z)
		_loop_angle = at.angle() if at.length() > 0.3 else _loop_angle
		goal = _loop_center + Vector3(cos(_loop_angle + LOOP_AHEAD), 0.0, sin(_loop_angle + LOOP_AHEAD)) * LOOP_RADIUS
	var to_goal: Vector2 = Vector2(goal.x - g.x, goal.z - g.z)
	var dir: Vector2 = to_goal.normalized() * MOVE_STRENGTH if to_goal.length() > 0.5 else Vector2.ZERO
	if pilot != null:
		if threading:
			pass
		elif main.boss is CucaBoss and main.boss.is_hostile():
			var fight: Vector2 = _towards_cauldron(main.boss as CucaBoss, g, Vector2.ZERO)
			goal = g + Vector3(fight.x, 0.0, fight.y) * 4.0
		elif main.boss != null and is_instance_valid(main.boss) and main.boss.is_hostile() and not main.boss is SerpentBoss:
			# Close enough for the horde to fight it.
			var b: Vector3 = main.boss.global_position
			var from_boss: Vector2 = Vector2(g.x - b.x, g.z - b.z)
			from_boss = from_boss.normalized().rotated(0.35) * 5.5 if from_boss.length() > 0.1 else Vector2(5.5, 0.0)
			goal = b + Vector3(from_boss.x, 0.0, from_boss.y)
		var steered: Vector2 = pilot.steer(Vector2(goal.x, goal.z))
		# Who draws a circle finishes it, and leaves it only for a marked attack.
		dir = to_goal.normalized() if threading and pilot.feels_safe() else steered
		_set_axis(&"move_left", &"move_right", dir.x)
		_set_axis(&"move_up", &"move_down", dir.y)
		return
	# Like a player: step out of a telegraphed boss leap and keep some distance from a boss.
	var boss: Boss = main.boss
	if boss != null and is_instance_valid(boss):
		if boss is CucaBoss and boss.is_hostile():
			dir = _towards_cauldron(boss as CucaBoss, g, dir)
		var danger: Vector3 = boss.attack_point if boss.is_telegraph_visible() else boss.global_position
		var keep: float = 6.5 if boss.is_telegraph_visible() else 5.0
		if boss is SerpentBoss:
			# The body is everywhere: only the head and the marked place matter.
			keep = 5.5 if boss.is_telegraph_visible() else 3.0
		for spot: Vector3 in boss.attack_points:
			if Vector2(g.x - spot.x, g.z - spot.z).length() < boss.danger_radius + 1.0:
				danger = spot
				keep = boss.danger_radius + 1.0
				break
		var away: Vector2 = Vector2(g.x - danger.x, g.z - danger.z)
		if boss.is_line_telegraph_visible():
			# Side step out of the line of fire.
			dir = away.orthogonal().normalized()
		elif (boss.is_hostile() or boss.is_telegraph_visible()) and away.length() < keep:
			dir = (away.normalized() if away.length() > 0.01 else Vector2.RIGHT) * MOVE_STRENGTH
	_set_axis(&"move_left", &"move_right", dir.x)
	_set_axis(&"move_up", &"move_down", dir.y)


## Against the Cuca: brings the horde to the nearest lit cauldron.
func _towards_cauldron(cuca: CucaBoss, g: Vector3, fallback: Vector2) -> Vector2:
	var best: Vector3 = Vector3.INF
	for part: int in range(1, cuca.parts.size()):
		if cuca.part_open[part] != 0 and (not best.is_finite() or g.distance_squared_to(cuca.parts[part]) < g.distance_squared_to(best)):
			best = cuca.parts[part]
	if not best.is_finite():
		best = cuca.global_position
	var to: Vector2 = Vector2(best.x - g.x, best.z - g.z)
	if to.length() < CAULDRON_DISTANCE:
		return fallback if to.length() > CAULDRON_DISTANCE - 1.0 else -to.normalized() * MOVE_STRENGTH
	return to.normalized() * MOVE_STRENGTH


func _set_axis(negative: StringName, positive: StringName, value: float) -> void:
	if value > 0.05:
		Input.action_release(negative)
		Input.action_press(positive, value)
	elif value < -0.05:
		Input.action_release(positive)
		Input.action_press(negative, -value)
	else:
		Input.action_release(negative)
		Input.action_release(positive)


## Presses an action for one physics frame (like a key tap).
func _tap(action: StringName) -> void:
	Input.action_press(action)
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(action)


func _choose_card() -> void:
	var system: LevelUpSystem = main.level_up
	if chooser != null:
		chooser.choose_card()
		return
	_choices += 1
	if _choices % 3 == 0 and system.rerolls_left > 0:
		system.reroll()
		print("[bot] level-up reroll")
		return
	var cards: Array[LevelUpCard] = system.cards
	if cards.is_empty():
		system.skip()
		print("[bot] level-up skip (+Luz)")
		return
	var pick: int = 0
	for k: int in cards.size():
		if cards[k].kind == LevelUpCard.Kind.EVOLUTION:
			pick = k
			break
	print("[bot] level %d: picked %s (level %d)" % [system.level - system.pending + 1, cards[pick].item_id(), cards[pick].new_level])
	main.level_up_screen.choose(pick)


func _open_chest() -> void:
	var pick: int = chooser.best_find(main.chest_screen.chest()) if chooser != null else 0
	if pick < 0:
		main.chest_screen.trade()
	else:
		main.chest_screen.choose(pick)


## With --autoplay-menu-delay the purchases of a path are made on the screen, one step at a time.
func _use_shop() -> void:
	var shop: ShopSystem = main.shop
	_shops += 1
	print("[eco] wave=%d earned=%d picked=%d left=%d given=%d inside=%d outside=%d luz=%d fight_inside=%.0f fight_outside=%.0f errands=%d" % [main.waves.wave_number, GameState.luz_earned, main.luz_pickups.collected_total,
		main.luz_pickups.swept_found, main.luz_pickups.swept_given, main.stats.kills_inside, main.stats.kills_outside, GameState.luz,
		pilot.seconds_inside if pilot != null else 0.0, pilot.seconds_outside if pilot != null else 0.0, pilot.errands if pilot != null else 0])
	if chooser != null and menu_delay > 0.0:
		_shopping = true
		await chooser.shop_on_screen(menu_delay)
		_shopping = false
		return
	if chooser != null:
		var before: int = shop.purchases
		chooser.use_shop()
		print("[bot] shop closed (bought %d, Luz %d)" % [shop.purchases - before, GameState.luz])
		main.shop_screen.close_screen()
		return
	BuildPilot.sew(main)
	for k: int in shop.offers.size():
		if shop.can_buy(k):
			print("[bot] shop: bought %s for %d" % [shop.offers[k].offer_id(), shop.offers[k].price])
			main.shop_screen.press_buy(k)
	if shop.rerolls_done == 0 and GameState.luz >= shop.reroll_cost() + 10:
		print("[bot] shop: reroll for %d" % shop.reroll_cost())
		main.shop_screen.press_reroll()
		for k: int in shop.offers.size():
			if shop.can_buy(k):
				main.shop_screen.press_buy(k)
	for k: int in shop.offers.size():
		var offer: ShopOffer = shop.offers[k]
		if offer != null and not offer.locked:
			shop.toggle_lock(k)
			print("[bot] shop: locked %s" % offer.offer_id())
			break
	print("[bot] shop closed (Luz %d)" % GameState.luz)
	main.shop_screen.close_screen()


func _report() -> void:
	var crowd: CrowdManager = main.arena.crowd
	print("[bot] t=%.0fs wave=%d left=%.0fs allies=%d enemies=%d force=%d fusions=%d hp=%.0f/%.0f level=%d luz=%d luz_ground=%d projectiles=%d formation=%s" % [
		GameState.run_time, GameState.wave, main.waves.time_left_in_wave(), crowd.ally_count, crowd.enemy_count,
		crowd.legion_force, crowd.fusions_total, main.guardian.hp, main.guardian.max_hp(), main.level_up.level,
		GameState.luz, main.luz_pickups.active_count(), main.projectiles.active_count(), main.current_formation().id])
	if _digest:
		print("[bot] digest=%d guardian=%s luz=%d combat=%d" % [crowd.state_digest(), var_to_str(main.guardian.global_position), GameState.luz_earned, GameState.rng_combat.state])
	var boss: Boss = main.boss
	if boss != null and is_instance_valid(boss):
		var b: Vector3 = boss.global_position
		var g: Vector3 = main.guardian.global_position
		print("[bot] boss %s state=%s hp=%.0f/%.0f fury=%s distance=%.1f attacks=%d summoned=%d" % [
			boss.data.id, Boss.State.keys()[boss.state], boss.hp, boss.max_hp, str(boss.fury),
			Vector2(b.x - g.x, b.z - g.z).length(), boss.attacks_done, boss.summoned_total])
		if boss is CucaBoss:
			var cuca: CucaBoss = boss as CucaBoss
			print("[bot] cuca phase=%d cauldrons=%d corrupted=%d mirror=%d/%d purified=%d" % [
				cuca.phase, cuca.cauldrons_lit(), cuca.corrupted_total, cuca.mirror_alive(), cuca.mirror_spawned, cuca.mirror_purified])
	if crowd.enemy_elite_count > 0:
		_elites.resize(8)
		var count: int = crowd.list_enemy_elites(_elites)
		for k: int in count:
			var e: int = _elites[k]
			var p: Vector3 = crowd.get_unit_position(e)
			print("[bot] elite #%d at (%.1f, %.1f) hp=%.0f/%.0f target=%d" % [e, p.x, p.z, crowd.get_hp(e), crowd.get_max_hp(e), crowd.get_target(e)])


func _on_guardian_damaged(amount: float, hp_left: float) -> void:
	var source: StringName = main.guardian.last_hit_source
	_hits[source] = _hits.get(source, 0) + 1
	_stance.hit(source)
	print("[hit] t=%.1f wave=%d source=%s amount=%.1f hp=%.1f doing=%s aim=%d near=%.1f speed=%.1f trick=%.1f" % [GameState.run_time, GameState.wave, source, amount, hp_left,
		pilot.doing if pilot != null else &"-", _aim_ticks, pilot.nearest_seen() if pilot != null else 0.0, main.guardian.velocity.length(), main.ability.active_left])


## Who hit the Guardian so far, and how many marks it got out of.
func _report_hits() -> void:
	var parts: PackedStringArray = PackedStringArray()
	for source: StringName in _hits:
		parts.append("%s=%d" % [source, _hits[source]])
	print("[bot] hits: %s | marks=%d dodged=%d hit=%d lines=%d slams=%d hunters=%d events=%d absorbed=%d" % [
		" ".join(parts) if not parts.is_empty() else "none", main.hazards.marked_total, main.hazards.dodged_total,
		main.hazards.guardian_hits_total, main.threats.line_attacks, main.threats.slams, main.threats.hunters_total,
		main.threats.events_started, main.arena.crowd.absorbed_hits_total])


func _on_wave_ended(wave_number: int) -> void:
	_report()
	_report_hits()
	_stance.report()
	print("[bot] wave %d ended" % wave_number)
	if quit_after_wave > 0 and wave_number >= quit_after_wave:
		print("[bot] wave limit reached")
		_print_perf()
		AudioManager.quit_after_silence(0)


func _on_run_ended(victory: bool, _stats: Dictionary) -> void:
	_report_hits()
	_stance.report()
	var arms: PackedStringArray = PackedStringArray()
	var ledger: WeaponLedger = main.guardian.weapons.ledger
	for row: int in ledger.rows.size():
		arms.append("%s=%.0f" % [ledger.rows[row].id, ledger.dealt(row, main.arena.crowd)])
	print("[arsenal] %s" % " ".join(arms))
	if main.boss != null and is_instance_valid(main.boss) and main.boss.is_hostile():
		print("[boss] %s won, fight=%.0fs" % [main.boss.data.id, main.boss.fight_seconds])
	print("[bot] run ended, victory=%s" % victory)
	_print_perf()
	if end_seconds > 0.0:
		_show_the_end()
		return
	AudioManager.quit_after_silence(0)


## The end screen with its replay, then the Card da Partida.
func _show_the_end() -> void:
	set_physics_process(false)
	await get_tree().create_timer(end_seconds, true, false, true).timeout
	main.defeat_screen.press_card()
	await get_tree().create_timer(CARD_SECONDS, true, false, true).timeout
	AudioManager.quit_after_silence(0)


func _print_perf() -> void:
	if not _perf:
		return
	print(PerfProbe.report(Engine.get_process_frames() - _perf_frames_start, Engine.get_physics_frames() - _perf_ticks_start))


func _on_trick_landed(trick_id: StringName, hits: int) -> void:
	print("[trick] %s hit %d, wave %d, t=%.1f" % [trick_id, hits, GameState.wave, GameState.run_time])
