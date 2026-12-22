class_name ChallengeTracker
extends Node
## Follows the challenges during a run: reads the RunStats a few times per second (they come
## from EventBus events), completes what was reached and, when the run ends, keeps the
## records. New content enters the pools of the next run.

signal completed(challenge: ChallengeData)

const CHECK_SECONDS: float = 0.5

var stats: RunStats
## Completed in this run, in order.
var completed_now: Array[ChallengeData] = []
## Records broken by this run (SaveSystem.RECORD_KEYS).
var broken_records: Array[String] = []

var _timer: float = 0.0
var _finished: bool = false


func _ready() -> void:
	EventBus.wave_ended.connect(_on_wave_ended)
	EventBus.weapon_evolved.connect(_on_weapon_evolved)


func _physics_process(delta: float) -> void:
	_timer += delta
	if _timer >= CHECK_SECONDS and stats != null and not _finished:
		_timer = 0.0
		check(stats.snapshot())


func check(snapshot: Dictionary) -> void:
	for challenge: ChallengeData in SaveSystem.CHALLENGES.challenges:
		if SaveSystem.is_done(challenge.id):
			continue
		var reached: int = challenge.progress(snapshot)
		SaveSystem.set_progress(challenge, reached)
		if reached >= challenge.target and SaveSystem.complete(challenge):
			print("[challenge] %d %s done: unlocks %s" % [challenge.number, challenge.id, str(challenge.reward_ids)])
			completed_now.append(challenge)
			completed.emit(challenge)


## End of the run (or it was left half way): last check, records and the file.
func finish(snapshot: Dictionary) -> void:
	if _finished:
		return
	_finished = true
	check(snapshot)
	broken_records = SaveSystem.record_run(snapshot)
	SaveSystem.flush()


func _exit_tree() -> void:
	# Left by the pause menu: what was reached still counts.
	if stats != null and not _finished:
		finish(stats.snapshot())


func _on_wave_ended(_wave_number: int) -> void:
	SaveSystem.flush()


func _on_weapon_evolved(_weapon_id: StringName, evolution_id: StringName) -> void:
	SaveSystem.find_evolution(evolution_id)
