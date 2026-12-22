class_name WaveEventData
extends Resource
## Something that happens inside a wave (Etapa 8): a stampede, a rain of spells, an ambush, a
## pack of hunters. ThreatDirector starts it at at_seconds and again every repeat_seconds.

@export_range(0.0, 600.0, 0.5, "suffix:s") var at_seconds: float = 8.0
## 0 = only once.
@export_range(0.0, 600.0, 0.5, "suffix:s") var repeat_seconds: float = 0.0
## Shown in the middle of the screen when it starts the first time (translation key).
@export var announce_key: StringName = &""


## Runs the event. The director gives the crowd, the marks and the random stream.
func start(_director: ThreatDirector) -> void:
	pass
