class_name BossSummonAttack
extends BossAttackData
## Howl: the boss stops, howls and calls [member count] [member unit] into the crowd around
## itself (Lobisomem: 10 Morcegos).

@export var unit: UnitData
@export_range(1, 100, 1) var count: int = 10
@export_range(0.5, 20.0, 0.1, "suffix:m") var radius: float = 3.5
## Wind-up before the units appear, and the pause after.
@export_range(0.0, 5.0, 0.05, "suffix:s") var windup_seconds: float = 0.7
@export_range(0.0, 5.0, 0.05, "suffix:s") var recover_seconds: float = 0.5


func begin(boss: Boss) -> void:
	boss.attack_stage = 0
	boss.set_pose_scale(1.0)
	AudioManager.play_sfx(sfx)


func tick(boss: Boss, _delta: float) -> bool:
	var t: float = boss.attack_time
	if boss.attack_stage == 0:
		boss.set_pose_scale(1.0 + 0.18 * clampf(t / maxf(windup_seconds, 0.01), 0.0, 1.0))
		if t >= windup_seconds:
			boss.attack_stage = 1
			boss.set_pose_scale(1.0)
			boss.summon(unit, count, radius)
	return t >= windup_seconds + recover_seconds
