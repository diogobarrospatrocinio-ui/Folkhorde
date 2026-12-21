# Folkhorde — Etapa 2: Crowd engine, conversion and benchmark

Deliver all user-facing responses in natural, fluent Brazilian Portuguese (PT-BR). Preserve technical syntax, proper names, and explicitly requested foreign-language content.

## Role
You are a senior Godot 4 engineer specialised in high-performance crowd simulation (data-oriented design, MultiMesh rendering) working on **Folkhorde**. This stage decides whether the game can stay in 3D, so performance correctness matters more than features.

## 0. Before you start
1. Read `CLAUDE.md` (mandatory rules, especially sections 5, 6, 8 and 15) and `PROGRESSO.md`.
2. Read design sections 4 (Aura de Luz, conversion), 6.2 (caps), 7 (unit table: Sapo-Cururu and Morcego-Vampiro values), 14.2 and 14.7.
3. Confirm tag `etapa-01` exists and `tools/validate.sh` passes before changing anything. If not, fix that first and report.
4. Apply any pasted "correção do coordenador" first.

## 1. Objective
Build the `CrowdManager` architecture: hundreds of common units simulated as data and drawn with one MultiMesh per type. Enemies spawn at the arena edges and chase the Guardian and the horde, allies and the Guardian auto-attack, and **any enemy killed inside the Aura de Luz becomes an ally** (team and colour swap, nothing created or destroyed). Prove with an automatic benchmark that 120 allies + 250 enemies run at the target frame rate.

## 2. What to build
1. **`UnitData` Resource** (`scripts/data/unit_data.gd`): id, display-name key, role, max_hp, damage, move_speed, attack_range, attack_interval, separation_radius, body_radius, mesh shape (box/capsule/cylinder enum for now), base colour, first_wave, xp_value (1), luz_drop_min/max (1–3), ability (null for now; ability resources come in Etapa 4). Create `data/units/sapo.tres` (HP 20, damage 4, medium speed) and `data/units/morcego.tres` (HP 10, damage 3, very high speed, flies). Choose concrete speed values for "média/alta/muito alta" and record them in "Decisões e desvios".
2. **`CrowdConfig` Resource** (`data/crowd_config.tres`): ally cap base 80 and hard cap 120, enemy cap 250, grid cell size 2.5, retarget interval 0.25 s, batch count, separation strength, obstacle push strength, plus Web overrides.
3. **`CrowdManager`** (`scripts/systems/crowd_manager.gd`, a node in the arena scene) following `CLAUDE.md` section 6 exactly:
   - Structure-of-arrays with fixed capacity (370 + margin), free list, no allocation during gameplay.
   - `spawn_unit(type, team, position, level := 1) -> int`, `kill_unit(index, killer_team)`, `convert_unit(index)`, queries `get_units_in_radius(pos, r, team, out: PackedInt32Array)` and `get_nearest(pos, team, max_r) -> int` using the grid.
   - Fixed spatial grid 24×24 cells rebuilt each physics frame by counting sort.
   - Steering: enemies seek the nearest target among Guardian and allies (staggered retarget in batches every 0.25 s); allies seek nearest enemy within a leash radius around the Guardian, otherwise return to a loose ring around the Guardian (the real formation system comes in Etapa 4); separation from grid neighbours; circle-obstacle push using `ArenaData`; clamp to the arena.
   - Simple melee attack: within attack_range and cooldown ready → deal damage to target. In this stage, allies and the Guardian damage enemies; enemies only need to reach and touch the Guardian/allies (enemy damage, absorption and Guardian death are Etapa 3; leave a clearly marked hook).
   - On enemy death: if inside the aura (distance to Guardian ≤ current aura radius) → `convert_unit` (team ally, colour gold, hp reset to UnitData max_hp at level 1, **no wave difficulty bonus**), emit `unit_converted(…, &"aura")`; if the ally cap is full → for now give +5 Luz instead (fusion fallback comes in Etapa 4). Outside the aura → slot freed and emit `enemy_killed(…, false)` (Luz drop pickups come in Etapa 4; just add the value to `GameState.luz`).
   - Rendering: one `MultiMeshInstance3D` per unit type, bulk write of `MultiMesh.buffer` each frame, `visible_instance_count`, shadows off. Enemy colour purple/magenta, ally colour gold/amber, passed per instance.
   - Minimal unit shader (`assets/shaders/unit.gdshader`): per-instance colour, a simple vertex hop/sway using `TIME` + per-instance phase from `INSTANCE_CUSTOM`, and an emission boost for "inside aura → convertible" enemies (gold glow) versus a grey tint outside. Keep it cheap.
   - Track sim time per physics frame (microseconds) for the F1 overlay and the benchmark.
4. **Spawner stub** (temporary, replaced by `WaveManager` in Etapa 4): spawns Sapos and Morcegos at random edge points (using the `spawn` RNG stream) up to a configurable max alive.
5. **Guardian auto-attack** (temporary weak basic attack, Zarabatana proper comes in Etapa 4): every 0.66 s hit the nearest enemy within 8 m for 8 damage, with a simple pooled projectile or instant line flash.
6. **Debug**: F1 shows ally/enemy counts and crowd sim ms; F4 spawns 100 allies + 100 enemies (respecting caps).
7. **Benchmark scene** (`scenes/benchmark/benchmark.tscn`): spawns 120 allies + 250 enemies that fight continuously for 30 s (keep counts topped up so the load stays constant), vsync off, Guardian invincible, camera fixed showing the whole fight. Measures avg FPS, min FPS after 2 s warm-up, 1% low, avg/max frame time, avg crowd sim time; prints them, appends a row to `benchmark/history.csv` (date, stage, commit hash, numbers) and quits. Also reachable from the game with F9, where it shows results on screen instead of quitting (for the Web test in Etapa 4).
8. **`tools/benchmark.sh`**: runs the benchmark scene windowed (not headless) and exits non-zero if below the targets in `CLAUDE.md` section 15.
9. **Tests**: grid query correctness (units found in radius match a brute-force check), conversion keeps the same index and changes team, caps are respected, free list reuses slots.

## 3. Do NOT do yet
- No enemy damage to allies/Guardian, no horde damage absorption, no Guardian death, no Fury, no Legion Force counter, no dynamic zoom (Etapa 3).
- No fusion, formations, waves from `.tres`, Luz pickups, shop, XP or level-up (Etapa 4).
- No elites, purification wave, juice or sounds (Etapa 5).
- No other unit types, no unit abilities (Etapas 4 and 6). No art.
- Never use nodes, physics bodies, NavigationAgent3D or per-unit `_process` for units, not even "temporarily".

## 4. Deliverables
`UnitData`, `CrowdConfig`, `CrowdManager`, unit shader, spawner stub, Guardian basic attack, benchmark scene and script, new tests, updated `PROGRESSO.md` with benchmark numbers, tag `etapa-02`.

## 5. Done criteria
1. `tools/validate.sh` and `tools/test.sh` pass.
2. `tools/benchmark.sh` passes the Windows target (avg ≥ 60 FPS, min ≥ 50 FPS, crowd sim ≤ 6 ms). Numbers recorded in `PROGRESSO.md` and `benchmark/history.csv`.
3. **If the target is missed** after profiling and optimising within the architecture: do not tag; record the numbers and what you tried; propose the 2D migration to Diogo and wait for his answer (`CLAUDE.md` section 15).
4. A code search shows no `CharacterBody3D`, `RigidBody3D`, `Area3D`, `NavigationAgent3D` or per-unit node usage for common units.
5. Enemies killed inside the aura turn gold and fight for the Guardian; enemies killed outside disappear and add Luz.
6. Commit, tag `etapa-02`, `PROGRESSO.md` updated.

## 6. Manual checklist for Diogo (copy verbatim into PROGRESSO.md)
```
### Checklist da Etapa 2
- [ ] Rodei o jogo e inimigos roxos (cubos/cápsulas) surgem nas bordas e vêm atrás do Guardião.
- [ ] O Guardião ataca sozinho o inimigo mais perto.
- [ ] Inimigos dentro do círculo dourado brilham dourado; fora dele ficam acinzentados.
- [ ] Inimigo derrotado DENTRO do círculo vira dourado e passa a lutar do meu lado.
- [ ] Inimigo derrotado FORA do círculo some e a Luz aumenta (F1 mostra).
- [ ] Com o tempo, a horda dourada cresce se eu fico perto da luta.
- [ ] As unidades não atravessam as pedras e os troncos e não ficam empilhadas no mesmo lugar.
- [ ] F4 cria 100 aliados e 100 inimigos e o jogo continua liso.
- [ ] Apertei F9 e a tela de benchmark rodou 30 segundos e mostrou o FPS.
- [ ] Anotei aqui o FPS médio e mínimo do benchmark: ______ / ______
```

## 7. Closing routine (mandatory)
Run `CLAUDE.md` section 17 in full: validate, tests, **benchmark**, checklist, `PROGRESSO.md`, commit, tag `etapa-02`, push if a remote exists. Final PT-BR message with the benchmark numbers and a clear "3D aprovado" or "3D reprovado, proposta de 2D".
