class_name WaveTally
extends RefCounted
## The numbers of one wave for the count at its end (TallyScreen): what was freed and dodged, where
## the Retalhos came from and went to, and who helped the most. start() when the wave begins and
## close() when it ends; it only reads, except for the Retalhos, which are given and charged here.

## Who helped the most in the wave: a weapon, a kind of toy of the crew or a Remendado.
class Star:
	var icon: Texture2D
	var name: String = ""
	var damage: float = 0.0


var wave: int = 0
var freed: int = 0
var dodges: int = 0
var elites: int = 0
## The door of the wave (null = none) and the Retalhos it gives.
var door: WaveDoor
var door_scraps: int = 0
var swept_found: int = 0
var swept_given: int = 0
var debt: ShopDebt
var debt_outcome: ShopDebt.Outcome = ShopDebt.Outcome.NONE
## What the piggy bank took for the debt.
var charged: int = 0
var total: int = 0
var star: Star

var _freed_before: int = 0
var _dodges_before: int = 0
var _elites_before: int = 0
var _weapons_before: PackedFloat64Array = PackedFloat64Array()
var _toys_before: PackedFloat32Array = PackedFloat32Array()
var _sewn_before: Dictionary[StringName, float] = {}


static func _sum(what: PackedInt32Array) -> int:
	var out: int = 0
	for amount: int in what:
		out += amount
	return out


func start(main: Main) -> void:
	var crowd: CrowdManager = main.arena.crowd
	_freed_before = _sum(crowd.freed_by_type)
	_dodges_before = main.stats.perfect_dodges
	_elites_before = main.stats.elites_defeated
	_weapons_before = crowd.dealt_by_weapon.duplicate()
	_toys_before = crowd.damage_by_type.duplicate()
	_sewn_before.clear()
	for toy: PatchworkToy in main.patchworks.living:
		_sewn_before[toy.original.id] = toy.dealt()


## The wave is over: the prize of the door, the piggy bank with his broom, and the debt.
func close(main: Main) -> void:
	var crowd: CrowdManager = main.arena.crowd
	wave = main.waves.wave_number
	freed = _sum(crowd.freed_by_type) - _freed_before
	dodges = main.stats.perfect_dodges - _dodges_before
	elites = main.stats.elites_defeated - _elites_before
	door = main.waves.door
	main.luz_pickups.sweep()
	swept_found = main.luz_pickups.swept_found
	swept_given = main.luz_pickups.swept_given
	if door != null and door.data.bonus_scraps > 0.0:
		door_scraps = roundi(float(main.luz_pickups.collected_wave + swept_given) * door.data.bonus_scraps)
		GameState.add_luz(door_scraps)
	debt = main.shop.debt
	var before: int = GameState.luz
	debt_outcome = main.shop.settle_debt()
	charged = before - GameState.luz
	total = GameState.luz
	star = _find_star(main)


func _find_star(main: Main) -> Star:
	var crowd: CrowdManager = main.arena.crowd
	var ledger: WeaponLedger = main.guardian.weapons.ledger
	var best: Star = Star.new()
	for row: int in ledger.rows.size():
		var before: float = _weapons_before[row] if row < _weapons_before.size() else 0.0
		_challenge(best, ledger.rows[row].icon, TranslationServer.translate(ledger.rows[row].name_key), ledger.dealt(row, crowd) - before)
	if not crowd.no_allies:
		for t: int in crowd.unit_types.size():
			var unit: UnitData = crowd.unit_types[t]
			_challenge(best, unit.hud_icon, TranslationServer.translate(StringName("TRIBE_%s" % String(unit.id).to_upper())), crowd.damage_by_type[t] - _toys_before[t])
		for toy: PatchworkToy in main.patchworks.living:
			_challenge(best, toy.original.icon, TranslationServer.translate(toy.original.name_key), toy.dealt() - (_sewn_before.get(toy.original.id, 0.0) as float))
	return best if best.damage >= 1.0 else null


static func _challenge(best: Star, icon: Texture2D, name: String, damage: float) -> void:
	if damage > best.damage:
		best.icon = icon
		best.name = name
		best.damage = damage
