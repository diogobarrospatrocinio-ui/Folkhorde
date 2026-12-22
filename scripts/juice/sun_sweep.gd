class_name SunSweep
extends Node3D
## The victory (design section 8): the first light of the morning sweeps the arena and every
## enemy that it touches turns golden. Main starts it after the Cuca falls.

signal finished(turned: int)

const SHADER: Shader = preload("res://assets/shaders/sun_sweep.gdshader")
const PARAM_FRONT: StringName = &"front"
const PARAM_DIRECTION: StringName = &"direction"
const PARAM_FADE: StringName = &"fade"
const FADE_SECONDS: float = 1.6
## The light starts and ends this far beyond the border of the arena.
const BEYOND: float = 6.0

var crowd: CrowdManager
var lighting: LightingConfig
var turned: int = 0

var _plane: MeshInstance3D
var _material: ShaderMaterial
var _half: float = 30.0
var _time: float = -1.0
var _sweeping: bool = false


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.render_priority = 7
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2.ONE
	plane.material = _material
	_plane = MeshInstance3D.new()
	_plane.name = "Light"
	_plane.mesh = plane
	_plane.position.y = 0.15
	_plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_plane.visible = false
	add_child(_plane)


func start(crowd_manager: CrowdManager, config: LightingConfig, half_size: float) -> void:
	crowd = crowd_manager
	lighting = config
	_half = half_size
	turned = 0
	_time = 0.0
	_sweeping = true
	_plane.scale = Vector3(half_size * 2.0 + 30.0, 1.0, half_size * 2.0 + 30.0)
	_material.set_shader_parameter(PARAM_DIRECTION, _direction())
	_material.set_shader_parameter(PARAM_FADE, 1.0)
	_material.set_shader_parameter(PARAM_FRONT, front())
	_plane.visible = true


func is_sweeping() -> bool:
	return _sweeping


## Where the light has got to, in metres along its direction.
func front() -> float:
	var reach: float = _half * (absf(_direction().x) + absf(_direction().y)) + BEYOND
	return lerpf(-reach, reach, clampf(_time / lighting.sweep_seconds, 0.0, 1.0))


func _direction() -> Vector2:
	return lighting.sweep_direction.normalized()


func _physics_process(delta: float) -> void:
	if _time < 0.0:
		return
	_time += delta
	if _sweeping:
		turned += crowd.purify_lit(_direction(), front())
		_material.set_shader_parameter(PARAM_FRONT, front())
		if _time >= lighting.sweep_seconds:
			_sweeping = false
			finished.emit(turned)
		return
	var fade: float = 1.0 - (_time - lighting.sweep_seconds) / FADE_SECONDS
	_material.set_shader_parameter(PARAM_FADE, maxf(fade, 0.0))
	if fade <= 0.0:
		_time = -1.0
		_plane.visible = false
