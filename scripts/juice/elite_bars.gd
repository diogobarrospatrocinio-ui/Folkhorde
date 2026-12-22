class_name EliteBars
extends Node3D
## Hp bars over every living enemy elite (design section 8: "barra de vida própria"). One
## MultiMesh of EliteConfig.hp_bar_pool camera-facing quads, written in bulk each frame
## while elites live. No node per elite.

const FLOATS_PER_INSTANCE: int = 16
const SHADER: Shader = preload("res://assets/shaders/elite_bar.gdshader")

var crowd: CrowdManager

var _pool: int = 0
var _buffer: PackedFloat32Array
var _multimesh: MultiMesh
var _elites: PackedInt32Array = PackedInt32Array()
var _shown: int = 0


func setup(value: CrowdManager) -> void:
	crowd = value
	var ec: EliteConfig = crowd.elite_config if crowd != null and crowd.elite_config != null else EliteConfig.new()
	_pool = ec.hp_bar_pool
	_elites.resize(_pool)
	_buffer = PackedFloat32Array()
	_buffer.resize(_pool * FLOATS_PER_INSTANCE)
	_buffer.fill(0.0)
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter(&"fill_color", ec.hp_bar_color)
	material.set_shader_parameter(&"back_color", ec.hp_bar_back_color)
	material.render_priority = 5
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(ec.hp_bar_width, ec.hp_bar_height)
	quad.material = material
	_multimesh = MultiMesh.new()
	_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_multimesh.use_custom_data = true
	_multimesh.mesh = quad
	_multimesh.instance_count = _pool
	_multimesh.visible_instance_count = 0
	_multimesh.custom_aabb = AABB(Vector3(-40.0, -2.0, -40.0), Vector3(80.0, 20.0, 80.0))
	_multimesh.buffer = _buffer
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.name = "EliteHpBars"
	instance.multimesh = _multimesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(instance)


func shown_count() -> int:
	return _shown


func _process(_delta: float) -> void:
	if crowd == null or _multimesh == null:
		return
	var boss: Boss = crowd.boss
	var boss_parts: int = boss.parts.size() if boss != null and is_instance_valid(boss) and boss.is_hostile() and boss.has_part_bars() else 0
	if crowd.enemy_elite_count <= 0 and boss_parts <= 1:
		if _shown > 0:
			_shown = 0
			_multimesh.visible_instance_count = 0
		return
	var tp: int = PerfProbe.begin()
	var gap: float = crowd.elite_config.hp_bar_gap if crowd.elite_config != null else 0.5
	var count: int = crowd.list_enemy_elites(_elites)
	for k: int in count:
		var i: int = _elites[k]
		var p: Vector3 = crowd.get_unit_position(i)
		var top: float = crowd.get_unit_top(i)
		var o: int = k * FLOATS_PER_INSTANCE
		_buffer[o + 0] = 1.0
		_buffer[o + 3] = p.x
		_buffer[o + 5] = 1.0
		_buffer[o + 7] = top
		_buffer[o + 10] = 1.0
		_buffer[o + 11] = p.z
		_buffer[o + 12] = clampf(crowd.get_hp(i) / maxf(crowd.get_max_hp(i), 0.001), 0.0, 1.0)
		_buffer[o + 13] = crowd.get_body_radius(i) + gap
	# Cauldrons of the Cuca: a bar over each one still standing.
	for part: int in range(1, boss_parts):
		var fraction: float = boss.part_hp_fraction(part)
		if fraction < 0.0 or count >= _pool:
			continue
		var at: Vector3 = boss.parts[part]
		var o2: int = count * FLOATS_PER_INSTANCE
		_buffer[o2 + 0] = 1.0
		_buffer[o2 + 3] = at.x
		_buffer[o2 + 5] = 1.0
		_buffer[o2 + 7] = at.y + boss.part_radius[part] * 2.2
		_buffer[o2 + 10] = 1.0
		_buffer[o2 + 11] = at.z
		_buffer[o2 + 12] = fraction
		_buffer[o2 + 13] = gap
		count += 1
	_shown = count
	_multimesh.visible_instance_count = count
	_multimesh.buffer = _buffer
	PerfProbe.finish(PerfProbe.Slot.EFFECTS, tp)
