class_name BossLeapAttack
extends BossAttackData
## Area leap: a circle is telegraphed on the ground where the Guardian stands; after
## telegraph_seconds the boss leaps there and everything inside the circle takes damage and
## is knocked back (allies and the Guardian).

@export_range(0.1, 5.0, 0.05, "suffix:s") var telegraph_seconds: float = 1.1
@export_range(0.1, 3.0, 0.05, "suffix:s") var leap_seconds: float = 0.55
@export_range(0.0, 10.0, 0.1, "suffix:m") var arc_height: float = 4.0
@export_range(0.5, 15.0, 0.1, "suffix:m") var radius: float = 4.0
@export_range(1.0, 40.0, 0.5, "suffix:m") var max_range: float = 14.0
@export_range(0.0, 1000.0, 0.5) var damage: float = 35.0
## Allies damaged by one landing at most (all of them are knocked back): without a cap, a
## leap on the Guardian hits the whole horde packed around it. 0 = no cap.
@export_range(0, 400, 1) var max_allies_hit: int = 12
## Damage to the Guardian if inside (allies around it do not absorb an area hit).
@export_range(0.0, 1000.0, 0.5) var guardian_damage: float = 20.0
@export_range(0.0, 30.0, 0.5, "suffix:m/s") var knockback: float = 7.0
@export_range(0.0, 3.0, 0.05, "suffix:s") var recover_seconds: float = 0.6
@export var land_sfx: StringName = &"elite_fall"


func begin(boss: Boss) -> void:
	boss.attack_stage = 0
	boss.attack_origin = boss.global_position
	var target: Vector3 = boss.guardian_ground_position()
	var offset: Vector3 = target - boss.attack_origin
	offset.y = 0.0
	if offset.length() > max_range:
		offset = offset.normalized() * max_range
	boss.attack_point = boss.clamp_to_arena(boss.attack_origin + offset)
	boss.show_telegraph(boss.attack_point, radius)
	AudioManager.play_sfx(sfx)


func tick(boss: Boss, _delta: float) -> bool:
	var t: float = boss.attack_time
	if boss.attack_stage == 0:
		boss.update_telegraph(clampf(t / telegraph_seconds, 0.0, 1.0), telegraph_seconds + leap_seconds - t)
		boss.set_pose_scale(1.0 - 0.15 * clampf(t / telegraph_seconds, 0.0, 1.0))
		if t >= telegraph_seconds:
			boss.attack_stage = 1
			boss.set_pose_scale(1.0)
		return false
	if boss.attack_stage == 1:
		var u: float = clampf((t - telegraph_seconds) / leap_seconds, 0.0, 1.0)
		var p: Vector3 = boss.attack_origin.lerp(boss.attack_point, u)
		p.y = arc_height * 4.0 * u * (1.0 - u)
		boss.update_telegraph(1.0, telegraph_seconds + leap_seconds - t)
		boss.global_position = p
		if u >= 1.0:
			boss.attack_stage = 2
			boss.hide_telegraph()
			boss.area_hit(boss.attack_point, radius, damage, guardian_damage, knockback, max_allies_hit)
			AudioManager.play_sfx(land_sfx)
		return false
	return t >= telegraph_seconds + leap_seconds + recover_seconds
