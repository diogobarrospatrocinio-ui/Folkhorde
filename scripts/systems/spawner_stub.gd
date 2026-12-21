class_name SpawnerStub
extends Node
## TEMPORARY (Etapas 2–3): keeps enemies coming from the arena edges, up to a maximum
## alive (the design's wave table), and advances a "wave" counter with the design's wave
## lengths (20 s, then +5 s per wave) so the difficulty scaling can be felt (F2 skips to
## the next one). Boss waves are not special yet. Replaced by WaveManager and
## WaveData in Etapa 4.

@export var data: SpawnerStubData

var crowd: CrowdManager
var arena_data: ArenaData

var _type_indices: PackedInt32Array = PackedInt32Array()
var _timer: float = 0.0
var _wave_time: float = 0.0
var _started: bool = false


func _ready() -> void:
	EventBus.debug_skip_wave_requested.connect(advance_wave)


func _physics_process(delta: float) -> void:
	if crowd == null or arena_data == null or data == null:
		return
	if _type_indices.size() != data.unit_types.size():
		_resolve_types()
	if not _started:
		_start_first_wave()
	_wave_time += delta
	if _wave_time >= data.seconds_for_wave(GameState.wave):
		advance_wave()
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = data.spawn_interval
	var limit: int = max_alive()
	for n: int in data.spawn_batch:
		if crowd.enemy_count >= limit:
			return
		spawn_one()


## Most enemies alive at once in the current wave.
func max_alive() -> int:
	return mini(data.max_alive_for_wave(GameState.wave), crowd.enemy_cap if crowd != null else 250)


## Seconds until the next wave.
func time_left_in_wave() -> float:
	if data == null:
		return 0.0
	return maxf(data.seconds_for_wave(GameState.wave) - _wave_time, 0.0)


func advance_wave() -> void:
	if not _started:
		_start_first_wave()
	EventBus.wave_ended.emit(GameState.wave)
	_set_wave(GameState.wave + 1)
	EventBus.wave_started.emit(GameState.wave)


func _start_first_wave() -> void:
	_started = true
	_set_wave(1)
	EventBus.wave_started.emit(1)


func _set_wave(value: int) -> void:
	_wave_time = 0.0
	GameState.wave = value
	if crowd != null:
		crowd.set_wave(value)


## Spawns one enemy at a random edge point, choosing the type by weight. Uses the
## spawn RNG stream so the same seed gives the same spawns.
func spawn_one() -> int:
	var rng: RandomNumberGenerator = GameState.rng_spawn
	var type_index: int = _pick_type(rng)
	if type_index < 0:
		return -1
	var at: Vector3 = arena_data.random_edge_point(rng, data.edge_inset)
	return crowd.spawn_unit(type_index, CrowdManager.TEAM_ENEMY, at)


func _resolve_types() -> void:
	_type_indices = PackedInt32Array()
	for unit: UnitData in data.unit_types:
		_type_indices.append(crowd.type_index_of(unit.id))


func _pick_type(rng: RandomNumberGenerator) -> int:
	if _type_indices.is_empty():
		return -1
	var total: float = 0.0
	for k: int in _type_indices.size():
		total += _weight(k)
	var roll: float = rng.randf() * total
	for k: int in _type_indices.size():
		roll -= _weight(k)
		if roll <= 0.0:
			return _type_indices[k]
	return _type_indices[_type_indices.size() - 1]


func _weight(k: int) -> float:
	return data.weights[k] if k < data.weights.size() else 1.0
