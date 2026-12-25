class_name TumbleTrick
extends TrickData
## Cambalhota: the baby sock rolls and nothing hurts her meanwhile. Rolling through a marked
## attack makes the Truque ready again at once.

@export_range(1.0, 15.0, 0.1, "suffix:m") var distance: float = 4.0

@export_group("Upgrades")
## Above 0: a party popper stays where she started.
@export_range(0.0, 10.0, 0.1, "suffix:m") var start_radius: float = 0.0
@export_range(0.0, 200.0, 1.0) var start_damage: float = 0.0
## Above 0: she knocks down whoever is in the way, like a bowling ball.
@export_range(0.0, 200.0, 1.0) var bowl_damage: float = 0.0
@export_range(0.0, 10.0, 0.1, "suffix:s") var bowl_stun: float = 0.0
## Seconds more without being hurt after the roll.
@export_range(0.0, 5.0, 0.1, "suffix:s") var safe_after: float = 0.0
## Rolls kept in the pocket.
@export_range(1, 5, 1) var charges: int = 1

const BODY: float = 1.1

var _crossed: bool = false


func stock() -> int:
	return charges


func begin(runner: GuardianAbility) -> void:
	_crossed = false
	runner.guardian.protect(duration + safe_after)
	runner.guardian.dash(distance, duration, motion)
	if start_radius > 0.0:
		runner.blast(runner.place(), start_radius, start_damage, 0.0)
		runner.draw(Strikes.Kind.WAVE, runner.place(), start_radius, color, 0.4)


func step(runner: GuardianAbility, _delta: float) -> void:
	if not _crossed and runner.in_danger():
		_crossed = true
	if bowl_damage > 0.0:
		for j: int in runner.fresh_enemies(runner.place(), BODY):
			runner.crowd.push_unit(j, runner.place(), 7.0)
			runner.crowd.apply_status(j, CrowdManager.Status.STUN, bowl_stun)
			runner.hit(j, bowl_damage)
		runner.hit_boss_once(runner.place(), BODY, bowl_damage)


func finish(runner: GuardianAbility) -> void:
	runner.draw(Strikes.Kind.STAR, runner.place(), 1.0, color, 0.25)
	if _crossed:
		runner.recharge(1.0)
		runner.draw(Strikes.Kind.RING, runner.place(), 1.6, color, 0.5)
		AudioManager.play_sfx(&"trick_ready")
