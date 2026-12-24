class_name ReplayStage
extends Node3D
## Plays a ReplayClip: a copy of the arena in its own world, the crowd rebuilt from the packed
## frames (one MultiMesh per unit type, light models) and a camera that turns slowly around
## the horde. Between two frames everything is interpolated, so 10 frames per second look
## smooth in slow motion. Runs while the game is paused.

signal peaked()
signal looped()

const FLOATS_PER_INSTANCE: int = 20
## A unit that moved more than this between two frames was replaced or thrown: no blend.
const MAX_JUMP: float = 5.0
## Walk of the bosses: metres per step and the speed of a full stride.
const BOSS_STRIDE: float = 1.4
const BOSS_SPEED: float = 3.0
const MAX_DELTA: float = 0.1
const FOCUS_ON_CENTER: float = 0.45
const LOOK_HEIGHT: float = 0.9

var clip: ReplayClip
var config: ReplayConfig
var camera: Camera3D
var particles: ParticlePool
## Clip time, in seconds of the game.
var time: float = 0.0
var playing: bool = true
var loops: int = 0

var _crowd: CrowdManager
var _multimeshes: Array[MultiMesh] = []
var _materials: Array[ShaderMaterial] = []
var _buffers: Array[PackedFloat32Array] = []
var _count: PackedInt32Array = PackedInt32Array()
var _models: Array[MeshInstance3D] = []
var _model_looks: Array[ModelLook] = []
var _golden_looks: Array[ModelLook] = []
## The only model with painted copies: the wagons of the train, one look per paint.
var _copies: Array[ModelLook] = []
var _golden_copies: Array[ModelLook] = []
var _models_time: float = 0.0
var _guardian: Node3D
var _guardian_body: Node3D
var _aura: Array[Node3D] = []
var _aura_base: float = 1.0
var _guardian_look: ModelLook
var _guardian_speed: float = 6.0
var _guardian_time: float = 0.0
var _frame: int = -1
var _pause_left: float = 0.0
var _peak_done: bool = false
## Where each unit of the crowd is in the next frame (offset in bytes, -1 = gone).
var _next_row: PackedInt32Array = PackedInt32Array()
var _touched: PackedInt32Array = PackedInt32Array()
## Clip time at which each unit turned golden.
var _turned_at: PackedFloat32Array = PackedFloat32Array()
var _focus: Vector3 = Vector3.INF


## [param arena], [param guardian] and [param crowd] give the looks; nothing of theirs changes.
func setup(the_clip: ReplayClip, replay_config: ReplayConfig, arena: Arena, guardian: Guardian, juice: JuiceConfig) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	clip = the_clip
	config = replay_config
	_crowd = arena.crowd
	add_child(arena.copy_for_picture(clip.wave))
	_build_units()
	_build_models()
	_build_guardian(guardian)
	particles = ParticlePool.new()
	particles.config = juice
	add_child(particles)
	camera = Camera3D.new()
	camera.fov = config.fov
	camera.far = 120.0
	add_child(camera)
	camera.current = true
	_next_row.resize(_crowd.unit_capacity())
	_next_row.fill(-1)
	_touched.resize(_crowd.unit_capacity())
	_turned_at.resize(_crowd.unit_capacity())
	restart()


func restart() -> void:
	time = 0.0
	_frame = -1
	_peak_done = false
	_focus = Vector3.INF
	_turned_at.fill(-100.0)
	show_time(0.0)


func _process(delta: float) -> void:
	if playing and clip != null:
		advance(minf(TimeScaleController.unscaled(delta), MAX_DELTA))


## [param dt] = real seconds.
func advance(dt: float) -> void:
	if _pause_left > 0.0:
		_pause_left -= dt
		if _pause_left <= 0.0:
			loops += 1
			looped.emit()
			restart()
		return
	var peak: float = clip.peak_time()
	var speed: float = config.peak_speed if absf(time - peak) < config.peak_slow_seconds * 0.5 else config.speed
	particles.rate = speed
	time += dt * speed
	if time >= clip.seconds():
		time = clip.seconds()
		_pause_left = config.pause_between_loops
	show_time(time)
	if not _peak_done and time >= peak:
		_peak_done = true
		peaked.emit()


## Puts everything where it was at [param at] seconds of the clip.
func show_time(at: float) -> void:
	var exact: float = clampf(at / clip.frame_seconds, 0.0, float(clip.frames - 1))
	var frame: int = mini(int(exact), maxi(clip.frames - 2, 0))
	if frame != _frame:
		_enter_frame(frame)
	var blend: float = clampf(exact - float(frame), 0.0, 1.0)
	_show_guardian(blend)
	_show_models(blend)
	_show_units(blend, at)
	_place_camera(at)


## How many units are drawn (tests).
func shown_units() -> int:
	var total: int = 0
	for ty: int in _count.size():
		total += _count[ty]
	return total


func _offset(frame: int) -> int:
	return mini(frame, clip.frames - 1) * clip.stride


func _enter_frame(frame: int) -> void:
	# A jump forward (a still picture) still finds out who turned golden on the way.
	var first: int = _frame + 1 if frame > _frame else 0
	for f: int in range(first, frame + 1):
		_link(f, f > 0 and f == frame)
	_frame = frame


## Links the rows of frame [param frame] to those of the next one and notes who turned.
func _link(frame: int, with_particles: bool) -> void:
	var bytes: PackedByteArray = clip.bytes
	for k: int in _touched.size():
		if _touched[k] < 0:
			break
		_next_row[_touched[k]] = -1
	var o: int = _offset(frame + 1)
	var n: int = bytes.decode_u16(o + 12)
	o += ReplayFormat.UNITS_OFFSET
	for k: int in n:
		var i: int = bytes.decode_u16(o)
		_next_row[i] = o
		_touched[k] = i
		o += ReplayFormat.UNIT_BYTES
	if n < _touched.size():
		_touched[n] = -1
	o = _offset(frame)
	n = bytes.decode_u16(o + 12)
	o += ReplayFormat.UNITS_OFFSET
	for k: int in n:
		var i: int = bytes.decode_u16(o)
		var q: int = _next_row[i]
		if q >= 0 and (bytes[o + 7] & ReplayFormat.ENEMY_BIT) != 0 and (bytes[q + 7] & ReplayFormat.ENEMY_BIT) == 0 and ((bytes[o + 7] ^ bytes[q + 7]) & ReplayFormat.TYPE_MASK) == 0:
			_turned_at[i] = float(frame + 1) * clip.frame_seconds
			if with_particles:
				particles.burst(Vector3(ReplayFormat.place(bytes.decode_u16(q + 2)), 0.6, ReplayFormat.place(bytes.decode_u16(q + 4))), particles.config.conversion_particle_color, config.particles_per_conversion, 2.5)
		o += ReplayFormat.UNIT_BYTES


func _show_units(blend: float, at: float) -> void:
	var bytes: PackedByteArray = clip.bytes
	var o: int = _offset(_frame)
	var n: int = bytes.decode_u16(o + 12)
	o += ReplayFormat.UNITS_OFFSET
	_count.fill(0)
	var ally: Color = _crowd.config.ally_color
	for k: int in n:
		var i: int = bytes.decode_u16(o)
		var kind: int = bytes[o + 7]
		var ty: int = kind & ReplayFormat.TYPE_MASK
		var x: float = ReplayFormat.place(bytes.decode_u16(o + 2))
		var z: float = ReplayFormat.place(bytes.decode_u16(o + 4))
		var y: float = float(bytes[o + 6]) / ReplayFormat.HEIGHT_SCALE
		var size: float = float(bytes[o + 9]) / ReplayFormat.SIZE_SCALE
		var look: Vector2 = ReplayFormat.facing(bytes[o + 8])
		var q: int = _next_row[i]
		if q >= 0 and (bytes[q + 7] & ReplayFormat.TYPE_MASK) == ty:
			var nx: float = ReplayFormat.place(bytes.decode_u16(q + 2))
			var nz: float = ReplayFormat.place(bytes.decode_u16(q + 4))
			if absf(nx - x) + absf(nz - z) < MAX_JUMP:
				x = lerpf(x, nx, blend)
				z = lerpf(z, nz, blend)
				y = lerpf(y, float(bytes[q + 6]) / ReplayFormat.HEIGHT_SCALE, blend)
				size = lerpf(size, float(bytes[q + 9]) / ReplayFormat.SIZE_SCALE, blend)
				var next_look: Vector2 = look.lerp(ReplayFormat.facing(bytes[q + 8]), blend)
				if next_look.length_squared() > 0.01:
					look = next_look.normalized()
		elif q < 0:
			# Gone in the next frame: shrinks away.
			size *= 1.0 - blend
		o += ReplayFormat.UNIT_BYTES
		var enemy: bool = (kind & ReplayFormat.ENEMY_BIT) != 0
		var code: float = 2.0 * float((kind >> 3) & 3)
		var color: Color = ally
		var flash: float = 0.0
		if enemy:
			code += 1.0
			color = _crowd.type_color(ty)
			if (kind & ReplayFormat.HUNTER_BIT) != 0 and _crowd.hunter_config != null:
				code += 128.0
				color = _crowd.hunter_config.color
		else:
			var left: float = 1.0 - (at - _turned_at[i]) / config.conversion_seconds
			if left > 0.0 and left <= 1.0:
				# The purple drains away, like in the game.
				code += left * 0.98
				flash = left * 0.6
		if (kind & ReplayFormat.ELITE_BIT) != 0:
			code += 8.0
		var buffer: PackedFloat32Array = _buffers[ty]
		var b: int = _count[ty] * FLOATS_PER_INSTANCE
		_count[ty] += 1
		buffer[b] = size
		buffer[b + 3] = x
		buffer[b + 5] = size
		buffer[b + 7] = y
		buffer[b + 10] = size
		buffer[b + 11] = z
		buffer[b + 12] = color.r
		buffer[b + 13] = color.g
		buffer[b + 14] = color.b
		buffer[b + 15] = flash
		buffer[b + 16] = fposmod(float(i) * 0.618, 1.0)
		buffer[b + 17] = code
		buffer[b + 18] = look.x
		buffer[b + 19] = look.y
	for ty: int in _multimeshes.size():
		_multimeshes[ty].visible_instance_count = _count[ty]
		if _count[ty] > 0:
			_multimeshes[ty].buffer = _buffers[ty]


func _show_guardian(blend: float) -> void:
	var bytes: PackedByteArray = clip.bytes
	var a: int = _offset(_frame)
	var b: int = _offset(_frame + 1)
	var from: Vector3 = Vector3(ReplayFormat.place(bytes.decode_u16(a + 4)), 0.0, ReplayFormat.place(bytes.decode_u16(a + 6)))
	var to: Vector3 = Vector3(ReplayFormat.place(bytes.decode_u16(b + 4)), 0.0, ReplayFormat.place(bytes.decode_u16(b + 6)))
	_guardian.position = from.lerp(to, blend) if from.distance_to(to) < MAX_JUMP else from
	var stepped: float = maxf(time - _guardian_time, 0.0)
	_guardian_time = time
	_guardian_look.walk(_guardian.position, stepped, Guardian.STEP_LENGTH, _guardian_speed)
	var look: Vector2 = ReplayFormat.facing(bytes[a + 8]).lerp(ReplayFormat.facing(bytes[b + 8]), blend)
	if look.length_squared() > 0.01:
		_guardian_body.rotation.y = atan2(-look.x, -look.y)
	var radius: float = lerpf(float(bytes[a + 10]), float(bytes[b + 10]), blend) / ReplayFormat.AURA_SCALE
	RoomLight.set_lamp(_guardian.position, radius)
	for node: Node3D in _aura:
		node.scale = Vector3(radius / _aura_base, 1.0, radius / _aura_base)
	for material: ShaderMaterial in _materials:
		for pass_material: ShaderMaterial in [material, material.next_pass as ShaderMaterial]:
			if pass_material != null:
				pass_material.set_shader_parameter(CrowdManager.PARAM_GUARDIAN_POSITION, _guardian.position)
				pass_material.set_shader_parameter(CrowdManager.PARAM_AURA_RADIUS, radius)


func _show_models(blend: float) -> void:
	var bytes: PackedByteArray = clip.bytes
	var a: int = _offset(_frame)
	var b: int = _offset(_frame + 1)
	var count: int = bytes[a + 9]
	var next_count: int = bytes[b + 9]
	var stepped: float = maxf(time - _models_time, 0.0)
	_models_time = time
	var copies: int = 0
	for k: int in _models.size():
		var node: MeshInstance3D = _models[k]
		node.visible = k < count
		if k >= count:
			continue
		var o: int = a + ReplayFormat.HEADER_BYTES + k * ReplayFormat.MODEL_BYTES
		var q: int = b + ReplayFormat.HEADER_BYTES + k * ReplayFormat.MODEL_BYTES
		var at: Vector3 = _model_place(o)
		var look: Vector2 = ReplayFormat.facing(bytes[o + 6])
		if k < next_count and bytes[q] == bytes[o] and at.distance_to(_model_place(q)) < MAX_JUMP:
			at = at.lerp(_model_place(q), blend)
			look = look.lerp(ReplayFormat.facing(bytes[q + 6]), blend)
		var kind: int = bytes[o]
		var golden: bool = (bytes[o + 7] & ReplayFormat.GOLDEN_BIT) != 0
		var size: float = float(bytes[o + 7] & 127) / ReplayFormat.SIZE_SCALE
		node.mesh = config.models[kind].mesh
		var model_look: ModelLook = _golden_looks[kind] if golden else _model_looks[kind]
		node.material_override = model_look.material
		if not config.models[kind].copy_colors.is_empty():
			var paints: Array[ModelLook] = _golden_copies if golden else _copies
			node.material_override = paints[copies % paints.size()].material
			copies += 1
		if config.models[kind].rig != null:
			model_look.walk(at, stepped, BOSS_STRIDE, BOSS_SPEED)
		node.position = at
		node.rotation = Vector3(0.0, atan2(-look.x, -look.y), deg_to_rad(config.models[kind].tilt_degrees))
		node.scale = Vector3.ONE * size


func _model_place(o: int) -> Vector3:
	return Vector3(ReplayFormat.place(clip.bytes.decode_u16(o + 1)), float(clip.bytes[o + 5]) / ReplayFormat.HEIGHT_SCALE - ReplayFormat.MODEL_DEPTH, ReplayFormat.place(clip.bytes.decode_u16(o + 3)))


## The camera follows the Guardian and the place of the conversions, comes closer until the
## peak and turns slowly.
func _place_camera(at: float) -> void:
	var u: float = at / maxf(clip.seconds(), 0.01)
	var wanted: Vector3 = _guardian.position.lerp(Vector3(clip.center.x, 0.0, clip.center.z), FOCUS_ON_CENTER)
	_focus = wanted if not _focus.is_finite() else _focus.lerp(wanted, 0.08)
	var near: float = smoothstep(0.0, 1.0, clampf(at / maxf(clip.peak_time(), 0.01), 0.0, 1.0))
	var distance: float = lerpf(config.distance_start, config.distance_peak, near)
	var yaw: float = deg_to_rad(config.turn_degrees) * (u - 0.5)
	var pitch: float = deg_to_rad(config.pitch_degrees)
	var out: Vector3 = Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * distance
	camera.position = _focus + out
	camera.look_at(_focus + Vector3(0.0, LOOK_HEIGHT, 0.0))


func _build_units() -> void:
	for ty: int in _crowd.unit_types.size():
		var unit: UnitData = _crowd.unit_types[ty]
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		# The arena behind the menu is still drawn: the light models keep the triangles down.
		mm.mesh = unit.mesh_simple if unit.mesh_simple != null else unit.mesh
		mm.instance_count = _crowd.unit_capacity()
		mm.visible_instance_count = 0
		mm.custom_aabb = AABB(Vector3(-45.0, -1.0, -45.0), Vector3(90.0, 12.0, 90.0))
		var buffer: PackedFloat32Array = PackedFloat32Array()
		buffer.resize(_crowd.unit_capacity() * FLOATS_PER_INSTANCE)
		buffer.fill(0.0)
		var material: ShaderMaterial = _crowd.copy_unit_material(ty)
		var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
		node.name = "Units_%s" % unit.id
		node.multimesh = mm
		node.material_override = material
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		_multimeshes.append(mm)
		_materials.append(material)
		_buffers.append(buffer)
	_count.resize(_multimeshes.size())


func _build_models() -> void:
	for model: ReplayModel in config.models:
		_model_looks.append(ModelLook.new(model.material, model.rig))
		var golden: ModelLook = ModelLook.new(model.material, model.rig)
		Boss.wear_gold(golden, model.ally_color)
		_golden_looks.append(golden)
		for paint: Color in model.copy_colors:
			var copy: ModelLook = ModelLook.new(model.material)
			copy.set_copy_color(paint)
			_copies.append(copy)
			var golden_copy: ModelLook = ModelLook.new(model.material)
			golden_copy.set_copy_color(paint)
			Boss.wear_gold(golden_copy, model.ally_color)
			_golden_copies.append(golden_copy)
	for k: int in ReplayFormat.MAX_MODELS:
		var node: MeshInstance3D = MeshInstance3D.new()
		node.name = "Model%d" % k
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.visible = false
		add_child(node)
		_models.append(node)


func _build_guardian(guardian: Guardian) -> void:
	_guardian = Node3D.new()
	_guardian.name = "Guardian"
	add_child(_guardian)
	var parts: Array[MeshInstance3D] = guardian.picture_parts()
	_guardian_body = parts[0]
	_guardian_look = ModelLook.new(parts[0].material_override as ShaderMaterial, guardian.data.rig)
	_guardian_look.wear([parts[0]] as Array[GeometryInstance3D])
	_guardian_speed = guardian.data.move_speed
	for part: MeshInstance3D in parts:
		_guardian.add_child(part)
		if part != parts[0]:
			_aura.append(part)
	_aura_base = guardian.aura_radius()
