# Folkhorde: A Noite da Cuca

Folkhorde é um roguelite de sobrevivência em 3D low-poly, inspirado no folclore brasileiro. Você controla um Guardião numa clareira durante a noite. A sua **Aura de Luz** converte os inimigos derrotados em aliados, e a horda cresce até virar uma legião capaz de enfrentar a Cuca antes do amanhecer.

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
| `tools/validate.sh` | Importa o projeto, carrega todos os scripts e recursos e roda a cena principal por 300 frames, sem janela. Falha com qualquer erro ou aviso. |
| `tools/test.sh` | Roda os testes automáticos (`tests/test_runner.tscn`), sem janela. |
| `tools/benchmark.sh` | Teste de desempenho: abre uma janela com 120 aliados e 250 inimigos lutando por 30 s, mostra FPS médio/mínimo e o tempo da multidão, grava uma linha em `benchmark/history.csv`. Falha se ficar abaixo da meta (60 FPS médio, 50 mínimo, multidão até 6 ms). |
| `tools/benchmark.sh --sim-only` | Igual, mas só confere o tempo da multidão (para máquinas sem placa de vídeo, como a nuvem). `--headless` roda sem janela nenhuma. |
| `tools/export.sh windows` | Exporta `builds/windows/Folkhorde.exe` (precisa dos modelos de exportação da Godot 4.8). |
| `tools/export.sh web` | Exporta `builds/web/index.html` (sem threads, para o itch.io). |
| `tools/export.sh windows debug` | Igual, mas build de debug (com as teclas F1 a F9). |
| `tools/package_web.sh` | Exporta a versão Web (release) e gera `releases/folkhorde-web-etapaNN.zip`, pronto para o itch.io (o zip não vai para o Git). |
| `tools/install_godot_linux.sh` | Só na nuvem/Linux: baixa a Godot 4.8 e confere o SHA-512. |
| `tools/install_export_templates_linux.sh` | Só na nuvem/Linux: baixa os modelos de exportação da Godot 4.8 e confere o SHA-512. |

## Controles

| Ação | Teclado | Controle |
|---|---|---|
| Mover | WASD / setas | Analógico esquerdo |
| Habilidade do Guardião | Espaço | A |
| Oferenda | Shift | X |
| Formação anterior / próxima | Q / E | LB / RB |
| Escolha ao subir de nível | 1 / 2 / 3 ou mouse | Direcional (esquerda / cima / direita) + A |
| Pausa | Esc | Start |
| Modo foto (só na versão Steam) | F | Select |

Por enquanto só o movimento faz algo (o Guardião ataca sozinho); as outras ações já estão mapeadas para as próximas etapas.

**Celular e tablet (provisório):** quando o jogo detecta tela de toque, aparecem um joystick no lado esquerdo (encoste o dedo em qualquer lugar da metade esquerda e arraste) e um botão redondo de habilidade no canto direito. A interface fica um pouco maior. Sem tela de toque eles não aparecem e não mudam nada no teclado nem no controle. O contador de FPS fica no canto superior esquerdo.

## Como jogar (Etapa 3)

- A partida começa com 5 Sapos dourados. Inimigo derrotado **dentro do círculo** (Aura de Luz) vira aliado; fora dele, some e dá Luz.
- Inimigo roxo com **contorno dourado** está dentro da aura (vai virar aliado se morrer ali). Aliado é **dourado inteiro**.
- Aliados perto do Guardião (até 3 m) levam os golpes no lugar dele. Sozinho, o Guardião perde vida rápido.
- Depois que a horda chega a **15 aliados** pela primeira vez, a **Fúria** fica disponível: se os aliados caírem para menos de 10, o círculo fica vermelho e o Guardião ganha mais dano, mais velocidade, aura maior e cura a cada conversão. No começo da partida ela está bloqueada.
- O número grande no alto é a **Força da Legião**; a câmera se afasta conforme ela cresce.
- Quando o Guardião morre aparece a tela de **Derrota** com **"Tentar de novo"**. A Saída da Godot mostra uma linha `[run]` com os números da partida.
- Roteiro do playtest: `PLAYTEST.md`.

## Teclas de debug (só em builds de debug: no editor ou com `export.sh ... debug`)

| Tecla | Função |
|---|---|
| F1 | Mostra/esconde o painel: FPS, tempo de frame, tempo da simulação da multidão, aliados/inimigos |
| F2 | Pula para a próxima onda |
| F3 | +100 Luz |
| F4 | Cria 100 aliados + 100 inimigos (sem passar dos limites de 120 aliados e 250 inimigos) |
| F5 | Guardião não morre: leva golpes, mas a vida não cai abaixo de 1 (liga/desliga) |
| F9 | Abre a cena de benchmark (30 s; mostra o resultado na tela; Esc volta ao jogo) |

## Organização

- `CLAUDE.md`: regras fixas do projeto (para o Claude Code).
- `PROGRESSO.md`: andamento de cada etapa e checklist de testes.
- `PLAYTEST.md`: roteiro e perguntas do playtest.
- `docs/`: documento de design e prompts das etapas (`docs/prompts/`).
- `scenes/`, `scripts/`, `data/`, `assets/`, `translations/`, `tests/`: o jogo.
- `tools/`: scripts de validação, testes, benchmark e exportação.
