class_name SockLineData
extends Resource
## One line of the ficha of a sock (GuardianData.card_lines): something it has (green) or pays
## (red). The sentence is a translation with {places} that RuleText fills from the GuardianData,
## so it always says the number the game uses.

@export var good: bool = true
@export var key: StringName = &""
## Off = the rule arrives in Parte 2 of the Grande Atualização: written, but not shown yet.
@export var ready: bool = true
