class_name ChargeTrick
extends TrickData
## Atacar!: the whole army runs ahead and tramples whoever is in the way.

@export_range(1.0, 30.0, 0.5, "suffix:m") var distance: float = 8.0
## Each enemy is trampled once.
@export_range(0.0, 200.0, 1.0) var damage: float = 20.0
## How near an ally has to pass.
@export_range(0.2, 4.0, 0.1, "suffix:m") var reach: float = 1.2
@export_range(0.0, 20.0, 0.5, "suffix:m/s") var push: float = 6.0

@export_group("Upgrades")
## The army turns round and tramples again.
@export var comes_back: bool = false
@export_range(0.0, 10.0, 0.1, "suffix:s") var stun_seconds: float = 0.0
## Whoever falls trampled is set free, even in the dark.
@export var frees: bool = false
@export var trail: GroundEffectData

const TRAIL_SPACING: float = 2.4

var _way: Vector2 = Vector2.ZERO
var _back: bool = false
var _tick: int = 0
var _trail_left: float = 0.0


func begin(runner: GuardianAbility) -> void:
	_way = runner.direction()
	_back = false
	_tick = 0
	_trail_left = 0.0
	_run(runner)


func step(runner: GuardianAbility, delta: float) -> void:
	if comes_back and not _back and runner.progress() >= 0.5:
		_back = true
		_way = -_way
		runner.forget_hits()
		_run(runner)
	# Half of the enemies in each tick.
	_tick += 1
	var crowd: CrowdManager = runner.crowd
	var before: StringName = crowd.frees_as
	if frees:
		crowd.frees_as = runner.trick_source()
	for j: int in runner.every_enemy(_tick & 1):
		var p: Vector3 = crowd.get_unit_position(j)
		if runner.was_hit(j) or crowd.get_nearest(p, CrowdManager.TEAM_ALLY, reach) < 0:
			continue
		runner.note_hit(j)
		crowd.push_unit(j, p - Vector3(_way.x, 0.0, _way.y), push)
		if stun_seconds > 0.0:
			crowd.apply_status(j, CrowdManager.Status.STUN, stun_seconds)
		runner.hit(j, damage)
	crowd.frees_as = before
	_trail_left -= delta * _speed()
	if trail != null and _trail_left <= 0.0:
		_trail_left = TRAIL_SPACING
		var front: Vector3 = _center(runner)
		var side: Vector3 = Vector3(-_way.y, 0.0, _way.x)
		for k: int in [-1, 0, 1] as Array[int]:
			runner.zone(trail, front + side * float(k) * 2.6)


func finish(runner: GuardianAbility) -> void:
	var boss: Boss = runner.crowd.boss
	if boss != null and boss.is_hostile():
		var part: Vector3 = boss.parts[boss.nearest_part(_center(runner))]
		if runner.crowd.get_nearest(part, CrowdManager.TEAM_ALLY, reach + 2.0) >= 0:
			runner.crowd.damage_boss_at(part, 0.5, runner.power(damage))


func _run(runner: GuardianAbility) -> void:
	runner.crowd.charge_crew(_way, distance, _speed())
	var at: Vector3 = _center(runner)
	if runner.strikes() != null:
		for k: int in 3:
			runner.strikes().dust(at + Vector3(_way.x, 0.0, _way.y) * 2.2 * float(k), _way, 9.0, 4.0, Color(0.85, 0.78, 0.66, 0.6), 0.8)
	runner.shake(0.35)


func _speed() -> float:
	return distance / maxf(duration * (0.5 if comes_back else 1.0), 0.05)


## The middle of the army.
func _center(runner: GuardianAbility) -> Vector3:
	return runner.crowd.crew_center(runner.place())
