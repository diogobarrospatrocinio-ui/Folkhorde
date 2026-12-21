extends Node3D
## Root of the game scene: wires the arena, the crowd, the Guardian and the camera.

@onready var arena: Arena = $Arena
@onready var guardian: Guardian = $Guardian
@onready var camera: FollowCamera = $FollowCamera
@onready var spawner: SpawnerStub = $SpawnerStub


func _ready() -> void:
	guardian.arena_half_size = arena.half_size()
	arena.crowd.guardian = guardian
	(guardian.get_node("AutoAttack") as GuardianAutoAttack).crowd = arena.crowd
	spawner.crowd = arena.crowd
	spawner.arena_data = arena.data
	camera.target = guardian
	camera.snap_to_target()
