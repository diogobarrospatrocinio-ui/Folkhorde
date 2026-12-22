class_name TribeTierData
extends Resource
## One threshold of a tribe bonus (3, 9 or 27 of Force).

@export_range(1, 1000, 1) var threshold: int = 3
@export var description_key: StringName = &""
## Stats of the allies of that tribe.
@export var modifiers: Array[UnitStatModifierData] = []
@export var triggers: Array[TriggerEffectData] = []
