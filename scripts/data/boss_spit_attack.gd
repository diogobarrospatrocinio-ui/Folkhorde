class_name BossSpitAttack
extends BossAttackData
## A burst of projectiles (the horde's bodies block them): in a straight line at the
## Guardian after a marked warning (Boitatá), or opened as a fan.

@export var projectile: ProjectileAttackData
@export_range(1, 60, 1) var shots: int = 9
@export_range(0.0, 1.0, 0.01, "suffix:s") var shot_interval: float = 0.08
@export_range(0.0, 200.0, 0.5) var damage: float = 6.0
## 0 = every shot on the same line; otherwise the burst opens over this angle.
@export_range(0.0, 360.0, 1.0, "suffix:°") var fan_degrees: float = 0.0
@export_range(0.0, 5.0, 0.05, "suffix:s") var telegraph_seconds: float = 0.9
@export_range(0.2, 5.0, 0.05, "suffix:m") var telegraph_width: float = 1.1
@export_range(1.0, 60.0, 0.5, "suffix:m") var telegraph_length: float = 18.0
@export_range(0.0, 3.0, 0.05, "suffix:s") var recover_seconds: float = 0.5


func begin(boss: Boss) -> void:
	boss.attack_point = boss.guardian_ground_position()
	var to: Vector3 = boss.attack_point - boss.global_position
	boss.face(to)
	if fan_degrees <= 0.0:
		boss.show_telegraph_line(boss.global_position, to, telegraph_length, telegraph_width)
	AudioManager.play_sfx(sfx)


func tick(boss: Boss, _delta: float) -> bool:
	var t: float = boss.attack_time
	if t < telegraph_seconds:
		boss.update_telegraph_line(t / telegraph_seconds, telegraph_seconds - t)
		boss.set_pose_scale(1.0 + 0.15 * t / telegraph_seconds)
		return false
	boss.hide_telegraph()
	boss.set_pose_scale(1.0)
	var due: int = shots if shot_interval <= 0.0 else mini(int((t - telegraph_seconds) / shot_interval) + 1, shots)
	while boss.attack_stage < due:
		_shoot(boss, boss.attack_stage)
		boss.attack_stage += 1
	return t >= telegraph_seconds + shot_interval * float(shots) + recover_seconds


func _shoot(boss: Boss, n: int) -> void:
	var projectiles: ProjectileSystem = boss.crowd.projectiles
	if projectiles == null or projectile == null:
		return
	var from: Vector3 = boss.global_position
	var to: Vector3 = boss.attack_point - from
	to.y = 0.0
	if to.length() < 0.1:
		to = Vector3(0.0, 0.0, 1.0)
	if fan_degrees > 0.0 and shots > 1:
		var u: float = float(n) / float(shots - 1) - 0.5
		to = to.rotated(Vector3.UP, deg_to_rad(fan_degrees) * u)
	projectiles.fire(from + to.normalized() * boss.body_radius, from + to.normalized() * 20.0, projectile, damage)
