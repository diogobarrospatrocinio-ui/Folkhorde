# PROGRESSO — Folkhorde

## Etapa atual: 3 — Combate de verdade, a horda como vida e 1º playtest (status: em andamento — aguardando o playtest no celular e o benchmark no PC)

Tudo o que dá para fazer e medir na nuvem está pronto, testado e no GitHub. **Faltam o playtest (3 partidas + `PLAYTEST.md`, agora pelo celular, com a versão Web) e o benchmark de FPS no computador do Diogo.** Por ordem do coordenador, **nenhuma tag foi criada** (`etapa-01`, `etapa-02` e `etapa-03` ficam para depois) e **a Etapa 4 não foi começada**.

## Histórico de etapas (uma linha por etapa: data, tag, resumo)

- 2026-12-21, sem tag (pendente): Etapa 1 feita na nuvem, pelo celular. Projeto, Guardião, câmera, debug, scripts, testes e presets prontos; faltam a exportação Windows e o checklist manual.
- 2026-12-21, sem tag (pendente): Etapa 2 feita na nuvem. Multidão (CrowdManager), conversão pela Aura, ataque automático do Guardião, benchmark e 56 testes prontos; multidão a 3,4–3,7 ms por tick na nuvem (meta: até 6 ms); falta o benchmark de FPS no PC.
- 2026-12-21, sem tag (pendente): Etapa 3 feita na nuvem. Inimigos causam dano, aliados absorvem golpes, morte do Guardião com tela de Derrota, Fúria, Força da Legião, zoom dinâmico, HUD, valores conferidos com o documento de design; ajuste do coordenador (Fúria só depois de 15 aliados), controles de toque, contador de FPS e versão Web em zip para o itch.io; 80 testes; multidão a 2,9–3,0 ms por tick; faltam o playtest e o benchmark no PC.

## O que foi feito nesta etapa

Trabalho feito numa sessão na nuvem (Linux, sem tela), com a mesma Godot **4.8.stable.official.6b1d9928d**. O documento de design (`docs/Folkhorde_Design_v3.1.md`) chegou no meio da etapa; salvei, fiz commit e conferi todos os valores contra ele (tabela logo abaixo).

- **Combate nos dois sentidos** (`CrowdManager`): os inimigos agora machucam os aliados e o Guardião. Aliado com HP zero morre, libera a vaga e avisa `ally_died`.
- **Dificuldade por onda** (`scripts/data/difficulty_config.gd` → `data/difficulty_config.tres`): HP e dano dos inimigos × **1,08^(onda − 1)**, como no documento. Aliados e inimigos convertidos voltam aos valores base do `UnitData` (a conversão "limpa" o bônus da onda).
- **Ondas provisórias** (`spawner_stub`): contador de onda com a duração do documento (onda 1 = 20 s, +5 s por onda, no máximo 60 s) e a tabela de inimigos vivos do documento (20, 30, 45, 50, 40, 60, 75, 90, 100, 80, 120, 135, 150, 170). F2 pula para a próxima onda. Os sinais `wave_started` / `wave_ended` já são avisados. O `WaveManager` de verdade é da Etapa 4.
- **Os aliados "se jogam na frente"** (absorção): quando um inimigo acerta o Guardião, o aliado vivo **mais perto, a até 3 m**, leva o golpe no lugar dele e pisca branco por 0,3 s. Sem aliado perto, o golpe vai no Guardião. Tudo passa por `CrowdManager.hit_guardian()`, que já serve de gancho para os projéteis inimigos das próximas etapas.
- **Guardião com vida**: 30 HP, barra de vida no HUD, sinal `guardian_damaged`, 0,5 s de invencibilidade depois de cada golpe (o corpo pisca), e ao chegar em zero: `run_ended(false, stats)`, o jogo pausa e aparece a tela de **Derrota** (provisória) com tempo, força máxima, convertidos, mortes dentro/fora da aura, onda e o botão **"Tentar de novo"** (já focado, funciona com Enter, A no controle ou mouse). **F5 agora deixa a vida no mínimo 1** (o Guardião apanha, mas não morre).
- **Fúria** (`scripts/data/fury_config.gd` → `data/fury_config.tres` + `scripts/gameplay/fury_state.gd`): **bloqueada no começo da partida** (ajuste do coordenador): só fica disponível depois que a horda chega a **15 aliados pelo menos uma vez** na partida (`unlock_at_allies = 15` no `.tres`). Depois disso, com **menos de 10 aliados**: +40% de dano, +25% de velocidade, aura +1 m, cura 1 HP por conversão, círculo vermelho e o texto **FÚRIA!** no HUD. Para não ficar ligando e desligando, ela só desliga com 12 aliados ou mais (histerese), e a mudança de cor e tamanho é suave (0,5 s). O painel F1 mostra `locked` enquanto ela está bloqueada.
- **Força da Legião**: cada aliado vale 1 / 3 / 9 conforme o nível (1, 2 e 3), com total por tipo (para as tribos depois). O número grande fica no alto do HUD e **pulsa** quando cresce (fica vermelho na Fúria).
- **Zoom dinâmico** (`scripts/data/camera_config.gd` → `data/camera_config.tres`): a distância da câmera segue uma `Curve` editável no Inspector, de 15 m (força 0) a 34 m (força 120), sempre suave. Medido: 16,6 m com força 5, 20,3 m com 21, 26,7 m com 44, 29,2 m com 62.
- **Começo rápido**: a partida começa com **5 Sapos** em anel em volta do Guardião (`ibere.tres`: unidade, quantidade e raio). Parado no meio, a horda chega a ~27 aliados em 15 s.
- **Aliados que ficaram para trás correm** 2,2× mais rápido quando estão a mais de 5 m do lugar deles (sem isso, andar pela arena "largava" a horda e o Guardião morria em pouco mais de 1 minuto).
- **HUD mínimo** (`scripts/ui/hud.gd`): Força da Legião, onda, tempo para a próxima onda, Luz e vida. Todo texto via `tr()` em `translations/strings.csv` (PT-BR e inglês).
- **Estatísticas da partida** (`scripts/gameplay/run_stats.gd`): ao morrer, a Saída mostra a linha `[run] duration=… wave=… max_force=… conversions=… kills_inside=… kills_outside=… allies_lost=… damage_taken=… luz=… seed=…`.
- **Legibilidade (prioridade do coordenador)**: o **inimigo continua roxo** sempre. Dentro da aura ele ganha um **contorno dourado grosso que pulsa** e um brilho dourado na borda (fresnel); fora da aura ganha um **contorno cinza fino** (como diz o documento). O **aliado é dourado por inteiro**, com brilho próprio e sem contorno. O contorno é um segundo passe do material (`assets/shaders/unit_outline.gdshader`, casca invertida), um só material por tipo, sem nó nenhum por unidade; a parte comum dos dois shaders fica em `assets/shaders/unit_common.gdshaderinc`.
- **Controles de toque provisórios** (`scripts/ui/touch_controls.gd`, nó `TouchControls` na cena principal): só ligam quando a Godot detecta tela de toque (`DisplayServer.is_touchscreen_available()`).
  - **Joystick**: encostar em qualquer lugar da metade esquerda da tela cria o joystick ali; arrastar move o Guardião.
  - **Botão de habilidade**: fica no canto direito (a habilidade em si ainda não existe).
  - Os dois alimentam as **mesmas ações do Input Map** (`move_*`, `ability`) e só mexem nelas enquanto um dedo está em cima, então teclado e controle continuam iguais. Sem tela de toque, nada aparece e nada muda.
  - Com toque, a interface inteira fica 1,4× maior, para os textos ficarem legíveis no celular.
  - Tamanhos e posições são editáveis no Inspector.
- **Contador de FPS** no canto superior esquerdo do HUD, também na versão release (`Settings.show_fps`, ligado por enquanto; o menu de opções é da Etapa 10). Texto via `tr()` (`HUD_FPS`).
- **Modelos de exportação da Godot 4.8** baixados do GitHub oficial, com SHA-512 conferido (`tools/install_export_templates_linux.sh`).
- **Exportação Web** feita (`tools/export.sh web release`, threads desligadas) e **zip para o itch.io** (`tools/package_web.sh` → `releases/folkhorde-web-etapa03.zip`, 9,4 MB, com `index.html` na raiz). Testei o zip num celular simulado (Chromium com tela de toque e WebGL 2): o jogo carrega, a Godot 4.8 roda em modo Compatibility (WebGL 2.0, sem threads), o joystick aparece e move o Guardião, e o FPS aparece. O FPS do celular simulado (6) não vale: é placa de vídeo por software.
- **`tools/export.sh` agora cria `builds/.gdignore`**: sem isso, a Godot importava os ícones da exportação de volta para o projeto e os colocava no `.pck`.
- **Debug**: o painel F1 agora começa escondido e mostra também onda, Força da Legião, golpes no Guardião / absorvidos, vida e Fúria.
- **`PLAYTEST.md`**: roteiro do 1º playtest e as perguntas (divertido? entendeu a conversão? sentiu a horda crescer? fácil/difícil? quando ficou chato?) e o veredito.
- **Testes novos** (`tests/test_combat.gd` com 16 testes, mais 2 novos e 1 atualizado em `tests/test_main_scene.gd`): Fúria bloqueada até 15 aliados (e continua disponível depois), conta da Força da Legião (1/3/9, totais por tipo, conversão e morte), multiplicador de dificuldade, inimigos ficando mais fortes e convertidos voltando ao normal, tabela e avanço das ondas, inimigos matando aliados, absorção pelo aliado mais perto a até 3 m e golpe no Guardião sem aliado perto, vida/invencibilidade/F5/morte do Guardião, histerese e bônus da Fúria, zoom sempre crescente e suave, partida começando com 5 Sapos, e morte → tela de Derrota → "Tentar de novo" reinicia. Mais `tests/test_touch_controls.gd` (6 testes): desligado sem tela de toque, joystick → ações de movimento e soltura, botão + dois dedos, escala da interface só com toque, teclado segurado não é afetado, e cena principal com os controles e o FPS visível.
- **Capturas** em `docs/screenshots/`:
  - `etapa-03_inicio.png`: começo da partida, 5 Sapos dourados, círculo dourado (a Fúria agora está bloqueada no começo), inimigos roxos com contorno dourado dentro da aura.
  - `etapa-03_web_celular_toque.png`: a versão Web num celular simulado (deitado), com o joystick sendo arrastado, o botão de habilidade e o FPS.
  - `etapa-03_multidao_legivel.png`: 80 aliados + 87 inimigos misturados. **Dá para separar num relance**: aliado = dourado cheio; convertível = roxo com borda dourada; fora da aura = roxo com borda cinza.
  - `etapa-03_zoom_15s.png` e `etapa-03_zoom_70s.png`: a mesma partida com força 21 (câmera a 20 m) e força 62 (câmera a 29 m): a horda cresce e a câmera se afasta.

### Resultado das validações na nuvem

- `tools/validate.sh`: **OK, zero erros e zero avisos** (57 arquivos carregados, cena principal rodada por 300 frames).
- `tools/test.sh`: **OK, 80 de 80 testes passaram.**
- **Partidas simuladas** (robô sem tela, 5 Sapos iniciais, aura 5 m):
  - Robô **parado no meio**: 15 aliados em 10 s, 27 em 15 s, 36 em 20 s, limite de 80 aliados por volta de 65 s; a horda desmorona nas ondas 5–6 e o Guardião morre em ~157 s (509 convertidos, 514 aliados perdidos). Com a Fúria bloqueada no começo: 173 s (a Fúria só liga no fim, quando a horda cai).
  - Robô **andando em círculos** desde o primeiro segundo: antes da "corrida" dos aliados atrasados morria em 74 s; depois, chegou vivo aos 240 s (onda 7), oscilando perto de 10 aliados, com a Fúria ajudando a voltar. **Com a Fúria bloqueada no começo, morre em 32 s** (onda 2, força máxima 6): os 5 Sapos morrem nos primeiros 15 s e, sem a Fúria, o Guardião não se recupera. Ver "Problemas conhecidos".
  - Isso é só um indicativo: o playtest de verdade é o do Diogo.

## Comparação com o documento de design (valores provisórios das Etapas 1, 2 e 3)

Conferi tudo contra `docs/Folkhorde_Design_v3.1.md`. Onde estava diferente, **corrigi para o valor do documento**, menos onde explico o motivo.

| Item | Documento | Antes | Agora | Situação |
|---|---|---|---|---|
| HP do Guardião | 30 | 30 | 30 | igual |
| Aura de Luz | 4 m (até 7 m com melhorias) | 4 m | 4 m base | igual |
| Passiva do Iberê | Aura +1 m | não existia | +1 m (aura do Iberê = 5 m; 6 m na Fúria) | **corrigido** |
| Ataque básico | fraco (Zarabatana: 8 de dano, 1,5/s, 8 m) | 8 / 0,66 s / 8 m | igual | igual |
| Absorção | aliado a até 3 m leva o golpe | — | 3 m | igual (novo) |
| Fúria | < 10 aliados: +40% dano, +25% velocidade, aura +1 m, cura 1 por conversão, aura vermelha | — | igual, mas só depois de chegar a 15 aliados uma vez | igual + **regra do coordenador** (desbloqueio aos 15) |
| Força da Legião | 1 / 3 / 9 por nível | — | 1 / 3 / 9 | igual (novo) |
| Dificuldade | +8% por onda, multiplicativo | — | 1,08^(onda − 1) | igual (novo) |
| Limites | 80 aliados (até 120), 250 inimigos | 80 / 120 / 250 | igual | igual |
| Luz | 1 a 3 por inimigo fora da aura; +5 com o limite cheio | igual | igual | igual |
| Sapo-Cururu | HP 20, dano 4, velocidade média, onda 1, pulo de 4 m | HP 20, dano 4, 3,5 m/s, onda 1 | igual | igual (pulo: depois) |
| Morcego-Vampiro | HP 10, dano 3, velocidade muito alta, voa, **desde a onda 1**, projétil, drena 1 HP | HP 10, dano 3, 7,0 m/s, voa, onda 2 | onda 1 | **corrigido** (projétil e dreno: depois) |
| Duração das ondas | onda 1 = 20 s, +5 s por onda, máx. 60 s (chefes até 90 s) | 30 s fixos | 20 s + 5 s, máx. 60 s | **corrigido** (chefes: depois) |
| Inimigos vivos | tabela por onda: 20, 30, 45, 50, 40, 60, 75, 90, 100, 80, 120, 135, 150, 170 | 40 fixos | a tabela do documento | **corrigido** |
| Inimigo dentro da aura | brilho dourado | corpo quase todo dourado | roxo + contorno e borda dourados | **corrigido** (pedido do coordenador) |
| Inimigo fora da aura | contorno cinza | corpo acinzentado | roxo + contorno cinza fino | **corrigido** |
| Paleta | aliados dourado/âmbar, inimigos roxo/magenta | igual | igual | igual |
| Câmera | inclinada, vista de cima | 55° | 55° | igual |
| Começo rápido | 5 Sapos iniciais | — | 5 Sapos | igual (novo) |

**O documento não dá número** para estes, então mantive os meus valores provisórios (todos editáveis nos `.tres`):
- Velocidades em m/s: Guardião 6,0; Sapo (média) 3,5; Morcego (muito alta) 7,0. O documento só diz "média" e "muito alta". **Atenção:** o morcego continua mais rápido que o Guardião, então não dá para fugir dele; acho que é a intenção ("muito alta"), mas vale o Diogo sentir no playtest.
- Invencibilidade depois do golpe: 0,5 s.
- Fúria desliga só com 12 aliados (histerese), transição de 0,5 s.
- Zoom: 15 m perto, 34 m longe (força 120).
- Aliados atrasados correm 2,2× a mais de 5 m do lugar deles.

**Diferenças que ficaram de propósito (com motivo):**
- **Projétil e dreno de vida do Morcego, pulo de 4 m do Sapo**: são habilidades de unidade, e as habilidades ficam para uma etapa seguinte (o prompt da Etapa 3 diz para não fazer habilidades). O gancho para o projétil já existe (`hit_guardian`).
- **Ondas de chefe (5 e 10, até 90 s)**: ainda não há chefes; o spawner provisório usa a regra normal.
- **A aura na Fúria pode passar dos 7 m** só quando existirem as melhorias de aura (Etapas seguintes); hoje o máximo é 6 m (4 + 1 da passiva + 1 da Fúria), dentro do limite.

## Checklist manual da Etapa 3 (para o Diogo testar)

### Antes do checklist (no computador)
1. Faça antes os passos "Antes do checklist" das Etapas 1 e 2, mais abaixo (Godot 4.8 no Windows, projeto aberto e o `tools/benchmark.sh`).
2. Abra o projeto na Godot e clique em ▶ (**Executar projeto**). Não aperte F4 nem F5 durante o checklist (eles mudam o jogo).
3. Para o último item, siga o roteiro do arquivo `PLAYTEST.md` (3 partidas seguidas) e escreva as respostas nele.

### Checklist da Etapa 3 (1º playtest)
- [ ] A partida começa com 5 Sapos dourados em volta do Guardião.
- [ ] Nos primeiros 15 segundos a horda já cresceu.
- [ ] Os inimigos machucam os meus aliados e alguns aliados morrem.
- [ ] Quando tem aliado perto, o Guardião quase não perde vida (os aliados "se jogam na frente").
- [ ] Quando fico sozinho, o Guardião perde vida rápido.
- [ ] Com menos de 10 aliados o círculo fica vermelho e o Guardião fica mais rápido e forte.
- [ ] O número grande da Força da Legião aumenta e pulsa quando cresce.
- [ ] A câmera se afasta devagar conforme a horda cresce.
- [ ] Os inimigos ficam mais fortes com o tempo.
- [ ] Quando o Guardião morre aparece a tela de Derrota e "Tentar de novo" funciona.
- [ ] Joguei 3 partidas e respondi as perguntas do PLAYTEST.md.
- [ ] Veredito: com cubos, já é divertido? (sim / não / mais ou menos): ______

Dica: a Fúria começa **bloqueada**. O círculo fica dourado no começo, mesmo com só 5 aliados. Ela só pode ligar depois que a horda passar de 15 aliados pelo menos uma vez; aí, se cair para menos de 10, o círculo fica vermelho.

### Checklist extra (versão Web no celular)
- [ ] Baixei o zip, publiquei no itch.io como **Restricted** e o jogo abriu no navegador do celular.
- [ ] O joystick aparece à esquerda e move o Guardião; o botão redondo aparece à direita.
- [ ] O contador de FPS aparece no canto superior esquerdo. Anotei o FPS no começo e no meio da partida: ______ / ______
- [ ] No começo da partida o círculo é dourado (sem Fúria) e a Fúria só aparece depois de a horda passar de 15.
- [ ] Na tela de Derrota, tocar em "Tentar de novo" funciona.


## Checklist manual da Etapa 2 (ainda pendente, para o Diogo testar)

### Antes do checklist (no computador)
1. Faça antes os passos "Antes do checklist" da Etapa 1, mais abaixo (Godot 4.8 no Windows e o projeto aberto).
2. Peça ao Claude Code no computador para rodar `tools/benchmark.sh`. Ele abre uma janela por uns 35 segundos, com muitas unidades lutando, e fecha sozinha. No fim aparece `BENCHMARK OK` ou `BENCHMARK ABAIXO DA META`, com o FPS médio e o mínimo. Não mexa no computador enquanto ele roda.
3. Para o checklist, abra o projeto na Godot e aperte ▶ (Executar projeto).

### Checklist da Etapa 2
- [ ] Rodei o jogo e inimigos roxos (cubos/cápsulas) surgem nas bordas e vêm atrás do Guardião.
- [ ] O Guardião ataca sozinho o inimigo mais perto.
- [ ] Inimigos dentro do círculo ficam roxos com contorno dourado; fora dele, roxos com contorno cinza (mudou na Etapa 3).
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

## Versão Web no celular e como publicar no itch.io (pelo celular)

O arquivo **`folkhorde-web-etapa03.zip`** (9,4 MB) é a versão Web (release, sem threads, com `index.html` na raiz do zip, que é o que o itch.io pede). Ele **não vai para o GitHub**, porque o repositório é público e isso publicaria o jogo. Ele foi enviado direto na conversa do app do Claude. Para gerar de novo: `tools/package_web.sh` (cria `releases/folkhorde-web-etapaNN.zip`).

### Passo 1: baixar o zip no celular
1. Na conversa com o Claude, toque no cartão do arquivo **`folkhorde-web-etapa03.zip`**.
2. Toque em **Baixar** ou **Salvar**. No Android ele vai para a pasta **Downloads**. No iPhone, escolha **Salvar em Arquivos** e guarde em **No meu iPhone**.
3. **Não descompacte o zip.** O itch.io quer o `.zip` inteiro.

### Passo 2: criar a página privada no itch.io
O site do itch.io é em inglês. Os nomes dos botões abaixo estão do jeito que aparecem lá.
1. Abra o navegador do celular (Chrome ou Safari) e entre em **itch.io**. Se não tiver conta, toque em **Register** e crie uma; se tiver, toque em **Log in**.
2. Toque no menu (☰ ou na sua foto, no alto) → **Dashboard** → **Create new project**.
3. Preencha:
   - **Title**: `Folkhorde (teste)`.
   - **Kind of project**: escolha **HTML** (muito importante: é isso que faz o jogo abrir no navegador).
   - **Release status**: **Prototype** ou **In development**.
   - **Pricing**: **No payments**.
4. Em **Uploads**, toque em **Upload files**, escolha o `folkhorde-web-etapa03.zip` que você baixou e espere a barra terminar.
5. Logo abaixo do arquivo enviado, marque **This file will be played in the browser**.
6. Em **Embed options**:
   - **Viewport dimensions**: `1280` × `720`.
   - Marque **Mobile friendly** e, em **Orientation**, escolha **Landscape** (deitado).
   - Marque **Fullscreen button**.
   - Deixe **SharedArrayBuffer support** **desmarcado** (o jogo não usa threads, não precisa).
7. Lá embaixo, em **Visibility & access**, escolha **Restricted** (só você e quem você autorizar vê a página). **Não escolha Public.**
8. Toque em **Save & view page**.

### Passo 3: jogar
1. Na página que abriu, toque em **Run game**. Depois, toque no botão de tela cheia (o quadradinho com setas) e **deite o celular**.
2. **O que deve aparecer**: uma barra de carregamento (pode levar alguns segundos, o jogo tem ~32 MB). Depois vem a arena escura, com o Guardião no meio e 5 Sapos dourados. No alto ficam o número da **Força da Legião** e o **FPS** (canto esquerdo). Embaixo à esquerda aparece um círculo claro (o joystick); à direita, um círculo dourado (o botão de habilidade).
3. Encoste o dedo na metade esquerda da tela e arraste para andar.
4. Para abrir de novo depois: itch.io → **Dashboard** → clique no projeto → **View page**.
5. Se aparecer tela preta, erro ou ficar travado no carregamento, tire um print e me mande.

## Benchmark (últimos resultados: Windows e, a partir da Etapa 4, Web)

**Windows: ainda não medido** (depende do PC do Diogo). Meta: FPS médio ≥ 60, mínimo ≥ 50, multidão ≤ 6 ms.

**Web no celular: ainda não medido.** O contador de FPS na tela serve para o Diogo anotar no playtest. A versão do itch.io é release (sem teclas de debug), então o benchmark F9 não roda nela; o benchmark Web oficial (meta ≥ 45 FPS) é da Etapa 4. O código da multidão não mudou neste ajuste, então os números da nuvem abaixo continuam valendo.

**Nuvem (só vale o tempo da multidão; o FPS é de renderização por software, sem placa de vídeo):** 120 aliados + 250 inimigos, 30 s.

| Etapa | Commit | Modo | Multidão (média) | Simulação | Escrita do buffer | Pico | FPS (não vale) |
|---|---|---|---|---|---|---|---|
| 3 | `6abca1e` | Sem janela (`--headless`) | **2,98 ms** | 2,88 ms | 0,10 ms | 9,3 ms | — |
| 3 | `6abca1e` | Janela virtual (`--sim-only`, Xvfb + llvmpipe) | **2,91 ms** | 2,82 ms | 0,10 ms | 7,4 ms | 33,3 médio / 31 mínimo |
| 2 | `e936037` | Sem janela (`--headless`) | 3,70 ms | 3,57 ms | 0,13 ms | 16,9 ms | — |
| 2 | `e936037` | Janela virtual (`--sim-only`) | 3,44 ms | 3,33 ms | 0,11 ms | 7,1 ms | 32,6 médio / 28 mínimo |

- **A média fica abaixo de 6 ms** (cerca de metade da meta), mesmo com o combate nos dois sentidos, a absorção e o segundo passe do contorno.
- Ficou um pouco mais rápido que na Etapa 2 porque os aliados e inimigos agora morrem dos dois lados, e a luta se espalha menos em cima do Guardião (menos vizinhos para separar).
- O contorno é desenhado na placa de vídeo (mais um passe por tipo de unidade); o custo dele aparece no FPS, que só o PC vai medir.
- Todas as execuções ficam em `benchmark/history.csv`.

## O que falta / pendências

1. **Playtest do Diogo pelo celular**: publicar o zip no itch.io (página **Restricted**, passos acima), jogar 3 partidas e responder o `PLAYTEST.md` (checklist da Etapa 3 + checklist extra do celular).
2. **Benchmark no PC do Diogo** (`tools/benchmark.sh`, com janela): é ele que decide **3D aprovado ou proposta de 2D**.
3. **Checklists manuais** das Etapas 1, 2 e 3.
4. Pendências da Etapa 1: Godot no Windows, caminho em `tools/godot_path.txt`, modelos de exportação no Windows, `Folkhorde.exe`, teste com controle. (Na nuvem os modelos já estão instalados, e a exportação Web foi feita.)
5. **Tags `etapa-01`, `etapa-02` e `etapa-03`**: só depois dos itens 1 a 4, por ordem do coordenador.
6. **Branch**: o trabalho continua em `claude/eager-ptolemy-c5osbw` (o GitHub ainda não tem `main`).

## Problemas conhecidos

- **Sem fusão, a horda desmorona por volta das ondas 5–6** (no robô parado): os inimigos ficam 8% mais fortes por onda e os aliados convertidos voltam ao nível 1. É esperado nesta etapa; a fusão e as formações vêm nas próximas e devem resolver. Se no playtest ficar difícil cedo demais, dá para baixar `hp_growth_per_wave`/`damage_growth_per_wave` em `data/difficulty_config.tres` (mudança de design: só com aprovação).
- **Começo da partida mais perigoso com a Fúria bloqueada**: o robô que sai andando desde o primeiro segundo perde os 5 Sapos e morre em 32 s (antes chegava a 240 s). Quem fica perto da luta no começo não sente diferença (robô parado: 173 s). Se no playtest o começo ficar difícil demais, duas opções para o coordenador decidir: baixar `unlock_at_allies` (por exemplo para 10) ou dar uma proteção no começo. Não mudei nada além do pedido.
- **Controles de toque provisórios**: num notebook com tela de toque eles também aparecem (é a mesma detecção). O botão de habilidade ainda não faz nada, porque as habilidades vêm depois. O FPS aparece também no computador, até existir o menu de opções (Etapa 10).
- **Interface no celular**: com toque ela fica 1,4× maior, mas ainda foi pensada para tela de computador. Alguns textos (como "próxima em") podem ficar pequenos em celulares menores.
- **Desempenho no celular desconhecido**: 370 unidades + contorno num celular podem ficar abaixo de 45 FPS. A regra do `CLAUDE.md` permite limites menores só para a Web (`crowd_config.tres`), mas isso se decide com o benchmark Web da Etapa 4.
- **O morcego é mais rápido que o Guardião** (7,0 contra 6,0 m/s): não dá para fugir dele. O documento diz "muito alta" sem número.
- **O contorno é uma casca invertida**: nas cápsulas e cubos fica bom, mas em cubos vistos de quina o contorno fica um pouco mais grosso num lado. Bom o bastante para formas simples; revisar quando os modelos de verdade chegarem (Etapa 7).
- **Picos ocasionais acima de 6 ms** no tempo da multidão na nuvem (a média fica em 2,9–3,0 ms). Provavelmente vêm da máquina; conferir no PC.
- **Os aliados ainda não têm formação**: ficam num anel em volta do Guardião (provisório).
- Na nuvem, a janela virtual não consegue desligar o V-Sync nem tem placa de som; o FPS daqui não vale.

## Avaliação de cortes (a partir da Etapa 4, seção 13; só recomendar, nunca cortar sozinho)

Ainda não se aplica.

## Próximos passos

1. Diogo, pelo celular: publicar o zip no itch.io (Restricted), jogar 3 partidas, responder o `PLAYTEST.md` e mandar o veredito.
2. Diogo, no computador: passos "Antes do checklist" das Etapas 1, 2 e 3, `tools/benchmark.sh` e os checklists que dependem do PC.
3. Com o resultado do benchmark do PC: se passar, **3D aprovado**, e o Claude cria as tags `etapa-01`, `etapa-02` e `etapa-03`; se não passar, otimizar dentro da arquitetura e, se mesmo assim não der, propor a migração para 2D (`CLAUDE.md` seção 15).
4. Com o veredito do playtest, o coordenador decide se ajusta algo antes da Etapa 4 (por exemplo, o `unlock_at_allies` da Fúria).
5. **Etapa 4 não começada**: o Diogo manda o prompt depois de jogar e dar o veredito.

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

17. **Velocidades** (conferido na Etapa 3: o documento não dá número, mantido): escala que escolhi: lenta 2,0, média 3,5, alta 5,0, muito alta 7,0 m/s (o Guardião anda a 6,0). Sapo = média (3,5); morcego = muito alta (7,0).
18. **(Substituído na Etapa 3: o documento diz onda 1.)** Morcego com `first_wave = 2` e sapo com `first_wave = 1`. O spawner provisório usa os dois desde o início (pesos 70% / 30%); o campo vale a partir das ondas da Etapa 4.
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
31. **(Substituído na Etapa 3, ver 35.)** Cores ajustadas pelas capturas: aliados (1; 0,72; 0,2) dourados; inimigo dentro da aura mistura 80% de dourado e pulsa; fora da aura, 85% sem cor (cinza).
32. **Correção do coordenador (Etapa 2) aplicada**: feito na nuvem; benchmark de FPS, decisão 3D/2D e tags `etapa-01`/`etapa-02` ficam para o PC; nenhuma tag criada.

Etapa 3:

33. **Documento de design conferido** (`docs/Folkhorde_Design_v3.1.md`): diferenças corrigidas e mantidas na tabela "Comparação com o documento de design", acima.
34. **Passiva do Iberê (Aura +1 m) já ligada**: o documento a dá como passiva fixa; ficou em `ibere.tres` (`passive_aura_bonus`). A aura do Iberê é 5 m (6 m na Fúria).
35. **Legibilidade (correção do coordenador)**: inimigo sempre roxo; dentro da aura, contorno dourado grosso pulsando + borda dourada (fresnel) + um pouco mais claro; fora da aura, contorno cinza fino e um pouco mais escuro; aliado dourado cheio, com brilho, sem contorno. O contorno é um segundo passe do mesmo material (casca invertida), sem nó por unidade. Conferido nas capturas, inclusive com 80 aliados + 87 inimigos misturados.
36. **Absorção**: o aliado **mais perto** do Guardião, a até 3 m, leva o golpe (aliado que já está morrendo no mesmo tick é ignorado). O golpe absorvido pisca o aliado por 0,3 s (flash no alfa da cor da instância).
37. **Golpes no Guardião no mesmo tick**: vale só o maior (vários inimigos batendo juntos não somam além da invencibilidade de 0,5 s).
38. **F5 mudou de sentido**: antes era "invencível"; agora o Guardião leva golpe normalmente, mas a vida não cai abaixo de 1, para dar para ver a barra e a absorção sem morrer.
39. **Fúria com histerese**: liga abaixo de 10 aliados, desliga só com 12 ou mais; troca de cor e tamanho em 0,5 s.
40. **Valores base para aliados**: inimigo convertido volta ao HP e ao dano do `UnitData`, sem o bônus da onda.
41. **Aliados atrasados correm 2,2×** a mais de 5 m do lugar deles (`crowd_config.tres`). Sem isso, andar pela arena deixava a horda para trás.
42. **Anel inicial fixo**: os 5 Sapos começam em posições iguais em volta do Guardião (não usa sorteio).
43. **Ondas provisórias no `spawner_stub`**: usa a duração e a tabela de inimigos vivos do documento; F2 pula a onda. O `WaveManager` da Etapa 4 substitui.
44. **O painel de debug (F1) começa escondido**, para o playtest ver só o HUD.
45. **A tela de Derrota pausa o jogo**; "Tentar de novo" recarrega a cena com uma semente nova.
46. **Correção do coordenador (Etapa 3) aplicada**: feito na nuvem; documento conferido; legibilidade conferida com capturas; nenhuma tag criada; parei antes da Etapa 4.
47. **Fúria bloqueada até 15 aliados (ajuste do coordenador, desvio do documento)**: o documento só diz "< 10 aliados". Agora ela fica disponível só depois que a horda chega a 15 aliados pelo menos uma vez na partida (`unlock_at_allies` em `fury_config.tres`). Uma vez desbloqueada, vale até o fim da partida; "Tentar de novo" começa bloqueada outra vez. Os testes antigos da histerese passaram a desbloquear antes.
48. **Controles de toque**: joystick "flutuante" (nasce onde o dedo encosta, na metade esquerda) em vez de fixo, porque é mais fácil de achar sem olhar. Eles usam `Input.action_press`/`action_release` nas ações do Input Map, então o código do jogo continua lendo só as ações (`CLAUDE.md` seção 12). Só soltam uma ação que eles mesmos apertaram.
49. **Interface 1,4× maior com tela de toque** (`content_scale_factor` da janela, editável no nó `TouchControls`), para os textos ficarem legíveis num celular deitado.
50. **FPS na tela também na versão release** (pedido do coordenador para o celular). Fica em `Settings.show_fps`; o menu de opções da Etapa 10 vai poder desligar.
51. **Zip da Web fora do Git**: o repositório no GitHub é público, e colocar o zip nele seria publicar o jogo. O zip foi enviado direto ao Diogo na conversa; `releases/*.zip` está no `.gitignore`.
52. **Versão do itch.io = release** (sem teclas de debug), porque no celular não há teclado; o benchmark F9 na Web fica para a Etapa 4, com uma build de debug.
53. **Correção do coordenador (teste no celular) aplicada**: Fúria, modelos de exportação 4.8, exportação Web sem threads, controles de toque, FPS na tela, zip e passo a passo do itch.io. Não publiquei nada e não comecei a Etapa 4.

## Resumo para o coordenador (3 a 5 linhas, PT-BR: o que ficou pronto, benchmark, problemas, decisões pendentes)

Etapa 3 feita na nuvem: dano dos inimigos, absorção por aliado a até 3 m, Guardião com 30 HP, tela de Derrota e "Tentar de novo", Fúria (agora **bloqueada até a horda chegar a 15 aliados uma vez**, `unlock_at_allies` no `.tres`), Força da Legião 1/3/9, zoom por `Curve`, dificuldade 1,08^(onda−1), 5 Sapos iniciais, legibilidade refeita e conferida em capturas; valores conferidos com o documento v3.1. Para o teste no celular: modelos de exportação 4.8, exportação Web sem threads (zip de 9,4 MB, testado num celular simulado), joystick e botão de toque só com tela de toque, FPS na tela; **80 testes passando**, `validate.sh` limpo. **Multidão a 2,9–3,0 ms com 120 + 250 (meta 6 ms)**; FPS no PC e no celular ainda não medidos. **Atenção:** com a Fúria bloqueada, o robô que sai andando desde o começo morre em 32 s (antes 240 s); se o playtest confirmar, avaliar `unlock_at_allies` menor. Pendente: playtest do Diogo, benchmark no PC (3D/2D) e as tags; Etapa 4 não começada.

## Anexo: o que foi feito na Etapa 2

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

### Resultado das validações da Etapa 2 na nuvem

- `tools/validate.sh`: **OK, zero erros e zero avisos** (44 arquivos carregados, cena principal rodada por 300 frames).
- `tools/test.sh`: **OK, 56 de 56 testes passaram.** Os testes novos acharam e eu corrigi um erro de verdade: a fila de "zerar a interpolação" podia estourar quando muitas unidades nasciam e morriam entre dois ticks.
- **Procura no código** (critério 4): `CharacterBody3D` só aparece no Guardião (`scripts/gameplay/guardian.gd` e `scenes/main/guardian.tscn`); `RigidBody3D`, `Area3D`, `NavigationAgent3D`, `AnimationPlayer`, `AnimationTree` e `Skeleton3D` não aparecem em lugar nenhum. As unidades comuns não têm nó, `Timer` nem `_process` próprio. Um teste automático repete essa procura.
- **Critério 5** (conversão dentro, Luz fora): coberto pelos testes e visto nas capturas; falta o Diogo ver na tela (checklist).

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

