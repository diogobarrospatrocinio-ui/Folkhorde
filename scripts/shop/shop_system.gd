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

const DEFECTS_SOURCE: StringName = &"defects"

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
## What was taken on credit, or null (one at a time).
var debt: ShopDebt
## The last wave of the run: before it nothing is sold on credit, nobody would be there to pay.
var last_wave: int = 0
## Prizes of a door: rerolls for free and offers more, in the next shop only.
var free_rerolls: int = 0
var extra_offers: int = 0
## Things taken on credit and taken back in this run (stats, tests).
var credits: int = 0
var taken_back: int = 0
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
	free_rerolls = 0
	extra_offers = 0


func reroll_cost() -> int:
	return 0 if rerolls_done < free_rerolls else config.reroll_cost(rerolls_done - free_rerolls)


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
	_give(slot)
	return true


func _give(slot: int) -> void:
	offers[slot].apply(build)
	offers[slot] = null
	purchases += 1
	_refresh_defects()
	if is_sold_out():
		_roll(false)
	else:
		offers_changed.emit()


# --- Fiado ------------------------------------------------------------------------------------

## What the piggy bank will want for the offer at the end of the next wave.
func credit_price(slot: int) -> int:
	return ceili(float(offers[slot].price) * (1.0 + config.credit_interest))


func can_credit(slot: int) -> bool:
	return is_open and debt == null and wave < last_wave and slot >= 0 and slot < offers.size() and offers[slot] != null \
		and GameState.luz < offers[slot].price and offers[slot].refusal(build) == &""


func buy_on_credit(slot: int) -> bool:
	if not can_credit(slot):
		return false
	debt = ShopDebt.new(offers[slot], credit_price(slot))
	credits += 1
	print("[shop] credit: %s, owes %d" % [offers[slot].offer_id(), debt.amount])
	_give(slot)
	return true


## The end of a wave: the piggy bank gets all he is owed, or takes the item and what there is.
func settle_debt() -> ShopDebt.Outcome:
	if debt == null:
		return ShopDebt.Outcome.NONE
	var owed: ShopDebt = debt
	debt = null
	if GameState.luz >= owed.amount:
		GameState.luz -= owed.amount
		spent += owed.amount
		print("[shop] credit paid: %d" % owed.amount)
		return ShopDebt.Outcome.PAID
	print("[shop] credit not paid (%d of %d): %s goes back" % [GameState.luz, owed.amount, owed.offer.offer_id()])
	spent += GameState.luz
	GameState.luz = 0
	taken_back += 1
	owed.offer.take_back(build)
	_refresh_defects()
	return ShopDebt.Outcome.TAKEN


# --- Finds of the chests ----------------------------------------------------------------------

## A find for a chest opened before the shop of [param next_wave], or null when there is none left.
func draw_find(next_wave: int, run_build: RunBuild, already: Array[StringName]) -> RelicOffer:
	build = run_build
	wave = next_wave
	var roll: int = GameState.rng_chest.randi()
	var pool: Array[ShopOffer] = _relic_pool(already)
	if pool.is_empty():
		return null
	var found: RelicOffer = _pick_weighted(pool, roll) as RelicOffer
	found.gift = true
	found.update_price(config, wave, build)
	already.append(found.offer_id())
	return found


func trade_value(found: RelicOffer) -> int:
	return maxi(roundi(float(found.price) * config.chest_trade_share), 1)


func _refresh_defects() -> void:
	GameState.stats.set_source(DEFECTS_SOURCE, build.defect_modifiers())


func sell_price_of(weapon: OwnedWeapon) -> int:
	return config.sell_price(weapon.paid)


func relic_sell_price(relic: RelicData) -> int:
	return config.sell_price(roundi(float(build.relic_paid.get(relic.id, 0)) / float(maxi(build.relic_count(relic.id), 1))))


## The last weapon stays: the Guardian is never unarmed.
func can_sell_weapon(weapon: OwnedWeapon) -> bool:
	if not is_open or (debt != null and debt.is_weapon(weapon)):
		return false
	var mine: int = build.weapons.size() - (1 if debt != null and debt.offer is WeaponOffer else 0)
	return mine > 1 and build.weapons.has(weapon)


func can_sell_relic(relic: RelicData) -> bool:
	return is_open and build.has_relic(relic.id) and (debt == null or not debt.is_relic(relic))


func sell_weapon(weapon: OwnedWeapon) -> bool:
	if not can_sell_weapon(weapon):
		return false
	GameState.luz += sell_price_of(weapon)
	sales += 1
	build.remove_weapon(weapon)
	_refresh_defects()
	offers_changed.emit()
	return true


func sell_relic(relic: RelicData) -> bool:
	if not can_sell_relic(relic):
		return false
	GameState.luz += relic_sell_price(relic)
	sales += 1
	build.remove_relic(relic)
	_refresh_defects()
	offers_changed.emit()
	return true


func combine(weapon: OwnedWeapon) -> bool:
	if not is_open or not build.combine(weapon):
		return false
	var owed: WeaponOffer = debt.offer as WeaponOffer if debt != null else null
	if owed != null and not build.weapons.has(owed.taken):
		owed.taken = weapon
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
	for k: int in maxi(config.offer_count + extra_offers, kept.size()):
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
	# Always four rolls, whatever they change.
	_balance_offers(pools, rng.randi(), rng.randi())
	_make_bargain(rng.randi(), rng.randi(), new_shop)
	for offer: ShopOffer in offers:
		if offer != null and (new_shop or not offer.locked):
			offer.update_price(config, wave, build)
			var part: float = GameState.stats.multiplier(StatModifierData.Stat.SHOP_PRICE)
			if offer.defect != null:
				part *= 1.0 - config.bargain_discount
			offer.price = maxi(roundi(float(offer.price) * part), 1)
			if offer.gift:
				offer.price = 0
	offers_changed.emit()


## Good for what the player is doing: the sock, a weapon in hand or the path that leads.
func suits(offer: ShopOffer) -> bool:
	var find: RelicOffer = offer as RelicOffer
	if find != null and not find.relic.guardians.is_empty():
		return true
	var arm: WeaponOffer = offer as WeaponOffer
	if arm != null and build != null and build.weapon_level(arm.weapon.id) > 0:
		return true
	var path: PathData = config.paths.leading(build) if config.paths != null else null
	return path != null and offer.paths().has(path.id)


## Belongs to another way of playing.
func tempts(offer: ShopOffer) -> bool:
	return not suits(offer) and not offer.paths().is_empty()


## Every shop has something good for the way the player follows, and something from another one.
func _balance_offers(pools: Array[Array], good_roll: int, other_roll: int) -> void:
	if config.paths == null or config.paths.leading(build) == null:
		return
	_make_sure(suits, tempts, pools, good_roll)
	_make_sure(tempts, suits, pools, other_roll)


## If no offer is [param wanted], the last one that may leave (the only one that is
## [param kept_kind] stays) gives its place to one that is.
func _make_sure(wanted: Callable, kept_kind: Callable, pools: Array[Array], roll: int) -> void:
	var others: int = 0
	for offer: ShopOffer in offers:
		if offer != null and wanted.call(offer):
			return
		if offer != null and kept_kind.call(offer):
			others += 1
	var pool: Array[ShopOffer] = []
	for kind: Array in pools:
		for offer: ShopOffer in kind:
			if wanted.call(offer):
				pool.append(offer)
	if pool.is_empty():
		return
	for k: int in range(offers.size() - 1, -1, -1):
		if offers[k] != null and (offers[k].locked or (others <= 1 and kept_kind.call(offers[k]))):
			continue
		offers[k] = _pick_weighted(pool, roll)
		return


## One offer of each shop, a weapon or a common find, is cheap and has something wrong with it.
func _make_bargain(slot_roll: int, defect_roll: int, new_shop: bool) -> void:
	var can: Array[ShopOffer] = []
	for offer: ShopOffer in offers:
		if offer == null:
			continue
		if offer.defect != null:
			return
		var plain: bool = offer is RelicOffer and offer.rarity == RelicData.Rarity.COMMON and (offer as RelicOffer).relic.short_key == &"" and (offer as RelicOffer).relic.modifiers.size() == 1
		if not offer.locked and (offer is WeaponOffer or plain):
			can.append(offer)
	if not new_shop or can.is_empty():
		return
	var pick: ShopOffer = can[slot_roll % can.size()]
	var find: RelicOffer = pick as RelicOffer
	var bad: Array[DefectData] = []
	var given: Array[StatModifierData] = []
	if find != null:
		given = find.relic.modifiers
	for defect: DefectData in config.defects:
		if defect.fits(build, given):
			bad.append(defect)
	if not bad.is_empty():
		pick.defect = bad[defect_roll % bad.size()]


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
