class_name GroundEffects
extends Node3D
## Pooled zones on the ground (footprints, fire trails, acid...), CLAUDE.md section 6: fixed
## arrays and one MultiMesh, never a node per zone. Each zone looks for the units standing in
## it through the crowd grid every GroundEffectData.tick_interval seconds. The shader fades
## the zones, so the CPU only writes a row when a zone appears or disappears.

const FLOATS_PER_INSTANCE: int = 20
const SHADER: Shader = preload("res://assets/shaders/ground_effect.gdshader")
const HEIGHT: float = 0.05
const PARAM_NOW: StringName = &"now"

@export_range(16, 1024, 1) var pool_size: int = 320

var crowd: CrowdManager
var guardian: Guardian
## Totals (tests, run log).
var spawned_total: int = 0
var hits_total: int = 0

var _clock: float = 0.0
var _datas: Array[GroundEffectData] = []
## Active zones per (kind, team): kind * 2 + team.
var _kind_count: PackedInt32Array = PackedInt32Array()
# --- Pool arrays (index = zone) ---
var _kind: PackedInt32Array
var _team: PackedByteArray
var _at: PackedVector3Array
var _radius: PackedFloat32Array
var _ends: PackedFloat32Array
var _next_tick: PackedFloat32Array
var _power: PackedFloat32Array
## CrowdManager.Source of what lit it: the damage is counted for the weapon that left it.
var _source: PackedInt32Array
## Row of WeaponLedger each zone counts for (-1 = none).
var _ledger: PackedInt32Array
var _status_mult: PackedFloat32Array
var _extra_root: PackedFloat32Array
var _hits_left: PackedInt32Array
# --- Compact list of active zones and stack of free ones ---
var _active: PackedInt32Array
var _active_count: int = 0
var _free: PackedInt32Array
var _free_count: int = 0

var _found: PackedInt32Array = PackedInt32Array()
var _buffer: PackedFloat32Array
var _dirty: bool = false
var _multimesh: MultiMesh
var _material: ShaderMaterial


func _ready() -> void:
	# After the crowd's tick (priority 10): the grid is fresh.
	process_physics_priority = 11
	var n: int = pool_size
	_kind = PackedInt32Array()
	_kind.resize(n)
	_hits_left = _kind.duplicate()
	_active = _kind.duplicate()
	_free = _kind.duplicate()
	for k: int in n:
		_free[k] = n - 1 - k
	_free_count = n
	_team = PackedByteArray()
	_team.resize(n)
	_at = PackedVector3Array()
	_at.resize(n)
	_radius = PackedFloat32Array()
	_radius.resize(n)
	_ends = _radius.duplicate()
	_next_tick = _radius.duplicate()
	_power = _radius.duplicate()
	_source.resize(_radius.size())
	_ledger.resize(_radius.size())
	_status_mult = _radius.duplicate()
	_extra_root = _radius.duplicate()
	_buffer = PackedFloat32Array()
	_buffer.resize(n * FLOATS_PER_INSTANCE)
	_buffer.fill(0.0)
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	var mesh: PlaneMesh = PlaneMesh.new()
	mesh.size = Vector2(2.0, 2.0)
	mesh.material = _material
	_multimesh = MultiMesh.new()
	_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_multimesh.use_colors = true
	_multimesh.use_custom_data = true
	_multimesh.mesh = mesh
	_multimesh.instance_count = n
	_multimesh.custom_aabb = AABB(Vector3(-40.0, -2.0, -40.0), Vector3(80.0, 8.0, 80.0))
	_multimesh.buffer = _buffer
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.name = "Zones"
	instance.multimesh = _multimesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(instance)


func setup(crowd_manager: CrowdManager, guardian_node: Guardian) -> void:
	crowd = crowd_manager
	guardian = guardian_node
	if crowd != null:
		crowd.ground_effects = self
		if _found.size() != crowd.unit_capacity():
			_found.resize(crowd.unit_capacity())


## Creates a zone owned by [param team]. [param power] multiplies its damage,
## [param radius_mult] its size, [param status_mult] the length of its statuses, and
## [param extra_root] adds seconds of root. Returns false if the pool or the kind is full.
func spawn(effect: GroundEffectData, at: Vector3, team: int, power: float = 1.0, radius_mult: float = 1.0, status_mult: float = 1.0, extra_root: float = 0.0, lifetime_mult: float = 1.0) -> bool:
	if effect == null or _free_count == 0:
		return false
	var kind: int = _kind_of(effect)
	if _kind_count[kind * 2 + team] >= effect.max_active:
		return false
	_free_count -= 1
	var z: int = _free[_free_count]
	_active[_active_count] = z
	_active_count += 1
	_kind_count[kind * 2 + team] += 1
	_kind[z] = kind
	_team[z] = team
	_at[z] = Vector3(at.x, HEIGHT, at.z)
	_radius[z] = effect.radius * radius_mult
	var lifetime: float = effect.lifetime * lifetime_mult
	_ends[z] = _clock + lifetime
	# Spread the first checks so many zones never look at the grid on the same tick.
	_next_tick[z] = _clock + effect.tick_interval * fposmod(float(z) * 0.618, 1.0)
	if not effect.affects_units() and extra_root <= 0.0:
		_next_tick[z] = INF
	_power[z] = power
	_source[z] = crowd.damage_source if crowd != null else 0
	_ledger[z] = crowd.dealt_to if crowd != null else -1
	_status_mult[z] = status_mult
	_extra_root[z] = extra_root
	_hits_left[z] = effect.max_hits if effect.max_hits > 0 else -1
	spawned_total += 1
	var o: int = z * FLOATS_PER_INSTANCE
	var r: float = _radius[z]
	# The flame of a drip of wax always points up on the screen.
	var yaw: float = float(z) * 2.399963 if effect.look != GroundEffectData.Look.WAX else 0.0
	var color: Color = effect.ally_color if team == CrowdManager.TEAM_ALLY else effect.enemy_color
	_buffer[o + 0] = cos(yaw) * r
	_buffer[o + 1] = 0.0
	_buffer[o + 2] = sin(yaw) * r
	_buffer[o + 3] = at.x
	_buffer[o + 4] = 0.0
	_buffer[o + 5] = r
	_buffer[o + 6] = 0.0
	_buffer[o + 7] = HEIGHT + float(z % 16) * 0.002
	_buffer[o + 8] = -sin(yaw) * r
	_buffer[o + 9] = 0.0
	_buffer[o + 10] = cos(yaw) * r
	_buffer[o + 11] = at.z
	_buffer[o + 12] = color.r
	_buffer[o + 13] = color.g
	_buffer[o + 14] = color.b
	_buffer[o + 15] = 1.0
	_buffer[o + 16] = _clock
	_buffer[o + 17] = lifetime
	_buffer[o + 18] = float(effect.look)
	_buffer[o + 19] = fposmod(float(z) * 0.37, 1.0)
	_dirty = true
	return true


## An enemy zone that burns the Guardian covers this place (test robot).
func hurts_guardian_at(at: Vector3) -> bool:
	for k: int in _active_count:
		var z: int = _active[k]
		if _team[z] == CrowdManager.TEAM_ENEMY and _datas[_kind[z]].guardian_damage > 0.0:
			if Vector2(at.x - _at[z].x, at.z - _at[z].z).length() <= _radius[z] + 0.3:
				return true
	return false


func active_count() -> int:
	return _active_count


## Zones of one kind owned by [param team] (tests).
func count_of(effect: GroundEffectData, team: int) -> int:
	var kind: int = _datas.find(effect)
	return _kind_count[kind * 2 + team] if kind >= 0 else 0


## Removes every zone (end of a wave). [param team] -1 = both teams.
func clear(team: int = -1) -> void:
	var k: int = _active_count - 1
	while k >= 0:
		if team < 0 or _team[_active[k]] == team:
			_remove(k)
		k -= 1


## Tempo Parado: the zones of the enemies hurt nobody.
var enemies_frozen: bool = false


func _physics_process(delta: float) -> void:
	var tp: int = PerfProbe.begin()
	step(delta)
	PerfProbe.finish(PerfProbe.Slot.GROUND, tp)


## One tick. Public so tests can drive it.
func step(delta: float) -> void:
	# Starts again whenever the ground is clean: the shader gets the times as half floats,
	# which are too coarse for a clock late in a run.
	_clock = _clock + delta if _active_count > 0 else 0.0
	var k: int = _active_count - 1
	while k >= 0:
		var z: int = _active[k]
		if _clock >= _ends[z]:
			_remove(k)
		elif _clock >= _next_tick[z]:
			_next_tick[z] = _clock + _datas[_kind[z]].tick_interval
			if crowd != null and not (enemies_frozen and _team[z] == CrowdManager.TEAM_ENEMY):
				_affect(z)
				if _hits_left[z] == 0:
					_remove(k)
		k = mini(k, _active_count) - 1


func _process(_delta: float) -> void:
	if _active_count > 0:
		_material.set_shader_parameter(PARAM_NOW, _clock)
	if _dirty:
		_dirty = false
		_multimesh.buffer = _buffer


## Applies the zone to the units of the other team standing in it.
func _affect(z: int) -> void:
	var effect: GroundEffectData = _datas[_kind[z]]
	var team: int = _team[z]
	var damage: float = effect.damage_per_second * effect.tick_interval * _power[z]
	var source_before: CrowdManager.Source = crowd.damage_source
	var ledger_before: int = crowd.dealt_to
	if team == CrowdManager.TEAM_ALLY:
		crowd.damage_source = _source[z] as CrowdManager.Source
		crowd.dealt_to = _ledger[z]
		if effect.burns():
			damage *= crowd.fire_damage
			crowd.damage_is_fire = true
	_affect_units(z, effect, team, damage)
	crowd.damage_is_fire = false
	crowd.damage_source = source_before
	crowd.dealt_to = ledger_before


func _affect_units(z: int, effect: GroundEffectData, team: int, damage: float) -> void:
	var other: int = CrowdManager.TEAM_ENEMY if team == CrowdManager.TEAM_ALLY else CrowdManager.TEAM_ALLY
	var at: Vector3 = _at[z]
	var radius: float = _radius[z]
	var confusion: float = effect.confusion_seconds * _status_mult[z]
	var root: float = (effect.root_seconds + _extra_root[z]) * _status_mult[z]
	var slow: float = effect.slow_seconds * _status_mult[z]
	var count: int = crowd.get_units_in_radius(at, radius, other, _found)
	for n: int in count:
		var j: int = _found[n]
		if not crowd.is_alive(j) or crowd.get_team(j) != other or crowd.is_flying(j):
			continue
		if effect.max_hits > 0 and crowd.status_left(j, CrowdManager.Status.CONFUSION) > 0.0:
			# A mark that is used up does not waste itself on someone already confused.
			continue
		hits_total += 1
		if confusion > 0.0:
			crowd.apply_status(j, CrowdManager.Status.CONFUSION, confusion)
		if root > 0.0:
			crowd.apply_status(j, CrowdManager.Status.ROOT, root)
		if slow > 0.0:
			crowd.apply_status(j, CrowdManager.Status.SLOW, slow)
		if damage > 0.0:
			if crowd.damage_source == CrowdManager.Source.WEAPON and team == CrowdManager.TEAM_ALLY:
				crowd.show_steady(j, damage)
			crowd.damage_unit(j, damage, team)
		if _hits_left[z] > 0:
			_hits_left[z] -= 1
			if _hits_left[z] == 0:
				return
	if team == CrowdManager.TEAM_ALLY:
		if damage > 0.0:
			crowd.damage_boss_at(at, radius, damage)
	elif effect.guardian_damage > 0.0 and guardian != null:
		var g: Vector3 = guardian.global_position
		if Vector2(g.x - at.x, g.z - at.z).length() <= radius:
			guardian.take_damage(effect.guardian_damage, effect.id)


func _remove(k: int) -> void:
	var z: int = _active[k]
	_kind_count[_kind[z] * 2 + _team[z]] -= 1
	_active_count -= 1
	_active[k] = _active[_active_count]
	_free[_free_count] = z
	_free_count += 1
	var o: int = z * FLOATS_PER_INSTANCE
	_buffer[o + 0] = 0.0
	_buffer[o + 2] = 0.0
	_buffer[o + 5] = 0.0
	_buffer[o + 8] = 0.0
	_buffer[o + 10] = 0.0
	_dirty = true


func _kind_of(effect: GroundEffectData) -> int:
	var kind: int = _datas.find(effect)
	if kind < 0:
		kind = _datas.size()
		_datas.append(effect)
		_kind_count.resize(_datas.size() * 2)
	return kind
