class_name FrozenTimeChime
extends ChimeData
## Tempo Parado: enemies, shots, marks, bosses and the clock of the wave stand still. Only the
## sock and her crew move.


func begin(runner: ChimeSystem) -> void:
	runner.freeze(true)
	runner.draw(Strikes.Kind.WAVE, runner.place(), 16.0, color, 0.8)


func step(runner: ChimeSystem, _delta: float) -> void:
	# A boss that came in meanwhile stops too.
	runner.freeze(true)


func finish(runner: ChimeSystem) -> void:
	runner.freeze(false)
