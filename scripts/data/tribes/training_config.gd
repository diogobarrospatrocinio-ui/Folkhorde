class_name TrainingConfig
extends Resource
## Treinar in the shop (design section 9).

## Number of the first shop that sells it (1 = the shop after wave 1).
## Paths (PathData.id) it belongs to.
@export var paths: Array[StringName] = []
@export_range(1, 99, 1) var first_shop: int = 3
## Force each level is worth for the tribe thresholds (3 / 9 / 27).
@export_range(1, 100, 1) var force_per_level: int = 3
@export_range(1, 100, 1) var max_levels: int = 9
@export_range(0, 3, 1) var rarity: int = 0
## Its own picture (assets/icons, made by tools/generate_icons.py).
@export var icon: Texture2D
@export_range(0, 10000, 1) var base_price: int = 18
## Added to the base price for each level already bought for that tribe.
@export_range(0, 10000, 1) var level_price_step: int = 8
