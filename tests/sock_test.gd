extends UnitTest
## Base of the tests of the socks: opens the real game with one of them, with the clocks stopped.

const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const COMMON: GuardianData = preload("res://data/guardians/ibere.tres")
const GENERAL: GuardianData = preload("res://data/guardians/general.tres")
const HOLEY: GuardianData = preload("res://data/guardians/jaci.tres")
const BABY: GuardianData = preload("res://data/guardians/bebe.tres")
const SHOP: ShopConfig = preload("res://data/shop_config.tres")
const LEVEL_UP: LevelUpConfig = preload("res://data/level_up_config.tres")
const JUMP: HazardData = preload("res://data/hazards/salto_da_elite.tres")
const ENEMY: int = CrowdManager.TEAM_ENEMY
const ALLY: int = CrowdManager.TEAM_ALLY
const DT: float = 1.0 / 60.0

var _main: Main


func _play(sock: GuardianData) -> void:
	GameState.choose_run(GameState.RunKind.FREE)
	GameState.chosen_guardian = sock
	GameState.chosen_weapon = null
	GameState.chosen_mode = null
	_main = MAIN_SCENE.instantiate() as Main
	runner.add_child(_main)
	await runner.get_tree().process_frame
	_main.set_physics_process(false)
	_main.waves.set_physics_process(false)
	_main.arena.crowd.set_physics_process(false)
	_main.guardian.set_physics_process(false)
	_main.guardian.weapons.set_physics_process(false)
	_main.threats.set_physics_process(false)
	_main.hazards.set_physics_process(false)


func _leave() -> void:
	_main.free()
	runner.get_tree().paused = false
	GameState.chosen_guardian = null
	GameState.stats.clear()


func _enemy(at: Vector3) -> int:
	return _main.arena.crowd.spawn_unit(0, ENEMY, at)
