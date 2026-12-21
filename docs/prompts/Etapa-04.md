# Folkhorde — Etapa 4: Waves, fusion, formations, Luz, shop, level-up, Web export

Deliver all user-facing responses in natural, fluent Brazilian Portuguese (PT-BR). Preserve technical syntax, proper names, and explicitly requested foreign-language content.

## Role
You are a senior Godot 4 systems engineer on **Folkhorde**, building data-driven game systems (waves, economy, progression within a run) that a non-programmer can balance entirely through `.tres` files in the Inspector.

## 0. Before you start
1. Read `CLAUDE.md` and `PROGRESSO.md` (including the Etapa 3 playtest notes; respect any tuning decided there).
2. Read design sections 2 (loop, wave durations, progressive teaching), 6.2 (fusion), 6.3 (formations), 7 (Sapo, Morcego, Onça, Saci and their abilities), 8 (wave table), 8.5 (XP, level-up rules, Zarabatana and Borduna, Dons), 9 (shop), 10 (relics 1, 2, 4, 5) and 14.7 (Web export).
3. Confirm tag `etapa-03` exists and the playtest verdict was positive (or tuning was done).
4. Apply any pasted "correção do coordenador" first.

## 1. Objective
Make a full run playable from wave 1 to wave 9: real waves from `.tres`, veterans through fusion, three formations, Luz drops and a basic shop between waves, four unit types with abilities, XP and a 1-of-3 level-up screen with 2 weapons and 4 Dons. Also prove the Web export runs. From this stage on, evaluate the cut order.

## 2. What to build
1. **`WaveData` + `WaveManager`**: one `WaveData` `.tres` per wave (1–15 created now with the section 8 table values: duration, max alive, unit mix and weights, flags for elite/boss/horde-burst, Cuca-curse eligibility). Durations: wave 1 = 20 s, +5 s per wave up to 60 s. Emits `wave_started`/`wave_ended`. Replace the Etapa 2 spawner stub. F2 skips to the next wave. Until Etapa 5/6 adds bosses, waves 5 and 10 run as normal waves (40 s) and wave 15 as a normal 60 s wave; mark them clearly in data and `PROGRESSO.md`. Waves 8–9 use only the 4 available types until Curupira exists (Etapa 6).
2. **Fusion (section 6.2)**: automatic: 3 allies of the same type and level → 1 veteran of the next level (max level 3), placed at the centroid, ~2.5× power (multipliers in `.tres`), 25% bigger per level, a visual level marker in the shader (brightness/stripe; real accessories in Etapa 7). Emits `units_merged`. When converting with the horde full: trigger a fusion of the most numerous type; if impossible, +5 Luz. Level-3 conversions with a full horde → Luz. One-time 2 s pop-up on the first fusion: "3 iguais = 1 veterano!".
3. **Formations (section 6.3)**: Escudo (ring, default), Investida (wedge ahead in movement direction), Caçada (spread and hunt within 12 m). `formation_prev`/`formation_next` cycle them. Implemented as formation-slot targets in `CrowdManager` steering (no nodes). Unlock at wave 4 with a short pop-up; HUD shows the current formation. Store "used Escudo this run" in stats (needed for a challenge later).
4. **Unit abilities as reusable data**: `AbilityData` Resource family (e.g. `LeapAbility`, `DashAbility`, `VortexPullAbility`, `LifestealOnHit`) with parameters in `.tres`. Units: Sapo (leap onto enemies within 4 m), Morcego (flies over obstacles, 1 HP lifesteal per hit; as enemy it shoots pooled projectiles that target the Guardian and can be blocked by allies in the way), Onça (HP 45, dmg 10, high speed, every 4 s dash with double damage, appears wave 4), Saci (HP 30, dmg 5, high speed, every 6 s vortex pulling enemies within 3 m for 1.5 s, appears wave 6). All state lives in crowd arrays.
5. **XP and level-up (section 8.5)**: XP common 1, elite 10, boss 50; XP to next level `10 + 6 × (level − 1)` (in `.tres`). XP bar under the Legion Force. On level-up: pause (`get_tree().paused`, UI in `PROCESS_MODE_ALWAYS`), light effect placeholder, 3 cards chosen with `choice_1..3`, mouse or controller. Draw rules: if a free slot or an upgradable weapon exists, at least 1 Weapon and at least 1 Dom among the 3; 1 free reroll per level-up; "Pular" gives 10 Luz. Slots: 4 weapons + 4 Dons, each level 1–5; the starting weapon uses one slot. Emit `level_up`.
6. **`WeaponData` + weapon runtime**: Zarabatana (Iberê's starting weapon, replacing the Etapa 2 placeholder attack: dart at nearest enemy, 8 dmg, 1.5/s, range 8 m; levels 2–5: +1 dart, +damage, +speed) and Borduna (spin around the Guardian, 12 dmg, radius 2.5 m, every 2 s; levels: +radius, +damage, knockback). Weapons are normal nodes or a `WeaponSystem`, but hits on common units go through `CrowdManager` queries. Per-level values in `.tres`.
7. **`BoonData` (Dons da Legião)**: Aura Ampla (+0.5 m/level), Fileiras Maiores (+8 horde cap/level, never above the hard cap), Sangue Valente (+8% ally damage/level), Couro Grosso (+10% ally HP/level). Implemented through a shared stat-modifier layer (`StatModifiers`) that relics will reuse.
8. **Luz economy**: enemies killed outside the aura drop 1–3 Luz pickups (pooled, rendered with a MultiMesh), magnet radius 2 m, auto-collected at wave end. Remove the Etapa 2 "direct add".
9. **Shop between waves (section 9)**: `ShopSystem` + placeholder UI. 4 random offers (shop RNG stream), reroll 3 Luz +2 per reroll in the same shop, lock an offer, prices +6% per wave, rarity colours (white/blue/purple/gold). Offer types are pluggable (`ShopOffer` interface) so Totens and Treinar slot in later. This stage sells only relics. **`RelicData` with a stat-modifier effect** and 4 relics: Dente do Lobisomem (+10% ally attack speed), Escama da Iara (aura +1 m), Casco do Jabuti (Guardian −20% damage taken, +10 HP), Olho da Coruja (magnet +60%). The trigger-based relic system comes in Etapa 6. Pedro Malasartes is just the word "Loja" for now.
10. **Web export test**: export the Web preset (thread support off), serve `builds/web/` locally (`python -m http.server` or Godot's remote debug server), open in Chrome, run the in-game benchmark (F9). Record the result. If below 45 FPS, add Web-only lower caps in `CrowdConfig` and re-test. Give Diogo the steps to open it himself.
11. **Cut evaluation**: add the "Avaliação de cortes" section to `PROGRESSO.md` with an honest estimate of remaining work vs remaining stages and which items of the section 13 cut list you would cut first if needed. Recommend only.
12. **Tests**: fusion (3→1, level cap, full-horde fallback), XP curve, card-draw rules (weapon + Dom guarantee, reroll, skip), shop price growth and reroll cost, wave durations from data, stat modifier stacking.

## 3. Do NOT do yet
- No elites, purification wave, juice, sounds or Lobisomem (Etapa 5).
- No Curupira or Mula, no tribe bonuses, no Oferenda, no Totens, no Treinar, no trigger relics, no other weapons or Dons, no Boitatá or Cuca (Etapa 6).
- No art, no menus beyond placeholders, no save file.

## 4. Deliverables
`WaveData` ×15 + `WaveManager`, fusion, formations, 4 units with ability resources, XP + level-up screen, 2 weapons, 4 Dons, Luz pickups, shop with 4 relics, Web build tested, cut evaluation, tests, benchmark rows (Windows and Web), tag `etapa-04`.

## 5. Done criteria
1. Validate, tests and Windows benchmark pass.
2. Web build runs in the browser and the in-game benchmark reaches ≥ 45 FPS (with Web caps if needed); numbers recorded.
3. A run is playable from wave 1 to wave 9 without errors, with a shop after each wave.
4. Three identical allies merge into a bigger veteran; Legion Force counts 1/3/9.
5. Level-up pauses the game and shows 3 cards obeying the draw rules; reroll and skip work; all inputs work on keyboard, mouse and controller.
6. Changing a value in any `.tres` (for example Sapo HP or wave 2 duration) changes the game without code edits.
7. Commit, tag `etapa-04`, `PROGRESSO.md` updated with the cut evaluation.

## 6. Manual checklist for Diogo (copy verbatim into PROGRESSO.md)
```
### Checklist da Etapa 4
- [ ] A onda 1 dura cerca de 20 s e cada onda seguinte dura um pouco mais.
- [ ] Depois de cada onda aparece a loja com 4 ofertas; consigo comprar, rerolar (o preço do reroll sobe) e travar uma oferta.
- [ ] Inimigos mortos fora do círculo deixam Luz no chão; ao passar perto, ela vem até mim.
- [ ] Na primeira fusão apareceu "3 iguais = 1 veterano!" e 3 unidades viraram 1 maior.
- [ ] Na onda 4 as formações destravaram; Q/E (ou LB/RB) troca entre Escudo, Investida e Caçada e dá para ver a diferença.
- [ ] Onças aparecem a partir da onda 4 e dão bote; Sacis aparecem na onda 6 e puxam inimigos.
- [ ] Morcegos inimigos atiram no Guardião e os aliados no caminho bloqueiam.
- [ ] Ao subir de nível o jogo pausa e aparecem 3 cartas; escolhi com 1/2/3, com o mouse e com o controle.
- [ ] O reroll grátis e o "Pular" (+10 de Luz) funcionam.
- [ ] Peguei a Borduna e vi o golpe giratório em volta do Guardião.
- [ ] Mudei a vida do Sapo no arquivo data/units/sapo.tres pelo Inspector e o jogo mudou sem mexer em código.
- [ ] Joguei da onda 1 até a 9 sem erro.
- [ ] Abri a versão Web no navegador seguindo os passos e o jogo rodou; FPS do benchmark Web (F9): ______
```

## 7. Closing routine (mandatory)
Run `CLAUDE.md` section 17 in full (validate, tests, benchmark Windows + record Web result, checklist, `PROGRESSO.md`, commit, tag `etapa-04`, push if a remote exists). Final PT-BR message with both benchmark results and the cut recommendation.
