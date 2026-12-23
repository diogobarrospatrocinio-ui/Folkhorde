class_name TotemData
extends Resource
## Totem sold in the shop (design section 9): shapes which tribe shows up. Every copy adds
## (spawn_weight_multiplier - 1) to the tribe's spawn weight (one copy = twice as frequent,
## two = three times...). Copies never run out (each costs copy_price_step more), so the
## shop always has something to sell. Part of the tribe's enemies also arrive already
## glowing gold ("convertible"): those join the legion wherever they fall.

## Paths (PathData.id) it belongs to.
@export var paths: Array[StringName] = []
@export var id: StringName = &""
@export var name_key: StringName = &""
## Its own picture (assets/icons, made by tools/generate_icons.py).
@export var icon: Texture2D
@export var tribe: UnitData
@export var rarity: RelicData.Rarity = RelicData.Rarity.COMMON
## Price in Luz at wave 1; every copy already owned adds copy_price_step.
@export_range(0, 10000, 1) var base_price: int = 18
@export_range(0, 10000, 1) var copy_price_step: int = 10
## Most copies sold in one run (0 = no limit).
@export_range(0, 99, 1) var max_copies: int = 0
## Spawn weight multiplier of one copy.
@export_range(1.0, 10.0, 0.1) var spawn_weight_multiplier: float = 2.0
## Chance per copy that an enemy of the tribe arrives already convertible (gold glow).
@export_range(0.0, 1.0, 0.01) var blessed_chance: float = 0.34


func can_sell(copies: int) -> bool:
	return max_copies <= 0 or copies < max_copies
