class_name AmbushEvent
extends WaveEventData
## "Cerco": enemies come out of the ground in a ring around the Guardian, with an opening.

@export var unit: UnitData
@export_range(1, 100, 1) var count: int = 18
@export_range(3.0, 30.0, 0.5, "suffix:m") var radius: float = 10.0
## Part of the ring left open (0..1).
@export_range(0.0, 0.9, 0.01) var opening: float = 0.2


func start(director: ThreatDirector) -> void:
	var from: float = director.rng().randf() * TAU
	var g: Vector2 = director.guardian_ground()
	for k: int in count:
		var a: float = from + TAU * (1.0 - opening) * float(k) / float(maxi(count - 1, 1))
		director.spawn_near(unit, g + Vector2(cos(a), sin(a)) * radius)
