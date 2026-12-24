# Prova visual: meia-noite no quarto dos brinquedos

Só uma prova de aparência. Nada aqui muda o jogo: tudo está em `assets/brinquedos/` e `scenes/prova_brinquedos/`.

## As 5 imagens (`imagens/`)

1. `1_quatro_meias.png`: Comum, General, Furada e De bebê, de perto
2. `2_comeco_de_partida.png`: começo de partida
3. `3_horda_cheia.png`: 120 aliados e 250 inimigos
4. `4_luta_contra_o_urso.png`: a luta contra o urso
5. `5_fio_cortado.png`: antes, durante e depois de um fio ser cortado

As imagens 2, 3 e 4 usam a inclinação e a abertura da câmera do jogo (55 e 50 graus). A 2 está a 17 m, a 3 a 34 m (o ponto mais longe do jogo) e a 4 a 20 m. As poses e os lugares foram montados à mão: não é uma partida de verdade. A prova usa suavização de bordas (MSAA 4x), que o jogo ainda não usa.

## Triângulos

| Modelo | Triângulos |
|---|---|
| Sapo de corda / pião / dinossauro | 379 / 314 / 329 |
| Meia Comum / General / Furada / De bebê | 3.806 / 3.867 / 3.792 / 3.996 |
| Urso | 10.424 |
| **Cena cheia (imagem 3), contada pelo Godot, com contornos e fios** | **273.272, em 22 chamadas de desenho** |

O limite do jogo na qualidade Alta é 400 mil triângulos e 100 chamadas de desenho.

## Os fios

- Todos os fios são um único MultiMesh (uma chamada de desenho, 24 triângulos por fio).
- Testado com 250 inimigos e todos os fios compridos: a tela vira uma chuva de riscos roxos.
- Regra escolhida: até 20 inimigos, todos os fios sobem até sumir. Daí até 140, eles encurtam aos poucos. Com a horda cheia, sobra um fio curto em cada brinquedo e 1 em cada 8 continua comprido e mais apagado.
- Para comparar: abra a cena com `--photo=horda --threads=full`.

## Como abrir

As duas pastas têm um arquivo `.gdignore`: assim o Godot não as importa e elas ficam fora do jogo exportado e da validação do projeto. Por isso não aparecem no editor. Para vê-las lá, apague os dois `.gdignore` (e devolva depois).

Pela linha de comando, na raiz do projeto:

- `"$GODOT" --path . res://scenes/prova_brinquedos/toy_proof.tscn -- --no-save --photo=urso` abre uma cena, com a meia se mexendo (`meias`, `comeco`, `horda`, `urso`, `antes`, `durante`, `depois`).
- `"$GODOT" --path . res://scenes/prova_brinquedos/toy_table.tscn -- --no-save --view=walk` mostra os modelos e as animações (`meias`, `perto`, `toys`, `urso`, `walk`, `attack`, `hurt`, `win`).
- `scenes/prova_brinquedos/gerar_imagens.sh` refaz as 5 imagens; com `--modelos`, reconstrói os modelos antes.
