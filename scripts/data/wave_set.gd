class_name WaveSet
extends Resource
## The ordered waves of a run. After the last one the run is won (until the Cuca exists).

@export var waves: Array[WaveData] = []


func wave(number: int) -> WaveData:
	if number < 1 or number > waves.size():
		return null
	return waves[number - 1]


func count() -> int:
	return waves.size()
