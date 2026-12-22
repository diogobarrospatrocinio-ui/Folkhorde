class_name PerfProbe
extends RefCounted
## Lightweight timing probes for the benchmark breakdown (Etapa 5 profiling).
##
## Systems wrap their per-frame work in begin()/finish(); when disabled (the default, and
## always in normal play) both calls are a single branch. The benchmark enables it and
## prints the average cost per call and per frame of each slot.

enum Slot {
	PHYSICS_SCRIPTS, ## every script _physics_process of one physics tick (bracket nodes)
	PROCESS_SCRIPTS, ## every script _process of one frame (bracket nodes)
	CROWD_SIM,
	CROWD_GRID,
	CROWD_RETARGET,
	CROWD_MOVE_FIGHT,
	CROWD_RENDER,
	CROWD_EVENTS, ## kill / conversion signals and their listeners
	CROWD_SHADER_PARAMS,
	WEAPONS,
	WEAPON_VISUALS,
	PROJECTILES,
	LUZ,
	HUD,
	EFFECTS,
	BENCH_TOP_UP,
	GROUND, ## GroundEffects zones
	ACTIONS, ## ActionSystem: sweeps, tornados, rain
	TRIBES,
}

const SLOT_NAMES: PackedStringArray = [
	"physics_scripts", "process_scripts", "crowd_sim", "  crowd_grid", "  crowd_retarget", "  crowd_move_fight", "crowd_render", "crowd_events",
	"crowd_shader_params", "weapons", "weapon_visuals", "projectiles", "luz", "hud",
	"effects", "bench_top_up", "ground", "actions", "tribes",
]

static var enabled: bool = false
static var _usec: PackedInt64Array = PackedInt64Array()
static var _calls: PackedInt64Array = PackedInt64Array()
static var _max_usec: PackedInt64Array = PackedInt64Array()


static func reset() -> void:
	_usec.resize(Slot.size())
	_calls.resize(Slot.size())
	_max_usec.resize(Slot.size())
	_usec.fill(0)
	_calls.fill(0)
	_max_usec.fill(0)


## Returns the start time (0 when disabled). Pass it to finish().
static func begin() -> int:
	return Time.get_ticks_usec() if enabled else 0


static func finish(slot: Slot, start_usec: int) -> void:
	if not enabled or _usec.is_empty():
		return
	add(slot, Time.get_ticks_usec() - start_usec)


static func add(slot: Slot, usec: int) -> void:
	if not enabled or _usec.is_empty():
		return
	_usec[slot] += usec
	_calls[slot] += 1
	if usec > _max_usec[slot]:
		_max_usec[slot] = usec


static func total_usec(slot: Slot) -> int:
	return _usec[slot] if not _usec.is_empty() else 0


static func calls(slot: Slot) -> int:
	return _calls[slot] if not _calls.is_empty() else 0


static func max_usec(slot: Slot) -> int:
	return _max_usec[slot] if not _max_usec.is_empty() else 0


## One line per slot: average ms per call, calls, max ms, and ms per [param frames] frame.
static func report(frames: int, ticks: int) -> String:
	var lines: PackedStringArray = PackedStringArray()
	for s: int in Slot.size():
		if _calls[s] == 0:
			continue
		lines.append("PERF %-20s per_call=%.3f ms calls=%d max=%.3f ms per_frame=%.3f ms per_tick=%.3f ms" % [
			SLOT_NAMES[s], float(_usec[s]) / float(_calls[s]) / 1000.0, _calls[s],
			float(_max_usec[s]) / 1000.0, float(_usec[s]) / float(maxi(frames, 1)) / 1000.0,
			float(_usec[s]) / float(maxi(ticks, 1)) / 1000.0])
	return "\n".join(lines)
