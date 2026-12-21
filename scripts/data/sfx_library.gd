class_name SfxLibrary
extends Resource
## Every sound effect of the game, looked up by id (data/audio/sfx_library.tres).

@export var sounds: Array[SfxData] = []
## Players in the shared pool (the per-sound limits apply on top).
@export_range(1, 64, 1) var pool_size: int = 16
