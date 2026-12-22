class_name LightBeam
extends MeshInstance3D
## A column of light that marks a place from afar (altars, Elite Dourada).

const SHADER: Shader = preload("res://assets/shaders/light_beam.gdshader")
const SIDES: int = 12


static func make(color: Color, radius: float, height: float, strength: float = 0.5) -> LightBeam:
	var beam: LightBeam = LightBeam.new()
	beam.name = "LightBeam"
	var tube: CylinderMesh = CylinderMesh.new()
	tube.top_radius = radius
	tube.bottom_radius = radius
	tube.height = height
	tube.radial_segments = SIDES
	tube.rings = 1
	tube.cap_top = false
	tube.cap_bottom = false
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter(&"beam_color", color)
	material.set_shader_parameter(&"strength", strength)
	tube.material = material
	beam.mesh = tube
	beam.position.y = height * 0.5
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return beam
