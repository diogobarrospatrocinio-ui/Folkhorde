class_name WeaponShots
extends RefCounted
## Everything the weapons have thrown and is still on its way, in fixed arrays (CLAUDE.md, section
## 6). Three ways of flying: after an enemy (buttons, pins), to a place in an arc (the bubble of
## slime) and straight (needle, marbles). The weapon that threw it says what happens on the way
## (WeaponRuntime.shot_moved) and at the end (shot_arrived). WeaponProps draws them.

enum Way { AFTER, TO_PLACE, STRAIGHT }

const MOST: int = 96
const NOBODY: int = -1
const BOSS: int = -2
## The target fell on the way: the shot goes on to somebody this close to the place.
const NEXT_REACH: float = 2.5
## An enemy that is suddenly this far from where it was is another one in the same row.
const SAME_REACH: float = 2.0
const ARRIVED: float = 0.35

var count: int = 0
## Shots thrown, and those left out because every row was taken (tests).
var thrown_total: int = 0
var dropped_total: int = 0

var by: Array[WeaponRuntime] = []
var way: PackedByteArray = PackedByteArray()
var shape: PackedByteArray = PackedByteArray()
var at: PackedVector3Array = PackedVector3Array()
## Direction on the ground (unit).
var heading: PackedVector3Array = PackedVector3Array()
var from: PackedVector3Array = PackedVector3Array()
var goal: PackedVector3Array = PackedVector3Array()
var target: PackedInt32Array = PackedInt32Array()
var speed: PackedFloat32Array = PackedFloat32Array()
var gone: PackedFloat32Array = PackedFloat32Array()
var length: PackedFloat32Array = PackedFloat32Array()
var arc: PackedFloat32Array = PackedFloat32Array()
var power: PackedFloat32Array = PackedFloat32Array()
var size: PackedFloat32Array = PackedFloat32Array()
var color: PackedColorArray = PackedColorArray()
## Free for the weapon: bounces left or made.
var left: PackedInt32Array = PackedInt32Array()
## A number of its own, for whoever has to remember who it hit.
var serial: PackedInt32Array = PackedInt32Array()
## Free for the weapon too: which chain of jumps it belongs to.
var chain: PackedInt32Array = PackedInt32Array()

## The shot that has just ended (the rows move, so shot_arrived reads it here).
var end_at: Vector3 = Vector3.ZERO
var end_heading: Vector3 = Vector3.FORWARD
var end_target: int = NOBODY
var end_power: float = 0.0
var end_left: int = 0
var end_color: Color = Color.WHITE
var end_serial: int = 0
var end_chain: int = -1


func _init() -> void:
	by.resize(MOST)
	way.resize(MOST)
	shape.resize(MOST)
	left.resize(MOST)
	serial.resize(MOST)
	chain.resize(MOST)
	target.resize(MOST)
	color.resize(MOST)
	at.resize(MOST)
	heading.resize(MOST)
	from.resize(MOST)
	goal.resize(MOST)
	speed.resize(MOST)
	gone.resize(MOST)
	length.resize(MOST)
	arc.resize(MOST)
	power.resize(MOST)
	size.resize(MOST)


## After an enemy (its index, or BOSS). Returns its row, or -1.
func throw_after(runtime: WeaponRuntime, start: Vector3, index: int, place: Vector3, damage: float) -> int:
	var k: int = _row(runtime, start, place, damage)
	if k >= 0:
		way[k] = Way.AFTER
		target[k] = index
	return k


## To a place on the ground, [param height] metres up in the middle of the way.
func throw_to(runtime: WeaponRuntime, start: Vector3, place: Vector3, damage: float, height: float) -> int:
	var k: int = _row(runtime, start, place, damage)
	if k >= 0:
		way[k] = Way.TO_PLACE
		arc[k] = height
	return k


func throw_straight(runtime: WeaponRuntime, start: Vector3, direction: Vector3, reach: float, damage: float) -> int:
	var k: int = _row(runtime, start, start + direction.normalized() * reach, damage)
	if k >= 0:
		way[k] = Way.STRAIGHT
	return k


func _row(runtime: WeaponRuntime, start: Vector3, place: Vector3, damage: float) -> int:
	if count >= MOST:
		dropped_total += 1
		return -1
	thrown_total += 1
	var k: int = count
	count += 1
	var look: WeaponLookData = runtime.data.look
	var d: Vector3 = Vector3(place.x - start.x, 0.0, place.z - start.z)
	by[k] = runtime
	shape[k] = look.shot if look != null else 0
	at[k] = Vector3(start.x, 0.0, start.z)
	from[k] = at[k]
	goal[k] = Vector3(place.x, 0.0, place.z)
	length[k] = maxf(d.length(), 0.01)
	heading[k] = d / length[k] if length[k] > 0.02 else Vector3.FORWARD
	target[k] = NOBODY
	speed[k] = look.shot_speed if look != null else 28.0
	gone[k] = 0.0
	arc[k] = 0.0
	power[k] = damage
	size[k] = look.shot_size if look != null else 1.0
	color[k] = look.shot_colors[thrown_total % look.shot_colors.size()] if look != null and not look.shot_colors.is_empty() else Color.WHITE
	left[k] = 0
	serial[k] = thrown_total
	chain[k] = -1
	return k


func step(delta: float, weapons: WeaponSystem) -> void:
	var k: int = count - 1
	while k >= 0:
		var runtime: WeaponRuntime = by[k]
		weapons.hold(runtime)
		var before: Vector3 = at[k]
		var pace: float = speed[k] * delta
		var over: bool = false
		if way[k] == Way.AFTER:
			_follow(k, weapons)
			var d: Vector3 = goal[k] - before
			var far: float = d.length()
			over = far <= pace + ARRIVED
			if far > 0.001:
				heading[k] = d / far
			at[k] = goal[k] if over else before + heading[k] * pace
		else:
			gone[k] += pace
			at[k] = before + heading[k] * pace
			if way[k] == Way.STRAIGHT:
				over = runtime.shot_moved(k, before, at[k], weapons)
			over = over or gone[k] >= length[k]
		if over:
			_end(k)
			runtime.shot_arrived(weapons)
		k -= 1


## The enemy moves, falls or changes sides while the shot is on its way.
func _follow(k: int, weapons: WeaponSystem) -> void:
	var crowd: CrowdManager = weapons.crowd
	if target[k] == BOSS:
		var boss: Boss = crowd.boss
		if boss != null and boss.is_hostile():
			var part: Vector3 = boss.parts[boss.nearest_part(at[k])]
			goal[k] = Vector3(part.x, 0.0, part.z)
			return
		target[k] = NOBODY
	var j: int = target[k]
	if j >= 0 and crowd.is_alive(j) and crowd.get_team(j) == CrowdManager.TEAM_ENEMY:
		var p: Vector3 = crowd.get_unit_position(j)
		if Vector2(p.x - goal[k].x, p.z - goal[k].z).length() < SAME_REACH:
			goal[k] = Vector3(p.x, 0.0, p.z)
			return
	target[k] = crowd.get_nearest(goal[k], CrowdManager.TEAM_ENEMY, NEXT_REACH)
	if target[k] >= 0:
		var p: Vector3 = crowd.get_unit_position(target[k])
		goal[k] = Vector3(p.x, 0.0, p.z)


func _end(k: int) -> void:
	end_at = at[k]
	end_heading = heading[k]
	end_target = target[k]
	end_power = power[k]
	end_left = left[k]
	end_color = color[k]
	end_serial = serial[k]
	end_chain = chain[k]
	_remove(k)


func _remove(k: int) -> void:
	count -= 1
	var last: int = count
	by[k] = by[last]
	by[last] = null
	if k == last:
		return
	way[k] = way[last]
	shape[k] = shape[last]
	at[k] = at[last]
	heading[k] = heading[last]
	from[k] = from[last]
	goal[k] = goal[last]
	target[k] = target[last]
	speed[k] = speed[last]
	gone[k] = gone[last]
	length[k] = length[last]
	arc[k] = arc[last]
	power[k] = power[last]
	size[k] = size[last]
	color[k] = color[last]
	left[k] = left[last]
	serial[k] = serial[last]
	chain[k] = chain[last]


## Everything a weapon threw disappears with it (null = everything).
func clear(runtime: WeaponRuntime = null) -> void:
	for k: int in range(count - 1, -1, -1):
		if runtime == null or by[k] == runtime:
			_remove(k)


## Shots of a weapon on their way.
func count_of(runtime: WeaponRuntime) -> int:
	var out: int = 0
	for k: int in count:
		out += 1 if by[k] == runtime else 0
	return out


func height_of(k: int) -> float:
	var u: float = clampf(gone[k] / length[k], 0.0, 1.0)
	return arc[k] * 4.0 * u * (1.0 - u)
