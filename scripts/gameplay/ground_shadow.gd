class_name GroundShadow
extends MeshInstance3D
## The soft dark disc under a unique toy (Guardian, boss, box, altar): no real shadows anywhere.

const SHADER: Shader = preload("res://assets/brinquedos/shaders/glow.gdshader")
const HEIGHT: float = 0.025
const STRENGTH: float = 0.7

static var _material: ShaderMaterial


static func make(size: Vector2) -> GroundShadow:
	var shadow: GroundShadow = GroundShadow.new()
	shadow.name = "Shadow"
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = size
	shadow.mesh = plane
	shadow.material_override = paint()
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shadow.position.y = HEIGHT
	return shadow


static func paint() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = SHADER
		_material.render_priority = 1
		_material.set_shader_parameter(&"strength", STRENGTH)
	return _material
