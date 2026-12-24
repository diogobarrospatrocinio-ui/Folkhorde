class_name DodgePilot
extends RefCounted
## Steering of the test robot that dodges (--autoplay-dodge): plays like someone who reads
## the marks on the ground. It walks out of a mark by the shortest way after a human reaction
## time, runs from hunters and from enemies that get past the horde, keeps clear of bosses,
## walls and rocks, and otherwise stays near the fight. It only uses what a player sees.

const DIRECTIONS: int = 16
const THINK_EVERY: int = 10
## A mark is only noticed after being on the ground this long (reaction time)...
const REACTION_SECONDS: float = 0.4
## ...and one in HazardSystem.SLIP_EVERY this much later: a person gets distracted.
const SLIP_SECONDS: float = 0.45
## The baby sock leaves a mark this long before the blow, not before: her dodge explodes.
const LATE_SECONDS: float = 0.2
const LATE_THINK_EVERY: int = 3
const MARGIN: float = 0.35
const LOOK_AHEAD: float = 2.2
const FEAR_RADIUS: float = 3.4
const WALL_ROOM: float = 4.0
const ESCAPE_STEP: float = 0.5
const ESCAPE_STEPS: int = 14
const MAX_NEAR: int = 96

var main: Main

## The baby sock: a way out that needs the tumble was chosen (the robot presses the button).
var wants_dash: bool = false
## Distance of the way out found last.
var _out_after: float = 0.0
var _tick: int = 0
var _dir: Vector2 = Vector2.ZERO
var _near: PackedInt32Array = PackedInt32Array()
var _near_at: PackedVector2Array = PackedVector2Array()
var _near_fear: PackedFloat32Array = PackedFloat32Array()
var _near_count: int = 0


func _init(game: Main) -> void:
	main = game
	_near_at.resize(MAX_NEAR)
	_near_fear.resize(MAX_NEAR)


## Direction to walk to (length 0..1). [param goal] is where the robot would like to be.
func steer(goal: Vector2) -> Vector2:
	_tick += 1
	var baby: bool = main.guardian.data.dodge_blast != null
	if _tick % (LATE_THINK_EVERY if baby else THINK_EVERY) != 0:
		return _dir
	wants_dash = false
	var g: Vector2 = _ground(main.guardian.global_position)
	_look_around()
	var left: float = _danger(g)
	if left < INF:
		var way: Vector2 = _way_out(g)
		var needed: float = _out_after / maxf(main.guardian.data.move_speed, 0.1)
		if baby and left > needed + LATE_SECONDS and _fear(g) < 1.5:
			# Not yet: the later, the better.
			_dir = way * 0.05
			return _dir
		_dir = way
		wants_dash = left < needed + 0.05
		return _dir
	var best: Vector2 = Vector2.ZERO
	var best_cost: float = _cost(g, g, goal, Vector2.ZERO)
	for k: int in DIRECTIONS:
		var d: Vector2 = Vector2.from_angle(TAU * float(k) / float(DIRECTIONS))
		var cost: float = _cost(g + d * LOOK_AHEAD, g + d * LOOK_AHEAD * 0.5, goal, d)
		if cost < best_cost:
			best_cost = cost
			best = d
	_dir = best
	return _dir


## The nearest safe place in any direction; among equals, the one with fewer enemies.
func _way_out(g: Vector2) -> Vector2:
	var best: Vector2 = _dir
	var best_cost: float = INF
	for k: int in DIRECTIONS:
		var d: Vector2 = Vector2.from_angle(TAU * float(k) / float(DIRECTIONS))
		for n: int in range(1, ESCAPE_STEPS + 1):
			var at: Vector2 = g + d * ESCAPE_STEP * float(n)
			if _blocked(at):
				break
			if _danger(at) < INF:
				continue
			var cost: float = float(n) + _fear(at) * 0.6 - 0.8 * d.dot(_dir)
			if cost < best_cost:
				best_cost = cost
				best = d
				_out_after = ESCAPE_STEP * float(n)
			break
	return best


func _cost(at: Vector2, half_way: Vector2, goal: Vector2, d: Vector2) -> float:
	if _blocked(at) or _blocked(half_way):
		return 1000.0
	var cost: float = 0.3 * at.distance_to(goal) - 0.35 * d.dot(_dir)
	if _danger(at) < 1.2 or _danger(half_way) < 0.8:
		cost += 60.0
	cost += _fear(at) * 1.6 + _fear(half_way)
	var limit: float = main.arena.half_size() - WALL_ROOM
	cost += maxf(absf(at.x) - limit, 0.0) * 1.5 + maxf(absf(at.y) - limit, 0.0) * 1.5
	return cost


## Seconds until a blow that covers the place (marks and boss attacks); INF = safe.
func _danger(at: Vector2) -> float:
	var p: Vector3 = Vector3(at.x, 0.0, at.y)
	var soonest: float = main.hazards.danger_at(p, MARGIN, REACTION_SECONDS, SLIP_SECONDS)
	var boss: Boss = main.boss
	if boss != null and is_instance_valid(boss) and boss.is_hostile():
		if boss.is_telegraph_visible() and at.distance_to(_ground(boss.attack_point)) < boss.telegraph_radius() + MARGIN:
			soonest = minf(soonest, 0.5)
		if boss.is_line_telegraph_visible():
			var from: Vector2 = _ground(boss.global_position)
			var line: Vector2 = (_ground(boss.attack_point) - from).normalized()
			if (at - from).dot(line) > 0.0 and absf((at - from).cross(line)) < 1.0 + MARGIN:
				soonest = minf(soonest, 0.5)
	return soonest


func _blocked(at: Vector2) -> bool:
	var limit: float = main.arena.half_size() - 0.8
	if absf(at.x) > limit or absf(at.y) > limit:
		return true
	for obstacle: ArenaObstacle in main.arena.data.obstacles:
		if obstacle != null and at.distance_to(obstacle.center) < obstacle.radius + 0.6:
			return true
	return false


## How uncomfortable a place is: enemies within reach, hunters above all, and the boss.
func _fear(at: Vector2) -> float:
	var total: float = 0.0
	for k: int in _near_count:
		var away: float = at.distance_to(_near_at[k])
		if away < FEAR_RADIUS:
			total += _near_fear[k] * (1.0 - away / FEAR_RADIUS)
	var boss: Boss = main.boss
	if boss != null and is_instance_valid(boss) and boss.is_hostile():
		for part: int in boss.parts.size():
			if boss is CucaBoss and part > 0:
				break
			var gap: float = at.distance_to(_ground(boss.parts[part])) - boss.part_radius[part]
			if boss.part_open[part] != 0 and gap < 3.0:
				total += 4.0 * (3.0 - gap)
	if main.ground_effects.hurts_guardian_at(Vector3(at.x, 0.0, at.y)):
		total += 8.0
	return total


func _look_around() -> void:
	var crowd: CrowdManager = main.arena.crowd
	if _near.size() != crowd.unit_capacity():
		_near.resize(crowd.unit_capacity())
	_near_count = 0
	for k: int in crowd.get_units_in_radius(main.guardian.global_position, FEAR_RADIUS + LOOK_AHEAD + 1.5, CrowdManager.TEAM_ENEMY, _near):
		var unit: int = _near[k]
		if not crowd.is_alive(unit) or _near_count >= MAX_NEAR:
			continue
		_near_at[_near_count] = _ground(crowd.get_unit_position(unit))
		_near_fear[_near_count] = 5.0 if crowd.is_hunter(unit) else (3.0 if crowd.is_elite(unit) else 1.0)
		_near_count += 1


func _ground(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)
