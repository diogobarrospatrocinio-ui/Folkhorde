class_name FrameProbe
extends Node
## Bracket node for PerfProbe: the benchmark adds one with role START (runs before every
## other script in _process and _physics_process) and one with role END (runs after them),
## so the difference is the time spent in all game scripts of that frame / physics tick.

enum Role { START, END }

const PRIORITY: int = 1000000

static var _process_start: int = 0
static var _physics_start: int = 0

var role: Role = Role.START


func _init(the_role: Role = Role.START) -> void:
	role = the_role
	var p: int = -PRIORITY if role == Role.START else PRIORITY
	process_priority = p
	process_physics_priority = p
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	if role == Role.START:
		_process_start = Time.get_ticks_usec()
	else:
		PerfProbe.add(PerfProbe.Slot.PROCESS_SCRIPTS, Time.get_ticks_usec() - _process_start)


func _physics_process(_delta: float) -> void:
	if role == Role.START:
		_physics_start = Time.get_ticks_usec()
	else:
		PerfProbe.add(PerfProbe.Slot.PHYSICS_SCRIPTS, Time.get_ticks_usec() - _physics_start)
