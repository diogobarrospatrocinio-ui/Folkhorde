class_name CurseSystem
extends Node3D
## Maldição da Cuca (CurseConfig): decides at the start of each wave whether and when it comes
## (events RNG stream), shows the Cuca laughing in the sky and turns part of the horde back
## into enemies, a few per tick.

signal cursed(text_key: StringName, seconds: float, color: Color)

const MESH: Mesh = preload("res://assets/models/bosses/cuca.res")
const MATERIAL: ShaderMaterial = preload("res://assets/models/bosses/cuca_material.tres")
const RIG: RigData = preload("res://assets/models/bosses/cuca_rig.tres")
## Place in front of the camera, in metres: high in the picture.
const SKY_PLACE: Vector3 = Vector3(0.0, 1.55, -9.0)
const SKY_SCALE: float = 0.46

@export var config: CurseConfig

var crowd: CrowdManager
var waves: WaveManager
var camera: Camera3D
## The night being played (null = Night 1).
var night: RunModeData
## Seconds into the wave when it comes (INF = not this wave).
var due_at: float = INF
var curses_total: int = 0
var taken_total: int = 0

var _time: float = 0.0
## Seconds since she appeared, or -1.
var _shown_for: float = -1.0
var _to_take: int = -1
var _look: ModelLook
var _model: MeshInstance3D
var _allies: PackedInt32Array = PackedInt32Array()


func _ready() -> void:
	process_physics_priority = 14
	_model = MeshInstance3D.new()
	_model.mesh = MESH
	_model.visible = false
	add_child(_model)
	_look = ModelLook.new(MATERIAL, RIG)
	_look.wear([_model] as Array[GeometryInstance3D])
	EventBus.wave_started.connect(plan_wave)
	EventBus.wave_ended.connect(_on_wave_ended)


func setup(crowd_manager: CrowdManager, wave_manager: WaveManager, view: Camera3D) -> void:
	crowd = crowd_manager
	waves = wave_manager
	camera = view
	_allies.resize(crowd.unit_capacity())


## The same two draws in every wave, whatever comes out.
func plan_wave(wave: int) -> void:
	stop()
	_time = 0.0
	due_at = INF
	if config == null:
		return
	var roll: float = GameState.rng_events.randf()
	var at: float = GameState.rng_events.randf_range(config.earliest_seconds, config.latest_seconds)
	if is_cursed_wave(wave) and roll < chance():
		due_at = at


## WaveData.cuca_curse_eligible: waves 12 to 14 (earlier from the Noite da Maldição on).
func is_cursed_wave(wave: int) -> bool:
	var data: WaveData = waves.wave_set.wave(wave) if waves != null and waves.wave_set != null else null
	if data == null:
		return false
	return data.cuca_curse_eligible or (night != null and night.curse_from_wave > 0 and wave >= night.curse_from_wave and not data.is_boss_wave)


func chance() -> float:
	return maxf(night.curse_chance, config.chance_per_wave) if night != null else config.chance_per_wave


func is_active() -> bool:
	return _shown_for >= 0.0


func stop() -> void:
	_shown_for = -1.0
	_to_take = -1
	_model.visible = false


## She appears now (debug, tests, or when the time comes).
func start() -> void:
	due_at = INF
	_shown_for = 0.0
	_to_take = -1
	curses_total += 1
	print("[curse] the Cuca laughs in the sky (wave %d)" % GameState.wave)
	AudioManager.play_sfx(config.sfx)
	cursed.emit(config.text_key, config.warning_seconds + config.stay_seconds * 0.5, config.color)


func _physics_process(delta: float) -> void:
	if waves != null and not waves.running:
		return
	step(delta)


func step(delta: float) -> void:
	_time += delta
	if _time >= due_at:
		start()
	if _shown_for < 0.0:
		return
	_shown_for += delta
	if _shown_for >= config.warning_seconds:
		if _to_take < 0:
			_to_take = roundi(float(crowd.ally_count) * config.horde_fraction)
			var wanted: int = _to_take
			EventBus.horde_cursed.emit(wanted)
		_take(mini(config.per_tick, _to_take))
	if _shown_for >= config.warning_seconds + config.stay_seconds:
		stop()


## Random allies change sides (combat RNG stream); purified elites resist.
func _take(count: int) -> void:
	if count <= 0:
		return
	var total: int = crowd.living_units(CrowdManager.TEAM_ALLY, _allies)
	for n: int in count:
		_to_take -= 1
		if total <= 0:
			return
		var pick: int = GameState.rng_combat.randi_range(0, total - 1)
		var index: int = _allies[pick]
		_allies[pick] = _allies[total - 1]
		total -= 1
		var at: Vector3 = crowd.get_unit_position(index)
		var kind: StringName = crowd.unit_types[crowd.get_type_index(index)].id
		if crowd.corrupt_unit(index):
			taken_total += 1
			EventBus.ally_corrupted.emit(kind, at)


func _process(delta: float) -> void:
	if _shown_for < 0.0 or camera == null:
		_model.visible = false
		return
	var total: float = config.warning_seconds + config.stay_seconds
	var shown: float = smoothstep(0.0, 0.35, _shown_for) * (1.0 - smoothstep(total - 0.3, total, _shown_for))
	# Laughing: the whole body shakes up and down.
	var laugh: float = absf(sin(_shown_for * 14.0)) * 0.12
	var view: Transform3D = camera.get_camera_transform()
	_model.visible = shown > 0.01
	# Upright on the screen, looking at the player.
	var size: Vector3 = Vector3.ONE * SKY_SCALE * maxf(shown, 0.01)
	var turn: Basis = view.basis * Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.25)
	_model.global_transform = Transform3D(turn.scaled_local(size), view * (SKY_PLACE + Vector3(0.0, laugh, 0.0)))
	_look.set_flash(0.25 * laugh / 0.12)
	if not _look.pose.is_playing():
		_look.play(&"laugh")
	_look.step(delta)


func _on_wave_ended(_wave_number: int) -> void:
	due_at = INF
	stop()
