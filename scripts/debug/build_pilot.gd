class_name BuildPilot
extends RefCounted
## How the test robot shops and picks its cards (debug builds only). --path=ID follows one of
## the paths of data/paths/ (it buys and combines what belongs to it, sells what does not and
## takes a little life and Luz on the way, like a player who knows what they want);
## --path=random takes any card and any offer it can pay, with a guardian and a first weapon
## drawn by lot. Its choices have their own RNG: they never touch the streams of the game.

const ARGUMENT: String = "--path="
const RANDOM: StringName = &"random"
const GUARDIANS: Array[StringName] = [&"ibere", &"general", &"jaci", &"bebe"]
## Guardian and first weapon that suit each path.
const STARTS: Dictionary[StringName, Array] = {
	&"multidao": ["general", "zarabatana"],
	&"veteranos": ["ibere", "zarabatana"],
	&"armas": ["jaci", "arco_da_lua"],
	&"fogo": ["jaci", "fogo_de_tocha"],
	&"controle": ["jaci", "boleadeira"],
	&"oferenda": ["ibere", "zarabatana"],
	# One good way of playing each sock.
	&"comum": ["ibere", "zarabatana"],
	&"general": ["general", "tambor_de_guerra"],
	&"furada": ["jaci", "arco_da_lua"],
	&"bebe": ["bebe", "boleadeira"],
}
## Truque and Badalada of each path (only what a new player already has), by sock.
const POWERS: Dictionary[StringName, Array] = {
	&"ibere": ["chule", "turma_gigante"],
	&"general": ["atacar", "turma_gigante"],
	&"jaci": ["puxao", "birra"],
	&"bebe": ["cambalhota", "birra"],
}
## The upgrades of the Truque it likes the most.
const UPGRADES: Array[StringName] = [
	&"chule_segue", &"chule_pega", &"elastico_volta", &"elastico_pouso", &"atacar_ida_e_volta", &"atacar_liberta",
	&"trincheira_roda", &"trincheira_desaba", &"puxao_solta", &"puxao_novelo", &"linha_solta_fecha_sozinha", &"linha_solta_laco",
	&"cambalhota_estalinho", &"cambalhota_reserva", &"chupeta_bomba_filhotes", &"chupeta_bomba_berreiro"]
## Weapons worth having on a path that is not about weapons.
const HELPERS: Dictionary[StringName, Array] = {
	&"multidao": ["zarabatana", "borduna", "tambor_de_guerra", "maraca"],
	&"veteranos": ["tambor_de_guerra", "zarabatana", "borduna"],
	&"armas": ["arco_da_lua", "zarabatana", "borduna"],
	&"fogo": ["fogo_de_tocha", "zarabatana", "borduna"],
	&"controle": ["boleadeira", "maraca"],
	&"oferenda": ["zarabatana", "tambor_de_guerra", "maraca"],
	&"comum": ["zarabatana", "cabide", "boleadeira", "borduna"],
	&"general": ["tambor_de_guerra"],
	&"furada": ["arco_da_lua", "tesoura", "alfineteiro", "zarabatana", "cabide", "boleadeira"],
	&"bebe": ["boleadeira", "zarabatana", "cabide", "alfineteiro"],
}
## What each path wants from a stat (points for one good purchase).
const LIKES: Dictionary[StringName, Dictionary] = {
	&"multidao": {"ALLY_CAP": 1.0, "AURA_RADIUS": 0.9, "CREW_POWER": 1.2, "ALLY_ATTACK_SPEED": 1.0, "CROWD_BOND": 1.2, "CROWD_ARMS": 1.0, "TRIBE_FORCE": 0.4, "ALLY_SPEED": 0.3},
	&"veteranos": {"VETERAN_POWER": 1.2, "FUSE_ALWAYS": 1.0, "CONVERT_LEVEL2_CHANCE": 1.0, "CREW_POWER": 1.2, "ALLY_ATTACK_SPEED": 0.9, "FUSION_COUNT": 1.5, "ALLY_CAP": 0.0},
	&"armas": {"WEAPON_DAMAGE": 1.2, "WEAPON_SPEED": 1.1, "WEAPON_CRIT": 1.0, "WEAPON_RANGE": 0.5, "LONE_HUNTER": 1.2, "ALLY_CAP": 0.0, "CREW_POWER": 0.0},
	&"fogo": {"EFFECTS": 1.3, "WEAPON_DAMAGE": 0.9, "WEAPON_SPEED": 0.6, "LONE_HUNTER": 0.7, "WEAPON_RANGE": 0.3},
	&"controle": {"EFFECTS": 1.1, "CONTROLLED_DAMAGE": 1.2, "WEAPON_DAMAGE": 1.0, "WEAPON_SPEED": 0.9, "LONE_HUNTER": 0.6},
	&"oferenda": {"CLOCK_SPEED": 1.2, "OFFERING_POWER": 0.5, "OFFERING_ECHO": 1.2, "ABILITY_COOLDOWN": 1.1, "TRIBE_FORCE": 0.8, "ALLY_CAP": 0.7, "CREW_POWER": 0.7},
	&"comum": {"GUARDIAN_MAX_HP": 0.7, "GUARDIAN_DAMAGE_TAKEN": 0.65, "WEAPON_DAMAGE": 1.0, "WEAPON_SPEED": 1.0, "WEAPON_CRIT": 0.8, "WEAPON_RANGE": 0.5, "CROWD_ARMS": 1.3, "CROWD_BOND": 1.3, "TEAMWORK": 1.6, "ALLY_CAP": 0.8, "AURA_RADIUS": 0.7, "CREW_POWER": 0.7, "ALLY_ATTACK_SPEED": 0.5},
	&"general": {"GUARDIAN_MAX_HP": 0.8, "GUARDIAN_DAMAGE_TAKEN": 0.7, "ALLY_CAP": 1.1, "AURA_RADIUS": 1.2, "CREW_POWER": 1.2, "ALLY_ATTACK_SPEED": 1.0, "CROWD_BOND": 1.4, "TRIBE_FORCE": 0.4, "ALLY_SPEED": 0.3, "VETERAN_POWER": 0.4, "ABILITY_COOLDOWN": 0.3},
	&"furada": {"GUARDIAN_MAX_HP": 0.7, "GUARDIAN_DAMAGE_TAKEN": 0.65, "WEAPON_DAMAGE": 1.2, "WEAPON_SPEED": 1.2, "WEAPON_CRIT": 1.0, "WEAPON_RANGE": 0.5, "LONE_HUNTER": 1.3, "FREED_POWER": 1.6, "FREED_KEEP": 1.6, "AURA_RADIUS": 0.8, "ABILITY_COOLDOWN": 0.4},
	&"bebe": {"WEAPON_DAMAGE": 1.2, "WEAPON_SPEED": 1.1, "WEAPON_CRIT": 0.9, "WEAPON_RANGE": 0.7, "DODGE_BLAST": 1.6, "DODGE_WINDOW": 1.0, "DODGE_HEAL": 1.6, "GUARDIAN_MAX_HP": 0.9, "GUARDIAN_DAMAGE_TAKEN": 0.7, "ALLY_CAP": 0.3, "AURA_RADIUS": 0.5},
}
## The good ways of playing look at the families of weapons and at the finds of the sock.
const SOCKS: Array[StringName] = [&"comum", &"general", &"furada", &"bebe"]
## Every path needs to stay alive and to earn.
const COMMON: Dictionary[String, float] = {
	"GUARDIAN_MAX_HP": 0.45, "GUARDIAN_DAMAGE_TAKEN": 0.45, "WAVE_HEAL": 0.3, "LUZ_GAIN": 0.35,
	"CLOCK_SPEED": 0.3, "ABILITY_COOLDOWN": 0.25, "SHOP_PRICE": 0.3, "GUARDIAN_SPEED": 0.25, "MAGNET_RADIUS": 0.05, "ENEMY_COUNT": 0.15,
	"WEALTH": 0.5, "GATHERERS": 0.3, "WEAPON_REPEAT": 0.7, "PATCHWORK_ROOM": 1.1, "CHIME_MARKS": 0.7, "CHIME_LENGTH": 0.4, "SWEEP_SHARE": 0.3,
}
const GOOD: float = 0.55
## Good enough to buy it on credit.
const GREAT: float = 1.8
## How much a player likes each Remendado: the latest ones are the strongest.
const SEWING: Dictionary[StringName, float] = {
	&"sapo_bomba": 1.0, &"pterodatilo": 1.1, &"helicoptero": 1.2, &"discoteca": 1.3, &"rei_do_barulho": 1.4, &"sapomovel": 2.0, &"dino_turbo": 2.1}
## Pieces of toy in the order the holey sock wants them.
const PIECES: Array[StringName] = [&"sapo", &"onca", &"morcego", &"mula", &"saci", &"curupira"]
## From this wave on it saves its last Linhas Douradas for the recipes of the Carrinho (wave 11).
const SAVE_FROM_WAVE: int = 9

var path: StringName = &""
var main: Main
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


static func wanted() -> StringName:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(ARGUMENT):
			return StringName(arg.trim_prefix(ARGUMENT))
	return &""


## Guardian and first weapon of the path, unless the command line names others.
static func choose_start(path_id: StringName, run_seed: int) -> void:
	var guardian_id: String = "ibere"
	var weapon_id: String = ""
	if path_id == RANDOM:
		var dice: RandomNumberGenerator = RandomNumberGenerator.new()
		dice.seed = run_seed * 7919 + 17
		guardian_id = GUARDIANS[dice.randi() % GUARDIANS.size()]
		if DebugArgs.guardian() != null:
			guardian_id = DebugArgs.guardian().id
		var data: GuardianData = load("res://data/guardians/%s.tres" % guardian_id) as GuardianData
		weapon_id = data.starting_weapons[dice.randi() % data.starting_weapons.size()].id
	elif STARTS.has(path_id):
		guardian_id = STARTS[path_id][0] as String
		weapon_id = STARTS[path_id][1] as String
	GameState.chosen_guardian = load("res://data/guardians/%s.tres" % guardian_id) as GuardianData
	GameState.chosen_trick = load("res://data/tricks/%s.tres" % POWERS[StringName(guardian_id)][0]) as TrickData
	GameState.chosen_chime = load("res://data/chimes/%s.tres" % POWERS[StringName(guardian_id)][1]) as ChimeData
	if path_id == RANDOM:
		var free: Array[ChimeData] = []
		for item: ChimeData in GuardianSelect.CHIMES.chimes:
			if item.unlock_sock == &"":
				free.append(item)
		GameState.chosen_chime = free[posmod(run_seed, free.size())]
	if weapon_id != "":
		GameState.chosen_weapon = load("res://data/weapons/%s.tres" % weapon_id) as WeaponData


func _init(path_id: StringName, game: Main) -> void:
	path = path_id
	main = game
	rng.seed = GameState.run_seed * 104729 + 31


func choose_card() -> void:
	var system: LevelUpSystem = main.level_up
	var cards: Array[LevelUpCard] = system.cards
	if cards.is_empty():
		system.skip()
		return
	if path == RANDOM:
		main.level_up_screen.choose(rng.randi() % cards.size())
		return
	var pick: int = 0
	var best: float = -100.0
	for k: int in cards.size():
		var worth: float = _card_worth(cards[k])
		if worth > best:
			best = worth
			pick = k
	if best < GOOD and system.rerolls_left > 0:
		system.reroll()
		return
	main.level_up_screen.choose(pick)


## The find to keep, or -1 to trade it for Retalhos.
func best_find(chest: ChestScreen.Chest) -> int:
	if path == RANDOM:
		return rng.randi() % chest.finds.size() if chest.by_door or rng.randf() < 0.5 else -1
	var pick: int = 0 if chest.by_door else -1
	var best: float = GOOD if pick < 0 else -100.0
	for k: int in chest.finds.size():
		var worth: float = _offer_worth(chest.finds[k])
		if worth > best:
			best = worth
			pick = k
	return pick


## The door this path would open: what the prize is worth now against how dangerous it is for the
## life that is left.
func best_door(doors: Array[WaveDoor]) -> int:
	if path == RANDOM:
		return rng.randi() % doors.size()
	var pick: int = 0
	var best: float = -100.0
	for k: int in doors.size():
		var worth: float = _door_worth(doors[k])
		if worth > best:
			best = worth
			pick = k
	return pick


func _door_worth(door: WaveDoor) -> float:
	var data: DoorData = door.data
	var life: float = main.guardian.hp / maxf(main.guardian.max_hp(), 1.0)
	var worth: float = 0.0
	if data.bonus_scraps > 0.0:
		worth += 1.0
	if data.extra_offers > 0:
		# A better shop is worth more with money in the pocket.
		var price: float = float(main.shop.config.price_at_wave(100, main.waves.wave_number))
		worth += 1.0 + minf(float(GameState.luz) / price, 1.0)
	if data.finds > 0:
		worth += 2.1
	if data.threads > 0:
		worth += 3.0 if main.patchworks.threads < 2 else 1.6
	for toy: UnitData in door.toys:
		if main.patchworks.would_complete(toy, main.waves.wave_number + 1):
			worth += 0.7
	# More toys that fall more easily: more cloth and more friends.
	worth += maxf(data.enemy_count - 1.0, 0.0)
	# The marks on the ground are what hurts most: twice as many is a price of its own.
	worth -= maxf(data.marks - 1.0, 0.0) * (0.5 + 2.0 * (1.0 - life))
	return worth - float(data.moons - 1) * (0.35 + 2.2 * (1.0 - life))


func choose_upgrade(upgrades: Array[TrickUpgradeData]) -> int:
	if path == RANDOM:
		return rng.randi() % upgrades.size()
	for k: int in upgrades.size():
		if UPGRADES.has(upgrades[k].id):
			return k
	return 0


## The Mesa de Costura, before the purchases. [param dice] = any recipe that is possible.
static func sew(game: Main, dice: RandomNumberGenerator = null) -> void:
	if DebugArgs.no_sewing():
		return
	var table: PatchworkSystem = game.patchworks
	for step: int in 6:
		if table.sews_parts():
			if not _sew_piece(game, dice):
				return
			continue
		var pick: PatchworkData = next_recipe(game, dice)
		if pick == null or table.sew(pick) == null:
			return


## The recipe it would sew now, or null.
static func next_recipe(game: Main, dice: RandomNumberGenerator = null) -> PatchworkData:
	var table: PatchworkSystem = game.patchworks
	var open: Array[PatchworkData] = []
	for recipe: PatchworkData in table.recipes_now(game.waves.wave_number):
		if table.block_of(recipe) == PatchworkSystem.Block.NONE:
			open.append(recipe)
	if open.is_empty():
		return null
	if dice != null:
		return open[dice.randi() % open.size()]
	var wave: int = game.waves.wave_number
	var best: PatchworkData = null
	var most: float = 0.0
	for recipe: PatchworkData in open:
		var level: int = table.level_of(recipe.id)
		# A new friend first; one that fell comes back with its level; then the higher levels.
		var worth: float = SEWING[recipe.id] * (1.0 + 0.5 * float(level) if table.toy_of(recipe.id) == null else 0.75)
		if wave >= SAVE_FROM_WAVE and wave < 11 and recipe.first_wave < 11 and table.threads <= 2:
			continue
		if worth > most:
			most = worth
			best = recipe
	return best


static func _sew_piece(game: Main, dice: RandomNumberGenerator) -> bool:
	var pick: Array = next_piece(game, dice)
	return not pick.is_empty() and game.patchworks.sew_part(pick[0] as OwnedWeapon, pick[1] as WeaponPartData)


## The weapon and the piece it would sew now, or nothing.
static func next_piece(game: Main, dice: RandomNumberGenerator = null) -> Array:
	var table: PatchworkSystem = game.patchworks
	var open: Array[WeaponPartData] = []
	var on: Array[OwnedWeapon] = []
	for weapon: OwnedWeapon in game.level_up.build.weapons:
		for part: WeaponPartData in table.config.weapon_parts:
			if table.part_block(weapon, part) == PatchworkSystem.Block.NONE:
				open.append(part)
				on.append(weapon)
	if open.is_empty():
		return []
	var pick: int = dice.randi() % open.size() if dice != null else -1
	if pick < 0:
		var best: float = -1.0
		for k: int in open.size():
			var worth: float = float(PIECES.size() - PIECES.find(open[k].unit.id)) + 2.0 * float(on[k].level)
			for other: OwnedWeapon in game.level_up.build.weapons:
				if other.part == open[k]:
					worth -= 1.5
			if worth > best:
				best = worth
				pick = k
	return [on[pick], open[pick]]


func use_shop() -> void:
	var shop: ShopSystem = main.shop
	sew(main, rng if path == RANDOM else null)
	if path == RANDOM:
		_buy_anything(shop)
		return
	_tidy_hands(shop)
	_sell_useless_relics(shop)
	for visit: int in 4:
		while _buy_best(shop):
			_tidy_hands(shop)
		if GameState.luz < shop.reroll_cost() + _cheapest_wish():
			break
		shop.reroll()
	_buy_on_credit(shop)
	_lock_best(shop)


## Fiado: a great item it cannot pay, when what a wave brings is enough for the debt.
func _buy_on_credit(shop: ShopSystem) -> void:
	var income: int = floori(float(GameState.luz_earned) / float(maxi(main.waves.wave_number, 1)))
	for k: int in shop.offers.size():
		if shop.can_credit(k) and _offer_worth(shop.offers[k]) >= GREAT and shop.credit_price(k) <= GameState.luz + income:
			shop.buy_on_credit(k)
			return


## The same choices as use_shop(), slowly and on the screen, for the videos.
func shop_on_screen(pause: float) -> void:
	var shop: ShopSystem = main.shop
	var screen: ShopScreen = main.shop_screen
	await _wait(pause)
	await sew_on_screen(pause)
	_tidy_hands(shop)
	_sell_useless_relics(shop)
	# The first purchases are read with calm, the next ones go faster.
	var pace: float = pause
	for visit: int in 4:
		var pick: int = best_offer(shop)
		while pick >= 0:
			screen.press_card(pick)
			await _wait(pace * 1.5)
			screen.press_action()
			await _wait(pace * 0.6)
			await _combine_on_screen(pace)
			_tidy_hands(shop)
			pace = maxf(pace * 0.75, pause * 0.3)
			pick = best_offer(shop)
		if GameState.luz < shop.reroll_cost() + _cheapest_wish():
			break
		screen.press_reroll()
		await _wait(pace)
	_lock_best(shop)
	await _wait(pause * 0.5)
	screen.close_screen()


## Opens the Mesa de Costura, touches the toys, sews and reads the name of who woke up.
func sew_on_screen(pause: float) -> void:
	var screen: ShopScreen = main.shop_screen
	var table: SewingTable = screen.table
	if DebugArgs.no_sewing():
		return
	for step: int in 6:
		var weapon: OwnedWeapon = null
		var toys: Array[UnitData] = []
		if main.patchworks.sews_parts():
			var piece: Array = next_piece(main)
			if not piece.is_empty():
				weapon = piece[0]
				toys = [(piece[1] as WeaponPartData).unit]
		else:
			var recipe: PatchworkData = next_recipe(main)
			if recipe != null:
				toys = recipe.toys()
		if toys.is_empty():
			break
		if not table.visible:
			screen.press_tab(true)
			await _wait(pause)
		if weapon != null:
			table.press_living(main.patchworks.build.weapons.find(weapon))
		else:
			table.first = null
			table.second = null
			table.refresh()
			table.guide.look()
		await _wait(pause * 0.7)
		for unit: UnitData in toys:
			table.press_toy(unit)
			await _wait(pause * 0.7)
		table.press_sew()
		while table.cinema.visible and table.cinema.step != SewingShow.Step.AWAKE:
			await _wait(0.1)
		await _wait(pause * 1.6)
		table.cinema.close()
		await _wait(pause * 0.5)
	if table.visible:
		screen.press_tab(false)
		await _wait(pause * 0.5)


func _combine_on_screen(pause: float) -> void:
	var build: RunBuild = main.level_up.build
	for index: int in build.weapons.size():
		if build.can_combine(build.weapons[index]):
			main.shop_screen.press_weapon(index)
			await _wait(pause)
			main.shop_screen.press_second()
			await _wait(pause)
			return


func _wait(seconds: float) -> void:
	await main.get_tree().create_timer(seconds, true, false, true).timeout


func _buy_anything(shop: ShopSystem) -> void:
	for step: int in 12:
		var payable: PackedInt32Array = PackedInt32Array()
		for k: int in shop.offers.size():
			if shop.can_buy(k):
				payable.append(k)
		if payable.is_empty() and shop.debt == null and rng.randf() < 0.1:
			for k: int in shop.offers.size():
				if shop.buy_on_credit(k):
					break
		if payable.is_empty():
			if GameState.luz >= shop.reroll_cost() + 25 and shop.rerolls_done < 2:
				shop.reroll()
				continue
			break
		shop.buy(payable[rng.randi() % payable.size()])
		for weapon: OwnedWeapon in main.level_up.build.weapons.duplicate():
			if main.level_up.build.can_combine(weapon):
				shop.combine(weapon)


func _cheapest_wish() -> int:
	return main.shop.config.price_at_wave(20, main.shop.wave)


func _buy_best(shop: ShopSystem) -> bool:
	var pick: int = best_offer(shop)
	if pick < 0:
		return false
	print("[bot] shop: bought %s for %d" % [shop.offers[pick].offer_id(), shop.offers[pick].price])
	return shop.buy(pick)


## The offer that the path wants most among the ones it can pay, or -1.
func best_offer(shop: ShopSystem) -> int:
	var pick: int = -1
	var best: float = 0.0
	for k: int in shop.offers.size():
		if shop.offers[k] == null or not shop.can_buy(k):
			continue
		var worth: float = _offer_worth(shop.offers[k])
		if worth < GOOD:
			continue
		# A little better per Luz, but a great item is worth its price.
		worth /= pow(float(maxi(shop.offers[k].price, 5)), 0.35)
		if worth > best:
			best = worth
			pick = k
	return pick


func _lock_best(shop: ShopSystem) -> void:
	var pick: int = -1
	var best: float = GOOD
	for k: int in shop.offers.size():
		var offer: ShopOffer = shop.offers[k]
		if offer == null:
			continue
		var worth: float = _offer_worth(offer)
		if offer.locked and worth < GOOD:
			shop.toggle_lock(k)
		elif not offer.locked and worth > best and offer.refusal(main.level_up.build) == &"":
			best = worth
			pick = k
	if pick >= 0:
		shop.toggle_lock(pick)


## Equal weapons are combined; with the hands full, the worst one that does not suit is sold.
func _tidy_hands(shop: ShopSystem) -> void:
	var build: RunBuild = main.level_up.build
	var again: bool = true
	while again:
		again = false
		for weapon: OwnedWeapon in build.weapons.duplicate():
			if build.can_combine(weapon):
				shop.combine(weapon)
				again = true
				break
	if build.has_weapon_room():
		return
	var worst: OwnedWeapon = null
	var least: float = 1.0
	for weapon: OwnedWeapon in build.weapons:
		var worth: float = _weapon_worth(weapon.data, weapon.level)
		if worth < least:
			least = worth
			worst = weapon
	if worst != null and shop.can_sell_weapon(worst):
		print("[bot] shop: sold %s" % worst.data.id)
		shop.sell_weapon(worst)


func _sell_useless_relics(shop: ShopSystem) -> void:
	for relic: RelicData in main.level_up.build.relics.duplicate():
		if _relic_worth(relic) < 0.1:
			print("[bot] shop: sold %s" % relic.id)
			shop.sell_relic(relic)


func _offer_worth(offer: ShopOffer) -> float:
	return _item_worth(offer) + (_stats_worth(offer.defect.modifiers) * 0.6 if offer.defect != null else 0.0)


func _item_worth(offer: ShopOffer) -> float:
	if offer is WeaponOffer:
		var sale: WeaponOffer = offer as WeaponOffer
		var worth: float = _weapon_worth(sale.weapon, sale.level)
		if main.level_up.build.twin_of(sale.weapon, sale.level) != null:
			worth *= 1.9
		return worth
	if offer is RelicOffer:
		return _relic_worth((offer as RelicOffer).relic)
	if SOCKS.has(path):
		return {&"general": 1.1, &"comum": 0.7}.get(path, 0.2) as float
	return 1.1 if offer.paths().has(path) else 0.2


func _weapon_worth(weapon: WeaponData, level: int) -> float:
	var place: int = HELPERS[path].find(String(weapon.id))
	var worth: float = 0.25
	if weapon.paths.has(path):
		worth = 1.5
	elif place >= 0:
		worth = 1.2 - 0.2 * float(place)
	if SOCKS.has(path) and weapon.family != &"":
		var build: RunBuild = main.level_up.build
		if build.has_weapon_room() and WeaponFamilies.kinds(build, weapon.family, weapon) > WeaponFamilies.kinds(build, weapon.family):
			worth += 0.2 * float(WeaponFamilies.kinds(build, weapon.family))
	return worth * (1.0 + 0.35 * float(level - 1))


func _relic_worth(relic: RelicData) -> float:
	var worth: float = _stats_worth(relic.modifiers)
	if relic.modifiers.is_empty():
		worth = 0.4
	if relic.paths.has(path):
		worth = maxf(worth, 0.5) + 0.5
	if SOCKS.has(path):
		if not relic.guardians.is_empty():
			worth = maxf(worth, 0.6) + 0.6
		for evolution: EvolutionData in main.level_up.config.evolutions:
			if evolution.relic == relic and main.level_up.build.weapon_level(evolution.weapon.id) >= 2 and not main.level_up.build.has_relic(relic.id):
				worth = maxf(worth, 0.5) + 0.8
	return worth * (1.0 + 0.3 * float(relic.rarity))


func _card_worth(card: LevelUpCard) -> float:
	if card.kind == LevelUpCard.Kind.EVOLUTION:
		return 3.0 if card.paths().has(path) else 1.0
	var worth: float = _stats_worth(card.boon.modifiers_per_level)
	if card.paths().has(path):
		worth = maxf(worth, 0.6) + 0.4
	# Dons are worth more than attributes.
	return worth * (1.4 if card.kind == LevelUpCard.Kind.BOON else 1.0)


## Sum of the wishes; what a stat loses counts against it.
func _stats_worth(modifiers: Array[StatModifierData]) -> float:
	var worth: float = 0.0
	for modifier: StatModifierData in modifiers:
		var stat: String = StatModifierData.Stat.keys()[modifier.stat]
		var wish: float = LIKES[path].get(stat, COMMON.get(stat, 0.0)) as float
		worth += wish if StatText.is_good(modifier.stat, modifier.value) else -0.6 * wish
	return worth
