class_name StableDraw
extends RefCounted
## Weighted draws that do not depend on what else is in the pool (cards, shop). Each item gets
## its own number from the roll and its id, and the smallest one wins (-ln(u) / weight, the
## same odds as a normal weighted draw). So two players with the same seed see the same
## offers even if one of them has not unlocked everything yet: only the locked item itself
## gives its place to another one. One roll of the stream per draw, always.


## Index of the chosen item, or -1 with an empty pool.
static func pick(ids: Array[StringName], weights: PackedFloat32Array, roll: int) -> int:
	var best: int = -1
	var best_key: float = INF
	for k: int in ids.size():
		if weights[k] <= 0.0:
			continue
		var key: float = -log(unit(roll, ids[k])) / weights[k]
		if key < best_key:
			best_key = key
			best = k
	return best


## A number in ]0, 1] that depends only on the roll and on the id.
static func unit(roll: int, id: StringName) -> float:
	var mixed: PackedInt64Array = rand_from_seed(hash("%d:%s" % [roll, id]))
	return (float(mixed[0] & 0xffffffff) + 1.0) / 4294967296.0
