# PROGRESSO — Folkhorde

## Etapa atual: 2 — Motor de multidão, conversão e benchmark (status: em andamento)

Tudo o que dá para fazer e medir na nuvem está pronto, testado e no GitHub. **Falta o benchmark no computador do Diogo**: na nuvem não há placa de vídeo, então o FPS daqui não vale. A decisão **3D ou 2D** e as tags `etapa-01` e `etapa-02` ficam pendentes até essa medição, por ordem do coordenador. **Nenhuma tag foi criada.**

## Histórico de etapas (uma linha por etapa: data, tag, resumo)

- 2026-12-21, sem tag (pendente): Etapa 1 feita na nuvem, pelo celular. Projeto, Guardião, câmera, debug, scripts, testes e presets prontos; faltam a exportação Windows e o checklist manual.
- 2026-12-21, sem tag (pendente): Etapa 2 feita na nuvem. Multidão (CrowdManager), conversão pela Aura, ataque automático do Guardião, benchmark e 56 testes prontos; multidão a 3,4–3,7 ms por tick na nuvem (meta: até 6 ms); falta o benchmark de FPS no PC.

## O que foi feito nesta etapa

Trabalho feito numa sessão na nuvem (Linux, sem tela), com a mesma Godot **4.8.stable.official.6b1d9928d**.

- **Dados das unidades** (`scripts/data/unit_data.gd` → `UnitData`): papel, onda em que aparece, HP, dano, alcance, intervalo de ataque, habilidade (vazia por enquanto), velocidade, se voa, tamanho, forma, cor, XP e Luz que deixa. Tudo editável no Inspector.
  - `data/units/sapo.tres` (**Sapo-Cururu**): HP 20, dano 4, velocidade média (3,5 m/s), cubo roxo.
  - `data/units/morcego.tres` (**Morcego-Vampiro**): HP 10, dano 3, velocidade muito alta (7,0 m/s), voa a 1,4 m, cápsula roxo-rosada.
- **Configuração da multidão** (`scripts/data/crowd_config.gd` → `data/crowd_config.tres`): limites (80 aliados base, 120 no máximo, 250 inimigos, e valores próprios para a Web), célula da grade 2,5 m, reavaliação de alvo a cada 0,25 s em 15 lotes, aceleração, separação, empurrão dos obstáculos, comportamento provisório dos aliados, cor dos aliados, Luz quando o limite de aliados está cheio (5) e tamanho por nível (+25%).
- **`CrowdManager`** (`scripts/systems/crowd_manager.gd`), o dono único de todas as unidades comuns, como manda o `CLAUDE.md` seção 6:
  - dados em arrays fixos (posição, velocidade, HP, tipo, nível, time, alvo, recargas, status, flags), alocados uma vez só; lista de vagas livres; nada é criado durante o jogo;
  - grade espacial 24×24 refeita a cada tick por contagem (sem `Dictionary`);
  - movimento: ir até o alvo, separação dos vizinhos da grade e empurrão das pedras e troncos (círculos); unidades voadoras passam por cima dos obstáculos;
  - alvos reavaliados em lotes (cada unidade a cada 0,25 s, espalhadas em frames diferentes);
  - combate corpo a corpo dos aliados; inimigos já chegam no alvo e "atacam", mas o dano dos inimigos é da Etapa 3 (fica um gancho vazio);
  - **conversão**: inimigo derrotado dentro da Aura de Luz vira aliado no **mesmo índice**: muda só o time e a cor, volta ao nível 1 com o HP do `UnitData`, e o `EventBus` avisa `unit_converted(..., &"aura")`. Se o limite de aliados estiver cheio, dá +5 Luz. Fora da aura, a unidade some, libera a vaga, avisa `enemy_killed(..., false)` e dá 1 a 3 Luz direto no contador (as moedas de Luz no chão são da Etapa 4);
  - consultas para os outros sistemas: `get_units_in_radius`, `get_nearest`, `spawn_unit`, `kill_unit`, `despawn_unit`, `damage_unit`, `convert_unit`;
  - mede o próprio tempo (simulação + escrita do buffer) a cada tick.
- **Desenho das unidades**: um `MultiMeshInstance3D` por tipo de unidade, sem sombras, escrito de uma vez por tick em `MultiMesh.buffer`. Cor e time vão nos dados de cada instância; converter só troca esses valores.
- **Shader** (`assets/shaders/unit.gdshader`): pulinho, balanço e achatamento só no vértice (cada unidade com uma fase diferente), virar para onde anda, **brilho dourado pulsando nos inimigos dentro da aura** e **inimigos acinzentados fora dela**.
- **Movimento suave com a interpolação de física** (pedido do coordenador): usei a interpolação de física da própria Godot no `MultiMesh`. O buffer é escrito uma vez por tick de física e a Godot desenha cada frame entre a posição anterior e a atual. Unidade que acabou de nascer não "desliza" do lugar antigo (a interpolação é zerada na vaga). Conferi na nuvem, com renderização de verdade: em 12 ticks de física a posição desenhada mudou 26 vezes com interpolação e só 10 sem ela. O custo da escrita do buffer está incluído no tempo da multidão; o custo da interpolação em si fica no tempo de frame (FPS) e vai aparecer no benchmark do PC.
- **Spawner provisório** (`scripts/systems/spawner_stub.gd` + `data/waves/spawner_stub.tres`): inimigos surgem nas bordas da arena (até 40 vivos), escolhidos por peso, usando a RNG de spawn da semente. Será trocado pelo `WaveManager` na Etapa 4.
- **Ataque automático do Guardião** (`scripts/gameplay/guardian_auto_attack.gd`): a cada 0,66 s acerta o inimigo mais perto num raio de 8 m (dano 8), com um risco de luz rápido (com pool, sem criar nós durante o jogo). Valores no `ibere.tres`.
- **Debug**: F1 mostra o tempo da multidão (simulação + desenho), aliados e inimigos com os limites; **F4 cria 100 aliados e 100 inimigos** sem passar dos limites; **F9 abre o benchmark** dentro do jogo e mostra o resultado na tela (Esc volta).
- **Benchmark** (`scenes/benchmark/benchmark.tscn` + `scripts/debug/benchmark.gd`): 120 aliados + 250 inimigos lutando por 30 s, V-Sync desligado, Guardião invencível e parado, câmera fixa mostrando a arena inteira, semente fixa. Mede FPS médio e mínimo (depois de 2 s de aquecimento), 1% low, tempo de frame médio e máximo, tempo médio e máximo da multidão. Imprime uma linha `BENCHMARK_RESULT`, grava em `benchmark/history.csv` e fecha.
- **`tools/benchmark.sh`**: roda o benchmark **com janela** e falha se ficar abaixo da meta (60 FPS médio, 50 mínimo, multidão até 6 ms). `--sim-only` confere só a multidão (para máquinas sem placa de vídeo) e `--headless` roda sem janela nenhuma.
- **Testes novos** (`tests/test_crowd_manager.gd` com 18 testes, mais 1 teste novo e 1 atualizado em outros arquivos): consulta por raio e "mais perto" comparadas com força bruta, conversão no mesmo índice (time, nível, HP, cor no buffer, sinal), morte fora da aura (vaga livre, Luz, sinal), limites respeitados, limite cheio dá Luz, lista de vagas reaproveitada sem crescer (2000 ciclos), mortes durante o tick, inimigos indo atrás do Guardião e preferindo um aliado mais perto, ninguém dentro das pedras, separação, ninguém fora da arena, tamanho por nível, spawner igual com a mesma semente, procura no código por classes proibidas, F4 dentro dos limites e um teste de integração da cena principal (inimigos surgem, o Guardião mata, Luz ou aliados aumentam).
- **Capturas** em `docs/screenshots/`: `etapa-02_benchmark.png` (370 unidades) e `etapa-02_aura_dourado_cinza.png` (dourado dentro da aura, cinza fora).

### Resultado das validações na nuvem

- `tools/validate.sh`: **OK, zero erros e zero avisos** (44 arquivos carregados, cena principal rodada por 300 frames).
- `tools/test.sh`: **OK, 56 de 56 testes passaram.** Os testes novos acharam e eu corrigi um erro de verdade: a fila de "zerar a interpolação" podia estourar quando muitas unidades nasciam e morriam entre dois ticks.
- **Procura no código** (critério 4): `CharacterBody3D` só aparece no Guardião (`scripts/gameplay/guardian.gd` e `scenes/main/guardian.tscn`); `RigidBody3D`, `Area3D`, `NavigationAgent3D`, `AnimationPlayer`, `AnimationTree` e `Skeleton3D` não aparecem em lugar nenhum. As unidades comuns não têm nó, `Timer` nem `_process` próprio. Um teste automático repete essa procura.
- **Critério 5** (conversão dentro, Luz fora): coberto pelos testes e visto nas capturas; falta o Diogo ver na tela (checklist).

## Checklist manual da Etapa 2 (para o Diogo testar)

### Antes do checklist (no computador)
1. Faça antes os passos "Antes do checklist" da Etapa 1, mais abaixo (Godot 4.8 no Windows e o projeto aberto).
2. Peça ao Claude Code no computador para rodar `tools/benchmark.sh`. Ele abre uma janela por uns 35 segundos, com muitas unidades lutando, e fecha sozinha. No fim aparece `BENCHMARK OK` ou `BENCHMARK ABAIXO DA META`, com o FPS médio e o mínimo. Não mexa no computador enquanto ele roda.
3. Para o checklist, abra o projeto na Godot e aperte ▶ (Executar projeto).

### Checklist da Etapa 2
- [ ] Rodei o jogo e inimigos roxos (cubos/cápsulas) surgem nas bordas e vêm atrás do Guardião.
- [ ] O Guardião ataca sozinho o inimigo mais perto.
- [ ] Inimigos dentro do círculo dourado brilham dourado; fora dele ficam acinzentados.
- [ ] Inimigo derrotado DENTRO do círculo vira dourado e passa a lutar do meu lado.
- [ ] Inimigo derrotado FORA do círculo some e a Luz aumenta (F1 mostra).
- [ ] Com o tempo, a horda dourada cresce se eu fico perto da luta.
- [ ] As unidades não atravessam as pedras e os troncos e não ficam empilhadas no mesmo lugar.
- [ ] F4 cria 100 aliados e 100 inimigos e o jogo continua liso.
- [ ] Apertei F9 e a tela de benchmark rodou 30 segundos e mostrou o FPS.
- [ ] Anotei aqui o FPS médio e mínimo do benchmark: ______ / ______

## Checklist manual da Etapa 1 (ainda pendente, para o Diogo testar)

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

**Windows: ainda não medido** (depende do PC do Diogo). Meta: FPS médio ≥ 60, mínimo ≥ 50, multidão ≤ 6 ms.

**Nuvem (só vale o tempo da multidão; o FPS é de renderização por software, sem placa de vídeo):** 120 aliados + 250 inimigos, 30 s, commit `e936037`.

| Modo | Multidão (média) | Simulação | Escrita do buffer | Pico | FPS (não vale) |
|---|---|---|---|---|---|
| Sem janela (`--headless`) | **3,70 ms** | 3,57 ms | 0,13 ms | 16,9 ms | — |
| Janela virtual (`--sim-only`, Xvfb + llvmpipe) | **3,44 ms** | 3,33 ms | 0,11 ms | 7,1 ms | 32,6 médio / 28 mínimo |

- **A média fica abaixo de 6 ms** nas duas medições (cerca de 60% da meta).
- Perfil de um teste de 20 s: metade dos ticks fica abaixo de 3,4–3,8 ms, 95% abaixo de 5,2–5,6 ms, 99% abaixo de 6,2–6,3 ms; **1 a 2% dos ticks passam de 6 ms**. Os picos aparecem até nas partes mais simples (montar a grade, que é sempre o mesmo trabalho), por isso acho que vêm da máquina da nuvem (CPU compartilhada) e não do código. O benchmark do PC vai confirmar.
- Divisão do tempo (média): grade 0,3 ms, escolha de alvos 0,5 ms, movimento + separação + combate 2,6 ms, escrita do buffer 0,13 ms.
- Antes de ajustar os aliados para lutar dentro da aura, com a horda mais espalhada, a multidão gastava 2,3 ms. Com a horda apertada em volta do Guardião (o caso real), gasta 3,4–3,7 ms.
- Todas as execuções ficam em `benchmark/history.csv`.

## O que falta / pendências

1. **Documento de design ainda ausente.** A correção dizia que ele estava em `docs/`, mas procurei no repositório (todas as branches do GitHub) e nos arquivos enviados, e não há `docs/Folkhorde_Design_v3.1.pdf` nem `.md`: `docs/` só tem `prompts/` e `screenshots/`. Segui os números do prompt da Etapa 2; onde o prompt não dava número, escolhi e registrei em "Decisões". **Diogo: coloque o arquivo em `docs/` e faça commit e push** (ou mande o arquivo na conversa), para eu conferir as velocidades e as cores na próxima sessão.
2. **Benchmark no PC do Diogo** (`tools/benchmark.sh`, com janela): é ele que decide **3D aprovado ou proposta de 2D**.
3. **Checklists manuais** das Etapas 1 e 2.
4. Pendências da Etapa 1: Godot no Windows, caminho em `tools/godot_path.txt`, modelos de exportação, `Folkhorde.exe`, teste com controle.
5. **Tags `etapa-01` e `etapa-02`**: só depois dos itens 2 a 4, por ordem do coordenador.
6. **Branch**: o trabalho continua em `claude/eager-ptolemy-c5osbw` (o GitHub ainda não tem `main`).

## Problemas conhecidos

- **Picos ocasionais acima de 6 ms** no tempo da multidão na nuvem (1 a 2% dos ticks; a média fica em 3,4–3,7 ms). Provavelmente vêm da máquina; conferir no PC.
- **Inimigo convertível e aliado ficam parecidos**: os dois ficam dourados; o inimigo dentro da aura pulsa e ainda tem um pouco de roxo. Pode confundir; conferir na tela e, se preciso, ajustar as cores no shader (`inside_gold_amount`) ou no `crowd_config.tres`.
- **Os aliados ainda não têm formação**: ficam num anel em volta do Guardião e atacam quem chega perto. É provisório; as formações vêm numa etapa seguinte.
- **O morcego é mais rápido que o Guardião** (7,0 contra 6,0 m/s): não dá para fugir dos morcegos. Conferir com o documento de design.
- Ainda não há dano dos inimigos (Etapa 3): o Guardião e os aliados não perdem HP.
- Na nuvem, a janela virtual não consegue desligar o V-Sync nem tem placa de som; o `benchmark.sh` ignora essas mensagens só nesse caso.

## Avaliação de cortes (a partir da Etapa 4, seção 13; só recomendar, nunca cortar sozinho)

Ainda não se aplica.

## Próximos passos

1. Diogo, no computador: passos "Antes do checklist" da Etapa 1 e da Etapa 2, `tools/benchmark.sh` e os dois checklists.
2. Com o resultado do benchmark do PC: se passar, **3D aprovado**, e o Claude cria as tags `etapa-01` e `etapa-02`; se não passar, otimizar dentro da arquitetura e, se mesmo assim não der, propor a migração para 2D (`CLAUDE.md` seção 15).
3. Colocar o documento de design em `docs/`.
4. Etapa 3 (dano dos inimigos, absorção, morte do Guardião, Fúria, Força da Legião, zoom) quando o coordenador liberar; se o benchmark do PC reprovar o 3D, ela espera a decisão 3D/2D.

## Decisões e desvios do documento de design (com motivo)

Etapa 1:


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


Etapa 2 (o documento de design não estava disponível; os números abaixo saíram do prompt ou foram escolhidos por mim, e estão todos nos `.tres` para ajustar no Inspector):

17. **Velocidades**: escala que escolhi: lenta 2,0, média 3,5, alta 5,0, muito alta 7,0 m/s (o Guardião anda a 6,0). Sapo = média (3,5); morcego = muito alta (7,0).
18. **Morcego com `first_wave = 2`** e sapo com `first_wave = 1`. O spawner provisório usa os dois desde o início (pesos 70% / 30%); o campo vale a partir das ondas da Etapa 4.
19. **Interpolação**: a da própria Godot no `MultiMesh` (o buffer é escrito uma vez por tick de física), em vez de calcular posições interpoladas no script a cada frame. Fica mais barato e conferido na prática (26 contra 10 mudanças de posição em 12 ticks).
20. **Direção das unidades no shader**: a rotação vem dos dados da instância (`INSTANCE_CUSTOM.zw`), e a matriz da instância leva só posição e tamanho. Assim a escrita do buffer fica barata.
21. **Vagas fixas no desenho**: cada tipo tem um `MultiMesh` com 400 vagas (120 + 250 + 30 de folga); vaga livre fica com tamanho zero, e `visible_instance_count` vai até a vaga mais alta em uso.
22. **`enemy_killed` também é avisado quando o inimigo é convertido** (com `inside_aura = true`), porque o sinal já tem esse parâmetro; `unit_converted` vem logo depois.
23. **Aliados provisórios**: sem formação ainda; ficam num anel de 1,5 a 4 m em volta do Guardião e atacam inimigos a até 4,5 m do Guardião (procuram até 6 m). Primeiro testei um anel de 2,5 a 5,5 m e caça até 10 m: as lutas aconteciam fora da aura e a horda parava em ~28 aliados. Com os valores atuais, parado no meio, chegam a 65 aliados em 60 s.
24. **Inimigos miram o mais perto entre o Guardião e os aliados.**
25. **O Guardião empurra as unidades** (ninguém fica dentro dele); voadores passam por cima de pedras e troncos e só se separam de outros voadores.
26. **Separação**: olha as 2×2 células mais próximas, no máximo 10 vizinhos encostados e 32 unidades olhadas (limite de custo quando a multidão se aperta).
27. **Luz**: 1 a 3 por inimigo morto fora da aura, direto no contador (as moedas no chão são da Etapa 4); +5 quando o limite de aliados está cheio. A Luz sorteada usa a RNG de combate.
28. **`despawn_unit`** (remover sem conversão, sem Luz e sem sinal) foi adicionado à API para limpeza e fim de partida.
29. **Benchmark**: Guardião invencível e parado, câmera fixa mostrando a arena inteira, semente fixa (20260202), unidades repostas a cada tick para manter 120 + 250. O tempo da multidão inclui a simulação e a escrita do buffer.
30. **`benchmark.sh` na nuvem**: `--sim-only` (só confere a multidão) e `--headless`; sem tela no Linux usa `xvfb-run` com áudio `Dummy`, e ignora a mensagem de V-Sync só nesse caso.
31. **Cores ajustadas pelas capturas**: aliados (1; 0,72; 0,2) dourados; inimigo dentro da aura mistura 80% de dourado e pulsa; fora da aura, 85% sem cor (cinza).
32. **Correção do coordenador (Etapa 2) aplicada**: feito na nuvem; benchmark de FPS, decisão 3D/2D e tags `etapa-01`/`etapa-02` ficam para o PC; nenhuma tag criada.

## Resumo para o coordenador (3 a 5 linhas, PT-BR: o que ficou pronto, benchmark, problemas, decisões pendentes)

Etapa 2 feita na nuvem: `CrowdManager` (arrays fixos, grade 24×24 por contagem, movimento com separação e obstáculos, alvos em lotes), conversão dentro da aura no mesmo índice, Luz fora dela, um `MultiMesh` por tipo com interpolação de física da Godot (conferida), shader dourado/cinza, ataque automático do Guardião, F4, F9 e benchmark; `validate.sh` limpo e **56 testes passando**. Na nuvem, com 120 + 250, **a multidão gasta 3,4–3,7 ms em média, abaixo dos 6 ms** (picos raros de 7 a 17 ms, provavelmente da máquina); o FPS da nuvem não vale. **Pendente: benchmark no PC do Diogo para decidir 3D/2D e criar as tags.** O documento de design continua fora do repositório; velocidades (sapo 3,5, morcego 7,0 m/s) e o comportamento provisório dos aliados foram escolhidos por mim e precisam de confirmação.

## Anexo: o que foi feito na Etapa 1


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

### Resultado das validações da Etapa 1 na nuvem

- `tools/validate.sh`: **OK, zero erros e zero avisos** (31 arquivos carregados, cena principal rodada por 300 frames).
- `tools/test.sh`: **OK, 37 de 37 testes passaram.**
- `tools/export.sh windows`: o preset foi reconhecido, mas a exportação **não foi feita** porque os modelos de exportação não estão instalados na nuvem (pendente, ver abaixo).

