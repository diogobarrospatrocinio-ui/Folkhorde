class_name PuddlePatchwork
extends PatchworkData
## Sapo-Bomba: flies over the enemies and drops puddles of glue; at the last level each puddle
## bursts first.

@export_group("Power")
@export var puddle: GroundEffectData
@export_range(1, 8, 1) var puddles: int = 1
@export_range(0.5, 6.0, 0.1, "suffix:m") var spacing: float = 2.4
@export_range(1.0, 30.0, 0.5, "suffix:m/s") var flight_speed: float = 11.0
@export_range(0.0, 6.0, 0.1, "suffix:m") var flight_height: float = 1.6
@export_range(0.5, 10.0, 0.1, "suffix:m") var splash_radius: float = 1.8
## Hits this much harder when the puddle bursts (1 = only the splash).
@export_range(0.0, 10.0, 0.05) var burst: float = 1.0
@export_range(0.0, 10.0, 0.1, "suffix:s") var burst_stun: float = 0.0


func begin(toy: PatchworkToy) -> void:
	toy.goal = toy.best_spot(sight, splash_radius)
	toy.dash_to(toy.goal, flight_speed, flight_height, spacing * float(puddles - 1))
	toy.count = 0


func step(toy: PatchworkToy, _delta: float) -> void:
	# One over the target, the others along the rest of the flight.
	var gone: float = toy.travelled()
	while toy.count < puddles and (gone >= toy.reach_length + spacing * float(toy.count) - 0.05 or not toy.is_dashing()):
		_drop(toy, toy.inside(toy.start + toy.way3() * (toy.reach_length + spacing * float(toy.count))))
		toy.count += 1
	if toy.count >= puddles and not toy.is_dashing():
		toy.done()


func _drop(toy: PatchworkToy, at: Vector3) -> void:
	toy.zone(puddle, at)
	toy.blast(at, splash_radius, power_damage * burst, burst_stun)
	toy.splash(at, splash_radius)
	toy.cry(sfx)
