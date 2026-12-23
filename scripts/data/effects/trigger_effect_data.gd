class_name TriggerEffectData
extends Resource
## "When X happens, do Y": the trigger half of relics and tribe bonuses (CLAUDE.md
## section 7). TriggerSystem listens to EventBus once and runs the matching actions.

enum When {
	ENEMY_KILLED,
	ENEMY_KILLED_OUTSIDE_AURA,
	ALLY_DIED,
	UNIT_CONVERTED,
	EVERY_SECONDS,
	VORTICES_MERGED,
	## An enemy fell to the player's fire / while under a status, wherever it was.
	ENEMY_BURNED,
	ENEMY_KILLED_CONTROLLED,
	## A blow of a weapon of the Guardian hit somebody.
	WEAPON_HIT,
	## The Guardian used the Oferenda.
	OFFERING_USED,
}

@export var when: When = When.ENEMY_KILLED
## Only this unit type (null = any).
@export var unit: UnitData
## Fires once every this many matching events (1 = every time, 5 = 1 in 5).
@export_range(1, 100, 1) var every_nth: int = 1
## Chance to fire when it is its turn (combat RNG stream).
@export_range(0.0, 1.0, 0.01) var chance: float = 1.0
## EVERY_SECONDS: time between two uses.
@export_range(0.1, 600.0, 0.1, "suffix:s") var interval: float = 10.0
## Only while the Legion Force is at least this (0 = always).
@export_range(0, 10000, 1) var min_force: int = 0
@export var action: EffectActionData
