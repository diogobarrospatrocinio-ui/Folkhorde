class_name GuardianAbilityData
extends Resource
## Active ability of a Guardian (`ability` action). For a while it adds stat modifiers to the
## whole horde (Iberê's Grito da Mata: +50% speed and damage for 5 s).

@export var id: StringName = &""
@export var name_key: StringName = &""
@export_range(0.0, 600.0, 0.5, "suffix:s") var cooldown: float = 15.0
@export_range(0.1, 120.0, 0.1, "suffix:s") var duration: float = 5.0
@export var modifiers: Array[StatModifierData] = []
## Wave shown on the ground around the Guardian (a zone without damage), or null.
@export var visual: GroundEffectData
@export var sfx: StringName = &"boss_howl"
