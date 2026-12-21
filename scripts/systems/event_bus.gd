extends Node
## Global signals (CLAUDE.md section 11). Emit on events, never per unit per frame.
##
## Signals are emitted by other systems, so the "unused signal" warning is
## disabled for this file only.

@warning_ignore_start("unused_signal")

signal enemy_killed(unit_type: StringName, position: Vector3, inside_aura: bool)
## source: &"aura", &"elite", &"relic", ...
signal unit_converted(unit_type: StringName, position: Vector3, source: StringName)
signal purification_wave(position: Vector3, count: int)
signal units_merged(unit_type: StringName, new_level: int)
signal ally_died(unit_type: StringName, position: Vector3)
signal guardian_damaged(amount: float, hp_left: float)
signal level_up(new_level: int, choices: Array)
signal weapon_evolved(weapon_id: StringName, evolution_id: StringName)
signal wave_started(wave_number: int)
signal wave_ended(wave_number: int)
signal boss_defeated(boss_id: StringName)
signal run_ended(victory: bool, stats: Dictionary)

## Debug only (F2). WaveManager will listen to it from Etapa 4.
signal debug_skip_wave_requested()

@warning_ignore_restore("unused_signal")
