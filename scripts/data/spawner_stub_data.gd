class_name SpawnerStubData
extends Resource
## Temporary enemy spawner settings (Etapa 2). Replaced by WaveData in Etapa 4.

## Unit types the stub can spawn and their relative weights (same length).
@export var unit_types: Array[UnitData] = []
@export var weights: PackedFloat32Array = PackedFloat32Array()
## The stub keeps at most this many enemies alive.
@export_range(0, 1000, 1) var max_alive: int = 40
@export_range(0.01, 10.0, 0.01, "suffix:s") var spawn_interval: float = 0.35
## Enemies spawned per interval.
@export_range(1, 50, 1) var spawn_batch: int = 2
## Distance inside the arena border where enemies appear.
@export_range(0.0, 10.0, 0.1, "suffix:m") var edge_inset: float = 1.0
