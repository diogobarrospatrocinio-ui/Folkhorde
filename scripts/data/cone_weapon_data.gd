class_name ConeWeaponData
extends WeaponData
## A blow in front of the sock, towards the nearest enemy: the scissors (short, quick cuts)
## and the party horn (a wide blast of sound that stuns, pushes and cheers the allies on).

@export_group("Per level")
@export var interval: PackedFloat32Array = PackedFloat32Array([1, 1, 1, 1])
@export var damage: PackedFloat32Array = PackedFloat32Array([10, 10, 10, 10])
@export var reach: PackedFloat32Array = PackedFloat32Array([3, 3, 3, 3])
## Whole opening of the cone.
@export_range(10.0, 360.0, 1.0, "suffix:°") var angle: float = 90.0
@export var stun_seconds: PackedFloat32Array = PackedFloat32Array()
@export var knockback: PackedFloat32Array = PackedFloat32Array()
## Damage of the allies within the reach, all around, for buff_seconds (0.2 = +20%).
@export var ally_damage: PackedFloat32Array = PackedFloat32Array()
@export var buff_seconds: PackedFloat32Array = PackedFloat32Array([3, 3, 3, 3])

## From the start of the blow until it hurts: the time the toy takes to get there.
@export_range(0.0, 0.5, 0.01, "suffix:s") var strike_delay: float = 0.07
## Whoever takes a step back during that time is still hit.
@export_range(0.0, 2.0, 0.05, "suffix:m") var strike_slack: float = 0.0
@export_group("Last level")
## Cuts at once whoever would be left with less than this share of its life (never a boss).
@export var cut_below: PackedFloat32Array = PackedFloat32Array()
## The blow sends the shots of the enemies back, this many times as far as it reaches.
@export var returns_shots: PackedFloat32Array = PackedFloat32Array()

@export_group("Look")
## Cuts, or a wave of sound.
@export var sound_wave: bool = false


func create_runtime() -> WeaponRuntime:
	return ConeWeaponRuntime.new(self)


func stat_lines(level: int) -> Array[Array]:
	var lines: Array[Array] = []
	stat_line(lines, &"WSTAT_DAMAGE", damage, level)
	stat_line(lines, &"WSTAT_STUN", stun_seconds, level, "s")
	stat_line(lines, &"WSTAT_ALLY_DAMAGE", ally_damage, level, "%")
	stat_line(lines, &"WSTAT_INTERVAL", interval, level, "s")
	stat_line(lines, &"WSTAT_RANGE", reach, level, "m")
	return lines
