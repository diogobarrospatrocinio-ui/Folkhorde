class_name SnareWeaponData
extends WeaponData
## Boleadeira: roots the enemies nearest to the Guardian, the ones inside the Aura de Luz
## first (so they convert when they fall).

@export_range(1.0, 40.0, 0.5, "suffix:m") var reach: float = 9.0
@export_group("Per level")
@export var interval: PackedFloat32Array = PackedFloat32Array([4, 4, 4, 4, 4])
@export var targets: PackedFloat32Array = PackedFloat32Array([3, 4, 5, 6, 8])
## Damage of the stones when they close around somebody.
@export var damage: PackedFloat32Array = PackedFloat32Array()
@export var root_seconds: PackedFloat32Array = PackedFloat32Array([2.0, 2.2, 2.5, 2.8, 3.2])

@export_group("Last level")
## Above 0: it comes back with the last one it tied.
@export var brings_back: PackedFloat32Array = PackedFloat32Array()

@export_group("Evolved")
## Ties every enemy in reach, without a limit of targets (Rede da Iara).
@export var everyone: bool = false
## Then drags them into the Aura de Luz at this speed (0 = they stay where they are).
@export_range(0.0, 40.0, 0.5, "suffix:m/s") var pull_speed: float = 0.0
## Where inside the aura they stop (fraction of its radius).
@export_range(0.0, 1.0, 0.05) var pull_to: float = 0.7

@export_group("Look")
## One mark around the Guardian for the whole throw (the per-target visual is skipped).
@export var net_visual: GroundEffectData
@export var visual: GroundEffectData


func create_runtime() -> WeaponRuntime:
	return SnareWeaponRuntime.new(self)


func stat_lines(level: int) -> Array[Array]:
	var lines: Array[Array] = []
	stat_line(lines, &"WSTAT_DAMAGE", damage, level)
	stat_line(lines, &"WSTAT_TARGETS", targets, level)
	stat_line(lines, &"WSTAT_ROOT", root_seconds, level, "s")
	stat_line(lines, &"WSTAT_INTERVAL", interval, level, "s")
	return lines
