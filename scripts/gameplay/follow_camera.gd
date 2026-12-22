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

## Shake and pull-back settings (JuiceConfig). Without one, the defaults below apply.
var juice: JuiceConfig
## 0..1; add_trauma raises it, it decays by JuiceConfig.shake_decay per real second.
var trauma: float = 0.0

var _focus: Vector3 = Vector3.ZERO
var _shake_time: float = 0.0
var _shake_seed: Vector3 = Vector3.ZERO
var _pull_extra: float = 0.0
var _pull_left: float = 0.0
var _pull_total: float = 1.0


func _ready() -> void:
	# Moved every rendered frame from the target's interpolated transform.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if config != null:
		min_zoom = minf(config.near_distance, config.far_distance)
		max_zoom = maxf(config.near_distance, config.far_distance)
		zoom_sharpness = config.zoom_sharpness
		target_zoom = config.distance_for_force(0)
	rotation = Vector3(-deg_to_rad(tilt_degrees), 0.0, 0.0)
	# Keeps working during the boss cinematic (the tree is paused then).
	process_mode = Node.PROCESS_MODE_ALWAYS
	snap_to_target()


func _process(delta: float) -> void:
	# Unscaled time: effects keep their speed during slow motion and pauses.
	var real: float = minf(TimeScaleController.unscaled(delta), 0.1)
	follow(real)


## Screen shake: adds [param amount] of trauma (0..1, capped at 1).
func add_trauma(amount: float) -> void:
	if amount <= 0.0:
		return
	if trauma <= 0.0:
		var rng: RandomNumberGenerator = GameState.rng_cosmetic
		_shake_seed = Vector3(rng.randf() * 100.0, rng.randf() * 100.0, rng.randf() * 100.0)
	trauma = minf(trauma + amount, 1.0)


## Extra distance for [param seconds]: eases out quickly, holds, then eases back.
func pull_back(extra: float, seconds: float) -> void:
	_pull_extra = maxf(extra, _pull_extra if _pull_left > 0.0 else 0.0)
	_pull_total = maxf(seconds, 0.05)
	_pull_left = _pull_total


func pull_back_amount() -> float:
	if _pull_left <= 0.0:
		return 0.0
	var u: float = 1.0 - _pull_left / _pull_total
	return _pull_extra * smoothstep(0.0, 0.2, u) * (1.0 - smoothstep(0.55, 1.0, u))


## 1, or what the option "reduced shake" leaves of it.
func shake_factor() -> float:
	if not Settings.reduced_shake:
		return 1.0
	return juice.reduced_shake_factor if juice != null else 0.2


func shake_offset() -> Vector3:
	if trauma <= 0.0:
		return Vector3.ZERO
	var amount: float = trauma * trauma * (juice.shake_max_offset if juice != null else 0.7) * shake_factor()
	var f: float = (juice.shake_frequency if juice != null else 22.0) * _shake_time
	var x: float = sin(f * 1.0 + _shake_seed.x) * 0.6 + sin(f * 2.3 + _shake_seed.y) * 0.4
	var y: float = sin(f * 1.3 + _shake_seed.y) * 0.6 + sin(f * 2.9 + _shake_seed.z) * 0.4
	return Vector3(x * amount, y * amount, 0.0)


## Moves the camera one step toward the target (real seconds). Public so tests can drive it.
func follow(delta: float) -> void:
	if trauma > 0.0:
		_shake_time += delta
		trauma = maxf(trauma - (juice.shake_decay if juice != null else 1.4) * delta, 0.0)
	if _pull_left > 0.0:
		_pull_left = maxf(_pull_left - delta, 0.0)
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
	var roll: float = 0.0
	if trauma > 0.0:
		var max_roll: float = deg_to_rad(juice.shake_max_roll if juice != null else 2.5)
		max_roll *= shake_factor()
		roll = sin((juice.shake_frequency if juice != null else 22.0) * _shake_time * 0.9 + _shake_seed.z) * max_roll * trauma * trauma
	rotation = Vector3(-tilt, 0.0, roll)
	var distance: float = zoom_distance + pull_back_amount()
	global_position = _focus + Vector3(0.0, sin(tilt), cos(tilt)) * distance + global_basis * shake_offset()
