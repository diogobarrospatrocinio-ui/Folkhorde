extends Node
## Run state, run seed and the named RNG streams (CLAUDE.md section 8).
##
## Every piece of gameplay randomness must come from one of these streams.
## Never use the global randf()/randi()/shuffle()/pick_random() for gameplay.

const STREAM_SPAWN: StringName = &"spawn"
const STREAM_SHOP: StringName = &"shop"
const STREAM_CARDS: StringName = &"cards"
const STREAM_EVENTS: StringName = &"events"
const STREAM_COMBAT: StringName = &"combat"
const STREAM_COSMETIC: StringName = &"cosmetic"

## Order matters only for documentation; each stream's seed is derived from its name.
const STREAM_NAMES: Array[StringName] = [
	STREAM_SPAWN,
	STREAM_SHOP,
	STREAM_CARDS,
	STREAM_EVENTS,
	STREAM_COMBAT,
	STREAM_COSMETIC,
]

var run_seed: int = 0
var luz: int = 0
## Current wave (WaveManager sets it).
var wave: int = 1
## Run-wide stat modifiers from Dons and relics (cleared by start_run).
var stats: StatModifiers = StatModifiers.new()
## Seconds since the run started (counts only while the game is running).
var run_time: float = 0.0
var guardian_invincible: bool = false
## Chosen in the title screen and kept for "Jogar de novo" (null = the default ones).
var chosen_guardian: GuardianData
var chosen_mode: RunModeData

var rng_spawn: RandomNumberGenerator = RandomNumberGenerator.new()
var rng_shop: RandomNumberGenerator = RandomNumberGenerator.new()
var rng_cards: RandomNumberGenerator = RandomNumberGenerator.new()
var rng_events: RandomNumberGenerator = RandomNumberGenerator.new()
var rng_combat: RandomNumberGenerator = RandomNumberGenerator.new()
## Cosmetic only (particles, camera shake). Never read it for gameplay decisions.
var rng_cosmetic: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	start_run(0)


## Resets the run state and reseeds every stream from [param seed_value].
func start_run(seed_value: int) -> void:
	run_seed = seed_value
	luz = 0
	wave = 1
	run_time = 0.0
	# A slow motion or hit-stop never survives into a new run (TimeScaleController).
	Engine.time_scale = 1.0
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


## A seed for a new run that was not asked for a specific seed (Daily Challenge and
## Challenge Codes will pass their own). Not gameplay randomness: it only picks the seed.
func new_run_seed() -> int:
	return int(Time.get_unix_time_from_system() * 1000.0) ^ Time.get_ticks_usec()


func add_luz(amount: int) -> void:
	luz += amount


func set_guardian_invincible(enabled: bool) -> void:
	guardian_invincible = enabled
