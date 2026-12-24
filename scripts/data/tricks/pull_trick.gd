class_name PullTrick
extends TrickData
## Puxão: the sock pulls every enemy around her together and shoots at the bundle.

@export_range(1.0, 20.0, 0.1, "suffix:m") var radius: float = 6.0
## Where they stop: this far ahead of her.
@export_range(0.0, 6.0, 0.1, "suffix:m") var gather_ahead: float = 2.6
@export_range(0.05, 3.0, 0.05, "suffix:s") var pull_seconds: float = 0.5
## Her weapons hit this many times harder while the Truque lasts.
@export_range(1.0, 5.0, 0.1) var shots_factor: float = 2.0

@export_group("Upgrades")
@export var ties: bool = false
@export_range(0.0, 200.0, 1.0) var end_damage: float = 0.0
@export_range(0.0, 30.0, 0.5, "suffix:m/s") var end_push: float = 0.0
## Seconds more of shots for each enemy pulled.
@export_range(0.0, 1.0, 0.01, "suffix:s") var per_pulled: float = 0.0
@export_range(0.0, 10.0, 0.1, "suffix:s") var per_pulled_most: float = 0.0
## The shots of the enemies inside the circle are gone.
@export var eats_shots: bool = false

var _at: Vector3 = Vector3.ZERO


func begin(runner: GuardianAbility) -> void:
	var way: Vector2 = runner.direction_to_enemies()
	_at = runner.inside(runner.place() + Vector3(way.x, 0.0, way.y) * gather_ahead)
	runner.draw(Strikes.Kind.PULL, runner.place(), radius, color, pull_seconds + 0.2)
	var crowd: CrowdManager = runner.crowd
	var pulled: int = 0
	for j: int in runner.fresh_enemies(runner.place(), radius):
		var p: Vector3 = crowd.get_unit_position(j)
		var far: float = Vector2(p.x - _at.x, p.z - _at.z).length()
		if not crowd.is_elite(j):
			crowd.pull_unit(j, _at, pull_seconds, maxf(far - 0.4, 0.1) / pull_seconds)
		if ties:
			crowd.apply_status(j, CrowdManager.Status.ROOT, duration)
		if runner.strikes() != null and pulled < 24:
			runner.strikes().streak(p, _at, color, 0.12, pull_seconds)
		pulled += 1
	if per_pulled > 0.0:
		runner.active_left += minf(per_pulled * float(pulled), per_pulled_most)
	if eats_shots:
		crowd.projectiles.clear_around(runner.place(), radius)
	crowd.weapon_factor = shots_factor
	runner.shake(0.2)


func finish(runner: GuardianAbility) -> void:
	cancel(runner)
	if end_damage <= 0.0:
		return
	runner.forget_hits()
	runner.draw(Strikes.Kind.WAVE, runner.place(), radius, color, 0.45)
	for j: int in runner.fresh_enemies(runner.place(), radius):
		runner.crowd.push_unit(j, runner.place(), end_push)
		runner.hit(j, end_damage)
	runner.crowd.damage_boss_at(runner.place(), radius, runner.power(end_damage))


func cancel(runner: GuardianAbility) -> void:
	runner.crowd.weapon_factor = 1.0
