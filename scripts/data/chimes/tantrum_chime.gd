class_name TantrumChime
extends ChimeData
## Birra: the sock turns giant, nothing hurts her and she stomps all over the room.

@export_range(1.0, 6.0, 0.1) var size: float = 2.6
@export_range(0.2, 3.0, 0.05, "suffix:s") var stomp_every: float = 0.75
@export_range(1.0, 12.0, 0.1, "suffix:m") var radius: float = 4.5
@export_range(0.0, 200.0, 1.0) var damage: float = 24.0
@export_range(0.0, 5.0, 0.1, "suffix:s") var stun_seconds: float = 0.5

var _rest: float = 0.0


func begin(runner: ChimeSystem) -> void:
	_rest = stomp_every * 0.5
	runner.guardian.grow(size, runner.active_left)
	runner.guardian.protect(runner.active_left)


func step(runner: ChimeSystem, delta: float) -> void:
	_rest -= delta
	if _rest > 0.0:
		return
	_rest += stomp_every
	var at: Vector3 = runner.place()
	runner.guardian.play_motion(&"stomp")
	runner.blast(at, radius, damage, stun_seconds)
	runner.draw(Strikes.Kind.WAVE, at, radius, color, 0.4)
	runner.shake(0.45)
	AudioManager.play_sfx(&"stomp")
