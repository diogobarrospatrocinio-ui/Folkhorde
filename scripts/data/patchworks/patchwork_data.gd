class_name PatchworkData
extends PowerData
## A Remendado: the recipe (two toys of the crew), its body, its strength and its power. Each way
## of working is a subclass; PatchworkToy plays with a copy that the levels change. The numbers of
## power_damage grow with the level and the wave (PatchworkConfig).

@export_group("Recipe")
@export var toy_a: UnitData
@export var toy_b: UnitData
## First wave in which both toys can be in the crew.
@export_range(1, 15, 1) var first_wave: int = 3
## What a recipe that was never made says about itself ("salta e atropela").
@export var hint_key: StringName = &""
## Levels 2 and 3.
@export var levels: Array[PatchworkLevelData] = []

@export_group("Body")
## Which of the two toys it walks (or flies) like.
@export var walks_as: UnitData
@export_range(0.5, 4.0, 0.05) var body_size: float = 1.7
@export var mesh: Mesh
@export var material: ShaderMaterial
@export var rig: PatchworkRigData
## Metres from the ground to its feet.
@export_range(0.0, 5.0, 0.05, "suffix:m") var hover: float = 0.0
@export var shadow_size: Vector2 = Vector2(1.9, 1.9)

@export_group("Fight")
@export_range(1.0, 5000.0, 1.0) var max_hp: float = 220.0
## Its common blow, between one power and the next.
@export_range(0.0, 500.0, 0.5) var blow: float = 10.0
@export_range(0.0, 1000.0, 0.5) var power_damage: float = 20.0
## Rest between two powers, and how near an enemy must be for it to start.
@export_range(0.2, 60.0, 0.1, "suffix:s") var rest: float = 5.0
@export_range(0.5, 30.0, 0.1, "suffix:m") var sight: float = 7.0


func toys() -> Array[UnitData]:
	return [toy_a, toy_b]


func uses(unit_id: StringName) -> bool:
	return toy_a.id == unit_id or toy_b.id == unit_id


func top_level() -> int:
	return levels.size() + 1


## Everything it does at [param level]: the rule, then what each level brought.
func texts(level: int) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray([rule_text()])
	for k: int in mini(level - 1, levels.size()):
		out.append(levels[k].rule_text(self))
	return out


## It would do something now.
func wants(toy: PatchworkToy) -> bool:
	return toy.sees_enemy(sight)


func begin(_toy: PatchworkToy) -> void:
	pass


## Every tick while it lasts. The kind says when it is over: toy.done().
func step(_toy: PatchworkToy, _delta: float) -> void:
	pass


## Over, or it fell half way: lets go of whatever it holds.
func finish(toy: PatchworkToy) -> void:
	toy.let_go()
