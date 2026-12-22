class_name AltarData
extends Resource
## One kind of Altar da Mata (design section 8): a place on the map the Guardian may walk to
## and use by staying inside its circle. The horde can help with the work (Altar Corrompido:
## it is torn down). What happens then is an AltarEffectData.

@export_group("Identity")
@export var id: StringName = &""
@export var name_key: StringName = &""
## One line over the altar: what staying there does.
@export var hint_key: StringName = &""
## Message when it is done (empty = none; the chest speaks through its rewards).
@export var done_key: StringName = &""

@export_group("Rules")
@export_range(1, 99, 1) var first_wave: int = 1
## Chance compared with the other altars.
@export_range(0.0, 100.0, 0.1) var weight: float = 1.0
@export_range(0.5, 15.0, 0.1, "suffix:m") var radius: float = 2.6
## Seconds inside the circle.
@export_range(0.1, 60.0, 0.1, "suffix:s") var work_seconds: float = 3.0
## Each ally inside the circle speeds the work up by this much (0.1 = +10%).
@export_range(0.0, 2.0, 0.01) var work_per_ally: float = 0.0
## Outside the circle the work is lost this many times faster than it is done.
@export_range(0.0, 10.0, 0.1) var decay: float = 0.6
## Price in Luz, paid when the work ends (0 = free), and how much it grows each time one of
## these is used in the run.
@export_range(0, 1000, 1) var cost: int = 0
@export_range(0, 1000, 1) var cost_step: int = 0
@export var effect: AltarEffectData

@export_group("Look")
@export var mesh: Mesh
@export var color: Color = Color(1.0, 0.85, 0.35)
@export var sfx: StringName = &"boss_joins"


func price(times_used: int) -> int:
	return cost + cost_step * times_used if cost > 0 else 0
