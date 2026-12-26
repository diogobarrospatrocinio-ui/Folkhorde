class_name SockFinds
extends RefCounted
## The finds in sight on the sock. The pieces are joined to her own mesh, with her own bones, so a
## sock with five of them is still one drawing. Built again only when a find comes or goes.

## Channel sizes of the meshes of the workshop (ToyKit.finish): paint in 4 bytes, skin in 4 floats.
const FORMAT: int = (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
## The leg of the sock of the workshop, between its cuff and its neck (sock_models.gd).
const LEG: float = 0.58
const TILT_OF_HAT: float = 0.2
## From the hinge of the mouth to where a hat sits, from the neck to the back.
const HAT: Vector3 = Vector3(0.0, 0.34, 0.14)
const BACK: Vector3 = Vector3(0.0, -0.02, 0.26)
## How far in front of the eyes the glasses are.
const GLASSES: float = 0.03


## The newest find of each place, by place.
static func in_sight(relics: Array[RelicData]) -> Array[RelicData]:
	var newest: Dictionary[int, RelicData] = {}
	for relic: RelicData in relics:
		if relic.piece != null:
			newest[relic.piece.place] = relic
	var out: Array[RelicData] = []
	for place: int in FindPieceData.Place.size():
		if newest.has(place):
			out.append(newest[place])
	return out


## The mesh of [param guardian] wearing [param relics] (her own mesh when nothing is in sight).
static func dress(guardian: GuardianData, relics: Array[RelicData]) -> Mesh:
	var worn: Array[RelicData] = in_sight(relics)
	var body: ArrayMesh = guardian.mesh as ArrayMesh
	var rig: SockRigData = guardian.rig as SockRigData
	if worn.is_empty() or body == null or rig == null:
		return guardian.mesh
	var all: Array = body.surface_get_arrays(0)
	# The engine makes the tangents again; nothing uses them.
	all[Mesh.ARRAY_TANGENT] = null
	if rig.tuft_is_hat and worn[0].piece.place == FindPieceData.Place.HEAD:
		_take_off(all, SockPose.Part.TUFT)
	for relic: RelicData in worn:
		_join(all, relic.piece.mesh.surface_get_arrays(0), place_of(relic.piece.place, rig.joints), relic.piece_color)
	var out: ArrayMesh = ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, all, [], {}, FORMAT)
	return out


## Where 0,0,0 of a piece is on a sock with these joints.
static func place_of(place: FindPieceData.Place, joints: PackedVector3Array) -> Transform3D:
	var neck: Vector3 = joints[SockPose.Part.NECK]
	# A short sock squeezes what goes around her leg.
	var tall: float = clampf((neck.y - joints[SockPose.Part.LOW].y) / LEG, 0.5, 1.0)
	var squeezed: Basis = Basis.from_scale(Vector3(1.0, tall, 1.0))
	match place:
		FindPieceData.Place.HEAD:
			return Transform3D(Basis(Vector3.RIGHT, TILT_OF_HAT), joints[SockPose.Part.UPPER] + HAT)
		FindPieceData.Place.EYES:
			var right: Vector3 = joints[SockPose.Part.EYE_BIG]
			var left: Vector3 = joints[SockPose.Part.EYE_SMALL]
			if right.x < left.x:
				right = joints[SockPose.Part.EYE_SMALL]
				left = joints[SockPose.Part.EYE_BIG]
			var across: Vector3 = (right - left).normalized()
			var out: Vector3 = Vector3(0.0, 0.55, -0.83)
			out = (out - across * out.dot(across)).normalized()
			return Transform3D(Basis(across, across.cross(out), -out), (right + left) * 0.5 + out * GLASSES)
		FindPieceData.Place.NECK:
			return Transform3D(squeezed, neck)
		FindPieceData.Place.BODY:
			return Transform3D(squeezed, joints[SockPose.Part.MIDDLE])
		_:
			return Transform3D(squeezed, neck + BACK)


static func _join(all: Array, piece: Array, at: Transform3D, paint: Color) -> void:
	var points: PackedVector3Array = piece[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = piece[Mesh.ARRAY_NORMAL]
	var colors: PackedByteArray = piece[Mesh.ARRAY_CUSTOM0]
	var turned: Basis = at.basis.inverse().transposed()
	for v: int in points.size():
		points[v] = at * points[v]
		normals[v] = (turned * normals[v]).normalized()
		if colors[v * 4] == 255 and colors[v * 4 + 1] == 255 and colors[v * 4 + 2] == 255:
			colors[v * 4] = paint.r8
			colors[v * 4 + 1] = paint.g8
			colors[v * 4 + 2] = paint.b8
	var first: int = (all[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var faces: PackedInt32Array = piece[Mesh.ARRAY_INDEX]
	for k: int in faces.size():
		faces[k] += first
	_append_points(all, Mesh.ARRAY_VERTEX, points)
	_append_points(all, Mesh.ARRAY_NORMAL, normals)
	for channel: int in [Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2] as Array[int]:
		var coordinates: PackedVector2Array = all[channel]
		coordinates.append_array(piece[channel] as PackedVector2Array)
		all[channel] = coordinates
	var paints: PackedByteArray = all[Mesh.ARRAY_CUSTOM0]
	paints.append_array(colors)
	all[Mesh.ARRAY_CUSTOM0] = paints
	var skin: PackedFloat32Array = all[Mesh.ARRAY_CUSTOM1]
	skin.append_array(piece[Mesh.ARRAY_CUSTOM1] as PackedFloat32Array)
	all[Mesh.ARRAY_CUSTOM1] = skin
	var indices: PackedInt32Array = all[Mesh.ARRAY_INDEX]
	indices.append_array(faces)
	all[Mesh.ARRAY_INDEX] = indices


static func _append_points(all: Array, channel: int, more: PackedVector3Array) -> void:
	var points: PackedVector3Array = all[channel]
	points.append_array(more)
	all[channel] = points


## Without the faces that belong to [param bone] (the hat the sock came with).
static func _take_off(all: Array, bone: int) -> void:
	var skin: PackedFloat32Array = all[Mesh.ARRAY_CUSTOM1]
	var kept: PackedInt32Array = PackedInt32Array()
	var faces: PackedInt32Array = all[Mesh.ARRAY_INDEX]
	for k: int in range(0, faces.size(), 3):
		if roundi(skin[faces[k] * 4]) != bone:
			kept.append(faces[k])
			kept.append(faces[k + 1])
			kept.append(faces[k + 2])
	all[Mesh.ARRAY_INDEX] = kept
