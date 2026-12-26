class_name WaveDoor
extends RefCounted
## One of the two doors of a wave: its kind and the two toys that come through it.

## How much more the second toy comes than any other one, at least.
const MARGIN: float = 1.15

var data: DoorData
var toys: Array[UnitData] = []
var config: DoorConfig


func _init(kind: DoorData, common: Array[UnitData], rules: DoorConfig) -> void:
	data = kind
	toys = common
	config = rules


## The weights of [param wave] with the two toys of the door in front. The sum stays the same.
func weights_for(wave: WaveData) -> PackedFloat32Array:
	var out: PackedFloat32Array = PackedFloat32Array()
	var total: float = 0.0
	var others: float = 0.0
	for k: int in wave.units.size():
		out.append(wave.weight_of(k))
		total += out[k]
		if not toys.has(wave.units[k]):
			others += out[k]
	var share: float = 1.0
	if others > 0.0:
		# With few toys known, the two take more: the other ones never come more than the second.
		var most: float = 0.0
		for k: int in wave.units.size():
			if not toys.has(wave.units[k]):
				most = maxf(most, out[k] / others)
		share = maxf(config.toys_share, MARGIN * most / (1.0 - config.first_share + MARGIN * most))
	for k: int in out.size():
		var place: int = toys.find(wave.units[k])
		if place < 0:
			out[k] *= (1.0 - share) * total / others
		else:
			var part: float = 1.0 if toys.size() < 2 else (config.first_share if place == 0 else 1.0 - config.first_share)
			out[k] = total * share * part
	return out


## "calma sapo+onca" (console).
func summary() -> String:
	var ids: PackedStringArray = PackedStringArray()
	for toy: UnitData in toys:
		ids.append(toy.id)
	return "%s %s" % [data.id, "+".join(ids)]
