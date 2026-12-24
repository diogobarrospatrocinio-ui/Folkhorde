class_name LevelUpSystem
extends Node
## Guardian XP and level (design section 8.5). Kills give XP; each level gives one card
## choice. Main pauses the game while LevelUpScreen shows the cards. A Dom or an attribute
## becomes a StatModifiers source scaled by its level; a Dom may also bring triggers.

## A level-up is waiting for a choice (Main opens the screen).
signal choice_needed(cards: Array[LevelUpCard])
## Every pending level-up has been chosen or skipped.
signal choices_done()

const BOON_SOURCE_PREFIX: String = "boon:"

@export var xp_config: XpConfig
@export var config: LevelUpConfig

var weapons: WeaponSystem
## Bonus of the families of weapons in hand.
var families: WeaponFamilies = WeaponFamilies.new()
## Runs the rules of the Dons (Main sets it; null = none).
var triggers: TriggerSystem
var build: RunBuild = RunBuild.new()
var level: int = 1
var xp: int = 0
## XP of the whole run (telemetry).
var xp_total: int = 0
var pending: int = 0
var cards: Array[LevelUpCard] = []
var rerolls_left: int = 0
## True while a choice is on screen.
var choosing: bool = false
var _held: bool = false
## Counters (tests, run log).
var skips: int = 0
var rerolls_used: int = 0

var _crowd: CrowdManager


func _ready() -> void:
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.elite_defeated.connect(_on_elite_defeated)
	EventBus.boss_defeated.connect(_on_boss_defeated)


## Starts the run's build with the starting weapon in one of [param slots] hands.
func setup(weapon_system: WeaponSystem, crowd: CrowdManager, starting_weapon: WeaponData, slots: int = 4, guardian: GuardianData = null) -> void:
	weapons = weapon_system
	_crowd = crowd
	build = RunBuild.new()
	build.weapon_slots = slots
	if guardian != null:
		build.guardian_id = guardian.id
		build.no_allies = guardian.freed_power != null
	if weapons != null:
		weapons.follow(build)
	families.follow(build)
	level = 1
	xp = 0
	pending = 0
	choosing = false
	_held = false
	if starting_weapon != null:
		build.add_weapon(starting_weapon, 1, starting_weapon.base_price)


func xp_to_next() -> int:
	return xp_config.xp_to_next(level)


## 0..1 progress to the next level (HUD bar).
func progress() -> float:
	return clampf(float(xp) / float(maxi(xp_to_next(), 1)), 0.0, 1.0)


func add_xp(amount: int) -> void:
	if amount <= 0:
		return
	xp += amount
	xp_total += amount
	while xp >= xp_to_next():
		xp -= xp_to_next()
		level += 1
		pending += 1
	if pending > 0 and not choosing and not _held:
		_open_choice()


## Holds the level-up screen (levels still count) while a boss recruitment plays, so the
## cards do not cover "O LOBISOMEM SE JUNTA À LEGIÃO". release() opens what is pending.
func hold() -> void:
	_held = true


func release() -> void:
	_held = false
	if pending > 0 and not choosing:
		_open_choice()


## The run is over (or won): no card opens any more, and the ones on the table are withdrawn.
func stop() -> void:
	_held = true
	pending = 0
	choosing = false
	cards = []


func is_held() -> bool:
	return _held


## Picks card [param index] of the current choice. Returns false if there is no such card.
func choose(index: int) -> bool:
	if not choosing or index < 0 or index >= cards.size():
		return false
	var card: LevelUpCard = cards[index]
	if card.kind == LevelUpCard.Kind.EVOLUTION:
		_apply_evolution(card.evolution)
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


func _apply_evolution(evolution: EvolutionData) -> void:
	if not build.evolve(evolution):
		return
	print("[evolution] %s -> %s" % [evolution.weapon.id, evolution.evolved.id])
	EventBus.weapon_evolved.emit(evolution.weapon.id, evolution.id)


func _apply_boon(boon: BoonData) -> void:
	var new_level: int = build.level_boon(boon, config.boon_slots)
	if new_level <= 0:
		return
	if not boon.modifiers_per_level.is_empty():
		GameState.stats.set_source(StringName(BOON_SOURCE_PREFIX + String(boon.id)), boon.modifiers_per_level, float(new_level))
	if triggers != null and not boon.triggers.is_empty():
		triggers.set_source(StringName(BOON_SOURCE_PREFIX + String(boon.id)), boon.triggers_at(new_level))


func _on_enemy_killed(unit_type: StringName, _position: Vector3, _inside_aura: bool) -> void:
	add_xp(_kill_xp(unit_type))


## An elite gives XpConfig.xp_elite in all (its enemy_killed already gave the common XP).
func _on_elite_defeated(unit_type: StringName, _position: Vector3) -> void:
	add_xp(maxi(xp_config.xp_elite - _kill_xp(unit_type), 0))


func _on_boss_defeated(_boss_id: StringName) -> void:
	add_xp(xp_config.xp_boss)


func _kill_xp(unit_type: StringName) -> int:
	var amount: int = xp_config.xp_common
	if _crowd != null:
		var type_index: int = _crowd.type_index_of(unit_type)
		if type_index >= 0 and _crowd.unit_types[type_index].xp_value > 0:
			amount = _crowd.unit_types[type_index].xp_value
	return amount
