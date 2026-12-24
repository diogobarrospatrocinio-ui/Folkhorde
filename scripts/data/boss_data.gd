class_name BossData
extends Resource
## A boss (design section 8): a normal node (scenes/bosses/) driven by this data. Fights the
## legion, then joins it as a legendary ally. The flow in Boss and Main is the same for every
## boss; SerpentBossData (Boitatá) and CucaBossData add their own numbers.

@export var id: StringName = &""
## Name card of the cinematic entrance ("LOBISOMEM").
@export var name_key: StringName = &""
## Who it is, under the name ("o amaldiçoado da lua cheia").
@export var tag_key: StringName = &""
## Name with its article for the recruitment text ("O LOBISOMEM"): BOSS_JOINS formats it.
@export var joins_name_key: StringName = &""
## The boss node (root script: Boss or a subclass).
@export var scene: PackedScene
## How its model moves (walk, poses, blows).
@export var rig: RigData

@export_group("Threads of the Marionetista")
## Where her threads hold it: the part (RigData.Bone) and the point of the model. Only looks;
## they are cut when it is defeated.
@export var thread_parts: PackedInt32Array = PackedInt32Array()
@export var thread_points: PackedVector3Array = PackedVector3Array()
## Size of the shadow on the ground (0 = none).
@export var shadow_size: Vector2 = Vector2(4.0, 3.6)

@export_group("Stats")
@export_range(1.0, 100000.0, 1.0) var max_hp: float = 3000.0
@export_range(0.2, 6.0, 0.05, "suffix:m") var body_radius: float = 1.2
@export_range(0.0, 20.0, 0.1, "suffix:m/s") var move_speed: float = 3.2
## Claw: every contact_interval, every ally within body_radius + contact_reach takes
## contact_damage (at most contact_max_targets); the Guardian, if in reach, takes
## guardian_contact_damage (allies next to it may absorb it, as with any melee hit).
@export_range(0.0, 1000.0, 0.5) var contact_damage: float = 14.0
@export_range(0.0, 1000.0, 0.5) var guardian_contact_damage: float = 6.0
@export_range(0.05, 10.0, 0.05, "suffix:s") var contact_interval: float = 0.8
@export_range(0.0, 5.0, 0.05, "suffix:m") var contact_reach: float = 0.9
@export_range(1, 64, 1) var contact_max_targets: int = 4
## Allies notice the boss from this much farther than their formation's aggro radius.
@export_range(0.0, 20.0, 0.5, "suffix:m") var ally_aggro_bonus: float = 4.0

@export_group("Attacks")
## Special attacks, picked in turn (weighted, combat RNG stream) after attack_gap_seconds.
@export var attacks: Array[BossAttackData] = []
@export_range(0.0, 30.0, 0.1, "suffix:s") var first_attack_delay: float = 3.0
@export_range(0.0, 30.0, 0.1, "suffix:s") var attack_gap_seconds: float = 6.0

@export_group("Fury")
## Below this fraction of its hp the boss enters Fury (faster, shorter gaps).
@export_range(0.0, 1.0, 0.01) var fury_threshold: float = 0.3
@export_range(1.0, 5.0, 0.05) var fury_speed_multiplier: float = 1.45
@export_range(0.1, 1.0, 0.05) var fury_gap_multiplier: float = 0.55
@export var fury_eye_color: Color = Color(1.0, 0.15, 0.05)

@export_group("Entrance")
## Cinematic entrance: the game pauses, letterbox, the camera focuses the boss, name card.
@export_range(0.5, 10.0, 0.1, "suffix:s") var entrance_seconds: float = 2.8
## Where it appears: this far from the arena centre, on the side opposite the Guardian.
@export_range(0.0, 40.0, 0.5, "suffix:m") var spawn_distance: float = 16.0
@export var entrance_sfx: StringName = &"boss_growl"
## Music (AudioConfig): the stinger of the entrance and the track of the fight.
@export var entrance_music: StringName = &"boss_entrance"
@export var fight_music: StringName = &"boss"

@export_group("Timeout and recruitment")
## If the boss wave times out, the boss runs to the border at this speed and leaves
## (no recruitment).
@export_range(0.0, 40.0, 0.5, "suffix:m/s") var flee_speed: float = 10.0
## Freeze frame and the giant "JOINS THE LEGION" text.
@export_range(0.0, 5.0, 0.05, "suffix:s") var recruit_freeze_seconds: float = 1.2
@export_range(0.5, 10.0, 0.1, "suffix:s") var recruit_text_seconds: float = 3.2
@export var recruit_sfx: StringName = &"boss_joins"

## False for the Cuca: she does not join, the sun rises instead (Main plays the victory).
@export var recruitable: bool = true

@export_group("As a legendary ally")
## Natural colour that takes the place of the purple when it is purified.
@export var ally_color: Color = Color(1.0, 0.82, 0.35)
## Distance behind the Guardian where it walks when there is nothing to fight.
@export_range(0.0, 20.0, 0.5, "suffix:m") var ally_follow_distance: float = 4.0
@export_range(0.0, 20.0, 0.1, "suffix:m/s") var ally_speed: float = 6.5
## Hunts enemies within this distance of the Guardian.
@export_range(0.0, 30.0, 0.5, "suffix:m") var ally_hunt_radius: float = 9.0
## Swipe: every ally_attack_interval, every enemy within ally_attack_radius takes damage.
@export_range(0.0, 1000.0, 0.5) var ally_attack_damage: float = 30.0
@export_range(0.5, 10.0, 0.1, "suffix:m") var ally_attack_radius: float = 2.6
@export_range(0.05, 10.0, 0.05, "suffix:s") var ally_attack_interval: float = 0.9
## Howl every ally_howl_interval: these modifiers for ally_howl_seconds (design: +30%
## ally damage for 4 s every 15 s) and the whole army flashes. 0 = only when it joins.
@export_range(0.0, 120.0, 0.5, "suffix:s") var ally_howl_interval: float = 15.0
@export_range(0.1, 30.0, 0.1, "suffix:s") var ally_howl_seconds: float = 4.0
@export var ally_howl_modifiers: Array[StatModifierData] = []
@export_range(0.0, 2.0, 0.05, "suffix:s") var ally_howl_flash_seconds: float = 0.35
@export var ally_howl_sfx: StringName = &"boss_howl"
