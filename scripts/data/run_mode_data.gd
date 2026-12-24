class_name RunModeData
extends Resource
## One of the five Noites. Winning one opens the next. Each one keeps the rules of the nights
## before it and adds its own; the data repeats them, so every file says all it does. Night 1
## is the normal game (GameState.chosen_mode = null).

@export var id: StringName = &""
@export_range(1, 5, 1) var number: int = 1
@export var name_key: StringName = &""
## What this night adds to the one before.
@export var description_key: StringName = &""

@export_group("Enemies")
## Enemies alive at once and enemies per second (never over the cap of the crowd).
@export_range(0.1, 5.0, 0.05) var enemy_count_multiplier: float = 1.0
@export_range(0.1, 5.0, 0.01) var enemy_hp_multiplier: float = 1.0
@export_range(0.1, 5.0, 0.01) var enemy_damage_multiplier: float = 1.0
## The three numbers above arrive little by little: nothing in wave 1, all of it from this wave
## on (1 = all of it from the start), so that no night ends before the first choices.
@export_range(1, 15, 1) var full_power_wave: int = 1

@export_group("Noite da Caçada")
## Hunters come from this wave on (0 = as written in each wave).
@export_range(0, 15, 1) var hunters_from_wave: int = 0
## Who hunts and how often in the waves that have no hunters of their own.
@export var hunter_unit: UnitData
@export_range(0.0, 60.0, 0.5, "suffix:s") var hunter_interval: float = 14.0
## More hunters in each pack, and alive at once.
@export_range(0, 10, 1) var extra_hunters: int = 0

@export_group("Noite da Maldição")
## The Maldição da Cuca can fall from this wave on (0 = only the usual waves), this often.
@export_range(0, 15, 1) var curse_from_wave: int = 0
@export_range(0.0, 1.0, 0.01) var curse_chance: float = 0.0

@export_group("Noite das Gêmeas")
## Every elite brings a twin.
@export var elite_twins: bool = false
## A fallen elite leaves marked spells around it.
@export var elite_spell: HazardData
@export_range(0, 12, 1) var elite_spells: int = 0
@export_range(0.0, 20.0, 0.1, "suffix:m") var elite_spell_spread: float = 4.0
## The Onda de Purificação turns this part of its usual number of enemies.
@export_range(0.0, 2.0, 0.05) var purification_share: float = 1.0

@export_group("Noite Eterna")
## Nobody rests: from this wave on the Guardian does not heal at the end of a wave (0 = always heals).
@export_range(0, 15, 1) var no_rest_from_wave: int = 0
## The bosses arrive already in Fury.
@export var bosses_in_fury: bool = false


## 1 = no change; `full` = the number of this night, reached little by little.
func power_at(wave_number: int, full: float) -> float:
	if full_power_wave <= 1:
		return full
	return lerpf(1.0, full, clampf(float(wave_number - 1) / float(full_power_wave - 1), 0.0, 1.0))


func rests_after(wave_number: int) -> bool:
	return no_rest_from_wave <= 0 or wave_number < no_rest_from_wave
