class_name BossEncircleAttack
extends BossAttackData
## The serpent runs around the Guardian in a closing circle: the body walls it in and burns.
## The way out is through the gap, or by cutting the body with the horde.

@export_range(0.5, 30.0, 0.1, "suffix:s") var seconds: float = 6.0
@export_range(1.0, 25.0, 0.1, "suffix:m") var start_radius: float = 8.0
@export_range(1.0, 25.0, 0.1, "suffix:m") var end_radius: float = 4.6
@export_range(1.0, 40.0, 0.1, "suffix:m/s") var speed: float = 11.0


func begin(boss: Boss) -> void:
	AudioManager.play_sfx(sfx)
	# The circle stays where the Guardian was when it began.
	boss.attack_point = boss.guardian_ground_position()


func tick(boss: Boss, delta: float) -> bool:
	var serpent: SerpentBoss = boss as SerpentBoss
	if serpent == null:
		return true
	var u: float = clampf(boss.attack_time / seconds, 0.0, 1.0)
	serpent.circle(boss.attack_point, lerpf(start_radius, end_radius, minf(u * 1.4, 1.0)), speed, delta)
	serpent.tick_contact(delta)
	return u >= 1.0
