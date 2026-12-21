class_name GuardianAutoAttack
extends Node3D
## TEMPORARY weak basic attack (Etapa 2): every basic_attack_interval seconds the Guardian
## hits the nearest enemy within basic_attack_range. The Zarabatana replaces it in Etapa 4.
## The shot is shown as a short line flash taken from a small pool.

const TRACER_POOL_SIZE: int = 6
const TRACER_SECONDS: float = 0.08
const TRACER_THICKNESS: float = 0.06
const SHOT_HEIGHT: float = 1.2

var crowd: CrowdManager

var _cooldown: float = 0.0
var _tracers: Array[MeshInstance3D] = []
var _tracer_time: PackedFloat32Array = PackedFloat32Array()
var _next_tracer: int = 0

@onready var _guardian: Guardian = get_parent() as Guardian


func _ready() -> void:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(1.0, 0.9, 0.5)
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = Vector3(TRACER_THICKNESS, TRACER_THICKNESS, 1.0)
	mesh.material = material
	_tracer_time.resize(TRACER_POOL_SIZE)
	for k: int in TRACER_POOL_SIZE:
		var tracer: MeshInstance3D = MeshInstance3D.new()
		tracer.mesh = mesh
		tracer.top_level = true
		tracer.visible = false
		tracer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tracer.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(tracer)
		_tracers.append(tracer)
		_tracer_time[k] = 0.0


func _physics_process(delta: float) -> void:
	if crowd == null or _guardian == null or _guardian.data == null:
		return
	_cooldown -= delta
	if _cooldown > 0.0:
		return
	var data: GuardianData = _guardian.data
	var from: Vector3 = _guardian.global_position
	var target: int = crowd.get_nearest(from, CrowdManager.TEAM_ENEMY, data.basic_attack_range)
	if target < 0:
		return
	_cooldown = data.basic_attack_interval
	var hit_at: Vector3 = crowd.get_unit_position(target)
	crowd.damage_unit(target, data.basic_attack_damage * _guardian.damage_multiplier(), CrowdManager.TEAM_ALLY)
	_show_tracer(from + Vector3(0.0, SHOT_HEIGHT, 0.0), hit_at)


func _process(delta: float) -> void:
	for k: int in TRACER_POOL_SIZE:
		if _tracer_time[k] > 0.0:
			_tracer_time[k] -= delta
			if _tracer_time[k] <= 0.0:
				_tracers[k].visible = false


func _show_tracer(from: Vector3, to: Vector3) -> void:
	var length: float = from.distance_to(to)
	if length < 0.01:
		return
	var tracer: MeshInstance3D = _tracers[_next_tracer]
	_tracer_time[_next_tracer] = TRACER_SECONDS
	_next_tracer = (_next_tracer + 1) % TRACER_POOL_SIZE
	var mid: Vector3 = (from + to) * 0.5
	var basis_z: Vector3 = (to - from) / length
	var up: Vector3 = Vector3.UP if absf(basis_z.y) < 0.99 else Vector3.RIGHT
	var basis_x: Vector3 = up.cross(basis_z).normalized()
	var basis_y: Vector3 = basis_z.cross(basis_x)
	tracer.global_transform = Transform3D(Basis(basis_x, basis_y, basis_z * length), mid)
	tracer.visible = true
