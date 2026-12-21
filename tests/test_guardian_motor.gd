extends UnitTest
## Guardian movement math (no nodes).

const DT: float = 1.0 / 60.0

var _data: GuardianData = preload("res://data/guardians/ibere.tres")


func _run(velocity: Vector3, input: Vector2, steps: int) -> Vector3:
	var v: Vector3 = velocity
	for i: int in steps:
		v = GuardianMotor.step_velocity(v, input, _data, DT)
	return v


func test_reaches_top_speed_and_never_exceeds_it() -> void:
	var v: Vector3 = Vector3.ZERO
	var max_speed: float = 0.0
	for i: int in 120:
		v = GuardianMotor.step_velocity(v, Vector2.RIGHT, _data, DT)
		max_speed = maxf(max_speed, v.length())
	assert_almost(v.length(), _data.move_speed, 0.001, "top speed")
	assert_true(max_speed <= _data.move_speed + 0.0001, "overshoot")
	assert_almost(v.y, 0.0, 0.0001, "vertical speed")


func test_accelerates_smoothly() -> void:
	var one_step: Vector3 = _run(Vector3.ZERO, Vector2.RIGHT, 1)
	assert_true(one_step.length() > 0.0, "does not start moving")
	assert_true(one_step.length() < _data.move_speed, "no acceleration (instant top speed)")


func test_all_eight_directions_have_same_top_speed() -> void:
	var directions: Array[Vector2] = [
		Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1),
		Vector2(1, 1).normalized(), Vector2(-1, 1).normalized(),
		Vector2(1, -1).normalized(), Vector2(-1, -1).normalized(),
	]
	for direction: Vector2 in directions:
		var v: Vector3 = _run(Vector3.ZERO, direction, 120)
		assert_almost(v.length(), _data.move_speed, 0.001, "speed toward %s" % direction)
		assert_almost(v.x / _data.move_speed, direction.x, 0.001, "x toward %s" % direction)
		assert_almost(v.z / _data.move_speed, direction.y, 0.001, "z toward %s" % direction)


func test_input_longer_than_one_is_limited() -> void:
	var v: Vector3 = _run(Vector3.ZERO, Vector2(1, 1), 120)
	assert_almost(v.length(), _data.move_speed, 0.001, "unnormalised input speed")


func test_decelerates_to_a_stop() -> void:
	var moving: Vector3 = Vector3(_data.move_speed, 0.0, 0.0)
	var after_one: Vector3 = _run(moving, Vector2.ZERO, 1)
	assert_true(after_one.length() < _data.move_speed and after_one.length() > 0.0, "smooth deceleration")
	assert_true(_run(moving, Vector2.ZERO, 60).is_zero_approx(), "stops within one second")


func test_clamp_to_arena() -> void:
	var clamped: Vector3 = GuardianMotor.clamp_to_arena(Vector3(40.0, 3.0, -50.0), 30.0, 0.5)
	assert_almost(clamped.x, 29.5, 0.0001, "clamped x")
	assert_almost(clamped.z, -29.5, 0.0001, "clamped z")
	assert_almost(clamped.y, 0.0, 0.0001, "kept on the ground")
	var inside: Vector3 = GuardianMotor.clamp_to_arena(Vector3(3.0, 0.0, 4.0), 30.0, 0.5)
	assert_eq(inside, Vector3(3.0, 0.0, 4.0), "inside position unchanged")


func test_yaw_points_forward_along_direction() -> void:
	var directions: Array[Vector3] = [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT, Vector3(1, 0, 1).normalized()]
	for direction: Vector3 in directions:
		var basis: Basis = Basis(Vector3.UP, GuardianMotor.yaw_for_direction(direction))
		var forward: Vector3 = -basis.z
		assert_true(forward.is_equal_approx(direction), "facing %s gave %s" % [direction, forward])
