class_name WaveManager
extends Node
## Plays the waves of a WaveSet (design section 8): spawns enemies at the arena edges up to
## each wave's max alive, then ends the wave when its time is up. Main opens the shop
## between waves and calls start_wave for the next one. Replaces the Etapa 2–3 spawner stub.
## F2 (debug) ends the current wave at once.

## The wave's time is up (or F2). Main collects the Luz, clears the field and opens the shop.
signal wave_finished(wave_number: int)

@export var wave_set: WaveSet

var crowd: CrowdManager
var arena_data: ArenaData
## 0 before the first wave.
var wave_number: int = 0
var time_in_wave: float = 0.0
var running: bool = false
var current: WaveData

var _type_indices: PackedInt32Array = PackedInt32Array()
var _spawn_timer: float = 0.0


func _ready() -> void:
	EventBus.debug_skip_wave_requested.connect(skip_wave)


func _physics_process(delta: float) -> void:
	if not running or current == null:
		return
	time_in_wave += delta
	if time_in_wave >= current.duration_seconds:
		end_wave()
		return
	if crowd == null:
		return
	_spawn_timer -= delta
	if _spawn_timer > 0.0:
		return
	_spawn_timer = current.spawn_interval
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
	running = true
	GameState.wave = number
	if crowd != null:
		crowd.set_wave(number)
	_resolve_types()
	_spawn_burst()
	EventBus.wave_started.emit(number)
	return true


## Ends the current wave (time up, or F2).
func end_wave() -> void:
	if not running:
		return
	running = false
	EventBus.wave_ended.emit(wave_number)
	wave_finished.emit(wave_number)


## F2: skip to the end of the current wave (the shop opens, then the next wave).
func skip_wave() -> void:
	end_wave()


func has_next_wave() -> bool:
	return wave_set != null and wave_number < wave_set.count()


## Most enemies alive at once right now (horde burst included, capped by the crowd).
func max_alive() -> int:
	if current == null:
		return 0
	var cap: int = crowd.enemy_cap if crowd != null else 250
	return mini(current.max_alive_at(time_in_wave), cap)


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
	return crowd.spawn_unit(type_index, CrowdManager.TEAM_ENEMY, at)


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
			total += current.weight_of(k)
	if total <= 0.0:
		return -1
	var roll: float = rng.randf() * total
	for k: int in _type_indices.size():
		if _type_indices[k] < 0:
			continue
		roll -= current.weight_of(k)
		if roll <= 0.0:
			return _type_indices[k]
	return _type_indices[_type_indices.size() - 1]
