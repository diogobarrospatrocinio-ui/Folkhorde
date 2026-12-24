class_name ShopSystem
extends Node
## Shop between waves: weapons, relics, Totens and Treinar, offer_count offers from the shop
## RNG stream (the first ones are always a weapon and relics, the others draw their kind),
## reroll for reroll_base + reroll_step × rerolls in this shop, lockable offers (kept for
## the next shop), prices +price_growth_per_wave per wave. A common relic can be bought
## again and adds up, the others are unique; Totens never run out (they get more expensive).
## Weapons and relics can be sold and equal weapons combined. The shop is never all
## "Esgotado": when the last offer is bought, four new ones arrive for free. Main pauses the
## game while ShopScreen is open.

signal offers_changed()

@export var config: ShopConfig

var build: RunBuild
## Wave whose prices are used (the wave that starts after this shop).
var wave: int = 1
var rerolls_done: int = 0
var is_open: bool = false
## One entry per slot; null = empty (bought, or nothing left to offer).
var offers: Array[ShopOffer] = []
var purchases: int = 0
var rerolls_total: int = 0
## Free relics waiting for the next shop (Altar do Desafio, Baú do Malasartes).
var gifts: int = 0
## Weapons of the guardian, on sale even when they are in no general list.
var guardian_weapons: Array[WeaponData] = []
## Luz spent and got back in this run (stats, tests).
var spent: int = 0
var sales: int = 0


func open_shop(next_wave: int, run_build: RunBuild) -> void:
	build = run_build
	wave = next_wave
	rerolls_done = 0
	is_open = true
	_roll(true)


func close_shop() -> void:
	is_open = false


func reroll_cost() -> int:
	return config.reroll_cost(rerolls_done)


## Replaces every unlocked offer. Returns false if the player cannot pay.
func reroll() -> bool:
	if not is_open:
		return false
	var cost: int = reroll_cost()
	if GameState.luz < cost:
		return false
	GameState.luz -= cost
	rerolls_done += 1
	rerolls_total += 1
	_roll(false)
	return true


func toggle_lock(slot: int) -> void:
	if slot >= 0 and slot < offers.size() and offers[slot] != null:
		offers[slot].locked = not offers[slot].locked
		offers_changed.emit()


func can_buy(slot: int) -> bool:
	return is_open and slot >= 0 and slot < offers.size() and offers[slot] != null \
		and GameState.luz >= offers[slot].price and offers[slot].refusal(build) == &""


## Pays and applies the offer in [param slot]. Returns false if it cannot be bought.
func buy(slot: int) -> bool:
	if not can_buy(slot):
		return false
	var offer: ShopOffer = offers[slot]
	GameState.luz -= offer.price
	spent += offer.price
	offer.apply(build)
	offers[slot] = null
	purchases += 1
	if is_sold_out():
		_roll(false)
	else:
		offers_changed.emit()
	return true


func sell_price_of(weapon: OwnedWeapon) -> int:
	return config.sell_price(weapon.paid)


func relic_sell_price(relic: RelicData) -> int:
	return config.sell_price(roundi(float(build.relic_paid.get(relic.id, 0)) / float(maxi(build.relic_count(relic.id), 1))))


## The last weapon stays: the Guardian is never unarmed.
func can_sell_weapon(weapon: OwnedWeapon) -> bool:
	return is_open and build.weapons.size() > 1 and build.weapons.has(weapon)


func sell_weapon(weapon: OwnedWeapon) -> bool:
	if not can_sell_weapon(weapon):
		return false
	GameState.luz += sell_price_of(weapon)
	sales += 1
	build.remove_weapon(weapon)
	offers_changed.emit()
	return true


func sell_relic(relic: RelicData) -> bool:
	if not is_open or not build.has_relic(relic.id):
		return false
	GameState.luz += relic_sell_price(relic)
	sales += 1
	build.remove_relic(relic)
	offers_changed.emit()
	return true


func combine(weapon: OwnedWeapon) -> bool:
	if not is_open or not build.combine(weapon):
		return false
	offers_changed.emit()
	return true


func is_sold_out() -> bool:
	for offer: ShopOffer in offers:
		if offer != null:
			return false
	return true


func rarity_color(offer: ShopOffer) -> Color:
	return config.rarity_color(offer.rarity)


## Locked offers stay (even into the next shop); the other slots are drawn again.
func _roll(new_shop: bool) -> void:
	var kept: Array[ShopOffer] = []
	var shown: Array[StringName] = []
	for offer: ShopOffer in offers:
		if offer != null and offer.locked:
			kept.append(offer)
			shown.append(offer.offer_id())
	if new_shop:
		_wrap_gifts(kept, shown)
	var relic_pool: Array[ShopOffer] = _relic_pool(shown)
	var weapon_pool: Array[ShopOffer] = _weapon_pool(shown)
	var pools: Array[Array] = [weapon_pool, relic_pool, _totem_pool(shown), _training_pool(shown)]
	var weights: PackedFloat32Array = PackedFloat32Array([config.weapon_weight, config.relic_weight, config.totem_weight, config.training_weight])
	var rng: RandomNumberGenerator = GameState.rng_shop
	offers = []
	for k: int in config.offer_count:
		# Three rolls per slot, whatever happens in it (StableDraw).
		var kind_roll: float = rng.randf()
		var item_roll: int = rng.randi()
		var level_roll: float = rng.randf()
		if not kept.is_empty():
			offers.append(kept.pop_front())
			continue
		var pool: Array = _pick_pool(pools, weights, kind_roll)
		if k < config.weapon_offers:
			pool = weapon_pool
		elif k < config.weapon_offers + config.relic_offers and not relic_pool.is_empty():
			pool = relic_pool
		if pool.is_empty():
			offers.append(null)
			continue
		var offer: ShopOffer = _pick_weighted(pool, item_roll)
		pool.erase(offer)
		if offer is WeaponOffer:
			offer = WeaponOffer.new((offer as WeaponOffer).weapon, config.weapon_level(wave, level_roll))
		offers.append(offer)
	for offer: ShopOffer in offers:
		if offer != null and (new_shop or not offer.locked):
			offer.update_price(config, wave, build)
			offer.price = maxi(roundi(float(offer.price) * GameState.stats.multiplier(StatModifierData.Stat.SHOP_PRICE)), 1)
			if offer.gift:
				offer.price = 0
	offers_changed.emit()


## Each gift is a relic for free in a locked slot (a reroll does not throw it away).
func _wrap_gifts(kept: Array[ShopOffer], shown: Array[StringName]) -> void:
	while gifts > 0 and kept.size() < config.offer_count:
		gifts -= 1
		var pool: Array[ShopOffer] = _relic_pool(shown)
		if pool.is_empty():
			GameState.add_luz(config.gift_luz)
			continue
		var offer: ShopOffer = _pick_weighted(pool, GameState.rng_shop.randi())
		offer.gift = true
		offer.locked = true
		kept.push_front(offer)
		shown.append(offer.offer_id())


func _relic_pool(shown: Array[StringName]) -> Array[ShopOffer]:
	var pool: Array[ShopOffer] = []
	for relic: RelicData in config.relics:
		if relic != null and relic.fits(build) and not shown.has(relic.id) and (build == null or (build.relic_count(relic.id) < relic.copy_limit() and not build.is_locked(relic.id))):
			pool.append(RelicOffer.new(relic))
	return pool


func _weapon_pool(shown: Array[StringName]) -> Array[ShopOffer]:
	var pool: Array[ShopOffer] = []
	var seen: Array[StringName] = []
	for weapon: WeaponData in guardian_weapons + config.weapons:
		if weapon == null or seen.has(weapon.id) or not weapon.fits(build):
			continue
		seen.append(weapon.id)
		if build != null and build.is_locked(weapon.id) and not guardian_weapons.has(weapon) and build.weapon_level(weapon.id) == 0:
			continue
		var offer: WeaponOffer = WeaponOffer.new(weapon, 1)
		if not shown.has(offer.offer_id()):
			pool.append(offer)
	return pool


## Totens of tribes that can already appear in the next wave, below their copy limit.
func _totem_pool(shown: Array[StringName]) -> Array[ShopOffer]:
	var pool: Array[ShopOffer] = []
	if build != null and build.no_allies:
		return pool
	for totem: TotemData in config.totems:
		if totem == null or totem.tribe == null or totem.tribe.first_wave > wave:
			continue
		if build != null and not totem.can_sell(build.totem_count(totem.id)):
			continue
		var offer: TotemOffer = TotemOffer.new(totem)
		if not shown.has(offer.offer_id()):
			pool.append(offer)
	return pool


## Treinar, from the shop TrainingConfig.first_shop on (shop N comes after wave N), for the
## tribes that can already appear.
func _training_pool(shown: Array[StringName]) -> Array[ShopOffer]:
	var pool: Array[ShopOffer] = []
	if (build != null and build.no_allies) or config.tribes == null or config.tribes.training == null or wave - 1 < config.tribes.training.first_shop:
		return pool
	for bonus: TribeBonusData in config.tribes.bonuses:
		if bonus == null or bonus.unit == null or bonus.unit.first_wave >= wave:
			continue
		if build != null and build.training_level(bonus.unit.id) >= config.tribes.training.max_levels:
			continue
		var offer: TrainingOffer = TrainingOffer.new(bonus, config.tribes.training)
		if not shown.has(offer.offer_id()):
			pool.append(offer)
	return pool


## A kind of offer by weight, among the kinds that still have items (empty = nothing left).
func _pick_pool(pools: Array[Array], weights: PackedFloat32Array, unit_roll: float) -> Array:
	var total: float = 0.0
	for k: int in pools.size():
		if not pools[k].is_empty():
			total += weights[k]
	if total <= 0.0:
		return []
	var roll: float = unit_roll * total
	var last: Array = []
	for k: int in pools.size():
		if pools[k].is_empty():
			continue
		last = pools[k]
		roll -= weights[k]
		if roll <= 0.0:
			break
	return last


func _pick_weighted(pool: Array, roll: int) -> ShopOffer:
	var ids: Array[StringName] = []
	var item_weights: PackedFloat32Array = PackedFloat32Array()
	for item: Variant in pool:
		ids.append((item as ShopOffer).offer_id())
		item_weights.append(maxf(_weight_of(item as ShopOffer), 0.0001))
	return pool[StableDraw.pick(ids, item_weights, roll)] as ShopOffer


## The path of the player is a little likelier, and so are the weapons already in hand.
func _weight_of(offer: ShopOffer) -> float:
	var weight: float = config.paths.lean_for(offer.paths(), build) if config.paths != null else 1.0
	var weapon: WeaponOffer = offer as WeaponOffer
	if weapon != null:
		return weight * (config.owned_weapon_weight if build != null and build.weapon_level(weapon.weapon.id) > 0 else 1.0)
	var find: RelicOffer = offer as RelicOffer
	if find != null and not find.relic.guardians.is_empty():
		weight *= config.sock_relic_weight
	return weight * config.rarity_weight(offer.rarity, wave)
