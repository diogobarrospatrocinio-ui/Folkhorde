class_name LightsOnChime
extends ChimeData
## Luz Acesa: the light of the sock covers the whole screen. Whoever falls in it is set free.

@export_range(5.0, 60.0, 0.5, "suffix:m") var radius: float = 24.0
## Toys whose life is this low lose their thread as soon as the light touches them.
@export_range(0.0, 1.0, 0.01) var cut_below: float = 0.35
## Without a crew: how much each freed toy counts.
@export_range(1, 5, 1) var alone_count: int = 2

const CHECK_SECONDS: float = 0.25

var _rest: float = 0.0


func begin(runner: ChimeSystem) -> void:
	_rest = 0.0
	runner.guardian.flood_aura(radius, runner.active_left)
	if runner.freed != null:
		runner.freed.each_counts = alone_count


func step(runner: ChimeSystem, delta: float) -> void:
	_rest -= delta
	if _rest > 0.0:
		return
	_rest += CHECK_SECONDS
	var crowd: CrowdManager = runner.crowd
	for half: int in 2:
		for j: int in runner.every_enemy(half):
			if crowd.is_alive(j) and not crowd.is_elite(j) and crowd.get_hp(j) < crowd.get_max_hp(j) * cut_below and crowd.cut_thread(j, ChimeSystem.SOURCE):
				runner.note_hit(j)


func finish(runner: ChimeSystem) -> void:
	runner.guardian.flood_aura(0.0, 0.0)
	if runner.freed != null:
		runner.freed.each_counts = 1
