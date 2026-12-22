class_name WeaponRuntime
extends RefCounted
## Runs one weapon of the Guardian (created by WeaponData.create_runtime). WeaponSystem
## calls tick every physics frame; every hit goes through CrowdManager queries.

var data: WeaponData
var level: int = 1
var cooldown: float = 0.0


func _init(weapon_data: WeaponData) -> void:
	data = weapon_data


func set_level(value: int) -> void:
	level = clampi(value, 1, data.max_level)


## One physics frame. [param weapons] gives access to the Guardian, the crowd and the
## pooled effects.
func tick(_delta: float, _weapons: WeaponSystem) -> void:
	pass


## The weapon leaves the Guardian (it evolved): undo what it left on.
func stop(_weapons: WeaponSystem) -> void:
	pass
