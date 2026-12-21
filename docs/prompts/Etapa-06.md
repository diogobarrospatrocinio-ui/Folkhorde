# Folkhorde — Etapa 6: MILESTONE — complete game from wave 1 to 15 (still ugly)

Deliver all user-facing responses in natural, fluent Brazilian Portuguese (PT-BR). Preserve technical syntax, proper names, and explicitly requested foreign-language content.

## Role
You are a senior Godot 4 systems and gameplay engineer on **Folkhorde**. This is the biggest stage: you complete every core system so a run can be played start to finish, still with simple shapes. Favour reusable, data-driven systems over one-off code, because the Steam version will multiply this content.

## 0. Before you start
1. Read `CLAUDE.md` and `PROGRESSO.md` (including the cut evaluation).
2. Read design sections 2 (progressive teaching), 6.4 (Oferenda), 7 (Curupira, Mula, tribe bonuses), 8 (Boitatá, Cuca, wave table 10–15), 8.5 (remaining weapons and Dons), 9 (Totens, Treinar), 10 (relic effect system).
3. Confirm tag `etapa-05` exists and its criteria are met.
4. Apply any pasted "correção do coordenador" first. Because this stage is large, if the cut evaluation already recommended cuts and Diogo approved them, respect them.

## 1. Objective
Reach the milestone: a complete run from wave 1 to 15 with all 6 units, tribe bonuses, Oferenda, the relic effect system with 6 relics, Totens and Treinar, all 6 weapons and 8 Dons, the Boitatá, a simple two-phase Cuca, and victory/defeat screens. Then Diogo runs the **2nd playtest**.

## 2. What to build
Work in this order, committing after each block so progress is never lost:

1. **Remaining units** (data + reusable abilities): Curupira (HP 35, dmg 6, medium; backward footprints: enemies stepping on them are confused for 2 s and walk backwards; appears wave 8) and Mula sem Cabeça (HP 80, dmg 12, medium; fiery charge through enemies in a straight line leaving a fire trail; appears wave 11). Fire trails and footprints are pooled ground effects queried through the grid, not nodes per segment.
2. **Tribe bonuses** (by per-type Legion Force, thresholds 3/9/27, from section 7's table) as `TribeBonusData` resources built on the stat-modifier/trigger layer: Sapos (+20% HP / acid explosion on death / half come back as tadpoles), Morcegos (+20% speed / double lifesteal / automatic flock sweep every 10 s), Onças (+15% dmg / dash every 2.5 s / dash stuns 1 s), Sacis (bigger vortex / vortex damages / nearby vortices merge into a tornado), Curupiras (confusion 3 s / confused take +30% dmg / footprints become root traps), Mulas (bigger fire trail / slow immunity / gallop together every 12 s). HUD shows tribe text **only when the player is close to a threshold** (section 2).
3. **Oferenda (section 6.4)**: `offering` input; sacrifices 10 Force of the most numerous type (removing highest-count units first, document the rule) for that tribe's big effect, cooldown 25 s, HUD cooldown. Effects: Sapos acid rain, Morcegos sweeping flock, Onças stampede line, Sacis 4 s tornado, Curupiras roots all enemies 3 s, Mulas fire stampede across the arena. Unlocks at wave 6 with a short pop-up. Count uses per run in stats.
4. **Relic effect system (`RelicSystem`)**: reusable effect types (stat modifier, on-kill, on-ally-death, on-convert, every-X-seconds, conditional "while force ≥ N"), all driven by `EventBus` signals, never per-unit per-frame callbacks. Port the 4 existing relics and add Pena do Uirapuru (ability cooldowns −20%) and Gorro do Saci (1 in 5 enemies killed outside the aura also converts, `source &"relic"`): 6 relics total.
5. **Shop offers**: Totens (`TotemData`: one per tribe, e.g. Totem da Onça doubles Onça spawn weight in following waves and they arrive with the "convertible" gold glow; stackable rules documented) and Treinar (+1 tribe level = +3 Force toward thresholds; only from the 3rd shop). First shop: only relics and Totens. Rarities more frequent in late waves (weights per wave in `.tres`).
6. **Remaining weapons**: Fogo de Tocha (fire trail where the Guardian walks, 5 dmg/s for 3 s), Maracá (every 5 s, 4 m sonic wave: stun 0.5 s, +20% ally attack speed for 3 s), Boleadeira (every 4 s, roots 3 enemies for 2 s, prefers enemies inside the aura), Tambor de Guerra (every 6 s, allies within 6 m get +25% damage for 3 s). Levels 2–5 as in section 8.5.
7. **Remaining Dons**: Passo Ligeiro (+8% ally speed), Elo da Tribo (+1 Force per tribe for thresholds), Bênção da Fusão (+8% chance a convert enters at level 2), Vigor do Guardião (+6 max HP, −5% ability cooldown). Late waves raise the chance of tribal Dons (hook only; tribal Dons are Etapa 8).
8. **Guardian ability**: Iberê's Grito da Mata (`ability`, cooldown 15 s: allies +50% speed and damage for 5 s) and passive aura +1 m, from `GuardianData`. HUD cooldown.
9. **Boitatá** (wave 10, boss flow from Etapa 5): fire serpent made of a chain of segments that encircles the player, fire spit in a line aimed at the Guardian (projectiles blockable by allies), dive underground and resurface. As legendary ally: orbits the horde and burns enemies that come close.
10. **Cuca, simple version** (wave 15): phase 1 area spells and 3 cauldrons that re-corrupt nearby allies (turn them back to enemies via `CrowdManager`); phase 2 at 50% HP summons a mirror army of `min(60% of Legion Force, 150 bodies)` built from your current composition. Destroying cauldrons purifies the mirror army en masse (simple version now; full fight, voice lines and polish in Etapa 9). Victory: placeholder "sunrise" (light turns warm, everything gold).
11. **Victory and defeat screens** (placeholder style): result, wave reached, max Legion Force, biggest purification, kills, conversions, time, "Jogar de novo". Emit `run_ended(victory, stats)` with all stats (they feed the Caderno, records and Run Card later).
12. **Progressive teaching** (section 2): no text tutorial; short pop-ups only for first fusion, formations (wave 4), Oferenda (wave 6); grey outline outside aura vs gold glow inside already exist.
13. **Tests**: tribe thresholds incl. Elo da Tribo and Treinar, Oferenda picks the most numerous type and costs 10 Force, relic triggers fire on the right signals, Totem changes spawn weights, mirror army size formula and cap, cauldron re-corruption keeps indices.

## 3. Do NOT do yet
- No models, outline/palette shader, decorated arena or day-night light (Etapa 7). Keep cubes/capsules.
- No relics 7–12, weapon evolutions, altars, rare events, Malasartes lines, Caderno, save, Jaci, tribal Dons, tribe evolutions (Etapa 8).
- No Cuca cauldron polish/voice lines, Saci personality, full juice, Run Card, Daily Challenge, replay (Etapa 9). No music or real menus (Etapa 10).

## 4. Deliverables
All listed systems and content as `.tres`, Boitatá, simple Cuca, victory/defeat screens, tests, benchmark rows (Windows, plus a quick Web check), updated cut evaluation, tag `etapa-06`.

## 5. Done criteria
1. Validate, tests and Windows benchmark pass. Add a benchmark variant with Oferenda effects and the Cuca mirror army (150 bodies) and record it.
2. A complete run from wave 1 to wave 15 can end in victory (Cuca defeated) or defeat, without errors. Use F2/F5 for a fast pass, then one honest run without debug keys.
3. All 6 units, 6 weapons, 8 Dons, 6 relics, Totens and Treinar appear and work.
4. Every number introduced in this stage lives in a `.tres`.
5. Diogo ran the **2nd playtest** (3 runs, `PLAYTEST.md` questions updated for this stage) and recorded his verdict.
6. Commit, tag `etapa-06`, `PROGRESSO.md` updated with the cut evaluation.

## 6. Manual checklist for Diogo (copy verbatim into PROGRESSO.md)
```
### Checklist da Etapa 6 (MARCO: jogo completo, 2º playtest)
- [ ] Curupiras aparecem na onda 8 (inimigos que pisam nas pegadas andam para trás).
- [ ] Mulas sem Cabeça aparecem na onda 11 e atravessam inimigos deixando fogo.
- [ ] Com 3, 9 ou 27 de Força de uma tribo, o bônus aparece (o texto só surge quando estou perto do limiar).
- [ ] A Oferenda destrava na onda 6; Shift (ou X) sacrifica unidades e solta um efeito enorme; tem recarga de 25 s.
- [ ] Espaço (ou A) usa o Grito da Mata e a horda fica mais rápida e forte por uns segundos.
- [ ] A loja vende Totens e relíquias; "Treinar" aparece só a partir da 3ª loja.
- [ ] Comprei um Totem e aquela tribo passou a aparecer mais.
- [ ] Vi as armas novas: Fogo de Tocha, Maracá, Boleadeira e Tambor de Guerra.
- [ ] Na onda 10 lutei contra o Boitatá e ele virou aliado depois.
- [ ] Na onda 15 a Cuca tem caldeirões que roubam meus aliados e, na metade da vida, chama um exército espelho.
- [ ] Destruir os caldeirões purifica o exército espelho.
- [ ] Vencer mostra a tela de vitória com o amanhecer; perder mostra a tela de derrota com as estatísticas.
- [ ] Joguei uma partida inteira sem teclas de debug. Tempo da partida: ______ minutos.
- [ ] Respondi o PLAYTEST.md (2º playtest). Veredito: ______
```

## 7. Closing routine (mandatory)
Run `CLAUDE.md` section 17 in full (validate, tests, benchmark, checklist, `PROGRESSO.md`, commit, tag `etapa-06`, push if a remote exists). Final PT-BR message with benchmark numbers, run length and the playtest verdict.
