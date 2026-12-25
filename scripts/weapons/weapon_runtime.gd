class_name WeaponRuntime
extends RefCounted
## Runs one weapon of the Guardian (created by WeaponData.create_runtime). WeaponSystem
## calls tick every physics frame; every hit goes through CrowdManager queries. The stats of
## the run (damage, blows per second, reach, second strike) come from here, so every kind of
## weapon follows them.

## Seconds between a blow and its second strike (StatModifierData.Stat.WEAPON_REPEAT).
const REPEAT_SECONDS: float = 0.14

var data: WeaponData
var level: int = 1
var cooldown: float = 0.0
## Which copy of the same weapon this is (0 = the first one): the others start later and keep
## to another side, so that two copies do not look like one.
var copy: int = 0
## Piece of a toy sewn onto the weapon (the holey sock), or null.
var part: WeaponPartData
## Blows so far (tests).
var blows: int = 0

var _repeating: bool = false
var _after_repeat: float = 0.0


func _init(weapon_data: WeaponData) -> void:
	data = weapon_data


func set_level(value: int) -> void:
	level = clampi(value, 1, data.max_level)


## One physics frame. [param weapons] gives access to the Guardian, the crowd and the
## pooled effects.
func tick(_delta: float, _weapons: WeaponSystem) -> void:
	pass


## The weapon leaves the Guardian (sold, evolved): undo what it left on.
func stop(_weapons: WeaponSystem) -> void:
	pass


## A blow has just gone off: waits [param seconds] (faster with the speed of the run), or
## strikes again at once when the second strike comes up.
func rest(seconds: float, _weapons: WeaponSystem) -> void:
	blows += 1
	var wait: float = seconds / attack_speed()
	if _repeating:
		_repeating = false
		cooldown = _after_repeat
		return
	cooldown = wait
	var chance: float = minf(GameState.stats.value(StatModifierData.Stat.WEAPON_REPEAT), StatModifiers.LIMITS.max_repeat)
	if chance > 0.0 and wait > REPEAT_SECONDS * 2.0 and GameState.rng_combat.randf() < chance:
		_repeating = true
		_after_repeat = wait - REPEAT_SECONDS
		cooldown = REPEAT_SECONDS


## Damage of a blow: the table at this level with the bonuses of the Guardian and of the run.
func damage_of(table: PackedFloat32Array, weapons: WeaponSystem) -> float:
	return WeaponData.at_level(table, level) * weapons.damage_multiplier()


## How much farther this weapon reaches: the run and the piece sewn onto it.
func reach_factor() -> float:
	return reach_multiplier() * (1.0 + (part.reach_bonus if part != null else 0.0))


static func attack_speed() -> float:
	return minf(GameState.stats.multiplier(StatModifierData.Stat.WEAPON_SPEED), StatModifiers.LIMITS.max_weapon_speed)


static func reach_multiplier() -> float:
	return GameState.stats.multiplier(StatModifierData.Stat.WEAPON_RANGE)
