class_name DiscoPatchwork
extends PatchworkData
## Discoteca: spins and stuns whoever is around on the beat of the music.

@export_group("Power")
## Pulse of the music of the run (tools/generate_music.py).
@export_range(40.0, 240.0, 1.0) var beats_per_minute: float = 112.0
## Pulses of one dance, and the beats between two of them.
@export_range(1, 16, 1) var pulses: int = 3
@export_range(1, 16, 1) var beats: int = 2
@export_range(0.5, 12.0, 0.1, "suffix:m") var pulse_radius: float = 3.4
@export_range(0.0, 10.0, 0.05, "suffix:s") var pulse_stun: float = 0.6
## Metres per second towards it, and seconds dancing backwards at the end.
@export_range(0.0, 20.0, 0.5, "suffix:m/s") var pull: float = 0.0
@export_range(0.0, 10.0, 0.1, "suffix:s") var dance_seconds: float = 0.0


func beat_seconds() -> float:
	return 60.0 / beats_per_minute


func wants(toy: PatchworkToy) -> bool:
	return toy.sees_enemy(pulse_radius)


func begin(toy: PatchworkToy) -> void:
	toy.count = 0
	toy.wait = toy.seconds_to_the_beat(beat_seconds())


func step(toy: PatchworkToy, delta: float) -> void:
	toy.wait -= delta
	if toy.wait > 0.0:
		return
	toy.count += 1
	toy.wait += beat_seconds() * float(beats)
	var at: Vector3 = toy.place()
	for j: int in toy.fresh_enemies_now(at, pulse_radius):
		if pull > 0.0:
			toy.crowd.pull_unit(j, at, beat_seconds(), pull)
		if dance_seconds > 0.0 and toy.count >= pulses:
			toy.crowd.apply_status(j, CrowdManager.Status.CONFUSION, dance_seconds)
		else:
			toy.crowd.apply_status(j, CrowdManager.Status.STUN, pulse_stun)
		toy.hit(j, power_damage)
	toy.hit_boss(at, pulse_radius, power_damage)
	toy.pulse(pulse_radius, toy.count)
	toy.cry(sfx)
	if toy.count >= pulses:
		toy.done()
