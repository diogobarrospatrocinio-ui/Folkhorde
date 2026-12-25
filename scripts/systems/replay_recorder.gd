class_name ReplayRecorder
extends Node
## Records the crowd about 10 times per second into a fixed ring buffer and keeps the few
## seconds around the biggest peak of conversions of the run (design section 12.4). Nothing is
## allocated while it records; only a new record copies its frames out of the ring. Memory:
## (ring + clip) × (272 + 10 bytes per unit), about 0.4 MB with the caps of the crowd.

@export var config: ReplayConfig

var crowd: CrowdManager
var guardian: Guardian
## The bosses in the arena (the hostile one and the recruited ones).
var bosses: Array[Boss] = []
## The living Remendados, or null (tests, benchmark).
var patchworks: PatchworkSystem
var recording: bool = true
## Cost of the recording (benchmark).
var captures: int = 0
var capture_usec: int = 0
## The best moment so far, or null.
var best: ReplayClip

var _ring: PackedByteArray = PackedByteArray()
var _stride: int = 0
var _capacity: int = 0
var _max_units: int = 0
## Frames recorded since the start of the run.
var _recorded: int = 0
var _clock: float = 0.0
var _next: float = 0.0
var _models: int = 0
var _model_offset: int = 0
## Per frame of the ring: conversions and the sum of their places.
var _conversions: PackedInt32Array = PackedInt32Array()
var _places: PackedVector3Array = PackedVector3Array()
## Biggest Onda de Purificação of each frame.
var _waves: PackedInt32Array = PackedInt32Array()
var _new_wave: int = 0
var _new_conversions: int = 0
var _new_places: Vector3 = Vector3.ZERO
## The peak waiting for the seconds after it.
var _peak_frame: int = -1
var _peak_value: int = 0
var _peak_center: Vector3 = Vector3.ZERO
var _record_value: int = 0


func setup(crowd_manager: CrowdManager, the_guardian: Guardian) -> void:
	crowd = crowd_manager
	guardian = the_guardian
	if config == null:
		config = ReplayConfig.new()
	_max_units = crowd.unit_capacity()
	_stride = ReplayFormat.stride(_max_units)
	_capacity = config.ring_frames()
	_ring.resize(_capacity * _stride)
	_conversions.resize(_capacity)
	_places.resize(_capacity)
	_waves.resize(_capacity)
	if not EventBus.unit_converted.is_connected(_on_unit_converted):
		EventBus.unit_converted.connect(_on_unit_converted)
		EventBus.purification_wave.connect(_on_purification_wave)


func _physics_process(delta: float) -> void:
	if crowd == null or not recording:
		return
	var tp: int = PerfProbe.begin()
	advance(delta)
	PerfProbe.finish(PerfProbe.Slot.EFFECTS, tp)


func advance(delta: float) -> void:
	_clock += delta
	_next -= delta
	if _next <= 0.0:
		_next += 1.0 / float(config.frames_per_second)
		var t0: int = Time.get_ticks_usec()
		capture()
		capture_usec += Time.get_ticks_usec() - t0
		captures += 1


## One frame of the crowd into the ring; then looks for a new peak.
func capture() -> void:
	var slot: int = _recorded % _capacity
	var o: int = slot * _stride
	var g: Vector3 = guardian.global_position if guardian != null else crowd.guardian_position
	_ring.encode_float(o, _clock)
	_ring.encode_u16(o + 4, ReplayFormat.pack_place(g.x))
	_ring.encode_u16(o + 6, ReplayFormat.pack_place(g.z))
	_ring[o + 8] = ReplayFormat.pack_facing(guardian.facing() if guardian != null else Vector2(0.0, 1.0))
	_ring[o + 10] = clampi(roundi(crowd.aura_radius * ReplayFormat.AURA_SCALE), 0, 255)
	_ring[o + 11] = 0
	_models = 0
	_model_offset = o + ReplayFormat.HEADER_BYTES
	for boss: Boss in bosses:
		if boss.visible:
			boss.write_replay(self)
	if patchworks != null:
		patchworks.write_replay(self)
	_ring[o + 9] = _models
	_ring.encode_u16(o + 12, crowd.write_snapshot(_ring, o + ReplayFormat.UNITS_OFFSET, _max_units))
	_ring.encode_u16(o + 14, mini(_new_conversions, 65535))
	_conversions[slot] = _new_conversions
	_places[slot] = _new_places
	_waves[slot] = _new_wave
	_new_wave = 0
	_new_conversions = 0
	_new_places = Vector3.ZERO
	_recorded += 1
	_look_for_peak()


## One unique model of this frame (called by Boss.write_replay).
func add_model(id: StringName, at: Vector3, direction: Vector2, size: float, golden: bool) -> void:
	var kind: int = config.model_index(id)
	if kind < 0 or _models >= ReplayFormat.MAX_MODELS:
		return
	var o: int = _model_offset + _models * ReplayFormat.MODEL_BYTES
	_ring[o] = kind
	_ring.encode_u16(o + 1, ReplayFormat.pack_place(at.x))
	_ring.encode_u16(o + 3, ReplayFormat.pack_place(at.z))
	_ring[o + 5] = ReplayFormat.pack_height(at.y + ReplayFormat.MODEL_DEPTH)
	_ring[o + 6] = ReplayFormat.pack_facing(direction)
	_ring[o + 7] = mini(ReplayFormat.pack_size(size), 127) | (ReplayFormat.GOLDEN_BIT if golden else 0)
	_models += 1


## The run is over (or the sunrise begins): keeps what there is of a peak still being
## recorded. A run without a single conversion keeps its last seconds.
func stop() -> ReplayClip:
	if not recording:
		return best
	recording = false
	if _peak_frame < 0 and best == null and _recorded > 0:
		_peak_frame = _recorded - 1
		_peak_center = guardian.global_position if guardian != null else Vector3.ZERO
	if _peak_frame >= 0:
		_keep()
	return best


## Bytes in use (the ring and the best clip).
func memory_bytes() -> int:
	return _ring.size() + (best.memory_bytes() if best != null else 0)


func _look_for_peak() -> void:
	var now: int = _recorded - 1
	var window: int = mini(maxi(roundi(config.peak_window * float(config.frames_per_second)), 1), mini(_recorded, _capacity))
	var total: int = 0
	var most: int = -1
	var most_frame: int = now
	var places: Vector3 = Vector3.ZERO
	for back: int in window:
		var slot: int = (now - back) % _capacity
		total += _conversions[slot]
		places += _places[slot]
		if _conversions[slot] > most:
			most = _conversions[slot]
			most_frame = now - back
	if total > maxi(_record_value, _peak_value):
		_peak_value = total
		_peak_frame = most_frame
		_peak_center = places / float(total)
	if _peak_frame >= 0 and now - _peak_frame >= roundi(config.seconds_after * float(config.frames_per_second)):
		_keep()


## Copies the frames around the peak out of the ring.
func _keep() -> void:
	var fps: float = float(config.frames_per_second)
	var last: int = mini(_recorded - 1, _peak_frame + roundi(config.seconds_after * fps))
	var first: int = maxi(maxi(_peak_frame - roundi(config.seconds_before * fps), _recorded - _capacity), 0)
	var clip: ReplayClip = ReplayClip.new()
	clip.stride = _stride
	clip.frame_seconds = 1.0 / fps
	clip.peak_frame = _peak_frame - first
	clip.conversions = _peak_value
	clip.center = _peak_center
	clip.wave = GameState.wave
	for f: int in range(first, last + 1):
		clip.purification = maxi(clip.purification, _waves[f % _capacity])
	var from: int = first
	while from <= last:
		var slot: int = from % _capacity
		var run: int = mini(last - from + 1, _capacity - slot)
		clip.bytes.append_array(_ring.slice(slot * _stride, (slot + run) * _stride))
		from += run
	clip.frames = last - first + 1
	best = clip
	_record_value = _peak_value
	_peak_value = 0
	_peak_frame = -1
	print("[replay] best moment: +%d (%d conversions) in wave %d (%d frames, %.0f KB)" % [clip.shown_count(), clip.conversions, clip.wave, clip.frames, float(clip.memory_bytes()) / 1024.0])


func _on_unit_converted(_unit_type: StringName, position: Vector3, source: StringName) -> void:
	if source != &"sunrise":
		_new_conversions += 1
		_new_places += position


func _on_purification_wave(_position: Vector3, count: int) -> void:
	_new_wave = maxi(_new_wave, count)
