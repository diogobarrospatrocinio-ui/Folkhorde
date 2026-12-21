# PLAYTEST — Folkhorde

Este arquivo é para o Diogo (e quem mais testar) responder **depois de jogar 3 partidas seguidas**. Não existe resposta certa: o que importa é a sua impressão sincera. Ainda é tudo cubo e cápsula, de propósito: a pergunta é se a mecânica já diverte sem arte.

## Como jogar o 1º playtest (Etapa 3)

1. Abra o projeto na Godot 4.8 e clique em ▶ (**Executar projeto**).
2. Você é a cápsula clara no meio. Ande com **WASD**, as **setas** ou o **analógico esquerdo**. O Guardião ataca sozinho o inimigo mais perto.
3. Inimigo derrotado **dentro do círculo** (Aura de Luz) vira aliado dourado. Fora do círculo, ele some e dá Luz.
4. A partida começa com 5 Sapos dourados. O número grande no alto é a **Força da Legião**.
5. Depois que a horda chegar a **15 aliados** pela primeira vez, a **Fúria** fica disponível: se cair para menos de 10 aliados, o círculo fica vermelho e você fica mais rápido e forte. No começo da partida ela está bloqueada.
6. Quando o Guardião morre aparece a tela de **Derrota**. Aperte **"Tentar de novo"** (Enter, A no controle ou o mouse).
7. Jogue **3 partidas seguidas** sem usar as teclas de debug (F1 pode, só mostra números). Não use F4 nem F5.
8. No fim de cada partida, o painel **Saída** da Godot (embaixo) mostra uma linha que começa com `[run]`, por exemplo:
   `[run] duration=157.0s wave=6 max_force=80 conversions=509 kills_inside=509 kills_outside=12 ...`
   Copie essa linha de cada partida na tabela abaixo (ou tire uma foto da tela de Derrota).

### Jogando no celular (versão Web)

- Encoste o dedo em qualquer lugar da **metade esquerda** da tela e arraste para andar (joystick). O botão redondo da direita é a habilidade (ainda não faz nada).
- Jogue com o celular **deitado**. O **FPS** aparece no canto superior esquerdo: anote mais ou menos quanto ficou no começo e no meio da partida.
- No celular não dá para ver a Saída da Godot: use a **tela de Derrota** (tempo, força máxima, convertidos, mortes, onda) para preencher a tabela.

## Números das 3 partidas

| Partida | Tempo vivo | Força máxima | Conversões | Mortes dentro / fora da aura | Onda em que morri | FPS (começo / meio) |
|---|---|---|---|---|---|---|
| 1 | | | | | | |
| 2 | | | | | | |
| 3 | | | | | | |

## Perguntas (responda depois das 3 partidas)

1. **Foi divertido?** De 0 a 10, quanto? O que foi mais legal?
   - Resposta:
2. **Você entendeu a conversão** (inimigo derrotado dentro do círculo vira seu aliado) sem ninguém explicar? Dava para ver, no meio da multidão, quem era inimigo prestes a virar aliado (roxo com contorno dourado) e quem já era aliado (dourado inteiro)?
   - Resposta:
3. **Você sentiu a horda crescendo?** O número da Força da Legião e a câmera se afastando ajudaram a sentir isso?
   - Resposta:
4. **Ficou fácil ou difícil demais?** Em que momento ficou difícil? Você morreu de repente ou foi aos poucos?
   - Resposta:
5. **Quando ficou chato** (se ficou)? Por quê? (por exemplo: "depois de 1 minuto parado, nada mudava")
   - Resposta:
6. **A Fúria** (círculo vermelho com poucos aliados) ajudou a se recuperar? Você percebeu quando ela ligou?
   - Resposta:
7. Alguma coisa estranha, travada ou confusa? (unidades presas, câmera ruim, texto errado…)
   - Resposta:

## Veredito

**Com cubos, já é divertido?** (sim / não / mais ou menos): ______

Comentário livre:
