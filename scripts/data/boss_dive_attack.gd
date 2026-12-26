class_name BossDiveAttack
extends BossAttackData
## The serpent sinks into the ground (it cannot be hit there), runs under the horde and comes
## up under the place where the Guardian was, marked on the ground before.

@export_range(0.5, 20.0, 0.1, "suffix:m") var depth: float = 3.0
@export_range(0.1, 5.0, 0.05, "suffix:s") var sink_seconds: float = 0.8
@export_range(0.0, 10.0, 0.05, "suffix:s") var travel_seconds: float = 0.9
@export_range(0.1, 5.0, 0.05, "suffix:s") var telegraph_seconds: float = 1.2
@export_range(0.1, 5.0, 0.05, "suffix:s") var rise_seconds: float = 1.1
@export_range(0.0, 20.0, 0.1, "suffix:m") var rise_height: float = 4.0
@export_range(1.0, 60.0, 0.5, "suffix:m/s") var speed: float = 9.0
@export_range(0.5, 15.0, 0.1, "suffix:m") var radius: float = 3.6
@export_range(0.0, 1000.0, 0.5) var damage: float = 25.0
@export_range(0, 400, 1) var max_allies_hit: int = 10
@export_range(0.0, 1000.0, 0.5) var guardian_damage: float = 8.0
@export_range(0.0, 30.0, 0.5, "suffix:m/s") var knockback: float = 7.0
@export var rise_sfx: StringName = &"elite_fall"


func begin(boss: Boss) -> void:
	boss.attack_origin = boss.global_position
	AudioManager.play_sfx(sfx)


func tick(boss: Boss, delta: float) -> bool:
	var serpent: SerpentBoss = boss as SerpentBoss
	if serpent == null:
		return true
	var t: float = boss.attack_time
	if boss.attack_stage == 0:
		# Sinking while it moves forward.
		serpent.steer(Vector2.ZERO, speed, delta)
		_set_height(boss, -depth * clampf(t / sink_seconds, 0.0, 1.0))
		serpent.tick_contact(delta)
		if t >= sink_seconds + travel_seconds:
			boss.attack_stage = 1
			boss.attack_time = 0.0
			boss.attack_origin = boss.global_position
			boss.attack_point = boss.clamp_to_arena(boss.guardian_ground_position())
			boss.show_telegraph(boss.attack_point, radius)
		return false
	if boss.attack_stage == 1:
		var u: float = clampf(t / telegraph_seconds, 0.0, 1.0)
		boss.update_telegraph(u, telegraph_seconds - t)
		var p: Vector3 = boss.attack_origin.lerp(boss.attack_point, u)
		p.y = -depth
		boss.global_position = p
		if u >= 1.0:
			boss.attack_stage = 2
			boss.attack_time = 0.0
			boss.hide_telegraph()
			boss.area_hit(boss.attack_point, radius, damage, guardian_damage, knockback, max_allies_hit)
			AudioManager.play_sfx(rise_sfx)
		return false
	# Out of the ground in an arc.
	var r: float = clampf(t / rise_seconds, 0.0, 1.0)
	serpent.steer(Vector2.ZERO, speed, delta)
	_set_height(boss, lerpf(-depth, 0.0, r) + rise_height * sin(PI * r))
	return r >= 1.0


func _set_height(boss: Boss, y: float) -> void:
	var p: Vector3 = boss.global_position
	boss.global_position = Vector3(p.x, y, p.z)
