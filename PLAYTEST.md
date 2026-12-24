# PLAYTEST — Meia-Noite (antes: Folkhorde)

> Desde a Etapa Tema: Oferenda = **Grande Show**, Guardião = **meia**, horda = **turma**, Luz = **Retalhos**. Os roteiros abaixo valem do mesmo jeito.

O playtest atual é o **3º**: jogar com **pessoas que nunca viram o jogo**. O 2º (as suas partidas) e o 1º continuam mais abaixo e ainda valem.

Não existe resposta certa. O que importa é a impressão sincera de quem jogou.

## 3º playtest: quem nunca viu o jogo entende sozinho e quer jogar de novo? (Etapa 11)

### Antes de chamar alguém

1. Escolha pelo menos **2 pessoas** que nunca viram o jogo. Melhor ainda se uma delas joga pouco.
2. Deixe o jogo aberto na **tela inicial**, com som. No computador ou no celular deitado (versão Web).
3. No menu de debug da tela inicial, aperte **Apagar o progresso** entre uma pessoa e outra, para todas começarem do zero. (Na versão final do zip esse botão não existe: use uma aba anônima do navegador.)
4. Tenha papel ou o bloco de notas do celular à mão.

### Enquanto a pessoa joga: observe, não explique

- Diga só isto: **"Joga aí. Vai falando em voz alta o que você está pensando."**
- **Não explique nada**, nem se ela perguntar. Responda: "O que você acha que é?"
- Não aponte para a tela e não pegue o controle.
- Anote o **horário da partida** (o relógio no alto da tela) quando acontecer:

| O que observar | Pessoa 1 | Pessoa 2 | Pessoa 3 |
|---|---|---|---|
| Começou a andar sozinha sem perguntar? (sim / não) | | | |
| Quando percebeu que o inimigo derrotado na luz vira aliado? | | | |
| Leu as mensagens curtas ou ignorou? | | | |
| Desviou da primeira marca vermelha ou ficou parada nela? | | | |
| Quando sorriu, riu ou falou "olha isso!"? | | | |
| Quando ficou perdida ou parou de mexer? | | | |
| Usou a habilidade (Espaço)? Em que onda? | | | |
| Usou a Oferenda (Shift)? Em que onda? | | | |
| Demorou para escolher a carta ou comprar na loja? | | | |
| Onda em que a partida acabou | | | |
| Começou outra partida sem você pedir? (sim / não) | | | |

- Se ela travar por mais de **1 minuto**, anote onde foi e só então ajude. Isso é um problema do jogo, não da pessoa.
- Pare quando ela quiser parar. Uma partida inteira leva de 13 a 15 minutos.

### Depois que ela parar: pergunte (e só escute)

1. **O que você tinha que fazer no jogo?** (Não corrija a resposta.)
   - Pessoa 1:
   - Pessoa 2:
2. **De onde vinham os seus aliados?** (Entendeu a conversão sem ninguém explicar? sim / não)
   - Pessoa 1:
   - Pessoa 2:
3. **Quando você se sentiu forte pela primeira vez?**
   - Pessoa 1:
   - Pessoa 2:
4. **O que te confundiu?** Teve alguma hora em que você não sabia onde estava o seu personagem ou de que lado estava um bicho?
   - Pessoa 1:
   - Pessoa 2:
5. **Quando você perdeu, foi justo?** Você sabe o que te derrotou?
   - Pessoa 1:
   - Pessoa 2:
6. **Qual bicho você lembra?** E o que ele fazia?
   - Pessoa 1:
   - Pessoa 2:
7. **O que você achou da música e dos sons?** Alguma coisa cansou?
   - Pessoa 1:
   - Pessoa 2:
8. **Você jogaria de novo?** Agora mesmo? Por quê?
   - Pessoa 1:
   - Pessoa 2:

9. **As suas escolhas mudaram o jeito de jogar?** Que tipo de partida você montou (muita gente, armas, fogo...)? Você jogaria de outro jeito na próxima?
   - Pessoa 1:
   - Pessoa 2:
10. **Na loja**, deu para entender o que cada compra mudava antes de confirmar? Ficou com vontade de levar alguma coisa e não deu?
   - Pessoa 1:
   - Pessoa 2:

### Veredito do 3º playtest

**Jogadores novos entendem sozinhos e querem jogar de novo?** (sim / não / mais ou menos): ______

Comentário livre:

### Onde ficam os números das partidas (telemetria)

Quando **você** joga pela Godot (ou por uma versão de debug), o jogo escreve um arquivo por partida com o resumo de cada onda. A versão final não escreve nada.

1. Na Godot, clique em **Projeto** (Project), no alto, e depois em **Abrir Pasta de Dados do Usuário** (Open User Data Folder). O Explorador de Arquivos abre.
2. Entre na pasta **telemetry**. Cada partida é um arquivo `.csv` com a data no nome.
3. Mande os 3 mais novos no chat. Eu leio e comparo com as metas (duração, níveis por minuto, primeira elite, compras).

---

## 2º playtest: o jogo completo, da onda 1 à 15 (Etapas 6 a 9)

Responda **depois de jogar 3 partidas seguidas**.

1. Abra o projeto na Godot 4.8 e clique em ▶ (**Executar projeto**), com som. No celular, use a versão Web.
2. Jogue **3 partidas** sem teclas de debug (F1 pode, só mostra números). Cada uma leva até uns 13 a 15 minutos.
3. Lembre: **Espaço** = habilidade do guardião, **Shift** = Oferenda (a partir da onda 6), **Q / E** = formação (a partir da onda 4). No celular são os botões da direita.
4. No fim de cada partida, copie os números da tela de vitória ou derrota.

| Partida | Venceu? | Onda final | Tempo | Maior Força | Maior purificação | Oferendas | Lobisomem / Boitatá entraram na horda? |
|---|---|---|---|---|---|---|---|
| 1 | | | | | | | |
| 2 | | | | | | | |
| 3 | | | | | | | |

### Perguntas do 2º playtest

1. **Você sentiu dificuldade?** Marque onde: ondas 1 a 4 / Lobisomem / ondas 6 a 9 / Boitatá / ondas 11 a 14 / Cuca. Alguma parte ficou fácil demais?
   - Resposta:
2. **Você quis jogar de novo** assim que a partida acabou? Por quê?
   - Resposta:
3. **Quais efeitos você gostou mais?** (Oferenda de cada tribo, Grito da Mata, armas, relíquias, bônus de tribo, purificação)
   - Resposta:
4. **Entendeu as tribos?** Alguma compra na loja (Totem, Treinar) mudou o jeito de você jogar?
   - Resposta:
5. **Cuca**: entendeu que os caldeirões roubam aliados e que destruir um purifica o exército espelho? A luta teve um bom tamanho?
   - Resposta:
6. **Onde ficou confuso ou poluído na tela?** Deu para ver sempre quem era aliado, quem era inimigo e onde estava o Guardião?
   - Resposta:
7. **Quando ficou chato** (se ficou)?
   - Resposta:
8. **Desviar importou?** Você conseguiu ver as marcas vermelhas e sair a tempo? Alguma pareceu injusta?
   - Resposta:
9. **Você foi atrás dos altares e dos desafios** do Caderno? Qual recompensa deu mais vontade de jogar de novo?
   - Resposta:
10. **As falas da Cuca** deram vontade de provocá-la ou atrapalharam?
   - Resposta:
11. **Replay e Card da Partida**: você mandaria essa imagem para um amigo? O que falta nela?
   - Resposta:
12. Algum travamento, erro ou coisa estranha? Em que onda?
   - Resposta:

**Veredito do 2º playtest** (sim / não / mais ou menos): ______

---

## Como jogar o 1º playtest (Etapa 3)

1. Abra o projeto na Godot 4.8 e clique em ▶ (**Executar projeto**).
2. Você é o **Iberê**, o Guardião de cocar azul no meio. Ande com **WASD**, as **setas** ou o **analógico esquerdo**. O Guardião ataca sozinho o inimigo mais perto.
3. Inimigo derrotado **dentro do círculo** (Aura de Luz) vira aliado dourado. Fora do círculo, ele some e dá Luz.
4. A partida começa com 5 Sapos dourados. O número grande no alto é a **Força da Legião**.
5. Depois que a horda chegar a **15 aliados** pela primeira vez, a **Fúria** fica disponível: se cair para menos de 10 aliados, o círculo fica vermelho e você fica mais rápido e forte. No começo da partida ela está bloqueada.
6. Quando o Guardião morre aparece a tela de **Derrota**. Aperte **"Tentar de novo"** (Enter, A no controle ou o mouse).
7. Jogue **3 partidas seguidas** sem usar as teclas de debug (F1 pode, só mostra números). Não use F4 nem F5.
8. No fim de cada partida, o painel **Saída** da Godot (embaixo) mostra uma linha que começa com `[run]`, por exemplo:
   `[run] duration=157.0s wave=6 max_force=80 conversions=509 kills_inside=509 kills_outside=12 ...`
   Copie essa linha de cada partida na tabela abaixo (ou tire uma foto da tela de Derrota).

### Jogando no celular (versão Web)

- Encoste o dedo em qualquer lugar da **metade esquerda** da tela e arraste para andar (joystick). Os botões da direita são a habilidade, a Oferenda e a formação.
- Jogue com o celular **deitado**. O **FPS** aparece no canto superior esquerdo: anote mais ou menos quanto ficou no começo e no meio da partida.
- No celular não dá para ver a Saída da Godot: use a **tela de Derrota** (tempo, força máxima, convertidos, mortes, onda) para preencher a tabela.

### Números das 3 partidas (1º playtest)

| Partida | Tempo vivo | Força máxima | Conversões | Mortes dentro / fora da aura | Onda em que morri | FPS (começo / meio) |
|---|---|---|---|---|---|---|
| 1 | | | | | | |
| 2 | | | | | | |
| 3 | | | | | | |

### Perguntas do 1º playtest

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

### Veredito do 1º playtest

**Do jeito que está, já é divertido?** (sim / não / mais ou menos): ______

Comentário livre:
