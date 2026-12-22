class_name SnareWeaponData
extends WeaponData
## Boleadeira: roots the enemies nearest to the Guardian, the ones inside the Aura de Luz
## first (so they convert when they fall).

@export_range(1.0, 40.0, 0.5, "suffix:m") var reach: float = 9.0
@export_group("Per level")
@export var interval: PackedFloat32Array = PackedFloat32Array([4, 4, 4, 4, 4])
@export var targets: PackedFloat32Array = PackedFloat32Array([3, 4, 5, 6, 8])
@export var root_seconds: PackedFloat32Array = PackedFloat32Array([2.0, 2.2, 2.5, 2.8, 3.2])

@export_group("Look")
@export var visual: GroundEffectData


func create_runtime() -> WeaponRuntime:
	return SnareWeaponRuntime.new(self)
