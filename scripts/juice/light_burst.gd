class_name LightBurst
extends Node3D
## A column of light and a ring that opens on the ground: level-up, altars, a boss that joins
## the legion. A few reused nodes; it runs on real time, also behind the paused menus.

const POOL: int = 4
const RING_SHADER: Shader = preload("res://assets/shaders/light_ring.gdshader")
const PARAM_COLOR: StringName = &"ring_color"
const PARAM_PROGRESS: StringName = &"progress"
const BEAM_HEIGHT: float = 9.0
const BEAM_SHARE: float = 0.16
const BEAM_STRENGTH: float = 0.85

## Bursts shown (tests).
var bursts_total: int = 0

var _beams: Array[LightBeam] = []
var _rings: Array[MeshInstance3D] = []
var _age: PackedFloat32Array = PackedFloat32Array()
var _life: PackedFloat32Array = PackedFloat32Array()
var _radius: PackedFloat32Array = PackedFloat32Array()
var _next: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for k: int in POOL:
		var beam: LightBeam = LightBeam.make(Color.WHITE, 1.0, BEAM_HEIGHT, BEAM_STRENGTH)
		beam.visible = false
		add_child(beam)
		_beams.append(beam)
		var plane: PlaneMesh = PlaneMesh.new()
		plane.size = Vector2(2.0, 2.0)
		var material: ShaderMaterial = ShaderMaterial.new()
		material.shader = RING_SHADER
		# Under the marks of the attacks.
		material.render_priority = Strikes.PRIORITY
		plane.material = material
		var ring: MeshInstance3D = MeshInstance3D.new()
		ring.name = "Ring%d" % k
		ring.mesh = plane
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ring.visible = false
		add_child(ring)
		_rings.append(ring)
	_age.resize(POOL)
	_life.resize(POOL)
	_radius.resize(POOL)


func play(at: Vector3, color: Color, radius: float, seconds: float) -> void:
	bursts_total += 1
	var k: int = _next
	_next = (_next + 1) % POOL
	_age[k] = 0.0
	_life[k] = maxf(seconds, 0.05)
	_radius[k] = radius
	_beams[k].position = Vector3(at.x, BEAM_HEIGHT * 0.5, at.z)
	_rings[k].position = Vector3(at.x, 0.12, at.z)
	((_beams[k].mesh as CylinderMesh).material as ShaderMaterial).set_shader_parameter(&"beam_color", color)
	_ring_material(k).set_shader_parameter(PARAM_COLOR, color)
	_beams[k].visible = true
	_rings[k].visible = true
	_show(k)


func active_count() -> int:
	var total: int = 0
	for ring: MeshInstance3D in _rings:
		total += int(ring.visible)
	return total


func _process(delta: float) -> void:
	var dt: float = minf(TimeScaleController.unscaled(delta), 0.1)
	for k: int in POOL:
		if not _rings[k].visible:
			continue
		_age[k] += dt
		if _age[k] >= _life[k]:
			_rings[k].visible = false
			_beams[k].visible = false
		else:
			_show(k)


func _show(k: int) -> void:
	var u: float = _age[k] / _life[k]
	var open: float = 1.0 - pow(1.0 - u, 3.0)
	_rings[k].scale = Vector3(_radius[k] * open + 0.01, 1.0, _radius[k] * open + 0.01)
	_ring_material(k).set_shader_parameter(PARAM_PROGRESS, u)
	var width: float = _radius[k] * BEAM_SHARE * (1.0 - u) * (0.6 + 0.4 * open)
	_beams[k].scale = Vector3(width + 0.01, 1.0, width + 0.01)


func _ring_material(k: int) -> ShaderMaterial:
	return (_rings[k].mesh as PlaneMesh).material as ShaderMaterial
