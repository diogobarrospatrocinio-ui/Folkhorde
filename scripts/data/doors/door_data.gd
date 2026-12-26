class_name DoorData
extends Resource
## A kind of door between two waves (Grande Atualização, section 7.5): how dangerous the next wave
## is and what it gives at the end. Everything here is written on the door, nothing is hidden.

@export var id: StringName = &""
@export var name_key: StringName = &""
@export var color: Color = Color.WHITE

@export_group("Danger")
@export_range(1, 3, 1) var moons: int = 1
## What changes in the wave (translation key).
@export var rule_key: StringName = &""
@export_range(0.5, 3.0, 0.05) var enemy_count: float = 1.0
@export_range(0.2, 3.0, 0.05) var enemy_hp: float = 1.0
@export_range(0.2, 3.0, 0.05) var enemy_damage: float = 1.0
## How many times as often the marked attacks come.
@export_range(0.5, 5.0, 0.1) var marks: float = 1.0
@export_range(0, 5, 1) var extra_elites: int = 0

@export_group("Prize")
@export var prize_key: StringName = &""
## The prize in two words, for the count at the end of the wave.
@export var short_key: StringName = &""
## Part of the Retalhos of the wave given again at its end.
@export_range(0.0, 2.0, 0.01) var bonus_scraps: float = 0.0
## In the next shop: rerolls for free and offers more.
@export_range(0, 5, 1) var free_rerolls: int = 0
@export_range(0, 3, 1) var extra_offers: int = 0
## One find, chosen among this many.
@export_range(0, 4, 1) var finds: int = 0
@export_range(0, 5, 1) var threads: int = 0


func rule() -> String:
	return RuleText.fill(rule_key, self)


func prize() -> String:
	return RuleText.fill(prize_key, self)
