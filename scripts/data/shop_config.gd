class_name ShopConfig
extends Resource
## Shop between waves (design section 9).

@export_range(1, 8, 1) var offer_count: int = 5
## The first slots always bring a weapon, the next ones a relic; the others draw their kind.
@export_range(0, 8, 1) var weapon_offers: int = 1
@export_range(0, 8, 1) var relic_offers: int = 2
## Reroll cost: reroll_base + reroll_step × rerolls already done in this shop.
@export_range(0, 1000, 1) var reroll_base: int = 3
@export_range(0, 1000, 1) var reroll_step: int = 2
## Prices grow by this fraction per wave (0.16 = +16% per wave, compounded).
@export_range(0.0, 1.0, 0.01) var price_growth_per_wave: float = 0.06
## All the prices at once: how much the Retalhos of a run can buy.
@export_range(0.1, 5.0, 0.01) var price_factor: float = 1.0
## Luz given for a free relic when the player already has them all.
@export_range(0, 1000, 1) var gift_luz: int = 40
## A find made for the sock that plays shows up this many times more often.
@export_range(0.1, 20.0, 0.1) var sock_relic_weight: float = 3.0
## Relics and Totens that can be offered (a Totem only once its tribe can appear in the
## next wave).
@export var relics: Array[RelicData] = []
@export var totems: Array[TotemData] = []
## Treinar: the tribes and the rules (TribeConfig.training).
@export var tribes: TribeConfig
## Who keeps the shop.
@export var vendor: VendorConfig
## Chance weight of each kind of offer (each slot picks a kind, then an item).
@export_range(0.0, 100.0, 0.1) var weapon_weight: float = 0.8
@export_range(0.0, 100.0, 0.1) var relic_weight: float = 1.0
@export_range(0.0, 100.0, 0.1) var totem_weight: float = 0.8
@export_range(0.0, 100.0, 0.1) var training_weight: float = 0.6
## Chance weight of each rarity (common, rare, epic, legendary) in the first shop, moving
## to rarity_weights_late by rarity_late_wave (better items late in the run).
@export var rarity_weights: PackedFloat32Array = PackedFloat32Array([60, 25, 10, 5])
@export var rarity_weights_late: PackedFloat32Array = PackedFloat32Array([25, 35, 25, 15])
@export_range(2, 99, 1) var rarity_late_wave: int = 15
## Card colour of each rarity: white, blue, purple, gold.
@export var rarity_colors: PackedColorArray = PackedColorArray([Color(0.92, 0.92, 0.92), Color(0.4, 0.65, 1.0), Color(0.75, 0.45, 1.0), Color(1.0, 0.8, 0.3)])


@export_group("Weapons")
## Weapons for sale to everybody (the starting weapons of the guardian join them).
@export var weapons: Array[WeaponData] = []
## A level costs this many times the one before (two copies = 2).
@export_range(1.0, 5.0, 0.05) var weapon_level_factor: float = 2.0
## Weapons already in hand are this much likelier (so that pairs appear).
@export_range(0.1, 10.0, 0.05) var owned_weapon_weight: float = 1.8
## Weight of each level at the first shop and in the late waves, and the first wave of each.
@export var level_weights: PackedFloat32Array = PackedFloat32Array([100, 0, 0, 0])
@export var level_weights_late: PackedFloat32Array = PackedFloat32Array([10, 45, 35, 10])
@export var level_first_wave: PackedInt32Array = PackedInt32Array([1, 4, 8, 12])

@export_group("Selling")
## Part of what was paid that comes back.
@export_range(0.0, 1.0, 0.01) var sell_fraction: float = 0.5

@export_group("Credit (Fiado)")
## Part of the price that is added when it is paid at the end of the next wave.
@export_range(0.0, 3.0, 0.05) var credit_interest: float = 0.5

@export_group("Bargain (Pechincha)")
## Part of the price that is taken off, and what can be wrong with the item.
@export_range(0.0, 0.95, 0.05) var bargain_discount: float = 0.6
@export var defects: Array[DefectData] = []

@export_group("Chest of an elite")
## Part of the price paid for a find that the player would rather trade.
@export_range(0.0, 1.0, 0.05) var chest_trade_share: float = 0.6

@export_group("Paths")
@export var paths: PathSet


func price_at_wave(base_price: int, wave: int) -> int:
	return roundi(float(base_price) * price_factor * pow(1.0 + price_growth_per_wave, float(maxi(wave, 1) - 1)))


func reroll_cost(rerolls_done: int) -> int:
	return reroll_base + reroll_step * rerolls_done


func rarity_color(rarity: int) -> Color:
	return rarity_colors[clampi(rarity, 0, rarity_colors.size() - 1)] if not rarity_colors.is_empty() else Color.WHITE


func rarity_weight(rarity: int, wave: int = 1) -> float:
	var early: float = rarity_weights[rarity] if rarity < rarity_weights.size() else 1.0
	var late: float = rarity_weights_late[rarity] if rarity < rarity_weights_late.size() else early
	return lerpf(early, late, clampf(float(wave - 1) / float(maxi(rarity_late_wave - 1, 1)), 0.0, 1.0))


func weapon_price(weapon: WeaponData, level: int, wave: int) -> int:
	return price_at_wave(roundi(float(weapon.base_price) * pow(weapon_level_factor, float(level - 1))), wave)


## Level of a weapon on sale at [param wave] ([param roll] from 0 to 1).
func weapon_level(wave: int, roll: float) -> int:
	var u: float = clampf(float(wave - 2) / float(maxi(rarity_late_wave - 2, 1)), 0.0, 1.0)
	var weights: PackedFloat32Array = PackedFloat32Array()
	var total: float = 0.0
	for k: int in level_weights.size():
		var w: float = lerpf(level_weights[k], level_weights_late[k], u) if wave >= level_first_wave[k] else 0.0
		weights.append(w)
		total += w
	var left: float = roll * total
	for k: int in weights.size():
		left -= weights[k]
		if left <= 0.0 and weights[k] > 0.0:
			return k + 1
	return 1


func sell_price(paid: int) -> int:
	return roundi(float(paid) * sell_fraction)
