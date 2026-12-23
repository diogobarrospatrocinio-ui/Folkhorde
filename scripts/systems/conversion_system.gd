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

## Part of the usual number of enemies that a wave turns (RunModeData.purification_share).
var share: float = 1.0
var crowd: CrowdManager
## Totals for tests, the run log and records ("maior Onda de Purificação").
var waves_total: int = 0
var converted_total: int = 0
var biggest_wave: int = 0
var chain_total: int = 0

var _queue: PackedVector3Array
var _queue_head: int = 0
var _queue_count: int = 0
## Enemies still to convert after an Elite Dourada fell, where it fell and how many joined.
var _golden: PackedInt32Array = PackedInt32Array()
var _golden_next: int = 0
var _golden_at: Vector3 = Vector3.ZERO
var _golden_count: int = 0
var golden_total: int = 0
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
	process_golden()
	process_queue()


## An Elite Dourada fell: every enemy on the screen (EliteConfig.golden_radius around the
## Guardian) changes sides, nearest to the elite first, and the Luz comes at once.
func start_golden_wave(at: Vector3) -> void:
	var ec: EliteConfig = crowd.elite_config
	var around: Vector3 = crowd.guardian.global_position if crowd.guardian != null else at
	var count: int = crowd.get_units_in_radius(around, ec.golden_radius, CrowdManager.TEAM_ENEMY, _scratch)
	var order: Array[Vector2] = []
	for k: int in count:
		order.append(Vector2(crowd.get_unit_position(_scratch[k]).distance_squared_to(at), float(_scratch[k])))
	order.sort()
	_golden = PackedInt32Array()
	for entry: Vector2 in order:
		_golden.append(int(entry.y))
	_golden_next = 0
	_golden_at = at
	_golden_count = 0
	golden_total += 1
	GameState.add_luz(ec.golden_luz)
	print("[golden] Elite Dourada fell: %d enemies on the screen, +%d Luz" % [count, ec.golden_luz])


## EliteConfig.golden_per_tick conversions per tick, then one purification_wave for all.
func process_golden() -> void:
	if crowd == null or _golden_next >= _golden.size():
		return
	var last: int = mini(_golden_next + crowd.elite_config.golden_per_tick, _golden.size())
	while _golden_next < last:
		if crowd.purify_unit(_golden[_golden_next]):
			_golden_count += 1
		_golden_next += 1
	if _golden_next >= _golden.size():
		waves_total += 1
		converted_total += _golden_count
		biggest_wave = maxi(biggest_wave, _golden_count)
		EventBus.purification_wave.emit(_golden_at, _golden_count)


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
		max_common = roundi(float(crowd.elite_config.purification_max) * share)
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
	_golden = PackedInt32Array()
	_golden_next = 0


func _on_elite_defeated(_unit_type: StringName, position: Vector3) -> void:
	if crowd != null and crowd.is_golden(crowd.dying_index):
		start_golden_wave(position)
	else:
		queue_wave(position)
