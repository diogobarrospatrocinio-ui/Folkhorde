class_name ActionSystem
extends Node3D
## Runs the EffectActionData kinds (relics, tribe bonuses, Oferenda): sweeps, tornados,
## rains, area damage. Fixed pools of runs; the ghosts of a sweep are one MultiMesh per unit
## type and the tornados a few reused meshes. Everything goes through CrowdManager and
## GroundEffects queries.

const MAX_SWEEPS: int = 6
const MAX_TORNADOS: int = 4
const MAX_SCATTERS: int = 4
const MAX_GHOSTS: int = 96
const GHOST_SHADER: Shader = preload("res://assets/shaders/unit_ghost.gdshader")
const PARAM_GHOST_COLOR: StringName = &"ghost_color"
const PARAM_STRENGTH: StringName = &"strength"
const TORNADO_SHADER: Shader = preload("res://assets/shaders/tornado.gdshader")
const TORNADO_HEIGHT: float = 4.5
## Looks of a charge: metres between two clouds of dust, their depth and how long they last.
const DUST_SPACING: float = 2.0
const DUST_DEPTH: float = 4.5
const DUST_SECONDS: float = 0.75
const WIND_SECONDS: float = 0.35
const CLAWS_RADIUS: float = 1.7
const CLAWS_SECONDS: float = 0.5
## Leaves thrown by a tornado: seconds between two handfuls.
const LEAVES_INTERVAL: float = 0.09
const SPLASH_DROPS: int = 5


class SweepRun:
	extends RefCounted
	var data: SweepAction
	var origin: Vector3 = Vector3.ZERO
	var dir: Vector2 = Vector2.RIGHT
	var travelled: float = 0.0
	var trail_left: float = 0.0
	var damage: float = 0.0
	var power: float = 1.0
	var boss_hit: bool = false
	var serial: int = 0
	## Looks: metres already drawn with dust and with claws.
	var dust_at: float = 0.0
	var claws_at: float = 0.0


class TornadoRun:
	extends RefCounted
	var data: TornadoAction
	var at: Vector3 = Vector3.ZERO
	var time_left: float = 0.0
	var tick_left: float = 0.0
	var damage: float = 0.0
	## Looks: seconds to the next handful of leaves.
	var leaves_left: float = 0.0


class ScatterRun:
	extends RefCounted
	var data: ScatterAction
	var time: float = 0.0
	var done: int = 0
	var power: float = 1.0


var crowd: CrowdManager
var guardian: Guardian
var ground_effects: GroundEffects
var particles: ParticlePool
## Drawings of light (Main sets it; null = none).
var strikes: Strikes
## Free purification waves (Main sets it; null = none).
var conversion: ConversionSystem
## Multiplier of what is being started (the Oferenda sets it and puts it back to 1).
var offering_power: float = 1.0
## Who gets the damage of area_damage and zone (a Truque or a Badalada puts itself here).
var source: CrowdManager.Source = CrowdManager.Source.EFFECT
## Totals (tests, benchmark).
var sweeps_total: int = 0
var tornados_total: int = 0
var enemies_hit_total: int = 0

var _sweeps: Array[SweepRun] = []
var _tornados: Array[TornadoRun] = []
var _scatters: Array[ScatterRun] = []
## Timed modifiers running: id -> seconds left (TimedModifiersAction).
var _timed_left: Dictionary[StringName, float] = {}
var _found: PackedInt32Array = PackedInt32Array()
## Serial of the last sweep that hit each unit index (a sweep hits a unit once).
var _hit_serial: PackedInt32Array = PackedInt32Array()
var _next_serial: int = 1
var _ghosts: Array[MultiMesh] = []
var _ghost_nodes: Array[MultiMeshInstance3D] = []
var _ghost_materials: Array[ShaderMaterial] = []
var _tornado_nodes: Array[MeshInstance3D] = []


func _ready() -> void:
	# After the crowd and the ground effects.
	process_physics_priority = 12


func setup(crowd_manager: CrowdManager, guardian_node: Guardian, ground: GroundEffects, pool: ParticlePool) -> void:
	crowd = crowd_manager
	guardian = guardian_node
	ground_effects = ground
	particles = pool
	_found.resize(crowd.unit_capacity())
	_hit_serial.resize(crowd.unit_capacity())
	_hit_serial.fill(0)
	_build_visuals()


## [param amount] grown like the enemies' hp of this wave when [param follow] is true.
## While an Oferenda starts, also by its power.
func scaled(amount: float, follow: bool) -> float:
	return amount * offering_power * (crowd.enemy_hp_multiplier() if follow else 1.0)


func area_damage(at: Vector3, radius: float, damage: float, stun_seconds: float = 0.0, fire: bool = false) -> int:
	var source_before: CrowdManager.Source = crowd.damage_source
	var fire_before: bool = crowd.damage_is_fire
	crowd.damage_source = source
	crowd.damage_is_fire = fire
	var hit: int = _area_damage(at, radius, damage * (crowd.fire_damage if fire else 1.0), stun_seconds)
	crowd.damage_source = source_before
	crowd.damage_is_fire = fire_before
	return hit


func _area_damage(at: Vector3, radius: float, damage: float, stun_seconds: float) -> int:
	var count: int = crowd.get_units_in_radius(at, radius, CrowdManager.TEAM_ENEMY, _found)
	# Copy the hits first: a kill may set off another action that reuses the buffer.
	var targets: PackedInt32Array = _found.slice(0, count)
	for j: int in targets:
		if not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY:
			continue
		if stun_seconds > 0.0:
			crowd.apply_status(j, CrowdManager.Status.STUN, stun_seconds)
		if damage > 0.0:
			crowd.damage_unit(j, damage, CrowdManager.TEAM_ALLY)
	crowd.damage_boss_at(at, radius, damage)
	enemies_hit_total += count
	return count


func zone(effect: GroundEffectData, at: Vector3, power: float) -> bool:
	if ground_effects == null:
		return false
	var source_before: CrowdManager.Source = crowd.damage_source
	crowd.damage_source = source
	var made: bool = ground_effects.spawn(effect, at, CrowdManager.TEAM_ALLY, power)
	crowd.damage_source = source_before
	return made


func show_zone(visual: GroundEffectData, at: Vector3) -> void:
	if visual == null or ground_effects == null:
		return
	ground_effects.spawn(visual, at, CrowdManager.TEAM_ALLY)
	if visual.look == GroundEffectData.Look.FOREST:
		return
	if strikes != null:
		strikes.draw(Strikes.Kind.STAR, Vector3(at.x, Strikes.GROUND_HEIGHT, at.z), visual.radius * 0.75, visual.ally_color, strikes.config.star_seconds * 1.5)
	if particles != null:
		particles.burst(at + Vector3(0.0, 0.4, 0.0), visual.ally_color, SPLASH_DROPS, 2.0, 1.3, ParticlePool.Shape.DROP)


func status_all(status: CrowdManager.Status, seconds: float, damage: float) -> int:
	var count: int = crowd.living_units(CrowdManager.TEAM_ENEMY, _found)
	var targets: PackedInt32Array = _found.slice(0, count)
	for j: int in targets:
		crowd.apply_status(j, status, seconds * offering_power)
		if damage > 0.0:
			crowd.damage_unit(j, damage, CrowdManager.TEAM_ALLY)
	enemies_hit_total += count
	return count


func charge_together(unit: UnitData, at: Vector3, enemy_range: float) -> bool:
	if unit == null or not _enemy_within(at, enemy_range):
		return false
	return crowd.charge_all(crowd.type_index_of(unit.id), direction_to_enemies(at)) > 0


## Direction on the ground from [param at] to the nearest enemy or the boss; the way the
## Guardian looks when there is none.
func direction_to_enemies(at: Vector3) -> Vector2:
	var target: Vector3 = Vector3.INF
	var nearest: int = crowd.get_nearest(at, CrowdManager.TEAM_ENEMY, 60.0)
	if nearest >= 0:
		target = crowd.get_unit_position(nearest)
	if crowd.boss != null and crowd.boss.is_hostile():
		target = crowd.boss.parts[crowd.boss.nearest_part(at)]
	if target.is_finite():
		var d: Vector2 = Vector2(target.x - at.x, target.z - at.z)
		if d.length() > 0.1:
			return d.normalized()
	if guardian != null:
		var yaw: float = guardian.facing_yaw()
		return Vector2(-sin(yaw), -cos(yaw))
	return Vector2(0.0, -1.0)


func start_sweep(data: SweepAction, at: Vector3) -> bool:
	if _sweeps.size() >= MAX_SWEEPS:
		return false
	var run: SweepRun = SweepRun.new()
	run.data = data
	run.dir = direction_to_enemies(at)
	run.origin = at - Vector3(run.dir.x, 0.0, run.dir.y) * data.start_behind
	run.damage = scaled(data.damage, data.follows_enemy_hp)
	run.power = scaled(1.0, data.follows_enemy_hp)
	run.serial = _next_serial
	_next_serial += 1
	_sweeps.append(run)
	sweeps_total += 1
	return true


func start_tornado(data: TornadoAction, at: Vector3) -> bool:
	if _tornados.size() >= MAX_TORNADOS:
		return false
	var run: TornadoRun = TornadoRun.new()
	run.data = data
	run.at = Vector3(at.x, 0.0, at.z)
	run.time_left = data.seconds
	run.damage = scaled(data.damage_per_second, data.follows_enemy_hp) * data.tick_interval
	_tornados.append(run)
	tornados_total += 1
	return true


func start_scatter(data: ScatterAction, _at: Vector3) -> bool:
	if _scatters.size() >= MAX_SCATTERS or data.action == null:
		return false
	var run: ScatterRun = ScatterRun.new()
	run.data = data
	run.power = offering_power
	_scatters.append(run)
	return true


## Turns the modifiers of [param data] on for its seconds (or renews them) and grows the horde.
func start_timed_modifiers(data: TimedModifiersAction) -> void:
	_timed_left[data.id] = data.seconds
	GameState.stats.set_source(_timed_source(data.id), data.modifiers, 1.0, true)
	if not is_equal_approx(data.ally_size, 1.0):
		crowd.grow_allies(data.ally_size, data.seconds)


func is_timed_active(id: StringName) -> bool:
	return _timed_left.has(id)


## One Onda de Purificação without an elite. False if fewer than [param min_enemies] would
## be touched (the trigger tries again).
func free_purification(at: Vector3, min_enemies: int) -> bool:
	if conversion == null:
		return false
	var radius: float = crowd.elite_config.purification_radius if crowd.elite_config != null else 10.0
	if crowd.get_units_in_radius(at, radius, CrowdManager.TEAM_ENEMY, _found) < min_enemies:
		return false
	conversion.queue_wave(at)
	return true


func _timed_source(id: StringName) -> StringName:
	return StringName("timed:" + String(id))


func _end_timed(id: StringName) -> void:
	_timed_left.erase(id)
	GameState.stats.remove_source(_timed_source(id))


## Effects still running (tests, benchmark).
func running_count() -> int:
	return _sweeps.size() + _tornados.size() + _scatters.size()


func clear() -> void:
	_sweeps.clear()
	_tornados.clear()
	_scatters.clear()
	for id: StringName in _timed_left.keys():
		_end_timed(id)
	if crowd != null:
		crowd.grow_allies(1.0, 0.0)
	_hide_visuals()


func _physics_process(delta: float) -> void:
	if crowd == null:
		return
	var tp: int = PerfProbe.begin()
	step(delta)
	PerfProbe.finish(PerfProbe.Slot.ACTIONS, tp)


## One tick. Public so tests can drive it.
func step(delta: float) -> void:
	var source_before: CrowdManager.Source = crowd.damage_source
	crowd.damage_source = CrowdManager.Source.EFFECT
	if not _timed_left.is_empty():
		for id: StringName in _timed_left.keys():
			_timed_left[id] -= delta
			if _timed_left[id] <= 0.0:
				_end_timed(id)
	var k: int = _sweeps.size() - 1
	while k >= 0:
		if not _step_sweep(_sweeps[k], delta):
			_sweeps.remove_at(k)
		k -= 1
	k = _tornados.size() - 1
	while k >= 0:
		if not _step_tornado(_tornados[k], delta):
			_tornados.remove_at(k)
		k -= 1
	k = _scatters.size() - 1
	while k >= 0:
		if not _step_scatter(_scatters[k], delta):
			_scatters.remove_at(k)
		k -= 1
	crowd.damage_source = source_before


func _step_sweep(run: SweepRun, delta: float) -> bool:
	var data: SweepAction = run.data
	var step_length: float = data.speed * delta
	run.travelled += step_length
	var d3: Vector3 = Vector3(run.dir.x, 0.0, run.dir.y)
	var center: Vector3 = run.origin + d3 * run.travelled
	var half_depth: float = maxf(step_length, 1.2)
	var count: int = crowd.get_units_in_band(center, run.dir, data.width * 0.5, half_depth, CrowdManager.TEAM_ENEMY, _found)
	var targets: PackedInt32Array = _found.slice(0, count)
	for j: int in targets:
		if _hit_serial[j] == run.serial or not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY:
			continue
		_hit_serial[j] = run.serial
		enemies_hit_total += 1
		if data.stun_seconds > 0.0:
			crowd.apply_status(j, CrowdManager.Status.STUN, data.stun_seconds)
		crowd.damage_unit(j, run.damage, CrowdManager.TEAM_ALLY)
	if not run.boss_hit and crowd.boss != null and crowd.boss.is_hostile():
		var part: int = crowd.boss.nearest_part(center)
		var part_size: float = crowd.boss.part_radius[part]
		var b: Vector3 = crowd.boss.parts[part] - center
		var along: float = b.x * run.dir.x + b.z * run.dir.y
		var across: float = -b.x * run.dir.y + b.z * run.dir.x
		if crowd.boss.part_open[part] != 0 and absf(along) <= half_depth + part_size and absf(across) <= data.width * 0.5 + part_size:
			run.boss_hit = true
			crowd.boss.hit_part(part, run.damage)
	if data.trail != null:
		run.trail_left -= step_length
		if run.trail_left <= 0.0:
			run.trail_left += data.trail_spacing
			var side: Vector3 = Vector3(-run.dir.y, 0.0, run.dir.x)
			var spots: int = maxi(int(data.width / data.trail_spacing), 1)
			for s: int in spots:
				var offset: float = (float(s) + 0.5) / float(spots) - 0.5
				var spot: Vector3 = center + side * offset * data.width
				if absf(spot.x) <= crowd.arena_half_size() and absf(spot.z) <= crowd.arena_half_size():
					zone(data.trail, spot, run.power)
	return run.travelled < data.distance


func _step_tornado(run: TornadoRun, delta: float) -> bool:
	run.time_left -= delta
	run.tick_left -= delta
	var data: TornadoAction = run.data
	var nearest: int = crowd.get_nearest(run.at, CrowdManager.TEAM_ENEMY, 60.0) if data.drift_speed > 0.0 else -1
	if nearest >= 0:
		var p: Vector3 = crowd.get_unit_position(nearest)
		var to: Vector3 = Vector3(p.x - run.at.x, 0.0, p.z - run.at.z)
		if to.length() > data.radius * 0.5:
			run.at += to.normalized() * data.drift_speed * delta
	if run.tick_left <= 0.0:
		run.tick_left += data.tick_interval
		var count: int = crowd.get_units_in_radius(run.at, data.radius, CrowdManager.TEAM_ENEMY, _found)
		var targets: PackedInt32Array = _found.slice(0, count)
		for j: int in targets:
			if not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY:
				continue
			if not crowd.is_elite(j):
				crowd.pull_unit(j, run.at, data.tick_interval + 0.1, data.pull_speed)
			crowd.damage_unit(j, run.damage, CrowdManager.TEAM_ALLY)
		crowd.damage_boss_at(run.at, data.radius, run.damage)
		enemies_hit_total += count
	return run.time_left > 0.0


func _step_scatter(run: ScatterRun, delta: float) -> bool:
	run.time += delta
	offering_power = run.power
	var due: int = mini(int(float(run.data.count) * run.time / run.data.seconds), run.data.count)
	var center: Vector3 = guardian.global_position if guardian != null else Vector3.ZERO
	var rng: RandomNumberGenerator = GameState.rng_combat
	while run.done < due:
		run.done += 1
		var angle: float = rng.randf() * TAU
		var r: float = sqrt(rng.randf()) * run.data.radius
		var spot: Vector3 = center + Vector3(cos(angle) * r, 0.0, sin(angle) * r)
		run.data.action.run(self, spot, &"")
		_splash(run.data.action as GroundZoneAction, spot)
	offering_power = 1.0
	return run.done < run.data.count


## A drop of the rain bursts on the ground.
func _splash(action: GroundZoneAction, at: Vector3) -> void:
	if action == null or action.effect == null:
		return
	if particles != null:
		particles.burst(at + Vector3(0.0, 0.2, 0.0), action.effect.ally_color, SPLASH_DROPS, 2.5, 1.4, ParticlePool.Shape.DROP)
	if strikes != null:
		strikes.draw(Strikes.Kind.FLOWER, Vector3(at.x, Strikes.GROUND_HEIGHT, at.z), action.effect.radius, action.effect.ally_color, 0.4)


func _enemy_within(at: Vector3, distance: float) -> bool:
	if crowd.get_nearest(at, CrowdManager.TEAM_ENEMY, distance) >= 0:
		return true
	return crowd.boss != null and crowd.boss.is_hostile() and crowd.boss.edge_distance(at) <= distance


# ---------------------------------------------------------------------------
# Visuals
# ---------------------------------------------------------------------------

func _process(delta: float) -> void:
	if crowd == null:
		return
	_draw_ghosts()
	if strikes != null:
		for run: SweepRun in _sweeps:
			_draw_charge(run)
	if particles != null:
		for run: TornadoRun in _tornados:
			_throw_leaves(run, delta)
	for k: int in _tornado_nodes.size():
		var node: MeshInstance3D = _tornado_nodes[k]
		var shown: bool = k < _tornados.size()
		node.visible = shown
		if shown:
			var run: TornadoRun = _tornados[k]
			var grow: float = clampf((run.data.seconds - run.time_left) * 4.0, 0.05, 1.0) * clampf(run.time_left * 4.0, 0.05, 1.0)
			node.position = run.at + Vector3(0.0, TORNADO_HEIGHT * 0.5 * grow, 0.0)
			node.scale = Vector3(run.data.radius * 0.55, grow, run.data.radius * 0.55)


## Dust behind the hooves and claws in the ground; wind behind the wings.
func _draw_charge(run: SweepRun) -> void:
	var data: SweepAction = run.data
	var rng: RandomNumberGenerator = GameState.rng_cosmetic
	var d3: Vector3 = Vector3(run.dir.x, 0.0, run.dir.y)
	var side: Vector3 = Vector3(-run.dir.y, 0.0, run.dir.x)
	var flying: bool = data.ghost_unit != null and data.ghost_unit.flies
	while run.travelled - run.dust_at >= DUST_SPACING:
		run.dust_at += DUST_SPACING
		var center: Vector3 = run.origin + d3 * run.dust_at
		if flying:
			for n: int in 2:
				var tail: Vector3 = center + side * (rng.randf() - 0.5) * data.width + Vector3(0.0, data.ghost_unit.fly_height, 0.0)
				strikes.streak(tail - d3 * 6.0, tail, data.ghost_color.lightened(0.4), 0.4, WIND_SECONDS)
		elif _inside(center):
			strikes.dust(center - d3 * DUST_DEPTH * 0.5, run.dir, data.width * 1.15, DUST_DEPTH, data.ghost_color.lerp(Color(0.75, 0.66, 0.5), 0.5), DUST_SECONDS)
	while data.claws_spacing > 0.0 and run.travelled - run.claws_at >= data.claws_spacing:
		run.claws_at += data.claws_spacing
		var at: Vector3 = run.origin + d3 * run.claws_at + side * (rng.randf() - 0.5) * data.width * 0.9
		if _inside(at):
			strikes.draw(Strikes.Kind.CLAWS, at + Vector3(0.0, Strikes.GROUND_HEIGHT, 0.0), CLAWS_RADIUS, data.ghost_color, CLAWS_SECONDS, run.dir.rotated(rng.randf_range(-0.5, 0.5)))


func _inside(at: Vector3) -> bool:
	return absf(at.x) <= crowd.arena_half_size() and absf(at.z) <= crowd.arena_half_size()


## Leaves that fly around a tornado.
func _throw_leaves(run: TornadoRun, delta: float) -> void:
	run.leaves_left -= delta
	if run.leaves_left > 0.0:
		return
	run.leaves_left = LEAVES_INTERVAL
	var out: Vector2 = Vector2.from_angle(GameState.rng_cosmetic.randf() * TAU) * run.data.radius * 0.5
	var color: Color = particles.config.leaf_color if GameState.rng_cosmetic.randf() < 0.6 else particles.config.ally_fall_color
	particles.burst(run.at + Vector3(out.x, 0.6, out.y), color, 2, 5.0, 1.5, ParticlePool.Shape.SCRAP)


func _draw_ghosts() -> void:
	for t: int in _ghosts.size():
		var used: int = 0
		for run: SweepRun in _sweeps:
			var data: SweepAction = run.data
			if data.ghost_unit == null or data.ghost_unit != crowd.unit_types[t]:
				continue
			_ghost_materials[t].set_shader_parameter(PARAM_GHOST_COLOR, data.ghost_color)
			_ghost_materials[t].set_shader_parameter(PARAM_STRENGTH, clampf(minf(run.travelled / 5.0, (data.distance - run.travelled) / 8.0), 0.0, 1.0))
			var d3: Vector3 = Vector3(run.dir.x, 0.0, run.dir.y)
			var side: Vector3 = Vector3(-run.dir.y, 0.0, run.dir.x)
			var turn: Basis = ghost_basis(run.dir).scaled(Vector3.ONE * data.ghost_scale)
			var fly: float = data.ghost_unit.fly_height if data.ghost_unit.flies else 0.0
			for row: int in data.ghost_rows:
				for column: int in data.ghost_columns:
					if used >= MAX_GHOSTS:
						break
					var stagger: float = 0.5 if row % 2 == 1 else 0.0
					var across: float = ((float(column) + 0.5 + stagger * 0.5) / float(data.ghost_columns) - 0.5) * data.width
					var bob: float = absf(sin(run.travelled * 0.9 + float(column) * 1.7 + float(row))) * 0.35
					var p: Vector3 = run.origin + d3 * (run.travelled - float(row) * 1.6 - fposmod(float(column) * 0.62, 1.0)) + side * across
					p.y = fly + data.ghost_unit.body_height * 0.5 * data.ghost_scale + bob
					_ghosts[t].set_instance_transform(used, Transform3D(turn, p))
					used += 1
		_ghosts[t].visible_instance_count = used
		_ghost_nodes[t].visible = used > 0


## Turns a model (which looks at -Z) towards [param direction] on the ground.
static func ghost_basis(direction: Vector2) -> Basis:
	return Basis(Vector3(-direction.y, 0.0, direction.x), Vector3.UP, Vector3(-direction.x, 0.0, -direction.y))


func _hide_visuals() -> void:
	for t: int in _ghosts.size():
		_ghosts[t].visible_instance_count = 0
		_ghost_nodes[t].visible = false
	for node: MeshInstance3D in _tornado_nodes:
		node.visible = false


## The swirling cone (also the small vortex of the Saci's prank).
static func tornado_mesh() -> CylinderMesh:
	var cone: CylinderMesh = CylinderMesh.new()
	cone.top_radius = 1.0
	cone.bottom_radius = 0.18
	cone.height = TORNADO_HEIGHT
	cone.radial_segments = 20
	cone.rings = 6
	cone.cap_bottom = false
	cone.cap_top = false
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = TORNADO_SHADER
	cone.material = material
	return cone


func _build_visuals() -> void:
	for node: MultiMeshInstance3D in _ghost_nodes:
		node.queue_free()
	for node: MeshInstance3D in _tornado_nodes:
		node.queue_free()
	_ghosts.clear()
	_ghost_nodes.clear()
	_ghost_materials.clear()
	_tornado_nodes.clear()
	for t: int in crowd.unit_types.size():
		var ghost_material: ShaderMaterial = ShaderMaterial.new()
		ghost_material.shader = GHOST_SHADER
		_ghost_materials.append(ghost_material)
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		# See-through and gone in a second: the simple mesh is enough (triangle peak).
		mm.mesh = crowd.unit_types[t].mesh_simple if crowd.unit_types[t].mesh_simple != null else crowd.unit_types[t].mesh
		mm.instance_count = MAX_GHOSTS
		mm.visible_instance_count = 0
		mm.custom_aabb = AABB(Vector3(-60.0, -1.0, -60.0), Vector3(120.0, 10.0, 120.0))
		var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
		node.name = "Ghosts_%s" % crowd.unit_types[t].id
		node.multimesh = mm
		node.material_override = ghost_material
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		node.visible = false
		add_child(node)
		_ghosts.append(mm)
		_ghost_nodes.append(node)
	var cone: CylinderMesh = tornado_mesh()
	for k: int in MAX_TORNADOS:
		var node: MeshInstance3D = MeshInstance3D.new()
		node.name = "Tornado%d" % k
		node.mesh = cone
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		node.visible = false
		add_child(node)
		_tornado_nodes.append(node)
