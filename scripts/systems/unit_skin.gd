class_name UnitSkin
extends RefCounted
## The mesh that the horde really draws: the painted model plus, as a second surface, only the
## triangles that its outline can show. The outline shader folds the shadow, the eyes and the
## crown away, so drawing them again (a next_pass draws the whole model twice) costs 130
## triangles per creature and not one pixel.

## Kinds (UV.x, model_common.gdshaderinc and toy_unit.gdshaderinc) that the outline never shows:
## eye, crown, bloom, shadow, pupil.
const HIDDEN_KINDS: PackedInt32Array = [1, 6, 7, 8, 12]
## The outline only draws the faces that look away from the camera, and the camera always looks
## down: a face of the body whose normal points up at least this much is never one of them.
const BODY: int = 0
const TOP: float = 0.9


## [param outline] null = the painted model alone.
static func build(model: Mesh, paint: Material, outline: Material) -> ArrayMesh:
	var skin: ArrayMesh = ArrayMesh.new()
	if model == null:
		return skin
	for s: int in model.get_surface_count():
		_add(skin, model, s, model.surface_get_arrays(s), paint)
	if outline == null:
		return skin
	for s: int in model.get_surface_count():
		var arrays: Array = model.surface_get_arrays(s)
		arrays[Mesh.ARRAY_INDEX] = _shown(arrays)
		if not (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty():
			_add(skin, model, s, arrays, outline)
	return skin


static func _add(skin: ArrayMesh, model: Mesh, surface: int, arrays: Array, material: Material) -> void:
	# The format of the custom channels and the compression are not in the arrays themselves.
	var array_mesh: ArrayMesh = model as ArrayMesh
	var flags: int = 0
	if array_mesh != null:
		var custom: int = Mesh.ARRAY_FORMAT_CUSTOM_MASK << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_FORMAT_CUSTOM_MASK << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT \
			| Mesh.ARRAY_FORMAT_CUSTOM_MASK << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT | Mesh.ARRAY_FORMAT_CUSTOM_MASK << Mesh.ARRAY_FORMAT_CUSTOM3_SHIFT
		flags = array_mesh.surface_get_format(surface) & (custom | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	skin.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags)
	skin.surface_set_material(skin.get_surface_count() - 1, material)


static func _shown(arrays: Array) -> PackedInt32Array:
	var kinds: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array
	var index: PackedInt32Array = PackedInt32Array()
	if arrays[Mesh.ARRAY_INDEX] != null:
		index = arrays[Mesh.ARRAY_INDEX]
	else:
		index = PackedInt32Array(range((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()))
	var at: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
	var kept: PackedInt32Array = PackedInt32Array()
	for k: int in range(0, index.size(), 3):
		var kind: int = roundi(kinds[index[k]].x)
		if HIDDEN_KINDS.has(kind):
			continue
		var a: Vector3 = at[index[k]]
		var face: Vector3 = (at[index[k + 2]] - a).cross(at[index[k + 1]] - a).normalized()
		if kind != BODY or face.y < TOP:
			kept.append_array(index.slice(k, k + 3))
	return kept
