extends Node3D
## Root of the game scene: wires the arena, the Guardian and the camera together.

@onready var arena: Arena = $Arena
@onready var guardian: Guardian = $Guardian
@onready var camera: FollowCamera = $FollowCamera


func _ready() -> void:
	guardian.arena_half_size = arena.half_size()
	camera.target = guardian
	camera.snap_to_target()
