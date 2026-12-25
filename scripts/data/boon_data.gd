class_name BoonData
extends Resource
## Dom da Legião (design section 8.5): passive army/Guardian upgrade, levels 1..5.
## Its modifiers are applied once per level through GameState.stats.

@export var id: StringName = &""
@export var name_key: StringName = &""
## Its own picture (assets/icons, made by tools/generate_icons.py).
@export var icon: Texture2D
@export var description_key: StringName = &""
@export_range(1, 99, 1) var max_level: int = 5
## An attribute (more damage, more life...): it takes no slot and can go up all run long.
@export var attribute: bool = false
## Paths (PathData.id) it belongs to.
@export var paths: Array[StringName] = []
## Only useful with a horde: never offered to a sock without allies.
@export var needs_allies: bool = false
## A Dom of one tribe (Etapa 8): LevelUpConfig makes it more likely in the late waves.
@export var tribal: bool = false
## Applied once per level (level 3 = 3 times these values).
@export var modifiers_per_level: Array[StatModifierData] = []
## Rules it changes. The chance of each one is multiplied by the level.
@export var triggers: Array[TriggerEffectData] = []


## The triggers at [param level].
func triggers_at(level: int) -> Array[TriggerEffectData]:
	var out: Array[TriggerEffectData] = []
	for trigger: TriggerEffectData in triggers:
		if trigger == null:
			continue
		var scaled: TriggerEffectData = trigger.duplicate() as TriggerEffectData
		scaled.chance = clampf(trigger.chance * float(level), 0.0, 1.0)
		out.append(scaled)
	return out


## A copy as it is at [param level], for its description.
func at_level(level: int) -> BoonData:
	var out: BoonData = duplicate() as BoonData
	out.triggers = triggers_at(level)
	return out


## True if the sock of the run can use it.
func fits(build: RunBuild) -> bool:
	return build == null or not build.no_allies or not (needs_allies or StatModifierData.about_horde(modifiers_per_level))
