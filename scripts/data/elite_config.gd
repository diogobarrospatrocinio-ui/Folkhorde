class_name EliteConfig
extends Resource
## Elites (design sections 4 and 8): a common unit with the elite flag, bigger and tougher,
## with a purple aura and its own hp bar. An elite always converts when it falls and sets
## off the Onda de Purificação (ConversionSystem). No node per elite.

@export_group("Stats")
## Size of an elite compared with the normal unit (body, separation and mesh).
@export_range(1.0, 6.0, 0.05) var size_multiplier: float = 3.0
@export_range(1.0, 50.0, 0.1) var hp_multiplier: float = 6.0
@export_range(0.1, 10.0, 0.05) var damage_multiplier: float = 2.0
@export_range(0.1, 3.0, 0.05) var speed_multiplier: float = 0.9

## Stun, root, confusion and slow last this fraction of their time on an elite.
@export_range(0.0, 1.0, 0.05) var status_duration_multiplier: float = 0.5

@export_group("Onda de Purificação")
## Every common enemy within this distance of a falling elite converts...
@export_range(1.0, 40.0, 0.5, "suffix:m") var purification_radius: float = 10.0
## ...up to this many, nearest first. Elites inside the radius always fall too (chain).
@export_range(1, 250, 1) var purification_max: int = 25
## Chained waves wait in a queue; at most this many are processed per physics tick, so a
## long chain is spread over frames instead of making one frame spike.
@export_range(1, 10, 1) var waves_per_tick: int = 1

@export_group("Elite Dourada")
## Chance of each elite to be golden (events RNG stream).
@export_range(0.0, 1.0, 0.001) var golden_chance: float = 0.01
## When it falls, every enemy this close to the Guardian converts (the whole screen), a few
## per tick, and the Luz comes at once.
@export_range(1.0, 60.0, 0.5, "suffix:m") var golden_radius: float = 24.0
@export_range(1, 250, 1) var golden_per_tick: int = 30
@export_range(0, 1000, 1) var golden_luz: int = 50
@export var golden_color: Color = Color(1.0, 0.86, 0.3)

@export_group("Escort")
## Escort units spawned with an elite (WaveData.elite_escort_count) stand on a tight disc
## around it: from the elite's edge plus escort_inner_gap, out to escort_spread more.
@export_range(0.0, 5.0, 0.05, "suffix:m") var escort_inner_gap: float = 0.4
@export_range(0.5, 10.0, 0.05, "suffix:m") var escort_spread: float = 2.6
## While its elite lives an escort moves with it and never attacks; past this distance it
## is pulled back in (the swarm stays glued). Allies and darts that pick an escort go for
## its elite instead, so the swarm is still there when the Onda de Purificação comes.
@export_range(1.0, 20.0, 0.5, "suffix:m") var escort_leash: float = 5.0

@export_group("Marked attack (Etapa 8)")
## The elite jumps on the Guardian: a circle on the ground first. How often is in WaveData.
@export var slam: HazardData

@export_group("Look")
## Purple aura colour (unit shader, outline pass).
@export var aura_color: Color = Color(0.75, 0.25, 1.0)
## Hp bar above every living enemy elite (pooled, one MultiMesh).
@export_range(1, 32, 1) var hp_bar_pool: int = 8
@export_range(0.2, 6.0, 0.05, "suffix:m") var hp_bar_width: float = 2.4
@export_range(0.02, 1.0, 0.01, "suffix:m") var hp_bar_height: float = 0.32
## Lift of the bar above the elite (along the camera's up axis), added to its body radius.
@export_range(0.0, 5.0, 0.05, "suffix:m") var hp_bar_gap: float = 0.35
@export var hp_bar_color: Color = Color(0.85, 0.3, 1.0)
@export var hp_bar_back_color: Color = Color(0.08, 0.04, 0.1, 0.85)
