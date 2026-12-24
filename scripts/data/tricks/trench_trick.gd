class_name TrenchTrick
extends TrickData
## Trincheira: the army closes ranks in a wall. Whoever touches it is thrown back and hurt.

@export_range(0.0, 12.0, 0.1, "suffix:m") var ahead: float = 3.0
@export_range(1.0, 20.0, 0.1, "suffix:m") var half_width: float = 5.0
@export_range(0.1, 5.0, 0.05, "suffix:s") var hit_every: float = 0.5
@export_range(0.0, 200.0, 1.0) var damage: float = 12.0
@export_range(0.0, 30.0, 0.5, "suffix:m/s") var push: float = 9.0

@export_group("Upgrades")
## Above 0: the wall closes in a circle around the sock and goes with her.
@export_range(0.0, 12.0, 0.1, "suffix:m") var ring_radius: float = 0.0
## Above 0: the wall walks ahead.
@export_range(0.0, 10.0, 0.1, "suffix:m/s") var march_speed: float = 0.0
@export_range(0.0, 10.0, 0.1, "suffix:s") var root_seconds: float = 0.0
@export_range(0.0, 12.0, 0.1, "suffix:m") var end_radius: float = 0.0
@export_range(0.0, 200.0, 1.0) var end_damage: float = 0.0

const DEPTH: float = 1.5
const HURRY: float = 3.2

var _at: Vector3 = Vector3.ZERO
var _way: Vector2 = Vector2.ZERO
var _rest: float = 0.0


func begin(runner: GuardianAbility) -> void:
	_way = runner.direction()
	_at = runner.inside(runner.place() + Vector3(_way.x, 0.0, _way.y) * ahead) if ring_radius <= 0.0 else runner.place()
	_rest = 0.0
	runner.crowd.line_up(_at, _side(), half_width, ring_radius, duration, HURRY)
	runner.shake(0.25)


func step(runner: GuardianAbility, delta: float) -> void:
	if ring_radius > 0.0:
		_at = runner.place()
	elif march_speed > 0.0:
		_at = runner.inside(_at + Vector3(_way.x, 0.0, _way.y) * march_speed * delta)
	runner.crowd.move_rally(_at)
	_rest -= delta
	if _rest > 0.0:
		return
	_rest = hit_every
	runner.forget_hits()
	var crowd: CrowdManager = runner.crowd
	if ring_radius > 0.0:
		runner.draw(Strikes.Kind.RING, _at, ring_radius + 0.6, color, hit_every + 0.1)
		for j: int in runner.fresh_enemies(_at, ring_radius + DEPTH):
			_repel(runner, j, _at)
		runner.crowd.damage_boss_at(_at, ring_radius + DEPTH, runner.power(damage))
		return
	var side: Vector2 = _side()
	runner.wall_drawing(_at, side, half_width, color, hit_every + 0.12)
	for j: int in runner.fresh_in_band(_at, _way, half_width, DEPTH):
		# Always back to the side it came from.
		var p: Vector3 = crowd.get_unit_position(j)
		var past: float = Vector2(p.x - _at.x, p.z - _at.z).dot(_way)
		_repel(runner, j, p - Vector3(_way.x, 0.0, _way.y) * (1.0 if past > -DEPTH * 0.5 else -1.0))
	runner.crowd.damage_boss_at(_at, DEPTH, runner.power(damage))


func finish(runner: GuardianAbility) -> void:
	if end_radius <= 0.0:
		return
	var spots: Array[Vector3] = [_at]
	if ring_radius <= 0.0:
		var side: Vector3 = Vector3(_side().x, 0.0, _side().y)
		spots = [_at - side * half_width * 0.6, _at, _at + side * half_width * 0.6]
	runner.forget_hits()
	for spot: Vector3 in spots:
		runner.draw(Strikes.Kind.WAVE, spot, end_radius, color, 0.45)
		for j: int in runner.fresh_enemies(spot, end_radius):
			runner.crowd.push_unit(j, spot, push * 1.4)
			runner.hit(j, end_damage)
	runner.crowd.damage_boss_at(_at, end_radius, runner.power(end_damage))
	runner.shake(0.4)


func cancel(runner: GuardianAbility) -> void:
	runner.crowd.rally(_at, 0.0, 1.0)


func _repel(runner: GuardianAbility, index: int, from: Vector3) -> void:
	runner.crowd.push_unit(index, from, push)
	if root_seconds > 0.0:
		runner.crowd.apply_status(index, CrowdManager.Status.ROOT, root_seconds)
	runner.hit(index, damage)


func _side() -> Vector2:
	return Vector2(-_way.y, _way.x)
