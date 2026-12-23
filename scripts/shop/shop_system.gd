class_name ShopSystem
extends Node
## Shop between waves (design section 9): offer_count offers from the shop RNG stream,
## reroll for reroll_base + reroll_step × rerolls in this shop, lockable offers (kept for
## the next shop), prices +price_growth_per_wave per wave. Relics are unique: an owned relic
## is never offered again; Totens never run out (they get more expensive). The shop is never all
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
	return is_open and slot >= 0 and slot < offers.size() and offers[slot] != null and GameState.luz >= offers[slot].price


## Pays and applies the offer in [param slot]. Returns false if it cannot be bought.
func buy(slot: int) -> bool:
	if not can_buy(slot):
		return false
	var offer: ShopOffer = offers[slot]
	GameState.luz -= offer.price
	offer.apply(build)
	offers[slot] = null
	purchases += 1
	if is_sold_out():
		_roll(false)
	else:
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
	var pools: Array[Array] = []
	var weights: PackedFloat32Array = PackedFloat32Array()
	for kind: Array in [[_relic_pool(shown), config.relic_weight], [_totem_pool(shown), config.totem_weight], [_training_pool(shown), config.training_weight]]:
		pools.append(kind[0])
		weights.append(kind[1])
	var rng: RandomNumberGenerator = GameState.rng_shop
	offers = []
	for k: int in config.offer_count:
		# Two rolls per slot, whatever happens in it (StableDraw).
		var kind_roll: float = rng.randf()
		var item_roll: int = rng.randi()
		if not kept.is_empty():
			offers.append(kept.pop_front())
			continue
		var pool: Array = _pick_pool(pools, weights, kind_roll)
		if pool.is_empty():
			offers.append(null)
			continue
		var offer: ShopOffer = _pick_weighted(pool, item_roll)
		pool.erase(offer)
		offers.append(offer)
	for offer: ShopOffer in offers:
		if offer != null and (new_shop or not offer.locked):
			offer.update_price(config, wave, build)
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
		if relic != null and not shown.has(relic.id) and (build == null or not (build.has_relic(relic.id) or build.is_locked(relic.id))):
			pool.append(RelicOffer.new(relic))
	return pool


## Totens of tribes that can already appear in the next wave, below their copy limit.
func _totem_pool(shown: Array[StringName]) -> Array[ShopOffer]:
	var pool: Array[ShopOffer] = []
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
	if config.tribes == null or config.tribes.training == null or wave - 1 < config.tribes.training.first_shop:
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
		item_weights.append(maxf(config.rarity_weight((item as ShopOffer).rarity, wave), 0.0001))
	return pool[StableDraw.pick(ids, item_weights, roll)] as ShopOffer
