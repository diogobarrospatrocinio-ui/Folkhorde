class_name FollowCamera
extends Camera3D
## Top-down camera tilted ~55°, following a target with exponential smoothing.
## With a CameraConfig, set_legion_force() moves target_zoom along the config's curve
## (dynamic zoom, design section 3); zoom_distance always eases toward target_zoom.

@export var target: Node3D
## Dynamic zoom settings. Overrides min_zoom, max_zoom and zoom_sharpness when set.
@export var config: CameraConfig
@export_range(30.0, 89.0, 0.5, "suffix:°") var tilt_degrees: float = 55.0
## Current distance from the focus point along the view direction (metres).
@export_range(4.0, 80.0, 0.1, "suffix:m") var zoom_distance: float = 18.0
## Distance the camera eases toward. Change this, not zoom_distance, from gameplay.
@export_range(4.0, 80.0, 0.1, "suffix:m") var target_zoom: float = 18.0
@export_range(4.0, 80.0, 0.1, "suffix:m") var min_zoom: float = 10.0
@export_range(4.0, 80.0, 0.1, "suffix:m") var max_zoom: float = 40.0
## Higher = snappier follow. Frame-rate independent.
@export_range(0.5, 30.0, 0.1) var follow_sharpness: float = 6.0
@export_range(0.5, 30.0, 0.1) var zoom_sharpness: float = 3.0

var _focus: Vector3 = Vector3.ZERO


func _ready() -> void:
	# Moved every rendered frame from the target's interpolated transform.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if config != null:
		min_zoom = minf(config.near_distance, config.far_distance)
		max_zoom = maxf(config.near_distance, config.far_distance)
		zoom_sharpness = config.zoom_sharpness
		target_zoom = config.distance_for_force(0)
	rotation = Vector3(-deg_to_rad(tilt_degrees), 0.0, 0.0)
	snap_to_target()


func _process(delta: float) -> void:
	follow(delta)


## Moves the camera one step toward the target. Public so tests can drive it.
func follow(delta: float) -> void:
	target_zoom = clampf(target_zoom, min_zoom, max_zoom)
	zoom_distance = lerpf(zoom_distance, target_zoom, 1.0 - exp(-zoom_sharpness * delta))
	if target != null:
		_focus = _focus.lerp(_target_point(), 1.0 - exp(-follow_sharpness * delta))
	_apply_transform()


func snap_to_target() -> void:
	zoom_distance = clampf(target_zoom, min_zoom, max_zoom)
	if target != null:
		_focus = _target_point()
	_apply_transform()


func set_target_zoom(distance: float) -> void:
	target_zoom = clampf(distance, min_zoom, max_zoom)


## Dynamic zoom: the camera eases toward the distance for this Legion Force.
func set_legion_force(force: int) -> void:
	if config != null:
		set_target_zoom(config.distance_for_force(force))


func focus_point() -> Vector3:
	return _focus


func _target_point() -> Vector3:
	var point: Vector3 = target.get_global_transform_interpolated().origin
	return Vector3(point.x, 0.0, point.z)


func _apply_transform() -> void:
	var tilt: float = deg_to_rad(tilt_degrees)
	rotation = Vector3(-tilt, 0.0, 0.0)
	global_position = _focus + Vector3(0.0, sin(tilt), cos(tilt)) * zoom_distance
