# Créditos — Meia-Noite (Sock O'Clock)

## Projeto

- Design e direção: Diogo.
- Código: escrito com o Claude Code, sob a direção do Diogo e do coordenador do projeto.
- Motor: [Godot Engine 4.8](https://godotengine.org) (licença MIT). © Juan Linietsky, Ariel Manzur e os contribuidores da Godot.

## Música (Etapa Trilha)

As composições e os arranjos em `assets/audio/music/` são **originais, feitos para o jogo** e entregues pelo coordenador do projeto em `tools/generate_music.py`. O baixo sintetizado, a bateria e o tique-taque são feitos por código. Os outros instrumentos são **notas gravadas de terceiros**:

- **Instrumentos: FluidR3 GM Soundfont, de Frank Wen (CC BY 3.0)**
- Licença: https://creativecommons.org/licenses/by/3.0 (uso comercial permitido, com crédito obrigatório)
- De onde vêm: https://github.com/gleitz/midi-js-soundfonts (uma nota por arquivo)
- O que foi mudado: as notas foram cortadas, tiveram o volume ajustado e foram misturadas nas músicas.

O crédito aparece no jogo, no fim da tela de **Opções**, em português e em inglês. **Ele não pode ser retirado enquanto estas músicas estiverem no jogo.**

| Arquivo | Onde toca |
|---|---|
| `run_1_base.ogg` | Partida, sempre: caixinha de música, tique-taque, baixo e pizzicato |
| `run_2_percussion.ogg` | Partida, com a turma crescendo: bateria e xilofone |
| `run_3_melody.ogg` | Partida, turma média: arpejo, marimba, clarinete e vozes curtas |
| `run_4_festive.ogg` | Partida, turma grande: coro, metais, violino e sininhos |
| `shop.ogg` | Loja: o mesmo tema da partida, no mesmo ponto |
| `menu.ogg` | Tela de título e depois do resultado |
| `boss_entrance.ogg` | Entrada de cada chefe |
| `boss.ogg` | Luta contra o Urso Rasgado e o Trem Elétrico |
| `cuca.ogg` | Luta contra a Marionetista |
| `midnight.ogg` | Badaladas |
| `victory.ogg`, `defeat.ogg` | O nascer do sol e a derrota |

Para gerar de novo: `pip install numpy scipy soundfile` e `python3 tools/generate_music.py` na raiz do projeto.

## Sons (Etapa Tema)

Os 42 efeitos em `assets/audio/sfx/` foram **gerados pelo próprio projeto** com `tools/generate_sfx.py` e os instrumentos de `tools/audio_kit.py` (ondas, ruído e filtros). Sem amostras de terceiros. Licença: **CC0 (domínio público)**. Os nomes dos arquivos são os internos, de antes da troca de tema.

| Arquivo | O que é |
|---|---|
| `conversion_bell.wav`, `purification_choir.wav` | A tesourinha que corta um fio e a Tesourada |
| `hit.wav`, `death.wav`, `guardian_hurt.wav` | Golpes, brinquedo que cai e pano que rasga |
| `golden_thread.wav`, `sew_stitch.wav`, `sew_fright.wav`, `sew_awake.wav`, `patchwork_fall.wav` | Linha Dourada, pontos da costura, o susto, o Remendado que acorda e o que se descostura |
| `cry_*.wav` (7) | A voz de cada Remendado |
| `big_toy.wav` | Três brinquedos que viram um Grandão |
| `luz_pickup.wav`, `fusion.wav`, `level_up.wav` | Retalho recolhido, costura de três brinquedos em um e subir de nível |
| `elite_fall.wav` | Um brinquedo gigante derrotado |
| `blowgun.wav`, `club.wav`, `bow.wav`, `bolas.wav`, `rattle.wav`, `drum.wav`, `fire.wav`, `weapon_crit.wav` | Estilingue, régua, agulha, ioiô, chocalho, tambor, fogo e o golpe crítico |
| `scissors.wav`, `slime.wav`, `horn.wav`, `hanger.wav`, `pins.wav` | Tesourinha, geleca, corneta, cabide e alfineteiro |
| `baby_pop.wav` | O estouro do desvio perfeito da Meia de Bebê |
| `baby_rattle.wav`, `balloon_burst.wav`, `dodge_tic.wav` | Marca dourada, balão de chiclete e desvio perfeito das outras meias |
| `thread_sews.wav`, `heart_back.wav`, `all_sewn.wav` | Fio dourado, coração e "COSTURADA!" da Meia Furada |
| `bugle.wav`, `flag_fall.wav` | Posto novo e bandeira que cai, da Meia General |
| `patch_sewn.wav`, `patch_holds.wav` | Remendo novo e remendo que segura um golpe, da Meia Comum |
| `boss_growl.wav`, `boss_howl.wav`, `boss_joins.wav` | O Urso Rasgado e a fanfarra de um chefe que vira amigo |
| `train_whistle.wav` | O apito do Trem Elétrico |
| `puppet_laugh.wav`, `cuca_voice.wav`, `corrupt.wav`, `cauldron_break.wav`, `mirror_rise.wav` | Risada, falas e luta da Marionetista |
| `stink_wave.wav`, `whistle.wav` | O Chulé e o Assobio das meias |
| `warning.wav` | Aviso de ataque marcado no chão |
| `saci_laugh.wav` | O pião que roubou uma chave de corda |
| `shop.wav`, `malasartes.wav` | Compra na loja e o resmungo do cofrinho |
| `wave_start.wav` | Começo de cada onda |
| `offering_*.wav` | O Grande Show de cada brinquedo |
| `ui_move.wav`, `ui_click.wav`, `ui_back.wav` | Menus |

Para gerar de novo: `python3 tools/generate_sfx.py` na raiz do projeto.

## Modelos 3D, materiais e shaders (Etapa Tema)

Nenhum pacote de terceiros foi usado. Os brinquedos, as meias, os chefes e o quarto foram **construídos pelo próprio projeto** por código, a partir de formas simples, com `tools/build_models.sh` (scripts em `assets/brinquedos/workshop/`). São desenhos originais, sem personagens nem marcas de verdade. Licença: **CC0 (domínio público)**. Os shaders em `assets/shaders/` e `assets/brinquedos/shaders/` também foram escritos para o projeto.

| Arquivos | O que são |
|---|---|
| `assets/models/units/*.res` | As 6 criaturas: sapo de corda, aviãozinho de papel, dinossauro de plástico, pião, macaco de pratos e carrinho de fricção (com os nomes de arquivo antigos) |
| `assets/models/bosses/*.res` | Urso Rasgado, Trem Elétrico, Marionetista e caixas-surpresa (com os nomes de arquivo antigos) |
| `assets/models/altars/*.res` | Abajur, tambor, presente e carretel |
| `assets/brinquedos/models/meia_*.res` | As quatro meias |
| `assets/brinquedos/models/arena_*.res`, `quarto_*.res`, `miudeza_*.res` | Blocos, lápis, móveis e as coisinhas perdidas no tapete |

Os modelos e as texturas do tema anterior (mata, `assets/models/guardian/`, `assets/models/props/`, `assets/textures/ground/`) continuam no repositório, sem uso, e ficam fora do jogo exportado. Também foram feitos por código para o projeto (CC0).

## Ícones (Etapa Tema e Etapa Personagens e Arsenal)

Os 101 ícones em `assets/icons/` foram **desenhados por código para o projeto**, com `tools/generate_icons.py`. Sem pacotes de terceiros. Licença: **CC0 (domínio público)**.

## Ícone do jogo e tela de carregamento

`assets/brand/` (ícone e tela de carregamento) foi **feito pelo próprio projeto** com os modelos das meias e a fonte Griffy, por `tools/build_brand.sh`. Licença: **CC0 (domínio público)**, menos a fonte, que segue a licença dela (abaixo).

## Fontes

Com os instrumentos da música (acima), são as únicas peças de terceiros do jogo, além do motor. Todas têm licença livre **SIL Open Font License 1.1** (uso comercial permitido), e o texto da licença está ao lado de cada arquivo.

| Arquivo | Fonte | Autores | Onde aparece |
|---|---|---|---|
| `assets/fonts/fredoka_semibold.ttf` | [Fredoka](https://github.com/hafontia/Fredoka-One) (peso SemiBold) | The Fredoka Project Authors | Todos os textos e números |
| `assets/fonts/griffy.ttf` | [Griffy](https://fonts.google.com/specimen/Griffy) | Font Diner | Título do jogo, títulos das telas e nomes dos chefes |
| `assets/fonts/new_rocker.ttf` | [New Rocker](https://fonts.google.com/specimen/New+Rocker) | Pablo Impallari, Brenda Gallo e Rodrigo Fuenzalida | Tema anterior; sem uso e fora do jogo exportado |

Todo recurso de terceiros que entrar no projeto precisa ser listado aqui, com autor, licença e link.

## Painel de Tecido

- `assets/ui/fabric/`: peças do painel entregues pelo coordenador do projeto no pedido "Painel de Tecido", usadas sem redesenhar. `chefe_trico_azulejo.png` e `feltro_azulejo.png` foram gerados pelo projeto.
- `assets/ui/hud_icons/`: desenhos próprios, gerados por `tools/generate_hud_icons.py` no mesmo estilo.
