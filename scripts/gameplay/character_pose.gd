class_name CharacterPose
extends RefCounted
## Moves the parts of one character: walk + rest + poses that are being held (wind-up, fall)
## + one movement (a blow, a howl). The result is one matrix per part, read by the prop
## shader. Everything comes from the RigData; nothing here touches the game.

const FLOATS_PER_BONE: int = 16

var rig: RigData
## The matrices, column by column, 16 numbers per part.
var matrices: PackedFloat32Array = PackedFloat32Array()

## Where the camera is, seen from the front of the body (radians); only the socks use it.
var camera_yaw: float = 0.0

var _turns: PackedVector3Array = PackedVector3Array()
var _move: Vector3 = Vector3.ZERO
## Poses of the rig, ready to use.
var _pose_turns: Dictionary[StringName, PackedVector3Array] = {}
## Held poses: how much there is now, how much is wanted, how fast it gets there.
var _held: Dictionary[StringName, Vector3] = {}
var _motion: MotionData
var _motion_time: float = 0.0
## How the body was when this movement interrupted another one (empty = it was free).
var _cut_turns: PackedVector3Array = PackedVector3Array()
var _cut_move: Vector3 = Vector3.ZERO
var _phase: float = 0.0
var _walking: float = 0.0
var _push: float = 0.0
var _time: float = 0.0
var _rest_time: float = 0.0
var _frames: Array[Transform3D] = []


func _init(rig_data: RigData) -> void:
	rig = rig_data
	_turns.resize(RigData.BONE_COUNT)
	matrices.resize(RigData.BONE_COUNT * FLOATS_PER_BONE)
	_frames.resize(RigData.BONE_COUNT)
	for id: StringName in rig.poses:
		_pose_turns[id] = rig.poses[id].turns()
	step(0.0, 0.0, 0.0)


## Starts a movement (over the one that was playing). Unknown names do nothing.
func play(id: StringName) -> void:
	if not rig.motions.has(id):
		return
	_cut_turns = _turns.duplicate() if _motion != null else PackedVector3Array()
	_cut_move = _move
	_motion = rig.motions[id]
	_motion_time = 0.0


func is_playing() -> bool:
	return _motion != null


## Keeps [param amount] (0..1) of a pose, reached in about [param seconds].
func hold(id: StringName, amount: float, seconds: float = 0.1) -> void:
	if not _pose_turns.has(id):
		return
	var now: float = _held[id].x if _held.has(id) else 0.0
	_held[id] = Vector3(now, clampf(amount, 0.0, 1.0), 1.0 / maxf(seconds, 0.001))


## How much of a held pose there is now.
func held(id: StringName) -> float:
	return _held[id].x if _held.has(id) else 0.0


## One frame. [param phase]: steps taken (radians); [param walking]: 0 still .. 1 full speed.
func step(delta: float, phase: float, walking: float) -> void:
	_time += delta
	if delta > 0.0:
		# Leans into the start of a run and back when it stops.
		_push = lerpf(_push, clampf((walking - _walking) / delta, -5.0, 5.0), 1.0 - exp(-8.0 * delta))
	_phase = phase
	_walking = walking
	_walk_and_breathe()
	for id: StringName in _held:
		var h: Vector3 = _held[id]
		h.x = move_toward(h.x, h.y, h.z * delta)
		_held[id] = h
		if h.x > 0.0:
			_mix(id, smoothstep(0.0, 1.0, h.x))
	_step_motion(delta)
	_write()


func _walk_and_breathe() -> void:
	var to_radians: float = PI / 180.0
	var s: float = sin(_phase)
	var c: float = cos(_phase)
	var w: float = _walking
	var breath: float = sin(_time * rig.breathe_speed)
	var rest: float = rig.breathe * to_radians * (1.0 - w)
	var swing: float = rig.leg_swing * to_radians * w
	var arms: float = rig.arm_swing * to_radians * w
	var elbow: float = rig.elbow_bend * to_radians * (0.25 + 0.75 * w)
	var knee: float = rig.knee_bend * to_radians * w
	var twist: float = rig.twist * to_radians * w
	_turns[RigData.Bone.HIPS] = Vector3(0.0, twist * s, rig.roll * to_radians * w * c)
	_turns[RigData.Bone.TRUNK] = Vector3(-rig.lean * to_radians * (w + 0.12 * _push) + breath * rest * 0.5, -2.2 * twist * s, -1.6 * rig.roll * to_radians * w * c)
	# The head keeps looking ahead while the body turns.
	_turns[RigData.Bone.HEAD] = Vector3(rig.lean * to_radians * w * 0.7 - breath * rest * 0.6, 1.2 * twist * s, 0.6 * rig.roll * to_radians * w * c)
	_turns[RigData.Bone.JAW] = Vector3(-rest * (0.5 + 0.5 * breath), 0.0, 0.0)
	_turns[RigData.Bone.LEG_RIGHT] = Vector3(swing * s, 0.0, 0.0)
	_turns[RigData.Bone.LEG_LEFT] = Vector3(-swing * s, 0.0, 0.0)
	# The knee bends while its leg comes forward.
	_turns[RigData.Bone.SHIN_RIGHT] = Vector3(-knee * maxf(c, 0.0), 0.0, 0.0)
	_turns[RigData.Bone.SHIN_LEFT] = Vector3(-knee * maxf(-c, 0.0), 0.0, 0.0)
	_turns[RigData.Bone.ARM_RIGHT] = Vector3(-arms * s * rig.right_arm_share, 0.0, breath * rest)
	_turns[RigData.Bone.ARM_LEFT] = Vector3(arms * s, 0.0, -breath * rest)
	_turns[RigData.Bone.FOREARM_RIGHT] = Vector3(elbow * rig.right_arm_share * (1.0 - 0.5 * s * w), 0.0, 0.0)
	_turns[RigData.Bone.FOREARM_LEFT] = Vector3(elbow * (1.0 + 0.5 * s * w), 0.0, 0.0)
	_turns[RigData.Bone.TAIL] = Vector3(rest * breath, -3.0 * twist * sin(_phase - 0.9) + 0.12 * sin(_time * 1.7) * (1.0 - w), 0.0)
	_move = Vector3(0.0, rig.bounce * w * (c * c * 2.0 - 1.0), 0.0)


## Mixes [param share] of a pose over what is there. A part that the pose leaves alone keeps
## doing what it was doing.
func _mix(id: StringName, share: float) -> void:
	var wanted: PackedVector3Array = _pose_turns[id]
	for k: int in RigData.BONE_COUNT:
		if wanted[k] != Vector3.ZERO:
			_turns[k] = _turns[k].lerp(wanted[k], share)
	_move = _move.lerp(rig.poses[id].move, share)


func _step_motion(delta: float) -> void:
	if _motion == null:
		_rest_time += delta
		if rig.rest_every > 0.0 and _rest_time >= rig.rest_every:
			_rest_time = 0.0
			if _walking < 0.1:
				play(rig.rest_motion)
		return
	_rest_time = 0.0
	_motion_time += delta
	var at: float = _motion_time
	var before: StringName = &""
	for k: int in _motion.poses.size():
		var id: StringName = _motion.poses[k]
		var length: float = _motion.seconds[k] if k < _motion.seconds.size() else 0.1
		if at < length:
			# Fast start, soft arrival, like a blow.
			var u: float = 1.0 - pow(1.0 - at / length, 2.0)
			_cross(before, id, u)
			return
		at -= length
		before = id
	if _motion.stays and _pose_turns.has(before):
		_mix(before, 1.0)
		return
	if at < _motion.back_seconds and _pose_turns.has(before):
		_mix(before, 1.0 - smoothstep(0.0, 1.0, at / _motion.back_seconds))
		return
	_motion = null


## From one pose of a movement to the next. Parts that only one of them uses fade in or out.
func _cross(from: StringName, to: StringName, u: float) -> void:
	if not _pose_turns.has(to):
		return
	var first: bool = not _pose_turns.has(from)
	if first and _cut_turns.is_empty():
		_mix(to, u)
		return
	var a: PackedVector3Array = _cut_turns if first else _pose_turns[from]
	var b: PackedVector3Array = _pose_turns[to]
	for k: int in RigData.BONE_COUNT:
		var start: Vector3 = a[k] if a[k] != Vector3.ZERO else _turns[k]
		var end: Vector3 = b[k] if b[k] != Vector3.ZERO else _turns[k]
		_turns[k] = start.lerp(end, u)
	_move = (_cut_move if first else rig.poses[from].move).lerp(rig.poses[to].move, u)


## Turns into matrices: each part turns around its joint and follows what it hangs from.
func _write() -> void:
	for k: int in RigData.BONE_COUNT:
		var joint: Vector3 = rig.joints[k] if k < rig.joints.size() else Vector3.ZERO
		var basis: Basis = Basis.from_euler(_turns[k])
		var local: Transform3D = Transform3D(basis, joint - basis * joint)
		var parent: int = RigData.PARENTS[k]
		if parent < 0:
			local.origin += _move
			_frames[k] = local
		else:
			_frames[k] = _frames[parent] * local
		_store(k, _frames[k])


## One matrix, column by column.
func _store(k: int, f: Transform3D) -> void:
	var o: int = k * FLOATS_PER_BONE
	matrices[o] = f.basis.x.x
	matrices[o + 1] = f.basis.x.y
	matrices[o + 2] = f.basis.x.z
	matrices[o + 3] = 0.0
	matrices[o + 4] = f.basis.y.x
	matrices[o + 5] = f.basis.y.y
	matrices[o + 6] = f.basis.y.z
	matrices[o + 7] = 0.0
	matrices[o + 8] = f.basis.z.x
	matrices[o + 9] = f.basis.z.y
	matrices[o + 10] = f.basis.z.z
	matrices[o + 11] = 0.0
	matrices[o + 12] = f.origin.x
	matrices[o + 13] = f.origin.y
	matrices[o + 14] = f.origin.z
	matrices[o + 15] = 1.0


## Where a point of the model is now ([param part]: RigData.Bone), for effects and tests.
func place(part: int, at: Vector3) -> Vector3:
	return _frames[part] * at
