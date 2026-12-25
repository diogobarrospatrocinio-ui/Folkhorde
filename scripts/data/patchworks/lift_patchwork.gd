class_name LiftPatchwork
extends PatchworkData
## Helicóptero: its wind lifts the enemies around it, takes them round and drops them all at once.

const LIFT: int = 0
const DROP: int = 1

@export_group("Power")
@export_range(1, 30, 1) var lifts: int = 4
@export_range(0.5, 12.0, 0.1, "suffix:m") var lift_radius: float = 3.6
@export_range(0.1, 5.0, 0.05, "suffix:s") var lift_seconds: float = 1.3
@export_range(0.5, 8.0, 0.1, "suffix:m") var lift_height: float = 2.4
@export_range(0.05, 2.0, 0.05, "suffix:s") var drop_seconds: float = 0.2
@export_range(0.5, 10.0, 0.1, "suffix:m") var impact_radius: float = 2.4
@export_range(0.0, 10.0, 0.1, "suffix:s") var impact_stun: float = 0.8
## 1 = it takes them to the light of the sock before it drops them.
@export_range(0, 1, 1) var to_the_light: int = 0


func wants(toy: PatchworkToy) -> bool:
	return toy.nearest_common(lift_radius) >= 0


func begin(toy: PatchworkToy) -> void:
	toy.start = toy.place()
	toy.goal = toy.place()
	toy.seize(lift_radius, lifts)
	if to_the_light > 0:
		toy.goal = toy.spot_in_the_light()
	toy.cry(sfx)
	toy.whirl(lift_radius, lift_seconds)
	toy.enter(LIFT)


func step(toy: PatchworkToy, _delta: float) -> void:
	if toy.held.is_empty():
		toy.done()
		return
	if toy.stage == LIFT:
		var u: float = clampf(toy.stage_time / lift_seconds, 0.0, 1.0)
		var at: Vector3 = toy.start.lerp(toy.goal, smoothstep(0.0, 1.0, u))
		toy.go_to(at)
		toy.carry_around(at, lerpf(1.5, 0.9, u), lift_height * smoothstep(0.0, 0.6, u), toy.stage_time * 7.0)
		if u >= 1.0:
			toy.enter(DROP)
		return
	var fall: float = clampf(toy.stage_time / drop_seconds, 0.0, 1.0)
	toy.carry_around(toy.goal, 0.9, lift_height * (1.0 - fall * fall), lift_seconds * 7.0)
	if fall >= 1.0:
		var dropped: int = toy.held.size()
		toy.let_go()
		# The more it carried, the harder they fall.
		toy.blast(toy.goal, impact_radius, power_damage * (0.7 + 0.1 * float(dropped)), impact_stun)
		toy.splash(toy.goal, impact_radius)
		toy.shake(0.22)
		toy.done()
