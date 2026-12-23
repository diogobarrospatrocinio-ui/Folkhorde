# Créditos — Folkhorde: A Noite da Cuca

## Projeto

- Design e direção: Diogo.
- Código: escrito com o Claude Code, sob a direção do Diogo e do coordenador do projeto.
- Motor: [Godot Engine 4.8](https://godotengine.org) (licença MIT). © Juan Linietsky, Ariel Manzur e os contribuidores da Godot.

## Música (Etapa 10)

Toda a música em `assets/audio/music/` é **original, composta e sintetizada para o jogo** por código, com `tools/generate_music.py` e os instrumentos de `tools/audio_kit.py` (ondas, ruído e filtros). Não há amostras, loops nem melodias de terceiros. Licença: **CC0 (domínio público)**.

| Arquivo | Onde toca |
|---|---|
| `run_1_base.ogg` | Partida, sempre: alfaias, berimbau, ganzá e um fundo escuro |
| `run_2_percussion.ogg` | Partida, com a horda crescendo: caixa, gonguê e abê |
| `run_3_melody.ogg` | Partida, horda média: pífano, marimba e rabeca |
| `run_4_festive.ogg` | Partida, horda grande: coro, metais, agogô, triângulo, palmas e surdo |
| `menu.ogg` | Tela de título e depois do resultado |
| `boss_entrance.ogg` | Entrada de cada chefe |
| `boss.ogg` | Luta contra o Lobisomem e o Boitatá |
| `cuca.ogg` | Luta contra a Cuca (uma cantiga de ninar que desafina) |
| `victory.ogg`, `defeat.ogg` | O amanhecer e a derrota |

Para gerar de novo (resultado sempre igual; precisa de numpy e ffmpeg): `python3 tools/generate_music.py` na raiz do projeto.

## Sons (finais, Etapa 10)

Todos os efeitos em `assets/audio/sfx/` foram **gerados pelo próprio projeto** com `tools/generate_sfx.py` e os mesmos instrumentos da música, no mesmo tom. Sem amostras de terceiros. Licença: **CC0 (domínio público)**.

| Arquivo | Onde toca |
|---|---|
| `conversion_bell.wav`, `purification_choir.wav` | Conversão pela Aura e Onda de Purificação |
| `hit.wav`, `death.wav`, `guardian_hurt.wav` | Golpes, mortes e golpe no Guardião |
| `luz_pickup.wav`, `fusion.wav`, `level_up.wav` | Luz recolhida, fusão em veterano e subir de nível |
| `elite_fall.wav` | Elite derrotada |
| `blowgun.wav`, `club.wav`, `bow.wav`, `bolas.wav`, `rattle.wav`, `drum.wav`, `fire.wav`, `weapon_crit.wav` | O golpe de cada arma e o golpe crítico (Etapa de Escolhas) |
| `boss_growl.wav`, `boss_howl.wav`, `boss_joins.wav` | Chefes: entrada, uivo e "SE JUNTA À LEGIÃO" |
| `warning.wav` | Aviso de ataque marcado no chão |
| `corrupt.wav`, `cauldron_break.wav`, `mirror_rise.wav`, `cuca_voice.wav` | Luta e falas da Cuca |
| `saci_laugh.wav` | Risada do Saci que roubou o gorro |
| `shop.wav`, `malasartes.wav` | Compra na loja e a risada do Pedro Malasartes |
| `wave_start.wav` | Começo de cada onda |
| `offering_sapo.wav`, `_morcego`, `_onca`, `_saci`, `_curupira`, `_mula` | A Oferenda de cada tribo |
| `ui_move.wav`, `ui_click.wav`, `ui_back.wav` | Menus |

Para gerar de novo: `python3 tools/generate_sfx.py` na raiz do projeto.

## Modelos 3D, materiais e shaders (Etapa 7 e Etapa Visual)

Nenhum pacote de terceiros foi usado. Todos os modelos em `assets/models/` foram **construídos pelo próprio projeto** a partir de formas simples (esferas, tubos, cones, caixas), por código, com `tools/build_models.sh` (scripts em `scripts/art/`). Eles são **CC0 (domínio público)**. Os shaders em `assets/shaders/` também foram escritos para o projeto e têm a mesma licença. As cores dos modelos estão nos vértices; as únicas texturas são as do chão (abaixo).

| Arquivos | O que são |
|---|---|
| `units/sapo.res`, `morcego.res`, `onca.res`, `saci.res`, `curupira.res`, `mula.res` | As 6 criaturas da horda, com a coroa de folhas (nível 2) e a flor (nível 3) |
| `guardian/ibere.res`, `jaci.res` | Iberê, com o cocar e o cajado de luz, e Jaci, com o arco |
| `guardian/*_rig.tres`, `bosses/*_rig.tres` | Articulações, poses e movimentos dos guardiões e dos chefes |
| `bosses/lobisomem.res` | Lobisomem |
| `bosses/boitata_head.res`, `boitata_segment.res` | Cabeça e corpo do Boitatá |
| `bosses/cuca.res`, `cauldron_pot.res`, `cauldron_brew.res` | Cuca, caldeirão e a poção acesa |
| `props/tree_broad.res`, `tree_tall.res`, `giant_tree.res`, `palm.res`, `bush.res`, `grass.res`, `fern.res`, `broad_leaves.res`, `mushrooms.res`, `mushrooms_glow.res`, `flowers_*.res`, `reeds.res`, `lilies.res`, `pebble.res`, `stepping_stone.res` | Mata em volta, riacho e plantas da clareira |
| `props/column.res`, `column_broken.res`, `wall.res`, `gate.res`, `idol.res` | Ruínas com musgo, fora da clareira |
| `props/rock_a.res`, `rock_b.res`, `log.res` | Pedras e troncos (obstáculos) |
| `*/*_material.tres` | Materiais (cores, brilho, contorno e movimento) |

## Texturas do chão (Etapa Visual)

Relva, folhas secas, terra e pedra em `assets/textures/ground/` foram **pintadas por código para o projeto**, com `tools/generate_ground.py`. Sem fotos nem texturas de terceiros. Licença: **CC0 (domínio público)**.

## Ícones (Etapa Visual)

Os 39 ícones em `assets/icons/` (armas, evoluções, Dons, relíquias, Totens e Treinar) foram **desenhados por código para o projeto**, com `tools/generate_icons.py`. Sem pacotes de ícones de terceiros. Licença: **CC0 (domínio público)**.

## Fontes (Etapa 10)

As duas únicas peças de terceiros do jogo, além do motor. As duas têm licença livre **SIL Open Font License 1.1** (uso comercial permitido), e o texto da licença está ao lado de cada arquivo.

| Arquivo | Fonte | Autores | Onde aparece |
|---|---|---|---|
| `assets/fonts/fredoka_semibold.ttf` | [Fredoka](https://github.com/hafontia/Fredoka-One) (peso SemiBold) | The Fredoka Project Authors | Todos os textos e números |
| `assets/fonts/new_rocker.ttf` | [New Rocker](https://fonts.google.com/specimen/New+Rocker) | Pablo Impallari, Brenda Gallo e Rodrigo Fuenzalida | Título do jogo, títulos das telas e nomes dos chefes |

Todo recurso de terceiros que entrar no projeto precisa ser listado aqui, com autor, licença e link.
