class_name TrickData
extends PowerData
## A Truque: the power a sock uses all the time (action `ability`). Each sock has two of its own
## and takes one to the run. Every kind of Truque is a script that overrides begin, step and
## finish; the numbers are in data/tricks/. GuardianAbility runs a copy of the resource, so that
## the upgrades of waves 4 and 8 only write other values in it (TrickUpgradeData.changes).

@export_range(0.0, 60.0, 0.5, "suffix:s") var cooldown: float = 7.0
## Movement of the sock (SockPose.CLIPS).
@export var motion: StringName = &"call"
## The player picks one of each pair, after waves 4 and 8 begin to be prepared in the shop.
@export var first_upgrades: Array[TrickUpgradeData] = []
@export var second_upgrades: Array[TrickUpgradeData] = []


## Uses it can keep ready.
func stock() -> int:
	return 1


## The Truque starts.
func begin(_runner: GuardianAbility) -> void:
	pass


## Every tick while it lasts (duration).
func step(_runner: GuardianAbility, _delta: float) -> void:
	pass


## The time is over, or the Truque ended itself (GuardianAbility.end).
func finish(_runner: GuardianAbility) -> void:
	pass


## The wave ended in the middle of it.
func cancel(_runner: GuardianAbility) -> void:
	pass
