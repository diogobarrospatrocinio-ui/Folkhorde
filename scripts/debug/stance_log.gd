class_name StanceLog
extends RefCounted
## What the feet of the test robot do among the enemies: one [stance] line per wave tells how long
## it was mobbed and, then, whether it stood still, walked away, walked into them or had no way
## out. Only reads the game: a run with it and without it is the same.

## Mobbed: this many enemies this near.
const MOB: int = 3
const MOB_RADIUS: float = 2.0
## The enemies whose centre says what "away" is, and the ones that close a way out.
const CROWD_RADIUS: float = 5.0
const SIDES: int = 8
## Slower than this share of its speed = standing still.
const STILL: float = 0.25
const AWAY: float = 0.35

const EVERY: int = 4

enum Feet { STILL, AWAY, ALONG, INTO }

var _main: Main
var _found: PackedInt32Array = PackedInt32Array()
var _last: Vector3
var _wait: int = EVERY
var _seconds: float = 0.0
var _mobbed: float = 0.0
var _closed: float = 0.0
var _still: float = 0.0
var _free_sides: float = 0.0
var _speed: float = 0.0
var _feet_time: PackedFloat32Array = PackedFloat32Array([0.0, 0.0, 0.0, 0.0])
var _melee_hits: PackedInt32Array = PackedInt32Array([0, 0, 0, 0])
var _melee_closed: int = 0
var _now: Feet = Feet.STILL
var _now_closed: bool = false


func _init(game: Main) -> void:
	_main = game
	_found.resize(game.arena.crowd.unit_capacity())
	_last = game.guardian.global_position


func watch(tick: float) -> void:
	# A look every few ticks says the same and costs a fraction.
	_wait -= 1
	if _wait > 0:
		return
	_wait = EVERY
	var delta: float = tick * float(EVERY)
	var g: Vector3 = _main.guardian.global_position
	var step: Vector2 = Vector2(g.x - _last.x, g.z - _last.z) / delta
	_last = g
	var crowd: CrowdManager = _main.arena.crowd
	var near: int = 0
	var centre: Vector2 = Vector2.ZERO
	var sides: int = 0
	var count: int = crowd.get_units_in_radius(g, CROWD_RADIUS, CrowdManager.TEAM_ENEMY, _found)
	for k: int in count:
		var p: Vector3 = crowd.get_unit_position(_found[k])
		var to: Vector2 = Vector2(p.x - g.x, p.z - g.z)
		centre += to
		near += 1 if to.length() < MOB_RADIUS else 0
		sides |= 1 << (posmod(floori(to.angle() / TAU * float(SIDES)), SIDES))
	var free_sides: int = 0
	for side: int in SIDES:
		free_sides += 0 if sides & (1 << side) else 1
	var most: float = maxf(_main.guardian.data.move_speed, 0.1)
	_now_closed = free_sides == 0
	if step.length() < most * STILL:
		_now = Feet.STILL
	elif count == 0 or centre.length() < 0.01:
		_now = Feet.ALONG
	else:
		var way: float = step.normalized().dot(centre.normalized())
		_now = Feet.AWAY if way < -AWAY else (Feet.INTO if way > AWAY else Feet.ALONG)
	_seconds += delta
	_speed += step.length() * delta
	_still += delta if _now == Feet.STILL else 0.0
	if near >= MOB:
		_mobbed += delta
		_free_sides += float(free_sides) * delta
		_closed += delta if _now_closed else 0.0
		_feet_time[_now] += delta


## A blow of an enemy that touched it.
func hit(source: StringName) -> void:
	if source == &"melee":
		_melee_hits[_now] += 1
		_melee_closed += 1 if _now_closed else 0


func report() -> void:
	if _seconds <= 0.0:
		return
	print("[stance] wave=%d seconds=%.1f speed=%.2f still=%.1f mobbed=%.1f mob_still=%.1f mob_away=%.1f mob_along=%.1f mob_into=%.1f mob_closed=%.1f free_sides=%.2f hits_still=%d hits_away=%d hits_along=%d hits_into=%d hits_closed=%d" % [
		GameState.wave, _seconds, _speed / _seconds, _still, _mobbed, _feet_time[Feet.STILL], _feet_time[Feet.AWAY], _feet_time[Feet.ALONG], _feet_time[Feet.INTO],
		_closed, _free_sides / maxf(_mobbed, 0.001), _melee_hits[Feet.STILL], _melee_hits[Feet.AWAY], _melee_hits[Feet.ALONG], _melee_hits[Feet.INTO], _melee_closed])
	_seconds = 0.0
	_speed = 0.0
	_still = 0.0
	_mobbed = 0.0
	_closed = 0.0
	_free_sides = 0.0
	_feet_time.fill(0.0)
	_melee_hits.fill(0)
	_melee_closed = 0
