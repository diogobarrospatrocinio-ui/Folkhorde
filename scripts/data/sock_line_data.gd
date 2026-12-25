class_name SockLineData
extends Resource
## One line of the ficha of a sock (GuardianData.card_lines): something it has (green) or pays
## (red). The sentence is a translation with {places} that RuleText fills from the GuardianData,
## so it always says the number the game uses. A bar parts the big number of its strip from the words
## (EffectLine).

@export var good: bool = true
@export var key: StringName = &""
## Off = the rule arrives in Parte 2 of the Grande Atualização: written, but not shown yet.
@export var ready: bool = true
## Told only when the big sock is touched (SockDetails): nice to know, but it does not decide.
@export var details: bool = false
