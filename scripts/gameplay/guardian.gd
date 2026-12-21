class_name Guardian
extends CharacterBody3D
## The player's Guardian. Placeholder capsule; all numbers come from GuardianData.

const MIN_FACING_SPEED: float = 0.15

@export var data: GuardianData

## Half the arena side, set by Main from the ArenaData. INF means "no limit".
var arena_half_size: float = INF
var hp: float = 0.0

@onready var _visual: Node3D = $Visual
@onready var _aura: MeshInstance3D = $Aura
@onready var _aura_ring: MeshInstance3D = $AuraRing


func _ready() -> void:
	if data == null:
		push_error("Guardian: no GuardianData assigned")
		set_physics_process(false)
		return
	hp = data.max_hp
	_apply_aura_radius(data.aura_radius)


func _physics_process(delta: float) -> void:
	var input: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = GuardianMotor.step_velocity(velocity, input, data, delta)
	move_and_slide()
	if is_finite(arena_half_size):
		global_position = GuardianMotor.clamp_to_arena(global_position, arena_half_size, data.body_radius)
	var horizontal: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	if horizontal.length() > MIN_FACING_SPEED:
		var target_yaw: float = GuardianMotor.yaw_for_direction(horizontal)
		_visual.rotation.y = rotate_toward(_visual.rotation.y, target_yaw, data.turn_speed * delta)


func facing_yaw() -> float:
	return _visual.rotation.y


func aura_radius() -> float:
	return data.aura_radius


func _apply_aura_radius(radius: float) -> void:
	var disc: CylinderMesh = _aura.mesh as CylinderMesh
	if disc != null:
		disc.top_radius = radius
		disc.bottom_radius = radius
	var ring: TorusMesh = _aura_ring.mesh as TorusMesh
	if ring != null:
		var thickness: float = ring.outer_radius - ring.inner_radius
		ring.outer_radius = radius
		ring.inner_radius = maxf(radius - thickness, 0.0)
