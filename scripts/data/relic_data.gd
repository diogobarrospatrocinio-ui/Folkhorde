class_name RelicData
extends Resource
## Relic sold in the shop (design section 10). This stage has stat-modifier relics only;
## trigger relics (on kill, on death, every X s) arrive in Etapa 6 as more effect types.

enum Rarity { COMMON, RARE, EPIC, LEGENDARY }

@export var id: StringName = &""
@export var name_key: StringName = &""
@export var description_key: StringName = &""
@export var rarity: Rarity = Rarity.COMMON
## Price in Luz at wave 1 (ShopConfig makes it grow every wave).
@export_range(0, 10000, 1) var base_price: int = 20
@export var modifiers: Array[StatModifierData] = []
