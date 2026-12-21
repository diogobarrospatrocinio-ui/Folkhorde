class_name RunStats
extends Node
## Per-run statistics from EventBus events (never per unit per frame). Printed to the
## console and sent with run_ended when the run ends; shown on the defeat screen.

var conversions: int = 0
var kills_inside: int = 0
var kills_outside: int = 0
var allies_lost: int = 0
var damage_taken: float = 0.0
var max_force: int = 0


func _ready() -> void:
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.unit_converted.connect(_on_unit_converted)
	EventBus.ally_died.connect(_on_ally_died)
	EventBus.guardian_damaged.connect(_on_guardian_damaged)


func track_force(force: int) -> void:
	max_force = maxi(max_force, force)


func snapshot() -> Dictionary:
	return {
		"seed": GameState.run_seed,
		"duration_s": snappedf(GameState.run_time, 0.1),
		"wave": GameState.wave,
		"max_force": max_force,
		"conversions": conversions,
		"kills_inside": kills_inside,
		"kills_outside": kills_outside,
		"allies_lost": allies_lost,
		"damage_taken": snappedf(damage_taken, 0.1),
		"luz": GameState.luz,
	}


## One console line per run, for Diogo's playtest notes.
static func format_line(stats: Dictionary) -> String:
	return "[run] duration=%ss wave=%d max_force=%d conversions=%d kills_inside=%d kills_outside=%d allies_lost=%d damage_taken=%s luz=%d seed=%d" % [
		str(stats["duration_s"]), stats["wave"], stats["max_force"], stats["conversions"],
		stats["kills_inside"], stats["kills_outside"], stats["allies_lost"],
		str(stats["damage_taken"]), stats["luz"], stats["seed"]]


static func format_time(seconds: float) -> String:
	var total: int = int(seconds)
	return "%d:%02d" % [int(total / 60.0), total % 60]


func _on_enemy_killed(_unit_type: StringName, _position: Vector3, inside_aura: bool) -> void:
	if inside_aura:
		kills_inside += 1
	else:
		kills_outside += 1


func _on_unit_converted(_unit_type: StringName, _position: Vector3, _source: StringName) -> void:
	conversions += 1


func _on_ally_died(_unit_type: StringName, _position: Vector3) -> void:
	allies_lost += 1


func _on_guardian_damaged(amount: float, _hp_left: float) -> void:
	damage_taken += amount
