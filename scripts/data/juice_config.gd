class_name JuiceConfig
extends Resource
## Game-feel parameters (design section 12.5): the Onda de Purificação effect, camera
## shake, hit-stop, death particles, floating numbers and the conversion "drain".
## Every effect is pooled and capped; the numbers here are cosmetic, never gameplay.

@export_group("Onda de Purificação")
## Real-time seconds of slow motion and the time scale during it.
@export_range(0.0, 3.0, 0.05, "suffix:s") var purification_slow_seconds: float = 0.4
@export_range(0.05, 1.0, 0.01) var purification_time_scale: float = 0.25
## Full-screen golden flash: colour, starting opacity and fade time (real seconds). Soft
## and short on purpose: the crowd turning gold must stay visible.
@export var flash_color: Color = Color(1.0, 0.8, 0.3)
@export_range(0.0, 1.0, 0.01) var flash_alpha: float = 0.32
@export_range(0.05, 3.0, 0.05, "suffix:s") var flash_seconds: float = 0.25
## Same flash when a boss joins the legion.
@export_range(0.0, 1.0, 0.01) var recruit_flash_alpha: float = 0.3
@export_range(0.05, 3.0, 0.05, "suffix:s") var recruit_flash_seconds: float = 0.4
## Camera shake (trauma 0..1) and extra camera pull-back.
@export_range(0.0, 1.0, 0.01) var purification_trauma: float = 0.7
@export_range(0.0, 30.0, 0.5, "suffix:m") var purification_pull_back: float = 7.0
@export_range(0.1, 10.0, 0.1, "suffix:s") var pull_back_seconds: float = 2.0
## Giant "+N!" text.
@export_range(8, 400, 1) var big_text_font_size: int = 150
@export_range(0.2, 5.0, 0.05, "suffix:s") var big_text_seconds: float = 1.6
@export var big_text_color: Color = Color(1.0, 0.85, 0.3)

@export_group("Conversion drain (unit shader)")
## Purple "drains" out of a converted unit from the top down, then a squash pop.
@export_range(0.05, 3.0, 0.05, "suffix:s") var conversion_drain_seconds: float = 0.4
@export_range(0.05, 3.0, 0.05, "suffix:s") var purification_drain_seconds: float = 0.9

@export_group("Camera shake")
## Offset at full trauma (shake = trauma squared).
@export_range(0.0, 3.0, 0.01, "suffix:m") var shake_max_offset: float = 0.7
@export_range(0.0, 20.0, 0.1, "suffix:°") var shake_max_roll: float = 2.5
## Trauma lost per second.
@export_range(0.1, 10.0, 0.05) var shake_decay: float = 1.4
@export_range(1.0, 60.0, 0.5, "suffix:Hz") var shake_frequency: float = 22.0
@export_range(0.0, 1.0, 0.01) var elite_fall_trauma: float = 0.5
@export_range(0.0, 1.0, 0.01) var boss_hit_trauma: float = 0.35
@export_range(0.0, 1.0, 0.01) var guardian_hit_trauma: float = 0.15

## Option "reduced shake" (Settings.reduced_shake): what is left of every shake.
@export_range(0.0, 1.0, 0.01) var reduced_shake_factor: float = 0.2

@export_group("Hit-stop")
## Strong hits (elite and boss hits, Onça dash) freeze the game for a moment.
@export_range(0.0, 0.5, 0.005, "suffix:s") var hit_stop_seconds: float = 0.05
@export_range(0.0, 1.0, 0.01) var hit_stop_time_scale: float = 0.05
## No new hit-stop for this long after one (real seconds), so fights never stutter.
@export_range(0.0, 3.0, 0.05, "suffix:s") var hit_stop_cooldown: float = 0.35

@export_group("Death particles")
@export_range(16, 4096, 1) var particle_pool: int = 600
@export_range(1, 32, 1) var particles_per_death: int = 6
## Most bursts started per physics tick (the rest are skipped: a cap for mass deaths).
@export_range(1, 200, 1) var max_bursts_per_tick: int = 14
@export_range(0.05, 3.0, 0.05, "suffix:s") var particle_life: float = 0.55
@export_range(0.0, 30.0, 0.1, "suffix:m/s") var particle_speed: float = 4.0
@export_range(0.0, 60.0, 0.5, "suffix:m/s²") var particle_gravity: float = 14.0
@export_range(0.01, 1.0, 0.01, "suffix:m") var particle_size: float = 0.14
@export var conversion_particle_color: Color = Color(1.0, 0.9, 0.5)

@export_group("Drawings of light")
## Strikes: flat drawings alive at once (streaks, cuts, stars, flowers, waves).
@export_range(16, 1024, 1) var strike_pool: int = 160
@export_range(0.02, 2.0, 0.01, "suffix:s") var streak_seconds: float = 0.2
@export_range(0.02, 2.0, 0.01, "suffix:s") var spin_seconds: float = 0.36
@export_range(0.02, 2.0, 0.01, "suffix:s") var star_seconds: float = 0.22
## A blow of the horde (one drawing at a time, this far apart).
@export_range(0.0, 5.0, 0.05, "suffix:m") var melee_star_radius: float = 0.4
@export_range(0.0, 1.0, 0.01, "suffix:s") var melee_star_interval: float = 0.08
@export_range(0.0, 5.0, 0.05, "suffix:m") var claws_radius: float = 1.25
## The flower of light under a creature that changes sides (at most this many per tick).
@export_range(0, 64, 1) var flowers_per_tick: int = 5
@export_range(0.0, 5.0, 0.05, "suffix:m") var flower_radius: float = 1.1
@export_range(0.05, 3.0, 0.05, "suffix:s") var flower_seconds: float = 0.6
@export var flower_color: Color = Color(1.0, 0.87, 0.48, 0.7)
## The great wave of the Onda de Purificação (its radius is EliteConfig.purification_radius).
@export var wave_color: Color = Color(1.0, 0.86, 0.45, 0.9)
@export_range(0.05, 5.0, 0.05, "suffix:s") var wave_seconds: float = 0.75
## Leaves and petals of the purification, of the Oferendas and of an ally that falls.
@export var leaf_color: Color = Color(0.6, 0.86, 0.36)
@export var ally_fall_color: Color = Color(0.93, 0.8, 0.42)
## The curse that breaks when an enemy falls.
@export var enemy_shard_color: Color = Color(0.5, 0.24, 0.66)
## A weapon evolves: wave, star and sparks around the Guardian.
@export var evolution_color: Color = Color(1.0, 0.68, 0.25)
@export_range(0.0, 40.0, 0.5, "suffix:m") var evolution_radius: float = 9.0
@export_range(0.05, 5.0, 0.05, "suffix:s") var evolution_seconds: float = 1.1
@export_range(0.0, 1.0, 0.01) var evolution_trauma: float = 0.45

@export_group("Moments (Etapa 9)")
## Fusion: a golden ring opens under the new veteran.
@export_range(0, 64, 1) var fusion_particles: int = 14
@export_range(0.0, 20.0, 0.1, "suffix:m/s") var fusion_ring_speed: float = 4.5
## Level-up: a column of light and a ring around the Guardian, behind the cards.
@export var level_up_color: Color = Color(0.55, 0.9, 1.0)
@export_range(0.1, 3.0, 0.05, "suffix:s") var light_burst_seconds: float = 0.9
@export_range(0.5, 20.0, 0.1, "suffix:m") var light_burst_radius: float = 6.0
@export_range(0.0, 1.0, 0.01) var level_up_trauma: float = 0.2
@export_range(0.0, 1.0, 0.01) var level_up_flash_alpha: float = 0.16
@export_range(0.0, 1.0, 0.01) var altar_trauma: float = 0.3
## Her cauldrons: an ally taken back, a cauldron broken.
@export var curse_color: Color = Color(0.75, 0.2, 1.0)
@export_range(0.0, 1.0, 0.01) var cauldron_trauma: float = 0.55
## The mirror army comes: a purple flash, slow motion and the camera pulls back.
@export_range(0.0, 3.0, 0.05, "suffix:s") var mirror_slow_seconds: float = 1.1
@export_range(0.05, 1.0, 0.01) var mirror_time_scale: float = 0.3
@export_range(0.0, 1.0, 0.01) var mirror_flash_alpha: float = 0.45
@export_range(0.0, 1.0, 0.01) var mirror_trauma: float = 0.8
@export_range(0.0, 30.0, 0.5, "suffix:m") var mirror_pull_back: float = 8.0
## Purple bursts out of the ground while the army rises.
@export_range(0.0, 10.0, 0.1, "suffix:s") var mirror_rise_seconds: float = 1.6
## A boss lands in the arena or joins the legion.
@export_range(0.0, 1.0, 0.01) var boss_entrance_trauma: float = 0.45
## Defeat: a red flash and a last shake; the screen only opens after this (real seconds).
@export var defeat_flash_color: Color = Color(0.7, 0.05, 0.1)
@export_range(0.0, 1.0, 0.01) var defeat_flash_alpha: float = 0.55
@export_range(0.0, 5.0, 0.05, "suffix:s") var end_screen_delay: float = 0.9

@export_group("Saci's prank")
## Now and then an allied Saci steals the cap of an enemy, laughs and vanishes in a vortex.
@export_range(1.0, 300.0, 1.0, "suffix:s") var prank_first_seconds: float = 6.0
@export_range(1.0, 300.0, 1.0, "suffix:s") var prank_min_seconds: float = 16.0
@export_range(1.0, 300.0, 1.0, "suffix:s") var prank_max_seconds: float = 34.0
@export_range(0.5, 20.0, 0.1, "suffix:m") var prank_reach: float = 4.0
@export_range(0.1, 5.0, 0.05, "suffix:s") var prank_theft_seconds: float = 0.5
@export_range(0.1, 5.0, 0.05, "suffix:s") var prank_vortex_seconds: float = 1.3

@export_group("Floating numbers")
@export_range(4, 256, 1) var damage_number_pool: int = 40
## Damage that goes on, the powers and the Remendados only open a new number while fewer than
## this are on the screen.
@export_range(1, 60, 1) var steady_numbers: int = 24
@export_range(0.1, 3.0, 0.05, "suffix:s") var damage_number_seconds: float = 0.7
@export_range(0.0, 5.0, 0.05, "suffix:m") var damage_number_rise: float = 1.7
## Jump of a critical number.
@export_range(0.0, 5.0, 0.05, "suffix:m") var damage_number_hop: float = 0.6
## Damage that goes on adds to the same number of an enemy for this long.
@export_range(0.05, 2.0, 0.05, "suffix:s") var damage_number_steady_seconds: float = 0.5
## Two blows this near in time and place share one number.
@export_range(0.0, 1.0, 0.01, "suffix:s") var damage_number_merge_seconds: float = 0.12
@export_range(0.0, 6.0, 0.1, "suffix:m") var damage_number_merge_distance: float = 1.0
## With this many numbers they start to shrink and to gather, and with this many they are at the
## smallest: how big they stay and how much further two of them become one.
@export_range(0, 60, 1) var damage_numbers_few: int = 8
@export_range(1, 60, 1) var damage_numbers_many: int = 24
@export_range(0.2, 1.0, 0.01) var damage_number_full_size: float = 0.62
@export_range(1.0, 4.0, 0.05) var damage_number_full_merge: float = 1.9
## Height of the letters as a part of the distance to the camera.
@export_range(0.005, 0.2, 0.001) var damage_number_size: float = 0.034
## How much larger for ten times the usual damage, and never larger than this.
@export_range(0.0, 2.0, 0.01) var damage_number_growth: float = 0.25
@export_range(1.0, 1000.0, 1.0) var damage_number_usual: float = 25.0
@export_range(1.0, 3.0, 0.01) var damage_number_most: float = 1.4
## A critical one is this many times larger.
@export_range(1.0, 3.0, 0.05) var damage_number_critical: float = 1.5
@export_range(1.0, 3.0, 0.05) var damage_number_hurt: float = 1.3
@export var damage_number_color: Color = Color(1.0, 1.0, 1.0)
@export var damage_number_critical_color: Color = Color(1.0, 0.86, 0.16)
@export var damage_number_hurt_color: Color = Color(1.0, 0.25, 0.2)
