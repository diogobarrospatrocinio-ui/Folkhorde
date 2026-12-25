# Meia-Noite: Etapa Arsenal

**Pedido do coordenador, a partir do que o Diogo sentiu jogando.** Entra antes da Parte 3 da Grande Atualização e substitui a seção 7.1 dela. Salve em `docs/ARSENAL.md`.

## 1. O problema
Com uma arma equipada, não dá para saber qual é. Conferi na onda 4 com 6 armas diferentes, e as imagens saem quase iguais:
- **A arma não aparece.** Só a meia se mexe.
- **Quase todo ataque é o mesmo desenho:** `Strikes.streak`, mudando cor e largura.
- **O tiro é instantâneo:** some antes de ser visto, e o acerto não mostra de onde veio.

## 2. A meta: o teste da foto
Numa foto da partida, sem painel, uma pessoa diz **quais armas estão equipadas e qual delas acabou de atacar**. Vale com 1, 4 e 6 armas, em 844×390.

## 3. Regras para todas
1. **A arma existe no mundo.** Cada uma flutua em volta da meia, com o próprio modelo, balança de leve e mira no alvo. De 1 a 6, espaçadas em círculo, sem cobrir a cara da meia nem as marcas de ataque.
2. **É ela que ataca.** Tudo sai da arma, não da meia. Se a arma é arremessada, o lugar dela fica vazio até voltar.
3. **Três tempos:** prepara (recua, incha ou inclina), ataca, volta. O preparo cabe na recarga e não atrasa o dano.
4. **O projétil é um objeto reconhecível**, com voo visível: botão, agulha, alfinete, bolha. Nada de risco genérico.
5. **O acerto deixa marca própria:** alfinete espetado, poça, linha, inimigo achatado, nota musical. Dura até 1 segundo e nunca parece aviso de ataque inimigo.
6. **Som próprio**, curto, reconhecível de olhos fechados. Com muitas armas, agrupe e baixe o volume.
7. **O nível aparece:** nível II maior, III com remendo dourado, IV com brilho e o efeito único.
8. **Cores:** armas em cores vivas de brinquedo. Nunca roxo ou rosa, que são da vilã.
9. As peças que a Furada costura aparecem na própria arma.

## 3.1 Números de dano
Já existem (`damage_numbers.gd`), mas são pequenos e quase todos iguais. Deixe-os com impacto, sem poluir:
- **Golpe normal:** branco, com contorno escuro. **Crítico:** amarelo, cerca de 50% maior, com "!" e um pulo.
- O tamanho cresce um pouco com o dano, com limite. O número sai de onde o golpe acertou e sobe rápido.
- **Dano contínuo** (geleca, cera, jato) se soma num número só por inimigo, a cada meio segundo.
- **O dano da turma não aparece um a um**, porque seriam centenas. Só os Remendados, os Truques e as Badaladas mostram número.
- Números perto uns dos outros se juntam. Até 40 na tela. O dano que **a meia recebe** é vermelho e sempre aparece.
- A opção de desligar continua.
- **Dano por arma:** a pausa e a tela final mostram uma barra por arma, com ícone, total e porcentagem, mais uma barra da turma. Assim o jogador descobre qual arma vale a pena.

## 4. As 16 armas
As 12 atuais mantêm dano por segundo, alcance e papel. Mudam a forma de atacar e o visual. **As marcadas com ★ são novas.**

| Família | Arma | Como ataca e como se reconhece | Efeito único no nível IV |
|---|---|---|---|
| Alfaiataria | Agulha e Linha | A agulha voa em linha e deixa uma linha vermelha | A linha aperta e fere de novo todos por onde passou |
| Alfaiataria | Tesoura de Picotar | Salta até o inimigo e fecha, com corte em zigue-zague | Corta na hora quem tem menos de 15% de vida, menos chefes |
| Alfaiataria | Alfineteiro | Incha e estoura alfinetes, que ficam espetados | Com 5 alfinetes, o inimigo estoura e espalha os dele |
| Alfaiataria | ★ Fita Métrica | Chicote que se desenrola reto e volta com estalo | Puxa para perto o inimigo mais distante que acertar |
| Arremesso | Estilingue de Botões | Estica o elástico e solta um botão colorido | O botão quica em mais 3 inimigos |
| Arremesso | Ioiô | Desce e sobe na corda, prendendo os inimigos | Volta trazendo um inimigo preso |
| Arremesso | Cabide Bumerangue | Dá uma volta larga girando e retorna | Dá uma segunda volta antes de voltar |
| Arremesso | ★ Bolinhas de Gude | Rolam pelo chão e batem nos blocos e bordas | Cada batida deixa a bolinha maior, até 3 vezes |
| Barulho | Chocalho | Treme e solta um anel de ondas em volta | Todo quarto toque atordoa pelo dobro do tempo |
| Barulho | Tambor de Lata | As baquetas batem, e o chão pulsa em volta | A turma pula junto e fere onde cai |
| Barulho | Corneta de Festa | Desenrola e sopra um leque de som | O sopro devolve os tiros inimigos |
| Barulho | ★ Caixinha de Música | Fica no chão, abre e a bailarina gira ferindo em volta | Quem está perto dela dança: vira de costas e fica lento |
| Bagunça | Régua de Madeira | Gira em volta da meia e joga longe | Quem bate em outro inimigo fere os dois |
| Bagunça | Vela de Aniversário | Deixa pingos de cera acesos por onde você anda | Pingos perto uns dos outros se juntam numa chama grande |
| Bagunça | Pote de Geleca | O pote vira e joga uma bolha, que vira poça | Quem sai da poça leva a geleca e gruda outros |
| Bagunça | ★ Pistola de Água | Jato contínuo que empurra e varre de um lado ao outro | Inimigo molhado escorrega e derruba quem estiver atrás |

- **Cada família cresce com um atributo**, e a carta mostra o valor atual: Alfaiataria com Crítico, Arremesso com Alcance, Barulho com Tamanho da turma (na Furada, com brinquedos libertados na onda), Bagunça com Efeitos.
- **O efeito do nível IV aparece na carta desde o nível I**, apagado, para dar vontade de chegar lá.
- Se duas armas ainda parecerem iguais na foto, mude uma delas.
- Mantenha as duas armas de turma úteis para quem não tem turma, como já é hoje.

## 5. Desempenho
O pico atual é de 369 mil triângulos, para um limite de 370 mil. **Abra espaço antes:** corte pelo menos 12 mil nos móveis e enfeites distantes, sem mudar o que se vê de perto.
- Até 250 triângulos por arma e 40 por projétil. Projéteis e marcas em MultiMesh, com limite fixo e sem alocar durante a partida.
- Marcas de acerto: no máximo 80 ao mesmo tempo; a mais antiga some primeiro.
- No nível Baixo, menos marcas, mas **armas e projéteis continuam visíveis**.

## 6. Ordem de trabalho
1. **Primeiro, 4 armas muito diferentes:** Agulha, Tesoura, Cabide e Geleca. Tire as fotos e confira o teste da foto antes de seguir.
2. As outras 8 atuais.
3. As 4 novas.
4. Efeitos do nível IV e ligação com atributos.

**Se faltar tempo, corte nesta ordem:** Bolinhas de Gude, Pistola de Água, Fita Métrica, Caixinha de Música. Nunca corte as regras da seção 3 nas 12 atuais.

## 7. Entrega
- Validação limpa e testes das armas novas, dos efeitos e da soma de dano por arma.
- Imagens dos números numa luta cheia e do dano por arma na pausa e na tela final.
- Compare 4 seeds por meia com a versão anterior, só para achar arma quebrada. Sem ajuste fino: o equilíbrio é da Parte 3.
- Uma imagem com as 16 armas atacando, em quadros separados e sem painel; fotos com 1, 4 e 6 armas; vídeo de 40 segundos passando por todas, com som.
- Relatório curto: responda, arma por arma, se ela passa no teste da foto.
- Commit e push, sem PR nem tags. Registre no `PROGRESSO.md`, diga a branch e o commit, e pare.
