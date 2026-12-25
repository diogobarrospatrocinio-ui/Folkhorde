class_name WeaponLedger
extends RefCounted
## Who dealt what: one row per weapon of the run (copies of the same one share it, and an evolution
## goes on in the row of the weapon it came from). The numbers are in CrowdManager.dealt_by_weapon,
## where all the damage is counted; the bars of the pause and of the end of the run read them here.

const MOST: int = 40

var rows: Array[WeaponData] = []


func row_for(weapon: WeaponData, crowd: CrowdManager) -> int:
	for k: int in rows.size():
		if rows[k].id == weapon.id:
			return k
	if rows.size() >= MOST:
		return -1
	rows.append(weapon)
	make_room(crowd)
	return rows.size() - 1


func make_room(crowd: CrowdManager) -> void:
	if crowd != null and crowd.dealt_by_weapon.size() < rows.size():
		crowd.dealt_by_weapon.resize(MOST)


## The evolved weapon keeps what the old one had dealt, if nobody else still uses the old one.
func evolve(row: int, into: WeaponData, still_used: bool, crowd: CrowdManager) -> int:
	if row < 0 or still_used:
		return row_for(into, crowd)
	for weapon: WeaponData in rows:
		if weapon.id == into.id:
			return row_for(into, crowd)
	rows[row] = into
	return row


func dealt(row: int, crowd: CrowdManager) -> float:
	return crowd.dealt_by_weapon[row] if row >= 0 and row < crowd.dealt_by_weapon.size() else 0.0
