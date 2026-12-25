class_name DebugArgs
extends RefCounted
## Command line of the debug tools. The only link between the game and the test robot and the
## telemetry, which are not in the release builds (export_presets.cfg): in a release build everything here is off.

const ROBOT_SCRIPT: String = "res://scripts/debug/autoplay_bot.gd"
const PILOT_SCRIPT: String = "res://scripts/debug/build_pilot.gd"
const PATH_ARG: String = "--path="
const ROBOT_ARG: String = "--autoplay"
const TITLE_ARG: String = "--autoplay-title="
const TELEMETRY_SCRIPT: String = "res://scripts/debug/telemetry.gd"
const TELEMETRY_ARG: String = "--telemetry="
const GUARDIAN_ARG: String = "--guardian="
const NIGHT_ARG: String = "--night="
const TRICK_ARG: String = "--trick="
const CHIME_ARG: String = "--chime="
const NO_POWERS_ARG: String = "--no-powers"
const NO_SEWING_ARG: String = "--no-sewing"
const WEAPON_ARG: String = "--weapon="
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


## Guardian asked for in the command line (--guardian=jaci), or null.
static func guardian() -> GuardianData:
	var id: String = _value_of(GUARDIAN_ARG)
	return load("res://data/guardians/%s.tres" % id) as GuardianData if id != "" else null


## What the command line chooses instead of the menus: --guardian, --weapon, --trick, --chime and
## --night=N.
static func apply_choices() -> void:
	var path: String = _value_of(PATH_ARG)
	if path != "" and robot():
		(load(PILOT_SCRIPT) as GDScript).call(&"choose_start", StringName(path), maxi(seed_value(), 0))
	var wanted: GuardianData = guardian()
	if wanted != null:
		GameState.chosen_guardian = wanted
	var weapon: String = _value_of(WEAPON_ARG)
	if weapon != "":
		GameState.chosen_weapon = load("res://data/weapons/%s.tres" % weapon) as WeaponData
	var trick: String = _value_of(TRICK_ARG)
	if trick != "":
		GameState.chosen_trick = load("res://data/tricks/%s.tres" % trick) as TrickData
	var chime: String = _value_of(CHIME_ARG)
	if chime != "":
		GameState.chosen_chime = load("res://data/chimes/%s.tres" % chime) as ChimeData
	var night: String = _value_of(NIGHT_ARG)
	if night != "":
		GameState.chosen_mode = GuardianSelect.NIGHTS.mode_for(night.to_int())


## --no-powers: a run without Truques and Badaladas, to measure what they are worth.
static func no_powers() -> bool:
	return OS.is_debug_build() and OS.get_cmdline_user_args().has(NO_POWERS_ARG)


## --no-sewing: the robot never uses the Mesa de Costura, to measure what it is worth.
static func no_sewing() -> bool:
	return OS.is_debug_build() and OS.get_cmdline_user_args().has(NO_SEWING_ARG)


static func _value_of(argument: String) -> String:
	if OS.is_debug_build():
		for arg: String in OS.get_cmdline_user_args():
			if arg.begins_with(argument):
				return arg.trim_prefix(argument)
	return ""
