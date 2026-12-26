class_name ScrapGatherers
extends RefCounted
## Allies that stop fighting and fetch the Retalhos (stat GATHERERS: the find Sapo Catador). Each
## one runs to the nearest piece, puts it over its head and brings it to the sock. Only the small
## ones (level 1) do it; when one falls, the piece stays where it was and another ally goes.

var pickups: LuzPickups
## Crowd index of each one and the piece it fetches (-1 = none).
var units: PackedInt32Array = PackedInt32Array()
var pieces: PackedInt32Array = PackedInt32Array()

var _nearby: PackedInt32Array = PackedInt32Array()


func setup(scraps: LuzPickups) -> void:
	pickups = scraps


func step(crowd: CrowdManager, wanted: int) -> void:
	if crowd == null or (wanted <= 0 and units.is_empty()):
		return
	for n: int in range(units.size() - 1, -1, -1):
		if n >= wanted or not _can_fetch(crowd, units[n]):
			_dismiss(crowd, n)
	if units.size() < wanted and pickups.active_count() > 0:
		_hire(crowd)
	for n: int in units.size():
		_work(crowd, n)


## The wave ended: they go back to the others.
func stop() -> void:
	for n: int in range(units.size() - 1, -1, -1):
		pieces[n] = -1
		_dismiss(pickups.crowd, n)


func _can_fetch(crowd: CrowdManager, i: int) -> bool:
	return crowd.is_alive(i) and crowd.get_team(i) == CrowdManager.TEAM_ALLY and crowd.get_level(i) == 1


func _hire(crowd: CrowdManager) -> void:
	var g: Vector3 = pickups.guardian.global_position
	if _nearby.size() < crowd.unit_capacity():
		_nearby.resize(crowd.unit_capacity())
	var count: int = crowd.living_units(CrowdManager.TEAM_ALLY, _nearby)
	var best: int = -1
	var best_d2: float = INF
	for k: int in count:
		var i: int = _nearby[k]
		if not _can_fetch(crowd, i) or crowd.is_guest(i) or crowd.is_minion(i) or units.has(i):
			continue
		var d2: float = crowd.get_unit_position(i).distance_squared_to(g)
		if d2 < best_d2:
			best_d2 = d2
			best = i
	if best >= 0:
		units.append(best)
		pieces.append(-1)


func _dismiss(crowd: CrowdManager, n: int) -> void:
	if pickups.is_waiting(pieces[n]):
		var at: Vector3 = pickups.place_of(pieces[n])
		pickups.carry(pieces[n], -1, at)
	crowd.clear_errand(units[n])
	units.remove_at(n)
	pieces.remove_at(n)


func _work(crowd: CrowdManager, n: int) -> void:
	var i: int = units[n]
	var here: Vector3 = crowd.get_unit_position(i)
	var speed: float = pickups.config.gatherer_speed
	if not pickups.is_waiting(pieces[n]):
		pieces[n] = pickups.nearest_free(here, pieces)
		if pieces[n] < 0:
			# Nothing to fetch: it stays with the sock, but still does not fight.
			crowd.set_errand(i, pickups.guardian.global_position, speed)
			return
	var k: int = pieces[n]
	var carrying: bool = pickups.carrier_of(k) == i
	if not carrying:
		var there: Vector3 = pickups.place_of(k)
		if Vector2(there.x - here.x, there.z - here.z).length() <= pickups.config.gatherer_reach:
			carrying = true
		else:
			crowd.set_errand(i, there, speed)
	if carrying:
		pickups.carry(k, i, here)
		crowd.set_errand(i, pickups.guardian.global_position, speed)
