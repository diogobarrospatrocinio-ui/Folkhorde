class_name TimeScaleController
extends Node
## The only writer of Engine.time_scale (slow motion, hit-stop, freeze frames). Requests run
## on unscaled time (the frame step before the time scale), so they end on time even while
## the tree is paused or the time scale is tiny, and the lowest active request wins. When
## nothing is active the scale is exactly 1.0; it is also restored when this node leaves the
## tree (restart, scene change) and by GameState.start_run.
##
## Unscaled time, not the wall clock: with --fixed-fps (Movie Maker videos, the headless
## robot) a frame is always the same step however long it takes to compute, so a 0.4 s slow
## motion lasts 0.4 s of game video. Engine.time_scale is written only in _process (once per
## frame), so the scale behind each frame's delta is known exactly (unscaled()).

## Requests (slot order does not matter: the lowest scale of the active ones wins).
enum Kind { SLOW_MOTION, HIT_STOP, FREEZE }
const KIND_COUNT: int = 3

## Hit-stops started and skipped by the cooldown (tests).
var hit_stops_total: int = 0

var _until_usec: PackedInt64Array = PackedInt64Array()
var _scale: PackedFloat32Array = PackedFloat32Array()
var _hit_stop_ready_usec: int = 0
## Unscaled clock (microseconds since this node was created).
var _clock_usec: int = 0

## The time scale behind the current frame's delta, and the frame it changed on.
static var _frame_scale_previous: float = 1.0
static var _frame_scale_current: float = 1.0
static var _frame_scale_frame: int = -1


func _init() -> void:
	_until_usec.resize(KIND_COUNT)
	_until_usec.fill(0)
	_scale.resize(KIND_COUNT)
	_scale.fill(1.0)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	_clock_usec += int(unscaled(delta) * 1000000.0)
	update(_clock_usec)


## [param delta] of a _process callback without the time scale (real frame step).
static func unscaled(delta: float) -> float:
	var scale: float = _frame_scale_current
	if Engine.get_process_frames() == _frame_scale_frame:
		# Changed during this frame: this frame's delta still used the previous scale.
		scale = _frame_scale_previous
	return delta / maxf(scale, 0.0001)


## The unscaled clock the requests run on (tests add offsets to it).
func clock_usec() -> int:
	return _clock_usec


func _exit_tree() -> void:
	reset()


## Slow motion for [param seconds] of real time at [param scale] (Onda de Purificação).
func slow_motion(seconds: float, scale: float) -> void:
	_request(Kind.SLOW_MOTION, seconds, scale)


## Freeze frame (boss recruitment): an almost-stopped game for [param seconds].
func freeze(seconds: float, scale: float = 0.02) -> void:
	_request(Kind.FREEZE, seconds, scale)


## Short hit-stop on a strong hit. Ignored while [param cooldown] real seconds have not
## passed since the last one. Returns true if it started.
func hit_stop(seconds: float, scale: float, cooldown: float) -> bool:
	var now: int = _clock_usec
	if now < _hit_stop_ready_usec or seconds <= 0.0:
		return false
	_hit_stop_ready_usec = now + int((seconds + cooldown) * 1000000.0)
	hit_stops_total += 1
	_request(Kind.HIT_STOP, seconds, scale)
	return true


## Applies the requests active at [param now_usec] (unscaled clock). Called once per frame
## by _process; public so tests can drive it.
func update(now_usec: int) -> float:
	var value: float = 1.0
	for k: int in KIND_COUNT:
		if _until_usec[k] > now_usec:
			value = minf(value, _scale[k])
		else:
			_until_usec[k] = 0
	_write_scale(value)
	return value


func is_active() -> bool:
	var now: int = _clock_usec
	for k: int in KIND_COUNT:
		if _until_usec[k] > now:
			return true
	return false


## Cancels every request: the time scale is 1.0 again.
func reset() -> void:
	_until_usec.fill(0)
	_scale.fill(1.0)
	_hit_stop_ready_usec = 0
	_write_scale(1.0)


func _request(kind: Kind, seconds: float, scale: float) -> void:
	if seconds <= 0.0:
		return
	var until: int = _clock_usec + int(seconds * 1000000.0)
	if _until_usec[kind] > _clock_usec:
		# Overlapping request of the same kind: keep the longer and the slower.
		_until_usec[kind] = maxi(_until_usec[kind], until)
		_scale[kind] = minf(_scale[kind], clampf(scale, 0.0, 1.0))
	else:
		_until_usec[kind] = until
		_scale[kind] = clampf(scale, 0.0, 1.0)
	# Applied on the next _process (this frame's delta keeps its scale).


static func _write_scale(value: float) -> void:
	if is_equal_approx(value, Engine.time_scale):
		Engine.time_scale = value
		return
	var frame: int = Engine.get_process_frames()
	if frame != _frame_scale_frame:
		_frame_scale_previous = _frame_scale_current
		_frame_scale_frame = frame
	_frame_scale_current = value
	Engine.time_scale = value
