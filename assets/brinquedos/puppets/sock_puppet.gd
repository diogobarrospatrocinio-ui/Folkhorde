extends "res://assets/brinquedos/puppets/puppet.gd"
## The movements of the sock: idle, walk (an inchworm that hops), attack (coils back, lunges with
## the mouth wide open and snaps), hurt and win.

const Sock: GDScript = preload("res://assets/brinquedos/workshop/sock_models.gd")
const TO_RADIANS: float = PI / 180.0

## Channels. squash: height of the body (1 = as knitted); lift, push: metres; low, middle, neck,
## head: degrees, positive = back / up; up, down: how far each jaw opens; yaw, roll: the whole
## body; twist: the head; brow: positive = angry, negative = worried; brow_up: metres.
const CLIPS: Dictionary[StringName, Dictionary] = {
	&"idle": {"length": 2.4, "loop": true, "keys": {
		"squash": [Vector2(0.0, 1.0), Vector2(1.2, 1.035), Vector2(2.4, 1.0)],
		"low": [Vector2(0.0, -3.0), Vector2(1.2, 3.0), Vector2(2.4, -3.0)],
		"neck": [Vector2(0.0, 5.0), Vector2(1.2, 1.0), Vector2(2.4, 5.0)],
		"head": [Vector2(0.0, 8.0), Vector2(1.2, 12.0), Vector2(2.4, 8.0)],
		"up": [Vector2(0.0, 5.0), Vector2(1.2, 9.0), Vector2(2.4, 5.0)],
		"down": [Vector2(0.0, 5.0), Vector2(1.2, 9.0), Vector2(2.4, 5.0)],
		"roll": [Vector2(0.0, -2.0), Vector2(1.2, 2.0), Vector2(2.4, -2.0)]}},
	&"walk": {"length": 0.52, "loop": true, "keys": {
		"squash": [Vector2(0.0, 0.8), Vector2(0.12, 1.2), Vector2(0.28, 1.08), Vector2(0.42, 1.12), Vector2(0.52, 0.8)],
		"lift": [Vector2(0.0, 0.0), Vector2(0.1, 0.03), Vector2(0.27, 0.36), Vector2(0.44, 0.02), Vector2(0.52, 0.0)],
		"low": [Vector2(0.0, 8.0), Vector2(0.12, -24.0), Vector2(0.3, -10.0), Vector2(0.44, 16.0), Vector2(0.52, 8.0)],
		"middle": [Vector2(0.0, 12.0), Vector2(0.14, -12.0), Vector2(0.32, -4.0), Vector2(0.52, 12.0)],
		"neck": [Vector2(0.0, -10.0), Vector2(0.16, 14.0), Vector2(0.36, 8.0), Vector2(0.52, -10.0)],
		"head": [Vector2(0.0, -4.0), Vector2(0.2, 20.0), Vector2(0.4, 6.0), Vector2(0.52, -4.0)],
		"up": [Vector2(0.0, 0.0), Vector2(0.26, 16.0), Vector2(0.52, 0.0)],
		"down": [Vector2(0.0, 2.0), Vector2(0.26, 20.0), Vector2(0.52, 2.0)],
		"tuft": [Vector2(0.0, 26.0), Vector2(0.14, -14.0), Vector2(0.36, 20.0), Vector2(0.52, 26.0)]}},
	&"attack": {"length": 0.7, "loop": false, "keys": {
		"squash": [Vector2(0.0, 1.0), Vector2(0.2, 0.78), Vector2(0.32, 1.34), Vector2(0.42, 1.22), Vector2(0.7, 1.0)],
		"push": [Vector2(0.0, 0.0), Vector2(0.2, 0.22), Vector2(0.32, -0.42), Vector2(0.44, -0.3), Vector2(0.7, 0.0)],
		"lift": [Vector2(0.0, 0.0), Vector2(0.2, 0.0), Vector2(0.3, 0.16), Vector2(0.42, 0.0), Vector2(0.7, 0.0)],
		"low": [Vector2(0.0, 0.0), Vector2(0.2, 24.0), Vector2(0.32, -34.0), Vector2(0.44, -26.0), Vector2(0.7, 0.0)],
		"middle": [Vector2(0.0, 0.0), Vector2(0.2, 18.0), Vector2(0.32, -16.0), Vector2(0.7, 0.0)],
		"neck": [Vector2(0.0, 4.0), Vector2(0.2, -8.0), Vector2(0.32, 14.0), Vector2(0.7, 4.0)],
		"head": [Vector2(0.0, 8.0), Vector2(0.2, -16.0), Vector2(0.32, 30.0), Vector2(0.44, 18.0), Vector2(0.7, 8.0)],
		"up": [Vector2(0.0, 5.0), Vector2(0.2, 0.0), Vector2(0.31, 34.0), Vector2(0.38, 34.0), Vector2(0.44, 0.0), Vector2(0.7, 5.0)],
		"down": [Vector2(0.0, 5.0), Vector2(0.2, 0.0), Vector2(0.31, 46.0), Vector2(0.38, 46.0), Vector2(0.44, 0.0), Vector2(0.7, 5.0)],
		"brow": [Vector2(0.0, 0.0), Vector2(0.15, 26.0), Vector2(0.5, 26.0), Vector2(0.7, 0.0)],
		"tuft": [Vector2(0.0, 0.0), Vector2(0.2, -20.0), Vector2(0.34, 42.0), Vector2(0.7, 0.0)]}},
	&"hurt": {"length": 0.6, "loop": false, "keys": {
		"squash": [Vector2(0.0, 1.0), Vector2(0.09, 0.66), Vector2(0.24, 1.12), Vector2(0.4, 0.94), Vector2(0.6, 1.0)],
		"push": [Vector2(0.0, 0.0), Vector2(0.14, 0.38), Vector2(0.6, 0.0)],
		"low": [Vector2(0.0, 0.0), Vector2(0.12, 26.0), Vector2(0.3, 12.0), Vector2(0.6, 0.0)],
		"middle": [Vector2(0.0, 0.0), Vector2(0.12, 16.0), Vector2(0.6, 0.0)],
		"neck": [Vector2(0.0, 4.0), Vector2(0.12, -20.0), Vector2(0.32, 10.0), Vector2(0.6, 4.0)],
		"head": [Vector2(0.0, 8.0), Vector2(0.12, -22.0), Vector2(0.32, 12.0), Vector2(0.6, 8.0)],
		"twist": [Vector2(0.0, 0.0), Vector2(0.12, 26.0), Vector2(0.28, -18.0), Vector2(0.42, 8.0), Vector2(0.6, 0.0)],
		"roll": [Vector2(0.0, 0.0), Vector2(0.12, 14.0), Vector2(0.32, -6.0), Vector2(0.6, 0.0)],
		"up": [Vector2(0.0, 5.0), Vector2(0.1, 14.0), Vector2(0.4, 6.0), Vector2(0.6, 5.0)],
		"down": [Vector2(0.0, 5.0), Vector2(0.1, 26.0), Vector2(0.4, 12.0), Vector2(0.6, 5.0)],
		"jaw_slide": [Vector2(0.0, 0.0), Vector2(0.1, 0.1), Vector2(0.24, -0.08), Vector2(0.45, 0.0)],
		"brow": [Vector2(0.0, 0.0), Vector2(0.08, -30.0), Vector2(0.45, -26.0), Vector2(0.6, 0.0)],
		"brow_up": [Vector2(0.0, 0.0), Vector2(0.08, 0.06), Vector2(0.6, 0.0)],
		"flash": [Vector2(0.0, 0.0), Vector2(0.03, 1.0), Vector2(0.2, 0.0)]}},
	&"win": {"length": 1.1, "loop": true, "keys": {
		"squash": [Vector2(0.0, 0.76), Vector2(0.18, 1.3), Vector2(0.45, 1.12), Vector2(0.7, 1.16), Vector2(0.84, 0.82), Vector2(1.0, 1.04), Vector2(1.1, 0.76)],
		"lift": [Vector2(0.0, 0.0), Vector2(0.16, 0.08), Vector2(0.45, 0.95), Vector2(0.74, 0.04), Vector2(0.84, 0.0), Vector2(1.1, 0.0)],
		"yaw": [Vector2(0.0, 0.0), Vector2(0.18, -24.0), Vector2(0.45, 18.0), Vector2(0.75, 0.0), Vector2(1.1, 0.0)],
		"low": [Vector2(0.0, 6.0), Vector2(0.2, -8.0), Vector2(0.45, 10.0), Vector2(0.84, 6.0), Vector2(1.1, 6.0)],
		"middle": [Vector2(0.0, 6.0), Vector2(0.45, 10.0), Vector2(1.1, 6.0)],
		"neck": [Vector2(0.0, -14.0), Vector2(0.2, 14.0), Vector2(0.5, 16.0), Vector2(0.84, -8.0), Vector2(1.1, -14.0)],
		"head": [Vector2(0.0, -6.0), Vector2(0.24, 34.0), Vector2(0.55, 30.0), Vector2(0.84, 8.0), Vector2(1.1, -6.0)],
		"up": [Vector2(0.0, 6.0), Vector2(0.24, 24.0), Vector2(0.6, 26.0), Vector2(0.84, 10.0), Vector2(1.1, 6.0)],
		"down": [Vector2(0.0, 10.0), Vector2(0.24, 42.0), Vector2(0.6, 44.0), Vector2(0.84, 16.0), Vector2(1.1, 10.0)],
		"brow": [Vector2(0.0, 0.0), Vector2(0.3, -14.0), Vector2(1.1, 0.0)],
		"brow_up": [Vector2(0.0, 0.0), Vector2(0.24, 0.09), Vector2(0.8, 0.05), Vector2(1.1, 0.0)],
		"tuft": [Vector2(0.0, 24.0), Vector2(0.2, -26.0), Vector2(0.5, 18.0), Vector2(0.84, -16.0), Vector2(1.1, 24.0)]}}}

var flash: float = 0.0
var _keys: Dictionary = {}


## [param dangle_from]: what the loose thing hangs from (the eye of Furada, the dummy of De bebê).
func _init(joint_list: PackedVector3Array, dangle_from: int) -> void:
	super._init(joint_list, PackedInt32Array([-1, Sock.CUFF, Sock.LOW, Sock.MIDDLE, Sock.NECK, Sock.HEAD, Sock.HEAD, Sock.HEAD, Sock.UPPER, Sock.UPPER, Sock.UPPER, Sock.UPPER, dangle_from]))


## The body at a moment of a clip. [param mood]: angry brows (0..1) over any clip.
func pose(clip: StringName, time: float, mood: float = 0.0) -> void:
	var data: Dictionary = CLIPS[clip]
	var length: float = data["length"]
	_keys = data["keys"]
	var t: float = fmod(time, length) if data["loop"] else clampf(time, 0.0, length)
	rest()
	var squash: float = _value("squash", t, 1.0)
	var thin: float = 1.0 / sqrt(squash)
	sizes[Sock.CUFF] = Vector3(thin, squash, thin)
	# The head keeps most of its shape while the leg stretches.
	var keep: float = lerpf(1.0, 1.0 / squash, 0.75)
	var keep_wide: float = lerpf(1.0, 1.0 / thin, 0.75)
	sizes[Sock.HEAD] = Vector3(keep_wide, keep_wide, keep)
	sizes[Sock.NECK] = Vector3.ONE
	moves[Sock.CUFF] = Vector3(0.0, _value("lift", t), _value("push", t))
	turns[Sock.CUFF] = Vector3(0.0, _value("yaw", t), _value("roll", t)) * TO_RADIANS
	turns[Sock.LOW] = Vector3(_value("low", t), 0.0, 0.0) * TO_RADIANS
	turns[Sock.MIDDLE] = Vector3(_value("middle", t), 0.0, _value("roll", t)) * TO_RADIANS
	turns[Sock.NECK] = Vector3(_value("neck", t), _value("twist", t) * 0.4, 0.0) * TO_RADIANS
	turns[Sock.HEAD] = Vector3(_value("head", t), _value("twist", t) * 0.6, -_value("roll", t) * 0.8) * TO_RADIANS
	turns[Sock.UPPER] = Vector3(_value("up", t), 0.0, 0.0) * TO_RADIANS
	turns[Sock.LOWER] = Vector3(-_value("down", t), 0.0, 0.0) * TO_RADIANS
	moves[Sock.LOWER] = Vector3(_value("jaw_slide", t), 0.0, 0.0)
	turns[Sock.TUFT] = Vector3(_value("tuft", t), 0.0, 0.0) * TO_RADIANS
	var brow: float = maxf(_value("brow", t), mood * 26.0) if mood > 0.0 else _value("brow", t)
	for side: int in [Sock.BROW_BIG, Sock.BROW_SMALL]:
		var right: float = 1.0 if joints[side].x > 0.0 else -1.0
		# Angry: the inner ends come down towards the mouth.
		turns[side] = Vector3(0.0, brow * right, 0.0) * TO_RADIANS
		moves[side] = Vector3(0.0, _value("brow_up", t), -0.08 * maxf(brow, 0.0) / 26.0)
	turns[Sock.DANGLE] = Vector3(_value("tuft", t) * 0.6, 0.0, 6.0 * sin(time * 2.6)) * TO_RADIANS
	flash = _value("flash", t)
	write()


func _value(channel: String, time: float, otherwise: float = 0.0) -> float:
	if not _keys.has(channel):
		return otherwise
	return at(PackedVector2Array(_keys[channel] as Array), time)
