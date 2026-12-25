class_name WeaponData
extends Resource
## Base of the Guardian's weapons (design section 8.5). Each kind (DartWeaponData,
## SpinWeaponData...) holds its per-level numbers and creates its runtime object.

@export_group("Identity")
@export var id: StringName = &""
@export var name_key: StringName = &""
## Its own picture (assets/icons, made by tools/generate_icons.py).
@export var icon: Texture2D
@export var description_key: StringName = &""
## The same in three or four words, for the card of the shop.
@export var short_key: StringName = &""
@export_range(1, 10, 1) var max_level: int = 4
## What only its last level does: the sentence of the rule (RuleText) and three or four words for
## the card, that shows it dimmed since level I. Empty = nothing (an evolution).
@export var last_key: StringName = &""
@export var last_short_key: StringName = &""
## The same for a sock without crew; empty = the same rule.
@export var last_alone_key: StringName = &""
@export var last_alone_short_key: StringName = &""
## Paths (PathData.id) this weapon belongs to.
@export var paths: Array[StringName] = []
## Family of the arsenal (WeaponFamilyData.id): different weapons of one family help each other.
@export var family: StringName = &""
## Only useful with a horde: never offered to a sock without allies.
@export var needs_allies: bool = false
## Price in Luz of a copy of level 1 at wave 1; every level doubles it (ShopConfig).
@export_range(0, 1000, 1) var base_price: int = 20
## Chance of a critical blow of its own, added to the one of the run.
@export_range(0.0, 1.0, 0.01) var crit_bonus: float = 0.0
@export_group("Blow")
## Its toy in the world, what it throws and the mark it leaves.
@export var look: WeaponLookData
## Its own sound, with how loud it is among the others.
@export var sfx: StringName = &""
## Shake of the camera on every blow (0 = none).
@export_range(0.0, 1.0, 0.01) var trauma: float = 0.0
## What the Guardian does when it goes off (a name in RigData.motions; empty = nothing).
@export var motion: StringName = &""
## Colour of what it draws in the air (thread, jet, waves) and its width.
@export var strike_color: Color = Color(1.0, 0.9, 0.5)
@export_range(0.05, 3.0, 0.01, "suffix:m") var strike_width: float = 0.3


## The object that runs this weapon on the Guardian (WeaponSystem calls tick on it).
func create_runtime() -> WeaponRuntime:
	return null


## Value of a per-level table at [param level] (1-based; the last entry repeats).
static func at_level(table: PackedFloat32Array, level: int) -> float:
	if table.is_empty():
		return 0.0
	return table[clampi(level, 1, table.size()) - 1]


## What a copy of this level does, for the shop: [translation key, value, unit].
func stat_lines(_level: int) -> Array[Array]:
	return []


## The sentence of what its last level does.
func last_rule(alone: bool = false) -> String:
	var key: StringName = last_alone_key if alone and last_alone_key != &"" else last_key
	return RuleText.fill(key, self) if key != &"" else ""


## A line of stat_lines when the table says something at this level.
static func stat_line(lines: Array[Array], key: StringName, table: PackedFloat32Array, level: int, unit: String = "") -> void:
	var value: float = at_level(table, level)
	if value > 0.0:
		lines.append([key, value, unit])


## True if the sock of the run can use it.
func fits(build: RunBuild) -> bool:
	return not needs_allies or build == null or not build.no_allies
