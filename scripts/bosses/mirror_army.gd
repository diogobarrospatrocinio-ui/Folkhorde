class_name MirrorArmy
extends RefCounted
## Pure rule of the Cuca's mirror army (design section 8): fraction of the Legion Force, at
## most max_bodies units, with the same mix of types and levels as the horde.


## [param counts]: allies per slot (type and level, any order); [param force]: Force of one
## unit of each slot. [param total_force] is the Legion Force. Returns the units per slot.
static func plan(counts: PackedInt32Array, force: PackedInt32Array, total_force: int, fraction: float, max_bodies: int) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	out.resize(counts.size())
	var own: int = 0
	for k: int in counts.size():
		own += counts[k] * force[k]
	var budget: int = int(floorf(float(total_force) * fraction))
	if own <= 0 or budget <= 0 or max_bodies <= 0:
		return out
	var wanted: PackedFloat32Array = PackedFloat32Array()
	for k: int in counts.size():
		wanted.append(float(counts[k]) * float(budget) / float(own))
	var used: int = 0
	var bodies: int = 0
	for k: int in counts.size():
		out[k] = int(wanted[k])
		used += out[k] * force[k]
		bodies += out[k]
	# What is left of the budget: the biggest remainders first, whatever still fits.
	while true:
		var best: int = -1
		for k: int in counts.size():
			if counts[k] <= 0 or used + force[k] > budget:
				continue
			if best < 0 or wanted[k] - float(out[k]) > wanted[best] - float(out[best]):
				best = k
		if best < 0:
			break
		out[best] += 1
		used += force[best]
		bodies += 1
	if bodies <= max_bodies:
		return out
	# Too many bodies: the same mix, scaled down to exactly max_bodies.
	var ideal: PackedFloat32Array = PackedFloat32Array()
	var kept: int = 0
	for k: int in out.size():
		ideal.append(float(out[k]) * float(max_bodies) / float(bodies))
	for k: int in out.size():
		out[k] = int(ideal[k])
		kept += out[k]
	while kept < max_bodies:
		var best: int = 0
		for k: int in out.size():
			if ideal[k] - float(out[k]) > ideal[best] - float(out[best]):
				best = k
		out[best] += 1
		kept += 1
	return out


static func bodies_of(army: PackedInt32Array) -> int:
	var total: int = 0
	for n: int in army:
		total += n
	return total


static func force_of(army: PackedInt32Array, force: PackedInt32Array) -> int:
	var total: int = 0
	for k: int in army.size():
		total += army[k] * force[k]
	return total
