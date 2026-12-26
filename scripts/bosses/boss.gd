class_name Boss
extends Node3D
## A boss (design section 8): a normal node, unlike common units. Every number comes from
## its BossData. The life cycle is the same for every boss (Lobisomem; SerpentBoss for
## the Boitatá and CucaBoss add their own moves): ENTERING (cinematic, Main pauses the game) -> FIGHTING (walks at the Guardian,
## claws what it touches, special attacks from data, Fury below a hp fraction) ->
## DEFEATED (Main freezes the frame and shows "X SE JUNTA À LEGIÃO") -> ALLY (legendary
## ally that follows the Guardian, fights and howls to buff the horde). If the boss wave
## times out it goes FLEEING to the border and then GONE (no recruitment).
## A boss is hit by parts: part 0 is its body, subclasses add more (segments, cauldrons).

signal defeated(boss: Boss)
signal fled(boss: Boss)

enum State { ENTERING, FIGHTING, DEFEATED, FLEEING, GONE, ALLY }

const TELEGRAPH_HEIGHT: float = 0.04
const HIT_FLASH_SECONDS: float = 0.12
## The horde hits at every step: without a rest between flashes the boss would stay white.
const HIT_FLASH_REST_SECONDS: float = 0.35
const HIT_FLASH_STRENGTH: float = 0.7
## The horde hits all the time: it flinches only once in a while.
const HURT_REST_SECONDS: float = 2.4
## A recruited boss: fire of the legion, light eyes, the golden line of the allies.
const ALLY_FIRE_COLOR: Color = Color(1.0, 0.72, 0.25)
const ALLY_EYE_COLOR: Color = Color(1.0, 1.0, 0.8)
const ALLY_OUTLINE_COLOR: Color = Color(1.0, 0.74, 0.24)
## How much of the purple gives way to the natural colour.
const ALLY_TINT: float = 1.0
const ALLY_FIRE_TINT: float = 0.65
## The body squashes a little with the poses.
const POSE_SQUASH: float = 0.35
## Above this height it is in the air (leap).
const AIR_HEIGHT: float = 0.35
const STRIDE_PER_RADIUS: float = 1.1
## The threads of the Marionetista on it, and how long they take to burn once it falls.
const THREAD_LENGTH: float = 13.0
const THREAD_THICKNESS: float = 2.2
const THREAD_CUT_SECONDS: float = 0.9

@export var data: BossData

var crowd: CrowdManager
var guardian: Guardian
var damage_numbers: DamageNumbers
## The blow that is hitting now is a critical one (WeaponSystem says so).
var critical_hit: bool = false
var arena_half_size: float = 30.0
var state: State = State.ENTERING
var hp: float = 1.0
var max_hp: float = 1.0
var body_radius: float = 1.2
var ally_aggro_bonus: float = 4.0
var fury: bool = false
## Totals (tests, run log).
var damage_taken_total: float = 0.0
var attacks_done: int = 0
var summoned_total: int = 0
var howls_total: int = 0

## Places where the boss can be hit: position on the ground, radius and whether it is open
## to hits right now. Part 0 is the body.
var parts: PackedVector3Array = PackedVector3Array([Vector3.ZERO])
var part_radius: PackedFloat32Array = PackedFloat32Array([1.0])
var part_open: PackedByteArray = PackedByteArray([1])

## Per-attack state, used by the BossAttackData kinds.
var attack_time: float = 0.0
var attack_stage: int = 0
var attack_point: Vector3 = Vector3.ZERO
var attack_origin: Vector3 = Vector3.ZERO
## Places about to explode (area spells), with danger_radius; empty when there are none.
var attack_points: PackedVector3Array = PackedVector3Array()
var danger_radius: float = 0.0

var _attack: BossAttackData
var _attack_cooldown: float = 0.0
var _contact_cooldown: float = 0.0
var _ally_attack_cooldown: float = 0.0
var _howl_timer: float = 0.0
var _howl_buff_left: float = 0.0
## Above 0 = flashing; below 0 = resting until -HIT_FLASH_REST_SECONDS.
var _hit_flash: float = -HIT_FLASH_REST_SECONDS
var _hurt_rest: float = 0.0
## Pose the attack asked for (set_pose_scale) and what the body was doing, for the looks.
var _pose_scale: float = 1.0
var _in_air: bool = false
var _claw_side: bool = false
var _scene_time: float = 0.0
var _found: PackedInt32Array = PackedInt32Array()
## Materials of the model and its walk.
var _look: ModelLook
var _threads: ToyThreads
var _threads_cut: float = 0.0
var _shadow: GroundShadow
## How long the fight has lasted (run log).
var fight_seconds: float = 0.0
var _telegraph: MeshInstance3D
var _telegraph_line: MeshInstance3D
var _telegraph_material: StandardMaterial3D
var _telegraph_radius: float = 1.0
var _flee_target: Vector3 = Vector3.ZERO

@onready var _visual: Node3D = get_node_or_null("Visual") as Node3D


func _ready() -> void:
	if data == null:
		push_error("Boss: no BossData assigned")
		set_physics_process(false)
		return
	max_hp = data.max_hp
	hp = max_hp
	body_radius = data.body_radius
	part_radius[0] = body_radius
	ally_aggro_bonus = data.ally_aggro_bonus
	_attack_cooldown = data.first_attack_delay
	_dress()
	_build_telegraph()


## Wires the boss into the run (Main, tests).
func setup(crowd_manager: CrowdManager, guardian_node: Guardian, half_size: float, numbers: DamageNumbers) -> void:
	crowd = crowd_manager
	guardian = guardian_node
	arena_half_size = half_size
	damage_numbers = numbers
	if crowd != null and _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())


## End of the cinematic entrance: the fight begins.
func start_fight() -> void:
	if state == State.ENTERING:
		state = State.FIGHTING


func is_hostile() -> bool:
	return state == State.FIGHTING


## Distance on the ground from [param at] to the edge of the nearest part that can be hit
## (INF if none can).
func edge_distance(at: Vector3) -> float:
	return maxf(part_distance(nearest_part(at), at), 0.0)


## Brings the parts up to date with the node (CrowdManager calls it at every step).
func sync_parts() -> void:
	parts[0] = global_position


## Open part whose edge is nearest to [param at] (0 if none is open).
func nearest_part(at: Vector3) -> int:
	if parts.size() == 1:
		return 0
	var best: int = 0
	var best_d: float = INF
	for k: int in parts.size():
		if part_open[k] == 0:
			continue
		var q: Vector3 = parts[k]
		var d: float = sqrt((q.x - at.x) * (q.x - at.x) + (q.z - at.z) * (q.z - at.z)) - part_radius[k]
		if d < best_d:
			best_d = d
			best = k
	return best


## Distance on the ground from [param at] to the edge of one part; INF if it is closed.
func part_distance(part: int, at: Vector3) -> float:
	if part_open[part] == 0:
		return INF
	var q: Vector3 = parts[part]
	return Vector2(q.x - at.x, q.z - at.z).length() - part_radius[part]


## Damage on one part. Here every part is the boss itself; CucaBoss sends it to a cauldron.
func hit_part(_part: int, amount: float) -> void:
	take_damage(amount)


## Damage from something at [param at] (zones, sweeps, darts): hits the nearest part within
## [param radius]. Returns true if it hit.
func hit_at(at: Vector3, radius: float, amount: float) -> bool:
	if not is_hostile() or amount <= 0.0:
		return false
	var part: int = nearest_part(at)
	if part_distance(part, at) > radius:
		return false
	hit_part(part, amount)
	return true


## True if some parts have their own hp bar (EliteBars draws them).
func has_part_bars() -> bool:
	return false


## Hp of a part with its own bar (cauldrons), or -1.
func part_hp_fraction(_part: int) -> float:
	return -1.0


## Extra line under the hp bar.
func status_text() -> String:
	return ""


func is_ally() -> bool:
	return state == State.ALLY


func hp_fraction() -> float:
	return clampf(hp / maxf(max_hp, 1.0), 0.0, 1.0)


## Damage from allies (CrowdManager, once per tick) and from the Guardian's weapons.
func take_damage(amount: float) -> void:
	if state != State.FIGHTING or amount <= 0.0:
		return
	if crowd != null:
		crowd.count_dealt(minf(amount, hp))
	hp -= amount
	damage_taken_total += amount
	if _hit_flash <= -HIT_FLASH_REST_SECONDS:
		_hit_flash = HIT_FLASH_SECONDS
		if _attack == null and _hurt_rest <= 0.0:
			_hurt_rest = HURT_REST_SECONDS
			_look.play(&"hurt")
	if damage_numbers != null:
		_show_hit(0, global_position + Vector3(0.0, _top_height() * 0.8, 0.0), amount)
	if not fury and hp_fraction() <= data.fury_threshold:
		enter_fury()
	if hp <= 0.0:
		hp = 0.0
		_defeat()


## The number of a hit on [param part]; the crew shows none.
func _show_hit(part: int, at: Vector3, amount: float) -> void:
	if crowd == null or not (crowd.damage_source == CrowdManager.Source.HORDE or crowd.damage_source == CrowdManager.Source.EFFECT):
		damage_numbers.hit_boss(part, at, amount, critical_hit)


## The wave timed out: run to the nearest border and leave (no recruitment).
func flee() -> void:
	if state != State.FIGHTING and state != State.ENTERING:
		return
	_end_attack()
	print("[boss] %s fled (the wave timed out)" % data.id)
	EventBus.boss_fled.emit(data.id)
	_walk_away()


## To the nearest border, and out.
func _walk_away() -> void:
	state = State.FLEEING
	var p: Vector3 = global_position
	var edge: float = arena_half_size + 4.0
	if absf(p.x) > absf(p.z):
		_flee_target = Vector3(signf(p.x) * edge if p.x != 0.0 else edge, 0.0, p.z)
	else:
		_flee_target = Vector3(p.x, 0.0, signf(p.z) * edge if p.z != 0.0 else edge)


## After the recruitment text: the boss joins the legion as a legendary ally and howls.
func become_ally() -> void:
	if state != State.DEFEATED:
		return
	state = State.ALLY
	hp = max_hp
	fury = false
	wear_gold(_look, data.ally_color)
	_howl_timer = data.ally_howl_interval
	for k: int in part_open.size():
		part_open[k] = 1
	print("[boss] %s joined the legion" % data.id)
	EventBus.boss_recruited.emit(data.id)
	howl()


## The holey sock keeps nobody: the boss loses its thread, turns golden and walks away.
func go_home() -> void:
	if state != State.DEFEATED:
		return
	wear_gold(_look, data.ally_color)
	print("[boss] %s went home free" % data.id)
	EventBus.boss_recruited.emit(data.id)
	_walk_away()


## The colours of a boss that joined the legion: [param color] in the place of the purple.
static func wear_gold(look: ModelLook, color: Color) -> void:
	look.set_aura(ALLY_FIRE_COLOR, 0.0)
	look.set_tint(color, ALLY_TINT, true)
	look.set_fire(ALLY_FIRE_COLOR, ALLY_FIRE_TINT)
	look.set_eyes(ALLY_EYE_COLOR, 0.6)
	look.set_outline_color(ALLY_OUTLINE_COLOR)


## Ally howl: the whole army flashes and gets the howl modifiers for a while.
func howl() -> void:
	howls_total += 1
	_look.play(&"call")
	_howl_buff_left = data.ally_howl_seconds
	if not data.ally_howl_modifiers.is_empty():
		GameState.stats.set_source(_howl_source(), data.ally_howl_modifiers, 1.0, true)
	if crowd != null:
		crowd.flash_allies(data.ally_howl_flash_seconds)
	AudioManager.play_sfx(data.ally_howl_sfx)


func is_howl_buff_active() -> bool:
	return _howl_buff_left > 0.0


## Tempo Parado: a boss that is fighting stands still (it can be hurt).
func set_frozen(on: bool) -> void:
	set_physics_process(not on)
	_look.set_flash(0.0)


func _physics_process(delta: float) -> void:
	if crowd == null or guardian == null:
		return
	if state != State.GONE:
		sync_parts()
	match state:
		State.FIGHTING:
			fight_seconds += delta
			_fight(delta)
		State.FLEEING:
			_flee(delta)
		State.ALLY:
			_ally(delta)
	if _howl_buff_left > 0.0:
		_howl_buff_left -= delta
		if _howl_buff_left <= 0.0:
			GameState.stats.remove_source(_howl_source())


func _process(delta: float) -> void:
	if _hit_flash > -HIT_FLASH_REST_SECONDS:
		_hit_flash -= delta
		_look.set_flash(maxf(_hit_flash, 0.0) / HIT_FLASH_SECONDS * HIT_FLASH_STRENGTH)
	if _look == null:
		return
	_hurt_rest -= delta
	# The fall is seen during the freeze frame.
	var step: float = TimeScaleController.unscaled(delta) if state == State.DEFEATED else delta
	var place: Vector3 = get_global_transform_interpolated().origin if is_inside_tree() else global_position
	var in_air: bool = place.y > AIR_HEIGHT
	if in_air != _in_air:
		_in_air = in_air
		_look.hold(&"air", 1.0 if in_air else 0.0, 0.12)
		if not in_air:
			_look.play(&"land")
	_look.walk(place, step, body_radius * STRIDE_PER_RADIUS, data.move_speed)
	_show_threads(step)


## The howl of the entrance, seen while Main keeps the game paused.
func play_entrance(seconds: float) -> void:
	_look.play(&"call")
	_scene_time = 0.0
	var scene: Tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_ignore_time_scale(true)
	scene.tween_method(_step_scene, 0.0, seconds, seconds)


func _step_scene(at: float) -> void:
	if get_tree().paused:
		_look.step(maxf(at - _scene_time, 0.0))
		_show_threads(0.0)
	_scene_time = at


func _exit_tree() -> void:
	if GameState.stats.has_source(_howl_source()):
		GameState.stats.remove_source(_howl_source())


# ---------------------------------------------------------------------------
# Helpers for the attack kinds (BossAttackData)
# ---------------------------------------------------------------------------

func guardian_ground_position() -> Vector3:
	var g: Vector3 = guardian.global_position
	return Vector3(g.x, 0.0, g.z)


func clamp_to_arena(p: Vector3) -> Vector3:
	var limit: float = arena_half_size - body_radius
	return Vector3(clampf(p.x, -limit, limit), p.y, clampf(p.z, -limit, limit))


func move_speed_now() -> float:
	return data.move_speed * (data.fury_speed_multiplier if fury else 1.0)


## Turns the body towards a ground direction.
func face(direction: Vector3) -> void:
	_face(direction)


## Visual pose of an attack: below 1 it crouches (wind-up), above 1 it stretches (howl,
## spell); back at 1 it lets the blow go.
func set_pose_scale(value: float) -> void:
	if is_equal_approx(value, _pose_scale):
		return
	if _look != null:
		_look.hold(&"wind_up", clampf((1.0 - value) / 0.15, 0.0, 1.0), 0.12)
		_look.hold(&"call", clampf((value - 1.0) / 0.12, 0.0, 1.0), 0.12)
		if is_equal_approx(value, 1.0) and _pose_scale < 0.9:
			_look.play(&"strike")
	_pose_scale = value
	if _visual != null:
		var squash: float = maxf(lerpf(1.0, value, POSE_SQUASH), 0.01)
		_visual.scale = Vector3(1.0 / sqrt(squash), squash, 1.0 / sqrt(squash))


## A blow with one hand, then with the other.
func _show_claw() -> void:
	_claw_side = not _claw_side
	_look.play(&"claw_right" if _claw_side else &"claw_left")


## Spawns [param count] enemies of [param unit] around the boss (they join the crowd).
func summon(unit: UnitData, count: int, radius: float) -> int:
	if unit == null or crowd == null:
		return 0
	var type_index: int = crowd.type_index_of(unit.id)
	if type_index < 0:
		return 0
	var made: int = 0
	var center: Vector3 = global_position
	for k: int in count:
		var a: float = TAU * float(k) / float(maxi(count, 1))
		var at: Vector3 = center + Vector3(cos(a), 0.0, sin(a)) * radius
		if crowd.spawn_unit(type_index, CrowdManager.TEAM_ENEMY, at) >= 0:
			made += 1
	summoned_total += made
	return made


## Area hit: allies inside are knocked back and up to [param max_damaged] of them (0 = all)
## take [param damage]; the Guardian takes [param to_guardian] if inside.
func area_hit(center: Vector3, radius: float, damage: float, to_guardian: float, knockback: float, max_damaged: int = 0) -> int:
	var count: int = crowd.get_units_in_radius(center, radius, CrowdManager.TEAM_ALLY, _found)
	var hit: int = 0
	for k: int in count:
		var j: int = _found[k]
		if not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ALLY:
			continue
		crowd.push_unit(j, center, knockback)
		if max_damaged <= 0 or hit < max_damaged:
			crowd.damage_unit(j, damage, CrowdManager.TEAM_ENEMY)
			hit += 1
	var g: Vector3 = guardian.global_position
	# A graze at the border does not count: the mark is never bigger than it looks.
	var reach: float = crowd.hazards.boss_reach(radius) if crowd.hazards != null else radius + guardian.data.body_radius
	var struck: bool = Vector2(g.x - center.x, g.z - center.z).length() <= reach
	if crowd.hazards != null:
		crowd.hazards.boss_blow_landed()
	if struck:
		guardian.take_damage(to_guardian, _attack.id if _attack != null else data.id)
	EventBus.strong_hit.emit(center, 1.0)
	return hit


func slow_allies(center: Vector3, radius: float, seconds: float) -> void:
	var count: int = crowd.get_units_in_radius(center, radius, CrowdManager.TEAM_ALLY, _found)
	for k: int in count:
		crowd.apply_status(_found[k], CrowdManager.Status.SLOW, seconds)


func show_telegraph(at: Vector3, radius: float) -> void:
	_telegraph_radius = radius
	_telegraph.global_position = Vector3(at.x, TELEGRAPH_HEIGHT, at.z)
	_telegraph.scale = Vector3(radius * 0.2, 1.0, radius * 0.2)
	_telegraph.visible = true


## [param progress] 0..1 over the telegraph time: the circle grows to its full size and
## pulses faster. [param left] = seconds until the blow.
func update_telegraph(progress: float, left: float = INF) -> void:
	var r: float = _telegraph_radius * lerpf(0.2, 1.0, minf(progress * 1.6, 1.0))
	_telegraph.scale = Vector3(r, 1.0, r)
	if crowd != null and crowd.hazards != null:
		crowd.hazards.watch_boss_circle(_telegraph.global_position, _telegraph_radius, left)
	var pulse: float = 0.5 + 0.5 * sin(progress * (8.0 + 20.0 * progress))
	_telegraph_material.albedo_color.a = lerpf(0.25, 0.6, pulse)


func hide_telegraph() -> void:
	_telegraph.visible = false
	_telegraph_line.visible = false


## A strip on the ground from [param from] along [param direction].
func show_telegraph_line(from: Vector3, direction: Vector3, length: float, width: float) -> void:
	var d: Vector3 = Vector3(direction.x, 0.0, direction.z)
	d = d.normalized() if d.length() > 0.01 else Vector3(0.0, 0.0, 1.0)
	var middle: Vector3 = from + d * length * 0.5
	_telegraph_line.global_transform = Transform3D(Basis(Vector3(d.z, 0.0, -d.x) * width, Vector3.UP, d * length), Vector3(middle.x, TELEGRAPH_HEIGHT, middle.z))
	_telegraph_line.visible = true


func update_telegraph_line(progress: float, left: float = INF) -> void:
	if crowd != null and crowd.hazards != null:
		var along: Vector3 = _telegraph_line.global_basis.z
		var width: float = _telegraph_line.global_basis.x.length()
		crowd.hazards.watch_boss_line(_telegraph_line.global_position - along * 0.5, Vector2(along.x, along.z), width * 0.5, left)
	_telegraph_material.albedo_color.a = lerpf(0.15, 0.6, clampf(progress, 0.0, 1.0))


## A round attack is about to land at attack_point.
func is_telegraph_visible() -> bool:
	return _telegraph.visible


func telegraph_radius() -> float:
	return _telegraph_radius


## A line attack is about to come (or coming) from the boss through attack_point.
func is_line_telegraph_visible() -> bool:
	return _telegraph_line.visible


func current_attack_id() -> StringName:
	return _attack.id if _attack != null else &""


# ---------------------------------------------------------------------------
# States
# ---------------------------------------------------------------------------

func _fight(delta: float) -> void:
	if _attack != null:
		attack_time += delta
		if _attack.tick(self, delta):
			_end_attack()
		return
	_fight_move(delta)
	tick_contact(delta)
	_attack_cooldown -= delta
	if _attack_cooldown <= 0.0 and not data.attacks.is_empty():
		_start_attack(_pick_attack())


## Contact damage, every contact_interval. Attacks that keep the body dangerous call it too.
func tick_contact(delta: float) -> void:
	_contact_cooldown -= delta
	if _contact_cooldown <= 0.0:
		_contact_cooldown = data.contact_interval
		_claw()


## Movement between two attacks: walks at the Guardian.
func _fight_move(delta: float) -> void:
	var speed: float = move_speed_now()
	var g: Vector3 = guardian_ground_position()
	var p: Vector3 = global_position
	var to: Vector3 = Vector3(g.x - p.x, 0.0, g.z - p.z)
	var dist: float = to.length()
	var stop: float = body_radius + guardian.data.body_radius + data.contact_reach * 0.5
	if dist > stop:
		p += to / dist * minf(speed * delta, dist - stop)
	elif dist > 0.01:
		# Landed on top of the Guardian: step back out of it.
		p -= to / dist * minf(speed * delta, stop - dist)
	p.y = 0.0
	global_position = clamp_to_arena(p)
	_face(to)


func _flee(delta: float) -> void:
	var p: Vector3 = global_position
	var to: Vector3 = _flee_target - p
	to.y = 0.0
	var step: float = data.flee_speed * delta
	if to.length() <= step:
		state = State.GONE
		visible = false
		fled.emit(self)
		return
	global_position = p + to.normalized() * step
	_face(to)


func _ally(delta: float) -> void:
	var g: Vector3 = guardian_ground_position()
	var p: Vector3 = global_position
	var target: Vector3
	var enemy: int = crowd.get_nearest(g, CrowdManager.TEAM_ENEMY, data.ally_hunt_radius)
	if enemy >= 0:
		target = crowd.get_unit_position(enemy)
	else:
		var fwd: Vector2 = crowd.guardian_forward
		target = g - Vector3(fwd.x, 0.0, fwd.y) * data.ally_follow_distance
	var to: Vector3 = Vector3(target.x - p.x, 0.0, target.z - p.z)
	var dist: float = to.length()
	var stop: float = body_radius * 0.8 if enemy >= 0 else 0.3
	if dist > stop:
		p += to / dist * minf(data.ally_speed * delta, dist - stop)
	p.y = 0.0
	global_position = clamp_to_arena(p)
	if dist > 0.05:
		_face(to)
	_ally_attack_cooldown -= delta
	if _ally_attack_cooldown <= 0.0 and enemy >= 0:
		_ally_attack_cooldown = data.ally_attack_interval
		_swipe()
	_tick_howl(delta)


func _tick_howl(delta: float) -> void:
	if data.ally_howl_interval <= 0.0:
		return
	_howl_timer -= delta
	if _howl_timer <= 0.0:
		_howl_timer = data.ally_howl_interval
		howl()


## Melee: allies touching the boss take its claw (at most contact_max_targets), and the
## Guardian if it is in reach (allies next to it may absorb that hit).
func _claw() -> void:
	var reach: float = body_radius + data.contact_reach
	var count: int = crowd.get_units_in_radius(global_position, reach + 0.6, CrowdManager.TEAM_ALLY, _found)
	var hit: int = 0
	for k: int in count:
		if hit >= data.contact_max_targets:
			break
		var j: int = _found[k]
		if not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ALLY:
			continue
		var q: Vector3 = crowd.get_unit_position(j)
		if Vector2(q.x - global_position.x, q.z - global_position.z).length() > reach + crowd.get_body_radius(j):
			continue
		crowd.damage_unit(j, data.contact_damage, CrowdManager.TEAM_ENEMY)
		hit += 1
	var g: Vector3 = guardian.global_position
	if Vector2(g.x - global_position.x, g.z - global_position.z).length() <= reach + guardian.data.body_radius:
		crowd.hit_guardian(data.guardian_contact_damage)
		hit += 1
	if hit > 0:
		_show_claw()
		EventBus.strong_hit.emit(global_position, 0.6)


## Legendary ally swipe: every enemy within ally_attack_radius takes damage (kills inside
## the aura convert as usual).
func _swipe() -> void:
	_show_claw()
	var count: int = crowd.get_units_in_radius(global_position, data.ally_attack_radius, CrowdManager.TEAM_ENEMY, _found)
	for k: int in count:
		var j: int = _found[k]
		if crowd.is_alive(j) and crowd.get_team(j) == CrowdManager.TEAM_ENEMY:
			crowd.damage_unit(j, data.ally_attack_damage, CrowdManager.TEAM_ALLY)


func _pick_attack() -> BossAttackData:
	var total: float = 0.0
	for attack: BossAttackData in data.attacks:
		total += attack.weight
	var roll: float = GameState.rng_combat.randf() * total
	for attack: BossAttackData in data.attacks:
		roll -= attack.weight
		if roll <= 0.0:
			return attack
	return data.attacks[data.attacks.size() - 1]


func _start_attack(attack: BossAttackData) -> void:
	_attack = attack
	attack_time = 0.0
	attack_stage = 0
	attacks_done += 1
	print("[boss] %s attack: %s" % [data.id, attack.id])
	attack.begin(self)


func _end_attack() -> void:
	_attack = null
	attack_points.clear()
	hide_telegraph()
	set_pose_scale(1.0)
	var p: Vector3 = global_position
	global_position = Vector3(p.x, 0.0, p.z)
	_attack_cooldown = data.attack_gap_seconds * (data.fury_gap_multiplier if fury else 1.0)


## Low hp, or the Noite Eterna from the start.
func enter_fury() -> void:
	if fury:
		return
	fury = true
	_look.set_eyes(data.fury_eye_color, 3.0)
	_look.set_aura(data.fury_eye_color, 0.9)
	_look.play(&"call")
	print("[boss] %s Fury" % data.id)
	AudioManager.play_sfx(data.entrance_sfx)
	EventBus.strong_hit.emit(global_position, 1.0)


func _defeat() -> void:
	_end_attack()
	state = State.DEFEATED
	_hit_flash = 0.0
	_look.play(&"fall")
	print("[boss] %s defeated, fight=%.0fs" % [data.id, fight_seconds])
	# Local signal first: Main holds the level-up screen before the boss XP arrives.
	defeated.emit(self)
	EventBus.boss_defeated.emit(data.id)


func _face(direction: Vector3) -> void:
	if _visual != null and Vector2(direction.x, direction.z).length_squared() > 0.0001:
		_visual.rotation.y = atan2(-direction.x, -direction.z)


## Turns at once towards a point (the entrance: the boss looks at the Guardian).
func look_to(at: Vector3) -> void:
	_face(at - global_position)


func _top_height() -> float:
	return body_radius * 2.6


## Points around the body, from the ground to the head: what the interface must not cover.
func outline_points() -> PackedVector3Array:
	return column_points(global_position, body_radius, _top_height())


static func column_points(at: Vector3, radius: float, height: float) -> PackedVector3Array:
	var points: PackedVector3Array = PackedVector3Array()
	for level: int in 4:
		var y: float = height * float(level) / 3.0
		for x: float in [-radius, 0.0, radius]:
			points.append(Vector3(at.x + x, y, at.z))
	return points


## Rows of this boss in a frame of the replay (ids of ReplayConfig.models).
func write_replay(recorder: ReplayRecorder) -> void:
	recorder.add_model(data.id, global_position, facing(), 1.0, state == State.ALLY)


## Direction on the ground it looks at (x, z).
func facing() -> Vector2:
	var yaw: float = _visual.rotation.y if _visual != null else 0.0
	return Vector2(-sin(yaw), -cos(yaw))


func _howl_source() -> StringName:
	return StringName("boss_howl_%s" % data.id) if data != null else &"boss_howl"


## The boss gets its own copy of the scene's material, so fury, flashes and the ally colours
## change this boss only.
func _dress() -> void:
	var body: MeshInstance3D = get_node_or_null("Visual/Body") as MeshInstance3D
	if body == null or not body.material_override is ShaderMaterial:
		push_error("Boss: the scene of %s needs a Visual/Body mesh with a prop material" % data.id)
		return
	_look = ModelLook.new(body.material_override as ShaderMaterial, data.rig)
	var nodes: Array[GeometryInstance3D] = [body]
	_look.wear(nodes)
	if data.shadow_size.x > 0.0:
		_shadow = GroundShadow.make(data.shadow_size)
		add_child(_shadow)
	if thread_count() > 0:
		_threads = ToyThreads.new()
		_threads.setup(thread_count())
		_threads.top_level = true
		# Written once per frame, already between two steps.
		_threads.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(_threads)


func thread_count() -> int:
	return mini(data.thread_parts.size(), data.thread_points.size())


## Where thread [param n] holds the body now.
func thread_place(n: int) -> Vector3:
	var at: Vector3 = _look.pose.place(data.thread_parts[n], data.thread_points[n]) if _look.pose != null else data.thread_points[n]
	return _visual.get_global_transform_interpolated() * at


## The threads follow the body; when it falls they are cut and burn away.
func _show_threads(delta: float) -> void:
	if _shadow != null:
		_shadow.position.y = GroundShadow.HEIGHT - position.y
		_shadow.visible = position.y > -1.0
	if _threads == null or not is_inside_tree():
		return
	if state == State.DEFEATED or state == State.ALLY:
		_threads_cut = minf(_threads_cut + delta / THREAD_CUT_SECONDS, 1.0)
	_threads.visible = _threads_cut < 1.0 and state != State.GONE
	if not _threads.visible:
		return
	for n: int in thread_count():
		_threads.put(n, thread_place(n), THREAD_THICKNESS, 1.0, float(n) * 0.37, _threads_cut, 0.0, THREAD_LENGTH)
	_threads.send(thread_count())


func _build_telegraph() -> void:
	_telegraph_material = StandardMaterial3D.new()
	_telegraph_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_telegraph_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_telegraph_material.albedo_color = Color(1.0, 0.2, 0.1, 0.4)
	# Over the horde: the player must read it even with a hundred allies on top.
	_telegraph_material.no_depth_test = true
	_telegraph_material.render_priority = 4
	var disc: CylinderMesh = CylinderMesh.new()
	disc.top_radius = 1.0
	disc.bottom_radius = 1.0
	disc.height = 0.02
	disc.radial_segments = 40
	disc.rings = 1
	disc.material = _telegraph_material
	_telegraph = MeshInstance3D.new()
	_telegraph.name = "Telegraph"
	_telegraph.mesh = disc
	_telegraph.top_level = true
	_telegraph.visible = false
	_telegraph.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_telegraph)
	var strip: BoxMesh = BoxMesh.new()
	strip.size = Vector3(1.0, 0.02, 1.0)
	strip.material = _telegraph_material
	_telegraph_line = MeshInstance3D.new()
	_telegraph_line.name = "TelegraphLine"
	_telegraph_line.mesh = strip
	_telegraph_line.top_level = true
	_telegraph_line.visible = false
	_telegraph_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_telegraph_line)
