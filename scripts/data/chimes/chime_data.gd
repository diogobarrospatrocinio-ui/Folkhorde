class_name ChimeData
extends PowerData
## A Badalada: the great power of the run (action `offering`). The Relógio fills with what the
## player does and, at midnight, the player rings it whenever wanted. Any sock can take any
## Badalada, one per run. Every kind overrides begin, step and finish; the numbers are in
## data/chimes/. ChimeSystem runs it and makes the event around it (bell, light, music, eyes).
## Nothing here ever costs an ally.

## What it does for a sock without allies (empty = the same).
@export var alone_rule_key: StringName = &""
@export var alone_short_key: StringName = &""
## Winning any Noite with this sock unlocks it (empty = free).
@export var unlock_sock: StringName = &""
## Movement of the sock when it rings.
@export var motion: StringName = &"call"
## Light of the room meanwhile.
@export var room_color: Color = Color(0.5, 0.62, 1.0)


func begin(_runner: ChimeSystem) -> void:
	pass


func step(_runner: ChimeSystem, _delta: float) -> void:
	pass


## The time is over or the wave ended: put back whatever was changed.
func finish(_runner: ChimeSystem) -> void:
	pass


## The rule for the sock that is playing.
func rule_for(alone: bool) -> String:
	return RuleText.fill(alone_rule_key if alone and alone_rule_key != &"" else rule_key, self)


func short_for(alone: bool) -> String:
	return RuleText.fill(alone_short_key if alone and alone_short_key != &"" else short_key, self)
