class_name DebugArgs
extends RefCounted
## Command line of the debug tools. The only link between the game and the test robot and the
## telemetry, which are not in the release builds (export_presets.cfg): in a release build everything here is off.

const ROBOT_SCRIPT: String = "res://scripts/debug/autoplay_bot.gd"
const ROBOT_ARG: String = "--autoplay"
const TITLE_ARG: String = "--autoplay-title="
const TELEMETRY_SCRIPT: String = "res://scripts/debug/telemetry.gd"
const TELEMETRY_ARG: String = "--telemetry="
const SEED_ARG: String = "--seed="


## The test robot plays instead of a person.
static func robot() -> bool:
	return OS.is_debug_build() and OS.get_cmdline_user_args().has(ROBOT_ARG)


## Videos: seconds that the robot looks at the title screen before it opens a run through the
## menus, like a person (0 = it goes straight into the game).
static func title_seconds() -> float:
	if robot():
		for arg: String in OS.get_cmdline_user_args():
			if arg.begins_with(TITLE_ARG):
				return arg.trim_prefix(TITLE_ARG).to_float()
	return 0.0


## A new robot, or null in a release build.
static func make_robot() -> Node:
	if not robot():
		return null
	var node: Node = (load(ROBOT_SCRIPT) as GDScript).new() as Node
	node.name = "AutoplayBot"
	return node


## Notes of the balance of this run, or null: only in a debug build, for a person who plays with
## the save on, or for a robot that got a folder to write in (--telemetry=FOLDER).
static func make_telemetry() -> Node:
	if not OS.is_debug_build():
		return null
	var wanted: String = ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(TELEMETRY_ARG):
			wanted = arg.trim_prefix(TELEMETRY_ARG)
	if wanted == "" and SaveSystem.path == "":
		return null
	var node: Node = (load(TELEMETRY_SCRIPT) as GDScript).new() as Node
	node.name = "Telemetry"
	if wanted != "":
		node.set(&"folder", wanted)
	return node


## Seed asked for in the command line, or -1.
static func seed_value() -> int:
	if OS.is_debug_build():
		for arg: String in OS.get_cmdline_user_args():
			if arg.begins_with(SEED_ARG):
				return arg.trim_prefix(SEED_ARG).to_int()
	return -1
