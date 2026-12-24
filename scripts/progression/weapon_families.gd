class_name WeaponFamilies
extends RefCounted
## Bonus of the families: counts the different weapons of each family in the hands of a build
## and keeps the matching modifiers in GameState.stats.

const SOURCE_PREFIX: String = "family:"
const SET: WeaponFamilySet = preload("res://data/families/family_set.tres")

var _build: RunBuild


static func source_of(family_id: StringName) -> StringName:
	return StringName(SOURCE_PREFIX + String(family_id))


## Different weapons of the family in hand, counting [param extra] as if it were there too and
## leaving [param without] out.
static func kinds(build: RunBuild, family_id: StringName, extra: WeaponData = null, without: OwnedWeapon = null) -> int:
	var seen: Array[StringName] = []
	if extra != null and extra.family == family_id:
		seen.append(extra.id)
	if build != null:
		for weapon: OwnedWeapon in build.weapons:
			if weapon != without and weapon.data.family == family_id and not seen.has(weapon.data.id):
				seen.append(weapon.data.id)
	return seen.size()


func follow(build: RunBuild) -> void:
	_build = build
	for change: Signal in [build.weapon_added, build.weapon_changed, build.weapon_removed]:
		change.connect(_on_hands_changed)
	refresh()


func _on_hands_changed(_weapon: OwnedWeapon) -> void:
	refresh()


func refresh() -> void:
	for family: WeaponFamilyData in SET.families:
		var modifiers: Array[StatModifierData] = family.modifiers_for(kinds(_build, family.id))
		var source: StringName = source_of(family.id)
		if not modifiers.is_empty():
			GameState.stats.set_source(source, modifiers)
		elif GameState.stats.has_source(source):
			GameState.stats.remove_source(source)
