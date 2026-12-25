class_name ChargePatchwork
extends PatchworkData
## Dino-Turbo: runs through everyone in a straight line and leaves fire behind.

@export_group("Power")
@export_range(1, 4, 1) var passes: int = 1
@export_range(1.0, 30.0, 0.5, "suffix:m") var charge_length: float = 9.0
@export_range(1.0, 40.0, 0.5, "suffix:m/s") var charge_speed: float = 15.0
@export_range(0.5, 6.0, 0.1, "suffix:m") var charge_width: float = 1.5
@export var fire: GroundEffectData
@export_range(0.2, 5.0, 0.1, "suffix:m") var fire_every: float = 1.0
## Explosion where it stops (0 = none).
@export_range(0.0, 10.0, 0.1, "suffix:m") var blast_radius: float = 0.0


func begin(toy: PatchworkToy) -> void:
	toy.count = 0
	_run(toy, toy.best_spot(sight, charge_width))


func step(toy: PatchworkToy, _delta: float) -> void:
	var at: Vector3 = toy.place()
	for j: int in toy.fresh_enemies(at, charge_width):
		toy.hit(j, power_damage)
	toy.hit_boss_once(at, charge_width, power_damage)
	if toy.travelled() >= toy.trail:
		toy.trail += fire_every
		toy.zone(fire, at)
	if toy.is_dashing():
		return
	toy.count += 1
	if toy.count < passes:
		_run(toy, toy.start)
		return
	if blast_radius > 0.0:
		toy.blast(at, blast_radius, power_damage, 0.0)
		toy.splash(at, blast_radius)
		toy.shake(0.25)
	toy.done()


func _run(toy: PatchworkToy, to: Vector3) -> void:
	toy.goal = to
	toy.forget_hits()
	toy.dash_far(to, charge_speed, charge_length)
	toy.trail = 0.0
	toy.cry(sfx)
