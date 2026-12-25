class_name LureTrick
extends TrickData
## Chupeta-Bomba: a dummy flies ahead and cries; every enemy near runs to it, then it explodes.

@export_range(0.0, 15.0, 0.1, "suffix:m") var distance: float = 6.0
@export_range(1.0, 20.0, 0.1, "suffix:m") var lure_radius: float = 8.0
@export_range(0.5, 12.0, 0.1, "suffix:m") var radius: float = 3.5
@export_range(0.0, 300.0, 1.0) var damage: float = 45.0

## The dummy.
@export var mesh: Mesh
@export var material: Material

@export_group("Upgrades")
@export var puddle: GroundEffectData
## Small bombs thrown around by the explosion.
@export_range(0, 12, 1) var pieces: int = 0
@export_range(0.0, 8.0, 0.1, "suffix:m") var piece_radius: float = 0.0
@export_range(0.0, 1.0, 0.05) var piece_share: float = 0.0
## Above 0: the dummy rolls ahead and the enemies go after it.
@export_range(0.0, 10.0, 0.1, "suffix:m/s") var roll_speed: float = 0.0
@export_range(0.0, 10.0, 0.1, "suffix:s") var stun_seconds: float = 0.0

const RUN_SPEED: float = 6.5
const REFRESH: float = 0.2

var _at: Vector3 = Vector3.ZERO
var _way: Vector2 = Vector2.ZERO
var _refresh: float = 0.0


func begin(runner: GuardianAbility) -> void:
	_way = runner.direction()
	_at = runner.inside(runner.place() + Vector3(_way.x, 0.0, _way.y) * distance)
	_refresh = 0.0
	if runner.strikes() != null:
		runner.strikes().streak(runner.place(), _at, color, 0.4, 0.3)


func step(runner: GuardianAbility, delta: float) -> void:
	if roll_speed > 0.0:
		_at = runner.inside(_at + Vector3(_way.x, 0.0, _way.y) * roll_speed * delta)
	runner.show_lure(_at, runner.progress())
	_refresh -= delta
	if _refresh > 0.0:
		return
	_refresh = REFRESH
	runner.draw(Strikes.Kind.RING, _at, lerpf(lure_radius, radius, runner.progress()), Color(color, 0.55), REFRESH + 0.15)
	runner.forget_hits()
	for j: int in runner.fresh_enemies(_at, lure_radius):
		if not runner.crowd.is_elite(j):
			runner.crowd.pull_unit(j, _at, REFRESH + 0.05, RUN_SPEED)


func finish(runner: GuardianAbility) -> void:
	runner.hide_lure()
	_explode(runner, _at, radius, damage)
	runner.shake(0.5)
	if puddle != null:
		runner.zone(puddle, _at)
	for k: int in pieces:
		var way: Vector2 = Vector2.from_angle(TAU * float(k) / float(pieces) + _way.angle())
		_explode(runner, runner.inside(_at + Vector3(way.x, 0.0, way.y) * (radius + piece_radius * 0.6)), piece_radius, damage * piece_share)


func cancel(runner: GuardianAbility) -> void:
	runner.hide_lure()


func _explode(runner: GuardianAbility, at: Vector3, wide: float, amount: float) -> void:
	runner.blast(at, wide, amount, stun_seconds)
	runner.draw(Strikes.Kind.WAVE, at, wide, color, 0.45)
	runner.draw(Strikes.Kind.STAR, at + Vector3(0.0, 0.9, 0.0), wide * 0.6, color, 0.3)
