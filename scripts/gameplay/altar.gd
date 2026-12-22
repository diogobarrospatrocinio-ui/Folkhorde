class_name Altar
extends Node3D
## One altar on the map: its model, its circle with the work done, a column of light and a
## line of text. AltarSystem ticks it and runs its effect.

const MATERIAL: ShaderMaterial = preload("res://assets/models/bosses/cauldron_material.tres")
const RING_SHADER: Shader = preload("res://assets/shaders/altar_ring.gdshader")
const RING_HEIGHT: float = 0.035
const BEAM_HEIGHT: float = 9.0
const LABEL_HEIGHT: float = 3.1
const LABEL_SCALE: float = 0.012
## The model shrinks into the ground this fast once the altar is used.
const LEAVE_SECONDS: float = 0.6
const FLASH_SECONDS: float = 0.12

var data: AltarData
## Draw made when the altar was planned (chest prize, golden challenge elite), 0..1.
var roll: float = 0.0
## 0..1 of the work.
var progress: float = 0.0
var done: bool = false
## Price now (AltarSystem sets it).
var price: int = 0

var _ring: ShaderMaterial
var _look: ModelLook
var _model: MeshInstance3D
var _beam: LightBeam
var _label: Label3D
var _leaving: float = 0.0
var _pulse: float = 0.0


func build(altar: AltarData, cost: int) -> void:
	data = altar
	price = cost
	_look = ModelLook.new(MATERIAL)
	_look.set_outline_color(data.color)
	_model = MeshInstance3D.new()
	_model.mesh = data.mesh
	add_child(_model)
	_look.wear([_model] as Array[GeometryInstance3D])
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2.ONE * data.radius * 2.0
	_ring = ShaderMaterial.new()
	_ring.shader = RING_SHADER
	_ring.set_shader_parameter(&"ring_color", data.color)
	_ring.set_shader_parameter(&"radius_m", data.radius)
	plane.material = _ring
	var circle: MeshInstance3D = MeshInstance3D.new()
	circle.mesh = plane
	circle.position.y = RING_HEIGHT
	circle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(circle)
	_beam = LightBeam.make(data.color, 0.55, BEAM_HEIGHT)
	add_child(_beam)
	_label = Label3D.new()
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = true
	_label.pixel_size = LABEL_SCALE
	_label.font_size = 40
	_label.outline_size = 14
	_label.modulate = data.color.lerp(Color.WHITE, 0.45)
	_label.position.y = LABEL_HEIGHT
	add_child(_label)
	refresh_text("")


## [param note] replaces the hint for a while (missing Luz).
func refresh_text(note: String) -> void:
	var line: String = note if note != "" else tr(data.hint_key)
	if note == "" and price > 0:
		line = tr(&"ALTAR_PRICE") % [price, line]
	_label.text = "%s\n%s" % [tr(data.name_key), line]


## The Guardian and [param allies] of the horde work on it for [param delta] seconds.
func work(delta: float, inside: bool, allies: int) -> void:
	if done:
		return
	if inside:
		progress += delta * (1.0 + data.work_per_ally * float(allies)) / data.work_seconds
	else:
		progress -= delta * data.decay / data.work_seconds
	progress = clampf(progress, 0.0, 1.0)
	_ring.set_shader_parameter(&"progress", progress)
	if inside and data.work_per_ally > 0.0:
		# Being torn down: it shakes under the blows.
		_pulse += delta
		if _pulse >= 0.35:
			_pulse = 0.0
		_look.set_flash(clampf((FLASH_SECONDS - _pulse) / FLASH_SECONDS, 0.0, 1.0) * 0.6)


func finish() -> void:
	done = true
	_leaving = LEAVE_SECONDS
	_ring.set_shader_parameter(&"progress", 1.0)
	_label.visible = false


## False when it is gone and can be freed.
func leave(delta: float) -> bool:
	_leaving -= delta
	var left: float = clampf(_leaving / LEAVE_SECONDS, 0.0, 1.0)
	scale = Vector3.ONE * maxf(left, 0.01)
	return _leaving > 0.0
