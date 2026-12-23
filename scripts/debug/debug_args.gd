class_name DebugArgs
extends RefCounted
## Command line of the debug tools. The only link between the game and the test robot, which is
## not in the release builds (export_presets.cfg): in a release build everything here is off.

const ROBOT_SCRIPT: String = "res://scripts/debug/autoplay_bot.gd"
const ROBOT_ARG: String = "--autoplay"
const SEED_ARG: String = "--seed="


## The test robot plays instead of a person.
static func robot() -> bool:
	return OS.is_debug_build() and OS.get_cmdline_user_args().has(ROBOT_ARG)


## A new robot, or null in a release build.
static func make_robot() -> Node:
	if not robot():
		return null
	var node: Node = (load(ROBOT_SCRIPT) as GDScript).new() as Node
	node.name = "AutoplayBot"
	return node


## Seed asked for in the command line, or -1.
static func seed_value() -> int:
	if OS.is_debug_build():
		for arg: String in OS.get_cmdline_user_args():
			if arg.begins_with(SEED_ARG):
				return arg.trim_prefix(SEED_ARG).to_int()
	return -1
