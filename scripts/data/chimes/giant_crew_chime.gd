class_name GiantCrewChime
extends ChimeData
## Turma Gigante: every ally twice as big and twice as strong. Without a crew, the weapons grow.

@export_range(1.0, 5.0, 0.1) var size: float = 2.0
@export_range(1.0, 5.0, 0.1) var damage_factor: float = 2.0
## Without a crew: reach added to the weapons.
@export_range(0.0, 2.0, 0.05) var alone_reach: float = 0.5

const REACH_SOURCE: StringName = &"giant_weapons"


func begin(runner: ChimeSystem) -> void:
	if runner.alone():
		runner.crowd.weapon_growth = damage_factor
		var reach: StatModifierData = StatModifierData.new()
		reach.stat = StatModifierData.Stat.WEAPON_RANGE
		reach.value = alone_reach
		var list: Array[StatModifierData] = [reach]
		GameState.stats.set_source(REACH_SOURCE, list, 1.0, true)
		return
	runner.crowd.crew_factor = damage_factor
	runner.crowd.grow_allies(size, runner.active_left)
	runner.crowd.flash_allies(0.4)


func finish(runner: ChimeSystem) -> void:
	runner.crowd.crew_factor = 1.0
	runner.crowd.weapon_growth = 1.0
	GameState.stats.remove_source(REACH_SOURCE)
