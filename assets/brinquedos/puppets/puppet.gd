extends RefCounted
## Moves the parts of one unique toy (the sock, the bear): one matrix per bone, read by
## toy_character.gdshader. No Skeleton3D, no AnimationPlayer. Each vertex follows two bones, so
## cloth bends softly. A clip is a list of channels; each channel is a list of (time, value).

const FLOATS_PER_BONE: int = 16
const SLOTS: int = 16

var joints: PackedVector3Array = PackedVector3Array()
var parents: PackedInt32Array = PackedInt32Array()
## Radians, metres and scale of each bone over the way it was modelled.
var turns: PackedVector3Array = PackedVector3Array()
var moves: PackedVector3Array = PackedVector3Array()
var sizes: PackedVector3Array = PackedVector3Array()
var matrices: PackedFloat32Array = PackedFloat32Array()
var frames: Array[Transform3D] = []


func _init(joint_list: PackedVector3Array, parent_list: PackedInt32Array) -> void:
	joints = joint_list
	parents = parent_list
	turns.resize(parents.size())
	moves.resize(parents.size())
	sizes.resize(parents.size())
	frames.resize(parents.size())
	matrices.resize(SLOTS * FLOATS_PER_BONE)
	rest()
	write()


func rest() -> void:
	turns.fill(Vector3.ZERO)
	moves.fill(Vector3.ZERO)
	sizes.fill(Vector3.ONE)


## Value of a channel at a time, with soft arrivals.
static func at(keys: PackedVector2Array, time: float) -> float:
	if time <= keys[0].x:
		return keys[0].y
	for k: int in range(1, keys.size()):
		if time <= keys[k].x:
			var u: float = (time - keys[k - 1].x) / maxf(keys[k].x - keys[k - 1].x, 0.0001)
			return lerpf(keys[k - 1].y, keys[k].y, smoothstep(0.0, 1.0, u))
	return keys[keys.size() - 1].y


func write() -> void:
	for k: int in SLOTS:
		var f: Transform3D = Transform3D.IDENTITY
		if k < parents.size():
			var basis: Basis = Basis.from_euler(turns[k]) * Basis.from_scale(sizes[k])
			f = Transform3D(basis, joints[k] - basis * joints[k] + moves[k])
			if parents[k] >= 0:
				f = frames[parents[k]] * f
			frames[k] = f
		var o: int = k * FLOATS_PER_BONE
		for c: int in 3:
			var column: Vector3 = f.basis[c]
			matrices[o + c * 4] = column.x
			matrices[o + c * 4 + 1] = column.y
			matrices[o + c * 4 + 2] = column.z
			matrices[o + c * 4 + 3] = 0.0
		matrices[o + 12] = f.origin.x
		matrices[o + 13] = f.origin.y
		matrices[o + 14] = f.origin.z
		matrices[o + 15] = 1.0


func place(bone: int, point: Vector3) -> Vector3:
	return frames[bone] * point


func wear(material: ShaderMaterial) -> void:
	var next: Material = material
	while next != null:
		(next as ShaderMaterial).set_shader_parameter(&"bones", matrices)
		next = next.next_pass
