# Folkhorde — Etapa 8: Content and meta — relics, evolutions, altars, events, Caderno de Lendas, save

Deliver all user-facing responses in natural, fluent Brazilian Portuguese (PT-BR). Preserve technical syntax, proper names, and explicitly requested foreign-language content.

## Role
You are a senior Godot 4 systems engineer on **Folkhorde**, adding content and permanent progression on top of the existing data-driven systems. New content should be mostly `.tres` data plus small reusable effect types.

## 0. Before you start
1. Read `CLAUDE.md` and `PROGRESSO.md` (especially the cut evaluation and any cuts Diogo approved).
2. Read design sections 4 (rare events, Altares da Mata), 5 (Jaci), 7 (tribe evolutions), 8.5 (weapon evolutions, Arco da Lua, tribal Dons), 9 (Pedro Malasartes), 10 (relics 7–12), 11 (Caderno de Lendas, records, save) and 13 (cut order).
3. Confirm tag `etapa-07` exists and its criteria are met.
4. Apply any pasted "correção do coordenador" first.

## 1. Objective
Add the remaining relics, weapon evolutions, Altares da Mata, rare events, Pedro Malasartes, the Caderno de Lendas with 12 challenges that unlock content, and the save file with records. If time remains, add Jaci, tribal Dons and tribe evolutions. Work in the priority order below so lower items can be cut cleanly.

## 2. What to build (priority order)
**Required**
1. **Relics 7–12** (`RelicSystem` effects): Fogueira dos Ancestrais (allies near the Guardian regenerate 1 HP/s), Cocar do Cacique (horde cap +15, within the hard cap), Fogo-Fátuo (allies explode in flames on death), Lua Cheia (every 30 s, for 5 s, allies 50% bigger and stronger), Pacto com a Noite (aura +2 m, allies −20% HP), Coração da Mata (at 100 Force, a free purification wave every 20 s). Rarities as in section 10.
2. **Weapon evolutions** (`EvolutionData`): weapon at level 5 + the right relic → a special golden card at the next level-up; emit `weapon_evolved`. Canto do Uirapuru (Maracá + Pena do Uirapuru: stunned enemies below 30% HP inside the radius convert), Rede da Iara (Boleadeira + Escama da Iara: roots all enemies in a big area and pulls them into the aura), Tambor do Lobisomem (Tambor de Guerra + Dente do Lobisomem: each beat howls, +50% damage and lifesteal to the whole horde), Trilha do Boitatá (Fogo de Tocha + Fogo-Fátuo: the trail becomes a fire serpent chasing enemies), Dardo da Coruja (Zarabatana + Olho da Coruja: darts ricochet between 3 enemies). Build Canto do Uirapuru and Tambor do Lobisomem first (they survive cut 9).
3. **Altares da Mata** (`AltarData`, normal nodes allowed): 1–2 per wave at random points (events RNG stream), off-screen markers at the screen edge. Altar de Luz (stand 3 s inside → aura radius ×2 for 10 s), Altar do Desafio (summons an extra elite now; if defeated, a free relic in the next shop), Baú do Malasartes (costs Luz with rising price, random reward, sometimes a joke "Era só uma pedra. Valeu!"), Altar Corrompido (wave 8+: destroying it gives 20 Luz and triggers an extra enemy burst for 10 s). Count altars activated per run.
4. **Rare events**: Purification chain already exists; Elite Dourada (1% per elite: golden glow, on death converts **all** enemies on screen and gives 50 Luz, banner "ELITE DOURADA!"); Maldição da Cuca (wave 12+, 15% per wave: Cuca appears laughing in the sky and re-corrupts 25% of the horde, who can be reconverted).
5. **Pedro Malasartes** in the shop: name, simple portrait placeholder, mocking line on each purchase/reroll/empty wallet from a lines `.tres` (translation keys; e.g. "Valeu, otário!", "Essa relíquia era da minha avó... juro.", "Volte sempre, freguês sem dinheiro!").
6. **Caderno de Lendas** (`ChallengeData` ×12, exactly section 11's table): progress tracked from `EventBus` signals and `run_ended` stats; unlocks applied to the pools (relics, weapons, guardian, modes). Locked content appears as a silhouette with the challenge hint. Placeholder screen listing all 12 with progress bars, reachable from the title/placeholder menu. Challenge 9 unlocks the Daily Challenge and the Noite Eterna mode (+30% enemies, a difficulty multiplier); the Daily Challenge itself is Etapa 9, so store the unlock now.
7. **SaveSystem**: `user://save.json` with a `version` field, unlocked items, challenge progress, records (highest Legion Force, biggest purification wave, best wave, wins, Daily Challenge record per date). Atomic write (temp file then rename), tolerant load (missing or corrupt file → defaults and a warning in `PROGRESSO.md`, never a crash). Works on Web (IndexedDB-backed `user://`). Game data stays in `.tres`.
8. **Debug helpers**: a debug-only key or console command to reset or unlock everything in the save, so Diogo can test both states. Record it in `CLAUDE.md` section 13.

**If time remains (in this order; skip and record if not)**
9. **Jaci, a Caçadora** (`GuardianData`): Arco da Lua (exclusive starting weapon: arrow piercing up to 4 enemies, 10 dmg, 1/s; levels +arrows, +pierce), Chamado (12 s: the whole horde rushes ahead of her and deals area damage on arrival), passive allies +15% damage, unlocked by challenge 3. Requires a minimal guardian selection screen.
10. **Tribal Dons** (single level, appear only with 3+ Force of that tribe; section 8.5 list).
11. **Tribe evolutions** (27+ Force + specific relic → evolution offer in the next shop; unlocked by challenge 10): Saci-Pererê Supremo, Mula do Inferno, Morcegos da Lua de Sangue. Silhouettes with hints in the Caderno.

**Tests**: each challenge completes from synthetic stats/signals; save round trip and corrupt-file fallback; evolution card appears only at weapon level 5 with the relic; Elite Dourada chance uses the events RNG stream; altar spawn count per wave.

## 3. Do NOT do yet
- No Cuca cauldron polish/voice lines, Saci personality, full juice pass, Run Card, Daily Challenge, Challenge Code or replay (Etapa 9).
- No music, final menus, options screen or translation pass (Etapa 10).
- No Steam-only content (Benta, Boto, extra biomes, Sementes, Pactos, photo mode).

## 4. Deliverables
Relics 7–12, weapon evolutions, altars, rare events, Malasartes lines, Caderno with 12 challenges, save and records, debug save tools, optional items (or a clear note of what was skipped), tests, benchmark row, updated cut evaluation, tag `etapa-08`.

## 5. Done criteria
1. Validate, tests and Windows benchmark pass.
2. Completing a challenge unlocks its content, the unlock survives closing and reopening the game (desktop and Web), and locked items show as silhouettes with hints.
3. Records are saved and shown (placeholder screen is fine).
4. A corrupt or missing `save.json` never crashes the game.
5. The 12 relics, 5 weapon evolutions (or the 2 priority ones if cut 9 was approved), 4 altars and the rare events work in a normal run.
6. `PROGRESSO.md` states clearly which optional items were done or skipped.
7. Commit, tag `etapa-08`, `PROGRESSO.md` updated.

## 6. Manual checklist for Diogo (copy verbatim into PROGRESSO.md)
```
### Checklist da Etapa 8
- [ ] Aparecem 1 ou 2 altares por onda, com uma seta na borda da tela mostrando onde estão.
- [ ] Altar de Luz: fiquei 3 s dentro e o círculo dobrou de tamanho por um tempo.
- [ ] Altar do Desafio: chamou uma elite extra; venci e ganhei uma relíquia grátis na loja seguinte.
- [ ] Baú do Malasartes: paguei Luz e ganhei algo (ou uma piada).
- [ ] O Pedro Malasartes zoa comigo quando compro ou rerolo na loja.
- [ ] Peguei uma arma no nível 5 com a relíquia certa e apareceu uma carta dourada de evolução.
- [ ] O Caderno de Lendas mostra os 12 desafios com progresso; o que está bloqueado aparece como silhueta com dica.
- [ ] Cumpri um desafio (ex.: chegar à onda 5), fechei o jogo, abri de novo e o desbloqueio continuou lá.
- [ ] Os recordes (maior Força, maior Purificação, melhor onda) aparecem e continuam depois de reabrir o jogo.
- [ ] Usei a tecla de debug para zerar o save e tudo voltou a ficar bloqueado.
- [ ] (Se feito) A Jaci aparece na seleção de guardião depois de derrotar o Lobisomem.
- [ ] (Se acontecer) Vi a Maldição da Cuca a partir da onda 12 ou uma Elite Dourada.
```

## 7. Closing routine (mandatory)
Run `CLAUDE.md` section 17 in full (validate, tests, benchmark, checklist, `PROGRESSO.md`, commit, tag `etapa-08`, push if a remote exists). Final PT-BR message listing what was done, what was skipped and why, and the benchmark numbers.
