class_name ThrowPatchwork
extends PatchworkData
## Pterodátilo: dives, takes common enemies in its claws, climbs and throws them at the others.

const DIVE: int = 0
const CLIMB: int = 1
const FLY: int = 2

@export_group("Power")
@export_range(1, 6, 1) var grabs: int = 1
@export_range(0.5, 6.0, 0.1, "suffix:m") var grab_radius: float = 2.0
@export_range(1.0, 30.0, 0.5, "suffix:m/s") var dive_speed: float = 14.0
@export_range(0.1, 3.0, 0.05, "suffix:s") var climb_seconds: float = 0.45
@export_range(0.5, 8.0, 0.1, "suffix:m") var climb_height: float = 2.6
@export_range(1.0, 20.0, 0.1, "suffix:m") var throw_distance: float = 6.0
@export_range(0.1, 3.0, 0.05, "suffix:s") var throw_seconds: float = 0.42
@export_range(0.5, 10.0, 0.1, "suffix:m") var impact_radius: float = 1.9
@export_range(0.0, 10.0, 0.1, "suffix:s") var impact_stun: float = 0.8
## 1 = whoever it throws is set free where it lands.
@export_range(0, 1, 1) var frees: int = 0


func wants(toy: PatchworkToy) -> bool:
	return toy.nearest_common(sight) >= 0


func begin(toy: PatchworkToy) -> void:
	var prey: int = toy.nearest_common(sight)
	toy.goal = toy.crowd.get_unit_position(prey)
	toy.dash_to(toy.goal, dive_speed, -hover * 0.55, 0.0)
	toy.enter(DIVE)


func step(toy: PatchworkToy, _delta: float) -> void:
	match toy.stage:
		DIVE:
			if toy.is_dashing():
				return
			toy.seize(grab_radius, grabs)
			if toy.held.is_empty():
				toy.done()
				return
			toy.cry(sfx)
			toy.goal = toy.best_spot(throw_distance, impact_radius)
			if toy.goal.distance_to(toy.place()) < 1.5:
				toy.goal = toy.inside(toy.place() + toy.way3() * throw_distance * 0.6)
			toy.enter(CLIMB)
		CLIMB:
			var u: float = clampf(toy.stage_time / climb_seconds, 0.0, 1.0)
			toy.look_at_place(toy.goal)
			toy.stand_still()
			toy.carry_all(toy.place(), 0.45, climb_height * smoothstep(0.0, 1.0, u))
			if u >= 1.0:
				toy.start = toy.place()
				toy.enter(FLY)
		FLY:
			var u: float = clampf(toy.stage_time / throw_seconds, 0.0, 1.0)
			toy.stand_still()
			toy.carry_all(toy.start.lerp(toy.goal, u), 0.45, climb_height * (1.0 - u * u))
			if u >= 1.0:
				_land(toy)


func _land(toy: PatchworkToy) -> void:
	var thrown: PackedInt32Array = toy.held.duplicate()
	toy.let_go()
	if frees > 0:
		for j: int in thrown:
			toy.set_free(j)
	toy.blast(toy.goal, impact_radius, power_damage * float(maxi(thrown.size(), 1)), impact_stun)
	toy.splash(toy.goal, impact_radius)
	toy.shake(0.18)
	toy.done()
