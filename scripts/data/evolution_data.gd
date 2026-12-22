class_name EvolutionData
extends Resource
## Weapon evolution (design section 8.5): a weapon at its max level plus the right relic
## turns into another weapon, offered as a golden card on the next level-up. The evolved
## weapon is an ordinary WeaponData with one level.

@export var id: StringName = &""
@export var weapon: WeaponData
@export var relic: RelicData
@export var evolved: WeaponData
@export var card_color: Color = Color(1.0, 0.78, 0.2)


## The weapon is at its max level, the relic is owned and it has not evolved yet.
func is_ready(build: RunBuild) -> bool:
	if weapon == null or relic == null or evolved == null or build.has_evolved(id):
		return false
	return build.weapon_level(weapon.id) >= weapon.max_level and build.has_relic(relic.id)
