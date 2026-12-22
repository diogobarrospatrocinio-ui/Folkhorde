# Créditos — Folkhorde: A Noite da Cuca

## Projeto

- Design e direção: Diogo.
- Código: escrito com o Claude Code, sob a direção do Diogo e do coordenador do projeto.
- Motor: [Godot Engine 4.8](https://godotengine.org) (licença MIT). © Juan Linietsky, Ariel Manzur e os contribuidores da Godot.

## Sons (provisórios, Etapa 5)

Todos os efeitos sonoros em `assets/audio/sfx/` foram **gerados pelo próprio projeto** com o script `tools/generate_sfx.py` (síntese simples com numpy, sem amostras de terceiros). Eles são **CC0 (domínio público)** e podem ser trocados à vontade na Etapa 10.

| Arquivo | Onde toca |
|---|---|
| `conversion_bell.wav` | Conversão pela Aura (sino curto) |
| `purification_choir.wav` | Onda de Purificação (sino + "coral") |
| `hit.wav` | Golpes (no máximo alguns por segundo) |
| `death.wav` | Morte de inimigo e de aliado (tom mais grave) |
| `luz_pickup.wav` | Luz recolhida |
| `fusion.wav` | Fusão em veterano |
| `elite_fall.wav` | Elite derrotada |
| `boss_growl.wav` | Entrada do Lobisomem e o pouso do salto |
| `boss_howl.wav` | Uivo do Lobisomem (inimigo e aliado) |
| `boss_joins.wav` | "O LOBISOMEM SE JUNTA À LEGIÃO" |
| `shop.wav` | Compra na loja |
| `warning.wav` | Aviso de ataque marcado no chão |
| `level_up.wav` | Subir de nível |
| `guardian_hurt.wav` | O Guardião leva um golpe |
| `corrupt.wav` | Caldeirão rouba um aliado |
| `cauldron_break.wav` | Caldeirão destruído |
| `mirror_rise.wav` | O exército espelho aparece |
| `cuca_voice.wav` | A Cuca fala (balão) |
| `saci_laugh.wav` | Risada do Saci que roubou o gorro |
| `victory.wav` | O amanhecer |
| `defeat.wav` | Derrota |

Para gerar de novo (resultado sempre igual): `python3 tools/generate_sfx.py` na raiz do projeto.

## Modelos 3D, materiais e shaders (Etapa 7)

Nenhum pacote de terceiros foi usado. Todos os modelos em `assets/models/` foram **construídos pelo próprio projeto** a partir de formas simples (esferas, tubos, cones, caixas), por código, com `tools/build_models.sh` (scripts em `scripts/art/`). Eles são **CC0 (domínio público)**. Os shaders em `assets/shaders/` também foram escritos para o projeto e têm a mesma licença. Não há texturas: as cores estão nos vértices.

| Arquivos | O que são |
|---|---|
| `units/sapo.res`, `morcego.res`, `onca.res`, `saci.res`, `curupira.res`, `mula.res` | As 6 criaturas da horda, com a coroa de folhas (nível 2) e a flor (nível 3) |
| `guardian/ibere.res` | Iberê, com o cocar e o cajado de luz |
| `bosses/lobisomem.res` | Lobisomem |
| `bosses/boitata_head.res`, `boitata_segment.res` | Cabeça e corpo do Boitatá |
| `bosses/cuca.res`, `cauldron_pot.res`, `cauldron_brew.res` | Cuca, caldeirão e a poção acesa |
| `props/tree_broad.res`, `tree_tall.res`, `palm.res`, `bush.res`, `grass.res`, `fern.res`, `mushrooms.res`, `pebble.res` | Mata em volta e plantas da clareira |
| `props/rock_a.res`, `rock_b.res`, `log.res` | Pedras e troncos (obstáculos) |
| `*/*_material.tres` | Materiais (cores, brilho, contorno e movimento) |

## Fontes e músicas

Ainda não há fontes nem músicas de terceiros (a música vem na Etapa 10). Todo recurso de terceiros que entrar no projeto precisa ser listado aqui, com autor, licença e link.
