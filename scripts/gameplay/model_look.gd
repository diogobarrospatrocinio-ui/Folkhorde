class_name ModelLook
extends RefCounted
## The look of one unique character (Guardian, boss, cauldron): its own copies of the prop
## material and of the outline, plus the walk that the shader animates (no skeletons).

const PARAM_WALK_PHASE: StringName = &"walk_phase"
const PARAM_WALK_AMOUNT: StringName = &"walk_amount"
const PARAM_FLASH: StringName = &"flash"
const PARAM_TINT_COLOR: StringName = &"tint_color"
const PARAM_TINT_AMOUNT: StringName = &"tint_amount"
const PARAM_EYE_COLOR: StringName = &"eye_color"
const PARAM_EYE_GLOW: StringName = &"eye_glow"
const PARAM_AURA_COLOR: StringName = &"aura_color"
const PARAM_AURA_AMOUNT: StringName = &"aura_amount"
const PARAM_OUTLINE_COLOR: StringName = &"outline_color"
const PARAM_FIRE_COLOR: StringName = &"fire_color"
const PARAM_FIRE_COLOR_AMOUNT: StringName = &"fire_color_amount"
## A longer jump in one frame is a teleport, not a walk.
const MAX_STEP: float = 2.0

var material: ShaderMaterial
var outline: ShaderMaterial

var _last: Vector3 = Vector3.INF
var _phase: float = 0.0
var _amount: float = 0.0


func _init(base: ShaderMaterial) -> void:
	material = base.duplicate() as ShaderMaterial
	outline = material.next_pass.duplicate() as ShaderMaterial if material.next_pass != null else null
	material.next_pass = outline


func wear(nodes: Array[GeometryInstance3D]) -> void:
	for node: GeometryInstance3D in nodes:
		node.material_override = material
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Moves the legs by the ground the character covered. [param stride] = metres per step.
func walk(position: Vector3, delta: float, stride: float, full_speed: float) -> void:
	if delta <= 0.0:
		return
	var moved: float = Vector2(position.x - _last.x, position.z - _last.z).length() if _last.is_finite() else 0.0
	_last = position
	if moved > MAX_STEP:
		moved = 0.0
	_phase = fmod(_phase + moved / maxf(stride, 0.01) * PI, TAU)
	_amount = move_toward(_amount, clampf(moved / delta / maxf(full_speed, 0.01), 0.0, 1.0), delta * 6.0)
	for pass_material: ShaderMaterial in [material, outline]:
		if pass_material != null:
			pass_material.set_shader_parameter(PARAM_WALK_PHASE, _phase)
			pass_material.set_shader_parameter(PARAM_WALK_AMOUNT, _amount)


func set_flash(amount: float) -> void:
	material.set_shader_parameter(PARAM_FLASH, amount)


## Pours a team colour over the paint.
func set_tint(color: Color, amount: float) -> void:
	material.set_shader_parameter(PARAM_TINT_COLOR, color)
	material.set_shader_parameter(PARAM_TINT_AMOUNT, amount)


func set_fire(color: Color, amount: float) -> void:
	material.set_shader_parameter(PARAM_FIRE_COLOR, color)
	material.set_shader_parameter(PARAM_FIRE_COLOR_AMOUNT, amount)


func set_eyes(color: Color, glow: float) -> void:
	material.set_shader_parameter(PARAM_EYE_COLOR, color)
	material.set_shader_parameter(PARAM_EYE_GLOW, glow)


func set_aura(color: Color, amount: float) -> void:
	material.set_shader_parameter(PARAM_AURA_COLOR, color)
	material.set_shader_parameter(PARAM_AURA_AMOUNT, amount)


func set_outline_color(color: Color) -> void:
	if outline != null:
		outline.set_shader_parameter(PARAM_OUTLINE_COLOR, color)
