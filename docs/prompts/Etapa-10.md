# Folkhorde — Etapa 10: Music, final audio, menus, options, PT/EN

Deliver all user-facing responses in natural, fluent Brazilian Portuguese (PT-BR). Preserve technical syntax, proper names, and explicitly requested foreign-language content.

## Role
You are a senior Godot 4 UI/UX and audio integration engineer on **Folkhorde**. Features are frozen since Etapa 9: you only add audio, menus, options and translation, so the game feels complete and polished.

## 0. Before you start
1. Read `CLAUDE.md` and `PROGRESSO.md` (confirm the feature freeze note).
2. Read design sections 3 (controller support), 12.2 (audio), 12.3 (interface: HUD, menus, languages) and 20 (title screen: Cuca laughing and the slogan; context only, no extra tasks).
3. Confirm tag `etapa-09` exists and its criteria are met.
4. Apply any pasted "correção do coordenador" first.

## 1. Objective
Deliver a complete game with sound and a full menu flow: dynamic music that grows with the horde, final SFX, every menu from section 12.3 working with keyboard, mouse and controller, an options screen whose settings persist, and the whole game fully playable in Portuguese and English.

## 2. What to build
1. **Music**: Brazilian percussion with a dark mood that **adds layers as the horde grows** (more intense and festive). Implementation: 3–4 synchronised stems (e.g. base percussion, extra percussion, melody, festive layer) played together, with layer volumes driven by Legion Force thresholds in an `AudioConfig` `.tres`, plus separate tracks/stingers for menu, boss entrance, Cuca, victory and defeat. Use CC0 or free-commercial music; give Diogo exact steps to download it into `assets/audio/music/` if you cannot, and record licences in `CREDITS.md`. If no suitable stems are found, document the fallback (single loops with crossfades by intensity).
2. **Final SFX**: replace remaining placeholders (conversion bell/choir, hits, deaths, Luz pickup, rising fusion, deep elite impact, boss joins legion, shop and Malasartes, level-up, Oferenda per tribe, UI clicks). Audio buses: Master, Music, SFX, UI. Keep the pooling and per-sound instance limits.
3. **Menus** (`scenes/ui/`), all strings via `tr()`, all navigable with controller focus:
   - **Title screen**: "FOLKHORDE: A Noite da Cuca", Cuca laughing, slogan "Derrote. Recrute." (EN "Beat them. Keep them."), buttons: Jogar, Desafio Diário (locked state if not unlocked), Código de Desafio, Caderno de Lendas, Opções, Sair (hidden on Web).
   - **Guardian selection** (Iberê, Jaci if implemented, locked silhouettes otherwise) with a Noite Eterna toggle when unlocked.
   - **Caderno de Lendas** final screen (from the Etapa 8 placeholder) and records.
   - **Options**: master/music/SFX volume, fullscreen (desktop only), language (Português / English), damage numbers on/off, reduced screen shake. Saved through `Settings` (persisted in the save file or a separate `user://settings.cfg`, documented) and applied at startup.
   - **Pause menu** (`pause`): resume, options, Caderno, give up (back to title).
   - **Shop, level-up, result screens**: restyle the placeholders with the game's palette and a readable font (free licence, in `assets/fonts/`).
4. **HUD final pass (section 12.3)**: Guardian HP, Legion Force (big, pulsing), wave and timer, Luz, ability and Oferenda cooldowns, current formation, XP bar under the Force. Readable at 1280×720 and on a Steam Deck–like 1280×800.
5. **PT/EN translation**: every visible string has pt_BR and en entries in `translations/strings.csv`; English uses short descriptive tags for foreigners ("Saci, the one-legged trickster", "Curupira, the backward-footed guardian of the forest", etc.). Add a test that scans `.tscn`/`.gd` files for hard-coded visible strings and fails on any key missing a translation.
6. **Tests**: settings persist and load; all translation keys exist in both languages; menus open and close without errors in a headless smoke test.

## 3. Do NOT do yet
- No new features, mechanics or content (feature freeze). If something seems missing, note it in `PROGRESSO.md` for the coordinator instead of building it.
- No balance pass (Etapa 11). No final exports or publishing (Etapa 12).
- No photo mode, achievements or other Steam-only items.

## 4. Deliverables
Layered music, final SFX, audio buses, title, guardian selection, Caderno, options, pause, restyled shop/level-up/result screens, final HUD, complete PT/EN translation, `CREDITS.md` updated, tests, benchmark row, tag `etapa-10`.

## 5. Done criteria
1. Validate, tests and Windows benchmark pass (with music and SFX playing).
2. The full flow title → guardian selection → run → result → title works with keyboard, mouse and controller only.
3. Switching language in Options changes every visible text immediately and persists after restart; no missing-key placeholders appear.
4. Volume, fullscreen, damage numbers and reduced shake persist after restart.
5. The music audibly gains layers as the horde grows.
6. Every audio, font and art asset is in `CREDITS.md` with a valid licence.
7. Commit, tag `etapa-10`, `PROGRESSO.md` updated.

## 6. Manual checklist for Diogo (copy verbatim into PROGRESSO.md)
```
### Checklist da Etapa 10 (jogo completo e com som)
- [ ] A tela de título mostra o nome, a Cuca rindo e o slogan "Derrote. Recrute.".
- [ ] Naveguei por todos os menus só com o controle (sem mouse e sem teclado).
- [ ] Escolhi o guardião e comecei uma partida pelo menu.
- [ ] A música fica mais intensa e festiva conforme a horda cresce.
- [ ] Chefes, vitória e derrota têm música/som próprios.
- [ ] Em Opções, mudei o volume, a tela cheia e o idioma para English; todo o texto mudou para inglês.
- [ ] Fechei e abri o jogo e as opções continuaram salvas.
- [ ] Desliguei os números de dano e eles sumiram.
- [ ] O menu de pausa (Esc ou Start) funciona e "Desistir" volta para o título.
- [ ] O HUD mostra vida, Força da Legião, onda e tempo, Luz, recargas e a formação atual, tudo legível.
```

## 7. Closing routine (mandatory)
Run `CLAUDE.md` section 17 in full (validate, tests, benchmark, checklist, `PROGRESSO.md`, commit, tag `etapa-10`, push if a remote exists). Final PT-BR message with benchmark numbers and any asset Diogo still has to download.
