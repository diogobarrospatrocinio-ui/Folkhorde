class_name ThreatDirector
extends Node
## What the Guardian has to dodge (Etapa 8): at the pace set in each WaveData it picks who
## makes a marked attack (Onça and Mula in a line, elites in a circle), brings the hunters
## and starts the events of the wave. The marks themselves are the HazardSystem's.

## Something new to explain or announce (translation key); Main shows it.
signal announce(key: StringName)

const RETRY_SECONDS: float = 0.25
## Two elites do not jump at the same instant.
const ELITE_STAGGER: float = 0.35
const MAX_ELITES: int = 16
const LUNGE_CHECK_SECONDS: float = 0.1
const HINT_MARKS: StringName = &"TOAST_MARKS"
const HINT_HUNTERS: StringName = &"TOAST_HUNTERS"

var crowd: CrowdManager
var guardian: Guardian
var waves: WaveManager
var hazards: HazardSystem
## The night being played (null = Night 1).
var night: RunModeData
## Totals (tests, run log).
var line_attacks: int = 0
var slams: int = 0
var hunters_total: int = 0
var events_started: int = 0

## How many times as often the marked attacks come (door Bagunçada).
var marks: float = 1.0

var _wave: WaveData
var _time: float = 0.0
var _line_timer: float = 0.0
var _slam_timer: float = 0.0
var _hunter_timer: float = 0.0
var _hunter_unit: UnitData
var _hunter_interval: float = 0.0
var _hunter_batch: int = 0
var _hunter_max: int = 0
var _lunge_timer: float = 0.0
var _event_times: PackedFloat32Array = PackedFloat32Array()
var _event_done: PackedInt32Array = PackedInt32Array()
var _rain: RainEvent
var _rain_left: int = 0
var _rain_timer: float = 0.0
var _hints: Dictionary[StringName, bool] = {}
var _attackers: PackedInt32Array = PackedInt32Array()
var _elites: PackedInt32Array = PackedInt32Array()


func _ready() -> void:
	EventBus.wave_started.connect(_on_wave_started)
	EventBus.wave_ended.connect(_on_wave_ended)
	EventBus.elite_defeated.connect(_on_elite_defeated)
	_elites.resize(MAX_ELITES)


func setup(crowd_manager: CrowdManager, guardian_node: Guardian, wave_manager: WaveManager, hazard_system: HazardSystem) -> void:
	crowd = crowd_manager
	guardian = guardian_node
	waves = wave_manager
	hazards = hazard_system
	_attackers.resize(crowd.unit_capacity())


## Random stream of the events: they come at fixed times, so the same seed gives the same.
func rng() -> RandomNumberGenerator:
	return GameState.rng_events


func guardian_ground() -> Vector2:
	return Vector2(guardian.global_position.x, guardian.global_position.z)


## Starts the threats of [param wave] (also used by tests).
func begin(wave: WaveData) -> void:
	_wave = wave
	if hazards != null:
		hazards.wave_power = wave.mark_power
	marks = waves.door.data.marks if waves != null and waves.door != null else 1.0
	_time = 0.0
	_line_timer = wave.line_interval
	_slam_timer = wave.elite_slam_interval * 0.5
	_set_hunters(wave)
	_rain = null
	_rain_left = 0
	_event_times = PackedFloat32Array()
	_event_done = PackedInt32Array()
	for event: WaveEventData in wave.events:
		_event_times.append(event.at_seconds if event != null else INF)
		_event_done.append(0)


## The hunters of the wave, with more of them from an earlier wave in the Noite da Caçada.
func _set_hunters(wave: WaveData) -> void:
	_hunter_unit = wave.hunter_unit
	_hunter_interval = wave.hunter_interval
	_hunter_batch = wave.hunter_batch
	_hunter_max = wave.hunter_max_alive
	_hunter_timer = wave.hunter_first_seconds
	if night == null or night.hunters_from_wave <= 0 or wave.wave_number < night.hunters_from_wave:
		return
	if _hunter_unit == null or _hunter_interval <= 0.0:
		_hunter_unit = night.hunter_unit
		_hunter_interval = night.hunter_interval
		_hunter_timer = night.hunter_interval * 0.6
		_hunter_batch = 0
		_hunter_max = 0
	_hunter_batch += night.extra_hunters
	_hunter_max += night.extra_hunters


## Noite das Gêmeas: a fallen elite leaves marked spells around it.
func _on_elite_defeated(_unit_type: StringName, at: Vector3) -> void:
	if _wave == null or night == null or night.elite_spell == null:
		return
	for n: int in night.elite_spells:
		var out: Vector2 = Vector2.from_angle(TAU * (float(n) + rng().randf() * 0.5) / float(night.elite_spells)) * night.elite_spell_spread
		mark_circle(night.elite_spell, Vector2(at.x, at.z) + (out if n > 0 else Vector2.ZERO))


func stop() -> void:
	_wave = null
	_rain = null
	_rain_left = 0


func _physics_process(delta: float) -> void:
	if waves != null and (not waves.running or waves.frozen):
		return
	step(delta)


## One tick. Public so tests can drive it.
func step(delta: float) -> void:
	if _wave == null or guardian == null or guardian.is_dead():
		return
	_time += delta
	if _wave.line_interval > 0.0:
		_line_timer -= delta * marks
		if _line_timer <= 0.0:
			_line_timer = _wave.line_interval if _line_volley(_wave.line_volley) > 0 else RETRY_SECONDS
	if _wave.elite_slam_interval > 0.0 and crowd.enemy_elite_count > 0:
		_slam_timer -= delta * marks
		if _slam_timer <= 0.0:
			_slam_timer = _wave.elite_slam_interval if _elite_slams() > 0 else RETRY_SECONDS
	if _hunter_interval > 0.0 and _hunter_unit != null:
		_hunter_timer -= delta
		if _hunter_timer <= 0.0:
			_hunter_timer = _hunter_interval
			_bring_hunters()
	_lunge_timer -= delta
	if _lunge_timer <= 0.0:
		_lunge_timer = LUNGE_CHECK_SECONDS
		_hunter_lunges()
	for k: int in _event_times.size():
		if _time >= _event_times[k]:
			_start_event(k)
	_tick_rain(delta)


# ---------------------------------------------------------------------------
# For the events (WaveEventData)
# ---------------------------------------------------------------------------

## A marked line that no unit of the crowd made; [param runner] appears at its start and
## runs along it when it lands (null = nobody).
func mark_line(hazard: HazardData, from: Vector2, direction: Vector2, runner: UnitData, delay: float, length: float) -> void:
	var part: Vector2 = HazardSystem.clip_line(from, direction, length, crowd.arena_data.half_size() - 1.0)
	if part.y - part.x < 3.0:
		return
	from += direction * part.x
	length = part.y - part.x
	var at: Vector3 = Vector3(from.x, 0.0, from.y)
	var unit: int = -1
	if runner != null:
		var type_index: int = crowd.type_index_of(runner.id)
		if type_index >= 0 and crowd.enemy_count < crowd.enemy_cap:
			unit = crowd.spawn_unit(type_index, CrowdManager.TEAM_ENEMY, at)
	hazards.mark(hazard, at, direction, unit, delay, 1.0, 1.0, length)
	_hint(HINT_MARKS)


func mark_circle(hazard: HazardData, at: Vector2) -> void:
	hazards.mark(hazard, _inside(at))
	_hint(HINT_MARKS)


func spawn_near(unit: UnitData, at: Vector2) -> int:
	var type_index: int = crowd.type_index_of(unit.id) if unit != null else -1
	if type_index < 0 or crowd.enemy_count >= crowd.enemy_cap:
		return -1
	return crowd.spawn_unit(type_index, CrowdManager.TEAM_ENEMY, _inside(at))


func spawn_hunter_near(unit: UnitData, at: Vector2) -> int:
	var type_index: int = crowd.type_index_of(unit.id) if unit != null else -1
	if type_index < 0 or crowd.enemy_count >= crowd.enemy_cap:
		return -1
	var made: int = crowd.spawn_hunter(type_index, _inside(at))
	if made >= 0:
		hunters_total += 1
		_hint(HINT_HUNTERS)
	return made


func queue_rain(event: RainEvent) -> void:
	_rain = event
	_rain_left = event.drops
	_rain_timer = 0.0


# ---------------------------------------------------------------------------

## Up to [param count] units that can, chosen at random, attack in a line.
func _line_volley(count: int) -> int:
	var free: int = crowd.list_line_attackers(_attackers)
	var made: int = 0
	while made < count and free > 0:
		var k: int = GameState.rng_combat.randi_range(0, free - 1)
		var unit: int = _attackers[k]
		free -= 1
		_attackers[k] = _attackers[free]
		var hazard: HazardData = crowd.hazard_of(unit)
		var p: Vector3 = crowd.get_unit_position(unit)
		var to: Vector2 = _aim(hazard) - Vector2(p.x, p.z)
		if to.length_squared() < 0.01:
			continue
		if hazards.mark(hazard, p, to, unit) >= 0:
			made += 1
			line_attacks += 1
	if made > 0:
		_hint(HINT_MARKS)
	return made


## Hunters that got close stop and lunge along a short line.
func _hunter_lunges() -> void:
	var hazard: HazardData = crowd.hunter_config.lunge if crowd.hunter_config != null else null
	for k: int in crowd.list_lunging_hunters(_attackers):
		var unit: int = _attackers[k]
		var p: Vector3 = crowd.get_unit_position(unit)
		hazards.mark(hazard, p, guardian_ground() - Vector2(p.x, p.z), unit)


## Every elite close enough jumps on the Guardian.
func _elite_slams() -> int:
	var hazard: HazardData = crowd.elite_config.slam if crowd.elite_config != null else null
	if hazard == null:
		return 0
	var made: int = 0
	var g: Vector2 = guardian_ground()
	for k: int in crowd.list_enemy_elites(_elites):
		var unit: int = _elites[k]
		var p: Vector3 = crowd.get_unit_position(unit)
		var away: float = Vector2(p.x, p.z).distance_to(g)
		if away > hazard.max_range or crowd.is_aiming(unit) or crowd.is_lunging(unit):
			continue
		var at: Vector2 = _aim(hazard)
		if made > 0:
			# The second one closes the way out.
			at += Vector2.from_angle(GameState.rng_combat.randf() * TAU) * hazard.radius
		if hazards.mark(hazard, _inside(at), Vector2.ZERO, unit, ELITE_STAGGER * float(made)) >= 0:
			made += 1
			slams += 1
	if made > 0:
		_hint(HINT_MARKS)
	return made


## Where an attack is aimed: at the Guardian, or ahead of it (WaveData.aim_ahead).
func _aim(hazard: HazardData) -> Vector2:
	var at: Vector2 = guardian_ground()
	if _wave.aim_ahead > 0.0 and GameState.rng_combat.randf() < _wave.aim_ahead:
		at += Vector2(guardian.velocity.x, guardian.velocity.z) * hazard.warning()
	return at


func _bring_hunters() -> void:
	var distance: float = crowd.hunter_config.spawn_distance if crowd.hunter_config != null else 17.0
	for n: int in _hunter_batch:
		if crowd.hunter_count >= _hunter_max:
			return
		spawn_hunter_near(_hunter_unit, guardian_ground() + Vector2.from_angle(rng().randf() * TAU) * distance)


func _start_event(k: int) -> void:
	var event: WaveEventData = _wave.events[k]
	_event_times[k] = _time + event.repeat_seconds if event.repeat_seconds > 0.0 else INF
	_event_done[k] += 1
	events_started += 1
	if event.announce_key != &"" and _event_done[k] == 1:
		announce.emit(event.announce_key)
	print("[threat] wave %d: %s" % [_wave.wave_number, (event.get_script() as Script).get_global_name()])
	event.start(self)


func _tick_rain(delta: float) -> void:
	if _rain == null or _rain_left <= 0:
		return
	_rain_timer -= delta
	if _rain_timer > 0.0:
		return
	_rain_timer = _rain.drop_interval
	_rain_left -= 1
	var at: Vector2 = guardian_ground()
	if _rain_left % _rain.drops_per_aim == 0:
		at += Vector2(guardian.velocity.x, guardian.velocity.z) * _rain.hazard.warning() * 0.8
	else:
		at += Vector2.from_angle(rng().randf() * TAU) * _rain.spread * sqrt(rng().randf())
	mark_circle(_rain.hazard, at)


func _inside(at: Vector2) -> Vector3:
	var limit: float = crowd.arena_data.half_size() - 1.0
	return Vector3(clampf(at.x, -limit, limit), 0.0, clampf(at.y, -limit, limit))


## Explains each new threat once per run.
func _hint(key: StringName) -> void:
	if not _hints.has(key):
		_hints[key] = true
		announce.emit(key)


func _on_wave_started(_wave_number: int) -> void:
	if waves != null and waves.current != null:
		begin(waves.current)


func _on_wave_ended(_wave_number: int) -> void:
	stop()
	if hazards != null:
		hazards.clear()
