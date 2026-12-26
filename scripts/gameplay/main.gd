class_name Main
extends Node3D
## Root of the game scene: starts a run and wires every system. Flow (Etapa 4):
## wave -> (level-up choices whenever XP fills) -> wave ends: enemies leave, Luz on the
## ground is collected -> shop -> next wave ... -> after the last wave, the "Amanhecer"
## victory placeholder. The game is paused while a level-up choice or the shop is open.
## Etapa 5: elites and the Onda de Purificação (Effects), and boss waves: cinematic
## entrance (paused, letterbox, camera on the boss, name card), the fight, then the
## recruitment (freeze frame, giant text, the boss joins the legion) or, on timeout, the
## boss flees. The boss flow is the same for every BossData.

const RECRUIT_TOAST_SECONDS: float = 3.0
const BIG_TOAST_SECONDS: float = 3.0
const PATCH_TOAST_SECONDS: float = 3.4
const FORMATION_TOAST_SECONDS: float = 3.0
const THREAT_TOAST_SECONDS: float = 2.6
const RECRUIT_TEXT_COLOR: Color = Color(1.0, 0.85, 0.35)
const RECRUIT_FONT_SIZE: int = 92
const RECRUIT_TRAUMA: float = 0.6
const PHASE2_TEXT_COLOR: Color = Color(0.9, 0.45, 1.0)
const PHASE2_FONT_SIZE: int = 72
const GOLDEN_FONT_SIZE: int = 84
const GOLDEN_TEXT_SECONDS: float = 1.8
const ALTAR_TOAST_SECONDS: float = 3.2
const CHALLENGE_NOTE_SECONDS: float = 4.0
const STORY_TOAST_SECONDS: float = 5.0
## Layers of the panel and of the touch buttons (main.tscn).
const HUD_LAYER: int = 10
## Option of the save: the hint of the golden marks was already shown.
const GOLD_SEEN: String = "gold_seen"
const TOUCH_LAYER: int = 20
const TITLE_SCENE: String = "res://scenes/main/title.tscn"
const PASSIVE_SOURCE: StringName = &"guardian_passive"
const NIGHTS: NightSet = preload("res://data/modes/night_set.tres")
const LOOK_HORDE: StringName = &"horda_encantada"
const LOOK_PATCHES: StringName = SaveSystem.LOOK_PATCHES
const LOOK_GUARDIAN: StringName = &"guardiao_dourado"

@export var formation_config: FormationConfig

@onready var arena: Arena = $Arena
@onready var guardian: Guardian = $Guardian
@onready var camera: FollowCamera = $FollowCamera
@onready var waves: WaveManager = $WaveManager
@onready var luz_pickups: LuzPickups = $LuzPickups
@onready var projectiles: ProjectileSystem = $Projectiles
@onready var ground_effects: GroundEffects = $GroundEffects
@onready var hazards: HazardSystem = $Hazards
@onready var threats: ThreatDirector = $Threats
@onready var actions: ActionSystem = $Actions
@onready var triggers: TriggerSystem = $Triggers
@onready var tribes: TribeSystem = $Tribes
@onready var relics: RelicSystem = $Relics
@onready var chime: ChimeSystem = $Chime
@onready var patchworks: PatchworkSystem = $Patchworks
@onready var bed_eyes: BedEyes = $BedEyes
@onready var ability: GuardianAbility = $Ability
@onready var touch_controls: TouchControls = $TouchControls
@onready var level_up: LevelUpSystem = $LevelUpSystem
@onready var shop: ShopSystem = $ShopSystem
@onready var hud: Hud = $Hud
@onready var toast: Toast = $Toast
@onready var level_up_screen: LevelUpScreen = $LevelUpScreen
@onready var shop_screen: ShopScreen = $ShopScreen
@onready var trick_screen: TrickScreen = $TrickScreen
@onready var tally_screen: TallyScreen = $TallyScreen
@onready var chest_screen: ChestScreen = $ChestScreen
@onready var door_screen: DoorScreen = $DoorScreen
@onready var interlude: Interlude = $Interlude
@onready var pause_screen: PauseScreen = $PauseScreen
@onready var defeat_screen: DefeatScreen = $DefeatScreen
@onready var stats: RunStats = $RunStats
@onready var effects: Effects = $Effects
@onready var boss_bar: BossBar = $BossBar
@onready var altars: AltarSystem = $Altars
@onready var curse: CurseSystem = $Curse
@onready var golden_elite: GoldenElite = $GoldenElite
@onready var altar_markers: AltarMarkers = $AltarMarkers
@onready var challenges: ChallengeTracker = $Challenges
@onready var legends: LegendsScreen = $Legends
@onready var options: OptionsScreen = $Options
@onready var cuca_voice: CucaVoice = $CucaVoice
@onready var cuca_balloon: CucaBalloon = $CucaBalloon
@onready var challenge_note: ChallengeNote = $ChallengeNote
@onready var saci_prank: SaciPrank = $SaciPrank
@onready var sun_sweep: SunSweep = $SunSweep
@onready var freed: FreedPower = $FreedPower
@onready var dodge_blast: DodgeBlast = $DodgeBlast
@onready var crew_posts: CrewPosts = $CrewPosts
@onready var body_patches: BodyPatches = $BodyPatches
@onready var replay: ReplayRecorder = $Replay

var formations_unlocked: bool = false
var formation_index: int = 0
var _run_over: bool = false
var _shop_pending: bool = false
## Sizes of Grandão already explained in this run ("sapo2").
var _thread_told: bool = false
var _big_seen: Dictionary[StringName, bool] = {}
## Kinds of creature already presented in this run (the first of each one that joins).
var _met: Dictionary[StringName, bool] = {}
## The boss of the current boss wave (fighting, recruiting or fleeing), or null.
var boss: Boss
## Bosses that joined the legion (they stay for the rest of the run).
var legendary_allies: Array[Boss] = []
var _cinematic: bool = false
## The Cuca fell: the sunrise plays, nothing else can happen.
var _victory_scene: bool = false
## The window (or the tab of the browser) lost the focus where the pause menu cannot open yet.
var _pause_wanted: bool = false


## Before the children start: the guardian chosen in the title screen (or, for the robot and the
## pictures, with the argument --guardian=jaci).
func _enter_tree() -> void:
	DebugArgs.apply_choices()
	if GameState.chosen_guardian != null:
		(get_node(^"Guardian") as Guardian).data = GameState.chosen_guardian


func _ready() -> void:
	# A level-up in the last tick of the run before can leave the pause on.
	get_tree().paused = false
	var wanted_seed: int = DebugArgs.seed_value()
	GameState.start_run(wanted_seed if wanted_seed >= 0 else GameState.new_run_seed())
	var robot: Node = DebugArgs.make_robot()
	if robot != null:
		robot.set(&"main", self)
		add_child(robot)
	var telemetry: Node = DebugArgs.make_telemetry()
	if telemetry != null:
		telemetry.set(&"main", self)
		add_child(telemetry)
	var crowd: CrowdManager = arena.crowd
	guardian.arena_half_size = arena.half_size()
	guardian.crowd = crowd
	crowd.guardian = guardian
	crowd.projectiles = projectiles
	projectiles.crowd = crowd
	projectiles.guardian = guardian
	ground_effects.setup(crowd, guardian)
	hazards.setup(crowd, guardian, ground_effects)
	threats.setup(crowd, guardian, waves, hazards)
	threats.announce.connect(_on_threat_announced)
	luz_pickups.crowd = crowd
	luz_pickups.guardian = guardian
	guardian.weapons.crowd = crowd
	effects.setup(crowd, camera, guardian)
	guardian.weapons.damage_numbers = effects.damage_numbers
	arena.crowd.numbers = effects.damage_numbers
	guardian.weapons.strikes = effects.strikes
	guardian.weapons.particles = effects.particles
	cuca_balloon.camera = camera
	boss_bar.camera = camera
	effects.overlay.boss_is_behind = boss_bar.boss_is_behind
	cuca_voice.setup(crowd, cuca_balloon)
	saci_prank.setup(crowd, effects.juice.config, effects.particles)
	sun_sweep.finished.connect(_on_sun_swept)
	replay.setup(crowd, guardian)
	defeat_screen.arena = arena
	defeat_screen.guardian = guardian
	defeat_screen.replay_config = replay.config
	defeat_screen.juice_config = effects.juice.config
	Settings.away_changed.connect(_on_away_changed)
	waves.boss_timed_out.connect(_on_boss_timed_out)
	waves.crowd = crowd
	waves.arena_data = arena.data
	waves.wave_finished.connect(_on_wave_finished)
	var first_weapon: WeaponData = GameState.chosen_weapon if guardian.data.starting_weapons.has(GameState.chosen_weapon) else guardian.data.starting_weapon
	level_up.setup(guardian.weapons, crowd, first_weapon, guardian.data.weapon_slots, guardian.data)
	level_up.triggers = triggers
	crowd.no_allies = guardian.data.freed_power != null
	crowd.ally_cap_hard = guardian.data.ally_cap_hard
	freed.setup(guardian, effects)
	guardian.weapons.triggers = triggers
	guardian.weapons.camera = camera
	shop.guardian_weapons = guardian.data.starting_weapons
	level_up.choice_needed.connect(_on_choice_needed)
	level_up.choices_done.connect(_on_choices_done)
	level_up_screen.setup(level_up)
	level_up.build.locked = SaveSystem.locked_content()
	waves.build = level_up.build
	_apply_night(GameState.chosen_mode)
	actions.setup(crowd, guardian, ground_effects, effects.particles)
	actions.conversion = effects.conversion
	actions.strikes = effects.strikes
	triggers.setup(actions)
	tribes.setup(crowd, triggers, level_up.build)
	relics.setup(crowd, triggers, level_up.build)
	dodge_blast.setup(guardian, hazards, actions, effects)
	dodge_blast.ability = ability
	crew_posts.setup(guardian, crowd, effects)
	body_patches.setup(guardian, crowd, effects)
	ability.setup(guardian, crowd, actions)
	chime.setup(guardian, crowd, actions)
	for runner: PowerRunner in [ability, chime] as Array[PowerRunner]:
		runner.hazards = hazards
		runner.effects = effects
		runner.camera = camera
	chime.arena = arena
	chime.waves = waves
	chime.projectiles = projectiles
	chime.eyes = bed_eyes
	chime.freed = freed if crowd.no_allies else null
	patchworks.effects = effects
	patchworks.camera = camera
	patchworks.setup(crowd, guardian, actions, level_up.build)
	replay.patchworks = patchworks
	hazards.perfect_dodge.connect(chime.count_dodge)
	hazards.dodge_window = maxf(hazards.dodge_window, chime.config.dodge_window)
	_teach_the_gold()
	hud.freed = freed if crowd.no_allies else null
	hud.dodge_blast = dodge_blast if guardian.data.dodge_blast != null else null
	hud.crew_posts = crew_posts if not guardian.data.crew_posts.is_empty() else null
	hud.body_patches = body_patches if guardian.data.body_patches != null else null
	hazards.perfect_dodge.connect(stats.count_dodge)
	tally_screen.vendor = shop.config.vendor
	patchworks.waves = waves
	level_up.build.relic_changed.connect(func(_relic: RelicData, _copies: int) -> void: guardian.wear_finds(level_up.build.relics))
	interlude.setup(self)
	if not guardian.data.passive_modifiers.is_empty():
		GameState.stats.set_source(PASSIVE_SOURCE, guardian.data.passive_modifiers)
	guardian.weapons.ground_effects = ground_effects
	altars.setup(crowd, guardian, waves, shop, effects.particles)
	altars.message.connect(_on_altar_message)
	curse.setup(crowd, waves, camera)
	curse.cursed.connect(_on_cursed)
	golden_elite.setup(crowd)
	EventBus.golden_elite_appeared.connect(_on_golden_elite)
	altar_markers.setup(guardian, camera, altars, golden_elite)
	altar_markers.touch = touch_controls
	altar_markers.balloon = cuca_balloon
	altar_markers.hazards = hazards
	altar_markers.boss_bar = boss_bar
	altar_markers.hud = hud
	challenges.stats = stats
	challenges.completed.connect(_on_challenge_completed)
	challenge_note.seconds = CHALLENGE_NOTE_SECONDS
	challenge_note.camera = camera
	challenge_note.balloon = cuca_balloon
	challenge_note.find_boss = func() -> Boss: return boss
	altar_markers.note = challenge_note
	legends.closed.connect(_on_legends_closed)
	pause_screen.legends_requested.connect(legends.open_screen)
	pause_screen.options_requested.connect(options.open_screen)
	options.closed.connect(pause_screen.take_focus)
	defeat_screen.legends_requested.connect(legends.open_screen)
	pause_screen.menu_requested.connect(back_to_title)
	defeat_screen.menu_requested.connect(back_to_title)
	apply_looks()
	shop_screen.setup(shop)
	shop_screen.setup_table(patchworks)
	shop_screen.guardian = guardian.data
	shop_screen.stats_panel.main_stats = guardian.data.main_stats
	shop_screen.stats_panel.bases = {
		StatModifierData.Stat.GUARDIAN_MAX_HP: guardian.data.max_hp,
		StatModifierData.Stat.AURA_RADIUS: guardian.data.aura_radius,
		StatModifierData.Stat.ALLY_CAP: float(ally_cap_base()),
	}
	if guardian.data.max_hp_limit > 0.0:
		shop_screen.stats_panel.limits[StatModifierData.Stat.GUARDIAN_MAX_HP] = guardian.data.max_hp_limit
	GameState.stats.changed.connect(apply_stats)
	apply_stats()
	EventBus.units_merged.connect(_on_units_merged)
	EventBus.unit_converted.connect(_on_unit_converted)
	EventBus.golden_thread_found.connect(_on_golden_thread)
	EventBus.patchwork_sewn.connect(_on_patchwork_sewn)
	EventBus.patchwork_fell.connect(_on_patchwork_fell)
	if guardian.data.starting_unit != null:
		_met[guardian.data.starting_unit.id] = true
	EventBus.boss_phase_changed.connect(_on_boss_phase_changed)
	EventBus.boss_threads_snap.connect(_on_boss_threads_snap)
	formation_index = formation_config.default_index if formation_config != null else 0
	crowd.set_formation(current_formation())
	camera.target = guardian
	camera.snap_to_target()
	hud.patchworks = patchworks
	hud.setup(guardian, crowd, waves, level_up)
	hud.setup_powers(tribes, chime, ability)
	guardian.died.connect(_on_guardian_died)
	defeat_screen.retry_requested.connect(restart_run)
	pause_screen.closed.connect(_update_pause)
	pause_screen.restart_requested.connect(restart_run)
	touch_controls.pause_pressed.connect(open_pause)
	hud.pause_pressed.connect(open_pause)
	pause_screen.visibility_changed.connect(_on_pause_shown)
	touch_controls.setup(ability, chime, hud)
	hud.set_touch_layout(touch_controls.enabled)
	toast.overlay = effects.overlay
	spawn_starting_allies()
	AudioManager.music.set_force(float(arena.crowd.legion_force))
	AudioManager.music.play(&"run")
	print("[run] started, seed=%d guardian=%s mode=%s locked=%d" % [GameState.run_seed, guardian.data.id,
		GameState.chosen_mode.id if GameState.chosen_mode != null else &"normal", level_up.build.locked.size()])
	start_next_wave()


func _physics_process(delta: float) -> void:
	if _run_over:
		return
	GameState.run_time += delta
	stats.track_force(arena.crowd.legion_force)
	stats.max_freed = maxi(stats.max_freed, freed.count)
	if formations_unlocked:
		if Input.is_action_just_pressed(&"formation_next"):
			cycle_formation(1)
		elif Input.is_action_just_pressed(&"formation_prev"):
			cycle_formation(-1)
		if waves.running:
			stats.track_formation(current_formation().id, delta, formation_config.escudo_grace_seconds)


func _process(_delta: float) -> void:
	var alone: FreedPowerData = freed.data
	camera.set_legion_force(alone.like_force if alone != null else arena.crowd.legion_force)
	AudioManager.music.set_force(float(freed.count if alone != null else arena.crowd.legion_force))
	hud.top_is_in_the_way = boss_bar.boss_is_behind(hud.top_block_rect())
	hud.left_is_taken = cuca_balloon.used_rect().has_area() or (challenge_note.is_shown() and challenge_note.rect().position.x < 100.0)


## Quick start (design section 2): the run begins with a few allies around the Guardian.
## Placed on an even ring, so no randomness is used.
func spawn_starting_allies() -> int:
	var unit: UnitData = guardian.data.starting_unit
	if unit == null:
		return 0
	var crowd: CrowdManager = arena.crowd
	var type_index: int = crowd.type_index_of(unit.id)
	var count: int = guardian.data.starting_count
	var made: int = 0
	var center: Vector3 = guardian.global_position
	for k: int in count:
		var angle: float = TAU * float(k) / float(maxi(count, 1))
		var at: Vector3 = center + Vector3(cos(angle), 0.0, sin(angle)) * guardian.data.starting_radius
		if crowd.spawn_unit(type_index, CrowdManager.TEAM_ALLY, at) >= 0:
			made += 1
	return made


## The rules of the night (null = Night 1, the normal game).
func _apply_night(night: RunModeData) -> void:
	waves.night = night
	threats.night = night
	curse.night = night
	if night == null:
		return
	effects.conversion.share = night.purification_share


## The first run with the baby sock: her first mark is slower, with a hint.
func _teach_the_gold() -> void:
	if guardian.data.dodge_blast == null or SaveSystem.setting(GOLD_SEEN, false) as bool:
		return
	hazards.first_mark_extra = guardian.data.dodge_blast.first_mark_extra
	hazards.first_mark.connect(func() -> void:
		SaveSystem.set_setting(GOLD_SEEN, true)
		toast.show_message(tr(&"TOAST_GOLD"), STORY_TOAST_SECONDS), CONNECT_ONE_SHOT)


## Limit of the horde of this guardian before Dons and relics.
func ally_cap_base() -> int:
	return guardian.data.ally_cap_base if guardian.data.ally_cap_base > 0 else arena.crowd.config.ally_cap_base


## Reads the run's StatModifiers (Dons, relics) into the crowd and the Guardian.
func apply_stats() -> void:
	var st: StatModifiers = GameState.stats
	var crowd: CrowdManager = arena.crowd
	crowd.set_ally_cap(ally_cap_base() + roundi(st.value(StatModifierData.Stat.ALLY_CAP)))
	crowd.set_ally_stat_multipliers(
		st.sum_multiplier(StatModifierData.Stat.ALLY_DAMAGE, StatModifierData.Stat.CREW_POWER),
		st.sum_multiplier(StatModifierData.Stat.ALLY_HP, StatModifierData.Stat.CREW_POWER),
		st.multiplier(StatModifierData.Stat.ALLY_ATTACK_SPEED),
		st.multiplier(StatModifierData.Stat.ALLY_SPEED))
	crowd.convert_level2_chance = st.value(StatModifierData.Stat.CONVERT_LEVEL2_CHANCE)
	crowd.teamwork = st.value(StatModifierData.Stat.TEAMWORK)
	crowd.weapons_in_hand = level_up.build.weapons.size()
	crowd.crowd_bond = st.value(StatModifierData.Stat.CROWD_BOND)
	crowd.wealth = st.value(StatModifierData.Stat.WEALTH)
	crowd.control_duration = st.sum_multiplier(StatModifierData.Stat.CONTROL_DURATION, StatModifierData.Stat.EFFECTS)
	crowd.controlled_damage = maxf(st.value(StatModifierData.Stat.CONTROLLED_DAMAGE), 0.0)
	crowd.fire_damage = st.sum_multiplier(StatModifierData.Stat.FIRE_DAMAGE, StatModifierData.Stat.EFFECTS)
	crowd.set_veteran_power(st.multiplier(StatModifierData.Stat.VETERAN_POWER))
	crowd.set_fusion_rules(st.value(StatModifierData.Stat.FUSE_ALWAYS) > 0.0,
		roundi(st.value(StatModifierData.Stat.FUSION_COUNT)), roundi(st.value(StatModifierData.Stat.FUSION_MAX_LEVEL)))
	waves.stat_multiplier = st.multiplier(StatModifierData.Stat.ENEMY_COUNT)
	guardian.apply_stats(st)
	if is_inside_tree() and get_tree().paused:
		# The shop is open: the life bar behind it follows what was bought.
		hud.refresh()


func current_formation() -> FormationData:
	if formation_config == null or formation_config.formations.is_empty():
		return null
	return formation_config.formations[posmod(formation_index, formation_config.formations.size())]


## Q/E (LB/RB): previous / next formation. Only after the unlock wave.
func cycle_formation(step: int) -> void:
	if not formations_unlocked or formation_config == null:
		return
	formation_index = posmod(formation_index + step, formation_config.formations.size())
	var formation: FormationData = current_formation()
	arena.crowd.set_formation(formation)
	hud.formation = formation
	print("[formation] %s" % formation.id)


func start_next_wave() -> void:
	var number: int = waves.wave_number + 1
	if not waves.start_wave(number):
		return
	luz_pickups.start_wave()
	interlude.on_wave_started()
	if waves.current.is_boss_wave and waves.current.boss != null and waves.current.boss.scene != null:
		start_boss(waves.current.boss)
	else:
		AudioManager.play_sfx(&"wave_start")
	if number == 1:
		toast.show_message(tr(&"TOAST_STORY_ALONE" if guardian.data.freed_power != null else &"TOAST_STORY"), STORY_TOAST_SECONDS)
	if not formations_unlocked and not arena.crowd.no_allies and formation_config != null and number >= formation_config.unlock_wave:
		formations_unlocked = true
		hud.formation = current_formation()
		toast.show_message(tr(TouchControls.hint(&"TOAST_FORMATIONS")), FORMATION_TOAST_SECONDS)
	if number == 2:
		toast.show_message(tr(TouchControls.hint(&"TOAST_CLOCK")), STORY_TOAST_SECONDS)
	if SaveSystem.reach_wave(guardian.data.id, number) and guardian.data.tricks.size() > 1:
		toast.show_message(tr(&"TOAST_TRICK_UNLOCKED") % tr(guardian.data.tricks[1].name_key), STORY_TOAST_SECONDS)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		open_pause()


## Esc / Start / touch button. Not over another menu, a cinematic or the end screen.
func open_pause() -> void:
	if _run_over or _cinematic or _victory_scene or is_paused_for_menu():
		return
	pause_screen.show_damage(DamagePanel.lines_of(arena.crowd, guardian.weapons.ledger), hud.left_end(), hud.left_margin())
	pause_screen.open_screen()
	_update_pause()


## The names of the pieces of the panel go over the dark back of the pause menu.
func _on_pause_shown() -> void:
	var on: bool = pause_screen.visible
	hud.layer = pause_screen.layer + 1 if on else HUD_LAYER
	hud.show_names(on)
	touch_controls.layer = hud.layer + 1 if on else TOUCH_LAYER
	touch_controls.stick_hidden = on
	touch_controls.redraw()


## Another window or tab, a call on the phone: the game waits. In the entrance of a boss the
## menu opens as soon as the entrance ends.
func _on_away_changed(away: bool) -> void:
	_pause_wanted = away and not DebugArgs.robot()
	if _pause_wanted:
		open_pause()


func is_run_over() -> bool:
	return _run_over


func is_paused_for_menu() -> bool:
	return level_up.choosing or interlude.is_open() or shop.is_open or trick_screen.visible or pause_screen.visible


func is_cinematic() -> bool:
	return _cinematic


## A boss wave begins: the boss appears on the far side of the arena and the cinematic
## entrance plays (the game is paused meanwhile). Returns the boss node.
func start_boss(data: BossData) -> Boss:
	var node: Boss = data.scene.instantiate() as Boss
	if node == null:
		push_error("Main: the scene of boss %s has no Boss script" % data.id)
		return null
	node.data = data
	node.name = "Boss_%s" % data.id
	add_child(node)
	var g: Vector3 = guardian.global_position
	var away: Vector3 = Vector3(-g.x, 0.0, -g.z)
	away = away.normalized() if away.length() > 1.0 else Vector3(0.0, 0.0, -1.0)
	node.setup(arena.crowd, guardian, arena.half_size(), effects.damage_numbers)
	node.global_position = node.clamp_to_arena(away * data.spawn_distance)
	node.look_to(guardian.global_position)
	node.reset_physics_interpolation()
	node.defeated.connect(_on_boss_defeated)
	node.fled.connect(_on_boss_fled)
	boss = node
	replay.bosses.append(node)
	arena.crowd.boss = node
	waves.boss = node
	boss_bar.show_boss(node)
	print("[boss] %s enters (wave %d)" % [data.id, waves.wave_number])
	_play_boss_entrance(node)
	return node


## Cinematic entrance: pause, letterbox, the camera flies to the boss, name card, growl.
func _play_boss_entrance(node: Boss) -> void:
	_cinematic = true
	_show_interface(false)
	_update_pause()
	arena.crowd.stop_flashes()
	effects.overlay.set_letterbox(true)
	effects.overlay.name_card(tr(node.data.name_key), maxf(node.data.entrance_seconds - 0.3, 0.5), tr(node.data.tag_key))
	camera.target = node
	node.play_entrance(node.data.entrance_seconds)
	AudioManager.play_sfx(node.data.entrance_sfx)
	AudioManager.music.play(node.data.fight_music, node.data.entrance_music)
	if node is CucaBoss:
		cuca_balloon.speaker = node
		cuca_voice.speak(VoiceLineData.Moment.CUCA_ENTERS)
	await get_tree().create_timer(node.data.entrance_seconds, true, false, true).timeout
	camera.target = guardian
	effects.overlay.set_letterbox(false)
	_cinematic = false
	_show_interface(true)
	_update_pause()
	if is_instance_valid(node) and not _run_over:
		node.start_fight()
		if GameState.chosen_mode != null and GameState.chosen_mode.bosses_in_fury:
			node.enter_fury()
		EventBus.boss_entered.emit(node.data.id)
	if _pause_wanted:
		open_pause()


## The bars and buttons leave the screen during a cinematic.
func _show_interface(shown: bool) -> void:
	hud.visible = shown
	altar_markers.visible = shown
	boss_bar.visible = shown
	cuca_balloon.in_fight = shown and boss != null
	challenge_note.visible = shown
	touch_controls.visible = shown and touch_controls.enabled


## The boss fell: freeze frame, giant "X SE JUNTA À LEGIÃO", then it becomes a legendary
## ally (howl that lights the army) and the wave ends. The Cuca does not join: the sun
## rises (_play_sunrise).
func _on_boss_defeated(node: Boss) -> void:
	if _run_over:
		# It fell in the same instant as the Guardian: the defeat came first and it stands.
		return
	var data: BossData = node.data
	for attack: BossAttackData in data.attacks:
		if attack.ground_marks() != null:
			hazards.clear_of(attack.ground_marks())
	if not data.recruitable:
		_play_sunrise(node)
		return
	# The boss XP (and kills during the freeze) would open the cards over the big text.
	level_up.hold()
	effects.time_scale.freeze(data.recruit_freeze_seconds)
	var juice: JuiceConfig = effects.juice.config
	effects.overlay.flash(juice.recruit_flash_alpha, juice.recruit_flash_seconds, juice.flash_color)
	camera.add_trauma(RECRUIT_TRAUMA)
	effects.overlay.big_text(tr(&"BOSS_FREED" if freed.data != null else &"BOSS_JOINS") % tr(data.joins_name_key), data.recruit_text_seconds, RECRUIT_TEXT_COLOR, RECRUIT_FONT_SIZE)
	AudioManager.play_sfx(data.recruit_sfx)
	AudioManager.music.play(&"run")
	arena.crowd.boss = null
	await get_tree().create_timer(data.recruit_freeze_seconds, true, false, true).timeout
	if _run_over:
		return
	if not is_instance_valid(node):
		level_up.release()
		return
	luz_pickups.rain(node.global_position)
	if freed.data != null:
		freed.free_boss()
		node.go_home()
	else:
		node.become_ally()
		legendary_allies.append(node)
	if boss == node:
		boss = null
	if waves.running:
		waves.end_wave()
	# The cards wait until the big text is gone.
	var text_left: float = maxf(data.recruit_text_seconds - data.recruit_freeze_seconds, 0.0)
	if text_left > 0.0:
		await get_tree().create_timer(text_left, true, false, true).timeout
	if not _run_over:
		level_up.release()
		if _shop_pending and not level_up.choosing:
			_begin_interlude()


## The Cuca fell: freeze frame, she melts away in a golden flash, the sun rises and its first
## light sweeps the arena, turning every enemy left into gold; then the victory screen opens.
func _play_sunrise(node: Boss) -> void:
	var data: BossData = node.data
	var light: LightingConfig = arena.lighting
	_victory_scene = true
	cuca_balloon.in_fight = false
	stats.tribe_force_at_end = tribes.strongest_force()
	ability.cancel()
	chime.end_wave()
	replay.stop()
	_close_choices()
	waves.running = false
	guardian.safe = true
	arena.crowd.boss = null
	projectiles.clear()
	ground_effects.clear(CrowdManager.TEAM_ENEMY)
	hazards.clear()
	threats.stop()
	altars.clear()
	curse.stop()
	effects.time_scale.freeze(data.recruit_freeze_seconds)
	camera.add_trauma(RECRUIT_TRAUMA)
	AudioManager.play_sfx(data.recruit_sfx)
	AudioManager.music.play(&"")
	await get_tree().create_timer(data.recruit_freeze_seconds, true, false, true).timeout
	if not is_instance_valid(node) or _run_over:
		return
	# Nothing but the light on the screen (and her last words).
	_show_interface(false)
	if node is CucaBoss:
		(node as CucaBoss).vanish(light.cuca_melt_seconds)
		effects.particles.burst(node.global_position + Vector3(0.0, 1.5, 0.0), effects.juice.config.curse_color, 24, 4.0, 1.6)
	boss = null
	waves.boss = null
	effects.overlay.flash(light.sunrise_flash_alpha, light.sunrise_flash_seconds, light.sunrise_flash_color)
	effects.overlay.big_text(tr(&"VICTORY_SUNRISE"), light.victory_text_seconds, RECRUIT_TEXT_COLOR, RECRUIT_FONT_SIZE)
	arena.sunrise()
	guardian.play_scene(&"cheer", light.victory_scene_seconds)
	stats.count_purifications = false
	effects.juice.play_victory()
	sun_sweep.start(arena.crowd, light, arena.half_size())
	await get_tree().create_timer(light.victory_scene_seconds, true, false, true).timeout
	if not _run_over:
		EventBus.wave_ended.emit(waves.wave_number)
		_on_victory()


## The light has crossed the whole arena.
func _on_sun_swept(turned: int) -> void:
	print("[run] sunrise: %d enemies turned golden" % turned)
	arena.crowd.flash_allies(arena.lighting.sunrise_flash_seconds)
	EventBus.purification_wave.emit(guardian.global_position, turned)


func _on_boss_phase_changed(_boss_id: StringName, _phase: int, _mirror_bodies: int) -> void:
	if boss == null or not boss is CucaBoss:
		return
	var cuca: CucaBossData = boss.data as CucaBossData
	effects.overlay.big_text(tr(cuca.phase2_text_key), cuca.phase2_text_seconds, PHASE2_TEXT_COLOR, PHASE2_FONT_SIZE)


func _on_boss_threads_snap(_boss_id: StringName) -> void:
	if boss != null and boss is CucaBoss:
		toast.show_message(tr((boss.data as CucaBossData).snap_text_key), STORY_TOAST_SECONDS, true)


## A new threat or a wave event: a short message (translation key).
func _on_threat_announced(key: StringName) -> void:
	toast.show_message(tr(key), THREAT_TOAST_SECONDS, true)


func _on_altar_message(text: String, urgent: bool) -> void:
	toast.show_message(text, ALTAR_TOAST_SECONDS, urgent)


func _on_golden_elite(_unit_type: StringName, _position: Vector3) -> void:
	stats.saw_golden_elite = true
	effects.overlay.big_text(tr(&"GOLDEN_ELITE_TITLE"), GOLDEN_TEXT_SECONDS, RECRUIT_TEXT_COLOR, GOLDEN_FONT_SIZE)
	AudioManager.play_sfx(&"boss_joins")


func _on_cursed(text_key: StringName, seconds: float, color: Color) -> void:
	effects.overlay.big_text(tr(text_key), seconds, color, GOLDEN_FONT_SIZE)
	camera.add_trauma(RECRUIT_TRAUMA)


## Looks unlocked in the Caderno and switched on.
func apply_looks() -> void:
	arena.crowd.set_ally_look(2 if SaveSystem.is_look_on(LOOK_PATCHES) else (1 if SaveSystem.is_look_on(LOOK_HORDE) else 0))
	guardian.set_golden(SaveSystem.is_look_on(LOOK_GUARDIAN))


func _on_challenge_completed(challenge: ChallengeData) -> void:
	if not _run_over:
		challenge_note.show_challenge(challenge)


func _on_legends_closed() -> void:
	apply_looks()
	if _run_over:
		defeat_screen.take_focus()
	else:
		pause_screen.take_focus()


func back_to_title() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file.call_deferred(TITLE_SCENE)


func _on_boss_timed_out(node: Boss) -> void:
	node.flee()
	arena.crowd.boss = null
	AudioManager.music.play(&"run")


func _on_boss_fled(node: Boss) -> void:
	if boss == node:
		boss = null
	replay.bosses.erase(node)
	node.queue_free()


## Starts a fresh run with a new seed: the game scene is loaded again.
func restart_run() -> void:
	var tree: SceneTree = get_tree()
	tree.paused = false
	if tree.current_scene == self:
		tree.reload_current_scene.call_deferred()
		return
	# Embedded (e.g. under the test runner): replace this node with a fresh instance.
	var fresh: Node = (load(scene_file_path) as PackedScene).instantiate()
	var parent: Node = get_parent()
	parent.remove_child(self)
	parent.add_child(fresh)
	queue_free()


## The screens between two waves changed.
func refresh_pause() -> void:
	_update_pause()


func _update_pause() -> void:
	var stop: bool = _run_over or is_paused_for_menu() or _cinematic
	if get_tree().paused and not stop:
		ability.hold_input()
		chime.hold_input()
	get_tree().paused = stop


func _on_choice_needed(_cards: Array[LevelUpCard]) -> void:
	_update_pause()


func _on_choices_done() -> void:
	_update_pause()
	if _shop_pending:
		_begin_interlude()


## The wave's time is up (or F2): the enemies left leave, then what happens between two waves
## (Interlude) begins, after any pending level-up choice.
func _on_wave_finished(wave_number: int) -> void:
	if _run_over or _victory_scene:
		return
	ability.cancel()
	chime.end_wave()
	arena.crowd.despawn_team(CrowdManager.TEAM_ENEMY)
	effects.conversion.clear_queue()
	projectiles.clear()
	ground_effects.clear()
	hazards.clear()
	actions.clear()
	if GameState.chosen_mode == null or GameState.chosen_mode.rests_after(wave_number):
		guardian.heal_after_wave()
	print("[wave] %d ended, Luz on the ground: %d, total Luz: %d" % [wave_number, luz_pickups.value_on_ground(), GameState.luz])
	if not waves.has_next_wave():
		_on_victory()
		return
	_shop_pending = true
	if not level_up.choosing and not level_up.is_held():
		_begin_interlude()


func _begin_interlude() -> void:
	_shop_pending = false
	interlude.begin()


## The first creature of each kind that joins is presented by name.
func _on_unit_converted(unit_type: StringName, _position: Vector3, _source: StringName) -> void:
	if _met.has(unit_type) or _run_over:
		return
	_met[unit_type] = true
	var index: int = arena.crowd.type_index_of(unit_type)
	if index >= 0 and arena.crowd.unit_types[index].tag_key != &"":
		var unit: UnitData = arena.crowd.unit_types[index]
		toast.show_message(tr(&"TOAST_FREED" if freed.data != null else &"TOAST_RECRUIT") % [tr(unit.display_name_key), tr(unit.tag_key)], RECRUIT_TOAST_SECONDS)


## "3 Sapos viraram 1 Sapo Grandão, com a força de 3": once per toy and size.
func _on_units_merged(unit_type: StringName, new_level: int) -> void:
	var seen: StringName = StringName("%s%d" % [unit_type, new_level])
	if _big_seen.has(seen) or _run_over:
		return
	_big_seen[seen] = true
	toast.show_message(big_text(unit_type, new_level), BIG_TOAST_SECONDS)


func big_text(unit_type: StringName, new_level: int) -> String:
	var crowd: CrowdManager = arena.crowd
	var unit: UnitData = crowd.unit_types[crowd.type_index_of(unit_type)]
	var many: String = tr(StringName("TRIBE_%s" % String(unit_type).to_upper()))
	return tr(&"TOAST_BIG" if new_level <= 2 else &"TOAST_GIANT") % [crowd.fusion_need, many, tr(unit.short_name_key), crowd.force_for_level(new_level)]


## The first Linha Dourada of the run is announced; the others only shine on the panel.
func _on_golden_thread(_total: int, _position: Vector3) -> void:
	if not _thread_told and not _run_over:
		_thread_told = true
		toast.show_message(tr(&"TOAST_THREAD"), PATCH_TOAST_SECONDS)


## The album learns the recipe; the last one gives the look of the crew.
func _on_patchwork_sewn(patchwork_id: StringName, _level: int) -> void:
	if SaveSystem.find_recipe(patchwork_id):
		apply_looks()
		toast.show_message(tr(&"TOAST_ALBUM_FULL"), PATCH_TOAST_SECONDS)


func _on_patchwork_fell(patchwork_id: StringName, _position: Vector3) -> void:
	if not _run_over:
		toast.show_message(tr(&"TOAST_PATCH_FELL") % tr(patchworks.config.recipe(patchwork_id).name_key), PATCH_TOAST_SECONDS)


func _end_run(victory: bool) -> void:
	_run_over = true
	stats.victory = victory
	stats.level = level_up.level
	_close_choices()
	stats.find_mvp(arena.crowd)
	var summary: Dictionary = stats.snapshot()
	summary["night"] = NIGHTS.number_of(GameState.chosen_mode)
	summary["guardian_id"] = guardian.data.id
	summary["purchases"] = shop.purchases
	summary["sales"] = shop.sales
	summary["spent"] = shop.spent
	summary["damage_horde"] = roundi(arena.crowd.dealt[CrowdManager.Source.HORDE])
	summary["damage_weapons"] = roundi(arena.crowd.dealt[CrowdManager.Source.WEAPON])
	summary["damage_effects"] = roundi(arena.crowd.dealt[CrowdManager.Source.EFFECT])
	summary["damage_trick"] = roundi(arena.crowd.dealt[CrowdManager.Source.TRICK])
	summary["damage_chime"] = roundi(arena.crowd.dealt[CrowdManager.Source.CHIME])
	summary["damage_patchwork"] = roundi(arena.crowd.dealt[CrowdManager.Source.PATCHWORK])
	summary["doors"] = "+".join(PackedStringArray(interlude.chosen)) if not interlude.chosen.is_empty() else "-"
	summary["credits"] = shop.credits
	summary["taken_back"] = shop.taken_back
	summary["patchworks"] = patchworks.summary()
	summary["trick"] = ability.original().id
	summary["chime"] = chime.chime.id
	summary["build"] = level_up.build.summary()
	print(RunStats.format_line(summary))
	summary["no_allies"] = freed.data != null
	summary["last_wave"] = arena.lighting.last_wave
	summary["code"] = ChallengeCode.encode(GameState.run_seed, guardian.data, GameState.chosen_mode)
	# "Jaci, a Caçadora" is just "Jaci" on the card.
	summary["guardian_name"] = tr(guardian.data.display_name_key).get_slice(",", 0)
	summary["mode_name"] = tr(GameState.chosen_mode.name_key) if GameState.chosen_mode != null else ""
	if GameState.run_kind == GameState.RunKind.DAILY:
		summary["daily_date"] = GameState.daily_date
		summary["daily_record"] = SaveSystem.set_daily_record(GameState.daily_date, maxi(stats.max_force, stats.max_freed))
	summary["night_opened"] = SaveSystem.win_night(NIGHTS.number_of(GameState.chosen_mode), guardian.data.id) if victory else 0
	summary["damage_lines"] = DamagePanel.lines_of(arena.crowd, guardian.weapons.ledger)
	challenges.finish(summary)
	EventBus.run_ended.emit(victory, summary)
	if not victory:
		effects.juice.play_defeat()
		cuca_voice.speak(VoiceLineData.Moment.GUARDIAN_DIED)
	_show_interface(false)
	toast.visible = false
	challenge_note.clear()
	arena.crowd.stop_flashes()
	defeat_screen.clip = replay.stop()
	defeat_screen.show_stats(summary, victory, challenges.broken_records, challenges.completed_now, 0.0 if victory else effects.juice.config.end_screen_delay)
	get_tree().paused = true


## A level-up or the shop may have opened in the same instant as the end: nothing may cover it.
func _close_choices() -> void:
	level_up.stop()
	level_up_screen.hide_screen()
	_shop_pending = false
	interlude.stop()
	_update_pause()


func _on_victory() -> void:
	if not _run_over:
		_end_run(true)


func _on_guardian_died() -> void:
	if not _run_over:
		_end_run(false)
