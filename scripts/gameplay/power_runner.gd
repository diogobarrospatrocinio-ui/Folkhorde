class_name PowerRunner
extends Node
## What the runner of the Truque (GuardianAbility) and the one of the Badalada (ChimeSystem) offer
## to the kinds of power: who was already hit, blows, zones, drawings and the shake. Whatever a
## power does is counted as its own damage (credit).

## How high the dummy of the Chupeta-Bomba hops.
const LURE_HOP: float = 0.25

var guardian: Guardian
var crowd: CrowdManager
var hazards: HazardSystem
var actions: ActionSystem
## Drawings, particles, numbers and the shake (Main sets it; null = quiet).
var effects: Effects
var camera: FollowCamera
var active_left: float = 0.0
var uses: int = 0
## Enemies hit by the use going on, or by the last one, and the most in the run.
var last_hits: int = 0
var best_hits: int = 0
## The robot that proves how much the powers matter plays without them (--no-powers).
var off: bool = false
var credit: CrowdManager.Source = CrowdManager.Source.TRICK

var _found: PackedInt32Array = PackedInt32Array()
## Serial of the last sweep and of the last use that touched each unit.
var _hit_mark: PackedInt32Array = PackedInt32Array()
var _use_mark: PackedInt32Array = PackedInt32Array()
var _serial: int = 0
var _boss_mark: int = -1
var _lure: MeshInstance3D
## How long the use going on lasts in all.
var _total: float = 1.0


func setup(guardian_node: Guardian, crowd_manager: CrowdManager, action_system: ActionSystem) -> void:
	guardian = guardian_node
	crowd = crowd_manager
	actions = action_system
	var n: int = crowd.unit_capacity()
	_found.resize(n)
	_hit_mark.resize(n)
	_hit_mark.fill(0)
	_use_mark.resize(n)
	_use_mark.fill(0)


## The power being used.
func power_data() -> PowerData:
	return null


## 0 when it starts, 1 at the end.
func progress() -> float:
	return clampf(1.0 - active_left / maxf(_total, 0.01), 0.0, 1.0)


func _begin_use(seconds: float) -> void:
	active_left = seconds
	_total = seconds
	uses += 1
	last_hits = 0
	forget_hits()


func place() -> Vector3:
	return guardian.global_position


## Where she walks, or looks at.
func direction() -> Vector2:
	var input: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	return input.normalized() if input.length() > 0.2 else crowd.guardian_forward.normalized()


func direction_to_enemies() -> Vector2:
	return actions.direction_to_enemies(place())


## [param at] kept inside the arena, on the ground.
func inside(at: Vector3) -> Vector3:
	var limit: float = crowd.arena_half_size() - 1.0
	return Vector3(clampf(at.x, -limit, limit), 0.0, clampf(at.z, -limit, limit))


## Damage of a blow in this wave.
func power(amount: float) -> float:
	return actions.scaled(amount, true) * GameState.TRICKS.growth(GameState.wave)


## Everyone counts as not hit yet: a new blow of the same use.
func forget_hits() -> void:
	_serial += 1


func was_hit(index: int) -> bool:
	return _hit_mark[index] == _serial


func note_hit(index: int) -> void:
	_hit_mark[index] = _serial
	if _use_mark[index] != uses:
		_use_mark[index] = uses
		last_hits += 1
		best_hits = maxi(best_hits, last_hits)


## Enemies around [param at] this blow has not hit yet; they count as hit from now on.
func fresh_enemies(at: Vector3, radius: float) -> PackedInt32Array:
	return _fresh(crowd.get_units_in_radius(at, radius, CrowdManager.TEAM_ENEMY, _found))


## Enemies around [param at], hit already or not.
func enemies_near(at: Vector3, radius: float) -> PackedInt32Array:
	return _found.slice(0, crowd.get_units_in_radius(at, radius, CrowdManager.TEAM_ENEMY, _found))


## The same, in a band [param half_depth] along [param way] and [param half_width] across it.
func fresh_in_band(at: Vector3, way: Vector2, half_width: float, half_depth: float) -> PackedInt32Array:
	return _fresh(crowd.get_units_in_band(at, way, half_width, half_depth, CrowdManager.TEAM_ENEMY, _found))


## Half of the living enemies ([param half] 0 or 1), to share a long search between two ticks.
func every_enemy(half: int) -> PackedInt32Array:
	var count: int = crowd.living_units(CrowdManager.TEAM_ENEMY, _found)
	var out: PackedInt32Array = PackedInt32Array()
	for k: int in count:
		if (_found[k] & 1) == half:
			out.append(_found[k])
	return out


func hit(index: int, amount: float) -> void:
	if amount <= 0.0 or not crowd.is_alive(index):
		return
	var damage: float = power(amount)
	# A blow on thirty enemies does not need thirty equal numbers (two draw calls each).
	if effects != null and effects.damage_numbers.active_count() < effects.juice.config.power_numbers:
		var p: Vector3 = crowd.get_unit_position(index)
		effects.damage_numbers.show_number(Vector3(p.x, crowd.get_unit_top(index) + 0.3, p.z), damage, power_data().color)
	crowd.damage_unit(index, damage, CrowdManager.TEAM_ALLY)


func hit_boss_once(at: Vector3, radius: float, amount: float) -> void:
	if _boss_mark != _serial and crowd.damage_boss_at(at, radius, power(amount)):
		_boss_mark = _serial


## An explosion: common enemies, elites and the boss inside.
func blast(at: Vector3, radius: float, amount: float, stun_seconds: float) -> void:
	for j: int in _fresh_or_not(at, radius):
		if stun_seconds > 0.0:
			crowd.apply_status(j, CrowdManager.Status.STUN, stun_seconds)
		hit(j, amount)
	crowd.damage_boss_at(at, radius, power(amount))
	if effects != null:
		effects.particles.ring(at + Vector3(0.0, 0.5, 0.0), power_data().color, 12, 5.0, 2.5, 1.4, ParticlePool.Shape.SCRAP)


func zone(effect: GroundEffectData, at: Vector3) -> void:
	actions.zone(effect, at, crowd.enemy_hp_multiplier())


## An attack is marked under her right now.
func in_danger() -> bool:
	return hazards != null and hazards.is_marked(place())


func strikes() -> Strikes:
	return effects.strikes if effects != null else null


func draw(kind: Strikes.Kind, at: Vector3, radius: float, color: Color, seconds: float) -> void:
	if effects != null:
		effects.strikes.draw(kind, Vector3(at.x, maxf(at.y, Strikes.GROUND_HEIGHT), at.z), radius, color, seconds)


## The wall of the Trincheira: two rows of light on the ground.
func wall_drawing(at: Vector3, side: Vector2, half: float, color: Color, seconds: float) -> void:
	if effects == null:
		return
	var way: Vector3 = Vector3(side.x, 0.0, side.y) * half
	for back: float in [-0.9, 0.9]:
		var shift: Vector3 = Vector3(-side.y, 0.0, side.x) * back + Vector3(0.0, 0.3, 0.0)
		effects.strikes.streak(at + shift, at + way + shift, color, 0.3, seconds)
		effects.strikes.streak(at + shift, at - way + shift, color, 0.3, seconds)


func shake(trauma: float) -> void:
	if camera != null:
		camera.add_trauma(trauma)


## The dummy of the Chupeta-Bomba, hopping and swelling until it explodes.
func show_lure(at: Vector3, u: float) -> void:
	var lure: LureTrick = power_data() as LureTrick
	if effects == null or lure == null:
		return
	if _lure == null:
		_lure = MeshInstance3D.new()
		_lure.name = "Lure"
		_lure.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_lure.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		effects.add_child(_lure)
	_lure.mesh = lure.mesh
	_lure.material_override = lure.material
	_lure.visible = true
	var beat: float = absf(sin(u * u * 26.0))
	_lure.global_position = at + Vector3(0.0, beat * LURE_HOP, 0.0)
	_lure.rotation.y = u * 9.0
	_lure.scale = Vector3.ONE * (1.0 + 0.35 * u + 0.12 * beat)


func hide_lure() -> void:
	if _lure != null:
		_lure.visible = false


func _fresh(count: int) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	for k: int in count:
		var j: int = _found[k]
		if _hit_mark[j] != _serial and crowd.is_alive(j):
			note_hit(j)
			out.append(j)
	return out


func _fresh_or_not(at: Vector3, radius: float) -> PackedInt32Array:
	forget_hits()
	return fresh_enemies(at, radius)


func _take_credit() -> CrowdManager.Source:
	var before: CrowdManager.Source = crowd.damage_source
	crowd.damage_source = credit
	actions.source = credit
	return before


func _give_credit(before: CrowdManager.Source) -> void:
	crowd.damage_source = before
	actions.source = CrowdManager.Source.EFFECT
