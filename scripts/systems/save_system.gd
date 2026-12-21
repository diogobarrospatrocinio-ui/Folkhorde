extends Node
## Progress and records in user://save.json (the only JSON in the project).
## Stub in Etapa 1: real data arrives in Etapa 8.

const SAVE_PATH: String = "user://save.json"


## Returns the saved data, or an empty Dictionary if nothing is saved yet.
func load_data() -> Dictionary:
	return {}


## Writes the data to SAVE_PATH. Returns true on success. Stub: writes nothing yet.
func save_data(_data: Dictionary) -> bool:
	return true
