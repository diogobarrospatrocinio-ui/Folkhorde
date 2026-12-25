class_name PatchworkLevelData
extends Resource
## What a Remendado learns at level 2 or 3: new values for properties of its PatchworkData, and
## the sentence that says it (RuleText fills the {places} with the values of these changes).

@export var rule_key: StringName = &""
@export var changes: Dictionary[StringName, Variant] = {}


func rule_text(patchwork: PatchworkData) -> String:
	return RuleText.fill(rule_key, patchwork, changes)
