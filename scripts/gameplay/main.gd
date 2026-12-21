class_name Main
extends Node3D
## Root of the game scene: starts a run, wires the arena, the crowd, the Guardian, the
## camera and the HUD, and ends the run when the Guardian dies.

@onready var arena: Arena = $Arena
@onready var guardian: Guardian = $Guardian
@onready var camera: FollowCamera = $FollowCamera
@onready var spawner: SpawnerStub = $SpawnerStub
@onready var hud: Hud = $Hud
@onready var defeat_screen: DefeatScreen = $DefeatScreen
@onready var stats: RunStats = $RunStats

var _run_over: bool = false


func _ready() -> void:
	GameState.start_run(GameState.new_run_seed())
	guardian.arena_half_size = arena.half_size()
	guardian.crowd = arena.crowd
	arena.crowd.guardian = guardian
	(guardian.get_node("AutoAttack") as GuardianAutoAttack).crowd = arena.crowd
	spawner.crowd = arena.crowd
	spawner.arena_data = arena.data
	camera.target = guardian
	camera.snap_to_target()
	hud.setup(guardian, arena.crowd, spawner)
	guardian.died.connect(_on_guardian_died)
	defeat_screen.retry_requested.connect(restart_run)
	spawn_starting_allies()
	print("[run] started, seed=%d" % GameState.run_seed)


func _physics_process(delta: float) -> void:
	if _run_over:
		return
	GameState.run_time += delta
	stats.track_force(arena.crowd.legion_force)


func _process(_delta: float) -> void:
	camera.set_legion_force(arena.crowd.legion_force)


## Quick start (design section 2): the run begins with a few allies around the Guardian.
## Placed on an even ring, so no randomness is used.
func spawn_starting_allies() -> int:
	var unit: UnitData = guardian.data.starting_unit
	if unit == null:
		return 0
	var crowd: CrowdManager = arena.crowd
	var type_index: int = crowd.type_index_of(unit.id)
	var count: int = guardian.data.starting_count
	var made: int = 0
	var center: Vector3 = guardian.global_position
	for k: int in count:
		var angle: float = TAU * float(k) / float(maxi(count, 1))
		var at: Vector3 = center + Vector3(cos(angle), 0.0, sin(angle)) * guardian.data.starting_radius
		if crowd.spawn_unit(type_index, CrowdManager.TEAM_ALLY, at) >= 0:
			made += 1
	return made


func is_run_over() -> bool:
	return _run_over


## Starts a fresh run with a new seed: the game scene is loaded again.
func restart_run() -> void:
	var tree: SceneTree = get_tree()
	tree.paused = false
	if tree.current_scene == self:
		tree.reload_current_scene.call_deferred()
		return
	# Embedded (e.g. under the test runner): replace this node with a fresh instance.
	var fresh: Node = (load(scene_file_path) as PackedScene).instantiate()
	var parent: Node = get_parent()
	parent.remove_child(self)
	parent.add_child(fresh)
	queue_free()


func _on_guardian_died() -> void:
	if _run_over:
		return
	_run_over = true
	var summary: Dictionary = stats.snapshot()
	print(RunStats.format_line(summary))
	EventBus.run_ended.emit(false, summary)
	defeat_screen.show_stats(summary)
	get_tree().paused = true
