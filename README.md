# Meia-Noite (*Sock O'Clock*)

Meia-Noite é um roguelite de sobrevivência em 3D low-poly. É meia-noite no quarto, e a **Marionetista** controla os brinquedos com fios roxos. Você é uma **meia**, a única sem fio. Quem cai dentro da sua luz tem o fio cortado e vira seu amigo, e a turma cresce até enfrentar a dona de todos os fios antes de o sol nascer.

O projeto nasceu com o nome **Folkhorde** e outro tema. O nome da pasta, do repositório e os nomes internos dos arquivos (`sapo`, `cuca`, `ibere`…) continuam os antigos, para não quebrar nada. O nome que aparece no jogo fica **num lugar só**: a linha `GAME_TITLE` de `translations/strings.csv`. Depois de mudar, rode `python3 tools/game_name.py apply` (a exportação também faz isso sozinha).

## Versão da Godot (fixa)

- **Godot 4.8 estável, versão padrão (não .NET)**. A versão exata é `4.8.stable.official.6b1d9928d`.
- Renderizador: **Compatibility** (`gl_compatibility`) em todas as plataformas.
- Caminho usado pelos scripts: `tools/godot_path.txt` (primeira linha). Também dá para usar a variável de ambiente `GODOT_PATH`.
  - Nuvem (Linux, sem tela): `/opt/godot/Godot_v4.8-stable_linux.x86_64`. Se a sessão for nova e a Godot não estiver lá, rode `tools/install_godot_linux.sh`.
  - Windows (computador do Diogo): **pendente**. Use o executável `Godot_v4.8-stable_win64_console.exe` (o "console", para os scripts verem as mensagens da Godot) e coloque o caminho dele em `tools/godot_path.txt`.
- Os scripts se recusam a rodar com qualquer outra versão.

## Como abrir o projeto (Windows)

1. Baixe a Godot 4.8 estável (versão padrão, "Standard", não a .NET) no site oficial godotengine.org e descompacte numa pasta, por exemplo `C:\Godot\`.
2. Abra `Godot_v4.8-stable_win64.exe`.
3. Na lista de projetos, clique em **Importar**, escolha o arquivo `project.godot` desta pasta e clique em **Abrir e editar**.
4. Na primeira abertura, a Godot importa os arquivos (alguns segundos). O painel **Saída**, embaixo, não deve mostrar nenhuma mensagem vermelha.
5. Para jogar, clique no botão ▶ (**Executar projeto**), no canto superior direito, ou aperte F5.

## Comandos (rodar na pasta do projeto; no Windows, pelo Git Bash)

| Comando | O que faz |
|---|---|
| `tools/validate.sh` | Importa o projeto, carrega todos os scripts e recursos e roda o menu inicial e a partida por 300 frames cada, sem janela. Falha com qualquer erro ou aviso. |
| `tools/test.sh` | Roda os testes automáticos (`tests/test_runner.tscn`), sem janela. |
| `tools/benchmark.sh` | Teste de desempenho: abre uma janela com 120 aliados e 250 inimigos lutando por 30 s, mostra FPS médio/mínimo e o tempo da multidão, grava uma linha em `benchmark/history.csv`. Falha se ficar abaixo da meta (60 FPS médio, 50 mínimo, multidão até 6 ms). |
| `tools/benchmark.sh --sim-only` | Igual, mas só confere o tempo da multidão (para máquinas sem placa de vídeo, como a nuvem). `--headless` roda sem janela nenhuma. |
| `tools/benchmark.sh --purify` | Igual, mas a cada 2 s uma elite cai e dispara a Tesourada completa (câmera lenta, flash, partículas, som). Mostra o FPS no segundo depois de cada onda (linha `PERF purification`). Junta com `--sim-only` ou `--headless`. |
| `tools/benchmark.sh --final` | A batalha final: a Marionetista, 150 corpos do exército espelho dentro dos 250 inimigos e um Grande Show a cada 2 s. Junta com `--sim-only` ou `--headless`. |
| `tools/benchmark.sh --replay` | Grava o melhor momento na primeira metade e passa o replay na segunda, como na tela de resultado (linha `PERF replay`: memória, tempo e triângulos). |
| `tools/benchmark.sh --no-outline` | Igual, mas com as unidades sem contorno: serve para medir quanto o contorno custa no seu computador. |
| `tools/benchmark.sh --quality=low` | Igual, na qualidade Baixa (a do celular). |
| `tools/build_models.sh` | Constrói de novo todos os modelos 3D em `assets/models/` a partir de formas simples (sai sempre igual). |
| `tools/build_brand.sh` | Faz de novo o ícone do jogo e a tela de carregamento. |
| `python3 tools/generate_icons.py` | Desenha de novo os ícones (sai sempre igual). |
| `tools/screenshots.sh PASTA` | Tira fotos do jogo de verdade nas ondas 1, 8 e 15 (para conferir a legibilidade). |
| `python3 tools/paths.py` | Prova de que as escolhas importam: o robô que desvia joga com as escolhas de cada caminho e ao acaso, e a tabela mostra quem vence. `--paths=comum,general,furada,bebe,random` compara as quatro meias; `--paths=`, `--seeds=1001-1010`, `--night=5`. |
| `tools/robots.sh` | Os dois robôs da meta de dificuldade (um parado, outro que desvia), 10 sementes cada, sem invencibilidade, com a tabela no fim. Leva uns 5 minutos. `--mode=still` ou `--mode=dodge` roda só um. |
| `tools/seeds.sh` | Robô sem invencibilidade em 10 sementes (várias ao mesmo tempo); mostra quantas passam da onda 5. `--waves=15` joga a partida inteira. |
| `tools/playthrough.sh` | Última conferência antes de entregar: uma partida inteira com tela para cada meia, passando pelo varal, pela loja e pelas cartas. Falha com qualquer erro ou aviso. |
| `tools/export.sh windows` | Exporta o `.exe` em `builds/windows/` (precisa dos modelos de exportação da Godot 4.8). |
| `tools/export.sh web` | Exporta `builds/web/index.html` (sem threads, para o itch.io). |
| `tools/export.sh windows debug` | Igual, mas build de debug (com as teclas F1 a F9). |
| `tools/package_web.sh` | Exporta a versão Web (release) e gera `releases/meia-noite-web-etapaNN.zip`, pronto para o itch.io (o zip não vai para o Git). `tools/package_web.sh debug` gera `meia-noite-web-etapaNN-debug.zip`, com as teclas de debug (F9 = benchmark Web). |
| `godot --path . res://scenes/main/main.tscn -- --autoplay` | Robô de teste (só build de debug): joga sozinho, escolhe cartas, compra na loja e troca de formação. Opções: `--autoplay-waves=9` (para depois da onda 9), `--autoplay-seconds=S`, `--autoplay-invincible`, `--autoplay-still` (fica parado), `--autoplay-dodge` (desvia das marcas), `--guardian=jaci` (joga com a Meia Furada), `--autoplay-unlocks` (tudo do Álbum liberado), `--autoplay-menu-delay=S` (espera nas telas, para vídeo), `--autoplay-report=S` (relatório a cada S segundos), `--autoplay-skip-to=N` (pula até a onda N), `--autoplay-force=N` (depois do pulo, completa a horda até N de Força), `--autoplay-perf` (tempos por sistema no fim), `--seed=N`. Some `--headless --fixed-fps 60` antes de `--path` para rodar rápido sem janela. |
| `python3 tools/generate_sfx.py` | Gera de novo os sons (precisa do numpy). |
| `python3 tools/generate_music.py` | Gera de novo a música em cerca de 1 minuto (precisa de `pip install numpy scipy soundfile` e de internet, para baixar as notas dos instrumentos). |
| `python3 tools/game_name.py apply` | Copia o nome do jogo da linha `GAME_TITLE` para o projeto e a exportação. |
| `tools/install_godot_linux.sh` | Só na nuvem/Linux: baixa a Godot 4.8 e confere o SHA-512. |
| `tools/install_export_templates_linux.sh` | Só na nuvem/Linux: baixa os modelos de exportação da Godot 4.8 e confere o SHA-512. |

## Controles

| Ação | Teclado | Controle |
|---|---|---|
| Mover | WASD / setas | Analógico esquerdo |
| Habilidade da meia | Espaço | A |
| Grande Show | Shift | X |
| Formação anterior / próxima | Q / E | LB / RB |
| Escolha ao subir de nível | 1 / 2 / 3 ou mouse | Direcional (esquerda / cima / direita) + A |
| Pausa | Esc | Start |
| Modo foto (só na versão Steam) | F | Select |

Movimento, formações (Q / E, a partir da onda 4) e as escolhas de carta (1 / 2 / 3) já funcionam; as armas atacam sozinhas. **Espaço / A** usa a habilidade da meia e **Shift / X** faz o Grande Show (a partir da onda 6). **Esc / Start** abre o menu de pausa. O modo foto fica para a versão Steam. Na loja e nas cartas, o controle usa o direcional para mudar o foco e A para confirmar.

**Celular e tablet:** quando o jogo detecta tela de toque, aparecem um joystick no lado esquerdo (encoste o dedo em qualquer lugar da metade esquerda e arraste) e botões no canto direito: habilidade, Grande Show, Formação e Pausa. A interface fica um pouco maior. Sem tela de toque eles não aparecem e não mudam nada no teclado nem no controle. O contador de FPS liga em **Opções**.

## Como jogar

- O jogo abre no **menu inicial**: Jogar, Desafio Diário, Código de Desafio, Álbum de Figurinhas, Opções e Sair.
- **Antes da partida** você escolhe a meia, a **arma inicial** entre 3 e a **Noite**. A **Meia Comum** é a líder: turma enorme e 3 armas. A **Meia Furada** é a valentona: 6 armas e uma turma pequena. A General e a De Bebê aparecem como "em breve".
- São **15 ondas**, de 20 a 60 segundos. Entre uma e outra abre a **Loja**.
- Brinquedo derrotado **dentro do círculo de luz** tem o fio cortado e vira aliado. **Fora dele**, deixa **Retalhos**, o dinheiro do jogo: passe perto e eles vêm até você.
- Inimigo é **roxo e tem fio**; aliado tem as **cores de verdade** e contorno dourado, sem fio. Veterano (três iguais costurados em um) é maior.
- A cada nível, escolha 1 de 3 cartas: **Costuras** (4 espaços, podem mudar regras) ou **atributos**.
- **Armas** (níveis 1 a 4): Estilingue de Botões, Régua de Madeira, Chocalho e outras. Duas iguais do mesmo nível se **combinam**.
- Na **Loja**, do cofrinho rabugento: armas, **Achados** (40), **Pôsteres** e **Treinar**. Toque para ler, veja **antes → depois** e só então compre. As **bolinhas coloridas** das cartas mostram os caminhos que a compra ajuda; a legenda está na própria loja.
- A partir da **onda 4**: formações Escudo, Investida e Caçada (Q / E). Com 3, 9 e 27 de Força de um tipo de brinquedo, ele ganha bônus.
- **Espaço**: o **Chulé** da Comum ou o **Assobio** da Furada. **Shift** (onda 6 em diante): o **Grande Show** do brinquedo mais numeroso.
- **Marcas vermelhas no chão são golpes que a turma não segura.** Saia de cima antes de encherem. Os **caçadores** perseguem só você.
- **Brinquedos gigantes** soltam a **Tesourada** ao cair: muitos fios cortados de uma vez, às vezes em cadeia.
- Da onda 2 em diante, fique dentro do círculo dos objetos com feixe de luz (abajur, tambor, presente, carretel) para ativar.
- **Chefes:** Urso Rasgado (onda 5), Trem Elétrico (10) e a Marionetista (15). Quebre as **caixas-surpresa** dela para libertar o exército espelho. Vencer traz o sol pela janela.
- **5 Noites**: vencer uma abre a próxima, com uma regra nova somada às anteriores. A última é a **Insônia**.
- **No fim da partida** passa o replay do melhor momento, e o **Card da Partida** salva uma imagem em 16:9 ou 9:16.
- **Código de Desafio** (palavra e número): repete a mesma partida. Os códigos antigos continuam valendo.
- **Álbum de Figurinhas**: 12 desafios que liberam conteúdo. Tudo fica salvo, junto com os recordes. Os progressos de antes da troca de tema continuam valendo.
- Roteiro do playtest: `PLAYTEST.md`.

## Teclas de debug (só em builds de debug: no editor ou com `export.sh ... debug`)

| Tecla | Função |
|---|---|
| F1 | Mostra/esconde o painel: FPS, tempo de frame, tempo da simulação da multidão, aliados/inimigos |
| F2 | Termina a onda atual (abre a loja e depois vem a próxima onda) |
| F3 | +100 Retalhos |
| F4 | Cria 100 aliados + 100 inimigos (sem passar dos limites de 120 aliados e 250 inimigos) |
| F5 | A meia não morre: leva golpes, mas a vida não cai abaixo de 1 (liga/desliga) |
| F6 | Zera o progresso salvo (tudo bloqueado de novo) |
| F7 | Libera tudo no Álbum (vale a partir da próxima partida) |
| F8 | Chama um brinquedo gigante dourado |
| F9 | Abre a cena de benchmark (30 s; mostra o resultado na tela). Depois, **Espaço** (A no controle, toque no celular) passa pelos 6 piores momentos do jogo; Esc volta ao jogo |

## Organização

- `CLAUDE.md`: regras fixas do projeto (para o Claude Code).
- `PROGRESSO.md`: andamento de cada etapa e checklist de testes.
- `PLAYTEST.md`: roteiro e perguntas do playtest.
- `CREDITS.md`: créditos e licenças (modelos, sons, motor).
- `docs/`: documento de design e prompts das etapas (`docs/prompts/`).
- `scenes/`, `scripts/`, `data/`, `assets/`, `translations/`, `tests/`: o jogo.
- `tools/`: scripts de validação, testes, benchmark e exportação.
