class_name FormationData
extends Resource
## One horde formation (design section 6.3). CrowdManager turns it into a slot target
## for every idle ally and a leash for hunting enemies; no nodes are involved.

enum Shape { RING, WEDGE }

@export_group("Identity")
@export var id: StringName = &""
@export var name_key: StringName = &""

@export_group("Shape")
@export var shape: Shape = Shape.RING
## RING: idle allies sit between ring_radius and ring_radius + ring_spread.
@export_range(0.0, 30.0, 0.1, "suffix:m") var ring_radius: float = 1.5
@export_range(0.0, 30.0, 0.1, "suffix:m") var ring_spread: float = 2.5
## WEDGE: the tip is wedge_tip_distance ahead of the Guardian (movement direction); the
## wedge widens back towards the Guardian over wedge_length up to wedge_half_width.
@export_range(0.0, 30.0, 0.1, "suffix:m") var wedge_tip_distance: float = 6.0
@export_range(0.1, 30.0, 0.1, "suffix:m") var wedge_length: float = 5.0
@export_range(0.1, 30.0, 0.1, "suffix:m") var wedge_half_width: float = 3.0

@export_group("Hunting")
## Allies only chase enemies within leash_radius of the leash centre (the Guardian, moved
## leash_forward_offset ahead in the movement direction).
@export_range(0.5, 60.0, 0.5, "suffix:m") var leash_radius: float = 4.5
@export_range(-20.0, 20.0, 0.5, "suffix:m") var leash_forward_offset: float = 0.0
## How far an ally looks for an enemy to chase.
@export_range(0.5, 60.0, 0.5, "suffix:m") var aggro_radius: float = 6.0
## Only chase enemies at least this far ahead of the Guardian, along the movement direction
## (Investida: the wedge charges forward and ignores what is behind). -INF-like values
## (the default) disable the check.
@export_range(-100.0, 30.0, 0.5, "suffix:m") var min_ahead_distance: float = -100.0

@export_group("Holding (Escudo)")
## Above 0 the formation holds its shape: every ally stays on its slot and only fights
## enemies that come within this distance of the slot (leash and aggro are not used).
@export_range(0.0, 20.0, 0.1, "suffix:m") var hold_radius: float = 0.0
## A small horde has a thin ring, so each ally covers more ground: with hold_small_horde
## allies or fewer the distance is hold_radius_small, and it shrinks to hold_radius at
## hold_big_horde allies.
@export_range(0.0, 20.0, 0.1, "suffix:m") var hold_radius_small: float = 0.0
@export_range(0, 200, 1) var hold_small_horde: int = 10
@export_range(1, 200, 1) var hold_big_horde: int = 30

@export_group("Guard (Investida, Caçada)")
## Allies that stay as bodyguards next to the Guardian whatever the rest of the horde does
## (a few more than the 8 wanted, so there are still 8 while a fallen one is replaced).
@export_range(0, 32, 1) var guard_count: int = 0
## The bodyguards stand on a ring this far from the Guardian...
@export_range(0.5, 10.0, 0.1, "suffix:m") var guard_ring_radius: float = 1.9
## ...and only fight enemies within this distance of the Guardian.
@export_range(0.5, 20.0, 0.1, "suffix:m") var guard_engage_radius: float = 3.6

@export_group("Bonus")
## Ally damage multiplier while this formation is active (Investida: more damage).
@export_range(0.1, 5.0, 0.01) var ally_damage_multiplier: float = 1.0


func holds() -> bool:
	return hold_radius > 0.0


## Hold distance for a horde of [param allies].
func hold_radius_for(allies: int) -> float:
	var t: float = clampf(float(allies - hold_small_horde) / maxf(float(hold_big_horde - hold_small_horde), 1.0), 0.0, 1.0)
	return lerpf(maxf(hold_radius_small, hold_radius), hold_radius, t)
