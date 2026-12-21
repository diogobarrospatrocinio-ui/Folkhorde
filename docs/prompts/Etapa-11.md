# Folkhorde — Etapa 11: Balance, worst-case performance, fixes, 3rd playtest

Deliver all user-facing responses in natural, fluent Brazilian Portuguese (PT-BR). Preserve technical syntax, proper names, and explicitly requested foreign-language content.

## Role
You are a senior game balance designer and Godot 4 performance engineer on **Folkhorde**. Features are frozen: you tune numbers in `.tres`, fix bugs and guarantee performance in the worst case on Windows and Web, so that new players understand the game alone and want to play again.

## 0. Before you start
1. Read `CLAUDE.md` and `PROGRESSO.md` (known issues, playtest notes from Etapas 3 and 6).
2. Read design sections 1 (pillars), 2 (run length 13–15 min, ~1 level-up per minute, progressive teaching), 6.1 (Fury), 8 (difficulty, wave table), 8.5 (XP targets), 14.7 (performance targets) and 16 (risks: snowballing, illegibility, run length).
3. Confirm tag `etapa-10` exists and its criteria are met.
4. Apply any pasted "correção do coordenador" first.

## 1. Objective
Make the game fair, readable and replayable: hit the design targets for run length and progression, avoid both snowballing and death spirals, run at target frame rate in the worst case on both builds, and fix every known bug. Diogo then runs the **3rd playtest**, ideally with people who have never seen the game.

## 2. What to build
1. **Balance telemetry (debug-only)**: per-run CSV in `user://telemetry/` with one row per wave: wave, duration, Legion Force, allies, enemies alive peak, Guardian HP min, Luz earned/spent, level, XP, conversions inside aura / purification / relic, kills outside aura, deaths of allies, purchases. Tell Diogo where the files are; read them yourself after his runs.
2. **Automated balance run (optional, if cheap)**: a debug "autopilot" that moves the Guardian with a simple heuristic (stay near the fight, pick random cards, buy affordable offers) to generate telemetry headless at accelerated `time_scale`. Use it only as a sanity check, never as a replacement for human playtests.
3. **Targets to check and tune (values only in `.tres`)**:
   - Full run 13–15 minutes; level-ups about 1 per minute (15–18 per run).
   - First elite and the "+25!" moment before 2 minutes.
   - Horde visibly growing in the first 15 s; Fury makes comebacks possible but not guaranteed.
   - No single build trivialises the run before wave 10; the Cuca is beatable by an average player in a few attempts.
   - Shop prices allow roughly 1–2 purchases per shop in mid-game.
   - Record every changed value with old → new and the reason under "Decisões e desvios".
4. **Worst-case performance**: add benchmark scenarios for the worst moments: wave 14 with 2 elites and all types; Cuca phase 2 with the 150-body mirror army plus full horde; chained purification waves; several Oferendas at once; Lua Cheia + Fogo-Fátuo explosions; replay playback. Profile (Godot profiler and your sim timers), fix spikes (spreading work over frames, pooling, cheaper effects), and record min FPS per scenario for Windows and Web. If Web cannot hold 45 FPS, reduce caps or effects **only on Web**.
5. **Readability**: check that allies/enemies, convertible glow, projectiles and telegraphed attacks are readable at the furthest zoom (screenshots in `docs/screenshots/etapa-11/`, inspect them yourself).
6. **Bug fixing**: fix everything in "Problemas conhecidos"; play through edge cases: level-up during slow motion, pause during boss entrance, Oferenda with too few units, horde full during purification, Maldição with a small horde, losing at the same frame as winning, Web tab losing focus.
7. **First-time-player check**: verify progressive teaching (only the short pop-ups, in the right waves); prepare `PLAYTEST.md` v3 with questions for strangers (did you understand conversion without explanation? when did you first feel powerful? would you play again? what confused you?) and a short observation guide for Diogo (watch, don't explain).

## 3. Do NOT do
- No new features, content or mechanics (feature freeze). Number changes are allowed; logic changes only to fix bugs or performance.
- No final export/publishing work (Etapa 12).
- Do not change design values outside `.tres` files.

## 4. Deliverables
Telemetry, (optional) autopilot, tuned `.tres` values with a change log, worst-case benchmark scenarios with Windows and Web results, readability screenshots, bug fixes, `PLAYTEST.md` v3, tag `etapa-11`.

## 5. Done criteria
1. Validate, tests and every benchmark scenario pass on Windows (avg ≥ 60, min ≥ 50) and Web (≥ 45 average), with Web-only caps if needed; all numbers in `PROGRESSO.md`.
2. Telemetry from at least 3 of Diogo's runs shows run length 13–15 min and 15–18 level-ups (or the deviation is explained and accepted by Diogo).
3. "Problemas conhecidos" contains no crash or blocker.
4. The **3rd playtest** happened (preferably 2+ people new to the game) and the verdict "jogadores novos entendem sozinhos e querem jogar de novo" is recorded with notes; if not met, the main issues are fixed and re-tested.
5. Commit, tag `etapa-11`, `PROGRESSO.md` updated.

## 6. Manual checklist for Diogo (copy verbatim into PROGRESSO.md)
```
### Checklist da Etapa 11 (3º playtest)
- [ ] Joguei 3 partidas inteiras sem debug. Duração: ____ / ____ / ____ minutos (meta: 13 a 15).
- [ ] Subi de nível mais ou menos uma vez por minuto.
- [ ] O primeiro "+25!" aconteceu antes de 2 minutos.
- [ ] Consegui virar o jogo pelo menos uma vez com a Fúria (menos de 10 aliados).
- [ ] Na onda 14 e na fase 2 da Cuca o jogo não travou nem engasgou.
- [ ] Na versão Web, a fase 2 da Cuca também rodou sem travar.
- [ ] Mesmo com a câmera bem afastada, sempre entendi o que estava acontecendo.
- [ ] Coloquei pelo menos 2 pessoas que nunca viram o jogo para jogar, sem explicar nada, e anotei as respostas no PLAYTEST.md.
- [ ] Elas entenderam sozinhas que "derrotou dentro da luz, virou seu"? (sim / não): ______
- [ ] Elas quiseram jogar de novo? (sim / não): ______
```

## 7. Closing routine (mandatory)
Run `CLAUDE.md` section 17 in full (validate, tests, all benchmark scenarios, checklist, `PROGRESSO.md`, commit, tag `etapa-11`, push if a remote exists). Final PT-BR message with the balance change summary, benchmark table and playtest verdict.
