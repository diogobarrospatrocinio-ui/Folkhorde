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

Para gerar de novo (resultado sempre igual): `python3 tools/generate_sfx.py` na raiz do projeto.

## Fontes, músicas e modelos

Ainda não há fontes, músicas nem modelos de terceiros (até a Etapa 7 o jogo usa só formas simples, e a música vem na Etapa 10). Todo recurso de terceiros que entrar no projeto precisa ser listado aqui, com autor, licença e link.
