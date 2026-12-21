class_name SpawnerStub
extends Node
## TEMPORARY (Etapa 2): keeps enemies coming from the arena edges, up to a maximum
## alive. Replaced by WaveManager and WaveData in Etapa 4.

@export var data: SpawnerStubData

var crowd: CrowdManager
var arena_data: ArenaData

var _type_indices: PackedInt32Array = PackedInt32Array()
var _timer: float = 0.0


func _physics_process(delta: float) -> void:
	if crowd == null or arena_data == null or data == null:
		return
	if _type_indices.size() != data.unit_types.size():
		_resolve_types()
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = data.spawn_interval
	for n: int in data.spawn_batch:
		if crowd.enemy_count >= data.max_alive:
			return
		spawn_one()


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
