class_name BossAttackData
extends Resource
## One special attack of a boss: a reusable attack kind parameterised by data (summon,
## leap slam, …). Boss calls begin() once, then tick() every physics frame until it returns
## true. Per-attack state lives in the Boss (attack_time, attack_point, attack_origin).

@export var id: StringName = &""
@export_range(0.0, 100.0, 0.1) var weight: float = 1.0
@export var sfx: StringName = &""


func begin(_boss: Boss) -> void:
	pass


## One physics frame of the attack. Returns true when it is over.
func tick(_boss: Boss, _delta: float) -> bool:
	return true


## The marks this attack leaves on the ground (they go away with the boss), or null.
func ground_marks() -> HazardData:
	return null
