# PROGRESSO — Folkhorde

## Etapa atual: 4 — Ondas, fusão, formações, XP, armas, loja (status: pronta na nuvem, sem tag)

Tudo o que o prompt da Etapa 4 pede e que dá para fazer e medir na nuvem está pronto, testado e no GitHub, junto com a correção do coordenador: orçamento de desempenho medido e registrado, vídeo do robô de teste em `docs/videos/`, versão Web testada na nuvem. **Faltam o checklist da Etapa 4 (no computador e no celular) e o benchmark de FPS no PC e na Web de verdade.** Por ordem do coordenador, **nenhuma tag foi criada** e **a Etapa 5 não foi começada**.

## Histórico de etapas (uma linha por etapa: data, tag, resumo)

- 2026-12-21, sem tag (pendente): Etapa 1 feita na nuvem, pelo celular. Projeto, Guardião, câmera, debug, scripts, testes e presets prontos; faltam a exportação Windows e o checklist manual.
- 2026-12-21, sem tag (pendente): Etapa 2 feita na nuvem. Multidão (CrowdManager), conversão pela Aura, ataque automático do Guardião, benchmark e 56 testes prontos; multidão a 3,4–3,7 ms por tick na nuvem (meta: até 6 ms); falta o benchmark de FPS no PC.
- 2026-12-21, sem tag (pendente): Etapa 3 feita na nuvem. Inimigos causam dano, aliados absorvem golpes, morte do Guardião com tela de Derrota, Fúria, Força da Legião, zoom dinâmico, HUD, valores conferidos com o documento de design; ajuste do coordenador (Fúria só depois de 15 aliados), controles de toque, contador de FPS e versão Web em zip para o itch.io; 80 testes; multidão a 2,9–3,0 ms por tick; faltam o playtest e o benchmark no PC.
- 2026-12-21, sem tag (pendente): Etapa 4 feita na nuvem. 15 ondas em `.tres`, fusão em veteranos, 3 formações, Onça e Saci, habilidades por dados, projéteis do Morcego, XP e cartas, Zarabatana e Borduna, 4 Dons, Luz no chão com ímã, loja com 4 relíquias; robô de teste e vídeo; 116 testes; multidão a 4,2 ms por tick, CPU 7,7 ms, 30 draw calls, 87 mil triângulos (tudo dentro do orçamento); faltam o checklist e o FPS no PC e na Web.

## O que foi feito nesta etapa

Trabalho feito numa sessão na nuvem (Linux, sem tela), com a mesma Godot **4.8.stable.official.6b1d9928d**. Números de jogo conferidos com `docs/Folkhorde_Design_v3.1.md`; o que o documento não dá, eu escolhi e deixei no `.tres` (lista em "Decisões e desvios").

- **15 ondas de verdade** (`scripts/data/wave_data.gd` + `data/waves/wave_01.tres` … `wave_15.tres`, juntas em `data/waves/wave_set.tres`; quem roda é o `WaveManager`, que substituiu o `spawner_stub`):
  - Duração: onda 1 = 20 s, +5 s por onda, no máximo 60 s. **As ondas 5 e 10 (chefes) rodam como ondas normais de 40 s e a 15 como onda normal de 60 s** (marcadas com `is_boss_wave` e `boss_id` nos dados; os chefes vêm nas próximas etapas).
  - Inimigos vivos ao mesmo tempo: 20, 30, 45, 50, 40, 60, 75, 90, 100, 80, 120, 135, 150, 170, 170.
  - Mistura: ondas 1–3 Sapo/Morcego (70/30); ondas 4–5 com Onça (50/25/25); da onda 6 em diante com Saci (40/20/20/20). **As ondas 8 e 9 usam só os 4 tipos.** A onda 3 abre com 25 Sapos de uma vez e a 13 tem "horda" (dobro de inimigos por 15 s).
  - Elites (ondas 3, 7, 9, 12, 14) e a maldição da Cuca (12–14) já estão marcadas nos dados, mas só funcionam nas etapas delas.
  - **F2 termina a onda atual** (abre a loja e depois começa a próxima).
  - No fim de cada onda: os inimigos que sobraram vão embora, os projéteis somem, **toda a Luz do chão vem para o Guardião** e abre a **Loja**. Depois da onda 15 aparece a tela provisória de vitória ("Amanhecer!").
- **Fusão** (`CrowdManager.fuse()`): **3 aliados do mesmo tipo e nível viram 1 veterano** do nível seguinte (máximo nível 3), no ponto médio dos três. O veterano tem **2,5× a vida e o dano** por nível, fica **25% maior** por nível e ganha **faixas claras no corpo** (shader: 1 faixa no nível 2, 2 no nível 3). Avisa `units_merged`.
  - Quando a horda está cheia e um inimigo vai ser convertido, o jogo funde o tipo mais numeroso para abrir vaga. Se não der para fundir nada, ganha **+5 de Luz**.
  - Na primeira fusão da partida aparece por 2 s o aviso **"3 iguais = 1 veterano!"**.
- **Formações** (`scripts/data/formation_data.gd` + `data/formations/*.tres`): **Escudo** (anel apertado em volta, padrão), **Investida** (cunha à frente do Guardião, +20% de dano) e **Caçada** (espalhada, caça até 12 m).
  - Destravam na **onda 4** com um aviso na tela. **Q / E** (LB / RB no controle; no celular, o botão "Formação") trocam. O HUD mostra a formação atual.
  - As estatísticas guardam se a partida **usou o Escudo** (`used_escudo`) e o tempo em cada formação.
- **Habilidades por dados** (`scripts/data/ability_data.gd` e família, instâncias em `data/abilities/`), sem `if tipo == "saci"` no código:
  - **Sapo**: salto até um inimigo a até 4 m (`LeapAbility`).
  - **Morcego**: aliado rouba 1 de vida por golpe (`LifestealOnHit`); inimigo **atira projéteis** no Guardião (`ProjectileAttackData`), e **aliados no caminho bloqueiam** o tiro.
  - **Onça** (nova, `data/units/onca.tres`): HP 45, dano 10, rápida, **bote a cada 4 s com dano ×2** (`DashAbility`); aparece a partir da onda 4.
  - **Saci** (novo, `data/units/saci.tres`): HP 30, dano 5, rápido, **redemoinho a cada 6 s que puxa inimigos a até 3 m por 1,5 s** (`VortexPullAbility`); aparece a partir da onda 6.
  - Valem para aliado e para inimigo (o Saci aliado puxa inimigos; o inimigo puxa aliados).
- **Projéteis** (`scripts/systems/projectile_system.gd`): reaproveitados de um conjunto fixo de 160, desenhados num `MultiMesh` só, sem nó por tiro.
- **XP e nível** (`scripts/progression/level_up_system.gd`, `data/xp_config.tres`): inimigo comum dá 1, elite 10, chefe 50. O próximo nível pede **10 + 6 × (nível − 1)**. A **barra de XP** fica embaixo da Força da Legião, com o nível.
- **Subir de nível**: o jogo **pausa** e mostra **3 cartas** (1 / 2 / 3, mouse ou controle). Sempre **pelo menos 1 Arma e pelo menos 1 Dom** quando houver. **1 troca grátis** por nível e **"Pular" dá +10 de Luz**. Espaços: **4 armas + 4 Dons**, níveis 1 a 5. Avisa `level_up`.
- **Armas** (`scripts/weapons/`, dados em `data/weapons/`):
  - **Zarabatana** (inicial): 8 de dano, 1,5 por segundo, alcance 8 m. Níveis: +1 dardo, +dano, +velocidade.
  - **Borduna**: golpe giratório de 12 de dano em raio de 2,5 m a cada 2 s, com um anel visível. Níveis: +raio, +dano, e **empurra os inimigos** nos níveis altos.
- **Dons** (`data/boons/`): **Aura Ampla** (+0,5 m de aura), **Fileiras Maiores** (+8 no limite da horda), **Sangue Valente** (+8% de dano dos aliados), **Couro Grosso** (+10% de vida dos aliados), por nível.
- **Modificadores de atributo** (`scripts/systems/stat_modifiers.gd`, em `GameState.stats`): Dons e relíquias são só dados (`StatModifierData`) que somam num lugar só; as próximas armas, totens e evoluções usam o mesmo caminho.
- **Luz no chão** (`scripts/systems/luz_pickups.gd`): inimigo morto **fora da aura** deixa Luz no chão; ela **vem até o Guardião a 2 m** (ímã) e é recolhida sozinha no fim da onda. Também num `MultiMesh` só, com conjunto fixo.
- **Loja** (`scripts/shop/`, `data/shop_config.tres`): **4 ofertas**, **trocar ofertas** custa 3 de Luz (+2 a cada troca na mesma loja), **travar** uma oferta (ela continua na próxima loja), **preços +6% por onda** e **cor por raridade**. A oferta é "plugável" (`ShopOffer`): Totens e Treinar entram depois sem mexer na loja.
  - **4 relíquias** (`data/relics/`): **Dente do Lobisomem** (aliados atacam 10% mais rápido), **Escama da Iara** (aura +1 m), **Casco do Jabuti** (Guardião recebe −20% de dano e +10 de vida), **Olho da Coruja** (ímã de Luz +60%). Cada uma só pode ser comprada uma vez.
- **HUD**: tempo restante da onda, nível e barra de XP, formação atual, e um aviso curto no meio da tela (`scripts/ui/toast.gd`). Telas novas: cartas (`level_up_screen.gd`) e loja (`shop_screen.gd`), com foco para o controle.
- **Controles de toque**: botão novo **"Formação"** (troca para a próxima), acima do botão de habilidade.
- **Robô de teste** (`scripts/debug/autoplay_bot.gd`, só em build de debug, com `-- --autoplay`): anda em círculos, escolhe cartas (às vezes troca), compra e troca ofertas na loja, trava uma oferta, muda de formação a cada 9 s e escreve relatórios `[bot]` na Saída. Comandos no `README.md`.
- **Benchmark com os monitores da Godot**: além do tempo da multidão, agora grava **CPU por quadro (processo + física), draw calls e triângulos** no `benchmark/history.csv`, e o `tools/benchmark.sh` avisa se algum passar do orçamento do coordenador. O benchmark agora tem a Zarabatana atirando e os projéteis do Morcego.
- **Vídeo** do robô jogando: `docs/videos/etapa-04_robo.mp4` 37 s, 1280×720, 2,7 MB: onda 4 com as formações destravadas, o robô trocando entre Investida, Caçada e Escudo, a Borduna girando, a Luz no chão vindo até o Guardião, uma tela de cartas e a loja no fim da onda. Gravado com o Movie Maker da Godot numa janela virtual da nuvem e convertido para MP4. **O FPS que aparece no vídeo (13–14) não vale**: é a renderização por software da nuvem; o vídeo em si roda liso a 30 quadros por segundo.
- **Capturas** em `docs/screenshots/` `etapa-04_cartas.png` (tela de subir de nível), `etapa-04_loja.png` (loja; foi depois desta captura que escondi os botões do espaço vazio), `etapa-04_formacoes.png` (4 quadros: onda 2, Investida, Caçada com a Borduna girando, Escudo), `etapa-04_veteranos.png` (os 4 tipos nos níveis 1, 2 e 3: o veterano é maior e tem 1 ou 2 faixas brancas; Força da Legião 52 = 4 × (1 + 3 + 9)) `etapa-04_web_benchmark_nuvem.png` (o benchmark F9 na versão Web, no Chromium da nuvem) e `etapa-04_web_celular_cartas.png` (a versão release num celular simulado, com a tela de cartas e o botão "Formação").
- **Testes novos** (`tests/test_progression.gd` e `tests/test_crowd_etapa4.gd`, mais um no `test_touch_controls.gd` e um no `test_main_scene.gd`): fusão (3 → 1 no centro, nível máximo, vida e tamanho do veterano, horda cheia funde o mais numeroso, +5 de Luz quando não dá), curva de XP, regras do sorteio de cartas (1 arma + 1 Dom, espaços cheios, níveis máximos, mesma semente = mesmas cartas), troca grátis e "Pular", preço da loja (+6% por onda) e custo da troca (3, 5, 7…), travar oferta, relíquia única, duração das ondas lida dos dados, soma dos modificadores de atributo, formações (anel, cunha à frente, destravar na onda 4, `used_escudo`), salto do Sapo, bote da Onça, redemoinho do Saci, roubo de vida, projétil bloqueado por aliado, Borduna empurrando, Luz no chão e ímã, e partida da cena principal passando pelas cartas e pela loja.

### Resultado das validações na nuvem

- `tools/validate.sh`: **OK, zero erros e zero avisos** (137 arquivos carregados, cena principal rodada por 300 frames).
- `tools/test.sh`: **OK, 116 de 116 testes passaram.**
- **Robô de teste jogando a partida de verdade** (sem tela, `--fixed-fps 60`, da onda 1 até a 9):
  - Semente 123, andando em círculos, **sem invencibilidade**: **jogou da onda 1 até a 9 sem nenhum erro** e chegou vivo ao fim da onda 9 com 80 aliados (horda cheia), 22 fusões, nível 20, 19/40 de vida e 484 de Luz.
  - Semente 123 invencível: ondas 1 a 9 sem erro.
  - Semente 7: morreu na onda 5 (121 s, força máxima 27). Robô parado no meio: morreu na onda 3 (60 s, força máxima 38).
  - Nenhuma linha de erro ou aviso em nenhuma das execuções. O robô é burro (não foge, não mira): serve para achar erro, não para medir dificuldade.

## Checklist manual da Etapa 4 (para o Diogo testar)

### Antes do checklist (no computador)
1. Faça antes os passos "Antes do checklist" das Etapas 1, 2 e 3, mais abaixo (Godot 4.8 no Windows, projeto aberto).
2. Abra o projeto na Godot e clique em ▶ (**Executar projeto**). Não aperte F5 durante o checklist (ele deixa o Guardião sem morrer).
3. **Fusão**: ela só acontece com a **horda cheia** (80 aliados). Numa partida normal isso leva algumas ondas. Para ver mais rápido: aperte **F4** uma vez (cria 100 aliados + 100 inimigos e enche a horda); nas conversões seguintes, de 3 em 3 iguais viram 1 veterano maior, com faixas claras no corpo.
4. **Formações**: chegue à onda 4 (ou aperte **F2** três vezes para pular as ondas 1 a 3; cada F2 abre a loja, clique em **Próxima onda**).
5. **Vida do Sapo**: na Godot, no painel **Sistema de Arquivos** (embaixo à esquerda), abra `data` → `units` → dê dois cliques em `sapo.tres`. No **Inspetor** (à direita), mude **Max Hp** (por exemplo de 20 para 200), aperte **Ctrl+S** e clique em ▶ de novo. Os Sapos devem demorar muito mais para morrer. Depois volte o valor para 20 e salve.
6. **Versão Web**: siga "Versão Web: celular e benchmark (F9)", mais abaixo.

### Checklist da Etapa 4
- [ ] A onda 1 dura cerca de 20 s e cada onda seguinte dura um pouco mais.
- [ ] Depois de cada onda aparece a loja com 4 ofertas; consigo comprar, rerolar (o preço do reroll sobe) e travar uma oferta.
- [ ] Inimigos mortos fora do círculo deixam Luz no chão; ao passar perto, ela vem até mim.
- [ ] Na primeira fusão apareceu "3 iguais = 1 veterano!" e 3 unidades viraram 1 maior.
- [ ] Na onda 4 as formações destravaram; Q/E (ou LB/RB) troca entre Escudo, Investida e Caçada e dá para ver a diferença.
- [ ] Onças aparecem a partir da onda 4 e dão bote; Sacis aparecem na onda 6 e puxam inimigos.
- [ ] Morcegos inimigos atiram no Guardião e os aliados no caminho bloqueiam.
- [ ] Ao subir de nível o jogo pausa e aparecem 3 cartas; escolhi com 1/2/3, com o mouse e com o controle.
- [ ] O reroll grátis e o "Pular" (+10 de Luz) funcionam.
- [ ] Peguei a Borduna e vi o golpe giratório em volta do Guardião.
- [ ] Mudei a vida do Sapo no arquivo data/units/sapo.tres pelo Inspector e o jogo mudou sem mexer em código.
- [ ] Joguei da onda 1 até a 9 sem erro.
- [ ] Abri a versão Web no navegador seguindo os passos e o jogo rodou; FPS do benchmark Web (F9): ______

Dicas: no jogo, "rerolar" aparece como **Trocar ofertas** (loja) e **Trocar cartas** (cartas). A **Onça** é o cilindro roxo; o **Saci** é a cápsula roxa. O Morcego é a cápsula pequena que voa; os tiros dele são bolinhas lilás. Nas telas de cartas e de loja, no controle, use o direcional para mudar o foco e **A** para confirmar (1 / 2 / 3 também funcionam no teclado).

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

## Versão Web: celular e benchmark (F9)

Desta vez há **dois zips** (nenhum vai para o GitHub, porque o repositório é público; os dois foram enviados direto na conversa do app do Claude):

- **`folkhorde-web-etapa04.zip`** (release, sem teclas de debug): para jogar no celular e mostrar para outras pessoas.
- **`folkhorde-web-etapa04-debug.zip`** (debug, com F1 a F9): para o **benchmark Web (F9)**, que precisa de teclado. Use num computador (o seu ou outro qualquer, com Chrome ou Edge).

Para gerar de novo: `tools/package_web.sh` (release) e `tools/package_web.sh debug`.

### Passo 1: atualizar a página do itch.io com a versão da Etapa 4 (pelo celular)
1. Na conversa com o Claude, toque no cartão **`folkhorde-web-etapa04.zip`** → **Baixar** (no iPhone: **Salvar em Arquivos**). Não descompacte.
2. Entre em **itch.io** → menu → **Dashboard** → no projeto **Folkhorde (teste)**, toque em **Edit**.
3. Em **Uploads**, no arquivo antigo (`folkhorde-web-etapa03.zip`), toque no **X** (ou **Delete**) para tirar ele.
4. Toque em **Upload files** e escolha o `folkhorde-web-etapa04.zip`. Espere a barra terminar e marque **This file will be played in the browser**.
5. Confira que **Visibility & access** continua em **Restricted** e toque em **Save**.
6. Abra a página (**View page**) → **Run game**. **O que deve aparecer**: o mesmo começo da Etapa 3, agora com a barra azul de XP embaixo da Força da Legião e "faltam 0:20" no canto direito. Quando passar de nível, aparecem 3 cartas: toque numa. No fim da onda aparece a **Loja**: toque em **Próxima onda** para seguir. A partir da onda 4, o botão **Formação** (à direita, acima do botão de habilidade) troca a formação.
7. Se ainda não tem a página, siga primeiro "Como publicar no itch.io (pelo celular)", logo abaixo, com o zip novo.

### Passo 2: benchmark Web (F9), num computador
1. No itch.io, crie **outro** projeto, do mesmo jeito do passo a passo abaixo, com o título `Folkhorde (debug)`, **Kind of project: HTML**, visibilidade **Restricted**, e envie o **`folkhorde-web-etapa04-debug.zip`** (marque **This file will be played in the browser**).
2. No computador, entre no itch.io com a sua conta, abra essa página e clique em **Run game**. Espere o jogo começar e **clique uma vez dentro do jogo** (para o teclado funcionar nele).
3. Aperte **F9**. **O que deve aparecer**: a arena inteira vista de longe, com muitas unidades lutando, e no alto à esquerda "[DEBUG] Benchmark: aquecendo..." e depois "medindo 30 s...".
4. Espere uns 35 segundos sem mexer. Aparece o resultado: **"FPS médio: …"**. Anote esse número no último item do checklist (a meta é **45 ou mais**). Se puder, tire um print do quadro todo e me mande.
5. Aperte **Esc** para voltar ao jogo.

## Como publicar no itch.io (pelo celular)

O site do itch.io é em inglês. Os nomes dos botões abaixo estão do jeito que aparecem lá.
1. Abra o navegador do celular (Chrome ou Safari) e entre em **itch.io**. Se não tiver conta, toque em **Register** e crie uma; se tiver, toque em **Log in**.
2. Toque no menu (☰ ou na sua foto, no alto) → **Dashboard** → **Create new project**.
3. Preencha:
   - **Title**: `Folkhorde (teste)`.
   - **Kind of project**: escolha **HTML** (muito importante: é isso que faz o jogo abrir no navegador).
   - **Release status**: **Prototype** ou **In development**.
   - **Pricing**: **No payments**.
4. Em **Uploads**, toque em **Upload files**, escolha o zip que você baixou e espere a barra terminar.
5. Logo abaixo do arquivo enviado, marque **This file will be played in the browser**.
6. Em **Embed options**:
   - **Viewport dimensions**: `1280` × `720`.
   - Marque **Mobile friendly** e, em **Orientation**, escolha **Landscape** (deitado).
   - Marque **Fullscreen button**.
   - Deixe **SharedArrayBuffer support** **desmarcado** (o jogo não usa threads, não precisa).
7. Lá embaixo, em **Visibility & access**, escolha **Restricted** (só você e quem você autorizar vê a página). **Não escolha Public.**
8. Toque em **Save & view page**.
9. Toque em **Run game**, depois no botão de tela cheia (o quadradinho com setas), e **deite o celular**. Se aparecer tela preta, erro ou ficar travado no carregamento, tire um print e me mande.

## Benchmark (últimos resultados: Windows e, a partir da Etapa 4, Web)

**Windows: ainda não medido** (depende do PC do Diogo). Meta: FPS médio ≥ 60, mínimo ≥ 50, multidão ≤ 6 ms.

**Web de verdade: ainda não medido** (passo a passo acima; meta ≥ 45 FPS). O teste na nuvem só prova que a versão Web carrega e roda o benchmark sem erro.

### Orçamento de desempenho do coordenador (nuvem, 120 aliados + 250 inimigos, 30 s)

Lidos dos monitores de desempenho da Godot (`Performance`) e gravados no `benchmark/history.csv`.

| Medida | Limite | Medido | Resultado |
|---|---|---|---|
| CPU por quadro (processo + física) | ≤ 8 ms | **7,73 ms** (sem janela) | ✅ dentro, mas perto do limite |
| Draw calls | ≤ 100 | **30** (máximo 31) | ✅ |
| Triângulos | ≤ 500 mil | **87 mil** (máximo 88,5 mil) | ✅ |
| Multidão (simulação + buffer) | ≤ 6 ms | **4,24 ms** (sem janela) / 4,26 ms (janela virtual) | ✅ |

- **Nenhum número passou do limite.** O mais apertado é a CPU: 7,73 ms de 8.
- **Como ler a CPU**: a Godot atualiza esses monitores uma vez por segundo, com o maior valor daquele segundo, então a média é "do pior quadro de cada segundo" (é pessimista). Na janela virtual a CPU dá 55 ms, mas ali ela inclui o desenho feito por software (sem placa de vídeo), então **a CPU que vale é a do modo sem janela**. Já draw calls e triângulos só existem com janela (sem janela dão 0), então valem os da janela virtual.
- A multidão subiu de 2,9–3,0 ms (Etapa 3) para 4,2 ms: são as habilidades (salto, bote, redemoinho), os tiros e os 4 tipos. O benchmark agora também tem a Zarabatana atirando e os projéteis do Morcego.

### Tabela completa (nuvem)

| Etapa | Commit | Modo | Multidão (média) | Simulação | Buffer | Pico | CPU | Draw calls | Triângulos | FPS (não vale) |
|---|---|---|---|---|---|---|---|---|---|---|
| 4 | `8c55b4d`+ | Sem janela (`--headless`) | **4,24 ms** | 4,10 ms | 0,14 ms | 14,0 ms | **7,73 ms** | — | — | — |
| 4 | `8c55b4d`+ | Janela virtual (`--sim-only`, Xvfb + llvmpipe) | **4,26 ms** | 4,12 ms | 0,13 ms | 10,5 ms | (55 ms, não vale) | **30** | **87.163** | 22,5 médio / 15 mínimo |
| 4 | `8c55b4d`+ | **Web**, F9 no Chromium da nuvem (SwiftShader) | 5,46 ms | 5,30 ms | 0,16 ms | 8,5 ms | (17 ms, não vale) | 30 | 87.119 | 11,1 médio / 9 mínimo |
| 3 | `6abca1e` | Sem janela (`--headless`) | 2,98 ms | 2,88 ms | 0,10 ms | 9,3 ms | — | — | — | — |
| 3 | `6abca1e` | Janela virtual (`--sim-only`) | 2,91 ms | 2,82 ms | 0,10 ms | 7,4 ms | — | — | — | 33,3 / 31 |
| 2 | `e936037` | Sem janela (`--headless`) | 3,70 ms | 3,57 ms | 0,13 ms | 16,9 ms | — | — | — | — |

(`8c55b4d`+ = o código desta etapa antes do commit final; só textos e a tela da loja mudaram depois.)

- **Web na nuvem**: a versão Web (debug) carregou, rodou a partida e o benchmark F9 até o fim, sem erro (só avisos de desempenho do WebGL do navegador por software). O FPS (11) não vale nada: é placa de vídeo por software. O que vale é a **multidão em WebAssembly: 5,46 ms por tick**, cerca de 30% mais lenta que a versão nativa, e já perto dos 6 ms. Ver "Problemas conhecidos".
- **Não mudei os limites da Web** (`crowd_config.tres`): a regra é baixar só se o benchmark Web de verdade der menos de 45 FPS, e o número da nuvem não serve para decidir.

## O que falta / pendências

1. **Checklist da Etapa 4** (no computador e no celular) e o **FPS do benchmark Web (F9)** num navegador de verdade (passos acima).
2. **Benchmark no PC do Diogo** (`tools/benchmark.sh`, com janela): é ele que decide **3D aprovado ou proposta de 2D**.
3. **Playtest e checklists** das Etapas 1, 2 e 3 (o coordenador aprovou as etapas sem tag; os checklists ficam para quando o Diogo estiver no computador).
4. Pendências da Etapa 1: Godot no Windows, caminho em `tools/godot_path.txt`, modelos de exportação no Windows, `Folkhorde.exe`, teste com controle.
5. **Tags**: nenhuma criada, por ordem do coordenador.
6. **Branch**: o trabalho continua em `claude/eager-ptolemy-c5osbw` (o GitHub ainda não tem `main`).

## Problemas conhecidos

- **Equilíbrio ainda cru**: o robô de teste chegou ao fim da onda 9 com uma semente, mas morreu na onda 5 com outra, e parado no meio morreu na onda 3. O robô não foge nem escolhe bem, então isso não mede a dificuldade de verdade; o ajuste fino é da Etapa 11. Os números estão todos nos `.tres`.
- **Tiros do Morcego ajustados por mim**: o documento não dá números para o tiro. Com o primeiro chute (um tiro por segundo), o robô parado morria em 13 s só de tiros. Ficou: alcance 6,5 m, um tiro a cada 2,5 s, 60% do dano do Morcego, velocidade 9 m/s (`data/abilities/morcego_shot.tres`). Os tiros **não são absorvidos** pelos aliados perto do Guardião: só bloqueia quem está **no caminho**.
- **A fusão só aparece com a horda cheia** (80 aliados), como o prompt pede. Numa partida normal isso leva algumas ondas (o robô fez a primeira fusão perto da onda 8). Para o checklist, o F4 enche a horda. Se o coordenador quiser fusão desde o começo (o documento fala em "fusão automática"), basta trocar `fusion_mode` para `ALWAYS` no `crowd_config.tres`: já está pronto e testado.
- **A loja fica vazia depois de comprar as 4 relíquias**: nesta etapa só existem 4, e cada uma só pode ser comprada uma vez. Depois disso aparecem espaços "Esgotado" e a Luz só acumula (o robô terminou a onda 9 com 484). Totens, Treinar e as outras relíquias vêm nas próximas etapas.
- **Desempenho no celular é o maior risco**: a multidão em WebAssembly levou 5,5 ms por tick na nuvem (nativo: 4,2 ms). A física roda 60 vezes por segundo; num celular mais lento, cada tick pode passar de 10 ms, e aí não cabem 45 FPS. Se o F9 no celular ou no PC der menos de 45 FPS, o próximo passo é baixar os limites só da Web (ligar `use_web_overrides` e baixar `web_ally_cap_hard`/`web_enemy_cap` no `crowd_config.tres`), como o `CLAUDE.md` permite.
- **CPU perto do orçamento** (7,7 de 8 ms na nuvem): as próximas etapas (elites, purificação, chefes, juice) vão somar. Já tenho candidatos de otimização dentro da arquitetura (separação com menos vizinhos, mira escalonada mais espaçada) para quando precisar.
- **O botão de habilidade do toque ainda não faz nada** (a habilidade do Guardião vem depois). O botão "Formação" só troca para a próxima (no teclado e no controle dá para ir e voltar).
- **Tela de vitória provisória** ("Amanhecer!") depois da onda 15; os chefes das ondas 5, 10 e 15 ainda não existem (são ondas normais).
- **O aviso "3 iguais = 1 veterano!" aparece uma vez por partida**, não uma vez para sempre: ainda não há save (Etapa 10).
- **O morcego é mais rápido que o Guardião** (7,0 contra 6,0 m/s): não dá para fugir dele. O documento diz "muito alta" sem número.
- **O contorno é uma casca invertida**: em cubos vistos de quina fica um pouco mais grosso num lado. Revisar quando os modelos de verdade chegarem (Etapa 7).
- **Picos ocasionais acima de 6 ms** no tempo da multidão na nuvem (a média fica em 4,2 ms). Provavelmente vêm da máquina; conferir no PC.
- Na nuvem, a janela virtual não consegue desligar o V-Sync nem tem placa de som; o FPS daqui não vale.

## Avaliação de cortes (a partir da Etapa 4, seção 13; só recomendar, nunca cortar sozinho)

**Recomendação: não cortar nada agora.** A Etapa 4 entregou tudo o que pedia, inclusive a Caçada (item 3 da ordem de cortes), que já está pronta e testada: cortá-la agora não economiza nada.

Para o coordenador acompanhar:
1. **Itens 1 e 2 (desafios 8 a 12 do Caderno e a Jaci)** são os cortes mais baratos e os primeiros a avaliar se alguma etapa atrasar. Sugiro decidir sobre a **Jaci** até a Etapa 6, porque um segundo guardião mexe em arma inicial, habilidade e testes.
2. **Item 6 (relíquias 9 a 12)**: a loja já é "plugável" e as relíquias são só dados, então manter custa pouco; só vale cortar se faltar tempo para os efeitos com gatilho.
3. **Itens 7 a 9 (evoluções de tribo, Dons Tribais, evoluções de arma)** são os mais caros que ainda estão na lista. Se a Etapa 8 ou 9 apertar, são os que mais economizam.
4. **Desempenho na Web** não é corte de conteúdo: se o celular não aguentar, a regra é baixar os limites de unidades só na Web.

## Próximos passos

1. Diogo, pelo celular: atualizar o itch.io com o `folkhorde-web-etapa04.zip` e jogar algumas ondas (cartas, loja, formações).
2. Diogo, num computador: criar a página `Folkhorde (debug)` com o zip de debug, rodar o **F9** e anotar o FPS médio.
3. Diogo, no seu computador: checklist da Etapa 4 e os pendentes das Etapas 1 a 3, mais o `tools/benchmark.sh`.
4. Com o FPS da Web: se der menos de 45, baixar os limites só da Web; se der 45 ou mais, manter.
5. **Etapa 5 não começada**: o Diogo manda o prompt quando quiser.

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

Etapa 4:

54. **Arquivos provisórios substituídos e apagados** (todos criados por mim nas Etapas 2 e 3, e o prompt pede para trocar): `spawner_stub.gd`, `spawner_stub_data.gd`, `data/waves/spawner_stub.tres` (viraram o `WaveManager` com `WaveData`) e `guardian_auto_attack.gd` (virou a Zarabatana, no `WeaponSystem`).
55. **Ondas de chefe (5, 10 e 15)** rodam como ondas normais (40, 40 e 60 s), marcadas com `is_boss_wave` e `boss_id` nos `.tres`. A onda 10 pela fórmula daria 60 s; o prompt pede 40 s, e ficou 40.
56. **Elites, horda e maldição da Cuca**: elites (ondas 3, 7, 9 com 1; 12 e 14 com 2) e maldição (12–14) ficam marcadas nos dados, sem efeito até as etapas delas. A "horda" da onda 13 (dobro de inimigos por 15 s) e a abertura da onda 3 (25 Sapos) já funcionam, porque são só números de nascimento.
57. **Mistura de inimigos por onda** (o documento não dá porcentagens): ondas 1–3 Sapo/Morcego 70/30; 4–5 Sapo/Morcego/Onça 50/25/25; 6 em diante os 4 tipos 40/20/20/20.
58. **Fim de onda**: os inimigos que sobraram somem (sem Luz, sem conversão), os tiros somem e toda a Luz do chão vem para o Guardião antes da loja. Assim a loja abre com a Luz da onda inteira, e a próxima onda começa limpa.
59. **Fusão quando a horda está cheia** (`fusion_mode = WHEN_FULL`, padrão). O documento fala em "fusão automática"; o prompt diz "quando a horda estiver cheia, fundir o tipo mais numeroso". Segui o prompt. O modo `ALWAYS` (fundir assim que existirem 3 iguais) está pronto no `crowd_config.tres`.
60. **Veterano**: vida e dano × 2,5 por nível (nível 3 = × 6,25), tamanho +25% por nível, marcado no shader com 1 ou 2 faixas claras; nasce no ponto médio dos 3.
61. **Formações**: Escudo = anel de 1,5 a 2,5 m e caça até 4,5 m; Investida = cunha 4 m à frente, +20% de dano; Caçada = anel de 3 a 7 m e caça até 12 m. Os números são meus (o documento descreve, sem números) e ficam em `data/formations/`. O "usou Escudo" só conta depois de 3 s seguidos no Escudo após o destravamento, para não contar a formação padrão sozinha.
62. **Habilidades**: Sapo salta com dano ×1,5 (recarga 3 s); bote da Onça a 15 m/s; redemoinho do Saci com força 3,5. Números meus, nos `.tres` de `data/abilities/`.
63. **Tiro do Morcego inimigo**: alcance 6,5 m (ele para a 4 m e atira), um tiro a cada 2,5 s, 60% do dano, 9 m/s. Números meus, depois de testar (ver "Problemas conhecidos"). Inimigos que atiram sempre miram o Guardião. Os tiros não passam pela absorção: só o aliado no caminho bloqueia.
64. **Empurrão da Borduna cancela salto e bote** em andamento (senão o inimigo "atravessava" o empurrão). Empurra a partir do nível 3.
65. **Relíquias únicas**: cada relíquia só aparece até ser comprada. Preços base meus (o documento não dá): Olho da Coruja 16, Dente do Lobisomem 20, Casco do Jabuti 22, Escama da Iara 24 de Luz, +6% por onda.
66. **Aura limitada a 7 m** (`aura_radius_max` no `ibere.tres`) antes da Fúria, para Aura Ampla + Escama da Iara não cobrirem a arena.
67. **Cartas**: quando faltam armas ou Dons para oferecer (espaços cheios ou tudo no nível 5), as cartas que sobram vêm do outro tipo; sem nada para oferecer, só o "Pular". Cartas sorteadas pela RNG de cartas (mesma semente = mesmas cartas).
68. **O aviso de fusão aparece uma vez por partida** (o prompt diz "uma vez só"; sem save, "para sempre" fica para a Etapa 10).
69. **Tela de vitória provisória** ("Amanhecer!") depois da onda 15, reaproveitando a tela de Derrota.
70. **Botão "Formação" no toque** (troca para a próxima), porque sem ele o celular não teria formações. Não muda nada no teclado e no controle.
71. **Robô de teste** (`--autoplay`, só em build de debug): ferramenta para achar erros, gravar o vídeo e testar a partida inteira na nuvem. Não entra na build release.
72. **Monitores de desempenho no benchmark** (CPU, draw calls, triângulos) e aviso de orçamento no `benchmark.sh` (não reprova a etapa, só avisa, porque o orçamento é do coordenador).
73. **Zip Web de debug** (`tools/package_web.sh debug`) para o benchmark F9 na Web; o zip release continua sem as teclas de debug.
74. **Correção do coordenador (Etapa 4 na nuvem) aplicada**: Fúria com 15 aliados (já estava feita), orçamento medido e registrado (nada passou), vídeo do robô em `docs/videos/`, versão Web testada na nuvem, nenhuma tag, commit e push.

## Resumo para o coordenador (3 a 5 linhas, PT-BR: o que ficou pronto, benchmark, problemas, decisões pendentes)

Etapa 4 feita na nuvem, sem tag: 15 ondas em `.tres` (5/10/15 como ondas normais de 40/40/60 s), fusão 3→1 até o nível 3 com a horda cheia (+5 de Luz se não der), Escudo/Investida/Caçada na onda 4, Onça e Saci, habilidades e tiro do Morcego por dados, XP 10+6(L−1), cartas com reroll e Pular, Zarabatana e Borduna, 4 Dons, Luz no chão com ímã, loja plugável com 4 relíquias; **116 testes**, `validate.sh` limpo, robô de teste jogou da onda 1 à 9 sem erro e o vídeo está em `docs/videos/etapa-04_robo.mp4`. **Orçamento (nuvem, 120 + 250): CPU 7,73 ms (≤ 8, perto do limite), 30 draw calls, 87 mil triângulos, multidão 4,24 ms: nada passou.** Web exportada e testada na nuvem (F9 roda; multidão em WASM 5,5 ms; FPS só no navegador de verdade). Decisões para o coordenador: fusão só com horda cheia (pronto para `ALWAYS`), números provisórios do tiro do Morcego, formações e preços; cortes: nenhum recomendado agora, Jaci a decidir até a Etapa 6.

## Anexo: o que foi feito na Etapa 3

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

### Resultado das validações da Etapa 3 na nuvem

- `tools/validate.sh`: **OK, zero erros e zero avisos** (57 arquivos carregados, cena principal rodada por 300 frames).
- `tools/test.sh`: **OK, 80 de 80 testes passaram.**
- **Partidas simuladas** (robô sem tela, 5 Sapos iniciais, aura 5 m):
  - Robô **parado no meio**: 15 aliados em 10 s, 27 em 15 s, 36 em 20 s, limite de 80 aliados por volta de 65 s; a horda desmorona nas ondas 5–6 e o Guardião morre em ~157 s (509 convertidos, 514 aliados perdidos). Com a Fúria bloqueada no começo: 173 s (a Fúria só liga no fim, quando a horda cai).
  - Robô **andando em círculos** desde o primeiro segundo: antes da "corrida" dos aliados atrasados morria em 74 s; depois, chegou vivo aos 240 s (onda 7), oscilando perto de 10 aliados, com a Fúria ajudando a voltar. **Com a Fúria bloqueada no começo, morre em 32 s** (onda 2, força máxima 6): os 5 Sapos morrem nos primeiros 15 s e, sem a Fúria, o Guardião não se recupera. Ver "Problemas conhecidos".
  - Isso é só um indicativo: o playtest de verdade é o do Diogo.

### Comparação com o documento de design (valores provisórios das Etapas 1, 2 e 3)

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
