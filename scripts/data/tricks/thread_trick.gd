class_name ThreadTrick
extends TrickData
## Linha Solta: a loose thread stays wherever the sock walks. When she crosses it, it closes and
## cuts everything inside: common toys lose their purple threads, elites and bosses are hurt.

## The thread closes when she comes this close to it.
@export_range(0.2, 3.0, 0.1, "suffix:m") var close_distance: float = 0.9
## Smallest circle: this much thread behind her.
@export_range(1.0, 20.0, 0.5, "suffix:m") var shortest: float = 6.0
## Part of the life an elite inside loses.
@export_range(0.0, 1.0, 0.01) var elite_share: float = 0.35
## Damage to a boss inside.
@export_range(0.0, 1000.0, 5.0) var boss_damage: float = 90.0

@export_group("Upgrades")
## Whoever touches the thread is stunned.
@export_range(0.0, 10.0, 0.1, "suffix:s") var touch_stun: float = 0.0
## At the end of the time the two ends join by themselves.
@export var closes_itself: bool = false
## Enemies this near outside are pulled in before the cut.
@export_range(0.0, 10.0, 0.1, "suffix:m") var gather: float = 0.0
## Part of the recharge given back when it cuts at least refund_at.
@export_range(0.0, 1.0, 0.05) var refund: float = 0.0
@export_range(0, 60, 1) var refund_at: int = 0

const STEP: float = 0.35
const THICKNESS: float = 0.28
const YARN: float = 0.45
## Whoever touches the thread when it closes is cut too.
const EDGE: float = 0.6

var _path: PackedVector2Array = PackedVector2Array()
var _length: float = 0.0
## The pieces drawn on the floor (rows and serials of Strikes).
var _yarn: PackedInt32Array = PackedInt32Array()
var _yarn_serial: PackedInt32Array = PackedInt32Array()
var _touch: float = 0.0


func begin(runner: GuardianAbility) -> void:
	_path = PackedVector2Array([_flat(runner.place())])
	_length = 0.0
	_touch = 0.0


func step(runner: GuardianAbility, delta: float) -> void:
	var here: Vector2 = _flat(runner.place())
	var last: Vector2 = _path[_path.size() - 1]
	if here.distance_to(last) >= STEP:
		_length += here.distance_to(last)
		_path.append(here)
		if runner.strikes() != null:
			_yarn.append(runner.strikes().thread(_up(last), _up(here), color, YARN, maxf(runner.active_left, 0.2)))
			_yarn_serial.append(runner.strikes().drawn_total)
		var from: int = closing_point(_path, close_distance, shortest)
		if from >= 0:
			_cut(runner, _path.slice(from))
			runner.end()
			return
	_touch -= delta
	if touch_stun > 0.0 and _touch <= 0.0:
		_touch = 0.2
		for k: int in range(0, _path.size(), 2):
			for j: int in runner.fresh_enemies(_up(_path[k]), 0.8):
				runner.crowd.apply_status(j, CrowdManager.Status.STUN, touch_stun)


func finish(runner: GuardianAbility) -> void:
	_wind_up(runner)
	if closes_itself and _path.size() >= 3 and _length >= shortest * 0.5:
		_cut(runner, _path)
	_path.clear()


func cancel(runner: GuardianAbility) -> void:
	_wind_up(runner)
	_path.clear()


## What is left of the thread leaves the floor.
func _wind_up(runner: GuardianAbility) -> void:
	for k: int in _yarn.size():
		if runner.strikes() != null and runner.strikes().still_there(_yarn_serial[k]):
			runner.strikes().erase(_yarn[k])
	_yarn.clear()
	_yarn_serial.clear()


## Where the last point of the thread meets it again: the index of the oldest point close enough,
## with at least [param least] metres of thread between them, or -1.
static func closing_point(path: PackedVector2Array, near: float, least: float) -> int:
	var here: Vector2 = path[path.size() - 1]
	var between: float = 0.0
	var found: int = -1
	for k: int in range(path.size() - 1, 0, -1):
		between += path[k].distance_to(path[k - 1])
		if between >= least and path[k - 1].distance_to(here) <= near:
			found = k - 1
	return found


func _cut(runner: GuardianAbility, loop: PackedVector2Array) -> void:
	_path.clear()
	var crowd: CrowdManager = runner.crowd
	var middle: Vector2 = Vector2.ZERO
	for p: Vector2 in loop:
		middle += p / float(loop.size())
	var reach: float = 0.0
	for p: Vector2 in loop:
		reach = maxf(reach, p.distance_to(middle))
	for k: int in loop.size():
		if runner.strikes() != null:
			runner.strikes().streak(_up(loop[k]), _up(loop[(k + 1) % loop.size()]), Color.WHITE, THICKNESS * 2.0, 0.4)
	runner.draw(Strikes.Kind.WAVE, _up(middle), reach, color, 0.5)
	runner.shake(0.4)
	runner.forget_hits()
	var cut: int = 0
	for j: int in runner.fresh_enemies(_up(middle), reach + maxf(gather, EDGE)):
		if not crowd.is_alive(j):
			continue
		var p: Vector2 = _flat(crowd.get_unit_position(j))
		if not Geometry2D.is_point_in_polygon(p, loop) and _distance_to(loop, p) > maxf(gather, EDGE):
			continue
		cut += 1
		if crowd.is_elite(j):
			crowd.damage_unit(j, crowd.get_max_hp(j) * elite_share, CrowdManager.TEAM_ALLY)
		else:
			crowd.cut_thread(j, runner.trick_source())
	var boss: Boss = crowd.boss
	if boss != null and boss.is_hostile():
		for part: Vector3 in boss.parts:
			if Geometry2D.is_point_in_polygon(_flat(part), loop):
				crowd.damage_boss_at(part, 0.5, runner.power(boss_damage))
				break
	if refund > 0.0 and cut >= refund_at:
		runner.recharge(refund)


static func _distance_to(loop: PackedVector2Array, p: Vector2) -> float:
	var best: float = INF
	for k: int in loop.size():
		best = minf(best, Geometry2D.get_closest_point_to_segment(p, loop[k], loop[(k + 1) % loop.size()]).distance_to(p))
	return best


static func _flat(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


static func _up(p: Vector2) -> Vector3:
	return Vector3(p.x, 0.35, p.y)
