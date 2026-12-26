class_name ModelLook
extends RefCounted
## The look of one unique character (Guardian, boss, cauldron): its own copies of the prop
## material and of the outline and, if it has a rig, its walk, poses and movements
## (CharacterPose; no skeleton nodes).

const PARAM_RIGGED: StringName = &"rigged"
const PARAM_BONES: StringName = &"bones"
const PARAM_FLASH: StringName = &"flash"
const PARAM_TINT_COLOR: StringName = &"tint_color"
const PARAM_TINT_AMOUNT: StringName = &"tint_amount"
const PARAM_TINT_PURPLE_ONLY: StringName = &"tint_purple_only"
const PARAM_COPY_COLOR: StringName = &"copy_color"
const PARAM_EYE_COLOR: StringName = &"eye_color"
const PARAM_EYE_GLOW: StringName = &"eye_glow"
const PARAM_AURA_COLOR: StringName = &"aura_color"
const PARAM_AURA_AMOUNT: StringName = &"aura_amount"
const PARAM_OUTLINE_COLOR: StringName = &"outline_color"
const PARAM_OUTLINE_WIDTH: StringName = &"outline_width"
const PARAM_FIRE_COLOR: StringName = &"fire_color"
const PARAM_FIRE_COLOR_AMOUNT: StringName = &"fire_color_amount"
## A longer jump in one frame is a teleport, not a walk.
const MAX_STEP: float = 2.0

var material: ShaderMaterial
var outline: ShaderMaterial
## How it moves; null for a thing without a rig (altars, cauldrons).
var pose: CharacterPose

var _last: Vector3 = Vector3.INF
var _phase: float = 0.0
var _amount: float = 0.0


func _init(base: ShaderMaterial, rig: RigData = null) -> void:
	material = base.duplicate() as ShaderMaterial
	outline = material.next_pass.duplicate() as ShaderMaterial if material.next_pass != null else null
	material.next_pass = outline
	if rig != null:
		pose = rig.create_pose()
		_set_both(PARAM_RIGGED, 1.0)
		_set_both(PARAM_BONES, pose.matrices)


func _set_both(parameter: StringName, value: Variant) -> void:
	material.set_shader_parameter(parameter, value)
	if outline != null:
		outline.set_shader_parameter(parameter, value)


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
	step(delta)


## Steps taken so far, in radians (half a turn per step).
func steps() -> float:
	return _phase


## One frame of the poses without covering ground (entrances, portraits, a fall).
func step(delta: float) -> void:
	if pose == null:
		return
	pose.step(delta, _phase, _amount)
	_set_both(PARAM_BONES, pose.matrices)


## The body looks at the camera while it rests: [param yaw] = how far the camera is to the side
## of its front (radians).
func look_aside(yaw: float) -> void:
	if pose != null:
		pose.camera_yaw = yaw


## A short movement of the rig: a blow, a howl, a hit taken.
func play(id: StringName) -> void:
	if pose != null:
		pose.play(id)


## Keeps part of a pose (wind-up, fall) until it is told otherwise.
func hold(id: StringName, amount: float, seconds: float = 0.1) -> void:
	if pose != null:
		pose.hold(id, amount, seconds)


func set_flash(amount: float) -> void:
	material.set_shader_parameter(PARAM_FLASH, amount)


## Pours a team colour over the paint; [param purple_only]: only over the purple and magenta
## parts (a purified boss keeps its teeth, claws and tongue).
func set_tint(color: Color, amount: float, purple_only: bool = false) -> void:
	material.set_shader_parameter(PARAM_TINT_PURPLE_ONLY, 1.0 if purple_only else 0.0)
	material.set_shader_parameter(PARAM_TINT_COLOR, color)
	material.set_shader_parameter(PARAM_TINT_AMOUNT, amount)


## Paint of one copy of something modelled in white.
func set_copy_color(color: Color) -> void:
	material.set_shader_parameter(PARAM_COPY_COLOR, Vector3(color.r, color.g, color.b))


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


## Metres on the ground seen from close.
func set_outline_width(width: float) -> void:
	if outline != null:
		outline.set_shader_parameter(PARAM_OUTLINE_WIDTH, width)


## Patches on the body of the Common sock, from the leg up.
func set_patches(count: int, colors: PackedColorArray) -> void:
	material.set_shader_parameter(&"patches", float(count))
	if colors.size() > 1:
		material.set_shader_parameter(&"patch_low", colors[0])
		material.set_shader_parameter(&"patch_high", colors[1])


## Holes of the knitting closed with golden thread (0 = all open, 1 = none left).
func set_mended(part: float) -> void:
	material.set_shader_parameter(&"mended", part)
