# Folkhorde — Etapa 9: Full Cuca, personality, full juice, sharing features — FEATURE FREEZE

Deliver all user-facing responses in natural, fluent Brazilian Portuguese (PT-BR). Preserve technical syntax, proper names, and explicitly requested foreign-language content.

## Role
You are a senior Godot 4 gameplay engineer and game-feel specialist on **Folkhorde**. You finish the final boss, the character touches and the features that make the game shareable. After this stage, **no new features** enter the game.

## 0. Before you start
1. Read `CLAUDE.md` and `PROGRESSO.md` (cut evaluation and approved cuts).
2. Read design sections 2 (end of run, best-moment replay), 7 (personality), 8 (Cuca fight), 12.4 (Run Card, Daily Challenge, Challenge Code, replay) and 12.5 (juice).
3. Confirm tag `etapa-08` exists and its criteria are met.
4. Apply any pasted "correção do coordenador" first.

## 1. Objective
Complete the Cuca fight, add the cheap personality details, finish the juice pass, and ship the four sharing features: Card da Partida, Desafio Diário, Código de Desafio and the best-moment replay. Then freeze features: from Etapa 10 on, only audio, menus, translation, balance and fixes.

## 2. What to build
1. **Full Cuca fight** (wave 15): polish phase 1 (telegraphed area spells, 3 cauldrons with HP bars and a visible re-corruption pulse), phase 2 at 50% HP (mirror army `min(60% Force, 150 bodies)` with a dramatic summon), and the key decision: destroying cauldrons purifies the mirror army en masse with the full purification effect. Cuca voice-line balloons (translation keys, `.tres` list) reacting to events: horde growth thresholds ("Devolve minhas criaturas!", "Isso não vai ficar assim!"), boss recruited ("Até o meu Lobisomem?!"), phase change, defeat. Victory: the sun rises, light sweeps the screen and every unit turns gold, then the result screen.
2. **Personality**: an allied Saci occasionally steals an enemy's cap, laughs and vanishes in a small vortex (cosmetic RNG, cooldown, never affects gameplay). Cuca balloons also appear outside wave 15 as the horde grows (rare, cooldown).
3. **Full juice pass (section 12.5)**: review every action (hit, kill, conversion, fusion, level-up, shop purchase, Oferenda, boss entrance and recruitment, altar activation, victory, defeat) and make sure each has sound, particle and impact; hit-stop on strong hits; camera shake tuned so it never hides the action; Legion Force counter bounce; level-up light burst; fusion pop. Add an options flag for reduced screen shake (UI arrives in Etapa 10).
4. **Run stats for sharing**: during the run, track max Legion Force, biggest purification wave, MVP unit type (most kills or damage), guardian, seed, waves reached, conversions, time.
5. **Best-moment replay**: record a compact ring buffer of crowd snapshots (positions quantised, type, team, level; ~10 Hz) and keep the window of a few seconds around the biggest conversion peak of the run. On the result screen, play it back in slow motion by interpolating snapshots into the MultiMeshes in a small preview viewport. Memory budget documented (target < 20 MB).
6. **Card da Partida**: generated image with max Force, biggest purification ("+73!"), MVP unit, guardian, seed and Challenge Code, in **16:9 and 9:16**, rendered with a `SubViewport` and saved as PNG: on desktop to `user://cards/` (and show the folder path, with an "Abrir pasta" button using `OS.shell_open`); on Web, download it via `JavaScriptBridge.download_buffer`. Uses the game's palette and the slogan "Derrote. Recrute." / "Beat them. Keep them.".
7. **Challenge Code**: a short readable code like `SACI-4821` that encodes the run seed (and guardian) and decodes back exactly; entering it in the title/placeholder menu starts the same run. Document the encoding; it must be reversible and reject invalid codes gracefully.
8. **Daily Challenge**: seed derived from the local date (same for everyone on the same day), unlocked by challenge 9 (respect the save), local record per date stored in the save, shown on the menu and the result screen.
9. **Noite Eterna mode** (unlocked by challenge 9): enemies +30%, selectable before a run (placeholder toggle is fine).
10. **Tests**: Challenge Code round trip for many seeds and invalid input; daily seed is stable for a date and differs between dates; replay buffer stays within budget and keeps the peak window; same seed → same first 3 waves of spawns and the same first shop and card offers.

## 3. Do NOT do yet (and never after this stage)
- No new mechanics, units, weapons, relics or modes beyond this list. After this stage, the feature set is **frozen**.
- No music, final menus, options screen or translation pass (Etapa 10).
- No balance pass beyond what is needed for the Cuca fight to be beatable (Etapa 11).
- No Steam-only features (photo mode, online leaderboard, achievements).

## 4. Deliverables
Complete Cuca fight with voice lines, Saci personality, juice pass, run stats, replay, Run Card PNG (16:9 and 9:16, desktop and Web), Challenge Code, Daily Challenge, Noite Eterna, tests, benchmark rows (include the replay playback and the Cuca phase 2), "FEATURE FREEZE" note in `PROGRESSO.md`, tag `etapa-09`.

## 5. Done criteria
1. Validate, tests and Windows benchmark pass, including a Cuca phase 2 scenario with the 150-body mirror army.
2. The Cuca fight can be won by destroying cauldrons and purifying the mirror army; victory shows the sunrise.
3. The result screen plays the best-moment replay in slow motion and offers the Run Card in both formats; the PNG is saved on desktop and downloaded on Web.
4. Typing the code shown on a Run Card starts a run with the same seed (same first waves and offers).
5. The Daily Challenge uses the same seed all day and stores its record.
6. `PROGRESSO.md` contains "Funcionalidades congeladas a partir da Etapa 9" and the list of everything shipped and everything cut.
7. Commit, tag `etapa-09`.

## 6. Manual checklist for Diogo (copy verbatim into PROGRESSO.md)
```
### Checklist da Etapa 9 (funcionalidades congeladas)
- [ ] Na luta contra a Cuca, os caldeirões roubam meus aliados e eu consigo destruí-los.
- [ ] Na fase 2 apareceu o exército espelho; destruir os caldeirões purificou o exército dela de uma vez.
- [ ] A Cuca fala em balões ("Devolve minhas criaturas!" etc.).
- [ ] Ao vencer, o sol nasce e tudo fica dourado.
- [ ] Vi um Saci aliado roubar o gorro de um inimigo e sumir num redemoinho.
- [ ] Na tela de resultado passa o replay do melhor momento em câmera lenta.
- [ ] Salvei o Card da Partida nos formatos 16:9 e 9:16 e abri a imagem.
- [ ] O Card mostra um código (tipo SACI-4821). Digitei esse código no menu e a partida começou igual (mesmas primeiras ondas).
- [ ] Mandei o código para o meu amigo jogar a mesma partida.
- [ ] O Desafio Diário aparece (depois de vencer uma vez) e guarda o meu recorde do dia.
- [ ] Tudo tem som, partícula e impacto: golpes, mortes, conversões, fusões, loja, subir de nível.
```

## 7. Closing routine (mandatory)
Run `CLAUDE.md` section 17 in full (validate, tests, benchmark, checklist, `PROGRESSO.md`, commit, tag `etapa-09`, push if a remote exists). Final PT-BR message confirming the feature freeze, benchmark numbers and the final shipped/cut list.
