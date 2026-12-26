class_name Guardian
extends CharacterBody3D
## The player's Guardian. All numbers come from GuardianData and
## FuryConfig. Takes melee damage through CrowdManager (allies within 3 m take it first),
## turns white for an instant when it is hit (it never disappears), and enters the Fúria do Último Guardião
## while the horde is small.

signal died()

## Metres covered by half a hop.
const STEP_LENGTH: float = 1.5
## Light around the body during the Fury.
const FURY_GLOW: float = 0.8
## Width of her outline alone and in the middle of a big crew.
const OUTLINE: float = 0.03
const OUTLINE_IN_CREW: float = 0.075
## Only the drawing of her grows a little in the middle of a big crew, never her body.
const GROWN_IN_CREW: float = 0.2
## Top of a sock of the usual size.
const ARROW_HEIGHT: float = 2.0
const MIN_FACING_SPEED: float = 0.15
## A hit paints the sock white and lets go at once. The body and its outline never leave the
## screen: whoever plays always knows where the sock is.
const HIT_FLASH_SECONDS: float = 0.22
## The fall goes on while the result screen pauses the game.
const FALL_SECONDS: float = 1.4
## Look "Guardião Dourado".
const GOLDEN_TINT: Color = Color(1.0, 0.76, 0.2)
const GOLDEN_TINT_AMOUNT: float = 0.85
const GOLDEN_FEATHERS: Color = Color(1.0, 0.7, 0.1)
const GOLDEN_FEATHERS_AMOUNT: float = 0.92
## Seconds for the aura of an Altar de Luz to open or close.
const AURA_BOOST_EASE: float = 0.35
const AURA_GOLD: Color = Color(1.0, 0.85, 0.4)

@export var data: GuardianData
@export var fury_config: FuryConfig

## Half the arena side, set by Main from the ArenaData. INF means "no limit".
var arena_half_size: float = INF
## The victory scene is playing: nothing can hurt the Guardian any more.
var safe: bool = false
var hp: float = 0.0
## Set by Main; Fury reads its ally count.
var crowd: CrowdManager
## The Common sock: a patch may take a blow in her place (null for the others).
var body_patches: BodyPatches
var fury: FuryState
## From Dons and relics (apply_stats): extra max hp, damage taken multiplier, aura bonus.
var bonus_max_hp: float = 0.0
var damage_taken_multiplier: float = 1.0
var speed_bonus: float = 1.0
var wave_heal_bonus: float = 0.0
var aura_bonus: float = 0.0
## Altar de Luz: the aura is this many times bigger, for this long.
var aura_boost: float = 1.0
var _aura_boost_left: float = 0.0
## Eases in and out (0..1).
var _aura_boost_blend: float = 0.0
var _flood_radius: float = 0.0
var _flood_left: float = 0.0
var _flood_blend: float = 0.0
var _grown: float = 1.0
var _grown_left: float = 0.0
var _grown_blend: float = 0.0
## What hit it last (run log, robots).
var last_hit_source: StringName = &""

var _dash_left: float = 0.0
var _dash_velocity: Vector3 = Vector3.ZERO
var _invulnerable_time: float = 0.0
var _hit_flash: float = 0.0
var _protected_time: float = 0.0
var _dead: bool = false
var _applied_aura_radius: float = -1.0
var _look: ModelLook
var _scene_time: float = 0.0
var _aura_material: StandardMaterial3D
var _ring_material: StandardMaterial3D
var _shown_sight: float = -1.0
var _aura_alpha: float = 0.18
var _ring_alpha: float = 0.75

@onready var weapons: WeaponSystem = get_node_or_null("Weapons") as WeaponSystem
@onready var _visual: Node3D = $Visual
@onready var _body: MeshInstance3D = $Visual/Body
@onready var _arrow: MeshInstance3D = get_node_or_null("Arrow") as MeshInstance3D
@onready var _aura: MeshInstance3D = $Aura
@onready var _aura_ring: MeshInstance3D = $AuraRing


func _ready() -> void:
	if data == null:
		push_error("Guardian: no GuardianData assigned")
		set_physics_process(false)
		return
	hp = data.max_hp
	if fury_config == null:
		fury_config = FuryConfig.new()
	fury = FuryState.new(fury_config)
	if data.mesh != null:
		_body.mesh = data.mesh
	if data.material != null:
		_body.material_override = data.material
	_visual.scale = Vector3.ONE * data.body_scale
	_look = ModelLook.new(_body.material_override as ShaderMaterial, data.rig)
	var nodes: Array[GeometryInstance3D] = [_body]
	_look.wear(nodes)
	if _arrow != null:
		_arrow.position.y = ARROW_HEIGHT * data.body_scale
	_make_aura_unique()
	_apply_aura(0.0)
	EventBus.unit_converted.connect(_on_unit_converted)


func _physics_process(delta: float) -> void:
	if crowd != null:
		fury.update(crowd.ally_count, delta)
	var input: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if _dead:
		input = Vector2.ZERO
	velocity = GuardianMotor.step_velocity(velocity, input, data, delta, fury.speed_multiplier() * speed_bonus)
	var thrown: bool = _dash_left > 0.0 and not _dead
	if thrown:
		# The last tick is only as long as what is left, so that the metres are the promised ones.
		velocity = _dash_velocity * minf(_dash_left / delta, 1.0)
		_dash_left -= delta
	move_and_slide()
	if thrown and _dash_left <= 0.0:
		velocity = velocity.limit_length(data.move_speed)
	if is_finite(arena_half_size):
		global_position = GuardianMotor.clamp_to_arena(global_position, arena_half_size, data.body_radius)
	var horizontal: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	if horizontal.length() > MIN_FACING_SPEED:
		var target_yaw: float = GuardianMotor.yaw_for_direction(horizontal)
		_visual.rotation.y = rotate_toward(_visual.rotation.y, target_yaw, data.turn_speed * delta)
	if _invulnerable_time > 0.0:
		_invulnerable_time = maxf(_invulnerable_time - delta, 0.0)
	_protected_time = maxf(_protected_time - delta, 0.0)
	step_aura_boost(delta)


## A movement of the rig (a blow of a weapon, the ability).
func play_motion(id: StringName) -> void:
	if not _dead:
		_look.play(id)


## A movement that has to be seen even if the game stops: the fall, the cheer at sunrise.
func play_scene(id: StringName, seconds: float) -> void:
	_look.play(id)
	var scene: Tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_ignore_time_scale(true)
	scene.tween_method(_step_scene, 0.0, seconds, seconds)


## While the tree is paused _process is quiet and the scene moves the body by itself.
func _step_scene(at: float) -> void:
	if get_tree().paused:
		_look.look_aside(PI - _visual.rotation.y)
		_look.step(maxf(at - _scene_time, 0.0))
		_fade_flash(maxf(at - _scene_time, 0.0))
	_scene_time = at


## Look "Guardião Dourado" (challenge 12): gold paint with light edges.
func set_golden(on: bool) -> void:
	_look.set_tint(GOLDEN_TINT, GOLDEN_TINT_AMOUNT if on else 0.0)
	_look.set_fire(GOLDEN_FEATHERS, GOLDEN_FEATHERS_AMOUNT if on else 0.0)


## Altar de Luz: [param multiplier] times the radius for [param seconds].
func boost_aura(multiplier: float, seconds: float) -> void:
	aura_boost = multiplier
	_aura_boost_left = seconds


## Luz Acesa: the light opens to [param radius] metres for [param seconds] (0 = back to normal).
func flood_aura(radius: float, seconds: float) -> void:
	if radius > 0.0:
		_flood_radius = radius
	_flood_left = seconds


## Birra: [param size] times bigger for [param seconds].
func grow(size: float, seconds: float) -> void:
	_grown = size
	_grown_left = seconds


func aura_boost_left() -> float:
	return _aura_boost_left


func step_aura_boost(delta: float) -> void:
	_aura_boost_left = maxf(_aura_boost_left - delta, 0.0)
	_flood_left = maxf(_flood_left - delta, 0.0)
	_flood_blend = move_toward(_flood_blend, 1.0 if _flood_left > 0.0 else 0.0, delta / AURA_BOOST_EASE)
	_grown_left = maxf(_grown_left - delta, 0.0)
	_grown_blend = move_toward(_grown_blend, 1.0 if _grown_left > 0.0 else 0.0, delta / AURA_BOOST_EASE)
	_aura_boost_blend = move_toward(_aura_boost_blend, 1.0 if _aura_boost_left > 0.0 else 0.0, delta / AURA_BOOST_EASE)


func _process(delta: float) -> void:
	if fury == null:
		return
	_apply_aura(fury.blend)
	var place: Vector3 = get_global_transform_interpolated().origin
	# Her light is the lamp of the whole room.
	RoomLight.set_lamp(place, aura_radius(), RoomLight.CANDLE.lerp(fury_config.aura_color, fury.blend * 0.7))
	_visual.scale = Vector3.ONE * data.body_scale * lerpf(1.0, _grown, smoothstep(0.0, 1.0, _grown_blend)) * (1.0 + GROWN_IN_CREW * maxf(_shown_sight, 0.0))
	_look.look_aside(PI - _visual.rotation.y)
	_look.walk(place, delta, STEP_LENGTH, data.move_speed)
	_look.set_aura(fury_config.aura_color, fury.blend * FURY_GLOW)
	_fade_flash(delta)
	if crowd != null:
		_show_sight(crowd.sight)


## The white of a hit goes away in HIT_FLASH_SECONDS.
## A big crew hides her: her outline gets wide and an arrow shows where she is.
func _show_sight(amount: float) -> void:
	if is_equal_approx(amount, _shown_sight):
		return
	_shown_sight = amount
	_look.set_outline_width(lerpf(OUTLINE, OUTLINE_IN_CREW, amount))
	if _arrow != null:
		_arrow.visible = amount > 0.01
		(_arrow.mesh.surface_get_material(0) as ShaderMaterial).set_shader_parameter(&"amount", amount)


func has_arrow() -> bool:
	return _arrow != null and _arrow.visible


func _fade_flash(delta: float) -> void:
	if _hit_flash <= 0.0:
		return
	_hit_flash = maxf(_hit_flash - delta / HIT_FLASH_SECONDS, 0.0)
	_look.set_flash(_hit_flash)


## 1 = just hit, 0 = its usual colours.
func hit_flash() -> float:
	return _hit_flash


## Applies one hit from [param source] (melee, hunter, a mark's id...). Ignored while
## invulnerable or dead, and never more than GuardianData.max_hit_fraction of the max hp.
## With F5 (invincible) the hp never drops below 1, so the hit is still shown but the run
## cannot end.
func take_damage(amount: float, source: StringName = &"") -> void:
	if _dead or safe or amount <= 0.0 or _invulnerable_time > 0.0 or _protected_time > 0.0:
		return
	if body_patches != null and body_patches.hold():
		_invulnerable_time = data.hit_invulnerability
		_look.play(&"hurt")
		return
	amount = minf(amount * damage_taken_multiplier, max_hp() * data.max_hit_fraction)
	last_hit_source = source
	hp -= amount
	if GameState.guardian_invincible:
		hp = maxf(hp, 1.0)
	hp = maxf(hp, 0.0)
	_invulnerable_time = data.hit_invulnerability
	_look.play(&"hurt")
	_hit_flash = 1.0
	_look.set_flash(1.0)
	EventBus.guardian_damaged.emit(amount, hp)
	if hp <= 0.0:
		_dead = true
		play_scene(&"fall", FALL_SECONDS)
		died.emit()


## The patches sewn on her body (BodyPatches), and how many of her holes are closed (0..1, the
## holey sock).
func show_patches(count: int, colors: PackedColorArray) -> void:
	_look.set_patches(count, colors)


func show_mended(part: float) -> void:
	_look.set_mended(part)


## Nothing hurts her for [param seconds] (a Truque or a Badalada), without the flash of a hit.
func protect(seconds: float) -> void:
	_protected_time = maxf(_protected_time, seconds)


func is_protected() -> bool:
	return _protected_time > 0.0


## Thrown along [param way] (metres on the ground) in [param seconds] (Elástico).
func launch(way: Vector3, seconds: float) -> void:
	_dash_left = maxf(seconds, 0.05)
	_dash_velocity = Vector3(way.x, 0.0, way.z) / _dash_left


## Tumble in the direction the player walks (or faces).
func dash(distance: float, seconds: float, motion: StringName) -> void:
	var input: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var way: Vector2 = input.normalized() if input.length() > 0.2 else facing()
	_dash_left = maxf(seconds, 0.05)
	_dash_velocity = Vector3(way.x, 0.0, way.y) * distance / _dash_left
	play_motion(motion)


func heal(amount: float) -> void:
	if _dead or amount <= 0.0:
		return
	hp = minf(hp + amount, max_hp())


## End of a wave: part of the max hp comes back (GuardianData.wave_end_heal_fraction).
func heal_after_wave() -> void:
	heal(max_hp() * maxf(data.wave_end_heal_fraction + wave_heal_bonus, 0.0) * data.wave_heal_factor)


func max_hp() -> float:
	var most: float = data.max_hp + bonus_max_hp
	return minf(most, data.max_hp_limit) if data.max_hp_limit > 0.0 else most


## Reads the Guardian stats of the run's StatModifiers (Dons and relics). A higher max hp
## also heals by the increase.
func apply_stats(stats: StatModifiers) -> void:
	var new_bonus: float = stats.value(StatModifierData.Stat.GUARDIAN_MAX_HP)
	var gained: float = new_bonus - bonus_max_hp
	bonus_max_hp = new_bonus
	if gained > 0.0 and not _dead:
		hp += gained
	hp = minf(hp, max_hp())
	damage_taken_multiplier = stats.multiplier(StatModifierData.Stat.GUARDIAN_DAMAGE_TAKEN)
	aura_bonus = stats.value(StatModifierData.Stat.AURA_RADIUS)
	speed_bonus = stats.multiplier(StatModifierData.Stat.GUARDIAN_SPEED)
	wave_heal_bonus = stats.value(StatModifierData.Stat.WAVE_HEAL)


func is_dead() -> bool:
	return _dead


func is_invulnerable() -> bool:
	return _invulnerable_time > 0.0


func is_furious() -> bool:
	return fury != null and fury.active


## Multiplier for the Guardian's own attacks (Fury).
func damage_multiplier() -> float:
	return fury.damage_multiplier() if fury != null else 1.0


func facing_yaw() -> float:
	return _visual.rotation.y


## Direction on the ground it looks at (x, z).
func facing() -> Vector2:
	return Vector2(-sin(_visual.rotation.y), -cos(_visual.rotation.y))


## Shows the finds of the run on her (only looks).
func wear_finds(relics: Array[RelicData]) -> void:
	if data.mesh != null:
		_body.mesh = SockFinds.dress(data, relics)


## Copies of what the replay and the Card da Partida show: the body (first), the aura and
## its ring, with the looks of this moment.
func picture_parts() -> Array[MeshInstance3D]:
	var parts: Array[MeshInstance3D] = []
	for source: MeshInstance3D in [_body, _aura, _aura_ring]:
		var part: MeshInstance3D = MeshInstance3D.new()
		part.name = source.name
		part.mesh = source.mesh.duplicate() as Mesh if source != _body else source.mesh
		part.position = source.position
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parts.append(part)
	parts[0].material_override = _look.material
	return parts


## Current Aura de Luz radius: base + passive + upgrades (capped at aura_radius_max), plus
## Fury (which grows in smoothly).
func aura_radius() -> float:
	var radius: float = usual_aura_radius()
	return lerpf(radius, maxf(radius, _flood_radius), smoothstep(0.0, 1.0, _flood_blend))


## Without the Luz Acesa.
func usual_aura_radius() -> float:
	var radius: float = minf(data.aura_radius + aura_bonus, maxf(data.aura_radius_max, data.aura_radius))
	if fury != null:
		radius += fury.aura_bonus()
	return radius * lerpf(1.0, aura_boost, smoothstep(0.0, 1.0, _aura_boost_blend))


func _on_unit_converted(_unit_type: StringName, _position: Vector3, _source: StringName) -> void:
	if fury != null:
		heal(fury.heal_per_conversion())


## The aura meshes and materials come from the scene file; copy them so changing the
## radius or the colour never leaks into another instance or into the next run.
func _make_aura_unique() -> void:
	_aura.mesh = _aura.mesh.duplicate() as Mesh
	_aura_ring.mesh = _aura_ring.mesh.duplicate() as Mesh
	var disc: PrimitiveMesh = _aura.mesh as PrimitiveMesh
	var ring: PrimitiveMesh = _aura_ring.mesh as PrimitiveMesh
	_aura_material = disc.material.duplicate() as StandardMaterial3D
	_ring_material = ring.material.duplicate() as StandardMaterial3D
	disc.material = _aura_material
	ring.material = _ring_material
	_aura_alpha = _aura_material.albedo_color.a
	_ring_alpha = _ring_material.albedo_color.a


func _apply_aura(blend: float) -> void:
	var color: Color = AURA_GOLD.lerp(fury_config.aura_color, blend)
	_aura_material.albedo_color = Color(color, _aura_alpha)
	_ring_material.albedo_color = Color(color, _ring_alpha)
	var radius: float = aura_radius()
	if is_equal_approx(radius, _applied_aura_radius):
		return
	_applied_aura_radius = radius
	var disc: CylinderMesh = _aura.mesh as CylinderMesh
	if disc != null:
		disc.top_radius = radius
		disc.bottom_radius = radius
	var torus: TorusMesh = _aura_ring.mesh as TorusMesh
	if torus != null:
		var thickness: float = torus.outer_radius - torus.inner_radius
		torus.outer_radius = radius
		torus.inner_radius = maxf(radius - thickness, 0.0)
