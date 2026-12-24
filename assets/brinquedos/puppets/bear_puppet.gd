extends "res://assets/brinquedos/puppets/puppet.gd"
## Poses of the bear: how much each part turns, in degrees. slam_up, slam_down and roar are the
## moments of its attacks; walk is a heavy sway.

const Bear: GDScript = preload("res://assets/brinquedos/workshop/bear_model.gd")
const TO_RADIANS: float = PI / 180.0

const POSES: Dictionary[StringName, Dictionary] = {
	&"stand": {},
	&"slam_up": {"hips": Vector3(8.0, 0.0, 0.0), "trunk": Vector3(10.0, -14.0, 4.0), "head": Vector3(-16.0, 10.0, -8.0), "arm_right": Vector3(150.0, 0.0, 10.0), "hand_right": Vector3(24.0, 0.0, 0.0),
		"arm_left": Vector3(34.0, 0.0, -24.0), "hand_left": Vector3(40.0, 0.0, 0.0), "leg_right": Vector3(-8.0, 0.0, 6.0), "leg_left": Vector3(16.0, 0.0, -6.0), "ear": Vector3(0.0, 0.0, 14.0)},
	&"slam_down": {"move": Vector3(0.0, -0.25, -0.5), "hips": Vector3(-12.0, 0.0, 0.0), "trunk": Vector3(-26.0, 12.0, 0.0), "head": Vector3(22.0, -8.0, 0.0), "arm_right": Vector3(66.0, 0.0, 6.0), "hand_right": Vector3(12.0, 0.0, 0.0),
		"arm_left": Vector3(-20.0, 0.0, -30.0), "leg_right": Vector3(12.0, 0.0, 4.0), "leg_left": Vector3(6.0, 0.0, -4.0)},
	&"roar": {"hips": Vector3(4.0, 0.0, 0.0), "trunk": Vector3(6.0, 0.0, 0.0), "head": Vector3(-8.0, 0.0, 12.0), "arm_right": Vector3(72.0, 0.0, 52.0), "hand_right": Vector3(46.0, 0.0, 0.0),
		"arm_left": Vector3(84.0, 0.0, -44.0), "hand_left": Vector3(40.0, 0.0, 0.0), "leg_right": Vector3(0.0, 0.0, 8.0), "leg_left": Vector3(10.0, 0.0, -8.0)}}

const NAMES: Array[String] = ["hips", "trunk", "head", "arm_right", "hand_right", "arm_left", "hand_left", "leg_right", "leg_left", "ear", "dangle"]


func _init(joint_list: PackedVector3Array) -> void:
	super._init(joint_list, PackedInt32Array(Bear.PARENTS))


func pose(from: StringName, to: StringName, share: float, time: float) -> void:
	rest()
	for k: int in NAMES.size():
		turns[k] = _turn(from, NAMES[k]).lerp(_turn(to, NAMES[k]), share) * TO_RADIANS
	moves[Bear.HIPS] = _turn(from, "move").lerp(_turn(to, "move"), share)
	# It breathes, and what hangs keeps swinging.
	var breath: float = sin(time * 1.7)
	sizes[Bear.TRUNK] = Vector3(1.0 + 0.012 * breath, 1.0 + 0.018 * breath, 1.0 + 0.02 * breath)
	turns[Bear.DANGLE] += Vector3(0.0, 0.0, 0.16 * sin(time * 2.3)) - Vector3(turns[Bear.HEAD].x + turns[Bear.TRUNK].x + turns[Bear.HIPS].x, 0.0, 0.0) * 0.8
	write()


static func _turn(id: StringName, part: String) -> Vector3:
	var data: Dictionary = POSES[id]
	return data[part] if data.has(part) else Vector3.ZERO
