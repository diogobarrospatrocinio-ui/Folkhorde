class_name ChestPrizeData
extends Resource
## One possible content of the Baú do Malasartes.

@export var id: StringName = &""
@export_range(0.0, 100.0, 0.1) var weight: float = 1.0
@export var message_key: StringName = &""
## Null = nothing at all: it was only a stone.
@export var effect: AltarEffectData
