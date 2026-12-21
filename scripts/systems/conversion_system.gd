class_name ConversionSystem
extends Node
## Onda de Purificação (design section 4). When an enemy elite falls (EventBus.elite_defeated)
## every common enemy within EliteConfig.purification_radius converts, up to
## purification_max, nearest first; elites inside the radius fall too and queue their own
## wave (chain, no limit). Waves wait in a fixed queue and at most waves_per_tick are
## processed per physics tick, so a long chain spreads over frames. Emits
## EventBus.purification_wave(position, count) once per wave. Preallocated buffers only.

const QUEUE_SIZE: int = 64
const SOURCE_PURIFICATION: StringName = &"purification"

var crowd: CrowdManager
## Totals for tests, the run log and records ("maior Onda de Purificação").
var waves_total: int = 0
var converted_total: int = 0
var biggest_wave: int = 0
var chain_total: int = 0

var _queue: PackedVector3Array
var _queue_head: int = 0
var _queue_count: int = 0
var _targets: PackedInt32Array
var _scratch: PackedInt32Array


func _ready() -> void:
	_queue = PackedVector3Array()
	_queue.resize(QUEUE_SIZE)
	EventBus.elite_defeated.connect(_on_elite_defeated)


## Buffers sized from the crowd capacity. Called by Main (and tests) once the crowd is set up.
func setup(value: CrowdManager) -> void:
	crowd = value
	var n: int = maxi(crowd.unit_capacity(), 1) if crowd != null else 1
	_targets = PackedInt32Array()
	_targets.resize(n)
	_scratch = PackedInt32Array()
	_scratch.resize(n)


func _physics_process(_delta: float) -> void:
	process_queue()


## Processes up to EliteConfig.waves_per_tick queued waves. Public so tests can drive it.
func process_queue() -> int:
	if crowd == null or _queue_count == 0:
		return 0
	var per_tick: int = crowd.elite_config.waves_per_tick if crowd.elite_config != null else 1
	var done: int = 0
	while _queue_count > 0 and done < per_tick:
		var at: Vector3 = _queue[_queue_head]
		_queue_head = (_queue_head + 1) % QUEUE_SIZE
		_queue_count -= 1
		purify_at(at)
		done += 1
	return done


func pending_waves() -> int:
	return _queue_count


## Queues a wave at [param at] (an elite fell there, or a forced wave from the benchmark).
func queue_wave(at: Vector3) -> void:
	if _queue_count >= QUEUE_SIZE:
		# A chain longer than the queue: the extra waves happen at once (never lost).
		purify_at(at)
		return
	_queue[(_queue_head + _queue_count) % QUEUE_SIZE] = at
	_queue_count += 1


## One Onda de Purificação at [param at]: converts the nearest common enemies and drops
## every elite in the radius (which queue their own waves). Returns how many converted.
func purify_at(at: Vector3) -> int:
	if crowd == null:
		return 0
	var radius: float = 10.0
	var max_common: int = 25
	if crowd.elite_config != null:
		radius = crowd.elite_config.purification_radius
		max_common = crowd.elite_config.purification_max
	var found: int = crowd.purification_targets(at, radius, max_common, _targets, _scratch)
	var count: int = 0
	for k: int in found:
		var j: int = _targets[k]
		if crowd.is_elite(j):
			chain_total += 1
		if crowd.purify_unit(j):
			count += 1
	waves_total += 1
	converted_total += count
	biggest_wave = maxi(biggest_wave, count)
	print("[purification] wave at (%.1f, %.1f): +%d" % [at.x, at.z, count])
	EventBus.purification_wave.emit(at, count)
	return count


func clear_queue() -> void:
	_queue_head = 0
	_queue_count = 0


func _on_elite_defeated(_unit_type: StringName, position: Vector3) -> void:
	queue_wave(position)
