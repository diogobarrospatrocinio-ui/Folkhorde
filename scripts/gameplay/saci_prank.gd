class_name SaciPrank
extends Node3D
## Personality (design section 7): now and then an allied top (id "saci") steals the wind-up
## key of an enemy nearby, laughs and vanishes in a little vortex for a moment. Only looks: it uses the
## cosmetic RNG and the units go on fighting as if nothing had happened.

enum Step { WAITING, THEFT, VORTEX }

const SACI: StringName = &"saci"
const TRIES: int = 6
const RETRY_SECONDS: float = 1.5
const KEY_COLOR: Color = Color(1.0, 0.78, 0.25)
const VORTEX_SCALE: float = 0.55
const ARC_HEIGHT: float = 2.2
## Part of the vortex during which the Saci cannot be seen.
const GONE_FROM: float = 0.25
const GONE_TO: float = 0.8

var crowd: CrowdManager
var config: JuiceConfig
var particles: ParticlePool
## Pranks played (tests, run log).
var pranks_total: int = 0

var _step: Step = Step.WAITING
var _wait: float = 0.0
var _time: float = 0.0
var _saci: int = -1
var _from: Vector3 = Vector3.ZERO
var _last_place: Vector3 = Vector3.ZERO
var _key: Node3D
var _vortex: MeshInstance3D
var _laugh: Label3D
var _found: PackedInt32Array = PackedInt32Array()


func setup(crowd_manager: CrowdManager, juice: JuiceConfig, pool: ParticlePool) -> void:
	crowd = crowd_manager
	config = juice
	particles = pool
	_found.resize(crowd.unit_capacity())
	_wait = config.prank_first_seconds
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_build()


func is_playing() -> bool:
	return _step != Step.WAITING


func _process(delta: float) -> void:
	if crowd != null:
		advance(delta)


func advance(delta: float) -> void:
	if _step == Step.WAITING:
		_wait -= delta
		if _wait <= 0.0 and not try_prank():
			_wait = RETRY_SECONDS
		return
	if not crowd.is_alive(_saci) or crowd.get_team(_saci) != CrowdManager.TEAM_ALLY:
		_finish()
		return
	_time += delta
	_last_place = crowd.get_unit_position(_saci)
	if _step == Step.THEFT:
		var u: float = clampf(_time / config.prank_theft_seconds, 0.0, 1.0)
		var to: Vector3 = _head()
		_key.position = _from.lerp(to, u) + Vector3(0.0, sin(u * PI) * ARC_HEIGHT, 0.0)
		_key.rotation = Vector3(0.0, u * 5.0, sin(u * TAU) * 0.6)
		if u >= 1.0:
			_laugh_now()
		return
	var v: float = clampf(_time / config.prank_vortex_seconds, 0.0, 1.0)
	var grow: float = sin(v * PI)
	_vortex.position = Vector3(_last_place.x, ActionSystem.TORNADO_HEIGHT * 0.5 * VORTEX_SCALE, _last_place.z)
	_vortex.scale = Vector3(0.4 + 0.9 * grow, grow, 0.4 + 0.9 * grow) * VORTEX_SCALE
	_key.visible = v < GONE_FROM
	_key.position = _head()
	_laugh.position = _last_place + Vector3(0.0, 2.3 + v * 1.2, 0.0)
	_laugh.modulate.a = 1.0 - smoothstep(0.7, 1.0, v)
	crowd.hide_unit(_saci if v > GONE_FROM and v < GONE_TO else -1)
	if v >= 1.0:
		_finish()


## Looks for a top of the crew with an enemy within reach. False if there is none now.
func try_prank() -> bool:
	var saci_type: int = crowd.type_index_of(SACI)
	var count: int = crowd.living_units(CrowdManager.TEAM_ALLY, _found)
	var rng: RandomNumberGenerator = GameState.rng_cosmetic
	var tries: int = 0
	var start: int = rng.randi_range(0, maxi(count - 1, 0))
	for k: int in count:
		var i: int = _found[(start + k) % count]
		if crowd.get_type_index(i) != saci_type or crowd.is_sewn(i):
			continue
		tries += 1
		var victim: int = crowd.get_nearest(crowd.get_unit_position(i), CrowdManager.TEAM_ENEMY, config.prank_reach)
		if victim >= 0:
			_begin(i, victim)
			return true
		if tries >= TRIES:
			break
	return false


func _begin(saci: int, victim: int) -> void:
	pranks_total += 1
	_saci = saci
	_step = Step.THEFT
	_time = 0.0
	_from = crowd.get_unit_position(victim)
	_from.y = crowd.get_unit_top(victim)
	_last_place = crowd.get_unit_position(saci)
	_key.position = _from
	_key.scale = Vector3.ONE
	_key.visible = true
	print("[saci] stole the key of a %s" % crowd.unit_types[crowd.get_type_index(victim)].id)


func _laugh_now() -> void:
	_step = Step.VORTEX
	_time = 0.0
	_vortex.visible = true
	_laugh.text = tr(&"SACI_LAUGH")
	_laugh.visible = true
	AudioManager.play_sfx(&"saci_laugh")
	if particles != null:
		particles.ring(Vector3(_last_place.x, 0.3, _last_place.z), Color(1.0, 0.9, 0.6), 10, 3.0, 2.5)


func _head() -> Vector3:
	return Vector3(_last_place.x, crowd.get_unit_top(_saci) + 0.1, _last_place.z)


func _finish() -> void:
	_step = Step.WAITING
	_wait = GameState.rng_cosmetic.randf_range(config.prank_min_seconds, maxf(config.prank_max_seconds, config.prank_min_seconds))
	_saci = -1
	crowd.hide_unit(-1)
	_key.visible = false
	_vortex.visible = false
	_laugh.visible = false


func _build() -> void:
	_key = Node3D.new()
	_key.name = "Key"
	add_child(_key)
	var brass: StandardMaterial3D = StandardMaterial3D.new()
	brass.albedo_color = KEY_COLOR
	brass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var stem: CylinderMesh = CylinderMesh.new()
	stem.top_radius = 0.06
	stem.bottom_radius = 0.06
	stem.height = 0.4
	stem.radial_segments = 8
	stem.rings = 1
	stem.material = brass
	var wing: TorusMesh = TorusMesh.new()
	wing.inner_radius = 0.1
	wing.outer_radius = 0.24
	wing.rings = 12
	wing.ring_segments = 6
	wing.material = brass
	for part: Array in [[stem, Vector3(0.0, 0.2, 0.0)], [wing, Vector3(-0.2, 0.52, 0.0)], [wing, Vector3(0.2, 0.52, 0.0)]]:
		var node: MeshInstance3D = MeshInstance3D.new()
		node.mesh = part[0] as Mesh
		node.position = part[1] as Vector3
		node.rotation.x = PI * 0.5 if part[0] == wing else 0.0
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_key.add_child(node)
	_vortex = MeshInstance3D.new()
	_vortex.name = "Vortex"
	_vortex.mesh = ActionSystem.tornado_mesh()
	_vortex.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_vortex)
	_laugh = Label3D.new()
	_laugh.name = "Laugh"
	_laugh.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_laugh.no_depth_test = true
	_laugh.render_priority = 8
	_laugh.outline_render_priority = 7
	_laugh.font_size = 64
	_laugh.outline_size = 16
	_laugh.pixel_size = 0.011
	_laugh.modulate = Color(1.0, 0.9, 0.5)
	add_child(_laugh)
	_key.visible = false
	_vortex.visible = false
	_laugh.visible = false
