# Folkhorde: como usar o CLAUDE.md e os prompts das etapas

## Preparação (uma vez só)
1. Crie uma pasta vazia para o projeto (ex.: `Folkhorde/`).
2. Coloque o `CLAUDE.md` na raiz dessa pasta.
3. Crie a pasta `docs/` e coloque o documento de design com o nome `docs/Folkhorde_Design_v3.1.pdf` (se você tiver só o arquivo .md, use `docs/Folkhorde_Design_v3.1.md`).
4. Abra o Claude Code nessa pasta. Modelo sugerido: Opus 5.5 com esforço alto (high); use xhigh só em bugs difíceis.

## Ciclo de cada etapa
1. Cole no Claude Code o conteúdo do arquivo `prompts/Etapa-NN.md` (se o coordenador mandou uma correção, cole a correção antes ou junto).
2. O Claude Code constrói, valida, roda o benchmark, faz commit, cria a tag `etapa-NN` e atualiza o `PROGRESSO.md`.
3. Siga o checklist manual que ele escreveu no `PROGRESSO.md` e anote o que achou.
4. Leve ao coordenador: o `PROGRESSO.md`, o resultado do benchmark e suas impressões.
5. Quando todos os critérios de pronto estiverem cumpridos, passe para a próxima etapa, no seu ritmo. Etapa não é data.

## Etapas
| Etapa | Foco | Playtest |
|---|---|---|
| 1 | Projeto, Guardião andando, debug, exportação Windows | |
| 2 | Motor de multidão, conversão, benchmark (decide 3D ou 2D) | |
| 3 | Combate, horda como vida, Fúria, Força da Legião, zoom | 1º |
| 4 | Ondas, fusão, formações, loja, subir de nível, teste Web | |
| 5 | Elites, Onda de Purificação, juice, Lobisomem | |
| 6 | MARCO: jogo completo da onda 1 à 15 | 2º |
| 7 | Arte low-poly, shaders, arena, luz noite → amanhecer | |
| 8 | Relíquias, evoluções, altares, eventos raros, Caderno, save | |
| 9 | Cuca completa, Card da Partida, Desafio Diário, replay (congela funcionalidades) | |
| 10 | Música, menus, opções, PT/EN | |
| 11 | Balanceamento, desempenho no pior caso, correções | 3º |
| 12 | Só bugs, exportação final, itch.io | |

## Se algo der errado
- Toda etapa tem uma tag Git. Para voltar ao estado de uma etapa, peça ao Claude Code: "volte o projeto para a tag etapa-NN numa branch nova".
- Se o benchmark da Etapa 2 não bater a meta, o Claude Code vai parar e propor migrar para 2D. Decida com o coordenador.
