class_name PowerData
extends Resource
## What a Truque (TrickData) and a Badalada (ChimeData) have in common: a name, a rule written
## with the real numbers of the resource (RuleText fills the {places} of rule_key), a picture and
## how long it lasts.

@export var id: StringName = &""
@export var name_key: StringName = &""
## Sentence with the exact rule: {radius}, {cut_below%}, {duration}...
@export var rule_key: StringName = &""
## The same in one short sentence, for the choice of the sock.
@export var short_key: StringName = &""
@export var icon: Texture2D
@export_range(0.05, 20.0, 0.05, "suffix:s") var duration: float = 1.0
@export var sfx: StringName = &""
@export var color: Color = Color(1.0, 0.85, 0.4)


func rule_text() -> String:
	return RuleText.fill(rule_key, self)
