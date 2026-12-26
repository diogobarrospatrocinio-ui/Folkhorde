class_name DoorConfig
extends Resource
## When the two doors appear and how they are drawn (DoorPlan).

@export var doors: Array[DoorData] = []
## A pair of doors opens before each of these waves.
@export var waves: PackedInt32Array = PackedInt32Array([4, 6, 7, 8, 9, 11, 12, 13, 14])
## The kind that brings an elite: how often in a run, and the first wave where it can be.
@export_range(0, 15, 1) var elite_least: int = 3
@export_range(0, 15, 1) var elite_most: int = 4
@export_range(1, 15, 1) var elite_from_wave: int = 6

@export_group("The two toys of a door")
## Part of the enemies of the wave that are one of the two, and the part of these that is the first.
@export_range(0.0, 1.0, 0.01) var toys_share: float = 0.64
@export_range(0.0, 1.0, 0.01) var first_share: float = 0.55

@export_group("The elite of a door")
@export_range(0.0, 60.0, 0.5, "suffix:s") var elite_seconds: float = 14.0
