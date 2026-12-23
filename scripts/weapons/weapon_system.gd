class_name WeaponSystem
extends Node3D
## The Guardian's weapons (up to LevelUpConfig.weapon_slots), replacing the Etapa 2 basic
## attack. Owns the pooled weapon effects: dart tracers and the Borduna spin ring.

const TRACER_POOL_SIZE: int = 24
const TRACER_SECONDS: float = 0.08
const TRACER_THICKNESS: float = 0.06
const SPIN_SECONDS: float = 0.28
const SPIN_HEIGHT: float = 0.6

var crowd: CrowdManager
## Pooled floating numbers for the weapons' hits (Main sets it; null = no numbers).
var damage_numbers: DamageNumbers
## Fire trails and waves on the ground (Main sets it; null = none).
var ground_effects: GroundEffects
var runtimes: Array[WeaponRuntime] = []

var _tracers: Array[MeshInstance3D] = []
var _tracer_time: PackedFloat32Array = PackedFloat32Array()
var _next_tracer: int = 0
var _spin_ring: MeshInstance3D
var _spin_time: float = 0.0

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
	var ring_material: StandardMaterial3D = StandardMaterial3D.new()
	ring_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring_material.albedo_color = Color(1.0, 0.75, 0.4, 0.8)
	var ring: TorusMesh = TorusMesh.new()
	ring.inner_radius = 0.85
	ring.outer_radius = 1.0
	ring.rings = 32
	ring.ring_segments = 4
	ring.material = ring_material
	_spin_ring = MeshInstance3D.new()
	_spin_ring.name = "SpinRing"
	_spin_ring.mesh = ring
	_spin_ring.visible = false
	_spin_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_spin_ring.position = Vector3(0.0, SPIN_HEIGHT, 0.0)
	add_child(_spin_ring)


func _physics_process(delta: float) -> void:
	if crowd == null or _guardian == null or _guardian.is_dead():
		return
	var tp: int = PerfProbe.begin()
	for runtime: WeaponRuntime in runtimes:
		runtime.tick(delta, self)
	PerfProbe.finish(PerfProbe.Slot.WEAPONS, tp)


func _process(delta: float) -> void:
	var tp: int = PerfProbe.begin()
	for k: int in TRACER_POOL_SIZE:
		if _tracer_time[k] > 0.0:
			_tracer_time[k] -= delta
			if _tracer_time[k] <= 0.0:
				_tracers[k].visible = false
	if _spin_time > 0.0:
		_spin_time -= delta
		_spin_ring.rotation.y += delta * 18.0
		_spin_ring.visible = _spin_time > 0.0
	PerfProbe.finish(PerfProbe.Slot.WEAPON_VISUALS, tp)


## Adds the weapon (if there is room is checked by the caller) or changes its level.
func set_weapon_level(weapon: WeaponData, level: int) -> void:
	var runtime: WeaponRuntime = find_runtime(weapon.id)
	if runtime == null:
		runtime = weapon.create_runtime()
		if runtime == null:
			push_error("WeaponSystem: %s has no runtime" % weapon.id)
			return
		runtimes.append(runtime)
	runtime.set_level(level)


## An evolution: the new weapon takes the place of the old one.
func replace_weapon(old_id: StringName, weapon: WeaponData) -> void:
	var runtime: WeaponRuntime = weapon.create_runtime()
	if runtime == null:
		push_error("WeaponSystem: %s has no runtime" % weapon.id)
		return
	runtime.set_level(1)
	var old: WeaponRuntime = find_runtime(old_id)
	if old == null:
		runtimes.append(runtime)
		return
	old.stop(self)
	runtimes[runtimes.find(old)] = runtime


func find_runtime(weapon_id: StringName) -> WeaponRuntime:
	for runtime: WeaponRuntime in runtimes:
		if runtime.data.id == weapon_id:
			return runtime
	return null


func weapon_level(weapon_id: StringName) -> int:
	var runtime: WeaponRuntime = find_runtime(weapon_id)
	return runtime.level if runtime != null else 0


func clear_weapons() -> void:
	runtimes.clear()


func guardian_position() -> Vector3:
	return _guardian.global_position


func aura_radius() -> float:
	return _guardian.aura_radius()


## The Guardian's own damage multiplier (Fury).
func damage_multiplier() -> float:
	return _guardian.damage_multiplier()


## The Guardian makes the movement of a weapon that has just gone off.
func show_motion(weapon: WeaponData) -> void:
	_guardian.play_motion(weapon.motion)


## A weapon hit on a common enemy: damage plus a floating number.
func hit_enemy(target: int, amount: float) -> void:
	if damage_numbers != null and crowd.is_alive(target):
		var p: Vector3 = crowd.get_unit_position(target)
		damage_numbers.show_number(Vector3(p.x, crowd.get_unit_top(target) + 0.3, p.z), amount)
	crowd.damage_unit(target, amount, CrowdManager.TEAM_ALLY)


## The hostile boss if its body is within [param reach] of [param from], else null.
func boss_in_reach(from: Vector3, reach: float) -> Boss:
	var boss: Boss = crowd.boss if crowd != null else null
	if boss == null or not boss.is_hostile():
		return null
	return boss if boss.edge_distance(from) <= reach else null


## A weapon hit on the part of the boss nearest to the Guardian (the boss shows its own
## number). Returns the place hit.
func hit_boss(boss: Boss, amount: float) -> Vector3:
	var part: int = boss.nearest_part(guardian_position())
	var at: Vector3 = boss.parts[part]
	boss.hit_part(part, amount)
	return at


func show_tracer(from: Vector3, to: Vector3) -> void:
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


func show_spin(radius: float) -> void:
	_spin_ring.scale = Vector3(radius, 1.0, radius)
	_spin_time = SPIN_SECONDS
	_spin_ring.visible = true


func is_spin_visible() -> bool:
	return _spin_ring.visible
