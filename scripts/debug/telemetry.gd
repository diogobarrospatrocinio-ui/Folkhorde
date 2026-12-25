class_name Telemetry
extends Node
## Balance notes of a run (Etapa 11, debug builds only): one CSV per run in user://telemetry/,
## one row per wave, written when the shop after the wave closes (its purchases belong to the
## wave) or when the run ends. Main adds it through DebugArgs, so it is not in the release
## builds. The robots write into the folder given by --telemetry=FOLDER.

const FOLDER: String = "user://telemetry"
const HEADER: String = "started,seed,guardian,mode,player,wave,result,time_s,duration_s,force,allies,allies_peak,enemies_peak,hp_min,hp_max,luz_earned,luz_spent,luz_left,level,xp_total,conv_aura,conv_purification,conv_relic,kills_inside,kills_outside,allies_lost,purchases,rerolls,altars,offerings,abilities,elites,biggest_purification,first_elite_s,fury_s,damage_taken,fusions,threads,sewn,patchworks_alive,patchworks_fallen"

const PURIFICATION_SOURCES: Array[StringName] = [&"purification", &"elite", &"sunrise"]

var main: Main
var folder: String = FOLDER
var path: String = ""
## Rows of this run (tests).
var rows: PackedStringArray = PackedStringArray()

var _wave: int = 0
var _wave_running: bool = false
var _duration: float = 0.0
var _allies_peak: int = 0
var _enemies_peak: int = 0
var _hp_min: float = 0.0
var _fury: float = 0.0
var _biggest: int = 0
## Moment of the run when the first elite fell (-1 = not yet).
var _first_elite: float = -1.0
var _conversions: Dictionary[StringName, int] = {}
## Counters of the run when the wave began.
var _before: Dictionary = {}
var _started: String = ""


func _ready() -> void:
	_started = Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	EventBus.wave_started.connect(_on_wave_started)
	EventBus.wave_ended.connect(_on_wave_ended)
	EventBus.unit_converted.connect(_on_unit_converted)
	EventBus.purification_wave.connect(_on_purification_wave)
	EventBus.elite_defeated.connect(_on_elite_defeated)
	EventBus.run_ended.connect(_on_run_ended)


func _physics_process(delta: float) -> void:
	if main == null or not _wave_running:
		return
	var crowd: CrowdManager = main.arena.crowd
	_duration += delta
	_allies_peak = maxi(_allies_peak, crowd.ally_count)
	_enemies_peak = maxi(_enemies_peak, crowd.enemy_count)
	_hp_min = minf(_hp_min, main.guardian.hp)
	if main.guardian.fury.active:
		_fury += delta


func _on_wave_started(wave_number: int) -> void:
	if _wave > 0:
		_write_row("cleared")
	_wave = wave_number
	_wave_running = true
	_duration = 0.0
	_fury = 0.0
	_biggest = 0
	_allies_peak = 0
	_enemies_peak = 0
	_hp_min = main.guardian.hp
	_conversions.clear()
	_before = _totals()


func _on_wave_ended(_wave_number: int) -> void:
	_wave_running = false


func _on_run_ended(victory: bool, _stats: Dictionary) -> void:
	_write_row("victory" if victory else "defeat")
	_wave = 0
	_wave_running = false


func _on_unit_converted(_unit_type: StringName, _position: Vector3, source: StringName) -> void:
	_conversions[source] = _conversions.get(source, 0) + 1


func _on_purification_wave(_position: Vector3, count: int) -> void:
	_biggest = maxi(_biggest, count)


func _on_elite_defeated(_unit_type: StringName, _position: Vector3) -> void:
	if _first_elite < 0.0:
		_first_elite = GameState.run_time


## What only grows during the run: a row keeps the difference since the wave began.
func _totals() -> Dictionary:
	var stats: RunStats = main.stats
	return {
		"earned": GameState.luz_earned, "inside": stats.kills_inside, "outside": stats.kills_outside,
		"lost": stats.allies_lost, "purchases": main.shop.purchases,
		"rerolls": main.shop.rerolls_total, "altars": stats.altars, "offerings": stats.offerings,
		"abilities": stats.abilities, "elites": stats.elites_defeated, "damage": stats.damage_taken,
		"fusions": stats.fusions, "luz": GameState.luz,
		"threads": main.patchworks.threads_total, "sewn": main.patchworks.sewn_total + main.patchworks.parts_total, "fallen": main.patchworks.falls_total,
	}


func _write_row(result: String) -> void:
	var now: Dictionary = _totals()
	var crowd: CrowdManager = main.arena.crowd
	var since: Callable = func(key: String) -> int: return int(now[key]) - int(_before.get(key, 0))
	var earned: int = since.call("earned") as int
	var spent: int = int(_before.get("luz", 0)) + earned - GameState.luz
	var aura: int = _conversions.get(&"aura", 0)
	var purification: int = 0
	for source: StringName in PURIFICATION_SOURCES:
		purification += _conversions.get(source, 0)
	# Relics, totems, boons and evolutions.
	var relic: int = -aura - purification
	for source: StringName in _conversions:
		relic += _conversions[source]
	var player: String = "person"
	if DebugArgs.robot():
		player = "still" if OS.get_cmdline_user_args().has("--autoplay-still") else ("dodge" if OS.get_cmdline_user_args().has("--autoplay-dodge") else "robot")
	var values: Array = [
		_started, GameState.run_seed, main.guardian.data.id,
		GameState.chosen_mode.id if GameState.chosen_mode != null else &"normal", player, _wave, result,
		"%.1f" % GameState.run_time, "%.1f" % _duration, crowd.legion_force, crowd.ally_count, _allies_peak, _enemies_peak,
		"%.1f" % _hp_min, "%.0f" % main.guardian.max_hp(), earned, spent, GameState.luz,
		main.level_up.level, main.level_up.xp_total, aura, purification, relic,
		since.call("inside"), since.call("outside"), since.call("lost"), since.call("purchases"),
		since.call("rerolls"), since.call("altars"), since.call("offerings"), since.call("abilities"), since.call("elites"),
		_biggest, "%.1f" % _first_elite, "%.1f" % _fury, "%.1f" % (float(now["damage"]) - float(_before.get("damage", 0.0))), since.call("fusions"),
		since.call("threads"), since.call("sewn"), main.patchworks.living.size(), since.call("fallen"),
	]
	var cells: PackedStringArray = PackedStringArray()
	for value: Variant in values:
		cells.append(str(value))
	var row: String = ",".join(cells)
	rows.append(row)
	_append(row)


func _append(row: String) -> void:
	var first: bool = path == ""
	if first:
		DirAccess.make_dir_recursive_absolute(folder)
		path = "%s/%s_%s_%d.csv" % [folder, _started, main.guardian.data.id, GameState.run_seed]
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE if first else FileAccess.READ_WRITE)
	if file == null:
		print("[telemetry] cannot write %s" % path)
		return
	if first:
		file.store_line(HEADER)
		print("[telemetry] %s" % ProjectSettings.globalize_path(path))
	else:
		file.seek_end()
	file.store_line(row)
