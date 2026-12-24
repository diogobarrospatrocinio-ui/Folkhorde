class_name WasherChime
extends ChimeData
## Máquina de Lavar: a whirlpool in the middle of the room drags every enemy in.

@export_range(1.0, 30.0, 0.5, "suffix:m/s") var pull_speed: float = 9.0
## Elites are heavier.
@export_range(0.0, 1.0, 0.05) var elite_speed_share: float = 0.5
## Inside this circle they are washed.
@export_range(1.0, 15.0, 0.1, "suffix:m") var radius: float = 5.5
@export_range(0.1, 3.0, 0.05, "suffix:s") var hit_every: float = 0.5
@export_range(0.0, 200.0, 1.0) var damage: float = 11.0

var _rest: float = 0.0


func begin(_runner: ChimeSystem) -> void:
	_rest = 0.0


func step(runner: ChimeSystem, delta: float) -> void:
	_rest -= delta
	if _rest > 0.0:
		return
	_rest += hit_every
	var center: Vector3 = Vector3.ZERO
	var crowd: CrowdManager = runner.crowd
	for half: int in 2:
		for j: int in runner.every_enemy(half):
			var speed: float = pull_speed * (elite_speed_share if crowd.is_elite(j) else 1.0)
			crowd.pull_unit(j, center, hit_every + 0.05, speed)
	runner.blast(center, radius, damage, 0.0)
	runner.draw(Strikes.Kind.SWIRL, center, radius * 1.5, color, hit_every * 1.8)
	runner.draw(Strikes.Kind.SWIRL, center, 26.0, Color(color, 0.45), hit_every * 2.0)
	runner.draw(Strikes.Kind.CLOUD, center, radius * 0.8, Color(0.95, 1.0, 1.0, 0.8), hit_every * 1.6)
