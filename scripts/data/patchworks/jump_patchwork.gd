class_name JumpPatchwork
extends PatchworkData
## Sapomóvel: jumps far and runs over whoever is where it lands.

@export_group("Power")
@export_range(1, 8, 1) var jumps: int = 1
@export_range(1.0, 30.0, 0.5, "suffix:m/s") var jump_speed: float = 12.0
@export_range(0.5, 8.0, 0.1, "suffix:m") var jump_height: float = 2.8
@export_range(0.5, 10.0, 0.1, "suffix:m") var crush_radius: float = 2.2
@export_range(0.0, 10.0, 0.1, "suffix:s") var crush_stun: float = 0.6
## Wave around the last landing (0 = none).
@export_range(0.0, 20.0, 0.1, "suffix:m") var wave_radius: float = 0.0
@export_range(0.0, 2.0, 0.05, "suffix:s") var bounce_seconds: float = 0.15


func begin(toy: PatchworkToy) -> void:
	toy.count = 0
	toy.wait = 0.0
	_jump(toy)


func step(toy: PatchworkToy, delta: float) -> void:
	if toy.is_dashing():
		return
	if toy.wait <= 0.0:
		_land(toy)
		if toy.count >= jumps:
			toy.done()
			return
		toy.wait = bounce_seconds
	toy.wait -= delta
	if toy.wait <= 0.0:
		_jump(toy)


func _jump(toy: PatchworkToy) -> void:
	toy.goal = toy.best_spot(sight, crush_radius)
	toy.dash_to(toy.goal, jump_speed, jump_height, 0.0)
	toy.wait = 0.0
	toy.cry(&"")


func _land(toy: PatchworkToy) -> void:
	toy.count += 1
	var at: Vector3 = toy.place()
	toy.blast(at, crush_radius, power_damage, crush_stun)
	toy.splash(at, crush_radius)
	if wave_radius > 0.0 and toy.count >= jumps:
		toy.blast(at, wave_radius, power_damage * 0.6, crush_stun)
		toy.splash(at, wave_radius)
	toy.shake(0.24)
	toy.cry(sfx)
