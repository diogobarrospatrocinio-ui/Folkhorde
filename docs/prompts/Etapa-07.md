# Folkhorde — Etapa 7: Art pass — it looks like a real game

Deliver all user-facing responses in natural, fluent Brazilian Portuguese (PT-BR). Preserve technical syntax, proper names, and explicitly requested foreign-language content.

## Role
You are a senior Godot 4 technical artist (low-poly pipelines, shaders for the Compatibility renderer, MultiMesh-friendly assets) on **Folkhorde**. You give the game a distinct identity without breaking the crowd architecture or the frame budget.

## 0. Before you start
1. Read `CLAUDE.md` and `PROGRESSO.md`.
2. Read design sections 1 (pillar 4, readable chaos), 7 (unit identities), 12.1 (art direction) and 14.2 (rendering rules).
3. Confirm tag `etapa-06` exists and its criteria are met.
4. Apply any pasted "correção do coordenador" first.

## 1. Objective
Replace cubes and capsules with stylised low-poly models plus folklore accessories, add a project-wide outline and palette shader, finish the vertex animation shader, decorate the 60×60 m arena, and make the lighting move from purple night to orange dawn across the waves. Gameplay and rules must stay exactly the same.

## 2. What to build
1. **Asset sourcing**: CC0 packs only (Kenney, Quaternius). You probably cannot download them yourself: give Diogo exact steps (which packs, where to download, which `.zip` files, where to extract: `assets/models/_incoming/`). If he cannot, build every model from primitives (boxes, cylinders, spheres) merged into meshes in code or in a tool scene, saved as `.res`/`.tres` meshes. Record every asset and licence in `CREDITS.md`.
2. **Unit meshes (one mesh per unit type, MultiMesh-compatible)**: no skeletons, no `AnimationPlayer`. Merge body and accessories into a single mesh (one surface where possible) per type:
   - Sapo-Cururu: chunky toad. Morcego-Vampiro: bat with wide wings. Onça-Pintada: feline quadruped with spots in the texture or vertex colour.
   - Saci: humanoid with **red cap and only one leg**. Curupira: humanoid with **fire hair and backward feet**. Mula sem Cabeça: horse/mule body with **flames instead of a head**.
   - Readability by **colour and silhouette** first. Level 2/3 visuals: +25% size per level (already in transform) plus a shader-driven detail (leaf crown via a small extra instanced overlay MultiMesh per type, or an emissive band); document the choice and keep the "one MultiMesh per type" rule for bodies.
3. **Unit shader** (`assets/shaders/unit.gdshader`, Compatibility-safe): fixed palette (allies gold/amber, enemies purple/magenta with glowing eyes via emissive vertex colour or texture mask), conversion drain effect from Etapa 5, convertible glow, and full vertex animation: sway, hop, squash and stretch, wing flap for Morcego (vertex mask by height/axis), driven by `TIME`, per-instance phase and per-instance "speed" so moving units hop and idle units breathe.
4. **Outline**: a cheap outline that works in Compatibility (inverted-hull second pass with `cull_front` and vertex extrusion is the default). Apply to units, Guardian, bosses and key props. Measure the cost with the benchmark; if the outline on units breaks the target, keep it for the Guardian, bosses and elites only and record the decision.
5. **Guardian (Iberê)**: young man with glowing feather headdress and staff (normal node, may use simple tweened bob instead of skeletal animation). Bosses: Lobisomem, Boitatá (segmented fire serpent), Cuca (witch with cauldrons) with simple stylised models and emissive accents.
6. **Arena**: forest clearing 60×60 m, trees around the border (MultiMesh for trees and grass tufts), rocks and logs matching the existing obstacle circles in `ArenaData` (visuals must line up with collision circles), dark blue-green ground with subtle variation.
7. **Lighting night → dawn**: a `LightingConfig` `.tres` with a gradient over waves 1–15 (purple night → orange dawn) for the directional light colour/energy, ambient and fog colours; smooth transition at each `wave_started`. Shadows stay off for units; if a shadow is used for the Guardian/props, measure it and drop it if it costs the target.
8. **Readability check**: take reference screenshots (`get_viewport().get_texture().get_image().save_png`) at wave 1, wave 8 with ~100 allies and ~150 enemies, and wave 15 with the mirror army, save them under `docs/screenshots/etapa-07/`, and inspect them yourself (you can read images) to confirm allies and enemies are distinguishable at the furthest zoom.
9. **Tests**: keep all existing tests green; add a test that every `UnitData` references an existing mesh and material.

## 3. Do NOT do yet
- No gameplay changes, no new mechanics, no balance changes (except visual sizes that must keep matching gameplay radii).
- No relics 7–12, altars, rare events, Malasartes, Caderno, save, Jaci (Etapa 8). No Run Card, Daily Challenge, replay, full juice (Etapa 9). No music or menus (Etapa 10).
- No skeletal animation, no per-unit nodes, no real-time shadows on units, no heavy post-processing (no SSAO, SSR, glow chains that the Compatibility renderer or Web cannot afford).

## 4. Deliverables
Unit, Guardian and boss models, unit shader with palette and animation, outline, decorated arena, night→dawn lighting, reference screenshots, `CREDITS.md`, benchmark rows (Windows and Web), tag `etapa-07`.

## 5. Done criteria
1. Validate, tests and Windows benchmark pass **with the new art**; a Web benchmark is also recorded and still ≥ 45 FPS (with Web caps if needed).
2. Each of the 6 units is recognisable by silhouette and colour; allies and enemies are clearly distinct at the furthest zoom (screenshots in `docs/screenshots/etapa-07/`).
3. Units animate only through the shader; a code search shows no skeleton or `AnimationPlayer` on units.
4. Lighting changes from purple to orange across the waves.
5. Every asset is listed in `CREDITS.md` with a CC0 (or equally free commercial) licence.
6. Commit, tag `etapa-07`, `PROGRESSO.md` updated.

## 6. Manual checklist for Diogo (copy verbatim into PROGRESSO.md)
```
### Checklist da Etapa 7 (parece um jogo de verdade)
- [ ] Consigo reconhecer cada criatura: Sapo, Morcego, Onça, Saci (gorro vermelho, uma perna), Curupira (cabelo de fogo, pés virados) e Mula (chamas no lugar da cabeça).
- [ ] Aliados são dourados e inimigos são roxos com olhos brilhando; mesmo com a câmera bem afastada eu sei quem é quem.
- [ ] As unidades "pulam", balançam e se esticam enquanto andam.
- [ ] Os veteranos (nível 2 e 3) parecem diferentes dos normais.
- [ ] Todos os modelos têm contorno escuro (pelo menos Guardião, elites e chefes).
- [ ] A arena parece uma clareira na mata, com árvores na borda e pedras e troncos no lugar certo (as unidades desviam deles).
- [ ] A luz começa roxa e fica laranja (amanhecer) conforme as ondas passam.
- [ ] O jogo continua tão liso quanto antes (sem travadas novas).
- [ ] Gravei um trecho para o vídeo "Etapa 7: os cubos viraram lendas".
```

## 7. Closing routine (mandatory)
Run `CLAUDE.md` section 17 in full (validate, tests, benchmark Windows + record Web, checklist, `PROGRESSO.md`, commit, tag `etapa-07`, push if a remote exists). Final PT-BR message with benchmark numbers before vs after the art and any asset Diogo still has to download.
