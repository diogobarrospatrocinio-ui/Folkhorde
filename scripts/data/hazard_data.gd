class_name HazardData
extends Resource
## An attack marked on the ground before it lands (Etapa 8): a circle or a line. The horde
## never blocks it, it goes on even if its owner falls, and walking out of the mark avoids it.
## HazardSystem draws it and lands it.

enum Shape { CIRCLE, LINE }
## What the enemy that made the mark does when it lands: nothing, runs along the line, or
## jumps so that it lands exactly with it.
enum OwnerMove { NONE, RUSH, LEAP }

## No attack is ever announced for less than this (coordinator rule).
const MIN_WARNING: float = 0.8

@export var id: StringName = &""
@export var shape: Shape = Shape.CIRCLE

@export_group("Mark")
@export_range(0.8, 6.0, 0.05, "suffix:s") var warning_seconds: float = 1.0
## Radius of the circle, or half of the width of the line.
@export_range(0.2, 15.0, 0.05, "suffix:m") var radius: float = 2.5
## LINE only.
@export_range(1.0, 90.0, 0.5, "suffix:m") var length: float = 14.0
## LINE only: the blow runs along the line at this speed (0 = the whole line at once).
@export_range(0.0, 100.0, 0.5, "suffix:m/s") var sweep_speed: float = 0.0
## Crimson, away from the orange of the horde.
@export var color: Color = Color(0.9, 0.03, 0.08)

@export_group("Blow")
## Damage to the Guardian caught inside, before GuardianData.max_hit_fraction.
@export_range(0.0, 200.0, 0.5) var guardian_damage: float = 6.0
## Extra Guardian damage per wave after the first (0.05 = +5% of the base each).
@export_range(0.0, 1.0, 0.01) var damage_per_wave: float = 0.05
@export_range(0.0, 1000.0, 0.5) var ally_damage: float = 8.0
@export_range(0, 400, 1) var max_allies_hit: int = 4
@export_range(0.0, 30.0, 0.5, "suffix:m/s") var knockback: float = 3.0
## Zone left behind on the ground (circles only; null = none).
@export var aftermath: GroundEffectData

@export_group("Owner")
@export var owner_move: OwnerMove = OwnerMove.NONE
@export_range(0.1, 2.0, 0.05, "suffix:s") var leap_seconds: float = 0.45
@export_range(0.0, 10.0, 0.1, "suffix:m") var leap_height: float = 3.0
## A line starts this far behind its owner, and the owner attacks from between these
## distances to the Guardian.
@export_range(0.0, 40.0, 0.5, "suffix:m") var min_range: float = 3.0
@export_range(0.0, 60.0, 0.5, "suffix:m") var max_range: float = 13.0

@export_group("Sound")
@export var warning_sfx: StringName = &"warning"
@export var impact_sfx: StringName = &""


func warning() -> float:
	return maxf(warning_seconds, MIN_WARNING)


## Guardian damage in wave [param wave] (1 = the base).
func damage_in_wave(wave: int) -> float:
	return guardian_damage * (1.0 + damage_per_wave * float(maxi(wave - 1, 0)))
