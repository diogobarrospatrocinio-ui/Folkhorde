class_name WeaponFamilySet
extends Resource
## The families of the arsenal (data/families/family_set.tres).

@export var families: Array[WeaponFamilyData] = []


func find(family_id: StringName) -> WeaponFamilyData:
	for family: WeaponFamilyData in families:
		if family != null and family.id == family_id:
			return family
	return null
