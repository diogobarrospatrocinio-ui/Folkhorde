class_name ChimeSystem
extends PowerRunner
## The Relógio and the Badalada (action `offering`). The clock fills with toys set free, dodges at
## the last instant, Truques that hit several enemies and elites that fall; it keeps its marks
## between waves. When the Badalada rings, the whole room notices: the bell, the light, the music
## and the eyes under the bed. The powers themselves are ChimeData. Child of the game scene, set
## up by Main.

signal rang(chime: ChimeData)

const SOURCE: StringName = &"chime"

@export var config: ChimeConfig

var chime: ChimeData
## 0 .. needed().
var marks: float = 0.0
var arena: Arena
var waves: WaveManager
var projectiles: ProjectileSystem
## The rule of the sock without allies (Main sets it; null = she has a crew).
var freed: FreedPower
var eyes: BedEyes

var _dodge_rest: float = 0.0
var _troop: MultiMeshInstance3D
var _paw: MeshInstance3D
var _wait_for_release: bool = false
## What the event interrupted.
var _track_before: StringName = &""


func _ready() -> void:
	credit = CrowdManager.Source.CHIME
	EventBus.unit_converted.connect(_on_unit_converted)
	EventBus.trick_landed.connect(_on_trick_landed)
	EventBus.elite_defeated.connect(_on_elite_defeated)


func setup(guardian_node: Guardian, crowd_manager: CrowdManager, action_system: ActionSystem) -> void:
	super(guardian_node, crowd_manager, action_system)
	var wanted: ChimeData = GameState.chosen_chime
	wear(wanted if config.chimes.has(wanted) else config.chimes[0])


func wear(wanted: ChimeData) -> void:
	chime = wanted.duplicate() as ChimeData
	marks = 0.0
	active_left = 0.0


func power_data() -> PowerData:
	return chime


func alone() -> bool:
	return crowd.no_allies


func _physics_process(delta: float) -> void:
	step(delta)
	if _wait_for_release:
		_wait_for_release = Input.is_action_pressed(&"offering")
	elif Input.is_action_just_pressed(&"offering"):
		use()


func hold_input() -> void:
	_wait_for_release = true


## Public so tests can drive it.
func step(delta: float) -> void:
	_dodge_rest = maxf(_dodge_rest - delta, 0.0)
	if active_left <= 0.0:
		return
	var before: CrowdManager.Source = _take_credit()
	active_left -= delta
	if guardian.is_dead():
		active_left = 0.0
	else:
		chime.step(self, delta)
	if active_left <= 0.0:
		_stop()
	_give_credit(before)


func is_ready() -> bool:
	return chime != null and not off and marks >= float(needed()) and active_left <= 0.0


## Marks that ring the Badalada (the find Relógio Adiantado takes some away).
func needed() -> int:
	return maxi(config.marks + roundi(GameState.stats.value(StatModifierData.Stat.CHIME_MARKS)), 1)


## 0 .. 1, as the face of the clock shows it: a clock that needs fewer marks starts ahead.
func filled() -> float:
	return clampf((marks + float(config.marks - needed())) / float(config.marks), 0.0, 1.0)


## Turns the hand of the clock by [param amount] marks. It rests while the Badalada rings.
func fill(amount: float) -> void:
	if chime == null or off or active_left > 0.0 or marks >= float(needed()) or amount <= 0.0:
		return
	var before: int = floori(marks)
	marks = minf(marks + amount * GameState.stats.multiplier(StatModifierData.Stat.CLOCK_SPEED), float(needed()))
	if marks >= float(needed()):
		AudioManager.play_sfx(&"clock_ready")
	elif floori(marks) > before:
		AudioManager.play_sfx(&"clock_tick", 0.9 + 0.03 * marks)


## The Badalada rings.
func use() -> bool:
	if not is_ready() or guardian.is_dead():
		return false
	marks = float(needed()) * clampf(GameState.stats.value(StatModifierData.Stat.OFFERING_ECHO), 0.0, 0.9)
	_begin_use(duration())
	_event()
	EventBus.chime_rang.emit(chime.id)
	rang.emit(chime)
	print("[chime] %s, wave %d" % [chime.id, GameState.wave])
	var before: CrowdManager.Source = _take_credit()
	chime.begin(self)
	_give_credit(before)
	return true


func duration() -> float:
	return chime.duration * GameState.stats.multiplier(StatModifierData.Stat.OFFERING_POWER) * GameState.stats.multiplier(StatModifierData.Stat.CHIME_LENGTH)


## The wave is over (or the run): everything goes back to normal and the visitors go home.
func end_wave() -> void:
	if active_left > 0.0:
		active_left = 0.0
		_stop()
	if crowd != null:
		crowd.dismiss_guests()


# --- What the kinds of Badalada use ---

func power(amount: float) -> float:
	return super(amount) * GameState.stats.multiplier(StatModifierData.Stat.OFFERING_POWER)


## The side of the screen nearest to [param way]: left, right, up or down.
func across(way: Vector2) -> Vector2:
	return Vector2(signf(way.x), 0.0) if absf(way.x) >= absf(way.y) else Vector2(0.0, signf(way.y))


func in_band(at: Vector3, way: Vector2, half_width: float, half_depth: float) -> PackedInt32Array:
	return _found.slice(0, crowd.get_units_in_band(at, way, half_width, half_depth, CrowdManager.TEAM_ENEMY, _found))


## Tempo Parado.
func freeze(on: bool) -> void:
	crowd.enemies_frozen = on
	if hazards != null:
		hazards.frozen = on
	if projectiles != null:
		projectiles.frozen = on
	if waves != null:
		waves.frozen = on
	if actions.ground_effects != null:
		actions.ground_effects.enemies_frozen = on
	var boss: Boss = crowd.boss
	if boss != null and is_instance_valid(boss) and (boss.is_hostile() or not on):
		boss.set_frozen(on)


## Soldiers of the parade, one instance each.
func show_troop(mesh: Mesh, material: Material, spots: PackedVector3Array, way: Vector2) -> void:
	if effects == null or mesh == null:
		return
	if _troop == null:
		_troop = MultiMeshInstance3D.new()
		_troop.name = "Troop"
		_troop.multimesh = MultiMesh.new()
		_troop.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		_troop.multimesh.mesh = mesh
		_troop.multimesh.instance_count = 200
		_troop.multimesh.custom_aabb = AABB(Vector3(-60.0, -1.0, -60.0), Vector3(120.0, 8.0, 120.0))
		_troop.material_override = material
		_troop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_troop.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		effects.add_child(_troop)
	_troop.visible = true
	var turn: Basis = Basis(Vector3.UP, atan2(-way.x, -way.y))
	var count: int = mini(spots.size(), _troop.multimesh.instance_count)
	for k: int in count:
		# Left, right, left, right.
		var beat: float = sin((_total - active_left) * 7.5 + float(k % 2) * PI)
		var spot: Vector3 = spots[k] + Vector3(0.0, absf(beat) * 0.22, 0.0)
		_troop.multimesh.set_instance_transform(k, Transform3D(turn * Basis(Vector3.BACK, beat * 0.12), spot))
	_troop.multimesh.visible_instance_count = count


func hide_troop() -> void:
	if _troop != null:
		_troop.visible = false


## The paw of the cat; [param way] 1 = towards the right.
func show_paw(mesh: Mesh, material: Material, at: Vector3, way: float) -> void:
	if effects == null or mesh == null:
		return
	if _paw == null:
		_paw = MeshInstance3D.new()
		_paw.name = "Paw"
		_paw.mesh = mesh
		_paw.material_override = material
		_paw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_paw.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		effects.add_child(_paw)
	_paw.visible = true
	_paw.global_position = at
	_paw.rotation = Vector3(0.0, 0.0, -0.16 * way)
	_paw.scale = Vector3(way, 1.0, 1.0)


func hide_paw() -> void:
	if _paw != null:
		_paw.visible = false


# --- The event ---

func _event() -> void:
	AudioManager.play_sfx(&"midnight_bell")
	AudioManager.play_sfx(chime.sfx)
	guardian.play_motion(chime.motion)
	if effects == null:
		return
	_track_before = AudioManager.music.current_id()
	AudioManager.music.play(config.music)
	effects.time_scale.freeze(config.stop_seconds)
	effects.overlay.flash(0.35, 0.35, chime.color)
	effects.light.play(place(), chime.color, 6.0, 0.9)
	effects.strikes.draw(Strikes.Kind.WAVE, Vector3(place().x, Strikes.GROUND_HEIGHT, place().z), 14.0, Color(chime.color, 0.6), 0.9)
	shake(config.trauma)
	if arena != null:
		arena.ring(chime.room_color, config.light_energy, config.light_seconds)
	if eyes != null:
		eyes.watch(guardian, active_left)


func _stop() -> void:
	chime.finish(self)
	if effects == null:
		return
	if AudioManager.music.current_id() == config.music:
		AudioManager.music.play(_track_before)
	if arena != null:
		arena.ring_over(config.light_seconds * 2.0)
	if eyes != null:
		eyes.close()


# --- What fills the clock ---

func _on_unit_converted(_unit_type: StringName, _position: Vector3, _source: StringName) -> void:
	fill(config.per_freed(GameState.wave, waves.wave_set.count() if waves != null else 15))


## HazardSystem.perfect_dodge (Main connects it).
func count_dodge(_at: Vector3) -> void:
	if _dodge_rest <= 0.0:
		_dodge_rest = config.dodge_pause
		fill(config.per_dodge)


func _on_trick_landed(_trick_id: StringName, hits: int) -> void:
	if hits >= config.several:
		fill(config.per_trick)


func _on_elite_defeated(_unit_type: StringName, _position: Vector3) -> void:
	fill(config.per_elite)
