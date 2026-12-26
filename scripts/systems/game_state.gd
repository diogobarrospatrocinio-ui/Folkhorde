extends Node
## Run state, run seed and the named RNG streams (CLAUDE.md section 8).
##
## Every piece of gameplay randomness must come from one of these streams.
## Never use the global randf()/randi()/shuffle()/pick_random() for gameplay.

const TRICKS: TrickConfig = preload("res://data/trick_config.tres")
const STREAM_SPAWN: StringName = &"spawn"
const STREAM_SHOP: StringName = &"shop"
const STREAM_CARDS: StringName = &"cards"
const STREAM_EVENTS: StringName = &"events"
const STREAM_COMBAT: StringName = &"combat"
## Where the Luz falls. It decides when it is collected, so it is gameplay.
const STREAM_PICKUPS: StringName = &"pickups"
## The doors of the whole run, drawn at its start, and what is in the chests of the elites.
const STREAM_DOORS: StringName = &"doors"
const STREAM_CHEST: StringName = &"chest"
const STREAM_COSMETIC: StringName = &"cosmetic"

## Order matters only for documentation; each stream's seed is derived from its name.
const STREAM_NAMES: Array[StringName] = [
	STREAM_SPAWN,
	STREAM_SHOP,
	STREAM_CARDS,
	STREAM_EVENTS,
	STREAM_COMBAT,
	STREAM_PICKUPS,
	STREAM_DOORS,
	STREAM_CHEST,
	STREAM_COSMETIC,
]

var run_seed: int = 0
var luz: int = 0
## Luz received in the whole run (telemetry).
var luz_earned: int = 0
## Current wave (WaveManager sets it).
var wave: int = 1
## Run-wide stat modifiers from Dons and relics (cleared by start_run).
var stats: StatModifiers = StatModifiers.new()
## Seconds since the run started (counts only while the game is running).
var run_time: float = 0.0
## Part of a Luz left over by LUZ_GAIN.
var _luz_rest: float = 0.0
## Living allies now or, for a sock without crew, the toys set free in this wave (WeaponSystem
## keeps it; the family Barulho grows with it).
var crew_size: int = 0
var guardian_invincible: bool = false
## Chosen in the title screen and kept for "Jogar de novo" (null = the default ones).
var chosen_guardian: GuardianData
## The night (null = Night 1).
var chosen_mode: RunModeData
## Starting weapon (null = the first of the guardian).
var chosen_weapon: WeaponData
## The Truque and the Badalada of the run (null = the first ones).
var chosen_trick: TrickData
var chosen_chime: ChimeData
## How this run was started (title screen). "Jogar de novo" keeps it: the daily and a code
## start the same seed again, a free run draws a new one.
enum RunKind { FREE, DAILY, CODE }
var run_kind: RunKind = RunKind.FREE
## Seed asked for by the daily or by a code, or -1.
var chosen_seed: int = -1
## Date of the Desafio Diário being played ("2026-12-22").
var daily_date: String = ""

var rng_spawn: RandomNumberGenerator = RandomNumberGenerator.new()
var rng_shop: RandomNumberGenerator = RandomNumberGenerator.new()
var rng_cards: RandomNumberGenerator = RandomNumberGenerator.new()
var rng_events: RandomNumberGenerator = RandomNumberGenerator.new()
var rng_combat: RandomNumberGenerator = RandomNumberGenerator.new()
var rng_pickups: RandomNumberGenerator = RandomNumberGenerator.new()
var rng_doors: RandomNumberGenerator = RandomNumberGenerator.new()
var rng_chest: RandomNumberGenerator = RandomNumberGenerator.new()
## Cosmetic only (particles, sounds, camera shake). How often it is read depends on the clock
## of the machine (sounds that were skipped), so never read it for gameplay decisions.
var rng_cosmetic: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	start_run(0)


## Resets the run state and reseeds every stream from [param seed_value].
func start_run(seed_value: int) -> void:
	run_seed = seed_value
	luz = 0
	luz_earned = 0
	_luz_rest = 0.0
	wave = 1
	run_time = 0.0
	# A slow motion or hit-stop never survives into a new run (TimeScaleController).
	Engine.time_scale = 1.0
	crew_size = 0
	stats.clear()
	for stream_name: StringName in STREAM_NAMES:
		var rng: RandomNumberGenerator = get_stream(stream_name)
		# Assigning the seed also resets the generator state.
		rng.seed = derive_stream_seed(seed_value, stream_name)


## Returns the RNG stream with the given name (one of the STREAM_* constants).
func get_stream(stream_name: StringName) -> RandomNumberGenerator:
	match stream_name:
		STREAM_SPAWN:
			return rng_spawn
		STREAM_SHOP:
			return rng_shop
		STREAM_CARDS:
			return rng_cards
		STREAM_EVENTS:
			return rng_events
		STREAM_COMBAT:
			return rng_combat
		STREAM_PICKUPS:
			return rng_pickups
		STREAM_DOORS:
			return rng_doors
		STREAM_CHEST:
			return rng_chest
		STREAM_COSMETIC:
			return rng_cosmetic
	push_error("GameState: unknown RNG stream '%s'" % stream_name)
	return rng_cosmetic


## Deterministic per-stream seed: the same run seed always gives the same stream seeds,
## and different stream names give independent sequences.
func derive_stream_seed(seed_value: int, stream_name: StringName) -> int:
	var text: String = "folkhorde:%d:%s" % [seed_value, stream_name]
	var digest: PackedByteArray = text.sha256_buffer()
	return digest.decode_s64(0)


## What the next run will be. [param seed_value] is ignored by a free run.
func choose_run(kind: RunKind, seed_value: int = -1, date: String = "") -> void:
	run_kind = kind
	chosen_seed = seed_value if kind != RunKind.FREE else -1
	daily_date = date if kind == RunKind.DAILY else ""


## The seed of the next run: the one that was asked for, or a new one. Not gameplay
## randomness: it only picks a seed that fits in a Código de Desafio.
func new_run_seed() -> int:
	if chosen_seed >= 0:
		return chosen_seed
	var picker: RandomNumberGenerator = RandomNumberGenerator.new()
	picker.randomize()
	return picker.randi_range(0, ChallengeCode.seed_count() - 1)


## Luz earned in the run, with the bonus of LUZ_GAIN (purchases and sales use luz itself).
func add_luz(amount: int) -> void:
	_luz_rest += float(amount) * stats.multiplier(StatModifierData.Stat.LUZ_GAIN)
	amount = floori(_luz_rest + 0.0001)
	_luz_rest -= float(amount)
	luz += amount
	luz_earned += amount


func set_guardian_invincible(enabled: bool) -> void:
	guardian_invincible = enabled
