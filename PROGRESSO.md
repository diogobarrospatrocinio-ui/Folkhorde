# PROGRESSO — Folkhorde

## Etapa atual: 1 — Fundação do projeto, Guardião andando, ferramentas de debug (status: em andamento)

Tudo o que dá para validar sem tela está pronto e passando. Faltam os itens que precisam do computador do Diogo: instalar a Godot 4.8 no Windows, exportar o `.exe`, testar o controle e seguir o checklist. A tag `etapa-01` **ainda não foi criada**, por ordem do coordenador.

## Histórico de etapas (uma linha por etapa: data, tag, resumo)

- 2026-12-21, sem tag (pendente): Etapa 1 feita na nuvem, pelo celular. Projeto, Guardião, câmera, debug, scripts, testes e presets prontos; faltam a exportação Windows e o checklist manual.

## O que foi feito nesta etapa

Trabalho feito numa sessão na nuvem (Linux, sem tela), com a Godot rodando em modo headless.

- **Godot**: baixei a **Godot 4.8 estável, versão padrão (não .NET), Linux x86_64**, do GitHub oficial da Godot, e conferi o SHA-512 com o arquivo oficial `SHA512-SUMS.txt`. Versão exata: **`4.8.stable.official.6b1d9928d`**. Na nuvem ela fica em `/opt/godot/Godot_v4.8-stable_linux.x86_64`. Registrei a versão no `CLAUDE.md`, no `README.md` e em `tools/godot_path.txt`. Numa sessão nova na nuvem, `tools/install_godot_linux.sh` baixa a mesma versão de novo.
- **`project.godot`**: nome "Folkhorde", renderizador **Compatibility** (desktop, mobile e web), cena principal `res://scenes/main/main.tscn`, janela 1920×1080 com stretch `canvas_items`/`expand`, física a 60 Hz, `untyped_declaration` = **Erro**, idioma padrão `pt_BR`.
- **Estrutura de pastas** igual ao `CLAUDE.md` seção 9, com `.gitkeep` nas pastas vazias. Pastas novas, registradas no `CLAUDE.md`: `scripts/gameplay/`, `data/arenas/`, `docs/prompts/` e `docs/screenshots/`.
- **Autoloads**: `GameState` (semente da partida, Luz, invencibilidade, e as streams de RNG `spawn`, `shop`, `cards`, `events`, `combat` e `cosmetic`, com `start_run(seed)`), `EventBus` (todos os sinais da seção 11, tipados, mais `debug_skip_wave_requested`), `SaveSystem` (stub com `user://save.json`), `AudioManager` (stub) e `Settings` (stub com volume, tela cheia, idioma e números de dano).
- **Input Map**: todas as ações da seção 12, com teclado e controle. Analógico esquerdo com zona morta de 0,2. As teclas usam a posição física, então funcionam em teclado ABNT2.
- **Traduções**: `translations/strings.csv` (`keys,pt_BR,en`), registrado no projeto. O painel de debug não é traduzido (marcado como debug).
- **Dados**: `GuardianData` (`scripts/data/guardian_data.gd`) e `data/guardians/ibere.tres` (HP 30, aura 4,0 m, velocidade, aceleração, desaceleração, giro e passiva como placeholders). Também `ArenaData` + `ArenaObstacle` e `data/arenas/arena_default.tres` (arena de 60 m, 6 pedras e 4 troncos guardados como círculos, para a Etapa 2).
- **Arena** (`scenes/arena/arena.tscn`): chão 60×60 verde-azulado escuro, paredes invisíveis mais uma mureta baixa visível na borda, pedras (cilindros de 7 lados) e troncos (caixas compridas), luz direcional azulada **sem sombras** e `WorldEnvironment` noturno.
- **Guardião** (`scenes/main/guardian.tscn`): cápsula clara com um "nariz" dourado que mostra para onde ele olha. Usa `Input.get_vector`, acelera e desacelera suavemente e vira na direção do movimento. Não sai da arena (paredes + limite no código). Círculo dourado da Aura de Luz no chão, com o raio vindo do `GuardianData`.
- **Câmera** (`FollowCamera`): vista de cima inclinada a 55°, segue o Guardião com suavização, tem `zoom_distance` e `target_zoom` (este será controlado pela Força da Legião na Etapa 3).
- **Debug** (`scripts/debug/debug_tools.gd`, só em build de debug): F1 painel (FPS, tempo de frame, contadores provisórios), F2 pedido de "pular onda" no `EventBus`, F3 +100 Luz, F4 mensagem "spawn 100+100 (Etapa 2)", F5 invencibilidade.
- **Scripts em `tools/`**: `validate.sh`, `test.sh`, `benchmark.sh` (avisa "disponível a partir da Etapa 2"), `export.sh`, `install_godot_linux.sh` e `known_warnings.txt` (vazio).
- **Testes**: um executor de testes feito à mão (`tests/test_runner.tscn`) e **37 testes**: sementes (`test_seed.gd`, pedido pela etapa), configuração do projeto, Input Map, matemática do movimento, dados, traduções, presets de exportação, teclas F1 a F5, e um teste de integração que roda a cena principal sem tela e confere o Guardião andando nas 8 direções, preso na arena, e a câmera seguindo a 55°.
- **Presets de exportação**: "Windows Desktop" (x86_64, `builds/windows/Folkhorde.exe`, um único `.exe`) e "Web" (**threads desligadas**, `builds/web/index.html`).
- **Capturas de tela**: mesmo sem monitor, renderizei a cena de verdade na nuvem (tela virtual Xvfb + OpenGL por software) e corrigi o que estava ruim: o chão quase não aparecia e o "nariz" do Guardião ficava escondido. Imagens em `docs/screenshots/`.
- **Git**: `.gitignore` da Godot, `.gitattributes` (finais de linha LF, importante para os `.sh` no Windows), commit e push para o GitHub.

### Resultado das validações na nuvem

- `tools/validate.sh`: **OK, zero erros e zero avisos** (31 arquivos carregados, cena principal rodada por 300 frames).
- `tools/test.sh`: **OK, 37 de 37 testes passaram.**
- `tools/export.sh windows`: o preset foi reconhecido, mas a exportação **não foi feita** porque os modelos de exportação não estão instalados na nuvem (pendente, ver abaixo).

## Checklist manual da Etapa 1 (para o Diogo testar)

### Antes do checklist (uma vez só, no computador)
1. Entre em godotengine.org → **Download** → **Windows** e baixe a **Godot Engine 4.8 (Standard)**. Não pegue a versão ".NET". Se o site já mostrar uma versão mais nova, procure "4.8" em **Download → Archive**: tem que ser exatamente a 4.8 estável.
2. Descompacte o `.zip` numa pasta fácil, por exemplo `C:\Godot\`. Vão aparecer dois arquivos: `Godot_v4.8-stable_win64.exe` e `Godot_v4.8-stable_win64_console.exe`.
3. Baixe este projeto do GitHub (ou faça `git clone`) e abra a Godot com `Godot_v4.8-stable_win64.exe` → **Importar** → escolha o `project.godot` → **Abrir e editar**.
4. Instale os modelos de exportação: menu **Editor → Gerenciar Modelos de Exportação… → Baixar e Instalar**. Quando terminar, a janela mostra "4.8.stable" como instalado.
5. Avise o Claude Code no computador: ele grava o caminho da Godot do Windows em `tools/godot_path.txt`, roda `tools/validate.sh`, `tools/test.sh` e `tools/export.sh windows`.

### Checklist da Etapa 1
- [ ] Abri o projeto na Godot e não apareceu nenhum erro vermelho no painel "Saída".
- [ ] Cliquei no botão ▶ (Executar projeto), no canto superior direito do editor, e a arena escura apareceu com o Guardião (cápsula) no centro.
- [ ] O Guardião anda com WASD, com as setas e com o analógico esquerdo do controle, inclusive na diagonal.
- [ ] O Guardião não consegue sair da arena.
- [ ] A câmera segue o Guardião de cima, inclinada, sem tremer.
- [ ] O círculo dourado da Aura de Luz aparece no chão embaixo do Guardião.
- [ ] Dentro do jogo, F1 mostra/esconde o FPS e o tempo de frame.
- [ ] F3 aumenta a Luz em 100 (aparece no painel de debug ou na Saída).
- [ ] F5 liga/desliga a invencibilidade (aparece no painel de debug ou na Saída).
- [ ] Abri builds/windows/Folkhorde.exe direto pelo Windows e o jogo abriu igual ao editor.
- [ ] No terminal, o comando "git tag" mostra etapa-01.

Observação: o `.exe` normal (release) não tem as teclas de debug F1 a F5. Para testá-las fora do editor, use `tools/export.sh windows debug`.

## Benchmark (últimos resultados: Windows e, a partir da Etapa 4, Web)

O benchmark começa na Etapa 2. (O FPS que aparece nas capturas da nuvem é de renderização por software, sem placa de vídeo, e não serve como medida.)

## O que falta / pendências

1. **Documento de design ausente**: `docs/Folkhorde_Design_v3.1.pdf` (ou `.md`) não estava no zip nem no repositório. A Etapa 1 trazia todos os números necessários, então segui sem ele. **Antes da Etapa 2 o Diogo precisa colocar o arquivo em `docs/`.**
2. **Godot no Windows**: instalar a 4.8 estável e registrar o caminho do `_console.exe` em `tools/godot_path.txt`, no `CLAUDE.md` e no `README.md`.
3. **Modelos de exportação** da 4.8 no Windows e a **primeira exportação** `builds/windows/Folkhorde.exe` (critério 7).
4. **Teste com controle** físico (o mapeamento já foi conferido pelos testes automáticos, mas falta testar com o controle na mão).
5. **Checklist manual** acima, feito pelo Diogo.
6. **Tag `etapa-01`**: só depois dos itens 2 a 5 (por ordem do coordenador).
7. **Branch**: o trabalho está na branch `claude/eager-ptolemy-c5osbw`. O GitHub ainda não tem `main` (ver "Decisões"). Quando o Diogo quiser, essa branch vira a `main` por um Pull Request.

## Problemas conhecidos

- Nenhum erro conhecido. A aparência (cores, aura, câmera) foi conferida só por capturas renderizadas por software na nuvem; precisa da confirmação do Diogo numa tela de verdade.
- Na nuvem, a Godot mostra erros de áudio ALSA quando abre com janela virtual. Isso vem da máquina da nuvem, que não tem placa de som, e não do projeto. Não acontece no modo headless usado pelos scripts.

## Avaliação de cortes (a partir da Etapa 4, seção 13; só recomendar, nunca cortar sozinho)

Ainda não se aplica.

## Próximos passos

1. Diogo, no computador: seguir "Antes do checklist" e o "Checklist da Etapa 1".
2. Claude Code no computador: gravar o caminho da Godot do Windows, rodar validate/test/export, conferir o `.exe` e então criar a tag `etapa-01` e fazer o push.
3. Colocar o documento de design em `docs/` antes de começar a Etapa 2.
4. Etapa 2: motor de multidão e benchmark.

## Decisões e desvios do documento de design (com motivo)

1. **Godot 4.8 estável** (`4.8.stable.official.6b1d9928d`): era a versão estável mais nova publicada no GitHub oficial em 2026-12-21. Atende ao mínimo 4.3.
2. **Avisos do GDScript elevados a Erro**: a Godot 4.8 não escreve os avisos do GDScript no terminal, só os erros, e sai com código 0 mesmo com erro de script. Então, além de `untyped_declaration`, todo aviso que vem ligado por padrão foi elevado a **Erro**. Assim o `validate.sh` consegue de fato garantir "zero avisos" (testei: ele falha com uma variável não usada e com um `push_warning`). Um teste confere que nenhum aviso ficou no nível "Aviso".
3. **`validate.sh` carrega todos os scripts e recursos** (`tools/check_project.gd`), não só os da cena principal. Ele também procura `ERROR`/`WARNING` na saída, porque o código de saída da Godot não basta.
4. **Interpolação de física ligada** (`physics/common/physics_interpolation`): deixa o movimento suave em monitores de 120/144 Hz com física a 60 Hz. A câmera se move no `_process` usando a posição interpolada. **Atenção na Etapa 2**: o `CrowdManager` precisa levar isso em conta ao escrever o `MultiMesh.buffer` (por exemplo, desligar a interpolação no `MultiMeshInstance3D` e atualizar a cada frame).
5. **Valores provisórios do Guardião**: velocidade 6 m/s, aceleração 40 m/s², desaceleração 50 m/s², giro 14 rad/s, raio do corpo 0,45 m. HP 30 e aura 4,0 m vieram do prompt. Os outros números não estavam no prompt e o documento de design não estava disponível; todos ficam no `ibere.tres` para ajustar no Inspector.
6. **Escolhas no controle**: `choice_1/2/3` = direcional esquerda/cima/direita, para cumprir "toda ação com teclado e controle". Na Etapa 4, a tela de cartas vai usar foco + A; revisar lá se o direcional deve só mover o foco.
7. **Teclas pela posição física**: funcionam igual em teclado ABNT2 e americano.
8. **Guardião flutuante** (`CharacterBody3D` em modo *floating*, sem gravidade, sempre em y = 0): o jogo é plano visto de cima, e o limite da arena é garantido por paredes invisíveis e também por um limite no código.
9. **Mureta visível na borda** (0,25 m): só visual, para mostrar onde a arena acaba. A colisão continua nas paredes invisíveis.
10. **Troncos são caixas compridas** e pedras são cilindros de 7 lados, mas a colisão de todos é um círculo (como a Etapa 2 vai usar).
11. **A Godot apaga do `project.godot` as configurações que estão no valor padrão** (física 60 Hz e renderizador Web, que já é Compatibility). Os valores valem do mesmo jeito, e os testes confirmam os dois.
12. **Arquivos `.translation` fora do Git**: a Godot os gera a partir do `strings.csv` na importação.
13. **Build release sem teclas de debug**: `tools/export.sh windows` gera release, e `tools/export.sh windows debug` gera debug com F1 a F9 (necessário para o benchmark Web pelo F9 na Etapa 4).
14. **Branch `claude/eager-ptolemy-c5osbw` em vez de `main`**: o `CLAUDE.md` diz para trabalhar na `main`, mas a sessão na nuvem só tem permissão de push nessa branch, e o repositório no GitHub estava vazio. Conflito registrado. Proposta: abrir um Pull Request dessa branch para criar a `main` quando o Diogo aprovar.
15. **Prompts das etapas e `LEIA-ME.md` copiados para `docs/prompts/`**, para as próximas sessões na nuvem lerem direto do repositório.
16. **Correção do coordenador aplicada**: Etapa 1 feita na nuvem, sem tela; exportação Windows, teste de controle e checklist ficam pendentes; tag `etapa-01` não criada.

## Resumo para o coordenador (3 a 5 linhas, PT-BR: o que ficou pronto, benchmark, problemas, decisões pendentes)

Etapa 1 feita na nuvem com a Godot **4.8.stable.official.6b1d9928d** (Linux, headless): projeto configurado (Compatibility, tipagem obrigatória), autoloads, Input Map completo, Guardião andando com a aura, câmera a 55°, debug F1 a F5, scripts `tools/`, 37 testes automáticos passando e `validate.sh` limpo. Capturas renderizadas por software estão em `docs/screenshots/`. Pendentes, por dependerem do PC: Godot no Windows, export templates, `Folkhorde.exe`, teste com controle, checklist do Diogo e a tag `etapa-01`. Decisões para revisar: todos os avisos do GDScript viraram Erro (a Godot não os mostra no terminal), interpolação de física ligada (afeta o `CrowdManager` na Etapa 2) e trabalho na branch `claude/eager-ptolemy-c5osbw` em vez de `main`. **O documento de design não estava no zip: o Diogo precisa colocá-lo em `docs/` antes da Etapa 2.**
