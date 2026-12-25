class_name RoarPatchwork
extends PatchworkData
## Rei do Barulho: a roar with cymbals that makes the crew around it hit harder.

@export_group("Power")
@export_range(0.5, 30.0, 0.1, "suffix:m") var roar_radius: float = 9.0
@export_range(0.0, 5.0, 0.01) var crew_bonus: float = 0.25
@export_range(0.1, 30.0, 0.1, "suffix:s") var crew_seconds: float = 4.0
@export_range(0.5, 12.0, 0.1, "suffix:m") var scare_radius: float = 3.0
@export_range(0.0, 10.0, 0.1, "suffix:s") var scare_stun: float = 0.0
## Share of its own life that the roar gives back to each ally around.
@export_range(0.0, 1.0, 0.01) var crew_heal: float = 0.0
@export_range(0.05, 3.0, 0.05, "suffix:s") var breath: float = 0.35


func begin(toy: PatchworkToy) -> void:
	toy.count = 0


func step(toy: PatchworkToy, _delta: float) -> void:
	toy.stand_still()
	if toy.count == 0 and toy.stage_time >= breath:
		toy.count = 1
		var at: Vector3 = toy.place()
		toy.crowd.buff_allies(at, roar_radius, crew_bonus, crew_seconds)
		if crew_heal > 0.0:
			toy.crowd.heal_allies(at, roar_radius, toy.crowd.get_max_hp(toy.row) * crew_heal)
		toy.blast(at, scare_radius, power_damage, scare_stun)
		toy.roar_drawing(roar_radius)
		toy.shake(0.25)
		toy.cry(sfx)
	elif toy.count > 0 and toy.stage_time >= breath + 0.45:
		toy.done()
