class_name ShopSystem
extends Node
## Shop between waves (design section 9): offer_count offers from the shop RNG stream,
## reroll for reroll_base + reroll_step × rerolls in this shop, lockable offers (kept for
## the next shop), prices +price_growth_per_wave per wave. Relics are unique: an owned relic
## is never offered again. Main pauses the game while ShopScreen is open.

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
	offers_changed.emit()
	return true


func rarity_color(offer: ShopOffer) -> Color:
	return config.rarity_color(offer.rarity)


## Locked offers stay (even into the next shop); the other slots are drawn again.
func _roll(new_shop: bool) -> void:
	var kept: Array[ShopOffer] = []
	for offer: ShopOffer in offers:
		if offer != null and offer.locked:
			kept.append(offer)
	var pool: Array[RelicData] = []
	for relic: RelicData in config.relics:
		if relic == null or (build != null and build.has_relic(relic.id)):
			continue
		var shown: bool = false
		for offer: ShopOffer in kept:
			if offer.offer_id() == relic.id:
				shown = true
		if not shown:
			pool.append(relic)
	var rng: RandomNumberGenerator = GameState.rng_shop
	offers = []
	for k: int in config.offer_count:
		if not kept.is_empty():
			offers.append(kept.pop_front())
			continue
		if pool.is_empty():
			offers.append(null)
			continue
		var relic: RelicData = _pick_weighted(pool, rng)
		pool.erase(relic)
		offers.append(RelicOffer.new(relic))
	for offer: ShopOffer in offers:
		if offer != null and (new_shop or not offer.locked):
			offer.update_price(config, wave)
	offers_changed.emit()


func _pick_weighted(pool: Array[RelicData], rng: RandomNumberGenerator) -> RelicData:
	var total: float = 0.0
	for relic: RelicData in pool:
		total += config.rarity_weight(relic.rarity)
	var roll: float = rng.randf() * total
	for relic: RelicData in pool:
		roll -= config.rarity_weight(relic.rarity)
		if roll <= 0.0:
			return relic
	return pool[pool.size() - 1]
