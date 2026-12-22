class_name BoonData
extends Resource
## Dom da Legião (design section 8.5): passive army/Guardian upgrade, levels 1..5.
## Its modifiers are applied once per level through GameState.stats.

@export var id: StringName = &""
@export var name_key: StringName = &""
@export var description_key: StringName = &""
@export_range(1, 10, 1) var max_level: int = 5
## A Dom of one tribe (Etapa 8): LevelUpConfig makes it more likely in the late waves.
@export var tribal: bool = false
@export var card_color: Color = Color(0.55, 0.85, 1.0)
## Applied once per level (level 3 = 3 times these values).
@export var modifiers_per_level: Array[StatModifierData] = []
