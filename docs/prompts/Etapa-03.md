# Folkhorde — Etapa 3: Real combat, the horde as your life, first playtest

Deliver all user-facing responses in natural, fluent Brazilian Portuguese (PT-BR). Preserve technical syntax, proper names, and explicitly requested foreign-language content.

## Role
You are a senior Godot 4 gameplay engineer and game-feel designer on **Folkhorde**. This stage must make the core loop fun with cubes alone, before any content or art is added.

## 0. Before you start
1. Read `CLAUDE.md` and `PROGRESSO.md`.
2. Read design sections 1 (pillars), 2 (quick start), 3 (camera), 4, 5 (Guardian: 30 HP, weak basic attack), 6.1 (absorption, Fury), 6.2 (Legion Force) and 8 (difficulty scaling).
3. Confirm tag `etapa-02` exists, the benchmark passed and the 3D decision was "approved". If Etapa 2 ended with a 2D migration, apply everything below to the 2D version.
4. Apply any pasted "correção do coordenador" first.

## 1. Objective
Turn the crowd demo into a real fight: allies and enemies damage each other, the horde physically protects the Guardian, the Guardian can die, the **Fúria do Último Guardião** gives a comeback chance, a large **Força da Legião** counter shows growth, and the camera pulls back as the army grows. The run starts with 5 allied Sapos. At the end, Diogo runs the **1st playtest**: it must already be fun with cubes. If it is not, tune it in this stage before moving on.

## 2. What to build
1. **Two-way combat in `CrowdManager`**: enemies attack the nearest ally or the Guardian; allies attack enemies; damage and attack intervals from `UnitData`. Ally deaths free the slot and emit `ally_died`.
2. **Difficulty scaling**: enemy HP and damage × `1.08^(wave-1)` (multiplicative, value in a `DifficultyConfig` `.tres`). Allies never inherit it; converted units reset to base stats. Until `WaveManager` exists (Etapa 4) the spawner stub advances a "wave" counter every 30 s so scaling can be felt.
3. **Damage absorption (section 6.1)**: a melee hit aimed at the Guardian is redirected to an ally within 3 m (the closest), shown with a small visual cue on that ally ("ele se joga na frente"). With no ally within 3 m, the Guardian takes the damage. Leave a hook for projectile blocking (projectiles arrive with Morcego/Boitatá behaviour later).
4. **Guardian HP**: 30 from `GuardianData`, `guardian_damaged` signal, simple HP bar, brief invulnerability flash after a hit (duration in `.tres`). At 0 HP → `run_ended(false, stats)` and a minimal placeholder "Derrota" screen with "Tentar de novo" (restart the run). F5 still blocks death.
5. **Fúria do Último Guardião**: while allies < 10 → Guardian +40% damage, +25% speed, aura +1 m, heals 1 HP per conversion, aura turns red. All numbers in `.tres`. Smooth on/off transition so it does not flicker around 9–10 allies (small hysteresis, documented).
6. **Força da Legião**: Level 1 = 1, Level 2 = 3, Level 3 = 9 (levels arrive in Etapa 4, compute it already from the level array). Big HUD number at the top centre that pulses (scale tween) when it grows. Keep per-type force totals too (needed for tribes in Etapa 6).
7. **Dynamic zoom**: camera distance interpolates from a near value to a far value as Legion Force grows (curve as a `Curve` resource in a `CameraConfig` `.tres`), smooth, never snapping. This pull-back is part of the "wow".
8. **Quick start**: each run begins with 5 allied Sapos around the Guardian. Tune the stub spawner so the horde visibly grows within the first 15 seconds.
9. **Minimal HUD** (placeholder style, all strings via `tr()`): Guardian HP, Legion Force (big), current stub wave and timer, Luz.
10. **Playtest support**: a `PLAYTEST.md` (PT-BR) with the questions Diogo should answer after playing 3 runs (fun? understood conversion? felt growth? too easy/hard? when did it get boring?). Also log per-run stats to the console at death: duration, max force, conversions, kills inside/outside aura.
11. **Tests**: Legion Force math, difficulty multiplier per wave, absorption picks an ally within 3 m and falls back to the Guardian, Fury thresholds with hysteresis.

## 3. Do NOT do yet
- No fusion/veterans, formations, real waves, Luz pickups, shop, XP or level-up (Etapa 4).
- No unit abilities, no Onça/Saci/Curupira/Mula (Etapas 4 and 6).
- No elites, purification wave, juice, sounds or bosses (Etapa 5).
- No art and no real menus. Placeholder UI only.

## 4. Deliverables
Two-way combat, absorption, Guardian HP and death, Fury, Legion Force HUD, dynamic zoom, 5 starting Sapos, placeholder defeat screen, `PLAYTEST.md`, new tests, benchmark row, tag `etapa-03`.

## 5. Done criteria
1. Validate, tests and benchmark pass (benchmark now with two-way combat).
2. Enemies damage allies; the Guardian only takes melee damage when no ally is within 3 m.
3. With fewer than 10 allies the aura turns red and the Fury bonuses apply (visible in F1 or the log).
4. The Legion Force number grows and pulses; the camera pulls back smoothly as it grows.
5. Guardian death ends the run and "Tentar de novo" restarts it with 5 Sapos.
6. Diogo has played at least 3 runs and answered `PLAYTEST.md`. If his verdict is "not fun", adjust the numbers (aura radius, spawn rate, HP, speeds) and repeat before tagging. Record changes under "Decisões e desvios".
7. Commit, tag `etapa-03`, `PROGRESSO.md` updated.

## 6. Manual checklist for Diogo (copy verbatim into PROGRESSO.md)
```
### Checklist da Etapa 3 (1º playtest)
- [ ] A partida começa com 5 Sapos dourados em volta do Guardião.
- [ ] Nos primeiros 15 segundos a horda já cresceu.
- [ ] Os inimigos machucam os meus aliados e alguns aliados morrem.
- [ ] Quando tem aliado perto, o Guardião quase não perde vida (os aliados "se jogam na frente").
- [ ] Quando fico sozinho, o Guardião perde vida rápido.
- [ ] Com menos de 10 aliados o círculo fica vermelho e o Guardião fica mais rápido e forte.
- [ ] O número grande da Força da Legião aumenta e pulsa quando cresce.
- [ ] A câmera se afasta devagar conforme a horda cresce.
- [ ] Os inimigos ficam mais fortes com o tempo.
- [ ] Quando o Guardião morre aparece a tela de Derrota e "Tentar de novo" funciona.
- [ ] Joguei 3 partidas e respondi as perguntas do PLAYTEST.md.
- [ ] Veredito: com cubos, já é divertido? (sim / não / mais ou menos): ______
```

## 7. Closing routine (mandatory)
Run `CLAUDE.md` section 17 in full (validate, tests, benchmark, checklist, `PROGRESSO.md`, commit, tag `etapa-03`, push if a remote exists). Final PT-BR message with benchmark numbers and the playtest outcome.
