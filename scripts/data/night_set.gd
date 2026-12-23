class_name NightSet
extends Resource
## The five Noites, in order.

@export var nights: Array[RunModeData] = []


## The night of a mode (null = Night 1).
func number_of(mode: RunModeData) -> int:
	return mode.number if mode != null else 1


## The data of a night, for its name and rules.
func night(number: int) -> RunModeData:
	return nights[clampi(number, 1, nights.size()) - 1]


## What GameState.chosen_mode holds for a night: Night 1 is the normal game.
func mode_for(number: int) -> RunModeData:
	return null if number <= 1 else night(number)


func count() -> int:
	return nights.size()
