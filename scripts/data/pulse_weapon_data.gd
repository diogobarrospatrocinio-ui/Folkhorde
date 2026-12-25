class_name PulseWeaponData
extends WeaponData
## A wave around the Guardian every few seconds that helps the horde: Maracá (stuns enemies
## and speeds up the allies' attacks) and Tambor de Guerra (more damage to the allies near
## the Guardian). One table entry per level; an empty table = that effect is not used.

@export_group("Per level")
@export var interval: PackedFloat32Array = PackedFloat32Array([5, 5, 5, 5, 5])
@export var radius: PackedFloat32Array = PackedFloat32Array([4, 4.4, 4.8, 5.3, 6])
## Seconds the enemies within the radius are stunned.
## Damage to every enemy in the wave.
@export var damage: PackedFloat32Array = PackedFloat32Array()
@export var stun_seconds: PackedFloat32Array = PackedFloat32Array()
## Attack speed of every ally for buff_seconds (0.2 = +20%).
@export var ally_attack_speed: PackedFloat32Array = PackedFloat32Array()
## Damage of the allies within the radius for buff_seconds (0.25 = +25%).
@export var ally_damage: PackedFloat32Array = PackedFloat32Array()
@export var buff_seconds: PackedFloat32Array = PackedFloat32Array([3, 3, 3, 3, 3])
## Fraction of the damage every ally heals for buff_seconds (Tambor do Lobisomem).
@export var ally_lifesteal: PackedFloat32Array = PackedFloat32Array()

@export_group("Last level")
## Every so many beats the stun lasts twice as long.
@export var strong_every: PackedFloat32Array = PackedFloat32Array()
## The allies in the wave jump together and each one hurts where it lands: share of the blow.
@export var crew_jump: PackedFloat32Array = PackedFloat32Array()

@export_group("Evolved")
## The bonuses reach the whole horde, not only the allies within the radius.
@export var whole_horde: bool = false
## Stunned enemies within the radius below this fraction of life become allies (0 = off).
@export_range(0.0, 1.0, 0.01) var convert_below_hp: float = 0.0

@export_group("Look")
@export var visual: GroundEffectData


func create_runtime() -> WeaponRuntime:
	return PulseWeaponRuntime.new(self)


func stat_lines(level: int) -> Array[Array]:
	var lines: Array[Array] = []
	stat_line(lines, &"WSTAT_DAMAGE", damage, level)
	stat_line(lines, &"WSTAT_STUN", stun_seconds, level, "s")
	stat_line(lines, &"WSTAT_ALLY_SPEED", ally_attack_speed, level, "%")
	stat_line(lines, &"WSTAT_ALLY_DAMAGE", ally_damage, level, "%")
	stat_line(lines, &"WSTAT_LIFESTEAL", ally_lifesteal, level, "%")
	stat_line(lines, &"WSTAT_INTERVAL", interval, level, "s")
	stat_line(lines, &"WSTAT_RANGE", radius, level, "m")
	return lines
