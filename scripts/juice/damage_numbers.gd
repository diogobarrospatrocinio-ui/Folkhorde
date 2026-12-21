class_name DamageNumbers
extends Node3D
## Pooled floating damage numbers (design section 12.5) for the Guardian's weapons and boss
## hits: a fixed ring of Label3D nodes created once and reused (the oldest is taken when all
## are busy). Off when Settings.show_damage_numbers is false.

@export var config: JuiceConfig

## Numbers shown (tests).
var shown_total: int = 0

var _labels: Array[Label3D] = []
var _time: PackedFloat32Array = PackedFloat32Array()
var _origin: PackedVector3Array = PackedVector3Array()
var _next: int = 0
var _active: int = 0


func _ready() -> void:
	if config == null:
		config = JuiceConfig.new()
	var n: int = config.damage_number_pool
	_time.resize(n)
	_time.fill(0.0)
	_origin.resize(n)
	for k: int in n:
		var label: Label3D = Label3D.new()
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.fixed_size = true
		label.pixel_size = 0.0012
		label.font_size = config.damage_number_font_size
		label.outline_size = 8
		label.modulate = config.damage_number_color
		label.outline_modulate = Color(0.1, 0.05, 0.0, 1.0)
		label.render_priority = 10
		label.outline_render_priority = 9
		label.top_level = true
		label.visible = false
		label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		label.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(label)
		_labels.append(label)


## Shows [param amount] rising from [param at]. Returns false when numbers are off.
func show_number(at: Vector3, amount: float, color: Color = Color(0, 0, 0, 0)) -> bool:
	if not Settings.show_damage_numbers or _labels.is_empty() or amount <= 0.0:
		return false
	var k: int = _next
	_next = (_next + 1) % _labels.size()
	if _time[k] <= 0.0:
		_active += 1
	var label: Label3D = _labels[k]
	var jitter: Vector3 = Vector3(GameState.rng_cosmetic.randf_range(-0.3, 0.3), 0.0, GameState.rng_cosmetic.randf_range(-0.3, 0.3))
	_origin[k] = at + jitter
	_time[k] = config.damage_number_seconds
	label.text = str(roundi(amount)) if amount >= 1.0 else "%.1f" % amount
	label.modulate = color if color.a > 0.0 else config.damage_number_color
	label.global_position = _origin[k]
	label.visible = true
	shown_total += 1
	return true


func active_count() -> int:
	return _active


func _process(delta: float) -> void:
	if _active == 0:
		return
	var tp: int = PerfProbe.begin()
	var total: float = config.damage_number_seconds
	for k: int in _labels.size():
		if _time[k] <= 0.0:
			continue
		_time[k] -= delta
		var label: Label3D = _labels[k]
		if _time[k] <= 0.0:
			label.visible = false
			_active -= 1
			continue
		var u: float = 1.0 - _time[k] / total
		label.global_position = _origin[k] + Vector3(0.0, config.damage_number_rise * u, 0.0)
		var c: Color = label.modulate
		c.a = 1.0 - u * u
		label.modulate = c
	PerfProbe.finish(PerfProbe.Slot.EFFECTS, tp)
