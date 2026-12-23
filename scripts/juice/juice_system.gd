class_name JuiceSystem
extends Node
## The juice (design section 12.5) wired to EventBus. Every event has its sound, its
## particles and its impact: hits, deaths, conversions, fusions, the Onda de Purificação (slow
## motion, golden flash, giant "+N!", shake, camera pull-back, choir), level-ups, altars, the
## bosses, the cauldrons and the mirror army of the Cuca, victory and defeat. Purely cosmetic:
## it never changes gameplay results (cosmetic RNG). All parameters come from JuiceConfig.

const ALLY_PARTICLE_COLOR: Color = Color(1.0, 0.82, 0.35)
## Sound pitch of an ally's death (lower than an enemy's).
const ALLY_DEATH_PITCH: float = 0.75
## Seconds between two "hit" sounds of the melee crowd.
const CROWD_HIT_SOUND_INTERVAL: float = 0.09
const HIT_SPARK_COLOR: Color = Color(1.0, 0.97, 0.85)
const HIT_SPARKS: int = 6
## Seconds between two purple bursts while the mirror army rises.
const RISE_BURST_INTERVAL: float = 0.05
const RISE_RADIUS: float = 9.0
const GUARDIAN_HIT_COLOR: Color = Color(1.0, 0.25, 0.2)

@export var config: JuiceConfig

var crowd: CrowdManager
var camera: FollowCamera
var time_scale: TimeScaleController
var overlay: JuiceOverlay
var particles: ParticlePool
var light: LightBurst
## Effects shown (tests, the run log).
var purification_effects: int = 0

var _type_colors: Dictionary[StringName, Color] = {}
var _last_melee_hits: int = 0
var _hit_sound_cooldown: float = 0.0
var _rise_left: float = 0.0
var _rise_next: float = 0.0
var _rise_center: Vector3 = Vector3.ZERO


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
	EventBus.level_up.connect(_on_level_up)
	EventBus.altar_activated.connect(_on_altar_activated)
	EventBus.boss_entered.connect(_on_boss_entered)
	EventBus.boss_recruited.connect(_on_boss_recruited)
	EventBus.boss_phase_changed.connect(_on_boss_phase_changed)
	EventBus.ally_corrupted.connect(_on_ally_corrupted)
	EventBus.cauldron_broken.connect(_on_cauldron_broken)


func setup(crowd_manager: CrowdManager, follow_camera: FollowCamera, controller: TimeScaleController, juice_overlay: JuiceOverlay, pool: ParticlePool, burst: LightBurst = null) -> void:
	light = burst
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
	if _rise_left > 0.0:
		_step_rise(delta)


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


func _on_strong_hit(position: Vector3, strength: float) -> void:
	if particles != null:
		particles.burst(position + Vector3(0.0, 0.6, 0.0), HIT_SPARK_COLOR, HIT_SPARKS, 1.0, 0.8)
	if time_scale != null:
		time_scale.hit_stop(config.hit_stop_seconds, config.hit_stop_time_scale, config.hit_stop_cooldown)
	if camera != null:
		camera.add_trauma(config.boss_hit_trauma * strength)
	AudioManager.play_sfx(&"hit", 0.8)


func _on_guardian_damaged(_amount: float, _hp_left: float) -> void:
	if camera != null:
		camera.add_trauma(config.guardian_hit_trauma)
	if particles != null and crowd != null:
		particles.burst(crowd.guardian_position + Vector3(0.0, 1.0, 0.0), GUARDIAN_HIT_COLOR, HIT_SPARKS, 1.0)
	AudioManager.play_sfx(&"guardian_hurt")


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
	if source != &"purification" and source != &"sunrise":
		AudioManager.play_sfx(&"conversion")


func _on_units_merged(_unit_type: StringName, new_level: int) -> void:
	if particles != null and crowd != null:
		var at: Vector3 = crowd.last_fusion_position
		particles.ring(Vector3(at.x, 0.25, at.z), config.conversion_particle_color, config.fusion_particles, config.fusion_ring_speed, 2.0, 1.0 + 0.25 * float(new_level - 1))
	AudioManager.play_sfx(&"fusion", 1.0 - 0.08 * float(new_level - 2))


func _on_level_up(_new_level: int, _choices: Array) -> void:
	if light != null and crowd != null:
		light.play(crowd.guardian_position, config.level_up_color, config.light_burst_radius, config.light_burst_seconds)
	if overlay != null:
		overlay.flash(config.level_up_flash_alpha, config.flash_seconds * 1.6, config.level_up_color)
	if camera != null:
		camera.add_trauma(config.level_up_trauma)
	AudioManager.play_sfx(&"level_up")


func _on_altar_activated(_altar_id: StringName, position: Vector3) -> void:
	if light != null:
		light.play(position, config.conversion_particle_color, config.light_burst_radius * 0.8, config.light_burst_seconds)
	if camera != null:
		camera.add_trauma(config.altar_trauma)


## The end of the cinematic entrance: the ground shakes under the boss.
func _on_boss_entered(_boss_id: StringName) -> void:
	if crowd == null or crowd.boss == null:
		return
	_impact(crowd.boss.global_position, crowd.boss.body_radius, config.curse_color)
	if camera != null:
		camera.add_trauma(config.boss_entrance_trauma)


func _on_boss_recruited(_boss_id: StringName) -> void:
	if light != null and crowd != null:
		light.play(crowd.guardian_position, config.big_text_color, config.light_burst_radius * 1.8, config.light_burst_seconds * 1.6)


func _on_boss_phase_changed(_boss_id: StringName, _phase: int, _mirror_bodies: int) -> void:
	if time_scale != null:
		time_scale.slow_motion(config.mirror_slow_seconds, config.mirror_time_scale)
	if overlay != null:
		overlay.flash(config.mirror_flash_alpha, config.mirror_slow_seconds, config.curse_color)
	if camera != null:
		camera.add_trauma(config.mirror_trauma)
		camera.pull_back(config.mirror_pull_back, config.pull_back_seconds * 1.6)
	if crowd != null and crowd.boss != null:
		_rise_center = crowd.boss.global_position
		_rise_left = config.mirror_rise_seconds
	AudioManager.play_sfx(&"mirror_rise")


func _on_ally_corrupted(_unit_type: StringName, position: Vector3) -> void:
	if particles != null:
		particles.burst(position + Vector3(0.0, 0.5, 0.0), config.curse_color, config.particles_per_death * 2, 3.0, 1.2)
	AudioManager.play_sfx(&"corrupt")


func _on_cauldron_broken(position: Vector3, _phase: int, _left: int) -> void:
	_impact(position, 1.2, config.curse_color)
	if camera != null:
		camera.add_trauma(config.cauldron_trauma)
	AudioManager.play_sfx(&"cauldron_break")


## Defeat: the picture freezes (Main pauses the game), flashes red and shakes once more.
func play_defeat() -> void:
	if overlay != null:
		overlay.flash(config.defeat_flash_alpha, config.end_screen_delay + 0.4, config.defeat_flash_color)
	if camera != null:
		camera.add_trauma(1.0)
	AudioManager.music.play(&"menu", &"defeat")


## Victory: the sun behind everything and the theme of the morning.
func play_victory() -> void:
	if overlay != null:
		overlay.show_sun(true)
	AudioManager.music.play(&"menu", &"victory")


func _impact(at: Vector3, body: float, color: Color) -> void:
	if particles != null:
		particles.ring(Vector3(at.x, 0.3, at.z), color, 26, 5.5 + body, 3.0, 1.6)
		particles.burst(Vector3(at.x, 0.8, at.z), color, 16, 4.0, 1.5)
	if light != null:
		light.play(at, color, 3.0 + body * 2.0, config.light_burst_seconds)


## The mirror army comes out of the ground: bursts all around the Cuca.
func _step_rise(delta: float) -> void:
	_rise_left -= delta
	_rise_next -= delta
	if _rise_next > 0.0 or particles == null:
		return
	_rise_next = RISE_BURST_INTERVAL
	var rng: RandomNumberGenerator = GameState.rng_cosmetic
	var out: Vector2 = Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * RISE_RADIUS
	particles.burst(_rise_center + Vector3(out.x, 0.2, out.y), config.curse_color, 8, 5.0, 1.3)


func _on_luz_collected(_amount: int, _position: Vector3) -> void:
	AudioManager.play_sfx(&"luz_pickup")
