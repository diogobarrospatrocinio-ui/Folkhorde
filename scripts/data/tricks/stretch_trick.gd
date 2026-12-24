class_name StretchTrick
extends TrickData
## Elástico: the sock bites something far ahead and lets the elastic throw her there, knocking
## down whoever is in the way.

@export_range(1.0, 20.0, 0.1, "suffix:m") var distance: float = 7.0
## Half the width of the way she sweeps.
@export_range(0.2, 6.0, 0.1, "suffix:m") var half_width: float = 1.4
@export_range(0.0, 200.0, 1.0) var damage: float = 24.0
@export_range(0.0, 10.0, 0.1, "suffix:s") var stun_seconds: float = 1.0

@export_group("Upgrades")
## Whoever is in the way is dragged along.
@export var drags: bool = false
## She comes back to where she was, knocking everyone down again.
@export var comes_back: bool = false
@export_range(0.0, 12.0, 0.1, "suffix:m") var landing_radius: float = 0.0
@export_range(0.0, 200.0, 1.0) var landing_damage: float = 0.0
## Above 0: hitting this many makes it ready again at once.
@export_range(0, 50, 1) var again_at: int = 0

const DRAG_SPEED: float = 15.0

var _from: Vector3 = Vector3.ZERO
var _to: Vector3 = Vector3.ZERO
var _back: bool = false
var _down: int = 0


func begin(runner: GuardianAbility) -> void:
	_from = runner.place()
	var way: Vector2 = runner.direction()
	_to = runner.inside(_from + Vector3(way.x, 0.0, way.y) * distance)
	_back = false
	_down = 0
	_leap(runner, _from, _to)


func step(runner: GuardianAbility, _delta: float) -> void:
	if comes_back and not _back and runner.progress() >= 0.5:
		_back = true
		runner.forget_hits()
		_leap(runner, runner.place(), _from)
	for j: int in runner.fresh_enemies(runner.place(), half_width):
		_down += 1
		runner.crowd.push_unit(j, runner.place(), 4.0)
		runner.crowd.apply_status(j, CrowdManager.Status.STUN, stun_seconds)
		if drags:
			runner.crowd.pull_unit(j, _from if _back else _to, 0.45, DRAG_SPEED)
		runner.hit(j, damage)
	runner.hit_boss_once(runner.place(), half_width, damage)


func finish(runner: GuardianAbility) -> void:
	var at: Vector3 = runner.place()
	runner.shake(0.25)
	runner.draw(Strikes.Kind.STAR, at, 1.6, color, 0.3)
	if landing_radius > 0.0:
		runner.blast(at, landing_radius, landing_damage, stun_seconds)
		runner.draw(Strikes.Kind.WAVE, at, landing_radius, color, 0.45)
	if again_at > 0 and _down >= again_at:
		runner.recharge(1.0)


func _leap(runner: GuardianAbility, from: Vector3, to: Vector3) -> void:
	var seconds: float = duration * (0.5 if comes_back else 1.0)
	runner.guardian.launch(to - from, seconds)
	if runner.strikes() != null:
		runner.strikes().streak(from, to, color, 0.55, seconds + 0.25)
