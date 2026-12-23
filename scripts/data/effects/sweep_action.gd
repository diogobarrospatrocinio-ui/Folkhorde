class_name SweepAction
extends EffectActionData
## A wide front that crosses the arena over the Guardian, towards the nearest enemies, and
## hits each enemy once: Revoada (bats), Estouro de Onças, Estouro da Boiada (fire).
## Shown with golden ghosts of the unit (one MultiMesh per unit type).

@export_group("Front")
## Total width of the front.
@export_range(1.0, 60.0, 0.5, "suffix:m") var width: float = 8.0
@export_range(1.0, 120.0, 1.0, "suffix:m") var distance: float = 40.0
@export_range(1.0, 60.0, 0.5, "suffix:m/s") var speed: float = 22.0
## It starts this far behind the Guardian.
@export_range(0.0, 60.0, 0.5, "suffix:m") var start_behind: float = 12.0

@export_group("Effect")
@export_range(0.0, 2000.0, 1.0) var damage: float = 40.0
@export var follows_enemy_hp: bool = true
@export_range(0.0, 10.0, 0.1, "suffix:s") var stun_seconds: float = 0.0
## Zone left behind (fire) every trail_spacing metres, over the whole width; null = none.
@export var trail: GroundEffectData
@export_range(0.2, 20.0, 0.1, "suffix:m") var trail_spacing: float = 2.0

@export_group("Look")
@export var ghost_unit: UnitData
@export_range(1, 20, 1) var ghost_columns: int = 6
@export_range(1, 6, 1) var ghost_rows: int = 3
@export_range(0.2, 5.0, 0.1) var ghost_scale: float = 1.3
## Light of the ghosts and of the wind of the charge.
@export var ghost_color: Color = Color(1.0, 0.82, 0.35)
## Claw marks inside the front, every few metres (0 = none).
@export_range(0.0, 20.0, 0.5, "suffix:m") var claws_spacing: float = 0.0


func run(actions: ActionSystem, at: Vector3, _unit_type: StringName) -> bool:
	return actions.start_sweep(self, at)
