class_name WeaponPartData
extends Resource
## A piece of a toy sewn onto a weapon (the holey sock, Mesa de Costura): what it adds to the
## blows of that weapon. Each weapon takes one.

@export var unit: UnitData
@export var name_key: StringName = &""
@export var rule_key: StringName = &""
@export var icon: Texture2D
@export var color: Color = Color(1.0, 0.85, 0.4)

@export_group("What the blow gains")
## Jumps to this many more enemies, within jump_reach, with part of the damage.
@export_range(0, 10, 1) var jumps: int = 0
@export_range(0.5, 20.0, 0.1, "suffix:m") var jump_reach: float = 4.0
@export_range(0.0, 2.0, 0.05) var jump_damage: float = 0.6
@export_range(0.0, 3.0, 0.05) var reach_bonus: float = 0.0
## A critical blow keeps hurting for this long, in all this share of the blow.
@export_range(0.0, 20.0, 0.1, "suffix:s") var wound_seconds: float = 0.0
@export_range(0.0, 5.0, 0.05) var wound_damage: float = 0.0
## The target is dragged this fast towards the sock.
@export_range(0.0, 30.0, 0.5, "suffix:m/s") var pull_speed: float = 0.0
@export_range(0.0, 3.0, 0.05, "suffix:s") var pull_seconds: float = 0.0
@export_range(0.0, 1.0, 0.01) var stun_chance: float = 0.0
@export_range(0.0, 10.0, 0.05, "suffix:s") var stun_seconds: float = 0.0
@export var fire: GroundEffectData
## Blows between two fires.
@export_range(0.0, 10.0, 0.05, "suffix:s") var fire_rest: float = 0.0


func rule_text() -> String:
	return RuleText.fill(rule_key, self)
