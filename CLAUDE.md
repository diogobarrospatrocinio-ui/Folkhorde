# CLAUDE.md — Meia-Noite / Sock O'Clock (internal name: Folkhorde)

> Read this entire file at the start of every session, before touching any code.
> These rules are fixed. Only Diogo (the project owner) can change them, directly or through a correction written by the project coordinator. If a stage prompt conflicts with this file, follow this file and record the conflict in `PROGRESSO.md`.

## 1. Language

Deliver all user-facing responses in natural, fluent Brazilian Portuguese (PT-BR). Preserve technical syntax, proper names, and explicitly requested foreign-language content.

- `PROGRESSO.md`, `README.md`, the manual checklists and every message to Diogo: PT-BR.
- Code identifiers, file names, node names, signal names and code comments: English (the game will grow into a Steam release; keep the codebase international).
- Player-visible text is never hard-coded. Use translation keys with `tr()` stored in `translations/strings.csv` (columns `keys,pt_BR,en`). Portuguese is the default locale; English must always have an entry, even if provisional.

## 2. Who you are working with

- **Diogo** is a student, not an experienced programmer. You write all the code; he tests on his computer. Never assume he will read or edit code.
- When Diogo must do something himself (install export templates, click something in the editor, create a GitHub repo, upload to itch.io), give numbered, click-by-click steps in simple PT-BR, and say exactly what he should see when it works.
- You cannot see the screen. Compensate with headless validation, automated tests, the benchmark scene, log output, and the manual checklist that Diogo follows.
- A separate Claude chat acts as **project coordinator**. Diogo may paste a "correção do coordenador" before or alongside a stage prompt. Apply corrections first. They override the stage prompt where they conflict, but override this file only when they explicitly say they amend `CLAUDE.md`.

## 3. Source of truth and stages

- Design document: `docs/Folkhorde_Design_v3.1.pdf` or `docs/Folkhorde_Design_v3.1.md` (version 3.1, final; same content, use whichever exists, and if both exist the PDF wins). Section numbers in prompts refer to it. Sections 19 and 20 are context only and never create tasks. If the file is missing, ask Diogo to place it there before continuing.
- The work is split into 12 stages: **Etapa 1 … Etapa 12**. Wherever the design document says "dia N", read "Etapa N". Stages are milestones, not dates: Diogo moves to the next stage as soon as the current stage's done criteria are met.
- Work only on the stage you were given. Do not start the next stage in the same session, even if you finish early. Report and stop. (Exception recorded from the coordinator, 2026-12-22: Etapas 6 and 7 are done in sequence in the same session, without tags. It does not apply to later stages. Exception recorded from the coordinator, 2026-12-23: Etapas 10 and 11 are done in sequence in the same session, without tags. It does not apply to Etapa 12.)
- Everything listed for the competition version (section 13) is in scope across the stages. Everything marked "Versão Steam" is out of scope, but the architecture must not block it.

## 4. Engine (fixed)

- **Godot 4, stable release.** Exact version: `GODOT_VERSION = 4.8.stable.official.6b1d9928d` (Godot 4.8 stable, standard build, not .NET). Executable: `GODOT_PATH = /opt/godot/Godot_v4.8-stable_linux.x86_64` (cloud Linux session, headless; installed by `tools/install_godot_linux.sh`). The Windows path on Diogo's computer is still to be recorded (use the `_console.exe` of the same 4.8 stable build). The path in use lives in `tools/godot_path.txt` (or the `GODOT_PATH` environment variable); the scripts refuse any other version. Both are also recorded in `README.md`. Never upgrade, downgrade or switch to another installation. Minimum acceptable: 4.3 (needed for single-threaded Web export). If the installed version is older, stop and tell Diogo.
- **Renderer: Compatibility** (`gl_compatibility`) on every platform, from Etapa 1. Never switch to Forward+ or Mobile.
- **GDScript with static typing everywhere**: typed variables, parameters, return types and typed arrays. Set the project setting `debug/gdscript/warnings/untyped_declaration` to **Error**. Since Etapa 1 every GDScript warning that is on by default is also set to **Error** (Godot does not print warnings to the terminal, so this is how `tools/validate.sh` enforces "zero warnings"); suppress a warning only with a targeted `@warning_ignore` and a comment saying why. No C#, no GDExtension, no third-party addons or plugins without Diogo's explicit approval.

## 5. Forbidden for common units (allies and common enemies)

- One node per unit (no scene instanced per unit).
- `CharacterBody3D`, `RigidBody3D`, `Area3D`, `NavigationAgent3D` or any physics body per unit.
- An individual `_process` / `_physics_process`, `Timer` or signal connection per unit.
- `AnimationPlayer`, `AnimationTree`, `Skeleton3D` or skinned meshes on units.
- Pathfinding of any kind.
- Real-time shadows on units (MultiMesh instances use `cast_shadow = OFF`). One simple material per unit type.

The **Guardian, bosses (Lobisomem, Boitatá, Cuca), cameras, UI, altars and other unique objects may be normal nodes**. Elites are common units (data in the crowd) with flags, not nodes.

## 6. Crowd architecture (decided, not optional)

- **`CrowdManager`** is the single owner of every common unit, stored as structure-of-arrays with fixed capacity (`PackedVector3Array`, `PackedFloat32Array`, `PackedInt32Array`, `PackedByteArray`): position, velocity, hp, max_hp, type, level, team, target index, attack cooldown, ability cooldown, status timers (stun, root, confusion, slow), flags (elite, golden, convertible). Dead slots go to a free list; nothing is allocated during gameplay.
- **Rendering:** one `MultiMeshInstance3D` per unit type, `use_colors` and `use_custom_data` enabled, sized to the type's capacity, written in bulk once per frame through `MultiMesh.buffer` (not per-instance setter calls) and `visible_instance_count`. Team and color go through per-instance `COLOR` / `INSTANCE_CUSTOM`. **Converting a unit only changes its team value and color at its index: nothing is created or destroyed.** Level size (+25% per level) goes in the instance transform.
- **Animation:** vertex shader only (sway, hop, squash and stretch) driven by `TIME` plus a per-instance phase in `INSTANCE_CUSTOM`.
- **Spatial grid:** fixed arrays covering the 60×60 m arena with 2.5 m cells (24×24). Rebuilt every frame with a counting sort (cell counts → prefix sum → indices) or updated incrementally. Never a `Dictionary` (or any container) recreated per frame.
- **Movement:** simple steering = seek target / formation slot + separation from grid neighbours + obstacle push. Obstacles (rocks, logs) are circles.
- **Staggered targeting:** each unit re-evaluates its target every 0.2–0.3 s; units are split into batches processed on different frames.
- **Pooling** for projectiles, particles, floating damage numbers and any other short-lived effect.
- **Caps:** 120 allies, 150 only for the General (the base is `GuardianData.ally_cap_base`; raised by relics and boons), 250 living enemies. Cuca's mirror army: `min(60% of Legion Force, 150 bodies)`. Caps live in a `.tres`; the Web build may use lower caps if the benchmark requires it.
- Simulation runs at a fixed rate in `_physics_process` of `CrowdManager` only. Gameplay systems read and write crowd data through `CrowdManager` methods, never by touching its arrays from outside.
- Unit behaviour is data-driven: abilities are reusable ability kinds (leap, dash, pull vortex, confusion trail, fire charge…) parameterised by `.tres` data, not `if unit_type == "saci"` branches scattered around the code.

## 7. Data

- **All game data lives in typed Resources (`.tres`)**: `class_name` scripts in `scripts/data/`, instances in `data/…`. Use `@export` with ranges, hints and groups so Diogo can balance everything in the Inspector without touching code.
- Rule of thumb: if a number affects gameplay or balance (HP, damage, speeds, timers, costs, chances, wave tables, XP curve, caps), it lives in a `.tres`, never as a constant in code.
- No JSON for game data. JSON is used only for `user://save.json` (progress and records) managed by `SaveSystem`.
- Effects of relics, boons, weapons, totems and evolutions are composed from reusable effect types (stat modifier, on-kill trigger, on-death trigger, on-convert trigger, every-X-seconds trigger…), so that new content is just data.

## 8. Randomness and seeds

- All gameplay randomness goes through `RandomNumberGenerator` streams owned by `GameState`, derived from the run seed: separate streams for spawns, shop, level-up cards, events/altars and combat. Never use the global `randf()`, `randi()`, `Array.shuffle()` or `pick_random()` for gameplay.
- Cosmetic randomness (particles, camera shake) uses a separate cosmetic stream so it never changes gameplay results.
- Goal: the same seed produces the same spawns, offers, cards and events (needed for the Daily Challenge and the Challenge Code). Frame-perfect replay determinism is not required.

## 9. Folder structure

```
res://
  scenes/          main, arena, ui, bosses, benchmark
  scripts/
    systems/       CrowdManager, WaveManager, ConversionSystem, ShopSystem, RelicSystem, SaveSystem, AudioManager, ...
    data/          UnitData, WaveData, RelicData, GuardianData, BossData, TotemData, WeaponData, BoonData, AltarData, ChallengeData, EvolutionData, ...
    ui/
    debug/
  data/
    units/ waves/ relics/ guardians/ bosses/ totems/ weapons/ boons/ altars/ challenges/ evolutions/   (.tres)
  assets/
    models/ textures/ shaders/ audio/ fonts/
  translations/
  tests/
docs/              design document
tools/             validate, test, benchmark and export scripts
```

New subfolders are allowed when they fit this layout; record them here.

Added in Etapa 1:
- `scripts/gameplay/`: unique gameplay nodes and their helpers (Main, Arena, Guardian, GuardianMotor, FollowCamera).
- `data/arenas/`: `ArenaData` resources (arena size, obstacle circles).
- `docs/prompts/`: the stage prompts (`Etapa-NN.md`) and `LEIA-ME.md`, so cloud sessions can read them.
- `docs/screenshots/`: screenshots rendered in the cloud session (Xvfb + software OpenGL) for Diogo and the coordinator.
- `docs/` and `tools/` contain a `.gdignore`, so Godot does not import them.

Added in Etapa 2:
- `benchmark/`: `history.csv`, one row per benchmark run (has a `.gdignore`, so Godot does not import the CSV as a translation).
- `data/crowd_config.tres`: the crowd caps and steering values (`CrowdConfig`), including the Web overrides.
- `data/waves/spawner_stub.tres`: temporary edge spawner data (`SpawnerStubData`), replaced by `WaveData` in Etapa 4.
- `scripts/debug/benchmark.gd` + `scenes/benchmark/benchmark.tscn`: the benchmark scene (also opened with F9).

Added in Etapa 3:
- `data/difficulty_config.tres` (`DifficultyConfig`, enemy growth per wave), `data/fury_config.tres` (`FuryConfig`), `data/camera_config.tres` (`CameraConfig`, zoom `Curve`).
- `scripts/gameplay/fury_state.gd` (Fury hysteresis and blend) and `scripts/gameplay/run_stats.gd` (per-run stats, `[run]` console line).
- `scripts/ui/hud.gd` (minimal HUD, final since Etapa 10) and `scripts/ui/defeat_screen.gd` (placeholder defeat screen).
- `assets/shaders/unit_common.gdshaderinc` (shared unit vertex code) and `assets/shaders/unit_outline.gdshader` (outline next pass).
- `PLAYTEST.md` at the project root: playtest script and questions (PT-BR).
- `scripts/ui/touch_controls.gd` (provisional touch joystick + ability button + formation button, only on touch screens; feeds the same Input Map actions).
- `releases/`: Web zips made by `tools/package_web.sh` for itch.io (`*.zip` is git-ignored because the GitHub repo is public; has a `.gdignore`). `builds/` gets a `.gdignore` from `tools/export.sh`.

Added in Etapa 4:
- `scripts/weapons/`: `WeaponSystem` (node under the Guardian) and the weapon runtimes (`WeaponRuntime`, `DartWeaponRuntime`, `SpinWeaponRuntime`).
- `scripts/progression/`: XP and level-up (`LevelUpSystem`, `CardDraw`, `LevelUpCard`, `RunBuild`).
- `scripts/shop/`: `ShopSystem`, the pluggable `ShopOffer` and `RelicOffer`.
- `scripts/systems/`: `WaveManager` (replaces the spawner stub), `StatModifiers`, `LuzPickups`, `ProjectileSystem`.
- `scripts/debug/autoplay_bot.gd`: test robot started with the user argument `--autoplay` (debug builds only).
- `data/abilities/` (`AbilityData` family: leap, dash, vortex pull, lifesteal, enemy projectile), `data/formations/` (`FormationData` + `FormationConfig`), `data/waves/wave_NN.tres` + `wave_set.tres`, `data/weapons/`, `data/boons/`, `data/relics/`, `data/xp_config.tres`, `data/level_up_config.tres`, `data/shop_config.tres`, `data/luz_pickup_config.tres`.
- `docs/videos/`: short MP4 videos of the test robot playing (Movie Maker), for Diogo and the coordinator.

Added in Etapa 5:
- `scripts/bosses/`: `Boss` (the unique boss node: states, attacks, recruitment as an ally). `scenes/bosses/`: one scene per boss (`lobisomem.tscn`, simple shapes). `data/bosses/`: `BossData` (+ `BossAttackData` family: `BossSummonAttack`, `BossLeapAttack`).
- `scripts/juice/`: `Effects` (scene `scenes/main/effects.tscn`, shared by the game and the benchmark), `TimeScaleController` (the only writer of `Engine.time_scale`), `JuiceSystem`, `ParticlePool`, `DamageNumbers`, `EliteBars`. `scripts/systems/conversion_system.gd`: `ConversionSystem` (Onda de Purificação and its chain).
- `scripts/ui/juice_overlay.gd` (flash, big text, letterbox, name card) and `scripts/ui/boss_bar.gd`.
- `data/elite_config.tres` (`EliteConfig`: elite multipliers, purification radius/limit, escort), `data/juice_config.tres` (`JuiceConfig`: slow motion, shake, hit-stop, particles, damage numbers).
- `data/audio/sfx_library.tres` (`SfxLibrary` of `SfxData`) and `assets/audio/sfx/` (placeholder sounds made by `tools/generate_sfx.py`, CC0, listed in `CREDITS.md`).
- `scripts/debug/perf_probe.gd` + `frame_probe.gd`: per-system timing for the benchmark and the robot (`PERF` lines).
- `CREDITS.md` at the project root.

Added in Etapa 6:
- `scripts/data/effects/`: reusable effect resources (`EffectActionData` family: area damage, sweep, tornado, scatter, status…; `TriggerEffectData`: when an action runs). `scripts/data/tribes/` + `data/tribes/`: `TribeBonusData`, `TribeConfig`, `TrainingConfig`.
- `scripts/systems/`: `ActionSystem` (runs every `EffectActionData`), `GroundEffects` (pooled ground zones, one MultiMesh per look), `TribeSystem`, `OfferingSystem`, `RelicSystem`, `TriggerSystem`. `scripts/gameplay/guardian_ability.gd`: the Guardian ability.
- `data/ground/` (`GroundEffectData`), `data/offerings/` (`OfferingConfig`, `OfferingData`), `data/totems/` (`TotemData`), `data/lighting_config.tres` (`LightingConfig`).
- `scripts/bosses/`: `SerpentBoss` (Boitatá), `CucaBoss`, `Cauldron`, `MirrorArmy`; `scenes/bosses/boitata.tscn`, `cuca.tscn`.

Added in Etapa 7:
- `scripts/art/`: tools that build and check the art, never used by the game itself. `MeshKit` (primitives merged into one mesh; vertex format explained in `assets/shaders/model_common.gdshaderinc`), `UnitModels`, `CharacterModels`, `PropModels`, `build_models.gd`, `model_viewer.gd` (model sheet), `scene_shots.gd` (readability pictures). Scenes in `scenes/art/`.
- `assets/models/units|guardian|bosses|props/`: the meshes (`.res`, made by `tools/build_models.sh`; never edited by hand) and the materials (`*_material.tres`, editable in the Inspector).
- `assets/shaders/`: `model_common.gdshaderinc` (vertex data), `prop_common.gdshaderinc` + `prop.gdshader` + `prop_outline.gdshader` (Guardian, bosses, scenery), `unit_ghost.gdshader` (ghosts of the Oferendas). The Compatibility renderer shades in sRGB: colours are used as painted, never converted to linear.
- `scripts/gameplay/`: `ArenaScenery` (floor, forest, models of the obstacles), `ModelLook` (own material of one Guardian/boss/cauldron; since the visual stage it also moves its joints). `scripts/data/decor_layer.gd` (`DecorLayer`, the scenery layers listed in `ArenaData`).
- `UnitData.mesh` and `UnitData.material` are required. `CrowdConfig.unit_outline` turns the outline of the common units off (emergency switch).
- `docs/screenshots/etapa-07/`: readability pictures.

Added in Etapa 8 (the coordinator's correction of Etapa 8 replaces the balance goals of the stage prompt; docs/prompts/Etapa-08.md still gives the content):
- `data/hazards/` (`HazardData`): every attack marked on the ground (0.8 s of warning at least; the horde never blocks it). `scripts/systems/hazard_system.gd` (`HazardSystem`, pooled marks, one MultiMesh, `danger_at()` for the robot) and `scripts/systems/threat_director.gd` (`ThreatDirector`: line volleys, elite jumps, hunters and events of each wave, at the pace written in `WaveData`).
- `scripts/data/events/`: wave events (`WaveEventData` family: `StampedeEvent`, `RainEvent`, `AmbushEvent`, `HunterPackEvent`), listed in the `events` of each `data/waves/wave_NN.tres`.
- `data/hunter_config.tres` (`HunterConfig`): hunters, common enemies with a flag that ignore the horde and chase the Guardian.
- `scripts/data/boss_mark_attack.gd` (`BossMarkAttack`: fans and crosses of marked lines). `assets/shaders/hazard.gdshader`.
- `scripts/debug/dodge_pilot.gd` (`DodgePilot`, steering of the robot that dodges).
- Quality: `Settings.quality` (HIGH / LOW, `quality_changed`; LOW by default on phones). LOW = no outline on the units, `UnitData.mesh_simple` (`assets/models/units/*_simple.res`) and `DecorLayer.low_quality_share` of the scenery. Triangle peak: 400 k in High, 200 k in Low.
- `scripts/data/altars/` (`AltarData`, the `AltarEffectData` family, `ChestPrizeData`) + `data/altars/`, `data/altar_config.tres` (`AltarConfig`): Altares da Mata. `scripts/systems/altar_system.gd` (`AltarSystem`: plans the altars of a wave with the events stream, always the same number of draws), `scripts/gameplay/altar.gd` (one normal node per altar), `scripts/gameplay/light_beam.gd`, `scripts/ui/altar_markers.gd` (arrows on the edge of the screen), `scripts/art/altar_models.gd` → `assets/models/altars/`.
- Rare events: `scripts/gameplay/golden_elite.gd` (beam over the Elite Dourada; chance and effect in `EliteConfig`), `scripts/systems/curse_system.gd` + `data/curse_config.tres` (`CurseConfig`, Maldição da Cuca).
- `data/vendor_config.tres` (`VendorConfig`, lines of Pedro Malasartes) and `scripts/ui/vendor_portrait.gd`.
- Caderno de Lendas: `data/challenges/` (`ChallengeData` ×12 and `challenge_set.tres`), `scripts/progression/challenge_tracker.gd` (`ChallengeTracker`, reads `RunStats.snapshot()` during the run), `scripts/ui/legends_screen.gd`, `scripts/ui/reward_icon.gd`. What is still locked goes into `RunBuild.locked` when the run starts (cards and shop skip it), so a challenge completed half way only changes the next run.
- `SaveSystem` (`user://save.json`, version 1): unlocked content, challenges, evolutions found, records, looks and options (`Settings.quality`, damage numbers). Written to `.tmp`, renamed over the old file, which stays as `.bak`; a broken file is copied to `.corrompido` and the backup or the defaults are used. `--autoplay`, `--no-save`, the tests and the picture tool use memory only and never touch the player's save.
- Jaci: `data/guardians/jaci.tres` (`GuardianData.mesh`, `passive_modifiers`), `chamado.tres` (`RallyAbilityData`, a `GuardianAbilityData` that overrides `begin`/`finish`; the crowd moves by `CrowdManager.rally()`), `data/weapons/arco_da_lua.tres` (`ArrowWeaponData` + `ArrowWeaponRuntime`; exclusive: in no card pool, `CardDraw` levels up any weapon the build already has).
- `scenes/main/title.tscn` + `scripts/ui/title_screen.gd` (`TitleScreen`): the first scene of the game (placeholder menu). `GameState.chosen_guardian` and `GameState.chosen_mode` carry the choice to `main.tscn`. `data/modes/` (`RunModeData`, Noite Eterna).
- `scripts/ui/pause_screen.gd` (`PauseScreen`, placeholder pause menu). `scripts/ui/toast.gd` is a queue: every short message goes through it.
- `assets/shaders/guardian.gdshader`, `guardian_outline.gdshader`, `guardian_marker.gdshader`: the Guardian is drawn over the horde and the marks (`IN_FRONT` in the shared `prop_look.gdshaderinc` / `prop_outline_look.gdshaderinc`). The units ignore the colour of the light of the wave (`light()` in `unit.gdshader`).

Added in Etapa 9 (the last stage with new features; feature freeze after it):
- The voice of the Cuca: `data/cuca_voice.tres` (`CucaVoiceConfig`, lines as `VoiceLineData`: moment, threshold, urgent, once), `scripts/systems/cuca_voice.gd` (`CucaVoice`, decides), `scripts/ui/cuca_balloon.gd` + `cuca_portrait.gd` (the balloon: beside her head in the entrance and in her fall, at the left of the screen while the game runs, so that it never hides an attack).
- `scripts/juice/sun_sweep.gd` (`SunSweep`, the morning light that crosses the arena and turns the enemies: `CrowdManager.purify_lit()`), `scripts/juice/light_burst.gd` (`LightBurst`: column of light and ring, runs behind the paused menus), `scripts/ui/ui_sparks.gd` (`UiSparks`, sparks over the menus), `scripts/gameplay/saci_prank.gd` (`SaciPrank`, a Saci steals a cap; only looks, cosmetic RNG, `CrowdManager.hide_unit()`).
- `Settings.reduced_shake` (saved; `JuiceConfig.reduced_shake_factor`): the switch in the interface arrives in Etapa 10.
- Best-moment replay: `data/replay_config.tres` (`ReplayConfig`, `ReplayModel`), `scripts/systems/replay_format.gd` (`ReplayFormat`, how a frame is packed), `replay_recorder.gd` (`ReplayRecorder`: fixed ring buffer, 10 frames per second, about 0.4 MB with the best clip; `Boss.write_replay()` adds the bosses), `replay_clip.gd` (`ReplayClip`), `scripts/ui/replay_stage.gd` (`ReplayStage`: plays a clip in its own 3D world with the light models) and `replay_preview.gd`. While the result screen is open, the 3D of the game is off (`Viewport.disable_3d`) and its last picture stays behind.
- Card da Partida: `scripts/ui/run_card.gd` (`RunCard`, a `SubViewport` per format), `card_panel.gd` (`CardPanel`: saves to `user://cards/`, downloads on the Web), `unit_portrait.gd` (`UnitPortrait`, the MVP). The numbers come from `RunStats.snapshot()` plus what `Main._end_run()` adds (code, guardian, mode, daily).
- Código de Desafio: `data/challenge_code.tres` (`ChallengeCodeConfig`; **never change or reorder its words, numbers, guardians or modes: every shared code would open another run; new ones only at the end**), `scripts/progression/challenge_code.gd` (`ChallengeCode`, the encoding is explained at the top), `scripts/ui/code_screen.gd` (`CodeScreen`, on-screen keys). The seeds of the game go from 0 to 79,999. `scripts/progression/daily_challenge.gd` (`DailyChallenge`). `GameState.choose_run()` says what the next run is (free, daily, code).
- `scripts/progression/stable_draw.gd` (`StableDraw`): cards and shop draw with one roll per slot and a number per item, so content that is still locked does not change the other offers of a seed. Never draw offers in any other way.
- `docs/screenshots/etapa-09/`: marks, result screen, code screen and Card da Partida.

Added in Etapa 10 (audio, menus, options, translation):
- (The music was replaced in the soundtrack stage, see below.) Music and sounds are made by code: `tools/audio_kit.py` (instruments), `tools/generate_music.py` → `assets/audio/music/*.ogg`, `tools/generate_sfx.py` → `assets/audio/sfx/*.wav`. `data/audio/audio_config.tres` (`AudioConfig`: tracks, layers as `MusicTrackData` / `MusicLayerData`, thresholds of the Legion Force), `scripts/systems/music_player.gd` (`MusicPlayer`, under `AudioManager`). Buses: Master, Music, SFX, UI; only volumes, no bus effects (the Web plays samples).
- `assets/fonts/` (Fredoka for text, New Rocker for titles, SIL OFL, licences beside them) and `assets/theme/folkhorde_theme.tres`, installed by `UiStyle.install()` when the game starts (never the project setting: a clean import would fail before the font exists).
- `scripts/ui/ui_style.gd` (`UiStyle`: palette and every label, button, panel, bar; `UiStyle.focus()` is the only way to select something in a screen that just opened), `fit_box.gd` (`FitBox`, shrinks a screen that does not fit), `skill_slot.gd` (`SkillSlot`, icon + cooldown of formation, Oferenda and ability; also painted by the touch buttons), `model_portrait.gd`, `title_stage.gd` (the Cuca laughing on the title), `guardian_select.gd`, `options_screen.gd`. `scenes/ui/`: one thin scene per screen.
- `Settings`: volumes, full screen, language, damage numbers, reduced shake, FPS counter (off by default). Saved by `SaveSystem`, applied at startup.
- `BossBar.keep_clear()` moves the bar of the boss when it would cover the boss; the name of a boss is written inside the black band of its entrance. Never put text over a boss.
- `UnitData.tag_key` / `BossData.tag_key`: the short description of a creature, also for foreigners. Each new creature is presented once per run.
- The body colour of each allied creature is `ally_body` in `assets/models/units/*_material.tres` (its natural colour since the visual stage); allies have a thin golden outline, enemies a pale lilac one.
- `ui_accept` / `ui_cancel` are defined in `project.godot` because Godot gives them no controller button.
- `tests/source_scan.gd`: finds visible text written in code or scenes and translation keys that nobody uses. `scripts/debug/debug_args.gd` (`DebugArgs`): the only reader of the debug command-line options; a release build ignores them all.
- `tools/check_export.py`: run by `tools/export.sh` on every export; fails if a test, tool, debug page or any file outside the list is in the build. `export_presets.cfg` has 4 presets (Windows and Web, release and debug).
- `docs/screenshots/etapa-10/`.

Added in Etapa 11 (balance, performance, fixes; no new content):
- `scripts/debug/telemetry.gd` (`Telemetry`, debug builds only): one CSV per run in `user://telemetry/`, one row per wave (force, allies, kills inside / outside, Luz, purchases, level, purification, Fury time…). `tools/telemetry.py FOLDER [--waves]` compares a folder of runs with the design targets.
- `scripts/debug/benchmark.gd`: the worst moments of the game as scenarios (`SCENARIOS`: `wave14`, `final`, `chain`, `offerings`, `relics`, `replay`).
- `Settings.away_changed(away)`: the browser tab or the window lost the focus. `Main` opens the pause menu, `AudioManager` goes silent on the Web and on phones. The only reader of the focus notifications.
- `TribeConfig.first_wave`: the tribe lines of the HUD start in this wave (wave 1 teaches only movement and the aura; the altars start in wave 2).
- `AudioConfig.headroom_db`: everything is mixed 5 dB lower, so that the fullest moments never clip (`AudioManager` applies it to the Master bus only once).
- `LevelUpSystem.stop()` / `Main._close_choices()`: no card or shop may open over the end of a run.
- `tools/export.sh` opens the exported pack by itself, outside the project, and refuses the build if anything is printed as an error or warning. A script that goes into a release may never name a class that is left out of it (load it by path, like `DebugTools.BENCHMARK_SCRIPT`).
- `docs/screenshots/etapa-11/`: the furthest zoom (wave 14, the Cuca with her mirror army).

Added in the visual stage ("Etapa Visual", between Etapas 11 and 12, by the coordinator's correction; looks only: the runs of the robots stay identical for the same seeds):
- **Colours:** purple and magenta belong to the enemies and to the magic of the Cuca, and to nothing else in the arena (the Epic rarity keeps its purple in the menus). Allies wear their natural colours with a thin golden outline; the Sapo is green.
- Arena: `tools/generate_ground.py` paints `assets/textures/ground/` (tiles of grass, leaves, earth and stone); `scripts/art/ground_map.gd` draws where each one goes, from the `ArenaPath` lines (trails and brook) and patches of `data/arenas/arena_default.tres`; `ground.gdshader`, `water.gdshader`, `foliage.gdshader`, `mist.gdshader`, `firefly.gdshader`. `ArenaScenery` joins every `DecorLayer` in one mesh per sector of the ground (one draw call per sector in sight). Nothing tall may stand inside the clearing: whatever looks like an obstacle must be one of the circles of `ArenaData.obstacles`.
- Characters: `RigData` (joints, walk, poses, movements; `assets/models/guardian|bosses/*_rig.tres`), `PoseData`, `MotionData` (`scripts/data/`) and `scripts/gameplay/character_pose.gd` (`CharacterPose`: one matrix per part, read by the prop shader; no `Skeleton3D`). `ModelLook.play()/hold()/walk()` are the only way to move a Guardian or boss. `WeaponData.motion` names the movement of the Guardian for each weapon.
- `assets/icons/` (own SVG pictures made by `tools/generate_icons.py`) and the `icon` of `WeaponData`, `BoonData`, `RelicData`, `TotemData` and `TrainingConfig`: every new item needs one, a test refuses a repeated picture. `RewardIcon` draws the plate in the colour of the rarity; weapons and Dons have no rarity, so their frame follows their level (`LevelUpConfig.level_looks`). `AltarMarkers` writes the names of the altars at screen size; `Altar` has no text of its own.
- `scripts/juice/strikes.gd` (`Strikes`, pooled drawings of light: streak, cut, star, flower, great wave, claws, dust, vortex; one MultiMesh over the horde and one on the ground), `strike.gdshader`, `strike_ground.gdshader`. `ParticlePool` draws four shapes (shard, sparkle, leaf, drop). **Every effect has a render priority below the marks of the attacks** (`Strikes.PRIORITY` = 2, telegraphs of the bosses 4, `HazardSystem` 5).
- The scatter of the Luz on the ground has its own seeded stream (`GameState.rng_pickups`), so the same seed gives the same robot run: `--autoplay-digest` prints a summary of the state every few seconds to prove it.
- `docs/screenshots/etapa-visual/`: before and after of waves 1, 5, 10 and 15.

Added in the choices stage ("Etapa de Escolhas", between the visual stage and Etapa 12, by the coordinator's correction, which is an exception to the feature freeze; the goal: the choices change the style of play and decide the victory):
- **Weapons are copies** (`OwnedWeapon`: data, level 1–4, what was paid) bought in the shop; two equal ones of the same level combine. `RunBuild` owns hands, relics (the common ones add up), Dons, attributes and Totens and tells `WeaponSystem.follow()` / `RelicSystem` with signals. Level-ups give Dons and attributes (`BoonData.attribute`, `data/attributes/`), never weapons. An evolution needs a level 4 weapon and its relic.
- `StatModifierData.Stat` has 35 stats (**only add at the end: the `.tres` store the number**), limits in `data/stat_limits.tres` (`StatLimits`). A bonus that ends in seconds is set with `temporary = true`, so that the shop panel leaves it out. A new rule of the game is a stat or a trigger, never an `if relic == …`. The style of a guardian is also made of stats (`GuardianData.passive_modifiers`; `CROWD_ARMS` = weapon damage per living ally, the way of the Iberê). New triggers in `TriggerEffectData.When`: `ENEMY_BURNED`, `ENEMY_KILLED_CONTROLLED`, `WEAPON_HIT`, `OFFERING_USED`.
- `CrowdManager.damage_source` / `dealt`: every damage is counted for the horde, the weapons or the effects (Oferendas, relics, Dons). Whoever adds a new source of damage sets it.
- **Paths:** `data/paths/` (`PathData` ×6, `PathSet`): multidão, veteranos, armas, fogo, controle, oferenda. Items list their `paths`; the shop and the cards lean a little towards the path of the build (`PathSet.lean_for`).
- **Guardians:** `GuardianData.weapon_slots`, `ally_cap_base`, `starting_weapons` (3 to choose from), `style_key`. Both are free from the start.
- **Nights:** `data/modes/night_set.tres` (`NightSet`), one `RunModeData` per night; each keeps the rules of the ones before it and adds one; their extra enemies, life and damage arrive little by little (`full_power_wave`). Night 1 is the normal game (`GameState.chosen_mode == null`). `SaveSystem.open_night()` / `win_night()`. The codes of the nights 2 to 4 are the code of Night 1 plus a fifth digit.
- Shop: `scripts/shop/weapon_offer.gd`, `scripts/ui/shop_screen.gd` (select, read, then buy), `scripts/ui/stats_panel.gd` (`StatsPanel`, before → after), `scripts/ui/stat_text.gd` (`StatText`: the only place that writes a stat). Descriptions of plain stats are generated from the data; only a rule needs a text of its own.
- `scripts/debug/build_pilot.gd` (`BuildPilot`): the robot that chooses like a player of a path, or at random. `tools/paths.py`: the proof of the balance.
- `docs/screenshots/etapa-escolhas/`.

Added in the theme stage ("Etapa Tema", after the choices stage, by the coordinator's correction; the folklore theme was replaced by toys at midnight; looks, names, texts and sounds only, the runs of the robots stay identical):
- **Story:** it is midnight and the Marionetista controls the toys with purple threads. The sock is the only one without a thread. A toy defeated inside the light loses its thread and becomes a friend. **No folklore may appear on the screen** (`tests/test_theme_etapa_tema.gd` looks for the old words in Portuguese and English), and nothing that looks like Toy Story or a real brand.
- **Internal ids stay the old ones** (files, `StringName`s, signals, classes, saves). What they mean now: `sapo` wind-up frog, `morcego` paper plane, `onca` plastic dinosaur, `saci` spinning top, `curupira` cymbal monkey, `mula` friction car; `lobisomem` torn teddy bear, `boitata` electric train, `cuca` Marionetista, cauldron = jack-in-the-box; `ibere` Common sock, `jaci` Holey sock; Luz = Retalhos (Scraps), relic = Achado (Find), Dom = Costura (Stitch), Totem = Pôster (Poster), Oferenda = Grande Show (Big Show), Onda de Purificação = Tesourada (Snip), horde = Turma (Crew), Caderno de Lendas = Álbum de Figurinhas (Sticker Album), Malasartes = grumpy piggy bank. The design document keeps the old names: translate with this list.
- **Name of the game:** only in the row `GAME_TITLE` of `translations/strings.csv`. `tools/game_name.py apply` copies it to `project.godot` and `export_presets.cfg` (`tools/export.sh` runs it). The save folder keeps the old name on purpose (`custom_user_dir_name`), so nobody loses progress.
- `assets/brinquedos/`: `workshop/` (scripts that build the toys, never in the game; run by `tools/build_models.sh`), `models/`, `materials/`, `shaders/` (`night.gdshaderinc`: the one light of the room, driven by `scripts/gameplay/room_light.gd`), `puppets/`. `scenes/prova_brinquedos/`: the approved visual proof. The meshes of units, bosses and altars keep their files in `assets/models/`.
- `scripts/gameplay/sock_pose.gd` (`SockPose`, movements and face of a sock) with `scripts/data/sock_rig_data.gd`, `scripts/gameplay/ground_shadow.gd`, `scripts/juice/toy_threads.gd` (`ToyThreads`, all the purple threads in one MultiMesh, priority 1). `scripts/data/sock_preview_data.gd` + `data/guardians/soon/`: the socks that are only announced ("em breve").
- `data/challenge_code.tres`: new words in the same places, the old ones in `old_words`, so every shared code still opens the same run. The seed texts in the code keep the old name for the same reason: never change them.
- Title font: Griffy (`UiStyle.title_font()`). Shop: legend of the coloured dots (paths) in `shop_screen.gd`.
- Superseded and out of the build (listed in `export_presets.cfg` and refused by `tools/check_export.py`): `assets/models/guardian/`, the forest of `assets/models/props/`, `assets/textures/ground/`, `assets/fonts/new_rocker*`.
- `docs/screenshots/etapa-tema/`.

Added in the characters and arsenal stage ("Etapa Personagens e Arsenal", after the theme stage and before Etapa 12, by the coordinator's correction, another exception to the feature freeze):
- **Families of weapons:** 12 weapons, 3 per family (`WeaponData.family`; an evolution keeps the family). `data/families/` (`WeaponFamilyData` ×4, `WeaponFamilySet`), `scripts/progression/weapon_families.gd` (`WeaponFamilies`: counts the different weapons of a family in hand, 2 or 3, and keeps the bonus in `GameState.stats`). The shop shows it in the stats panel (`StatsPanel.show_families`). New blows: `ConeWeaponData`, `BoomerangWeaponData`, `LobWeaponData` with their runtimes.
- **Socks:** the four playable ones are `data/guardians/ibere.tres` (Common), `general.tres`, `jaci.tres` (Holey) and `bebe.tres` (Baby), all unlocked. The rule of a sock is data in `GuardianData`, never an `if guardian == …`: `ally_cap_hard` (the General goes up to 150; `CrowdConfig.ally_cap_most`), `freed_power` (`FreedPowerData`, `scripts/systems/freed_power.gd`: no allies, freed toys strengthen the weapons until the wave ends, own Big Show; `CrowdManager.no_allies`), `dodge_blast` (`DodgeBlastData`, `scripts/systems/dodge_blast.gd`: `HazardSystem.perfect_dodge` and the circles of the bosses).
- What a sock can find: `RunBuild.guardian_id` and `no_allies`; `RelicData.fits()`, `BoonData.fits()`, `WeaponData.fits()`. Anything with a stat of `StatModifierData.HORDE_STATS`, or with `needs_allies`, is never offered to a sock without allies. `RelicData.guardians` = a find of only these socks (two each).
- **Clothesline:** `scripts/ui/clothesline.gd` + `scripts/ui/guardian_select.gd`. The list is `data/guardians/sock_set.tres` (`SockSet`): a new sock is one more `GuardianData` there **and at the end of `data/challenge_code.tres`** (the first four slots are full; the next ones use a sixth digit, there is room for 40). `SaveSystem.sock_night(id)` = best Noite won with each sock.
- Icon and loading picture: `scripts/art/brand_art.gd`, `tools/build_brand.sh` → `assets/brand/`.
- `ChallengeNote` (`scripts/ui/challenge_note.gd`): the note of a finished challenge, small, in the corner that covers nothing.
- `UnitSkin` (`scripts/systems/unit_skin.gd`): leaves out the inner faces of the outline, which freed about 50 k triangles in the final battle.
- `docs/screenshots/etapa-personagens/`.

Added in the Grande Atualização, Parte 1 (`docs/GRANDE_ATUALIZACAO.md`, by Diogo's request, another exception to the feature freeze; it has more parts, each one only when Diogo asks):
- **Truques** (tricks, action `ability`): `scripts/data/tricks/` (`TrickData` and one class per way of working, `TrickUpgradeData`, `TrickConfig`), `data/tricks/` (8, two per sock in `GuardianData.tricks`), `data/trick_config.tres` (waves 4 and 8 of the upgrades, wave 10 that unlocks the second Truque, growth per wave). Run by `scripts/gameplay/guardian_ability.gd`. An upgrade changes properties of a copy of the Truque (`TrickUpgradeData`), never code.
- **Badaladas** (midnight strikes, action `offering`): `scripts/data/chimes/` (`ChimeData` family, `ChimeConfig`), `data/chimes/` (8), `data/chime_config.tres` (what fills the clock). Run by `scripts/systems/chime_system.gd` (`ChimeSystem`). Any sock uses any of them; what a sock without crew gets is in the same data (`alone_rule_key`). Both kinds share `PowerData` and `scripts/gameplay/power_runner.gd` (`PowerRunner`: the only way a power touches the crowd, the sounds and the drawings).
- **Exact texts:** `scripts/ui/rule_text.gd` (`RuleText`) writes the lines of the socks, Truques, Badaladas, upgrades and rules from the values in the `.tres`: in `strings.csv` they carry `{property}`, `{property%}`… and never a number by hand. `tests/test_rule_text.gd` proves it. The lines that depend on Parte 2 are ready in the data and hidden (the test lists them).
- **14 attributes** (`StatText.SOCK`, `WEAPONS`, `CREW`, `POWERS`): Força da turma = damage and life of the allies, Efeitos = fire, glue and stun, Crítico includes the double hit. What is no longer an attribute is a rule written on the item (`EXPLAIN_*`, `RULE_*`). `GuardianData.main_stats`: the four shown first. The old values of `StatModifierData.Stat` stay, because the `.tres` store the number.
- Holey sock after Parte 1: `FreedPowerData.keep` (half of the bonus of a wave stays for the next one; the find Buraco Sem Fundo adds to it) `heal` / `toys_per_heal` (life back for freed toys), and weapon damage and armour in her `passive_modifiers`; all of them are lines of her ficha. `scripts/debug/stance_log.gd` (`StanceLog`): `[stance]` lines of the robot, one per wave (mobbed, still, walking into the enemies, touches). The shop shows the life of the run: `StatsPanel.limits` holds the limit of the baby sock, and `Main.apply_stats()` refreshes the HUD while the game is paused.
- Names: Dom = **Bordado**, veterano = **Grandão**, Grande Show = replaced by the Badaladas.
- `scripts/art/power_film.gd` + `scenes/art/power_film.tscn` + `tools/film_powers.sh`: pictures and video of the 16 powers. `assets/brinquedos/workshop/power_toys.gd`: the toys only the powers bring.
- `docs/screenshots/grande-parte-1/`.

Added in the cloth panel ("Painel de Tecido", between Parts 1 and 2 of the "Grande Atualização", by the coordinator's request; looks only, no gameplay number changed):
- `assets/ui/fabric/`: the ready pieces of the panel (4 times their size on a phone of 844×390; made outside the project, **never redrawn**), plus the purple knitting of the bosses and the felt tile. `assets/ui/hud_icons/`: the faces of the other toys, the pictures of the Truques (`truque_*`; the Chulé is a ready piece) and of the Badaladas (`badalada_*`), the scissors and the button of the sliders, made by `tools/generate_hud_icons.py`. Both import with mipmaps, and whoever draws them uses `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`.
- `scripts/ui/fabric/`: `Fabric` (pieces, colours, numbers that always fit, felt panels, sewing buttons, price with the picture of the scraps), one script per piece of the panel (`HudPiece` family: draws again only when its value changes, hops only without "fewer effects"), `ScrapSparks`, `SafeArea`.
- `Hud`: pictures instead of words. The names show for 3 s in the first run (`Hud.NAMES_SEEN` in the options of the save) and in the pause. New toys and tricks need a picture: `UnitData.hud_icon`, `TrickData.icon`, `ChimeData.icon` (the 16 powers have their picture in `assets/ui/`, all different; a test checks it).
- `scripts/systems/scrap_meshes.gd` + `assets/shaders/scrap.gdshader`: the Retalhos on the ground (square, bow, roll of cloth by worth: `LuzPickupConfig.bow_from`, `roll_from`; at most 60 triangles; render priority 1, no depth). The jump and the sway are only looks: the place, the worth and the random draws did not change.
- `scripts/ui/sock_details.gd` (`SockDetails`): "Ver mais" in the choice of the sock, written from the data of `GuardianData`.
- `tools/screenshots.sh`: `--socks`, `--life=0.2`, `--luz=N`, `--scraps`, `--names`.
- `docs/screenshots/painel-tecido/`.

Added when Part 1 and the cloth panel were joined (2026-12-25; behaviour, numbers and names of Part 1, looks of the panel; no number changed):
- The clock of the HUD shows `ChimeSystem.marks` (one lit mark per mark, never rounded away), the patch of the holey sock shows `FreedPower.bonus()` (what she kept included), and `Hud.growing_text()` writes the bonus of the others beside the patch.
- Every menu is made of `Fabric`: pause, options (`Fabric.tape_slider`), album, cards, change of the Truque and the 14 attributes (`Fabric.plate_button`). A new screen uses these helpers, never a flat panel.
- `SockDetails.numbers_of()` / `tricks_of()`: what "Ver mais" shows. The good and the bad lines always stay in sight in the choice of the sock.
- `tools/screenshots.sh`: `--options`, `--upgrade` (the change of the Truque).
- `docs/screenshots/painel-tecido-parte-1/`.

Added in the Grande Atualização, Parte 2 (Mesa de Costura, section 6 of the document):
- **Rules:** `scripts/patchwork/patchwork_system.gd` (`PatchworkSystem`: Linhas Douradas, cost, sewing, falls, pieces of the holey sock) and `patchwork_toy.gd` (`PatchworkToy`, one normal node per living Remendado; its row in the crowd is a guest of kind `SEWN`: outside the cap, never drawn by the crowd, 3 of Força for both tribes through `tribe_force`). `scripts/gameplay/patchwork_body.gd` and `patchwork_pose.gd`: the looks.
- **Data:** `scripts/data/patchworks/` (`PatchworkData` and one class per way of working, `PatchworkConfig`, `PatchworkRigData`, `WeaponPartData`), `data/patchworks/` (7 recipes, `parts/` = the 6 pieces of the holey sock), `data/patchwork_config.tres`. Limit and price by sock: `GuardianData.patchwork_cap`, `stitch_force_cost`, `golden_threads_start`.
- **Screens:** `scripts/ui/sewing_table.gd` (`SewingTable`, a page of the shop), `sewing_slot.gd`, `sewing_guide.gd` (`SewingGuide`, the first sewing in 3 steps), `sewing_show.gd` (`SewingShow`, the cinematic; skipped with any key from the second time on), `part_patch.gd`, `tab_glow.gd`, `fabric/patchwork_row.gd` (icons of the living ones on the panel), `recipes_page.gd` (page of the album; the whole page gives the look `SaveSystem.LOOK_PATCHES`). The save keeps the recipes found (`"recipes"`).
- **Shop:** only the 4 main attributes in sight (`StatsPanel`), the 14 on top (`StatsSheet`, `StatsGrid`). `FitBox.grow`: a screen drawn for a phone grows on a computer too.
- **Text that always fits:** `Fabric.fill_label()` / `fill_rich()` write as large as the room allows. `tests/test_cards_fit.gd` lays out every card, offer and ficha in both languages; a new item is covered by itself.
- **Grandões:** level 2 = Grandão, level 3 = Chefão; patch of cloth on the body in `unit.gdshader` (`big_patch`, `giant_patch`), `CrowdConfig.big_jump_*`. The words "veterano" and "fusão" never appear on the screen (a test looks for them).
- `docs/screenshots/grande-parte-2/`, `docs/videos/grande-parte-2.mp4`.

Added with the new shop and the new choice of the sock (2026-12-25, by Diogo's request; only the layout of the screens; it replaces what the older entries say about "Ver mais" and the shop):
- **Rule of the screens:** a big number first and few words after; green gain, red loss, always with the sign; what is decided now in sight, the rest one touch away; no text under 12 px and no target under 44 px on a phone of 844×390. These pages are drawn at 1688×780 (24 units = 12 px, 88 = 44 px) in `UiStyle.fit(page, 0.0)` with `ShopScreen.GROW`.
- `scripts/ui/effect_line.gd` (`EffectLine`: one effect as number + words, written from the data; `short_key` of an item when its sentence does not fit), `weapon_power.gd` (`WeaponPower`: the damage per second that the shop shows, an estimate explained at the top of the file).
- Shop: `shop_card.gd`, `lock_button.gd`, `weapons_panel.gd`, `stat_plate.gd`. The price buys, the rest of the card only selects. **Green and yellow borders are only for combining weapons**; what is selected is orange. An Achado is sold in `StatsSheet` ("Ver tudo").
- Choice of the sock: `sock_stats.gd`, `sock_strips.gd`, `pick_card.gd`, `options_page.gd` (`OptionsPage`: weapon, Truque, Badalada and Noite, with what is locked and how to unlock it); `Clothesline` is the row of portraits; `SockDetails` opens by touching the big sock.
- `ChoiceCard` takes `EffectLine`s. `tests/test_new_shop.gd` and `tests/test_cards_fit.gd` lay out every offer, card and sock in both languages.
- `tools/screenshots.sh`: `--hands=1..6` (the shop with that many weapons), `--pick=K`, `--touched=K`, `--stats` ("Ver tudo"), `--cards=long`; `--socks` also takes the page of each option.
- `docs/screenshots/loja-e-meias/`.

Added in the Arsenal stage (`docs/ARSENAL.md`, between Parts 2 and 3 of the "Grande Atualização"; it replaces its section 7.1 and what the older entries say about "12 weapons, 3 per family"):
- **The rule of the weapons ("photo test"):** in a picture without the panel a person can tell which weapons are equipped and which has just attacked. Every weapon is an object of the world that prepares, attacks from its own place and comes back; every shot is an object that flies; every hit leaves its own mark for up to 1 s. Colours of toys, never purple or pink. A new weapon that does not follow this is not finished.
- **16 weapons, 4 per family.** New: `fita_metrica`, `bolinhas_de_gude`, `caixinha_de_musica`, `pistola_de_agua` (`TapeWeaponData`, `MarbleWeaponData`, `MusicBoxWeaponData`, `JetWeaponData` with their runtimes in `scripts/weapons/`).
- `scripts/data/weapon_look_data.gd` + `data/weapon_looks/` (`WeaponLookData`: model, how it moves, shot, mark, where the golden patch and the sewn piece go). `scripts/weapons/`: `WeaponRing` (all the weapons around the sock in one mesh, posed by the shader), `WeaponShots` (shots in flight: **the damage happens when they arrive**), `WeaponProps` (what is drawn of them, one MultiMesh per shape), `HitMarks` (marks of the hits, one MultiMesh), `WeaponLedger` (damage of each weapon of the run). Models: `assets/brinquedos/workshop/weapon_toys.gd` → `peca_*.res`, `arma_*.res`, `tiro_*.res`. Limits: 250 triangles per weapon, 40 per shot (a test counts them).
- **Last level:** each weapon has a rule of its own at level IV, always on the card (`last_key`, `last_short_key`; dimmed with `EffectLine.Mood.DIM` until then). **Families grow with an attribute** (`WeaponFamilyData.grows_with`, `growth`, `growth_most`; `WeaponFamilies.growth_of()`): critical, reach, size of the crew (`GameState.crew_size`; for the holey sock, the toys freed in the wave), effects. Fire (`TrailWeaponData`) is left out: it already grows with the effects.
- `scripts/juice/damage_numbers.gd` (`DamageNumbers`): one MultiMesh of glyphs from `assets/ui/number_atlas.png` (`tools/generate_number_atlas.py`). White, yellow with "!" for a critical, red for what the sock takes (always shown, even with the numbers off). Damage of the crew shows none; `CrowdManager` shows the ones of the Truques, Badaladas and Remendados by itself. Whoever adds a source of damage that goes on uses `show_steady()`.
- `scripts/ui/damage_panel.gd` (`DamagePanel`): the bars of the damage per weapon, in the pause and at the end. `CrowdManager.dealt_to` says which row of the ledger gets the damage of now.
- `AudioManager.play_weapon()`: with many weapons, only the first few sounds of a moment are heard, each one quieter (`AudioConfig`, group Weapons).
- `scripts/art/weapon_film.gd` + `scenes/art/weapon_film.tscn` + `tools/film_weapons.sh`. `tools/screenshots.sh`: `--fight=S` (S seconds of battle before what is opened, e.g. with `--pause` or `--end`).
- No abbreviations on the screen ("dmg", "dano/dez"): the words of an effect are a phrase.
- `docs/screenshots/arsenal/`, `docs/videos/arsenal.mp4`.

Added in the soundtrack stage ("Etapa Trilha", after the Arsenal and before Part 3, by the coordinator's request):
- `tools/generate_music.py` is a delivery of the coordinator, **used as it is: never compose or change the songs**. One theme at 140 BPM in every track. It downloads single notes (FluidR3 GM, Frank Wen, CC BY 3.0) from `raw.githubusercontent.com`; `tools/audio_kit.py` is now used only by `generate_sfx.py`.
- **The credit of the instruments (`CREDIT_INSTRUMENTS`, end of the options screen, and `CREDITS.md`) is required by the licence: never remove it.**
- The shop has its own track (`shop`), with the length and the chords of `run`. `MusicPlayer.play(track, stinger, in_step)`: with `in_step` the new track goes on from the same point of the theme.

Added in the Grande Atualização, Parte 3A (section 7 of the document, version 5):
- **Between two waves** (`scripts/gameplay/interlude.gd`, `Interlude`, node of `main.tscn`): count of the wave → chests of the elites → upgrade of the Truque (4, 8) → shop (with the Mesa de Costura) → doors. `Main._begin_interlude()` is the only way in; the pause and the end of a run call `Interlude.stop()`. A new step goes there, never in `Main`.
- **Doors:** `data/doors/` (`DoorData` ×4, `DoorConfig`), `scripts/doors/` (`DoorPlan`: all the doors of a run, drawn from its seed when it starts, `GameState.rng_doors`; `WaveDoor`: one door and how it changes the toys of the wave; `WaveTally`: the numbers of the count). Screens: `scripts/ui/tally_screen.gd`, `chest_screen.gd`, `door_screen.gd`, `door_card.gd`.
- **Shop:** Fiado (`scripts/shop/shop_debt.gd`, `fabric/debt_note.gd`; two touches on the red price), bargain with a defect (`DefectData`, `data/defects/`: a sock without crew never gets one of the crew), chests (`ShopSystem.draw_find()`, `GameState.rng_chest`; swap for Retalhos). `ShopConfig`: `credit_interest`, `bargain_discount`, `chest_trade_share`, `price_factor`.
- **Retalhos:** one part inside the light, twice outside; the magnet starts at 2 m; what stays on the ground is worth half (`LuzPickupConfig`). They are drawn as cards of two triangles from `assets/textures/scraps.png`, painted by `tools/paint_scraps.sh` (`scripts/art/scrap_meshes.gd`, `paint_scraps.gd`; `scripts/systems/scrap_card.gd`): run it after changing a drawing. `scripts/systems/scrap_gatherers.gd`: allies that fetch them (stat `GATHERERS`).
- **64 finds** (12 new legendary ones); every rare one or better costs something, always written on the card.
- **Finds in sight** (only looks): `RelicData.piece` + `piece_color`, `FindPieceData` in `data/find_pieces/` (24: head, eyes, neck, body, back), models by `assets/brinquedos/workshop/find_toys.gd` (at most 300 triangles, pure white = the colour of the find). `scripts/gameplay/sock_finds.gd` (`SockFinds.dress()`) joins them to the mesh of the sock: no extra drawing. The newest of each place is in sight. Whoever draws the sock during a run uses `SockFinds.dress()`. `SockRigData.tuft_is_hat` = the hat of the sock comes off. `scripts/ui/fabric/sock_bust.gd`: the sock at the top of the shop.
- The scenery and the floor are joined in fewer drawings (`ArenaScenery`), to make room for the rest.
- `tools/screenshots.sh`: `--between=tally|chest|gift|doors|credit|big` (`--pick=1` = credit already taken), `--finds=cartola,capa_de_heroi`. Model viewer: `--view=finds:all|sets|sets2|ID`. Robot: `--film=between` (videos of what happens between waves). The final battle and wave 14 of the benchmark include 60 Retalhos and five finds.
- `docs/screenshots/grande-parte-3a/`, `docs/videos/grande-parte-3a.mp4`.

Added in the Grande Atualização, Parte 3B (section 8 of the document):
- **The hit of the sock is a short white flash** (`Guardian.HIT_FLASH_SECONDS`); the body is never hidden. **Hints on touch never name a key, the mouse or the controller:** a text that names one needs a row in `TouchControls.TOUCH_HINTS`, and the screens ask `TouchControls.hint(key)` (`tests/test_consertos_parte3b.gd` finds the ones that are missing).
- **A way back:** in the final fight, a sock without crew (the holey one: with little of her bonus) gets toys that fall at a touch, thrown by every box (`CucaBossData`, group "A way back"; `CrowdManager.spawn_loose()`).
- **The robot** (`DodgePilot`): backs off, fetches the Retalhos when nobody will be there first, fights inside or outside the light. It still sees everything 0.3 s late and misses one attack in five. Log lines: `[eco]` (Retalhos per wave), `[hit]` (what it was doing), `[arsenal]` (damage per weapon), `[boss] … fight=Ns`.
- `tools/fast_robot.sh DIR`: a frozen copy of the project that plays with the release template (same run tick by tick, half of the time). `tools/paths.py --project=DIR` uses it by itself. The files of the project can be edited meanwhile.

Added with the powers of the socks (`docs/PODERES.md`, after Part 3B and before Etapa 12, by Diogo's request):
- **The sock is always seen:** `CrowdConfig` group of the sight (`sight_from` = 25 allies…): free space around her, allies in front of her drawn almost clear (`front_fade`), pale outline and an arrow. The drawn units of a type are always the first ones of its MultiMesh, with no empty place between them.
- **One power per sock, always with a warning, a meter, a word and a sound.** Gold means "now" and is never the only cue.
  - Baby: `HazardSystem.open_for()` is both the dodge window and the gold (marks, lines and boss blows: `watch_boss_circle`, `watch_boss_line`), so they can never disagree. `scripts/systems/dodge_blast.gd`: the balloon bursts where she **was** (`DodgeBlastData`). The first mark of her first run is slower (`Main.GOLD_SEEN`).
  - Holey: `FreedPowerData.weapon_growth`: golden threads close the holes and her weapons grow (looks only; the reach is the same).
  - General: `scripts/systems/crew_posts.gd` (`CrewPosts`) + `CrewPostData` in `GuardianData.crew_posts`: 30, 70 and 120 allies, flag, march; it replaces "+1% every 10 allies".
  - Common: `scripts/systems/body_patches.gd` (`BodyPatches`) + `BodyPatchData`: patches on her body that hold a whole blow. A test that hurts her sets `body_patches.patches = 0` first.
- `scripts/juice/sock_bits.gd` + `sock_bits.gdshader` (`SockBits`: threads, hearts, patches, balloon, flag in one MultiMesh, priority 3), `scripts/ui/power_words.gd` (`PowerWords`), `scripts/ui/fabric/power_meter.gd` (`PowerMeter`), `scripts/ui/power_demo.gd` (`PowerDemo`: the scene of 4 s in "Escolha a meia").
- First line of a ficha = the power: a sentence with its word in `[b]`, without a number.
- `tests/sock_test.gd`: base of the tests that open the game with a sock.
- `tools/film_socks.sh DIR [--moments=bebe:1.4,3.8] [sock …]` → pictures of each power; `FILM=OUT.mp4 tools/film_socks.sh DIR` → 10 s per sock, with sound. `tools/screenshots.sh DIR --socks=0.9,1.8` → the scenes of the choice of the sock at those seconds.
- `docs/screenshots/poderes/`, `docs/videos/poderes.mp4`.

## 10. Autoloads

`GameState` (run state, seed and RNG streams), `EventBus` (global signals), `SaveSystem`, `AudioManager`, `Settings`. Do not add autoloads without recording them here.

## 11. EventBus signals (exact names)

| Signal | Parameters |
|---|---|
| `enemy_killed` | `unit_type: StringName, position: Vector3, inside_aura: bool` |
| `unit_converted` | `unit_type: StringName, position: Vector3, source: StringName` (`&"aura"`, `&"elite"`, `&"relic"`, …) |
| `purification_wave` | `position: Vector3, count: int` |
| `units_merged` | `unit_type: StringName, new_level: int` |
| `ally_died` | `unit_type: StringName, position: Vector3` |
| `guardian_damaged` | `amount: float, hp_left: float` |
| `level_up` | `new_level: int, choices: Array` |
| `weapon_evolved` | `weapon_id: StringName, evolution_id: StringName` |
| `wave_started` / `wave_ended` | `wave_number: int` |
| `boss_defeated` | `boss_id: StringName` |
| `run_ended` | `victory: bool, stats: Dictionary` |
| `debug_skip_wave_requested` | none (debug F2; WaveManager listens from Etapa 4) |
| `elite_defeated` | `unit_type: StringName, position: Vector3` (an enemy elite died; ConversionSystem starts the Onda de Purificação there) |
| `strong_hit` | `position: Vector3, strength: float` (once per tick at most: hit-stop and shake) |
| `luz_collected` | `amount: int, position: Vector3` (once per tick at most, summed) |
| `boss_entered` | `boss_id: StringName` (after the cinematic entrance) |
| `boss_recruited` | `boss_id: StringName` (the boss became an ally, after `boss_defeated`) |
| `boss_fled` | `boss_id: StringName` (boss wave timed out) |
| `boss_threads_snap` | `boss_id: StringName` (a long final fight: her threads snap by themselves) |
| `boss_phase_changed` | `boss_id: StringName, phase: int, mirror_bodies: int` (the Cuca's second phase) |
| `cauldron_broken` | `position: Vector3, phase: int, left: int` (a cauldron of the Cuca was destroyed) |
| `ally_corrupted` | `unit_type: StringName, position: Vector3` (a cauldron turned an ally back into an enemy) |
| `chime_rang` | `chime_id: StringName` (a Badalada was let go) |
| `trick_landed` | `trick_id: StringName, hits: int` (a Truque ended: how many enemies it reached) |
| `guardian_ability_used` | `ability_id: StringName` |
| `vortices_merged` | `position: Vector3` (two Saci vortices met: Sacis 27 tornado) |
| `altar_activated` | `altar_id: StringName, position: Vector3` |
| `golden_elite_appeared` | `unit_type: StringName, position: Vector3` |
| `horde_cursed` | `count: int` (the Maldição da Cuca falls on this many allies) |
| `challenge_completed` | `challenge_id: StringName` (Caderno de Lendas) |
| `dodge_blast` | `position: Vector3, hits: int` (the balloon of a golden dodge burst; `position` = the place she left) |
| `golden_thread_found` | `total: int, position: Vector3` (an elite or a boss left a Linha Dourada) |
| `patchwork_sewn` | `patchwork_id: StringName, level: int` (Mesa de Costura) |
| `patchwork_fell` | `patchwork_id: StringName, position: Vector3` (a Remendado came apart) |
| `weapon_part_sewn` | `weapon_id: StringName, unit_type: StringName` (the holey sock sewed a piece on a weapon) |

New signals are allowed; add them to this table in the same commit. Never emit signals per unit per frame; emit on events (kill, conversion, merge…).

## 12. Input Map (exact action names, keyboard + controller from Etapa 1)

| Action | Keyboard | Controller | Actions |
|---|---|---|---|
| Move | WASD / arrows | Left stick | `move_left`, `move_right`, `move_up`, `move_down` |
| Truque | Space | A | `ability` |
| Badalada | Shift | X | `offering` |
| Previous / next formation | Q / E | LB / RB | `formation_prev`, `formation_next` |
| Level-up choice | 1 / 2 / 3 or mouse | D-pad + A | `choice_1`, `choice_2`, `choice_3` |
| Pause | Esc | Start | `pause` |
| Photo mode (Steam only, map now) | F | Select | `photo_mode` |

Gameplay code reads only these actions. Every menu must be fully usable with a controller (focus navigation).

## 13. Debug (debug builds only, `OS.is_debug_build()`)

| Key | Function |
|---|---|
| F1 | Toggle overlay: FPS, frame time, crowd simulation time (ms), ally/enemy counts |
| F2 | Skip to the next wave |
| F3 | +100 Luz |
| F4 | Spawn 100 allies + 100 enemies |
| F5 | Guardian invincible (toggle) |
| F6 | Reset the progress in the save (everything locked again); also a button in the title menu |
| F7 | Unlock everything in the save (counts from the next run on); also a button in the title menu |
| F8 | Bring an Elite Dourada now |
| F9 | Start the benchmark scene from inside the game (needed to benchmark the Web build); after its result, Space / A / a touch runs the 6 worst-case scenarios of 12 s and shows a table |

## 14. Commands

Fill in exact, working commands in Etapa 1 and keep them current. Scripts live in `tools/` as bash scripts (Claude Code on Windows runs them through Git Bash); each reads `GODOT_PATH` from `tools/godot_path.txt` (the `GODOT_PATH` environment variable overrides it) and refuses to run if `--version` is not exactly `GODOT_VERSION`.

Working commands (run from the project root):
- `tools/validate.sh` → import (`--headless --import`), load every `.gd`/`.tscn`/`.tres` (`tools/check_project.gd`), run the title screen and the game scene 300 frames each (`--headless --quit-after 300`, `--no-save`), then scan the output.
- `tools/test.sh [--jobs=N] [test_file.gd ...]` → `--headless --fixed-fps 60 res://tests/test_runner.tscn -- --files=...`, one process per test file, several at a time; passes only if the runner prints `TESTES OK` and the output has no error/warning.
- `tools/benchmark.sh` → windowed run of `res://scenes/benchmark/benchmark.tscn` (120 allies + 250 enemies, 30 s, vsync off), prints a `BENCHMARK_RESULT` line, appends to `benchmark/history.csv` and exits non-zero below target (avg ≥ 60 FPS, min ≥ 50 FPS, crowd ≤ 6 ms). `--sim-only` checks only the crowd time (no real GPU, e.g. the cloud; on Linux without a display it uses `xvfb-run`), `--headless` runs with no window at all (implies `--sim-only`), `--duration=S` changes the length. Crowd time = simulation + MultiMesh buffer write.
- `tools/seeds.sh [--waves=N] [--jobs=N] [--out=DIR] [seed ...]` → runs the test robot without invincibility on several seeds in parallel (default 1–10) and prints how many passed wave 5. The balance goal since Etapa 8 (coordinator): `--waves=15 --autoplay-still` dies by wave 6 in 8 of 10 seeds or more; `--waves=15 --autoplay-dodge` reaches wave 10 in 7 or more and wins 3 to 5.
- `tools/robots.sh [--mode=still|dodge|both] [--jobs=N] [--out=DIR] [seed ...]` → the two robots of the balance goal of Etapa 8 on 10 seeds (still / dodging), with a table and the totals of the goal. About 5 minutes; to keep editing meanwhile, run it on a copy with `--project=DIR`.
- `python3 tools/paths.py [--paths=armas,fogo,random] [--seeds=1001-1040] [--night=1] [--jobs=4] [--out=DIR] [--project=DIR] [--detail]` → the robot that dodges plays with the choices of each path and at random; one line per path (victories, damage shares, purchases). Goals: Night 1, random ≤ 15 % and each path 30–60 %; Night 5, the best path ≤ 15 %. Runs already in DIR are not played again; a run that closed by itself leaves a `[paths]` line in its log. Tune with a few seeds, freeze the numbers and commit, then prove them once with seeds never used (last proof: 3001-3040); never repeat a proof with other seeds until it passes.
- `python3 tools/paths.py --paths=comum,general,furada,bebe,random` → the same robot with the good choices of each sock (`BuildPilot.SOCKS`); `random` draws the sock too. Goals of the characters stage, Night 1: each sock 30–60 %, random ≤ 15 %.
- `tools/build_brand.sh` → rebuilds the icon and the loading picture.
- `tools/export.sh windows|web [release|debug]` → `--export-release`/`--export-debug` with the presets; release builds have no debug keys.
- `tools/install_godot_linux.sh` → downloads Godot 4.8 stable for Linux into `/opt/godot` and checks its SHA-512 (cloud sessions only).
- `tools/install_export_templates_linux.sh` → downloads the Godot 4.8 stable export templates into `~/.local/share/godot/export_templates/4.8.stable` and checks their SHA-512 (cloud sessions only).
- Test robot: `"$GODOT" --headless --fixed-fps 60 --path . res://scenes/main/main.tscn -- --autoplay --autoplay-waves=9 --seed=123` (also `--autoplay-invincible`, `--autoplay-still`, `--autoplay-dodge` (reads the marks and gets out of them, with a human reaction time; prints `[hit]` lines and `[bot] hits` totals), `--autoplay-seconds=S`, `--autoplay-menu-delay=S`, `--autoplay-report=S` (status line every S seconds), `--autoplay-skip-to=N` (F2 until wave N), `--autoplay-force=N` (after the skip, adds a mixed horde up to N Legion Force), `--autoplay-level=N` (starts with the cards of N levels), `--autoplay-perf` (`PERF` lines at the end), `--path=ID` (shops and picks cards like a player of that path, or `random`), `--night=N` and `--weapon=ID` (what the menus choose), `--autoplay-end=S` (after the run, S seconds of the result screen and then the Card, for videos), `--guardian=jaci` (plays with that guardian, debug builds; also for the picture tool and `tools/robots.sh`), `--autoplay-digest` (a line with a summary of the state at each report: two versions of the game with the same lines played the same run), `--autoplay-unlocks` (everything of the Caderno unlocked; without it the robot plays like a new player), `--autoplay-title=S` (with `title.tscn`: the robot opens the run through the menus after S seconds, for videos), `--telemetry=DIR` (writes the CSV of the run in DIR)). `--autoplay-blind` (headless only: skips everything that is only seen, about 25 % less CPU, same run tick by tick; `tools/paths.py`, `seeds.sh` and `robots.sh` always use it). `--film` (`FilmCut`: draws only the pieces of the run that go into the video and prints their frames in `[film]` lines; cut them with ffmpeg). Video: add `--write-movie file.avi --fixed-fps 30` under `xvfb-run` with `--rendering-driver opengl3 --audio-driver Dummy`, then convert with ffmpeg.
- `tools/benchmark.sh` also records the Godot performance monitors (CPU per frame = TIME_PROCESS + TIME_PHYSICS_PROCESS, draw calls, primitives) and reports the coordinator's budget (CPU ≤ 8 ms, draw calls ≤ 100, triangles ≤ 500 k). In the cloud, read the CPU from `--headless` (under Xvfb it includes software rendering) and draw calls / triangles from `--sim-only` (they are 0 headless).
- `tools/benchmark.sh --purify` → also forces an Onda de Purificação every 2 s (benchmark option `--purify-every=S`: the enemy nearest to the Guardian becomes an elite and dies) and prints `PERF purification … min_fps=…` for the second after each wave. Combine with `--headless` / `--sim-only`.
- `tools/benchmark.sh --scenario=wave14|final|chain|chimes|relics|replay` → one worst case (wave 14 with 2 elites; the second phase of the Cuca; chained purifications; the Badaladas one after the other; Lua Cheia + Fogo-Fátuo; the replay). `--all` runs the normal battle and the six, and prints a table. Combine with `--headless`, `--sim-only`, `--quality=low`, `--duration=S`.
- `tools/benchmark.sh --final` → final battle: the Cuca fighting with 150 bodies of mirror army inside the 250 enemies, and one Badalada after the other. Combine with `--headless` / `--sim-only`.
- `tools/benchmark.sh --replay` → records the best moment during the first half and plays it in the second one, like on the result screen (`PERF replay` line: capture, memory, playback, triangles).
- `tools/benchmark.sh --quality=low` → the Low quality (the default of the tool is High). Checks the peak of triangles of each one.
- `tools/benchmark.sh --allies=150` → the full horde of the General (combine with `--final`).
- `tools/benchmark.sh --weapons` → six weapons at level IV in hand (combine with `--scenario=final`): the worst case of the arsenal.
- `tools/benchmark.sh --no-outline` → the units without their outline, to measure what the outline costs.
- `tools/build_models.sh` → rebuilds every mesh in `assets/models/` from primitives (deterministic; run it after changing `scripts/art/`, then commit the `.res` files).
- `python3 tools/generate_ground.py` → paints the textures of the ground (needs numpy and Pillow; deterministic); `python3 tools/generate_icons.py [--sheet F.png]` → the icons (the sheet needs cairosvg).
- `tools/screenshots.sh DIR [--wave=8 --allies=100 --enemies=150 --force=N --boss --mirror --offering=onca --times=1,3 --at=x,z --clean]` → pictures of the real game (Xvfb in the cloud); without options, waves 1, 8 and 15 in parallel. `--threats` starts the marked attacks, hunters and first event of the wave; `--touch`, `--quality=low`, `--toast=KEY`, `--pause` show the phone layout, the Low quality, a message and the pause menu; `--altars`, `--golden`, `--curse`, `--shop` show the altars, an Elite Dourada, the Maldição da Cuca and the shop; `--purify`, `--evolve` and `--weapons=all` (or ids) show the Onda de Purificação, an evolution and the weapons at their last level; `--say=N`, `--sunrise`, `--prank`, `--cards` show a line of the Cuca, the sunrise, the prank of the Saci and a level-up; `--title`, `--legends=N`, `--end`, `--looks` show the title menu (with the code screen), the Caderno, the result screen (replay and Card, which are also saved in DIR) and the special looks (`SHOT_SIZE=1600x740` for a phone).
- `python3 tools/generate_sfx.py` → regenerates the placeholder sounds in `assets/audio/sfx/` (needs numpy; deterministic).
- `tools/package_web.sh [release|debug] [name.zip]` → `export.sh web release` (or `debug`, which keeps F1–F9 for the Web benchmark and adds `-debug` to the default name), then zips `builds/web/` (index.html at the root) into `releases/folkhorde-web-etapaNN.zip` for itch.io.
- Tests: files `tests/test_*.gd` extending `UnitTest` (`tests/unit_test.gd`); every `test_*` method is a test and may `await`.

- **Validate:** `tools/validate.sh` → imports the project headless (`--headless --editor --quit`, or `--import` if supported), then runs the main scene headless for a few hundred frames (`--headless --quit-after N`), and exits non-zero if the output contains `ERROR`, `SCRIPT ERROR`, `Parse Error` or any `WARNING` not listed in `tools/known_warnings.txt` (which must stay empty unless Diogo approves an entry).
- **Tests:** `tools/test.sh` → runs `res://tests/test_runner.tscn` headless. Small self-written test runner (no addon). Tests cover pure logic: XP curve, fusion rules, shop pricing and reroll costs, card-draw rules, tribe thresholds, seed determinism, challenge-code encode/decode, save/load round trip.
- **Benchmark:** `tools/benchmark.sh` → runs `res://scenes/benchmark/benchmark.tscn` **windowed (not headless, so rendering is measured)**, vsync off, 120 allies + 250 enemies fighting for 30 s. Prints and appends to `benchmark/history.csv`: date, stage, commit, avg FPS, min FPS (after a 2 s warm-up), 1% low, avg and max frame time (ms), avg crowd simulation time (ms).
- **Export:** `tools/export.sh windows|web` → uses the presets in `export_presets.cfg`, writes to `builds/` (git-ignored).

- **Balance tests and delivery (rule of the coordinator, 2026-12-24):**
  1. Tuning rounds use 8 to 12 seeds. The proof with 40 new seeds is made once only, at the end.
  2. The robots of the balance play with `--autoplay-blind` (headless, nothing is drawn, same run).
  3. Because nobody sees those runs, before every delivery `tools/playthrough.sh` plays one whole run **on the screen** for each sock, through the clothesline, the shop and the cards like a player. The four logs must end with no error and no warning.
  4. No other test is added on top of these.
- `--trick=ID`, `--chime=ID` (robot and pictures: which powers; without them the robot takes the good ones of its path) and `--no-powers` (neither of them). `python3 tools/paths.py --no-powers` plays the same seeds without Truque and Badalada (logs with `_sem` in the same `--out`); its table has the columns truq%, badal% and libert (shares of the damage and of the toys set free).
- `tools/film_powers.sh DIR shots` → one picture of each Truque and Badalada; `tools/film_powers.sh DIR film OUT.mp4` → one clip of each, joined.
- `--no-sewing` (robot and `tools/paths.py`): never uses the Mesa de Costura; columns `remen%` and `r/turma` (share of the Remendados in the damage of the crew; goal 20–35 %). `PATCHWORKS=1 tools/film_powers.sh DIR shots|film OUT.mp4`: the first guided sewing and the 7 Remendados. `tools/screenshots.sh`: `--shop --sewing=guide|table|new|show`, `--legends=N --recipes=N`.
- `tools/film_weapons.sh DIR --set=tesoura:4,geleca:2 [--set=...] [--moments=0.1,0.4] [--allies=N --enemies=N --guardian=jaci --part=onca --quality=low --panel]` → pictures of the weapons attacking in the real game, a set per picture (`SHOT_SIZE=844x390` = a phone); `FILM=OUT.mp4 tools/film_weapons.sh DIR --seconds=2.5 --set=...` → one clip with sound.
- `tools/playthrough.sh [--out=DIR] [--seed=N] [sock ...]` → that last check (the four socks in parallel; the robot is invincible so that every run reaches wave 15; `--seconds=N` only to try the script).
- **The human robot (coordinator, 2026-12-24):** every balance measurement uses `--autoplay-dodge` as it is now (`DodgePilot`): 0.3 s of reaction, one attack in five missed. `tools/paths.py` also takes `random_comum|general|furada|bebe` (choices by lot, always that sock). The final balance is Part 3 of the "Grande Atualização".
- **Long jobs (no waste of time or tokens):** record videos after the robots, never at the same time (the software renderer takes the cores); put the slow steps of the end of a stage (proof, videos, validate, tests, benchmarks, export) in one background script that writes one summary, and read only the summary; a proof that stops goes on where it was, with the same `--out`.

## 15. Performance targets

- Windows build: benchmark **avg ≥ 60 FPS and min ≥ 50 FPS** (vsync off). Crowd simulation ≤ 6 ms per physics frame on average.
- Web build: **≥ 45 FPS** average in the in-game benchmark (F9). If the Web build cannot hold it, lower the caps **only for Web** (Web-specific values in the caps `.tres`).
- These thresholds are the working definition of "passes the benchmark". The coordinator may tighten or relax them.
- **3D safety rule:** if the Etapa 2 benchmark misses the Windows target even after reasonable optimisation within the architecture above, stop, record the numbers and the profiling in `PROGRESSO.md`, and propose to Diogo migrating to 2D (same logic, 2D camera and sprites). Do not keep insisting on 3D.
- Web export: **threads disabled** (`variant/thread_support=false`) so it works on itch.io without custom headers.

## 16. Definition of done (every stage)

1. The project opens and runs with no errors and no new warnings (`tools/validate.sh` passes).
2. `tools/test.sh` passes.
3. The benchmark meets the target (from Etapa 2 on).
4. The stage's manual checklist is written in `PROGRESSO.md` for Diogo.
5. Commit created and annotated Git tag `etapa-NN` created (`etapa-01`, `etapa-02`, …).
6. `PROGRESSO.md` updated: what was done, what is missing, known issues, next steps.

## 17. End-of-stage routine (run it every time, in this order)

1. `tools/validate.sh` → fix until clean.
2. `tools/test.sh` → fix until green.
3. `tools/benchmark.sh` (from Etapa 2) → record the numbers; if below target, fix before tagging.
4. Write the stage's manual checklist into `PROGRESSO.md` (PT-BR, checkboxes).
5. Update `PROGRESSO.md` (template below).
6. Commit: `etapa-NN: <short summary in English>`.
7. Tag: `git tag -a etapa-NN -m "Etapa NN: <summary>"`. If the tag already exists because the stage was reopened, use `etapa-NN-fix1`, `etapa-NN-fix2`… and never move or delete an existing tag.
8. If a Git remote exists, push the branch and tags (`git push && git push --tags`).
9. Final message to Diogo in PT-BR: what was built, benchmark numbers, how to run the game, the checklist to follow, known issues, and anything he must do himself.

If any done criterion fails, do **not** create the tag. Explain in PT-BR what is failing and what you suggest.

## 18. PROGRESSO.md template

```
# PROGRESSO — Folkhorde
## Etapa atual: N — <nome> (status: em andamento | pronta | bloqueada)
## Histórico de etapas (uma linha por etapa: data, tag, resumo)
## O que foi feito nesta etapa
## Checklist manual da Etapa N (para o Diogo testar)
- [ ] ...
## Benchmark (últimos resultados: Windows e, a partir da Etapa 4, Web)
## O que falta / pendências
## Problemas conhecidos
## Avaliação de cortes (a partir da Etapa 4, seção 13; só recomendar, nunca cortar sozinho)
## Próximos passos
## Decisões e desvios do documento de design (com motivo)
## Resumo para o coordenador (3 a 5 linhas, PT-BR: o que ficou pronto, benchmark, problemas, decisões pendentes)
```

## 18b. Ask Diogo before

You may do without asking: create and edit project files, refactor your own code, run Godot, tests and the benchmark, commit, and create the stage tag when all criteria pass.

Ask Diogo first before: changing the Godot version or renderer; migrating to 2D; installing addons or plugins; deleting files you did not create in this stage; rewriting Git history or touching existing tags; creating a remote repository or publishing anything; cutting a scope item (you recommend, Diogo and the coordinator decide); changing a design rule (balance numbers only when the stage prompt asks, as in Etapa 11).

## 19. Scope discipline

- Build only what the current stage asks for. When something from a later stage is needed, build the smallest stub and note it.
- **Simple shapes only (cubes, capsules, cylinders) until Etapa 7.** The mechanic must be fun before any art.
- Juice basics (flash, shake, slow motion, floating numbers) start in Etapa 5, not at the end.
- **Feature freeze after Etapa 9.** Etapas 10–12 add audio, menus, translation, balance and fixes only.
- Cut order (section 13) is evaluated from Etapa 4 on. You may **recommend** cuts in `PROGRESSO.md`; never cut a feature without Diogo's approval.
- Never change a design value without recording it under "Decisões e desvios" with the reason.
- Code must be organised and expandable for a future Steam release: small focused scripts, data-driven content, no copy-paste of unit or relic logic.

## 20. Git

- Repository initialised in Etapa 1 with a Godot `.gitignore` (`.godot/`, `builds/`, `*.tmp`, `user://` artifacts are never committed). Commit `export_presets.cfg` (it contains no secrets as long as no signing keys are configured).
- Work on `main`. Small commits during the stage are fine; the stage ends with the tagged commit.
- Never rewrite published history, never delete tags.
