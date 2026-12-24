class_name DashAbilityData
extends GuardianAbilityData
## A tumble in the direction the player is walking (the baby sock). `duration` is how long
## it takes. It does not protect: the way out of a mark has to be the right one.

@export_range(0.5, 20.0, 0.1, "suffix:m") var distance: float = 4.0


func begin(runner: GuardianAbility) -> void:
	super(runner)
	runner.guardian.dash(distance, duration)
