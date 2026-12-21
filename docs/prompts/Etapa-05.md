# Folkhorde — Etapa 5: Elites, Onda de Purificação, basic juice, Lobisomem

Deliver all user-facing responses in natural, fluent Brazilian Portuguese (PT-BR). Preserve technical syntax, proper names, and explicitly requested foreign-language content.

## Role
You are a senior Godot 4 gameplay engineer and game-feel ("juice") specialist on **Folkhorde**. This stage builds the signature moment of the game, the one that must appear in the first 5 seconds of any video, so polish of feel matters as much as correctness.

## 0. Before you start
1. Read `CLAUDE.md` and `PROGRESSO.md` (including the cut evaluation).
2. Read design sections 1 (differentiators), 4 (Elites and Onda de Purificação, purification chain), 8 (elites, Lobisomem, boss joins the legion), 12.2 (audio list), 12.5 (juice).
3. Confirm tag `etapa-04` exists and its criteria are met.
4. Apply any pasted "correção do coordenador" first.

## 1. Objective
Add elites and the **Onda de Purificação**: when an elite falls, dozens of enemies turn into allies at once, with slow motion, white flash, purple "draining" into gold, bell/choir sound, giant "+25!", screen shake and camera pull-back. The first elite arrives in wave 3 escorted by 25 Sapos, guaranteeing the "wow" before minute 2. Add basic juice across the game, placeholder sounds, and the first boss, the Lobisomem, with a cinematic entrance and a cinematic recruitment.

## 2. What to build
1. **Elites (common units with flags, not nodes)**: 3× size, 6× HP, purple aura (shader), own HP bar (one pooled bar per living elite, drawn above it). Data in `EliteConfig` `.tres`. Elites **always convert** wherever they die (`source &"elite"`). Wave flags: wave 3 (1 elite + 25 Sapos spawned tight around it), 7, 9, 12 (2 elites), 14 (2 elites), driven by `WaveData`.
2. **Onda de Purificação** (`ConversionSystem`): when an elite falls, every common enemy within 10 m converts (max 25, nearest first), emit `purification_wave(position, count)`. **Purification chain**: if the wave hits another elite, that elite also falls and triggers its own wave (no chain limit, but process chained waves over successive frames to avoid a frame spike). Each converted unit still respects the ally cap (fusion fallback from Etapa 4).
3. **Purification effect (mandatory, polished)**: 0.4 s slow motion (`Engine.time_scale`, restored safely even if the game pauses), full-screen white flash, a shader-driven purple→gold "drain" on the converted units (per-instance conversion timer in `INSTANCE_CUSTOM`), giant floating "+N!" at the spot, screen shake, temporary extra camera pull-back, bell/choir sound. Effect parameters in a `JuiceConfig` `.tres`.
4. **Basic juice everywhere (section 12.5)**: camera shake system (trauma-based, cosmetic RNG), short hit-stop on strong hits (elite and boss hits, Onça dash), pooled death particles for every death (cheap: `CPUParticles3D` pool or a MultiMesh particle pool; measure), pooled floating damage numbers (toggle in `Settings.show_damage_numbers`), Legion Force counter bounce, squash on conversion.
5. **Placeholder sounds** through `AudioManager`: conversion (bell/choir), hit, death, Luz pickup, fusion (rising), elite falling (deep impact), boss joins legion, shop. Use CC0 sounds (Kenney Audio or Freesound CC0) if Diogo can download them (give him exact steps and the target folder `assets/audio/sfx/`), otherwise generate simple placeholder tones. Pool `AudioStreamPlayer`s, limit simultaneous instances per sound and add small pitch variation so 50 conversions do not become noise. Create `CREDITS.md` listing every asset and its licence.
6. **`BossData` + Lobisomem** (normal node allowed, `scenes/bosses/`): wave 5 becomes a boss wave lasting until the boss dies (max 90 s; if time runs out, document the chosen behaviour, e.g. the boss flees and the wave ends without recruitment). Attacks: Howl (summons 10 Morcegos into the crowd), area leap with a telegraphed circle, Fury below 30% HP (faster). Placeholder look: big dark capsule with glowing eyes. All values in `data/bosses/lobisomem.tres`.
7. **Cinematic entrance**: brief letterbox, camera focuses the boss, name card "LOBISOMEM", growl sound, then gameplay resumes.
8. **Boss joins the legion (applies to every boss)**: on defeat, freeze frame, giant text "O LOBISOMEM SE JUNTA À LEGIÃO" (translation key with boss name), then he enters the horde as a legendary ally (a normal node following the formation) with a howl that lights the whole army. As ally: howls every 15 s giving allies +30% damage for 4 s. Emit `boss_defeated`. Make this flow reusable for Boitatá and Cuca.
9. **Tests**: purification picks at most 25 enemies within 10 m, nearest first; chain triggers on elites inside the radius; time scale always returns to 1.0; elite stat multipliers.

## 3. Do NOT do yet
- No Curupira/Mula, tribe bonuses, Oferenda, Totens, trigger relics, remaining weapons/Dons, Boitatá, Cuca, victory screen (Etapa 6).
- No rare events (Elite Dourada, Maldição da Cuca), altars, Malasartes, Caderno (Etapa 8). No full juice pass, Run Card or replay (Etapa 9).
- No models, outline shader or music (Etapas 7 and 10).

## 4. Deliverables
Elites, purification wave and chain, purification effect, basic juice systems, pooled placeholder SFX + `CREDITS.md`, Lobisomem boss with entrance and recruitment flow, tests, benchmark row, tag `etapa-05`.

## 5. Done criteria
1. Validate, tests and Windows benchmark pass. Also run the benchmark with forced purification waves every 2 s (add a benchmark option) and record min FPS during the effect.
2. In wave 3 the elite appears with 25 Sapos, and killing it inside or outside the aura converts ~25 enemies at once with the full effect.
3. After the effect, `Engine.time_scale` is 1.0 again (also when the effect overlaps with a level-up or pause).
4. Wave 5 is the Lobisomem fight with entrance, three attacks and Fury; defeating him shows the giant text and he fights as an ally.
5. Every conversion, hit, death and pickup has sound and particles.
6. Commit, tag `etapa-05`, `PROGRESSO.md` updated.

## 6. Manual checklist for Diogo (copy verbatim into PROGRESSO.md)
```
### Checklist da Etapa 5 (o momento "uau")
- [ ] Na onda 3 apareceu uma elite grande e roxa, com barra de vida, cercada de Sapos.
- [ ] Quando a elite caiu: câmera lenta, flash branco, os inimigos ficaram dourados, apareceu "+25!" (ou perto disso), a tela tremeu e a câmera se afastou.
- [ ] O som de sino/coral tocou na conversão em massa.
- [ ] Depois do efeito o jogo voltou à velocidade normal.
- [ ] Toda morte tem partícula e som; os números de dano aparecem (e dá para desligar).
- [ ] Na onda 5 o Lobisomem entrou com apresentação de cinema e o nome dele na tela.
- [ ] Ele uivou e chamou morcegos, deu um salto com área marcada no chão e ficou mais bravo com pouca vida.
- [ ] Ao derrotá-lo, apareceu "O LOBISOMEM SE JUNTA À LEGIÃO" e ele passou a lutar do meu lado, uivando para fortalecer a horda.
- [ ] Gravei a tela do momento "uau" para o vídeo de divulgação.
- [ ] Veredito: o momento "uau" impressiona? (sim / não / mais ou menos): ______
```

## 7. Closing routine (mandatory)
Run `CLAUDE.md` section 17 in full (validate, tests, benchmark, checklist, `PROGRESSO.md`, commit, tag `etapa-05`, push if a remote exists). Final PT-BR message with benchmark numbers (normal and during purification) and anything Diogo must download.
