class_name AreaDamageAction
extends EffectActionData
## Damage (and an optional stun) to every enemy within a radius: Sapo acid explosion.

@export_range(0.1, 40.0, 0.1, "suffix:m") var radius: float = 2.5
@export_range(0.0, 1000.0, 0.5) var damage: float = 8.0
## Damage grows with the wave exactly like the enemies' hp, so the effect keeps its weight.
@export var follows_enemy_hp: bool = true
@export_range(0.0, 10.0, 0.1, "suffix:s") var stun_seconds: float = 0.0
## Shown on the ground (a GroundEffectData without damage), or null.
@export var visual: GroundEffectData


func run(actions: ActionSystem, at: Vector3, _unit_type: StringName) -> bool:
	actions.area_damage(at, radius, actions.scaled(damage, follows_enemy_hp), stun_seconds,
		visual != null and visual.look == GroundEffectData.Look.FIRE)
	actions.show_zone(visual, at)
	return true
