class_name StampedeEvent
extends WaveEventData
## "Estouro da boiada": parallel lanes cross the arena over the Guardian, with one free lane.
## Each lane is a marked line; a unit runs along it when it lands.

@export var hazard: HazardData
@export_range(1, 20, 1) var lanes: int = 5
## Distance between the middles of two lanes.
@export_range(0.5, 20.0, 0.1, "suffix:m") var lane_gap: float = 3.4
## One lane stays free, this many lanes away from the Guardian at most.
@export_range(0, 10, 1) var free_lane_reach: int = 1
@export_range(0.0, 2.0, 0.05, "suffix:s") var stagger_seconds: float = 0.12
## Lines start this far from the Guardian.
@export_range(1.0, 60.0, 0.5, "suffix:m") var start_distance: float = 18.0
## Who runs (null = only the marks).
@export var runner: UnitData


func start(director: ThreatDirector) -> void:
	var angle: float = director.rng().randf() * TAU
	var dir: Vector2 = Vector2(cos(angle), sin(angle))
	var side: Vector2 = dir.orthogonal()
	var g: Vector2 = director.guardian_ground()
	var middle: float = float(lanes - 1) * 0.5
	var free_lane: int = clampi(roundi(middle) + director.rng().randi_range(-free_lane_reach, free_lane_reach), 0, lanes - 1)
	for k: int in lanes:
		if k == free_lane:
			continue
		var from: Vector2 = g + side * (float(k) - middle) * lane_gap - dir * start_distance
		director.mark_line(hazard, from, dir, runner, stagger_seconds * float(k), hazard.length)
