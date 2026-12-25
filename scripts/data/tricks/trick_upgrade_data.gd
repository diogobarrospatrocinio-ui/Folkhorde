class_name TrickUpgradeData
extends Resource
## One way of changing how a Truque works (1 of 2, in waves 4 and 8). It is only data: the values
## that replace the ones of the Truque in this run.

@export var id: StringName = &""
@export var name_key: StringName = &""
## Sentence with the rule; its {places} are read from `changes`, then from the Truque.
@export var rule_key: StringName = &""
@export var changes: Dictionary[StringName, Variant] = {}


func rule_text(trick: TrickData) -> String:
	return RuleText.fill(rule_key, trick, changes)
