class_name Benchmark
extends Node3D
## Crowd benchmark (CLAUDE.md section 14): 120 allies + 250 enemies fighting for 30 s
## with vsync off, the Guardian invincible and a fixed camera over the whole arena.
##
## Run by tools/benchmark.sh (prints the results, appends a row to
## res://benchmark/history.csv and quits) or with F9 from the game, where the results
## are shown on screen instead. The on-screen text is debug-only and not translated.
##
## Command-line options (after "--"): --benchmark-quit, --stage=NN, --commit=HASH,
## --machine=NAME, --duration=SECONDS, --warmup=SECONDS, --purify-every=SECONDS, --final-battle, --quality=low|high
## (the Cuca fights with 150 bodies of mirror army inside the 250 enemies, and one of the six
## Oferendas goes off every 2 s).
##
## Etapa 5: the effects scene (particles, damage numbers, sounds, elite bars, the
## purification effect) runs too, so the juice is part of the measured budget. With
## --purify-every an elite is spawned on the enemy nearest to the Guardian and killed
## every N seconds, which triggers the full Onda de Purificação (conversion, slow motion,
## flash, big text, particles, sound). The frames in the second after each one are
## measured apart ("PERF purification ...").
##
## Etapa 11: --scenario=NAME measures one of the worst moments of the game (SCENARIOS). In the
## game, F9 runs the normal battle; then Space (A, or a touch) runs every scenario in a row and
## shows them in one table.
##
## Etapa 4: every unit type fights (Sapo, Morcego, Onça, Saci, with their abilities and the
## enemy Morcego projectiles), the Guardian uses its starting weapon, and the Godot
## performance monitors are recorded: CPU time per frame (process + physics), draw calls
## and primitives (triangles) per frame.

const HISTORY_PATH: String = "res://benchmark/history.csv"
const HISTORY_HEADER: String = "date,stage,commit,machine,video_adapter,duration_s,allies,enemies,avg_fps,min_fps,low1_fps,avg_frame_ms,max_frame_ms,crowd_ms,sim_ms,render_ms,max_crowd_ms,physics_ticks,cpu_ms,max_cpu_ms,draw_calls,max_draw_calls,primitives,max_primitives"
const MAIN_SCENE: String = "res://scenes/main/main.tscn"
const MAX_RECORDED_FRAMES: int = 200000
const EDGE_INSET: float = 1.0
const CUCA: CucaBossData = preload("res://data/bosses/cuca.tres")
const CHIMES: ChimeConfig = preload("res://data/chime_config.tres")
const REPLAY_CONFIG: ReplayConfig = preload("res://data/replay_config.tres")
const PATCHWORKS: PatchworkConfig = preload("res://data/patchwork_config.tres")
## The Remendados of the General, all at the last level, in the scenes of the end of a run.
const PATCHWORKS_LIVING: int = 6
const PATCHWORK_SCENARIOS: PackedStringArray = ["wave14", "final", "chain", "chimes"]
const MIRROR_BODIES: int = 150
const CHIME_SECONDS: float = 2.5
const BENCHMARK_SEED: int = 20260202
## The worst moments: wave 14 (2 elites, all the types, marks, hunters, events), the Cuca with
## 150 bodies of mirror army, purifications in chain, several Oferendas at once, Lua Cheia +
## Fogo-Fatuo with allies falling all the time, the replay on the result screen.
const SCENARIOS: PackedStringArray = ["wave14", "final", "chain", "chimes", "relics", "replay"]
const WAVE_14: WaveData = preload("res://data/waves/wave_14.tres")
const LUA_CHEIA: RelicData = preload("res://data/relics/lua_cheia.tres")
const FOGO_FATUO: RelicData = preload("res://data/relics/fogo_fatuo.tres")
## Room left under the enemy limit for the hunters and the runners of the events.
const WAVE_14_ROOM: int = 12
const CHAIN_ELITES: int = 4
const ALLIES_LOST_PER_SECOND: float = 24.0
const TOUR_SECONDS: float = 12.0
const EFFECTS_SCENE: PackedScene = preload("res://scenes/main/effects.tscn")
## Real-time window measured after each forced purification.
const PURIFY_WINDOW_USEC: int = 1000000

## Set by the F9 debug key: show the results on screen instead of quitting.
static var interactive: bool = false
## F9, second part: the scenarios one after the other (-1 = the normal battle).
static var tour_index: int = -1
static var tour_lines: PackedStringArray = PackedStringArray()

@export_range(1.0, 600.0, 1.0, "suffix:s") var duration: float = 30.0
@export_range(0.0, 60.0, 0.5, "suffix:s") var warmup: float = 2.0
@export_range(0, 500, 1) var allies: int = 120
@export_range(0, 1000, 1) var enemies: int = 250

var _crowd: CrowdManager
var _quit_when_done: bool = true
var _stage: String = "?"
var _commit: String = "unknown"
var _machine: String = "unknown"
var _elapsed: float = 0.0
var _last_usec: int = 0
var _measuring: bool = false
var _finished: bool = false
var _frame_usec: PackedInt32Array = PackedInt32Array()
var _frames: int = 0
var _measure_start_usec: int = 0
var _second_start_usec: int = 0
var _second_frames: int = 0
var _min_second_frames: int = -1
var _sim_start_usec: int = 0
var _render_start_usec: int = 0
var _ticks_start: int = 0
var _max_crowd_usec: int = 0
var _top_up_types: int = 0
var _cpu_sum: float = 0.0
var _cpu_max: float = 0.0
var _draw_sum: float = 0.0
var _draw_max: float = 0.0
var _prim_sum: float = 0.0
var _prim_max: float = 0.0
var _tick_usec: PackedInt32Array = PackedInt32Array()
var _ticks_recorded: int = 0
var _effects: Effects
var _final_battle: bool = false
var _scenario: String = ""
var _threats: ThreatDirector
var _hazards: HazardSystem
var _triggers: TriggerSystem
var _loss: float = 0.0
var _wave_weights: float = 0.0
## Measures what the outline of the units costs (tools/benchmark.sh --no-outline).
var _no_unit_outline: bool = false
## Six weapons at the last level (tools/benchmark.sh --weapons).
var _full_hands: bool = false
var _scraps: LuzPickups
var _actions: ActionSystem
var _cuca: CucaBoss
var _patchworks: PatchworkSystem
var _chime: ChimeSystem
var _chime_timer: float = 0.0
var _chimes_done: int = 0
var _purify_every: float = 0.0
var _purify_timer: float = 0.0
var _purify_count: int = 0
var _purify_window_end_usec: int = 0
var _purify_window_start_usec: int = 0
var _purify_window_frames: int = 0
var _purify_frames: int = 0
var _purify_usec: int = 0
var _purify_max_frame: int = 0
var _purify_min_window_fps: float = -1.0
var _purify_converted: int = 0
var _purify_crowd_sum: int = 0
var _purify_crowd_max: int = 0
## --replay: the recorder runs in the first half; in the second one the battle stops and the
## replay plays, like on the result screen.
var _with_replay: bool = false
var _recorder: ReplayRecorder
var _preview: ReplayPreview
var _replay_frames: int = 0
var _replay_usec: int = 0
var _replay_max_usec: int = 0
var _replay_cpu: float = 0.0
var _replay_prims: float = 0.0
var _replay_draws: float = 0.0

@onready var _arena: Arena = $Arena
@onready var _guardian: Guardian = $Guardian
@onready var _label: Label = $Overlay/Panel/Label
@onready var _projectiles: ProjectileSystem = $Projectiles
@onready var _ground_effects: GroundEffects = $GroundEffects


func _ready() -> void:
	_read_args()
	if interactive and tour_index >= 0:
		_scenario = SCENARIOS[tour_index]
		duration = TOUR_SECONDS
	_final_battle = _final_battle or _scenario == "final"
	_with_replay = _with_replay or _scenario == "replay"
	if _scenario == "chain":
		_purify_every = 2.0
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	GameState.start_run(BENCHMARK_SEED)
	GameState.set_guardian_invincible(true)
	_crowd = _arena.crowd
	_guardian.arena_half_size = _arena.half_size()
	# The Guardian stands still in the centre; its aura and basic attack stay active.
	_guardian.set_physics_process(false)
	_guardian.weapons.crowd = _crowd
	if _guardian.data.starting_weapon != null:
		_guardian.weapons.set_weapon_level(_guardian.data.starting_weapon, 1)
	if _full_hands:
		_guardian.weapons.clear_weapons()
		for id: String in ["bolinhas_de_gude", "alfineteiro", "zarabatana", "geleca", "caixinha_de_musica", "arco_da_lua"]:
			_guardian.weapons.set_weapon_level(load("res://data/weapons/%s.tres" % id) as WeaponData, 4)
	if _final_battle or _scenario == "wave14":
		_dress_the_sock()
	_crowd.guardian = _guardian
	_crowd.projectiles = _projectiles
	_projectiles.crowd = _crowd
	_projectiles.guardian = _guardian
	_ground_effects.setup(_crowd, _guardian)
	_crowd.ally_cap_hard = maxi(allies, 0)
	_crowd.set_ally_cap(allies)
	_effects = EFFECTS_SCENE.instantiate() as Effects
	add_child(_effects)
	# The benchmark camera is fixed (not a FollowCamera): no shake or pull-back here.
	_effects.setup(_crowd, null)
	_guardian.weapons.damage_numbers = _effects.damage_numbers
	_crowd.numbers = _effects.damage_numbers
	_guardian.weapons.strikes = _effects.strikes
	_top_up_types = _crowd.unit_types.size()
	_guardian.weapons.ground_effects = _ground_effects
	if _final_battle:
		_start_final_battle()
	elif _scenario == "chimes" or _scenario == "relics":
		_make_actions()
	if _scenario == "relics":
		_start_relics()
	if _scenario == "wave14":
		_start_wave_14()
	if _final_battle or PATCHWORK_SCENARIOS.has(_scenario):
		_start_patchworks()
	if _with_replay:
		_recorder = ReplayRecorder.new()
		_recorder.config = REPLAY_CONFIG
		add_child(_recorder)
		_recorder.setup(_crowd, _guardian)
		if _purify_every <= 0.0:
			_purify_every = 2.0
	if _no_unit_outline:
		_crowd.set_outline_enabled(false)
	if _final_battle or _scenario == "wave14":
		_start_scraps()
	_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_frame_usec.resize(MAX_RECORDED_FRAMES)
	_tick_usec.resize(MAX_RECORDED_FRAMES)
	add_child(FrameProbe.new(FrameProbe.Role.START))
	add_child(FrameProbe.new(FrameProbe.Role.END))
	_top_up()
	_label.text = "[DEBUG] Benchmark: aquecendo..."
	print("[benchmark] %d allies + %d enemies, %.0f s (+%.0f s warm-up)%s" % [allies, enemies, duration, warmup,
		(", forced purification every %.1f s" % _purify_every) if _purify_every > 0.0 else ""])


func _physics_process(delta: float) -> void:
	if not _finished and _preview == null:
		var tp: int = PerfProbe.begin()
		_top_up()
		_step_patchworks()
		if _scraps != null:
			_fill_scraps()
		PerfProbe.finish(PerfProbe.Slot.BENCH_TOP_UP, tp)
		if _final_battle:
			_step_final_battle()
		if _final_battle or _scenario == "chimes":
			_step_chimes(delta)
		if _scenario == "relics":
			_lose_allies(delta)
		if _measuring and _purify_every > 0.0:
			_purify_timer -= delta
			if _purify_timer <= 0.0:
				_purify_timer = _purify_every
				_force_purification()
		if _measuring and _ticks_recorded < _tick_usec.size():
			_tick_usec[_ticks_recorded] = _crowd.last_sim_usec + _crowd.last_render_usec
			_ticks_recorded += 1


func _process(delta: float) -> void:
	var now: int = Time.get_ticks_usec()
	if _finished:
		return
	_elapsed += delta
	if not _measuring:
		if _elapsed >= warmup:
			_start_measuring(now)
		_last_usec = now
		return
	var frame: int = now - _last_usec
	_last_usec = now
	if _frames < MAX_RECORDED_FRAMES:
		_frame_usec[_frames] = frame
	_frames += 1
	_max_crowd_usec = maxi(_max_crowd_usec, _crowd.last_sim_usec + _crowd.last_render_usec)
	var cpu: float = (Performance.get_monitor(Performance.TIME_PROCESS) + Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)) * 1000.0
	var draws: float = Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims: float = Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
	_cpu_sum += cpu
	_cpu_max = maxf(_cpu_max, cpu)
	_draw_sum += draws
	_draw_max = maxf(_draw_max, draws)
	_prim_sum += prims
	_prim_max = maxf(_prim_max, prims)
	if now < _purify_window_end_usec:
		_purify_window_frames += 1
		_purify_frames += 1
		_purify_usec += frame
		_purify_max_frame = maxi(_purify_max_frame, frame)
		var crowd_usec: int = _crowd.last_sim_usec + _crowd.last_render_usec
		_purify_crowd_sum += crowd_usec
		_purify_crowd_max = maxi(_purify_crowd_max, crowd_usec)
	elif _purify_window_frames > 0:
		_close_purify_window(now)
	_second_frames += 1
	if now - _second_start_usec >= 1000000:
		if _min_second_frames < 0 or _second_frames < _min_second_frames:
			_min_second_frames = _second_frames
		_second_frames = 0
		_second_start_usec = now
	if _with_replay:
		if _preview == null and float(now - _measure_start_usec) >= duration * 500000.0:
			_open_replay()
		elif _preview != null:
			_step_replay(delta, cpu, draws, prims)
	if float(now - _measure_start_usec) >= duration * 1000000.0:
		_finish(now)


func _unhandled_input(event: InputEvent) -> void:
	if not _finished or not interactive:
		return
	if event.is_action_pressed(&"pause"):
		interactive = false
		tour_index = -1
		tour_lines.clear()
		get_tree().change_scene_to_file.call_deferred(MAIN_SCENE)
	elif tour_index < 0 and (event.is_action_pressed(&"ability") or event is InputEventScreenTouch and event.is_pressed()):
		_next_scenario()


func _next_scenario() -> void:
	tour_index += 1
	get_tree().reload_current_scene.call_deferred()


func _start_measuring(now: int) -> void:
	_measuring = true
	_measure_start_usec = now
	_second_start_usec = now
	_sim_start_usec = _crowd.total_sim_usec
	_render_start_usec = _crowd.total_render_usec
	_ticks_start = _crowd.total_ticks
	PerfProbe.enabled = true
	PerfProbe.reset()
	_label.text = "[DEBUG] Benchmark: medindo %.0f s..." % duration


func _open_replay() -> void:
	_recorder.stop()
	_crowd.set_physics_process(false)
	get_viewport().disable_3d = true
	_preview = ReplayPreview.new()
	$Overlay.add_child(_preview)
	_preview.open(_recorder.best, REPLAY_CONFIG, _arena, _guardian, _effects.juice.config)
	_preview.position = Vector2(900.0, 300.0)
	_preview.stage.playing = false


func _step_replay(delta: float, cpu: float, draws: float, prims: float) -> void:
	var t0: int = Time.get_ticks_usec()
	_preview.stage.advance(minf(delta, 0.1))
	var spent: int = Time.get_ticks_usec() - t0
	_replay_frames += 1
	_replay_usec += spent
	_replay_max_usec = maxi(_replay_max_usec, spent)
	_replay_cpu = maxf(_replay_cpu, cpu)
	_replay_draws = maxf(_replay_draws, draws)
	_replay_prims = maxf(_replay_prims, prims)


func _make_actions() -> void:
	_actions = ActionSystem.new()
	add_child(_actions)
	_actions.setup(_crowd, _guardian, _ground_effects, _effects.particles)
	_actions.strikes = _effects.strikes


func _start_patchworks() -> void:
	if _actions == null:
		_make_actions()
	_guardian.data = _guardian.data.duplicate() as GuardianData
	_guardian.data.patchwork_cap = PATCHWORKS_LIVING
	_patchworks = PatchworkSystem.new()
	_patchworks.config = PATCHWORKS
	_patchworks.effects = _effects
	add_child(_patchworks)
	_patchworks.setup(_crowd, _guardian, _actions, RunBuild.new())
	# The last recipes are the heaviest ones; the first one stays out.
	for k: int in PATCHWORKS_LIVING:
		_patchworks.levels[PATCHWORKS.recipes[k + 1].id] = PATCHWORKS.recipes[k + 1].top_level()


## Sews again whatever came apart, one per tick.
func _step_patchworks() -> void:
	if _patchworks == null or _patchworks.living.size() >= PATCHWORKS_LIVING:
		return
	for k: int in PATCHWORKS_LIVING:
		var recipe: PatchworkData = PATCHWORKS.recipes[k + 1]
		if _patchworks.toy_of(recipe.id) != null:
			continue
		_patchworks.threads = 1
		for unit: UnitData in recipe.toys():
			for n: int in _patchworks.cost():
				_crowd.spawn_over_cap(_crowd.type_index_of(unit.id), _guardian.global_position, 1)
		_patchworks.sew(recipe)
		return


## The threats of the wave 14, as in the game: marked lines, jumps of the elites, hunters, the
## stampede and the rain.
func _start_wave_14() -> void:
	_hazards = HazardSystem.new()
	add_child(_hazards)
	_hazards.setup(_crowd, _guardian, _ground_effects, _effects.particles)
	_threats = ThreatDirector.new()
	add_child(_threats)
	_threats.setup(_crowd, _guardian, null, _hazards)
	_crowd.set_wave(14)
	_threats.begin(WAVE_14)
	enemies -= WAVE_14_ROOM
	for weight: float in WAVE_14.weights:
		_wave_weights += weight


## Lua Cheia always on (the horde 50% bigger) and an explosion for each ally that falls.
func _start_relics() -> void:
	_triggers = TriggerSystem.new()
	add_child(_triggers)
	_triggers.setup(_actions)
	var moon: TriggerEffectData = LUA_CHEIA.triggers[0].duplicate() as TriggerEffectData
	moon.interval = (moon.action as TimedModifiersAction).seconds
	_triggers.set_source(LUA_CHEIA.id, [moon] as Array[TriggerEffectData])
	_triggers.set_source(FOGO_FATUO.id, FOGO_FATUO.triggers)


func _lose_allies(delta: float) -> void:
	_loss += ALLIES_LOST_PER_SECOND * delta
	while _loss >= 1.0:
		_loss -= 1.0
		var rng: RandomNumberGenerator = GameState.rng_spawn
		var at: Vector3 = Vector3(rng.randf_range(-7.0, 7.0), 0.0, rng.randf_range(-7.0, 7.0))
		_crowd.kill_unit(_crowd.get_nearest(at, CrowdManager.TEAM_ALLY, 60.0), CrowdManager.TEAM_ENEMY)


func _start_final_battle() -> void:
	_make_actions()
	var data: CucaBossData = CUCA.duplicate() as CucaBossData
	# She must last the whole measurement.
	data.max_hp = 100000000.0
	data.cauldron_hp = 100000000.0
	_cuca = data.scene.instantiate() as CucaBoss
	_cuca.data = data
	add_child(_cuca)
	_cuca.setup(_crowd, _guardian, _arena.half_size(), _effects.damage_numbers)
	_cuca.global_position = Vector3(0.0, 0.0, -10.0)
	_crowd.boss = _cuca
	_cuca.start_fight()


## Keeps MIRROR_BODIES copies on the field.
func _step_final_battle() -> void:
	var rng: RandomNumberGenerator = GameState.rng_spawn
	for k: int in MIRROR_BODIES - _crowd.mirror_count():
		if _crowd.enemy_count >= enemies:
			# Common enemies leave to make room for the copies.
			var common: int = _crowd.get_nearest(Vector3(rng.randf_range(-28.0, 28.0), 0.0, rng.randf_range(-28.0, 28.0)), CrowdManager.TEAM_ENEMY, 60.0)
			if common < 0 or _crowd.is_mirror(common):
				continue
			_crowd.despawn_unit(common)
		var a: float = rng.randf() * TAU
		_crowd.spawn_mirror(rng.randi_range(0, _top_up_types - 1), rng.randi_range(1, 3),
			_cuca.global_position + Vector3(cos(a), 0.0, sin(a)) * rng.randf_range(2.0, 9.0), _cuca.cuca.mirror_hp, _cuca.cuca.mirror_damage)


## The eight Badaladas in turn, one after the other.
func _step_chimes(delta: float) -> void:
	if _chime == null:
		_chime = ChimeSystem.new()
		_chime.config = CHIMES
		_chime.effects = _effects
		_chime.arena = _arena
		_chime.projectiles = _projectiles
		add_child(_chime)
		_chime.set_physics_process(false)
		_chime.setup(_guardian, _crowd, _actions)
	_chime.step(delta)
	_chime_timer -= delta
	if _chime_timer > 0.0:
		return
	_chime_timer = CHIME_SECONDS
	_chime.end_wave()
	_chime.wear(CHIMES.chimes[_chimes_done % CHIMES.chimes.size()])
	_chime.marks = float(CHIMES.marks)
	_chime.use()
	_chimes_done += 1


## Turns the enemy nearest to the Guardian (inside the fight) into an elite and kills it:
## the same path as a real elite falling (elite_defeated -> ConversionSystem -> juice).
func _force_purification() -> void:
	var nearest: int = _crowd.get_nearest(_guardian.global_position, CrowdManager.TEAM_ENEMY, 100.0)
	if nearest < 0:
		return
	var at: Vector3 = _crowd.get_unit_position(nearest)
	var type_index: int = _crowd.get_type_index(nearest)
	# The enemy cap is full: the elite takes that enemy's place.
	_crowd.despawn_unit(nearest)
	var elite: int = _crowd.spawn_elite(type_index, at)
	if elite < 0:
		return
	if _scenario == "chain":
		# More elites inside the circle: each one starts another wave where it falls.
		for k: int in CHAIN_ELITES - 1:
			var other: int = _crowd.get_nearest(at + Vector3.RIGHT.rotated(Vector3.UP, TAU * float(k) / 3.0) * 7.0, CrowdManager.TEAM_ENEMY, 60.0)
			if other >= 0 and not _crowd.is_elite(other):
				var place: Vector3 = _crowd.get_unit_position(other)
				_crowd.despawn_unit(other)
				_crowd.spawn_elite(type_index, place)
		_crowd.rebuild_grid()
	var before: int = _effects.conversion.converted_total
	_crowd.kill_unit(elite, CrowdManager.TEAM_ALLY)
	_effects.conversion.process_queue()
	_purify_converted += _effects.conversion.converted_total - before
	_purify_count += 1
	var now: int = Time.get_ticks_usec()
	if _purify_window_frames > 0:
		_close_purify_window(now)
	_purify_window_start_usec = now
	_purify_window_end_usec = now + PURIFY_WINDOW_USEC


func _close_purify_window(now: int) -> void:
	var seconds: float = float(mini(now, _purify_window_end_usec) - _purify_window_start_usec) / 1000000.0
	if seconds > 0.25:
		var fps: float = float(_purify_window_frames) / seconds
		if _purify_min_window_fps < 0.0 or fps < _purify_min_window_fps:
			_purify_min_window_fps = fps
	_purify_window_frames = 0
	_purify_window_end_usec = 0


## Keeps the load constant: refills allies around the Guardian and enemies at the edges.
func _top_up() -> void:
	var rng: RandomNumberGenerator = GameState.rng_spawn
	var center: Vector3 = _guardian.global_position
	while _crowd.ally_count < allies:
		var angle: float = rng.randf() * TAU
		var radius: float = rng.randf_range(1.5, 6.0)
		var at: Vector3 = center + Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		if _crowd.spawn_unit(rng.randi_range(0, _top_up_types - 1), CrowdManager.TEAM_ALLY, at) < 0:
			break
	while _crowd.enemy_count < enemies:
		var at: Vector3 = _arena.data.random_edge_point(rng, EDGE_INSET)
		if _threats != null and _crowd.enemy_elite_count < WAVE_14.elite_count:
			_crowd.spawn_elite(_random_type(rng), at * 0.5)
		elif _crowd.spawn_unit(_random_type(rng), CrowdManager.TEAM_ENEMY, at) < 0:
			break


func _random_type(rng: RandomNumberGenerator) -> int:
	if _threats == null:
		return rng.randi_range(0, _top_up_types - 1)
	var pick: float = rng.randf() * _wave_weights
	for k: int in WAVE_14.weights.size():
		pick -= WAVE_14.weights[k]
		if pick <= 0.0:
			return _crowd.type_index_of(WAVE_14.units[k].id)
	return 0


func _finish(now: int) -> void:
	_finished = true
	PerfProbe.enabled = false
	var elapsed_s: float = float(now - _measure_start_usec) / 1000000.0
	var recorded: int = mini(_frames, MAX_RECORDED_FRAMES)
	var times: PackedInt32Array = _frame_usec.slice(0, recorded)
	times.sort()
	var max_frame: int = times[recorded - 1] if recorded > 0 else 0
	var worst_count: int = maxi(1, int(ceilf(float(recorded) * 0.01)))
	var worst_sum: int = 0
	for k: int in worst_count:
		worst_sum += times[recorded - 1 - k]
	var ticks: int = _crowd.total_ticks - _ticks_start
	var sim_ms: float = float(_crowd.total_sim_usec - _sim_start_usec) / float(maxi(ticks, 1)) / 1000.0
	var render_ms: float = float(_crowd.total_render_usec - _render_start_usec) / float(maxi(ticks, 1)) / 1000.0
	var results: Dictionary = {
		"avg_fps": float(_frames) / maxf(elapsed_s, 0.001),
		"min_fps": float(maxi(_min_second_frames, 0)),
		"low1_fps": 1000000.0 / maxf(float(worst_sum) / float(worst_count), 1.0),
		"avg_frame_ms": elapsed_s * 1000.0 / float(maxi(_frames, 1)),
		"max_frame_ms": float(max_frame) / 1000.0,
		"crowd_ms": sim_ms + render_ms,
		"sim_ms": sim_ms,
		"render_ms": render_ms,
		"max_crowd_ms": float(_max_crowd_usec) / 1000.0,
		"physics_ticks": ticks,
		"allies": _crowd.ally_count,
		"enemies": _crowd.enemy_count,
		"cpu_ms": _cpu_sum / float(maxi(_frames, 1)),
		"max_cpu_ms": _cpu_max,
		"draw_calls": _draw_sum / float(maxi(_frames, 1)),
		"max_draw_calls": _draw_max,
		"primitives": _prim_sum / float(maxi(_frames, 1)),
		"max_primitives": _prim_max,
		# Real average cost of one 60 Hz frame: one physics tick of scripts + one _process.
		"cpu_frame_ms": _per_call_ms(PerfProbe.Slot.PHYSICS_SCRIPTS) + _per_call_ms(PerfProbe.Slot.PROCESS_SCRIPTS),
	}
	var line: String = "BENCHMARK_RESULT avg_fps=%.1f min_fps=%.1f low1_fps=%.1f avg_frame_ms=%.2f max_frame_ms=%.2f crowd_ms=%.3f sim_ms=%.3f render_ms=%.3f max_crowd_ms=%.3f physics_ticks=%d allies=%d enemies=%d cpu_ms=%.3f max_cpu_ms=%.3f draw_calls=%.1f max_draw_calls=%.0f primitives=%.0f max_primitives=%.0f" % [
		results["avg_fps"], results["min_fps"], results["low1_fps"], results["avg_frame_ms"], results["max_frame_ms"],
		results["crowd_ms"], results["sim_ms"], results["render_ms"], results["max_crowd_ms"], results["physics_ticks"],
		results["allies"], results["enemies"], results["cpu_ms"], results["max_cpu_ms"], results["draw_calls"],
		results["max_draw_calls"], results["primitives"], results["max_primitives"]]
	print(line)
	print(PerfProbe.report(_frames, ticks))
	var ticks_sorted: PackedInt32Array = _tick_usec.slice(0, _ticks_recorded)
	ticks_sorted.sort()
	if _ticks_recorded > 0:
		print("PERF crowd_tick_percentiles p50=%.3f p90=%.3f p99=%.3f max=%.3f ms" % [
			_percentile_ms(ticks_sorted, 0.5), _percentile_ms(ticks_sorted, 0.9),
			_percentile_ms(ticks_sorted, 0.99), _percentile_ms(ticks_sorted, 1.0)])
	if _purify_count > 0:
		if _purify_window_frames > 0:
			_close_purify_window(now)
		print("PERF purification waves=%d converted=%d window_frames=%d avg_fps=%.1f min_fps=%.1f max_frame_ms=%.2f crowd_ms=%.3f max_crowd_ms=%.3f (1 s real time after each forced wave)" % [
			_purify_count, _purify_converted, _purify_frames,
			float(_purify_frames) * 1000000.0 / float(maxi(_purify_usec, 1)), maxf(_purify_min_window_fps, 0.0),
			float(_purify_max_frame) / 1000.0, float(_purify_crowd_sum) / float(maxi(_purify_frames, 1)) / 1000.0,
			float(_purify_crowd_max) / 1000.0])
	if _preview != null:
		get_viewport().disable_3d = false
		print("PERF replay capture_ms=%.3f captures=%d memory_kb=%.0f frames=%d stage_ms=%.3f max_stage_ms=%.3f max_cpu_ms=%.3f max_draw_calls=%.0f max_primitives=%.0f" % [
			float(_recorder.capture_usec) / float(maxi(_recorder.captures, 1)) / 1000.0, _recorder.captures, float(_recorder.memory_bytes()) / 1024.0,
			_replay_frames, float(_replay_usec) / float(maxi(_replay_frames, 1)) / 1000.0, float(_replay_max_usec) / 1000.0, _replay_cpu, _replay_draws, _replay_prims])
	if _final_battle:
		print("PERF final_battle chimes=%d mirror=%d corrupted=%d ground_zones=%d" % [
			_chimes_done, _crowd.mirror_count(), _cuca.corrupted_total, _ground_effects.active_count()])
	if _patchworks != null:
		print("PERF patchworks living=%d sewn=%d" % [_patchworks.living.size(), _patchworks.sewn_total])
	if _scenario == "chain":
		print("PERF chain waves=%d in_chain=%d converted=%d" % [_effects.conversion.waves_total, _effects.conversion.chain_total, _effects.conversion.converted_total])
	if _threats != null:
		print("PERF wave14 lines=%d elite_jumps=%d hunters=%d events=%d" % [_threats.line_attacks, _threats.slams, _threats.hunters_total, _threats.events_started])
	if _triggers != null:
		print("PERF relics explosions=%d moons=%d" % [_triggers.fired.get(FOGO_FATUO.id, 0), _triggers.fired.get(LUA_CHEIA.id, 0)])
	print("PERF effects particles_live=%d particles_pool=%d sounds_played=%d" % [
		_effects.particles.live_count(), _effects.particles.pool_size(), AudioManager.played_total])
	print("PERF cpu_frame_ms=%.3f (one physics tick of scripts + one _process of scripts, averaged; the CPU monitor above is the sum of the per-second maxima)" % results["cpu_frame_ms"])
	_label.text = "[DEBUG] Benchmark (%d aliados + %d inimigos, %.0f s)\nFPS médio: %.1f   FPS mínimo: %.1f   1%% low: %.1f\nFrame: médio %.2f ms, máximo %.2f ms\nMultidão: %.2f ms por tick (simulação %.2f + render %.2f)\nCPU (processo + física): %.2f ms   Draw calls: %.0f   Triângulos: %.0f\nEsc / Start: voltar" % [
		allies, enemies, duration, results["avg_fps"], results["min_fps"], results["low1_fps"],
		results["avg_frame_ms"], results["max_frame_ms"], results["crowd_ms"], results["sim_ms"], results["render_ms"],
		results["cpu_ms"], results["draw_calls"], results["primitives"]]
	if interactive:
		_show_tour(results)
	if _quit_when_done and not interactive:
		_append_history(results)
		AudioManager.quit_after_silence(0)


## F9: the invitation to the worst moments, then their table.
func _show_tour(results: Dictionary) -> void:
	if tour_index < 0:
		_label.text += "\nEspaço / A / toque na tela: medir os %d piores momentos (%.0f s cada)" % [SCENARIOS.size(), TOUR_SECONDS]
		return
	tour_lines.append("%-10s FPS médio %6.1f   mínimo %6.1f   CPU %5.2f ms   draw calls %3.0f   triângulos %6.0f" % [
		_scenario, results["avg_fps"], results["min_fps"], results["cpu_frame_ms"], results["max_draw_calls"], results["max_primitives"]])
	if tour_index + 1 < SCENARIOS.size():
		_next_scenario()
		return
	_label.text = "[DEBUG] Os piores momentos do jogo\n" + "\n".join(tour_lines) + "\nEsc / Start: voltar"
	for line: String in tour_lines:
		print("[benchmark] ", line)


static func _percentile_ms(sorted_usec: PackedInt32Array, q: float) -> float:
	var k: int = clampi(int(floor(q * float(sorted_usec.size() - 1))), 0, sorted_usec.size() - 1)
	return float(sorted_usec[k]) / 1000.0


func _per_call_ms(slot: PerfProbe.Slot) -> float:
	return float(PerfProbe.total_usec(slot)) / float(maxi(PerfProbe.calls(slot), 1)) / 1000.0


func _append_history(results: Dictionary) -> void:
	if OS.has_feature("template"):
		return
	var path: String = ProjectSettings.globalize_path(HISTORY_PATH)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var exists: bool = FileAccess.file_exists(path)
	var file: FileAccess = FileAccess.open(path, FileAccess.READ_WRITE if exists else FileAccess.WRITE)
	if file == null:
		push_error("Benchmark: cannot write %s" % path)
		return
	if exists:
		file.close()
		_migrate_history(path)
		file = FileAccess.open(path, FileAccess.READ_WRITE)
		file.seek_end()
	else:
		file.store_line(HISTORY_HEADER)
	var adapter: String = RenderingServer.get_video_adapter_name().replace(",", " ")
	var row: PackedStringArray = PackedStringArray([
		Time.get_datetime_string_from_system(), _stage, _commit, _machine, adapter,
		"%.0f" % duration, str(results["allies"]), str(results["enemies"]),
		"%.1f" % results["avg_fps"], "%.1f" % results["min_fps"], "%.1f" % results["low1_fps"],
		"%.2f" % results["avg_frame_ms"], "%.2f" % results["max_frame_ms"],
		"%.3f" % results["crowd_ms"], "%.3f" % results["sim_ms"], "%.3f" % results["render_ms"],
		"%.3f" % results["max_crowd_ms"], str(results["physics_ticks"]),
		"%.3f" % results["cpu_ms"], "%.3f" % results["max_cpu_ms"],
		"%.1f" % results["draw_calls"], "%.0f" % results["max_draw_calls"],
		"%.0f" % results["primitives"], "%.0f" % results["max_primitives"],
	])
	file.store_line(",".join(row))
	file.close()
	print("[benchmark] row appended to %s" % HISTORY_PATH)


## Older rows (before Etapa 4) have fewer columns: rewrite the header and pad them.
func _migrate_history(path: String) -> void:
	var text: String = FileAccess.get_file_as_string(path)
	var lines: PackedStringArray = text.strip_edges(false, true).split("\n")
	if lines.is_empty() or lines[0] == HISTORY_HEADER:
		return
	var columns: int = HISTORY_HEADER.split(",").size()
	var out: PackedStringArray = PackedStringArray([HISTORY_HEADER])
	for k: int in range(1, lines.size()):
		var row: String = lines[k]
		var missing: int = columns - row.split(",").size()
		out.append(row + ",".repeat(maxi(missing, 0)))
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	file.close()


## Finds in the five places (SockFinds), the ones with more triangles.
func _dress_the_sock() -> void:
	var finds: Array[RelicData] = []
	for id: String in ["cartola", "oculos_raio_x", "meia_trocada", "buzina_de_bicicleta", "linha_infinita"]:
		finds.append(load("res://data/relics/%s.tres" % id) as RelicData)
	_guardian.wear_finds(finds)


## The ground full of scraps, all the time.
func _start_scraps() -> void:
	_scraps = LuzPickups.new()
	_scraps.config = load("res://data/luz_pickup_config.tres") as LuzPickupConfig
	_scraps.crowd = _crowd
	_scraps.guardian = _guardian
	add_child(_scraps)
	_fill_scraps()


func _fill_scraps() -> void:
	for k: int in range(_scraps.active_count(), _scraps.config.most):
		var turn: float = float(k) * 2.4
		_scraps.drop(Vector3(cos(turn), 0.0, sin(turn)) * (4.0 + float(k % 12)), [1, 3, 8][k % 3] as int, 0.0)


func _read_args() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--benchmark-quit":
			_quit_when_done = true
			interactive = false
		elif arg.begins_with("--stage="):
			_stage = arg.trim_prefix("--stage=")
		elif arg.begins_with("--commit="):
			_commit = arg.trim_prefix("--commit=")
		elif arg.begins_with("--machine="):
			_machine = arg.trim_prefix("--machine=")
		elif arg.begins_with("--duration="):
			duration = maxf(arg.trim_prefix("--duration=").to_float(), 1.0)
		elif arg.begins_with("--scenario="):
			_scenario = arg.trim_prefix("--scenario=")
			if not SCENARIOS.has(_scenario):
				push_error("Benchmark: unknown scenario %s" % _scenario)
		elif arg == "--replay":
			_with_replay = true
		elif arg == "--final-battle":
			_final_battle = true
		elif arg.begins_with("--quality="):
			Settings.set_quality(Settings.Quality.LOW if arg.trim_prefix("--quality=") == "low" else Settings.Quality.HIGH, false)
		elif arg.begins_with("--allies="):
			allies = clampi(arg.trim_prefix("--allies=").to_int(), 0, 500)
		elif arg == "--full-hands":
			_full_hands = true
		elif arg == "--no-unit-outline":
			_no_unit_outline = true
		elif arg.begins_with("--purify-every="):
			_purify_every = maxf(arg.trim_prefix("--purify-every=").to_float(), 0.0)
		elif arg.begins_with("--warmup="):
			warmup = maxf(arg.trim_prefix("--warmup=").to_float(), 0.0)
	if interactive:
		_quit_when_done = false
