class_name DodgePilot
extends RefCounted
## Steering of the test robot that dodges (--autoplay-dodge): plays like a person who reads the
## marks on the ground. It walks out of a mark by the shortest way, runs from hunters and from
## enemies that get past the horde, keeps clear of bosses, walls and rocks, and otherwise stays
## near the fight. It backs off when an enemy gets too close, fetches the Retalhos where there is
## room, and chooses to fight inside the light (friends) or outside it (twice the Retalhos).
## It only uses what a player sees, and it is as slow and clumsy as one: every
## thing on the ground, enemy or attack of a boss is noticed 0.3 s late, one attack in five is
## not noticed at all, and the last-instant dodge of the baby sock is timed by hand.

const DIRECTIONS: int = 16
const THINK_EVERY: int = 10
## Reaction time: everything is seen this late.
const REACTION_SECONDS: float = 0.3
## Share of the attacks (marks and bosses) that it does not notice in time.
const MISS_CHANCE: float = 0.2
## The baby sock waits for the gold, like a player who learned it: she walks to the edge of the
## mark, sees the gold, and her hand moves this long after it (never exact: up to GOLD_ERROR
## early or late). When the way out is longer than what is left she does not wait.
const GOLD_SECONDS: float = 0.3
const GOLD_ERROR: float = 0.15
## Seconds of walk to the outside (MARGIN included) from where she waits: still well inside, or
## the ground under her would never turn golden.
const EDGE_SECONDS: float = 0.3
## Nobody waits for the gold with an enemy this near.
const WAIT_ROOM: float = 1.6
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
## Enemies stop this far from the sock.
const TOUCH: float = 0.8
## Never towards an enemy this near: what a step in its direction costs.
const TOO_CLOSE: float = 3.0
const TOO_CLOSE_COST: float = 2.6
## Retalhos: how far it goes for them, how many enemies it accepts around one, and in the last
## seconds of the wave (half of what is left is lost) how much more.
const SCRAP_SIGHT: float = 14.0
## With a crew it does not run away from its friends: they are slower.
const SCRAP_SIGHT_CREW: float = 9.0
const SCRAP_BRAVE: float = 1.5
## Enemies walk about this fast, and touch from this far.
const RIVAL_SPEED: float = 4.0
const RIVAL_ROOM: float = 1.4
const SCRAP_HURRY: float = 1.6
const LAST_SECONDS: float = 8.0
## A piece must be worth at least this much per metre of walk.
const SCRAP_LEAST: float = 0.12
## It goes on with the piece it chose unless another is this much better.
const SCRAP_LOYALTY: float = 1.4
## How strongly it walks to a goal: an errand, or just a place to be.
const PULL_ERRAND: float = 0.62
const PULL_PLACE: float = 0.3
## Inside the light: enemies at this share of its radius. Outside: this far beyond it.
const INSIDE_SHARE: float = 0.95
const OUTSIDE_EXTRA: float = 1.2
## Standing still with enemies in sight.
const REST_COST: float = 1.2
## The crew is full enough to look at the money.
const CREW_ENOUGH: float = 0.8
## With less life than this it keeps away and only takes what is safe.
const LIFE_LOW: float = 0.35
const LIFE_HALF: float = 0.6

var main: Main

## The baby sock: a way out that needs the tumble was chosen (the robot presses the button).
var wants_dash: bool = false
## Distance of the way out found last.
var _out_after: float = 0.0
var _tick: int = 0
var _dir: Vector2 = Vector2.ZERO
## Its own dice (the hand and the distractions): never the streams of the game.
var _dice: RandomNumberGenerator = RandomNumberGenerator.new()
var _hand: float = GOLD_SECONDS
## How long the ground under her has been golden.
var _golden: float = 0.0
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
## The piece it is walking to, or -1.
var _scrap: int = -1
var _pull: float = PULL_PLACE
## Seconds in each way of fighting, and pieces it went for (run log).
var seconds_inside: float = 0.0
var seconds_outside: float = 0.0
var errands: int = 0
## What it was doing (the [hit] lines of the robot say it).
var doing: StringName = &"place"


## The enemies around, as they were in one look.
class Look:
	extends RefCounted
	var at: PackedVector2Array = PackedVector2Array()
	var fear: PackedFloat32Array = PackedFloat32Array()
	var speed: PackedFloat32Array = PackedFloat32Array()
	var count: int = 0
	## Run time of the look (seconds).
	var time: float = 0.0


func _init(game: Main) -> void:
	main = game
	_dice.seed = GameState.run_seed * 15485863 + 7
	var every: int = LATE_THINK_EVERY if game.guardian.data.dodge_blast != null else THINK_EVERY
	for k: int in ceili(REACTION_SECONDS * float(Engine.physics_ticks_per_second) / float(every)) + 1:
		var look: Look = Look.new()
		look.at.resize(MAX_NEAR)
		look.fear.resize(MAX_NEAR)
		look.speed.resize(MAX_NEAR)
		_looks.append(look)
	_near_at.resize(MAX_NEAR)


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
	_golden = _golden + float(LATE_THINK_EVERY) / float(Engine.physics_ticks_per_second) if baby and main.hazards.open_for() < INF else 0.0
	if left < INF:
		if _was_safe:
			_hand = GOLD_SECONDS + _dice.randf_range(-GOLD_ERROR, GOLD_ERROR)
		_was_safe = false
		var way: Vector2 = _way_out(g)
		var needed: float = _out_after / maxf(main.guardian.data.move_speed, 0.1)
		if baby and needed <= EDGE_SECONDS and _golden < _hand and _fear(g) < 1.5 and nearest_seen() > WAIT_ROOM:
			# At the edge already: not before the gold.
			_dir = Vector2.ZERO
			doing = &"mark"
			return _dir
		_dir = way
		wants_dash = left < needed + 0.05
		doing = &"mark"
		return _dir
	_was_safe = true
	goal = _choose_goal(g, goal, float(LATE_THINK_EVERY if baby else THINK_EVERY) / float(Engine.physics_ticks_per_second))
	var best: Vector2 = Vector2.ZERO
	# Whoever stands still among enemies is an easy target for darts and paper planes.
	var best_cost: float = _cost(g, g, goal, Vector2.ZERO) + (REST_COST if _near_count > 0 else 0.0)
	for k: int in DIRECTIONS:
		var d: Vector2 = Vector2.from_angle(TAU * float(k) / float(DIRECTIONS))
		var cost: float = _cost(g + d * LOOK_AHEAD, g + d * LOOK_AHEAD * 0.5, goal, d)
		if cost < best_cost:
			best_cost = cost
			best = d
	_dir = best
	return _dir


## Where it wants to be: the best piece of cloth it can reach in peace, or the place that suits
## the way it wants to fight now.
func _choose_goal(g: Vector2, goal: Vector2, passed: float) -> Vector2:
	var boss: bool = main.boss != null and is_instance_valid(main.boss) and main.boss.is_hostile()
	var inside: bool = fights_inside()
	if inside:
		seconds_inside += passed
	else:
		seconds_outside += passed
	_pull = PULL_ERRAND
	# Nothing is sold after the last fight.
	if not (boss and main.boss is CucaBoss):
		var piece: int = _best_scrap(g)
		if piece >= 0:
			if piece != _scrap:
				errands += 1
			_scrap = piece
			doing = &"errand"
			return _ground(main.luz_pickups.place_of(piece))
	_scrap = -1
	_pull = PULL_PLACE
	doing = &"inside" if inside else &"outside"
	if boss:
		return _open_side(g, goal) if _caution > ALONE_CAUTION else goal
	if _caution > ALONE_CAUTION:
		return _ring(g, _open_side(g, goal), inside)
	# With the crew around it stays where the crew fights, and backs off to keep the enemies out of
	# the light when it wants their cloth.
	return goal if inside else _step_back(g, goal)


## Away from the nearest enemies until they are out of the light.
func _step_back(g: Vector2, goal: Vector2) -> Vector2:
	var push: Vector2 = Vector2.ZERO
	var wanted: float = main.guardian.aura_radius() + OUTSIDE_EXTRA
	for n: int in _near_count:
		var from: Vector2 = g - _near_at[n]
		var away: float = from.length()
		if away < wanted and away > 0.01:
			push += from / away * (1.0 - away / wanted)
	return goal + push.limit_length(1.0) * wanted


## Friends first: with room in the crew (or in the bonus of the holey sock) the enemies should
## fall inside the light; with a full crew they are worth more outside it.
func fights_inside() -> bool:
	if main.guardian.hp < main.guardian.max_hp() * LIFE_LOW:
		return false
	var crowd: CrowdManager = main.arena.crowd
	if crowd.no_allies:
		return main.freed.bonus() < main.freed.most() * 0.99
	return float(crowd.ally_count) < float(crowd.ally_cap) * CREW_ENOUGH


## The nearest enemies at the distance that suits the way of fighting, towards the open side.
func _ring(g: Vector2, open: Vector2, inside: bool) -> Vector2:
	var nearest: Vector2 = Vector2.INF
	for n: int in _near_count:
		if g.distance_squared_to(_near_at[n]) < g.distance_squared_to(nearest):
			nearest = _near_at[n]
	if not nearest.is_finite():
		return open
	var light: float = main.guardian.aura_radius()
	var wanted: float = light * INSIDE_SHARE if inside else light + OUTSIDE_EXTRA
	var away: float = g.distance_to(nearest)
	if away < wanted:
		return open
	return g + (nearest - g).normalized() * (away - wanted)


## The piece worth the walk, or -1: its value against the way there and who stands around it.
func _best_scrap(g: Vector2) -> int:
	var scraps: LuzPickups = main.luz_pickups
	var hurry: bool = main.waves.time_left_in_wave() < LAST_SECONDS
	# Alone, nobody may be there first; with friends around, a few enemies are their business.
	var brave: float = SCRAP_BRAVE * (1.0 - (_caution - 1.0) / (ALONE_FEAR - 1.0)) * (SCRAP_HURRY if hurry else 1.0)
	var magnet: float = scraps.magnet_radius()
	var speed: float = maxf(main.guardian.data.move_speed, 0.1)
	if main.guardian.hp < main.guardian.max_hp() * LIFE_LOW:
		brave = 0.0
	elif main.guardian.hp < main.guardian.max_hp() * LIFE_HALF:
		brave *= 0.4
	var sight: float = SCRAP_SIGHT if _caution > ALONE_CAUTION or main.arena.crowd.enemy_count < 10 else SCRAP_SIGHT_CREW
	var best: int = -1
	var most: float = SCRAP_LEAST
	for k: int in scraps.slot_count():
		if not scraps.is_waiting(k) or scraps.carrier_of(k) >= 0:
			continue
		var at: Vector2 = _ground(scraps.place_of(k))
		var way: float = g.distance_to(at)
		if way > sight or _blocked(at):
			continue
		var worth: float = float(scraps.value_of(k)) / (way + 2.0) * (SCRAP_LOYALTY if k == _scrap else 1.0)
		if worth <= most:
			continue
		if _rivals(at, maxf(way - magnet, 0.0) / speed, brave) or _danger(at) < 1.0:
			continue
		most = worth
		best = k
	return best


## Distance of the nearest enemy in the look it answers to.
func nearest_seen() -> float:
	var g: Vector2 = _ground(main.guardian.global_position)
	var best: float = INF
	for n: int in _near_count:
		best = minf(best, g.distance_to(_near_at[n]))
	return best


## Would more enemies than [param allowed] (hunters and elites count for more) stand around the
## piece by the time it gets there, [param seconds] from now?
func _rivals(at: Vector2, seconds: float, allowed: float) -> bool:
	var reach: float = RIVAL_ROOM + RIVAL_SPEED * (seconds + REACTION_SECONDS)
	var total: float = 0.0
	for n: int in _near_count:
		if at.distance_to(_near_at[n]) < reach:
			total += _near_fear[n]
			if total > allowed:
				return true
	return false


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
			var cost: float = float(n) + (_fear(at) * 0.6 + _towards_enemies(g, d) * 0.5) * _caution - 0.8 * d.dot(_dir)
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
	var cost: float = _pull * at.distance_to(goal) - 0.35 * d.dot(_dir)
	if _danger(at) < 1.2 or _danger(half_way) < 0.8:
		cost += 60.0
	cost += (_fear(at) * 1.6 + _fear(half_way) + _towards_enemies(at - d * LOOK_AHEAD, d) * TOO_CLOSE_COST) * _caution
	var limit: float = main.arena.half_size() - WALL_ROOM
	cost += maxf(absf(at.x) - limit, 0.0) * 1.5 + maxf(absf(at.y) - limit, 0.0) * 1.5
	return cost


## How much a step from [param g] in the direction [param d] walks into enemies that are already
## too close.
func _towards_enemies(g: Vector2, d: Vector2) -> float:
	var total: float = 0.0
	if d == Vector2.ZERO:
		return total
	for k: int in _near_count:
		var to: Vector2 = _near_at[k] - g
		var away: float = to.length()
		if away < TOO_CLOSE and away > 0.01:
			total += maxf(d.dot(to / away), 0.0) * (1.0 - away / TOO_CLOSE) * _near_fear[k]
	return total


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
	now.time = GameState.run_time
	for k: int in crowd.get_units_in_radius(main.guardian.global_position, SIGHT, CrowdManager.TEAM_ENEMY, _found):
		var unit: int = _found[k]
		if not crowd.is_alive(unit) or now.count >= MAX_NEAR:
			continue
		now.at[now.count] = _ground(crowd.get_unit_position(unit))
		now.fear[now.count] = 5.0 if crowd.is_hunter(unit) else (3.0 if crowd.is_elite(unit) else 1.0)
		now.speed[now.count] = crowd.unit_types[crowd.get_type_index(unit)].move_speed
		now.count += 1
	_look = (_look + 1) % _looks.size()
	# The oldest look of the ring is the one it answers to.
	var seen: Look = _looks[_look]
	_near_fear = seen.fear
	_near_count = seen.count
	# Whoever was seen walking is followed with the eyes: since then it came closer at its usual
	# pace. What is new (a leap, a mark, someone who just arrived) is still noticed late.
	var g: Vector2 = _ground(main.guardian.global_position)
	var age: float = clampf(now.time - seen.time, 0.0, 1.0)
	for n: int in seen.count:
		var to: Vector2 = g - seen.at[n]
		var away: float = to.length()
		_near_at[n] = seen.at[n] + to * (minf(seen.speed[n] * age, maxf(away - TOUCH, 0.0)) / maxf(away, 0.01))


func _ground(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)
