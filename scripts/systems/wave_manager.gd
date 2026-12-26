class_name WaveManager
extends Node
## Plays the waves of a WaveSet (design section 8): spawns enemies at the arena edges up to
## each wave's max alive, then ends the wave when its time is up. Main opens the shop
## between waves and calls start_wave for the next one. Replaces the Etapa 2–3 spawner stub.
## F2 (debug) ends the current wave at once.

## The wave's time is up (or F2). Main collects the Luz, clears the field and opens the shop.
## Metres between an elite and its twin (Noite das Gêmeas).
const TWIN_DISTANCE: float = 3.5

signal wave_finished(wave_number: int)
## A boss wave ran out of time while its boss still fought (Main makes the boss flee).
signal boss_timed_out(boss: Boss)

@export var wave_set: WaveSet

var crowd: CrowdManager
var arena_data: ArenaData
## 0 before the first wave.
var wave_number: int = 0
var time_in_wave: float = 0.0
var running: bool = false
var current: WaveData
## The boss of the current boss wave (Main sets it); the wave waits for it.
var boss: Boss
## The run's build (Main sets it): Totens change the spawn weights and bless enemies.
var build: RunBuild
## The night being played (null = Night 1).
var night: RunModeData
## The door chosen before this wave, or null (Main sets it before start_wave).
var door: WaveDoor
## The elite that came through the door, or -1: it leaves no Linha Dourada of its own.
var door_elite: int = -1
## Noite Eterna (RunModeData): more enemies alive and more per second.
var enemy_multiplier: float = 1.0
## The same, from the relics of the run (StatModifierData.Stat.ENEMY_COUNT).
var stat_multiplier: float = 1.0

## The wave before came through a door: the enemies may have to be normal again.
var _through_door: bool = false
var _type_indices: PackedInt32Array = PackedInt32Array()
var _spawn_timer: float = 0.0
## Spawn weights of the wave, with the door.
var _weights: PackedFloat32Array = PackedFloat32Array()
var _door_elites_left: int = 0
var _elites_spawned: int = 0
## Extra enemies of an Altar Corrompido: seconds left, per second and what is due.
var _burst_left: float = 0.0
var _burst_rate: float = 0.0
var _burst_due: float = 0.0


func _ready() -> void:
	EventBus.debug_skip_wave_requested.connect(skip_wave)


## Tempo Parado: nobody comes in and the clock of the wave waits.
var frozen: bool = false


func _physics_process(delta: float) -> void:
	if not running or current == null or frozen:
		return
	time_in_wave += delta
	if time_in_wave >= current.duration_seconds and not is_endless():
		if boss != null and is_instance_valid(boss) and boss.state == Boss.State.DEFEATED:
			# The boss fell right at the end: Main ends the wave after the recruitment.
			return
		_dismiss_boss()
		end_wave()
		return
	if crowd == null:
		return
	if _elites_spawned < current.elite_count and time_in_wave >= next_elite_time():
		_elites_spawned += 1
		var elite: int = spawn_elite_group()
		var ec: EliteConfig = crowd.elite_config
		# Always one draw per elite of the wave.
		if ec != null and GameState.rng_events.randf() < ec.golden_chance and elite >= 0:
			crowd.make_golden(elite)
		if night != null and night.elite_twins and elite >= 0:
			_spawn_twin(elite)
	if _door_elites_left > 0 and time_in_wave >= door.config.elite_seconds and crowd.enemy_count < crowd.enemy_cap:
		_door_elites_left -= 1
		_spawn_door_elite()
	_tick_burst(delta)
	_spawn_timer -= delta
	if _spawn_timer > 0.0:
		return
	_spawn_timer = current.spawn_interval / (enemy_multiplier * stat_multiplier * door_count())
	var limit: int = max_alive()
	for n: int in current.spawn_batch:
		if crowd.enemy_count >= limit:
			return
		spawn_one()


## Starts wave [param number] (1-based). Returns false if the WaveSet has no such wave.
func start_wave(number: int) -> bool:
	var data: WaveData = wave_set.wave(number) if wave_set != null else null
	if data == null:
		return false
	current = data
	wave_number = number
	time_in_wave = 0.0
	_spawn_timer = 0.0
	_elites_spawned = 0
	_burst_left = 0.0
	running = true
	door_elite = -1
	_door_elites_left = door.data.extra_elites if door != null else 0
	_weights = door.weights_for(data) if door != null else PackedFloat32Array()
	GameState.wave = number
	_apply_night(number)
	if crowd != null:
		crowd.set_wave(number)
	_resolve_types()
	_spawn_burst()
	EventBus.wave_started.emit(number)
	return true


## The enemies of a harder night grow with the waves.
func _apply_night(number: int) -> void:
	if night != null:
		enemy_multiplier = night.power_at(number, night.enemy_count_multiplier)
	if crowd != null and (night != null or door != null or _through_door):
		crowd.night_hp = (night.power_at(number, night.enemy_hp_multiplier) if night != null else 1.0) * (door.data.enemy_hp if door != null else 1.0)
		crowd.night_damage = (night.power_at(number, night.enemy_damage_multiplier) if night != null else 1.0) * (door.data.enemy_damage if door != null else 1.0)
	_through_door = door != null


## More enemies because of the door.
func door_count() -> float:
	return door.data.enemy_count if door != null else 1.0


## The elite of the door: one of its toys, without escort, twin or gold.
func _spawn_door_elite() -> void:
	if arena_data == null:
		return
	var at: Vector3 = arena_data.random_edge_point(GameState.rng_spawn, current.edge_inset + 3.0)
	door_elite = crowd.spawn_elite(crowd.type_index_of(door.toys[0].id), at)
	print("[door] elite %s in wave %d" % [door.toys[0].id, wave_number])


## Ends the current wave (time up, or F2).
func end_wave() -> void:
	if not running:
		return
	running = false
	boss = null
	EventBus.wave_ended.emit(wave_number)
	wave_finished.emit(wave_number)


## F2: skip to the end of the current wave (the shop opens, then the next wave).
func skip_wave() -> void:
	if running:
		_dismiss_boss()
	end_wave()


## The wave ends with its boss still up: Main makes it flee.
func _dismiss_boss() -> void:
	if boss != null and is_instance_valid(boss) and (boss.is_hostile() or boss.state == Boss.State.ENTERING):
		boss_timed_out.emit(boss)


func has_next_wave() -> bool:
	return wave_set != null and wave_number < wave_set.count()


## Most enemies alive at once right now (horde burst included, capped by the crowd).
func max_alive() -> int:
	if current == null:
		return 0
	var cap: int = crowd.enemy_cap if crowd != null else 250
	return mini(roundi(float(current.max_alive_at(time_in_wave)) * enemy_multiplier * stat_multiplier * door_count()), cap)


## The final boss wave has no time limit.
func is_endless() -> bool:
	return current != null and current.until_the_end and boss != null and is_instance_valid(boss)


func time_left_in_wave() -> float:
	if current == null or not running:
		return 0.0
	return maxf(current.duration_seconds - time_in_wave, 0.0)


## Spawns one enemy of the current wave at a random edge point (spawn RNG stream, so the
## same seed gives the same spawns). Returns its index or -1.
func spawn_one() -> int:
	var rng: RandomNumberGenerator = GameState.rng_spawn
	var type_index: int = _pick_type(rng)
	if type_index < 0 or arena_data == null:
		return -1
	var at: Vector3 = arena_data.random_edge_point(rng, current.edge_inset)
	var made: int = crowd.spawn_unit(type_index, CrowdManager.TEAM_ENEMY, at)
	if made >= 0 and build != null:
		var chance: float = build.blessed_chance(crowd.unit_types[type_index].id)
		if chance > 0.0 and rng.randf() < chance:
			crowd.bless_unit(made)
	return made


## Spawn weight of the wave's unit [param k], with the Totens bought.
func weight_of(k: int) -> float:
	var weight: float = _weights[k] if k < _weights.size() else current.weight_of(k)
	if build != null and current.units[k] != null:
		weight *= build.spawn_multiplier(current.units[k].id)
	return weight


## Seconds into the wave when the next elite appears.
func next_elite_time() -> float:
	if current == null:
		return 0.0
	return current.elite_first_seconds + current.elite_spacing_seconds * float(_elites_spawned)


func elites_spawned() -> int:
	return _elites_spawned


## Spawns one elite of the current wave at an edge point, with its escort swarm glued to
## it (wave 3: 25 Sapos). Returns the elite's index or -1. Spawn RNG stream only.
func spawn_elite_group() -> int:
	if crowd == null or arena_data == null or current == null:
		return -1
	var rng: RandomNumberGenerator = GameState.rng_spawn
	var type_index: int = crowd.type_index_of(current.elite_unit.id) if current.elite_unit != null else _pick_type(rng)
	if type_index < 0:
		return -1
	var center: Vector3 = arena_data.random_edge_point(rng, current.edge_inset + 3.0)
	var elite: int = crowd.spawn_elite(type_index, center)
	if elite < 0:
		return -1
	print("[elite] wave %d: %s elite at (%.1f, %.1f)" % [wave_number, crowd.unit_types[type_index].id, center.x, center.z])
	if current.elite_escort_unit == null or current.elite_escort_count <= 0:
		return elite
	var escort_type: int = crowd.type_index_of(current.elite_escort_unit.id)
	if escort_type < 0:
		return elite
	var ec: EliteConfig = crowd.elite_config
	var inner: float = crowd.get_body_radius(elite) + (ec.escort_inner_gap if ec != null else 0.4)
	var spread: float = ec.escort_spread if ec != null else 2.6
	var n: int = current.elite_escort_count
	# Even disc (golden angle spiral) around the elite: no randomness needed.
	var origin: Vector3 = crowd.get_unit_position(elite)
	for k: int in n:
		var r: float = inner + spread * sqrt((float(k) + 0.5) / float(n))
		var a: float = float(k) * CrowdManager.GOLDEN_ANGLE
		if crowd.spawn_escort(escort_type, elite, origin + Vector3(cos(a) * r, 0.0, sin(a) * r)) < 0:
			break
	return elite


## Noite das Gêmeas: the same elite again, a step away from the first one.
func _spawn_twin(elite: int) -> void:
	if crowd.enemy_count >= crowd.enemy_cap:
		return
	var p: Vector3 = crowd.get_unit_position(elite)
	var inside: Vector3 = Vector3(-p.x, 0.0, -p.z).normalized() * TWIN_DISTANCE
	crowd.spawn_elite(crowd.get_type_index(elite), p + inside)


## Altar do Desafio: one more elite of a kind of this wave, without an escort.
## [param roll] (0..1, drawn when the altar was planned) decides if it is golden.
func spawn_challenge_elite(roll: float) -> int:
	if crowd == null or arena_data == null or current == null or crowd.enemy_count >= crowd.enemy_cap:
		return -1
	var rng: RandomNumberGenerator = GameState.rng_spawn
	var type_index: int = crowd.type_index_of(current.elite_unit.id) if current.elite_unit != null else _pick_type(rng)
	if type_index < 0:
		return -1
	var elite: int = crowd.spawn_elite(type_index, arena_data.random_edge_point(rng, current.edge_inset + 3.0))
	if elite >= 0 and crowd.elite_config != null and roll < crowd.elite_config.golden_chance:
		crowd.make_golden(elite)
	return elite


## Altar Corrompido: [param per_second] more enemies for [param seconds], over the limit of
## the wave (never over the cap of the crowd).
func start_extra_burst(seconds: float, per_second: float) -> void:
	_burst_left = maxf(_burst_left, seconds)
	_burst_rate = per_second


func _tick_burst(delta: float) -> void:
	if _burst_left <= 0.0:
		return
	_burst_left -= delta
	_burst_due += _burst_rate * delta
	while _burst_due >= 1.0:
		_burst_due -= 1.0
		if crowd.enemy_count < crowd.enemy_cap:
			spawn_one()


func _spawn_burst() -> void:
	if crowd == null or arena_data == null or current.burst_unit == null or current.burst_count <= 0:
		return
	var type_index: int = crowd.type_index_of(current.burst_unit.id)
	if type_index < 0:
		return
	# The escort arrives together from one side of the arena.
	var rng: RandomNumberGenerator = GameState.rng_spawn
	var center: Vector3 = arena_data.random_edge_point(rng, current.edge_inset + 2.0)
	for n: int in current.burst_count:
		var offset: Vector3 = Vector3(rng.randf_range(-2.5, 2.5), 0.0, rng.randf_range(-2.5, 2.5))
		if crowd.spawn_unit(type_index, CrowdManager.TEAM_ENEMY, center + offset) < 0:
			break


func _resolve_types() -> void:
	_type_indices = PackedInt32Array()
	if crowd == null:
		return
	for unit: UnitData in current.units:
		_type_indices.append(crowd.type_index_of(unit.id) if unit != null else -1)


func _pick_type(rng: RandomNumberGenerator) -> int:
	if _type_indices.is_empty():
		return -1
	var total: float = 0.0
	for k: int in _type_indices.size():
		if _type_indices[k] >= 0:
			total += weight_of(k)
	if total <= 0.0:
		return -1
	var roll: float = rng.randf() * total
	for k: int in _type_indices.size():
		if _type_indices[k] < 0:
			continue
		roll -= weight_of(k)
		if roll <= 0.0:
			return _type_indices[k]
	return _type_indices[_type_indices.size() - 1]
