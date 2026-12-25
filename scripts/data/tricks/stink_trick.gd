class_name StinkTrick
extends TrickData
## Chulé: a green cloud rolls ahead. Whoever it touches is stunned once; the ones that are
## almost gone lose their thread at once.

@export_range(0.5, 10.0, 0.1, "suffix:m") var radius: float = 3.0
## How far the cloud rolls while it lasts.
@export_range(0.0, 20.0, 0.1, "suffix:m") var distance: float = 7.0
@export_range(0.0, 10.0, 0.1, "suffix:s") var stun_seconds: float = 1.5
## Below this part of the life the thread is cut.
@export_range(0.0, 1.0, 0.01) var cut_below: float = 0.3

@export_group("Upgrades")
@export var follows_sock: bool = false
## Above 0: the cloud explodes when it ends.
@export_range(0.0, 200.0, 1.0) var end_damage: float = 0.0
@export_range(0.0, 12.0, 0.1, "suffix:m") var end_radius: float = 0.0
## Above 0: each thread cut leaves a small cloud of this radius.
@export_range(0.0, 5.0, 0.1, "suffix:m") var spread_radius: float = 0.0
## Zone left where the cloud ends.
@export var puddle: GroundEffectData

const PUFF_SECONDS: float = 0.12

var _from: Vector3 = Vector3.ZERO
var _way: Vector2 = Vector2.ZERO
var _puff: float = 0.0


func begin(runner: GuardianAbility) -> void:
	_from = runner.place()
	_way = runner.direction()
	_puff = 0.0
	runner.shake(0.12)


func step(runner: GuardianAbility, delta: float) -> void:
	var at: Vector3 = _cloud_at(runner)
	_puff -= delta
	if _puff <= 0.0:
		_puff = PUFF_SECONDS
		runner.draw(Strikes.Kind.CLOUD, at, radius, color, 0.55)
	for j: int in runner.fresh_enemies(at, radius):
		_smell(runner, j)
	# Whoever gets weak inside the cloud loses the thread too.
	for j: int in runner.enemies_near(at, radius):
		_cut_if_weak(runner, j)


func finish(runner: GuardianAbility) -> void:
	var at: Vector3 = _cloud_at(runner)
	if end_damage > 0.0:
		runner.blast(at, end_radius, end_damage, 0.0)
		runner.draw(Strikes.Kind.WAVE, at, end_radius, color, 0.5)
		runner.shake(0.3)
	if puddle != null:
		runner.zone(puddle, at)


func _smell(runner: GuardianAbility, index: int) -> void:
	var crowd: CrowdManager = runner.crowd
	if not crowd.is_alive(index):
		return
	crowd.apply_status(index, CrowdManager.Status.STUN, stun_seconds)
	_cut_if_weak(runner, index)


func _cut_if_weak(runner: GuardianAbility, index: int) -> void:
	var crowd: CrowdManager = runner.crowd
	if not crowd.is_alive(index) or crowd.get_hp(index) >= crowd.get_max_hp(index) * cut_below:
		return
	var p: Vector3 = crowd.get_unit_position(index)
	if crowd.cut_thread(index, runner.trick_source()) and spread_radius > 0.0:
		runner.draw(Strikes.Kind.CLOUD, p, spread_radius, color, 0.5)
		for j: int in runner.fresh_enemies(p, spread_radius):
			_smell(runner, j)


func _cloud_at(runner: GuardianAbility) -> Vector3:
	if follows_sock:
		return runner.place()
	return runner.inside(_from + Vector3(_way.x, 0.0, _way.y) * (1.2 + distance * runner.progress()))
