class_name BossMarkAttack
extends BossAttackData
## A boss attack made of marks on the ground (HazardSystem), which the horde does not block:
## a fan of lines from the boss (claws, fire breath), or lines that cross over the Guardian.
## The boss can run along the middle line.

enum Pattern { FAN, CROSS }

@export var hazard: HazardData
@export var pattern: Pattern = Pattern.FAN
@export_range(1, 24, 1) var lines: int = 3
## Extra lines below the fury threshold.
@export_range(0, 24, 1) var fury_lines: int = 2
## FAN: angle between the first and the last line. CROSS: the lines share a full turn.
@export_range(0.0, 360.0, 1.0, "suffix:°") var spread_degrees: float = 60.0
## Delay between two lines.
@export_range(0.0, 2.0, 0.01, "suffix:s") var stagger_seconds: float = 0.1
## The boss runs along the line aimed at the Guardian.
@export var boss_runs: bool = false
@export_range(0.0, 3.0, 0.05, "suffix:s") var recover_seconds: float = 0.6


func begin(boss: Boss) -> void:
	AudioManager.play_sfx(sfx)
	boss.attack_origin = boss.global_position
	boss.attack_point = boss.guardian_ground_position()
	var to: Vector3 = boss.attack_point - boss.attack_origin
	boss.face(to)
	var hazards: HazardSystem = boss.crowd.hazards
	if hazards == null or hazard == null:
		return
	var dir: Vector2 = Vector2(to.x, to.z).normalized() if Vector2(to.x, to.z).length() > 0.1 else Vector2(0.0, 1.0)
	var n: int = lines_now(boss)
	var turn: float = GameState.rng_combat.randf() * PI if pattern == Pattern.CROSS else 0.0
	for k: int in n:
		if pattern == Pattern.CROSS:
			var d: Vector2 = dir.rotated(turn + PI * float(k) / float(n))
			var from: Vector2 = Vector2(boss.attack_point.x, boss.attack_point.z) - d * hazard.length * 0.5
			var part: Vector2 = HazardSystem.clip_line(from, d, hazard.length, boss.arena_half_size)
			if part.y > part.x:
				from += d * part.x
				hazards.mark(hazard, Vector3(from.x, 0.0, from.y), d, -1, stagger_seconds * float(k), 1.0, 1.0, part.y - part.x)
		else:
			# The middle line first, then outwards.
			var step: int = ceili(float(k) * 0.5) * (1 if k % 2 == 1 else -1)
			var angle: float = deg_to_rad(spread_degrees) / float(maxi(n - 1, 1)) * float(step)
			hazards.mark(hazard, boss.attack_origin, dir.rotated(angle), -1, stagger_seconds * float(k))


func lines_now(boss: Boss) -> int:
	return lines + (fury_lines if boss.fury else 0)


func tick(boss: Boss, _delta: float) -> bool:
	if hazard == null:
		return true
	var t: float = boss.attack_time
	var warning: float = hazard.warning()
	if t < warning:
		boss.set_pose_scale(1.0 - 0.18 * t / warning)
		return false
	boss.set_pose_scale(1.0)
	var ends: float = warning + stagger_seconds * float(lines_now(boss) - 1)
	if boss_runs:
		var to: Vector3 = boss.attack_point - boss.attack_origin
		to.y = 0.0
		var run: float = minf((t - warning) * maxf(hazard.sweep_speed, 12.0), hazard.length)
		if to.length() > 0.1:
			boss.global_position = boss.clamp_to_arena(boss.attack_origin + to.normalized() * run)
		ends = maxf(ends, warning + hazard.length / maxf(hazard.sweep_speed, 12.0))
	return t >= ends + recover_seconds


func ground_marks() -> HazardData:
	return hazard
