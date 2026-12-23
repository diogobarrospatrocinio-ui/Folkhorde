class_name RelicData
extends Resource
## Relic sold in the shop (design section 10). RelicSystem runs it: stat modifiers, maybe only
## while the horde is big enough, and triggers (on kill, on death, every X s...).

enum Rarity { COMMON, RARE, EPIC, LEGENDARY }

@export var id: StringName = &""
@export var name_key: StringName = &""
## Its own picture (assets/icons, made by tools/generate_icons.py).
@export var icon: Texture2D
@export var description_key: StringName = &""
@export var rarity: Rarity = Rarity.COMMON
## Price in Luz at wave 1 (ShopConfig makes it grow every wave).
@export_range(0, 10000, 1) var base_price: int = 20
@export var modifiers: Array[StatModifierData] = []
## The modifiers only count while the Legion Force is at least this (0 = always).
@export_range(0, 10000, 1) var while_force_at_least: int = 0
@export var triggers: Array[TriggerEffectData] = []
