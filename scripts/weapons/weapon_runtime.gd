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
## Row of WeaponLedger that adds up its damage.
var ledger: int = -1

# --- What is seen of it (WeaponRing) ---
## Who it hits now, or would hit.
var aim: Vector3 = Vector3.ZERO
var has_aim: bool = false
## Seconds since it last went off.
var since_blow: float = 1000.0
## It left its place around the sock: it is at place, pointing to heading.
var away: bool = false
## On its way home.
var returning: bool = false
var place: Vector3 = Vector3.ZERO
var heading: Vector2 = Vector2(0.0, -1.0)
## How far the blow of now reaches.
var reach_now: float = 1.0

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
func stop(weapons: WeaponSystem) -> void:
	away = false
	weapons.shots.clear(self)


## In the middle of an attack that lasts.
func busy() -> bool:
	return away


## An evolved weapon has one level: it looks like the last one.
func shown_level() -> int:
	return 4 if data.max_level == 1 else level


## It goes off now, at [param at].
func goes_off(at: Vector3) -> void:
	since_blow = 0.0
	aim = at
	has_aim = true


## One of its shots went from [param from] to [param to] in this tick (straight shots only: the
## others only count when they arrive). True = the shot ends here.
func shot_moved(_row: int, _from: Vector3, _to: Vector3, _weapons: WeaponSystem) -> bool:
	return false


## One of its shots has just ended: WeaponShots.end_at, end_target, end_power...
func shot_arrived(_weapons: WeaponSystem) -> void:
	pass


## The way home of a weapon that left its place, at [param speed]. True when it is there.
func fly_home(speed: float, delta: float, weapons: WeaponSystem) -> bool:
	returning = true
	var home: Vector3 = weapons.hold_point(self)
	var d: Vector3 = home - place
	var pace: float = speed * delta
	if d.length() <= pace:
		away = false
		returning = false
		place = home
		return true
	d = d.normalized()
	place += d * pace
	heading = Vector2(d.x, d.z)
	return false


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


## Damage of a blow: the table at this level with the bonuses of the Guardian, of the run and of
## the attribute of its family.
func damage_of(table: PackedFloat32Array, weapons: WeaponSystem) -> float:
	return WeaponData.at_level(table, level) * weapons.damage_multiplier() * WeaponFamilies.growth_of(data)


## How much farther this weapon reaches: the run and the piece sewn onto it.
func reach_factor() -> float:
	return reach_multiplier() * (1.0 + (part.reach_bonus if part != null else 0.0))


static func attack_speed() -> float:
	return minf(GameState.stats.multiplier(StatModifierData.Stat.WEAPON_SPEED), StatModifiers.LIMITS.max_weapon_speed)


static func reach_multiplier() -> float:
	return GameState.stats.multiplier(StatModifierData.Stat.WEAPON_RANGE)
