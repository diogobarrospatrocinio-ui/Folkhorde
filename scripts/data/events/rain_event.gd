class_name RainEvent
extends WaveEventData
## "Chuva de feitiços": circles fall one after the other around the Guardian and where it is
## walking to.

@export var hazard: HazardData
@export_range(1, 60, 1) var drops: int = 8
@export_range(0.0, 5.0, 0.05, "suffix:s") var drop_interval: float = 0.5
## Every drop_per_aim-th circle falls where the Guardian will be; the others around it.
@export_range(1, 20, 1) var drops_per_aim: int = 2
@export_range(0.5, 20.0, 0.1, "suffix:m") var spread: float = 6.0


func start(director: ThreatDirector) -> void:
	director.queue_rain(self)
