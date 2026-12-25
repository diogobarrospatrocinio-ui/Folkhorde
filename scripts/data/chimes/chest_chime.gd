class_name ChestChime
extends ChimeData
## Baú Virado: the toy chest tips over and toys rain down. They fight until the wave ends;
## without a crew, they burst when they land.

@export_range(1, 60, 1) var count: int = 14
## Every so many waves they come one level higher.
@export_range(1, 15, 1) var level_every: int = 4
## Falls spread around the sock.
@export_range(1.0, 20.0, 0.5, "suffix:m") var spread: float = 8.0
@export_range(0.5, 10.0, 0.1, "suffix:m") var burst_radius: float = 2.8
@export_range(0.0, 200.0, 1.0) var burst_damage: float = 34.0

## The rain takes this part of the time.
const RAIN: float = 0.7

var _fallen: int = 0


func begin(_runner: ChimeSystem) -> void:
	_fallen = 0


func step(runner: ChimeSystem, _delta: float) -> void:
	var wanted: int = mini(floori(runner.progress() / RAIN * float(count)) + 1, count)
	while _fallen < wanted:
		_drop(runner)
		_fallen += 1


func level_in(wave: int) -> int:
	return 1 + floori(float(wave) / float(level_every))


func _drop(runner: ChimeSystem) -> void:
	var crowd: CrowdManager = runner.crowd
	var rng: RandomNumberGenerator = GameState.rng_combat
	var angle: float = rng.randf() * TAU
	var far: float = sqrt(rng.randf()) * spread
	var kind: int = rng.randi() % crowd.unit_types.size()
	var at: Vector3 = runner.inside(runner.place() + Vector3(cos(angle), 0.0, sin(angle)) * far)
	if runner.alone():
		# Straight onto an enemy, when there is one near.
		var target: int = crowd.get_nearest(at, CrowdManager.TEAM_ENEMY, spread)
		if target >= 0:
			at = crowd.get_unit_position(target)
		runner.blast(at, burst_radius, burst_damage, 0.0)
		runner.draw(Strikes.Kind.WAVE, at, burst_radius, color, 0.4)
	else:
		crowd.spawn_guest(kind, at, mini(level_in(GameState.wave), crowd.config.max_level))
	runner.draw(Strikes.Kind.STAR, at + Vector3(0.0, 0.8, 0.0), 1.5, color, 0.3)
	if runner.effects != null:
		runner.effects.light.play(at, color, 1.6, 0.4)
		runner.effects.particles.burst(at + Vector3(0.0, 0.5, 0.0), color, 6, 4.0, 1.4, ParticlePool.Shape.SCRAP)
	runner.shake(0.12)
	AudioManager.play_sfx(&"toy_drop")
