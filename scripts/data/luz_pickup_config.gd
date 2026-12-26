class_name LuzPickupConfig
extends Resource
## The Retalhos on the ground (Grande Atualização, section 7.8): what each defeat leaves, how they
## are fetched and what the piggy bank does with the rest at the end of a wave.

@export_group("What a defeat leaves")
## Defeated inside the light: it becomes a friend and leaves this many times UnitData.scraps.
@export_range(0, 10, 1) var inside_times: int = 1
## Defeated outside: it comes apart and leaves this many times.
@export_range(0, 10, 1) var outside_times: int = 2
## The roll of cloth of an elite.
@export_range(0, 200, 1) var elite_roll: int = 10
## The rain of a boss: how many pieces, and what each one is worth. It falls and comes to the sock.
@export_range(0, 60, 1) var boss_pieces: int = 16
@export_range(1, 50, 1) var boss_piece_value: int = 2
@export_range(0.5, 12.0, 0.1, "suffix:m") var boss_rain_radius: float = 4.0

@export_group("On the ground")
## At most this many; above it, the worth goes to the nearest one, which grows.
@export_range(8, 400, 1) var most: int = 60
@export_range(0.0, 3.0, 0.05, "suffix:m") var scatter_radius: float = 0.7
## Share of what is still on the ground at the end of the wave that the piggy bank hands over.
@export_range(0.0, 1.0, 0.05) var swept_share: float = 0.5

@export_group("Fetching")
## Pieces within this distance of the sock fly to it (finds raise it).
@export_range(0.0, 20.0, 0.1, "suffix:m") var magnet_radius: float = 2.0
@export_range(0.5, 60.0, 0.5, "suffix:m/s") var fly_speed: float = 14.0
@export_range(0.05, 3.0, 0.05, "suffix:m") var collect_radius: float = 0.5
## Allies that fetch (StatModifierData.GATHERERS): how fast they run and how near they take it.
@export_range(1.0, 4.0, 0.05) var gatherer_speed: float = 1.6
@export_range(0.1, 2.0, 0.05, "suffix:m") var gatherer_reach: float = 0.7

@export_group("Looks")
## Half the width of a square of cloth.
@export_range(0.05, 2.0, 0.01, "suffix:m") var size: float = 0.26
## Pieces worth this much or more are bows, and rolls of cloth.
@export_range(2, 100, 1) var bow_from: int = 3
@export_range(2, 100, 1) var roll_from: int = 10
## A piece that keeps receiving grows: this much per Retalho above its shape, up to the limit.
@export_range(0.0, 0.2, 0.005) var grow_per_value: float = 0.02
@export_range(1.0, 3.0, 0.05) var grow_most: float = 1.6
## The cloths they were cut from (never purple: that is the colour of the enemies).
@export var cloths: Array[Color] = [Color(0.95, 0.27, 0.3), Color(0.18, 0.78, 0.76), Color(1.0, 0.78, 0.2)]
