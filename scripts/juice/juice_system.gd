class_name JuiceSystem
extends Node
## Basic juice (design section 12.5) wired to EventBus: the Onda de Purificação effect
## (slow motion, golden flash, giant "+N!", shake, camera pull-back, bell/choir), shake on
## strong hits and on Guardian hits, hit-stop, death and conversion particles, and the
## placeholder sounds. Purely cosmetic: it never changes gameplay results (cosmetic RNG).
## All parameters come from JuiceConfig.

const ALLY_PARTICLE_COLOR: Color = Color(1.0, 0.82, 0.35)
## Sound pitch of an ally's death (lower than an enemy's).
const ALLY_DEATH_PITCH: float = 0.75
## Seconds between two "hit" sounds of the melee crowd.
const CROWD_HIT_SOUND_INTERVAL: float = 0.09

@export var config: JuiceConfig

var crowd: CrowdManager
var camera: FollowCamera
var time_scale: TimeScaleController
var overlay: JuiceOverlay
var particles: ParticlePool
## Effects shown (tests, the run log).
var purification_effects: int = 0

var _type_colors: Dictionary[StringName, Color] = {}
var _last_melee_hits: int = 0
var _hit_sound_cooldown: float = 0.0


func _ready() -> void:
	if config == null:
		config = JuiceConfig.new()
	EventBus.purification_wave.connect(_on_purification_wave)
	EventBus.elite_defeated.connect(_on_elite_defeated)
	EventBus.strong_hit.connect(_on_strong_hit)
	EventBus.guardian_damaged.connect(_on_guardian_damaged)
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.ally_died.connect(_on_ally_died)
	EventBus.unit_converted.connect(_on_unit_converted)
	EventBus.units_merged.connect(_on_units_merged)
	EventBus.luz_collected.connect(_on_luz_collected)


func setup(crowd_manager: CrowdManager, follow_camera: FollowCamera, controller: TimeScaleController, juice_overlay: JuiceOverlay, pool: ParticlePool) -> void:
	crowd = crowd_manager
	camera = follow_camera
	time_scale = controller
	overlay = juice_overlay
	particles = pool
	if camera != null:
		camera.juice = config
	_type_colors.clear()
	if crowd != null:
		for unit: UnitData in crowd.unit_types:
			_type_colors[unit.id] = unit.base_color
		_last_melee_hits = crowd.melee_hits_total


func _physics_process(delta: float) -> void:
	# One "hit" sound for the crowd's melee, rate-limited (never one per hit).
	if crowd == null:
		return
	_hit_sound_cooldown -= delta
	var hits: int = crowd.melee_hits_total
	if hits != _last_melee_hits and _hit_sound_cooldown <= 0.0:
		_hit_sound_cooldown = CROWD_HIT_SOUND_INTERVAL
		AudioManager.play_sfx(&"hit")
	_last_melee_hits = hits


## The full Onda de Purificação effect (design section 4).
func play_purification(at: Vector3, count: int) -> void:
	purification_effects += 1
	if time_scale != null:
		time_scale.slow_motion(config.purification_slow_seconds, config.purification_time_scale)
	if overlay != null:
		overlay.flash(config.flash_alpha, config.flash_seconds, config.flash_color)
		overlay.big_text(tr(&"PURIFICATION_COUNT") % count, config.big_text_seconds, config.big_text_color, config.big_text_font_size)
	if camera != null:
		camera.add_trauma(config.purification_trauma)
		camera.pull_back(config.purification_pull_back, config.pull_back_seconds)
	if particles != null:
		particles.burst(at + Vector3(0.0, 0.8, 0.0), config.conversion_particle_color, config.particles_per_death * 6, 3.0, 2.0)
	AudioManager.play_sfx(&"purification")


func _on_purification_wave(position: Vector3, count: int) -> void:
	play_purification(position, count)


func _on_elite_defeated(_unit_type: StringName, _position: Vector3) -> void:
	if camera != null:
		camera.add_trauma(config.elite_fall_trauma)
	AudioManager.play_sfx(&"elite_fall")


func _on_strong_hit(_position: Vector3, strength: float) -> void:
	if time_scale != null:
		time_scale.hit_stop(config.hit_stop_seconds, config.hit_stop_time_scale, config.hit_stop_cooldown)
	if camera != null:
		camera.add_trauma(config.boss_hit_trauma * strength)
	AudioManager.play_sfx(&"hit", 0.8)


func _on_guardian_damaged(_amount: float, _hp_left: float) -> void:
	if camera != null:
		camera.add_trauma(config.guardian_hit_trauma)


func _on_enemy_killed(unit_type: StringName, position: Vector3, _inside_aura: bool) -> void:
	if particles != null:
		var color: Color = _type_colors.get(unit_type, Color(0.6, 0.3, 0.8)) as Color
		particles.burst(position, color, config.particles_per_death)
	AudioManager.play_sfx(&"death")


func _on_ally_died(_unit_type: StringName, position: Vector3) -> void:
	if particles != null:
		particles.burst(position, ALLY_PARTICLE_COLOR, config.particles_per_death)
	AudioManager.play_sfx(&"death", ALLY_DEATH_PITCH)


func _on_unit_converted(_unit_type: StringName, position: Vector3, source: StringName) -> void:
	if particles != null:
		particles.burst(position + Vector3(0.0, 0.3, 0.0), config.conversion_particle_color, config.particles_per_death, 2.0)
	# A mass conversion has its own choir; the single bell would only add noise.
	if source != &"purification":
		AudioManager.play_sfx(&"conversion")


func _on_units_merged(_unit_type: StringName, _new_level: int) -> void:
	AudioManager.play_sfx(&"fusion")


func _on_luz_collected(_amount: int, _position: Vector3) -> void:
	AudioManager.play_sfx(&"luz_pickup")
