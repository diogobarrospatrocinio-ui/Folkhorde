class_name GoldenElite
extends Node3D
## The column of light over a living Elite Dourada (design section 8). The elite itself is a
## common unit of the crowd with a flag; this node only follows it.

var crowd: CrowdManager
var config: EliteConfig

var _index: int = -1
var _beam: LightBeam


func setup(crowd_manager: CrowdManager) -> void:
	crowd = crowd_manager
	config = crowd.elite_config
	_beam = LightBeam.make(config.golden_color, 1.5, 14.0, 0.9)
	add_child(_beam)
	visible = false
	EventBus.golden_elite_appeared.connect(_on_appeared)


func is_active() -> bool:
	return _index >= 0 and crowd.is_golden(_index)


func place() -> Vector3:
	var p: Vector3 = crowd.get_unit_position(_index)
	return Vector3(p.x, 0.0, p.z)


func _process(_delta: float) -> void:
	if _index < 0:
		return
	if not is_active():
		_index = -1
		visible = false
		return
	visible = true
	global_position = place()


func _on_appeared(_unit_type: StringName, _position: Vector3) -> void:
	_index = crowd.find_golden()
