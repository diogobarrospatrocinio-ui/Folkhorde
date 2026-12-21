class_name LevelUpSystem
extends Node
## Guardian XP and level (design section 8.5). Kills give XP; each level gives one card
## choice. Main pauses the game while LevelUpScreen shows the cards. The chosen Weapon goes
## to the WeaponSystem; a Dom becomes a StatModifiers source scaled by its level.

## A level-up is waiting for a choice (Main opens the screen).
signal choice_needed(cards: Array[LevelUpCard])
## Every pending level-up has been chosen or skipped.
signal choices_done()

const BOON_SOURCE_PREFIX: String = "boon:"

@export var xp_config: XpConfig
@export var config: LevelUpConfig

var weapons: WeaponSystem
var build: RunBuild = RunBuild.new()
var level: int = 1
var xp: int = 0
var pending: int = 0
var cards: Array[LevelUpCard] = []
var rerolls_left: int = 0
## True while a choice is on screen.
var choosing: bool = false
## Counters (tests, run log).
var skips: int = 0
var rerolls_used: int = 0

var _crowd: CrowdManager


func _ready() -> void:
	EventBus.enemy_killed.connect(_on_enemy_killed)


## Starts the run's build with the Guardian's starting weapon.
func setup(weapon_system: WeaponSystem, crowd: CrowdManager, starting_weapon: WeaponData) -> void:
	weapons = weapon_system
	_crowd = crowd
	build = RunBuild.new()
	level = 1
	xp = 0
	pending = 0
	choosing = false
	if starting_weapon != null:
		_apply_weapon(starting_weapon)


func xp_to_next() -> int:
	return xp_config.xp_to_next(level)


## 0..1 progress to the next level (HUD bar).
func progress() -> float:
	return clampf(float(xp) / float(maxi(xp_to_next(), 1)), 0.0, 1.0)


func add_xp(amount: int) -> void:
	if amount <= 0:
		return
	xp += amount
	while xp >= xp_to_next():
		xp -= xp_to_next()
		level += 1
		pending += 1
	if pending > 0 and not choosing:
		_open_choice()


## Picks card [param index] of the current choice. Returns false if there is no such card.
func choose(index: int) -> bool:
	if not choosing or index < 0 or index >= cards.size():
		return false
	var card: LevelUpCard = cards[index]
	if card.kind == LevelUpCard.Kind.WEAPON:
		_apply_weapon(card.weapon)
	else:
		_apply_boon(card.boon)
	_finish_one()
	return true


## Free reroll (config.free_rerolls per level-up). Returns false if none is left.
func reroll() -> bool:
	if not choosing or rerolls_left <= 0:
		return false
	rerolls_left -= 1
	rerolls_used += 1
	cards = CardDraw.draw(config, build, GameState.rng_cards)
	choice_needed.emit(cards)
	return true


## "Pular": no card, +skip_luz Luz.
func skip() -> bool:
	if not choosing:
		return false
	GameState.add_luz(config.skip_luz)
	skips += 1
	_finish_one()
	return true


func _open_choice() -> void:
	cards = CardDraw.draw(config, build, GameState.rng_cards)
	rerolls_left = config.free_rerolls
	choosing = true
	EventBus.level_up.emit(level - pending + 1, cards)
	choice_needed.emit(cards)


func _finish_one() -> void:
	pending -= 1
	choosing = false
	if pending > 0:
		_open_choice()
	else:
		cards = []
		choices_done.emit()


func _apply_weapon(weapon: WeaponData) -> void:
	var new_level: int = build.level_weapon(weapon, config.weapon_slots)
	if new_level > 0 and weapons != null:
		weapons.set_weapon_level(weapon, new_level)


func _apply_boon(boon: BoonData) -> void:
	var new_level: int = build.level_boon(boon, config.boon_slots)
	if new_level > 0:
		GameState.stats.set_source(StringName(BOON_SOURCE_PREFIX + String(boon.id)), boon.modifiers_per_level, float(new_level))


func _on_enemy_killed(unit_type: StringName, _position: Vector3, _inside_aura: bool) -> void:
	var amount: int = xp_config.xp_common
	if _crowd != null:
		var type_index: int = _crowd.type_index_of(unit_type)
		if type_index >= 0 and _crowd.unit_types[type_index].xp_value > 0:
			amount = _crowd.unit_types[type_index].xp_value
	add_xp(amount)
