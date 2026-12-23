class_name BossAreaSpellAttack
extends BossAttackData
## Circles marked on the ground that explode after a while: around the Guardian, or in a line
## from the boss through the Guardian, one after the other. They hurt, push and slow allies
## (units immune to slow are not slowed) and can leave corrupted ground.

enum Pattern { AROUND, LINE }

@export var pattern: Pattern = Pattern.AROUND
@export_range(1, 30, 1) var circles: int = 3
## Extra circles below the fury threshold (phase 2).
@export_range(0, 30, 1) var fury_circles: int = 2
@export_range(0.5, 15.0, 0.1, "suffix:m") var radius: float = 3.0
## AROUND: the others land within this distance of the Guardian. LINE: distance between two.
@export_range(0.5, 20.0, 0.1, "suffix:m") var spread: float = 6.0
@export_range(0.1, 5.0, 0.05, "suffix:s") var telegraph_seconds: float = 1.3
## LINE: delay between two explosions.
@export_range(0.0, 3.0, 0.01, "suffix:s") var stagger_seconds: float = 0.0
@export_range(0.0, 1000.0, 0.5) var damage: float = 20.0
@export_range(0, 400, 1) var max_allies_hit: int = 6
@export_range(0.0, 1000.0, 0.5) var guardian_damage: float = 8.0
@export_range(0.0, 30.0, 0.5, "suffix:m/s") var knockback: float = 4.0
@export_range(0.0, 20.0, 0.1, "suffix:s") var slow_seconds: float = 2.0
@export_range(0.0, 3.0, 0.05, "suffix:s") var recover_seconds: float = 0.5
@export var warning: GroundEffectData
## Marks the circles with the HazardSystem instead (over the horde, the same look as every
## other marked attack); its damage to the Guardian replaces guardian_damage.
@export var mark: HazardData
@export var aftermath: GroundEffectData
@export var blast_sfx: StringName = &"elite_fall"


func begin(boss: Boss) -> void:
	AudioManager.play_sfx(sfx)
	var g: Vector3 = boss.guardian_ground_position()
	var n: int = circles + (fury_circles if boss.fury else 0)
	boss.attack_points.clear()
	boss.danger_radius = radius
	var rng: RandomNumberGenerator = GameState.rng_combat
	var forward: Vector3 = g - boss.global_position
	forward.y = 0.0
	forward = forward.normalized() if forward.length() > 0.1 else Vector3(0.0, 0.0, 1.0)
	for k: int in n:
		var at: Vector3 = g
		if pattern == Pattern.LINE:
			at = boss.global_position + forward * (boss.body_radius + radius + spread * float(k))
		elif k > 0:
			var a: float = TAU * (float(k) + rng.randf_range(-0.3, 0.3)) / float(maxi(n - 1, 1))
			at = g + Vector3(cos(a), 0.0, sin(a)) * spread * rng.randf_range(0.7, 1.0)
		at.y = 0.0
		at = boss.clamp_to_arena(at)
		boss.attack_points.append(at)
		if mark != null and boss.crowd.hazards != null:
			boss.crowd.hazards.mark(mark, at, Vector2.ZERO, -1, telegraph_seconds - mark.warning() + stagger_seconds * float(k), 1.0, radius / maxf(mark.radius, 0.01))
		elif warning != null and boss.crowd.ground_effects != null:
			var seconds: float = telegraph_seconds + stagger_seconds * float(k)
			boss.crowd.ground_effects.spawn(warning, at, CrowdManager.TEAM_ENEMY, 1.0,
				radius / maxf(warning.radius, 0.01), 1.0, 0.0, seconds / maxf(warning.lifetime, 0.01))


func tick(boss: Boss, _delta: float) -> bool:
	var t: float = boss.attack_time
	boss.face(boss.guardian_ground_position() - boss.global_position)
	boss.set_pose_scale(1.0 + 0.12 * clampf(t / telegraph_seconds, 0.0, 1.0))
	var n: int = boss.attack_points.size()
	while boss.attack_stage < n and t >= telegraph_seconds + stagger_seconds * float(boss.attack_stage):
		_explode(boss, boss.attack_points[boss.attack_stage])
		# The answer to a blow can bring the boss down: its attack is already over.
		if boss.attack_points.size() < n:
			return false
		boss.attack_stage += 1
	if boss.attack_stage < n:
		return false
	return t >= telegraph_seconds + stagger_seconds * float(n) + recover_seconds


func _explode(boss: Boss, at: Vector3) -> void:
	var marked: bool = mark != null and boss.crowd.hazards != null
	boss.area_hit(at, radius, damage, 0.0 if marked else guardian_damage, knockback, max_allies_hit)
	if slow_seconds > 0.0:
		boss.slow_allies(at, radius, slow_seconds)
	if aftermath != null and boss.crowd.ground_effects != null:
		boss.crowd.ground_effects.spawn(aftermath, at, CrowdManager.TEAM_ENEMY, 1.0, radius / maxf(aftermath.radius, 0.01))
	AudioManager.play_sfx(blast_sfx)


func ground_marks() -> HazardData:
	return mark
