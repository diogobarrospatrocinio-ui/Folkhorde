class_name PatchworkPose
extends CharacterPose
## The movements of a Remendado: a little crooked, always proud. The whole body hops, squashes
## and stretches; each part has its own simple drive (PatchworkRigData). One matrix per part,
## read by toy_character.gdshader.

## Seconds of each short movement.
const CLIPS: Dictionary[StringName, float] = {&"cry": 0.55, &"land": 0.4, &"jump": 0.3, &"blow": 0.3, &"fright": 0.9, &"wake": 0.8, &"proud": 1.3}
## Its head leans to one side even at rest.
const CROOKED: float = 0.07

## How open its eyes are (0 = closed; the cinematic of the Mesa opens them).
var eyes: float = 1.0
## 0 at rest .. 1 while its power goes on: what flaps or spins goes faster.
var power: float = 0.0

var _data: PatchworkRigData
var _clip: StringName = &""
var _at: float = 0.0
var _turned: float = 0.0
var _rolled: float = 0.0
var _last_phase: float = 0.0
var _blink: float = 2.0


func _init(rig_data: RigData) -> void:
	_data = rig_data as PatchworkRigData
	matrices.resize(PatchworkRigData.MOST * FLOATS_PER_BONE)
	_frames.resize(PatchworkRigData.MOST)
	_frames.fill(Transform3D.IDENTITY)
	rig = rig_data
	step(0.0, 0.0, 0.0)


func play(id: StringName) -> void:
	if CLIPS.has(id):
		_clip = id
		_at = 0.0


func is_playing() -> bool:
	return _clip != &""


func hold(id: StringName, amount: float, _seconds: float = 0.1) -> void:
	if id == &"power":
		power = amount
	elif id == &"asleep":
		eyes = 1.0 - amount


func step(delta: float, phase: float, walking: float) -> void:
	_time += delta
	_turned += delta * lerpf(1.0, 2.6, power)
	_rolled += fposmod(phase - _last_phase, TAU)
	_last_phase = phase
	_walking = walking
	_blink -= delta
	if _blink < -0.12:
		_blink = 1.6 + 2.2 * absf(sin(_time * 7.3))
	var u: float = 1.0
	if _clip != &"":
		_at += delta
		u = clampf(_at / CLIPS[_clip], 0.0, 1.0)
	var mouth: float = power * 0.35
	var tall: float = 1.0 + 0.025 * sin(_time * 3.1)
	var jump: float = _data.hop * walking * absf(sin(phase))
	var tilt: Vector3 = Vector3(-0.1 * walking, 0.0, CROOKED + 0.06 * sin(phase) * walking)
	tall += 0.09 * walking * (absf(sin(phase)) - 0.5)
	var open: float = eyes * (0.12 if _blink < 0.0 else 1.0)
	match _clip:
		&"cry":
			mouth = sin(PI * minf(u * 1.4, 1.0))
			tall += 0.16 * sin(PI * u)
			tilt.x += 0.25 * sin(PI * u)
		&"land":
			tall -= 0.4 * (1.0 - u) * cos(u * 9.0)
		&"jump":
			tall += 0.25 * (1.0 - u)
		&"blow":
			tilt.x -= 0.4 * sin(PI * u)
			mouth = maxf(mouth, sin(PI * u))
		&"fright":
			tilt.z += 0.16 * sin(u * 42.0) * (1.0 - u)
			jump += 0.35 * sin(PI * minf(u * 2.5, 1.0))
			tall += 0.2 * sin(PI * minf(u * 2.5, 1.0))
			mouth = 1.0 - u
			open = 1.35
		&"wake":
			open = smoothstep(0.0, 0.35, u) * (1.0 + 0.35 * sin(PI * u))
			tall -= 0.12 * sin(PI * u)
		&"proud":
			jump += 0.32 * absf(sin(u * TAU)) * (1.0 - u * 0.5)
			tilt.x += 0.18
			mouth = 0.55
	if u >= 1.0:
		_clip = &""
	_write_parts(tall, jump, tilt, mouth, open, phase, walking)


func _write_parts(tall: float, jump: float, tilt: Vector3, mouth: float, open: float, phase: float, walking: float) -> void:
	var wide: float = 1.0 / sqrt(maxf(tall, 0.2))
	for k: int in mini(_data.joints.size(), PatchworkRigData.MOST):
		var joint: Vector3 = _data.joints[k]
		var basis: Basis = Basis.IDENTITY
		var axis: Vector3 = _data.axes[k]
		var amount: float = _data.amounts[k]
		var late: float = _data.phases[k]
		match _data.drives[k]:
			PatchworkRigData.Drive.WALK:
				basis = Basis(axis, amount * sin(phase + late) * walking)
			PatchworkRigData.Drive.FLAP:
				basis = Basis(axis, amount * sin(_turned * _data.speeds[k] + late) * lerpf(1.0, 1.35, power))
			PatchworkRigData.Drive.SPIN:
				basis = Basis(axis, _turned * _data.speeds[k] + late)
			PatchworkRigData.Drive.SWAY:
				basis = Basis(axis, amount * sin(_time * _data.speeds[k] + late))
			PatchworkRigData.Drive.MOUTH:
				basis = Basis(axis, amount * mouth)
			PatchworkRigData.Drive.WHEEL:
				basis = Basis(axis, _rolled * amount + _turned * power * 6.0)
			PatchworkRigData.Drive.EYE:
				basis = Basis.from_scale(Vector3(1.0, maxf(open, 0.06), 1.0))
		var local: Transform3D = Transform3D(basis, joint - basis * joint)
		var parent: int = _data.hangs_from[k]
		if parent < 0:
			basis = Basis.from_euler(tilt) * Basis.from_scale(Vector3(wide, tall, wide))
			_frames[k] = Transform3D(basis, joint - basis * joint + Vector3(0.0, jump, 0.0))
		else:
			_frames[k] = _frames[parent] * local
		_store(k, _frames[k])
	for k: int in range(_data.joints.size(), PatchworkRigData.MOST):
		_store(k, Transform3D.IDENTITY)
