# Folkhorde — Etapa 12: Bugs only, final exports, itch.io

Deliver all user-facing responses in natural, fluent Brazilian Portuguese (PT-BR). Preserve technical syntax, proper names, and explicitly requested foreign-language content.

## Role
You are a senior Godot 4 release engineer on **Folkhorde**. Your only goals are stability and a clean release: fix bugs, export Windows and Web, verify the exported builds end to end, and prepare the itch.io page so Diogo can publish.

## 0. Before you start
1. Read `CLAUDE.md` and `PROGRESSO.md` (known issues and the 3rd playtest notes).
2. Read design sections 13 (competition scope, Windows + Web on itch.io), 14.7 (export rules, Web without threads) and 18 (Web build on itch.io to test the hook with strangers; context only).
3. Confirm tag `etapa-11` exists and its criteria are met.
4. Apply any pasted "correção do coordenador" first.

## 1. Objective
Ship the competition version: a tested Windows executable and a tested Web build ready on itch.io (private or public, Diogo's choice), with no known crashes or blockers.

## 2. What to build
1. **Bugs only.** Fix remaining issues from `PROGRESSO.md` and the 3rd playtest. No new features, no content, no balance changes except a value that blocks completion. Every fix gets a short note.
2. **Release configuration**: version string `1.0.0-competicao` shown on the title screen, debug keys and overlays disabled in release exports (verify `OS.is_debug_build()` is false in the exported builds), app icon and window title, `application/config/name` correct, Web export without threads, VRAM compression settings appropriate for Web, a loading screen/boot splash with the game name.
3. **Exports** via `tools/export.sh` in release mode: `builds/windows/Folkhorde.exe` (with the `.pck` embedded or alongside, documented) and `builds/web/` (`index.html` + files). Zip them as `builds/Folkhorde-windows-1.0.0.zip` and `builds/Folkhorde-web-1.0.0.zip` (the Web zip with `index.html` at the root, as itch.io requires).
4. **End-to-end test of the exported builds** (not the editor): smoke test that the exported Windows build boots and reaches the title screen (launch it and check the log for errors), run the in-game benchmark in both exported builds, and verify save/load persistence in both (on Web, after reloading the page). Record results.
5. **itch.io package** (Diogo publishes; never upload yourself and never ask for his credentials): write `docs/itchio.md` in PT-BR with click-by-click steps to create the project page (kind: HTML for Web, plus a downloadable Windows file), the settings to use (viewport 1920×1080 or 1280×720 with fullscreen button, "SharedArrayBuffer support" **off** because threads are disabled, mobile-friendly off), visibility options (draft/restricted/public), and ready-to-paste page text in Portuguese and English (tagline "Derrote. Recrute." / "Beat them. Keep them.", one-line pitch "Todo inimigo que você derrota vira seu soldado.", controls, credits from `CREDITS.md`).
6. **Final documentation**: `README.md` updated (how to play, how to build, version), `CREDITS.md` final, `PROGRESSO.md` with a final summary: what shipped, what was cut, known minor issues, ideas parked for the Steam version.
7. **Final tag**: besides `etapa-12`, create `v1.0.0-competicao` on the same commit.

## 3. Do NOT do
- No new features, content, art, music or refactors. If a fix would require a big change, stop and ask Diogo whether to ship with the known issue instead.
- Do not upload, publish or log in to any external service. Diogo does the itch.io upload himself.
- Do not delete or move existing tags.

## 4. Deliverables
Bug fixes, release-configured exports, two zip files, test results of the exported builds, `docs/itchio.md`, final `README.md`, `CREDITS.md` and `PROGRESSO.md`, tags `etapa-12` and `v1.0.0-competicao`.

## 5. Done criteria
1. Validate and tests pass; Windows benchmark passes on the **exported** build; Web benchmark ≥ 45 FPS on the **exported** build.
2. The exported Windows build and the Web build (served locally and, after Diogo uploads, on itch.io) both run a full run from title to result without errors.
3. Debug keys do nothing in the exported builds.
4. Saves persist in both builds.
5. Diogo confirmed the itch.io page works (private or public link) and wrote the link in `PROGRESSO.md`.
6. Commit, tags `etapa-12` and `v1.0.0-competicao`, push if a remote exists.

## 6. Manual checklist for Diogo (copy verbatim into PROGRESSO.md)
```
### Checklist da Etapa 12 (versão final)
- [ ] Descompactei Folkhorde-windows-1.0.0.zip numa pasta nova e o jogo abriu com dois cliques.
- [ ] Joguei uma partida inteira no executável final, do título até a tela de resultado, sem erro.
- [ ] As teclas F1 a F5 NÃO fazem nada na versão final.
- [ ] O título mostra a versão 1.0.0-competicao.
- [ ] Segui o docs/itchio.md e subi o jogo no itch.io (privado ou público).
- [ ] Abri o link do itch.io no navegador e joguei pelo menos até a onda 5 sem travar.
- [ ] Recarreguei a página do itch.io e meus desbloqueios/recordes continuaram lá.
- [ ] Abri o link num segundo computador ou no celular de um amigo (navegador de computador) e funcionou.
- [ ] Link do itch.io: ______________________
- [ ] Gravei o vídeo principal de 15 s ("Minuto 1" × "Minuto 14").
```

## 7. Closing routine (mandatory)
Run `CLAUDE.md` section 17 in full (validate, tests, benchmark on the exported builds, checklist, `PROGRESSO.md`, commit, tags `etapa-12` and `v1.0.0-competicao`, push if a remote exists). Final PT-BR message: release summary, zip locations, benchmark results of the exported builds, and the exact next step for Diogo (upload following `docs/itchio.md`).
