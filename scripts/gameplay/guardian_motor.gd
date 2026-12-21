class_name GuardianMotor
extends RefCounted
## Pure movement math for the Guardian (no nodes), so it can be unit tested.


## Returns the new horizontal velocity after one step.
## [param input] is the move vector from Input.get_vector (length 0..1).
## [param speed_multiplier] scales the top speed (Fúria do Último Guardião).
static func step_velocity(velocity: Vector3, input: Vector2, data: GuardianData, delta: float, speed_multiplier: float = 1.0) -> Vector3:
	var current: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	var clamped_input: Vector2 = input.limit_length(1.0)
	if clamped_input.is_zero_approx():
		return current.move_toward(Vector3.ZERO, data.deceleration * delta)
	var desired: Vector3 = Vector3(clamped_input.x, 0.0, clamped_input.y) * data.move_speed * speed_multiplier
	return current.move_toward(desired, data.acceleration * delta)


## Keeps a position inside the square arena (centred on the origin), on the ground plane.
static func clamp_to_arena(position: Vector3, arena_half_size: float, body_radius: float) -> Vector3:
	var limit: float = maxf(arena_half_size - body_radius, 0.0)
	return Vector3(clampf(position.x, -limit, limit), 0.0, clampf(position.z, -limit, limit))


## Yaw (radians) that makes a node's forward (-Z) point along [param direction].
static func yaw_for_direction(direction: Vector3) -> float:
	return atan2(-direction.x, -direction.z)
