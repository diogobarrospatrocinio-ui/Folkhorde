class_name ShopConfig
extends Resource
## Shop between waves (design section 9).

@export_range(1, 8, 1) var offer_count: int = 4
## Reroll cost: reroll_base + reroll_step × rerolls already done in this shop.
@export_range(0, 1000, 1) var reroll_base: int = 3
@export_range(0, 1000, 1) var reroll_step: int = 2
## Prices grow by this fraction per wave (0.06 = +6% per wave, compounded).
@export_range(0.0, 1.0, 0.01) var price_growth_per_wave: float = 0.06
## Relics that can be offered.
@export var relics: Array[RelicData] = []
## Chance weight of each rarity (common, rare, epic, legendary).
@export var rarity_weights: PackedFloat32Array = PackedFloat32Array([60, 25, 10, 5])
## Card colour of each rarity: white, blue, purple, gold.
@export var rarity_colors: PackedColorArray = PackedColorArray([Color(0.92, 0.92, 0.92), Color(0.4, 0.65, 1.0), Color(0.75, 0.45, 1.0), Color(1.0, 0.8, 0.3)])


func price_at_wave(base_price: int, wave: int) -> int:
	return roundi(float(base_price) * pow(1.0 + price_growth_per_wave, float(maxi(wave, 1) - 1)))


func reroll_cost(rerolls_done: int) -> int:
	return reroll_base + reroll_step * rerolls_done


func rarity_color(rarity: int) -> Color:
	return rarity_colors[clampi(rarity, 0, rarity_colors.size() - 1)] if not rarity_colors.is_empty() else Color.WHITE


func rarity_weight(rarity: int) -> float:
	return rarity_weights[rarity] if rarity < rarity_weights.size() else 1.0
