class_name RoomLight
extends RefCounted
## The light of the bedroom (assets/brinquedos/shaders/night.gdshaderinc): the lamp of the sock,
## how close the morning is and the sun in the window. The numbers are global shader parameters
## (project.godot), so that every toy, piece of furniture and the rug share one light.

const LAMP: StringName = &"night_lamp"
const LAMP_RADIUS: StringName = &"night_lamp_radius"
const LAMP_COLOR: StringName = &"night_lamp_color"
const DAWN: StringName = &"night_dawn"
const SUN: StringName = &"night_sun"
## Candlelight: the colour of the lamp when nothing special happens.
const CANDLE: Color = Color(1.0, 0.74, 0.4)
## Materials of the portraits in the menus: a plain light, no window and no lamp.
const PARAM_STUDIO: StringName = &"studio"


static func set_lamp(at: Vector3, radius: float, color: Color = CANDLE) -> void:
	RenderingServer.global_shader_parameter_set(LAMP, at)
	RenderingServer.global_shader_parameter_set(LAMP_RADIUS, radius)
	RenderingServer.global_shader_parameter_set(LAMP_COLOR, Vector3(color.r, color.g, color.b))


## [param dawn]: 0 = midnight, 1 = the last wave. [param sun]: 1 = the sun is in the window.
static func set_hour(dawn: float, sun: float) -> void:
	RenderingServer.global_shader_parameter_set(DAWN, dawn)
	RenderingServer.global_shader_parameter_set(SUN, sun)


## Plain light for the pictures of the menus (the material and its outline).
static func studio(material: ShaderMaterial) -> void:
	var next: ShaderMaterial = material
	while next != null:
		next.set_shader_parameter(PARAM_STUDIO, 1.0)
		next = next.next_pass as ShaderMaterial
