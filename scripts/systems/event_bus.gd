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
## Etapa 6: the Cuca reached a new phase; [param mirror_bodies] of her mirror army come.
signal boss_phase_changed(boss_id: StringName, phase: int, mirror_bodies: int)
## Parte 3B: a long final fight: the threads of the boss snap by themselves.
signal boss_threads_snap(boss_id: StringName)
signal run_ended(victory: bool, stats: Dictionary)
## Etapa 5: an enemy elite fell (it converts; ConversionSystem starts its Onda de Purificação).
signal elite_defeated(unit_type: StringName, position: Vector3)
## Etapa 5: a strong hit landed (Onça dash, hits on elites, boss hits): hit-stop and shake.
signal strong_hit(position: Vector3, strength: float)
## Etapa 5: the Guardian picked up Luz from the ground.
signal luz_collected(amount: int, position: Vector3)
## Etapa 5: a boss entered the arena (after its cinematic entrance).
signal boss_entered(boss_id: StringName)
## Etapa 5: a defeated boss joined the legion (after boss_defeated).
signal boss_recruited(boss_id: StringName)
## Etapa 5: the boss wave timed out; the boss fled without being recruited.
signal boss_fled(boss_id: StringName)

## Etapa 6: two ally vortices opened close together (Sacis with 27+ of Force).
signal vortices_merged(position: Vector3)

## Grande Atualização: a Badalada rang (ChimeData.id).
signal chime_rang(chime_id: StringName)
## Etapa 6: the Guardian used the Truque (TrickData.id).
signal guardian_ability_used(ability_id: StringName)
## Grande Atualização: a Truque ended; how many different enemies it hit.
signal trick_landed(trick_id: StringName, hits: int)
## Etapa 6: an ally became an enemy again (Cuca's cauldrons).
signal ally_corrupted(unit_type: StringName, position: Vector3)

## Etapa 9: a cauldron of the Cuca was destroyed ([param left] are still lit).
signal cauldron_broken(position: Vector3, phase: int, left: int)

## Etapa 8: an Altar da Mata was used.
signal altar_activated(altar_id: StringName, position: Vector3)
## Etapa 8: an Elite Dourada walked into the arena.
signal golden_elite_appeared(unit_type: StringName, position: Vector3)
## Etapa 8: the Maldição da Cuca falls on [param count] allies.
signal horde_cursed(count: int)

## Etapa 8: a challenge of the Caderno de Lendas was completed.
signal challenge_completed(challenge_id: StringName)

## Etapa Personagens: the baby sock left a marked attack at the last instant and it exploded.
signal dodge_blast(position: Vector3, hits: int)

## Grande Atualização, Parte 2: an elite or a boss left a Linha Dourada ([param total] in hand).
signal golden_thread_found(total: int, position: Vector3)
## A Remendado was sewn, or sewn again to a higher level.
signal patchwork_sewn(patchwork_id: StringName, level: int)
## A Remendado came apart; its small toys are back in the crew.
signal patchwork_fell(patchwork_id: StringName, position: Vector3)
## The holey sock sewed a piece of toy onto a weapon.
signal weapon_part_sewn(weapon_id: StringName, unit_type: StringName)

## Debug only (F2). WaveManager will listen to it from Etapa 4.
signal debug_skip_wave_requested()

@warning_ignore_restore("unused_signal")
