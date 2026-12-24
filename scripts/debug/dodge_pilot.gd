class_name DodgePilot
extends RefCounted
## Steering of the test robot that dodges (--autoplay-dodge): plays like a person who reads the
## marks on the ground. It walks out of a mark by the shortest way, runs from hunters and from
## enemies that get past the horde, keeps clear of bosses, walls and rocks, and otherwise stays
## near the fight. It only uses what a player sees, and it is as slow and clumsy as one: every
## thing on the ground, enemy or attack of a boss is noticed 0.3 s late, one attack in five is
## not noticed at all, and the last-instant dodge of the baby sock is timed by hand.

const DIRECTIONS: int = 16
const THINK_EVERY: int = 10
## Reaction time: everything is seen this late.
const REACTION_SECONDS: float = 0.3
## Share of the attacks (marks and bosses) that it does not notice in time.
const MISS_CHANCE: float = 0.2
## The baby sock leaves a mark this long before the blow, not before: her dodge explodes. The
## hand is never exact: each time it is early or late by up to LATE_ERROR.
const LATE_SECONDS: float = 0.2
const LATE_ERROR: float = 0.2
const LATE_THINK_EVERY: int = 3
const MARGIN: float = 0.35
const LOOK_AHEAD: float = 2.2
const FEAR_RADIUS: float = 3.4
## Nobody stands next to a mob without friends around: with no allies the enemies weigh this
## much more, and with FRIENDS of them as usual.
const ALONE_FEAR: float = 3.0
const FRIENDS: float = 25.0
const ALONE_CAUTION: float = 1.8
const WALL_ROOM: float = 4.0
## Alone, it walks to the emptiest side of what the screen shows, this far away.
const SIGHT: float = 13.0
const OPEN_STEP: float = 7.0
const OPEN_RADIUS: float = 5.0
const ESCAPE_STEP: float = 0.5
const ESCAPE_STEPS: int = 14
const MAX_NEAR: int = 160

var main: Main

## The baby sock: a way out that needs the tumble was chosen (the robot presses the button).
var wants_dash: bool = false
## Distance of the way out found last.
var _out_after: float = 0.0
var _tick: int = 0
var _dir: Vector2 = Vector2.ZERO
## Its own dice (the hand and the distractions): never the streams of the game.
var _dice: RandomNumberGenerator = RandomNumberGenerator.new()
var _late: float = LATE_SECONDS
var _was_safe: bool = true
## Since when the attack of the boss is in sight, and whether it was noticed.
var _boss_seen: float = 0.0
var _boss_missed: bool = false
var _found: PackedInt32Array = PackedInt32Array()
## What it saw in the last looks (a ring): it answers to the look of REACTION_SECONDS ago.
var _looks: Array[Look] = []
var _look: int = 0
var _near_at: PackedVector2Array
var _near_fear: PackedFloat32Array
var _near_count: int = 0
var _caution: float = 1.0


## The enemies around, as they were in one look.
class Look:
	extends RefCounted
	var at: PackedVector2Array = PackedVector2Array()
	var fear: PackedFloat32Array = PackedFloat32Array()
	var count: int = 0


func _init(game: Main) -> void:
	main = game
	_dice.seed = GameState.run_seed * 15485863 + 7
	var every: int = LATE_THINK_EVERY if game.guardian.data.dodge_blast != null else THINK_EVERY
	for k: int in ceili(REACTION_SECONDS * float(Engine.physics_ticks_per_second) / float(every)) + 1:
		var look: Look = Look.new()
		look.at.resize(MAX_NEAR)
		look.fear.resize(MAX_NEAR)
		_looks.append(look)


## Direction to walk to (length 0..1). [param goal] is where the robot would like to be.
func steer(goal: Vector2) -> Vector2:
	_tick += 1
	var baby: bool = main.guardian.data.dodge_blast != null
	if _tick % (LATE_THINK_EVERY if baby else THINK_EVERY) != 0:
		return _dir
	wants_dash = false
	var g: Vector2 = _ground(main.guardian.global_position)
	_look_around()
	_watch_boss(float(LATE_THINK_EVERY if baby else THINK_EVERY) / float(Engine.physics_ticks_per_second))
	var left: float = _danger(g)
	if left < INF:
		if _was_safe:
			_late = LATE_SECONDS + _dice.randf_range(-LATE_ERROR, LATE_ERROR)
		_was_safe = false
		var way: Vector2 = _way_out(g)
		var needed: float = _out_after / maxf(main.guardian.data.move_speed, 0.1)
		if baby and left > needed + _late and _fear(g) < 1.5:
			# Not yet: the later, the better.
			_dir = way * 0.05
			return _dir
		_dir = way
		wants_dash = left < needed + 0.05
		return _dir
	_was_safe = true
	if _caution > ALONE_CAUTION:
		goal = _open_side(g, goal)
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


## No mark that it noticed is under its feet.
func feels_safe() -> bool:
	return _was_safe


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


## Where someone alone runs to: the side with the fewest enemies, on the way and there.
func _open_side(g: Vector2, goal: Vector2) -> Vector2:
	var best: Vector2 = goal
	var least: float = INF
	var limit: float = main.arena.half_size() - WALL_ROOM
	for k: int in DIRECTIONS:
		var d: Vector2 = Vector2.from_angle(TAU * float(k) / float(DIRECTIONS))
		var there: Vector2 = g + d * OPEN_STEP
		if absf(there.x) > limit or absf(there.y) > limit:
			continue
		var middle: Vector2 = g + d * OPEN_STEP * 0.5
		var crowded: float = 0.02 * there.distance_to(goal) - 0.6 * d.dot(_dir)
		for n: int in _near_count:
			var away: float = minf(_near_at[n].distance_to(there), _near_at[n].distance_to(middle) + OPEN_RADIUS * 0.3)
			if away < OPEN_RADIUS:
				crowded += _near_fear[n] * (1.0 - away / OPEN_RADIUS)
		if crowded < least:
			least = crowded
			best = there
	return best


func _cost(at: Vector2, half_way: Vector2, goal: Vector2, d: Vector2) -> float:
	if _blocked(at) or _blocked(half_way):
		return 1000.0
	var cost: float = 0.3 * at.distance_to(goal) - 0.35 * d.dot(_dir)
	if _danger(at) < 1.2 or _danger(half_way) < 0.8:
		cost += 60.0
	cost += (_fear(at) * 1.6 + _fear(half_way)) * _caution
	var limit: float = main.arena.half_size() - WALL_ROOM
	cost += maxf(absf(at.x) - limit, 0.0) * 1.5 + maxf(absf(at.y) - limit, 0.0) * 1.5
	return cost


## Seconds until a blow that covers the place (marks and boss attacks); INF = safe.
func _danger(at: Vector2) -> float:
	var p: Vector3 = Vector3(at.x, 0.0, at.y)
	var soonest: float = main.hazards.danger_at(p, MARGIN, REACTION_SECONDS, MISS_CHANCE)
	var boss: Boss = main.boss
	if boss != null and is_instance_valid(boss) and boss.is_hostile() and _boss_seen >= REACTION_SECONDS and not _boss_missed:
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


## The attack of the boss is noticed after the reaction time, or not at all.
func _watch_boss(passed: float) -> void:
	var boss: Boss = main.boss
	if boss == null or not is_instance_valid(boss) or not (boss.is_telegraph_visible() or boss.is_line_telegraph_visible()):
		_boss_seen = 0.0
		return
	if _boss_seen <= 0.0:
		_boss_missed = _dice.randf() < MISS_CHANCE
	_boss_seen += passed


func _look_around() -> void:
	var crowd: CrowdManager = main.arena.crowd
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
	_caution = lerpf(ALONE_FEAR, 1.0, clampf(float(crowd.ally_count) / FRIENDS, 0.0, 1.0))
	var now: Look = _looks[_look]
	now.count = 0
	for k: int in crowd.get_units_in_radius(main.guardian.global_position, SIGHT, CrowdManager.TEAM_ENEMY, _found):
		var unit: int = _found[k]
		if not crowd.is_alive(unit) or now.count >= MAX_NEAR:
			continue
		now.at[now.count] = _ground(crowd.get_unit_position(unit))
		now.fear[now.count] = 5.0 if crowd.is_hunter(unit) else (3.0 if crowd.is_elite(unit) else 1.0)
		now.count += 1
	_look = (_look + 1) % _looks.size()
	# The oldest look of the ring is the one it answers to.
	_near_at = _looks[_look].at
	_near_fear = _looks[_look].fear
	_near_count = _looks[_look].count


func _ground(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)
