# Meia-Noite: Grande Atualização

**Pedido do coordenador, aprovado pelo Diogo.** Substitui todos os pedidos anteriores sobre habilidade, Grande Show, fichas das meias, atributos, fusões e loja.

## 0. Como usar este documento

São **quatro sessões**: Parte 1 (seções 2 a 5), Parte 2 (seção 6), Parte 3A (seção 7, conteúdo) e Parte 3B (seção 8, equilíbrio). As Partes 1 e 2 já estão prontas. **Faça só a parte pedida na mensagem e pare.** Salve este arquivo em `docs/GRANDE_ATUALIZACAO.md`. Se já houver um lá, substitua.

**Versão 5.** A Parte 3 foi dividida em 3A e 3B, e recebeu as pendências das etapas anteriores (7.0 e 8). As Partes 1 e 2 não mudaram.

Regras que valem para todas:

- Leia o `CLAUDE.md`, o topo do `PROGRESSO.md` e só o necessário do código.
- Os **números são ponto de partida** e podem mudar no equilíbrio. As **regras ficam**. Se uma regra não funcionar, explique e proponha outra, sem trocar por conta própria.
- Conteúdo em `.tres`, com efeitos reutilizáveis. Textos em português e inglês. Tudo jogável com toque, teclado e controle.
- Limites: 370 mil triângulos na Alta, 200 mil na Baixa, multidão até 6 ms.
- Commit e push a cada bloco. Sem PR e sem tags. Não envie nada para `claude/eager-ptolemy-c5osbw`.
- Registre no `PROGRESSO.md` em qual branch o trabalho ficou.

## 1. O problema

O Diogo jogou e disse:

1. A habilidade e o Grande Show são sem graça e quase inúteis.
2. As fichas das meias são vagas. No Brotato, são específicas.
3. Há atributos que ele não entende.
4. A fusão acontece sem ninguém perceber, e "veterano" não explica nada.
5. A loja, as armas e as opções podem melhorar muito.

**Princípio de tudo abaixo:** o jogador decide, entende o que decidiu e vê o resultado na tela.

### Nomes novos

| Antes | Agora | Inglês |
|---|---|---|
| Habilidade | **Truque** | Trick |
| Grande Show | **Badalada** | Midnight Strike |
| Veterano | **Grandão** | Big One |
| Costura (carta de nível) | **Bordado** | Embroidery |
| (novo) | **Remendado** | Patchwork |
| (novo) | **Linha Dourada** | Golden Thread |
| (novo) | **Portas** | Doors |

"Costura" deixa de ser o nome das cartas porque agora costurar é uma ação do jogador.

---

# PARTE 1: Truques, Badaladas, fichas e atributos

## 2. Truques

Cada meia tem 2, exclusivos. O jogador escolhe 1 antes da partida. Recarga de 6 a 8 s.

| Meia | Truque | O que faz |
|---|---|---|
| Comum | **Chulé** | Nuvem na direção do movimento. Atordoa por 1,5 s e corta na hora o fio de quem tem menos de 30% de vida |
| Comum | **Elástico** | Estica até 7 m à frente, agarra e se lança, derrubando quem está no caminho |
| General | **Atacar!** | O exército dispara 8 m para a frente e atropela |
| General | **Trincheira** | Os aliados formam um muro por 3 s. Quem encosta é empurrado e ferido |
| Furada | **Puxão** | Puxa inimigos num raio de 6 m. Os tiros dos próximos 2 s contam em dobro |
| Furada | **Linha Solta** | Deixa um fio por onde anda, por até 4 s. Ao fechar um círculo, corta tudo dentro |
| De Bebê | **Cambalhota** | Rola 4 m sem se ferir. Se atravessar um ataque marcado, recarrega na hora |
| De Bebê | **Chupeta-Bomba** | Joga uma isca que atrai inimigos por 2 s e explode |

**Melhorias:** nas ondas 4 e 8, o jogador escolhe 1 entre 2 que mudam o **funcionamento**, não só o número. Exemplo para o Chulé: a nuvem segue a meia, ou explode ao final.

O segundo Truque de cada meia é liberado ao chegar à onda 10 com ela.

## 3. Badaladas

Um relógio de 12 marcas fica visível na tela. Quando chega à meia-noite, a Badalada está pronta, e o jogador escolhe a hora de soltar.

- **Enche com:** brinquedos libertados, desvios no último instante, Truques que acertam vários inimigos e elites derrotadas.
- **Ritmo:** cerca de uma por onda. O relógio não zera entre ondas.
- **Nada sacrifica aliados.**
- Qualquer meia usa qualquer Badalada. O jogador escolhe 1 antes da partida.
- As 4 primeiras vêm liberadas. Vencer com cada meia libera uma das outras 4.

| Badalada | O que faz | Para a Furada, que não tem turma |
|---|---|---|
| **Turma Gigante** | Aliados com o dobro do tamanho e do dano por 7 s | As armas é que crescem |
| **Parada Militar** | Um desfile de soldadinhos atravessa a tela | Igual |
| **Tempo Parado** | Inimigos e ataques congelam por 5 s | Igual |
| **Birra** | A meia vira gigante, não se fere e pisoteia por 6 s | Igual |
| **Máquina de Lavar** | Um redemoinho suga o mapa todo para o centro | Igual |
| **Baú Virado** | Chovem brinquedos que lutam até o fim da onda | Os brinquedos caem e explodem |
| **Luz Acesa** | A luz da meia cobre a tela toda por 6 s | Os libertados contam em dobro para o bônus dela |
| **Pata do Gato** | Uma pata enorme varre o quarto duas vezes | Igual |

**Precisa ser um evento:** o sino toca, a luz do quarto muda, a música vira e os olhos debaixo da cama assistem. Dura de 5 a 8 s. **Nunca esconde as marcas de ataque.** O Truque também tem animação, som e impacto próprios.

**Prova de utilidade:** Truque e Badalada somam de 20% a 30% do dano ou das conversões. O robô que não usa nenhum vence pelo menos 20 pontos a menos.

## 4. Fichas das meias

Verde para vantagem, vermelho para desvantagem, sempre com número e regra exatos.

**Comum, a costureira**
- + Remendados custam 4 de Força de cada brinquedo, em vez de 6
- + Começa com 1 Linha Dourada
- + Carrega 4 armas
- − No máximo 50 aliados
- − 15% menos dano das armas

**General, o comandante**
- + Até 150 aliados, e começa com 10 sapos
- + 1% de dano da turma a cada 10 aliados
- + Até 6 Remendados ao mesmo tempo, em vez de 4
- − Só 1 arma, com 50% menos dano

**Furada, a solitária**
- + Carrega 6 armas, com 15% mais ritmo
- + 3% de dano das armas por brinquedo libertado na onda, até 60%
- + Costura peças de brinquedo nas armas
- − Nunca tem aliados
- − Cura entre ondas pela metade

**De Bebê, a ligeira**
- + 30% mais velocidade e metade do tamanho
- + Desvio no último instante explode e dá 2% de crítico na onda, até 30%
- − A vida máxima nunca passa de 15
- − 30% menos Retalhos

Observações:

- As duas primeiras linhas da Comum e a terceira da General e da Furada dependem da Parte 2. Na Parte 1, deixe-as prontas nos dados e fora da ficha.
- **O texto é gerado dos valores reais do `.tres`**, para nunca mentir. Crie um teste para isso.
- O bônus que cresce aparece perto da vida. Exemplo: "Livres: +45% de dano".
- O mesmo cuidado vale para armas, Achados, Bordados, Truques e Badaladas: sempre **quanto, quando e por quanto tempo**.

## 5. Atributos

De 24 para 14:

| Grupo | Atributos |
|---|---|
| Meia | Vida · Armadura · Velocidade · Tamanho da luz · Retalhos |
| Armas | Dano · Ritmo · Alcance · Crítico |
| Turma | Tamanho da turma · Força da turma |
| Poderes | Recarga do Truque · Velocidade do Relógio · Efeitos |

- **Força da turma** junta dano e vida dos aliados. **Efeitos** junta fogo, cola e atordoamento. Golpe duplo entra em Crítico.
- O que saiu deixa de ser atributo. Se um item precisar, a regra vem escrita **no próprio item**.
- Tocar num atributo explica em uma frase, com o valor atual: "Ritmo +20%: suas armas atacam 20% mais rápido".
- Mostre primeiro os 4 mais úteis para a meia escolhida, e o resto num toque.

### Consertos pendentes, se ainda não foram feitos
- O robô das medições reage com cerca de 0,3 s de atraso e erra parte dos desvios.
- No varal, a cabeça da Meia Comum aparece cortada quando abre a boca.
- Inimigos longe da luz às vezes ganham contorno dourado e parecem aliados.
- Apagar os 9 arquivos `.whl` da pasta principal, já autorizado.

### Entrega da Parte 1
Relatório curto, zip da versão Web, imagens das fichas e da loja, e vídeo com os 8 Truques e as 8 Badaladas. Equilíbrio só aproximado: 12 seeds por meia. A prova grande fica para a Parte 3.

---

# PARTE 2: Mesa de Costura

É a mecânica de assinatura do jogo. Merece o maior capricho.

## 6.1 A ideia
Costurar dois brinquedos **diferentes** e criar um **Remendado**: um monstrinho com partes dos dois, maior, único e com um poder novo.

## 6.2 Como funciona
1. **Linha Dourada** é o recurso. Cada elite e cada chefe derrotado dá 1. A primeira chega na onda 3, com a primeira elite.
2. Entre as ondas, a loja tem a aba **Mesa de Costura**, que brilha quando há algo possível.
3. O jogador escolhe dois tipos de brinquedo. Só aparecem pares que têm receita.
4. **Custo:** 1 Linha Dourada e **6 de Força de cada tipo** (4 para a Comum). Conta em Força, então um Grandão de Força 3 vale por 3. O troco volta para a turma.
5. A costura acontece na tela: agulha, linha, um susto, e o Remendado abre os olhos com o nome em letras grandes. Dá para pular depois da primeira vez.

## 6.3 Regras que evitam problemas
- **Limite:** 4 Remendados diferentes ao mesmo tempo (6 para a General).
- **Repetir a receita** não cria outro: sobe o mesmo para o nível 2 e depois 3. O poder muda em cada nível. A decisão é entre ter **vários ou poucos muito fortes**.
- **Quando cai, ele descostura:** volta como 2 brinquedos pequenos de cada tipo. Nunca some por completo. Para trazê-lo de volta, é preciso costurar de novo, e o nível é mantido.
- **Bônus de tribo:** cada Remendado conta 3 de Força para as duas tribos, para não punir quem costura.
- **Participação:** juntos, os Remendados ficam entre 20% e 35% do dano da turma. São estrelas, mas não substituem o exército.
- **Descoberta:** uma receita nunca feita mostra a silhueta e uma dica do papel dela, como "salta e atropela". Depois da primeira vez, mostra tudo.
- **Ensino:** a primeira costura, depois da onda 3, é guiada em até 3 passos curtos.

## 6.4 As 7 receitas

| Receita | Remendado | Poder | Possível a partir da onda |
|---|---|---|---|
| Sapo + Aviãozinho | **Sapo-Bomba** | Voa e solta poças de cola | 3 |
| Aviãozinho + Dinossauro | **Pterodátilo** | Mergulha, agarra um inimigo e o arremessa nos outros | 4 |
| Aviãozinho + Pião | **Helicóptero** | Ergue inimigos do chão e os derruba juntos | 6 |
| Pião + Macaco | **Discoteca** | Gira e atordoa em volta, no ritmo da música | 8 |
| Macaco + Dinossauro | **Rei do Barulho** | O rugido aumenta em 25% o dano dos aliados por 4 s | 8 |
| Sapo + Carrinho | **Sapomóvel** | Salta e atropela onde cai | 11 |
| Dinossauro + Carrinho | **Dino-Turbo** | Investe em linha, deixando fogo | 11 |

As receitas com Carrinho chegam tarde, então precisam ser as mais fortes. As outras 8 combinações ficam para a versão da Steam.

## 6.5 Visual
- Cerca do dobro do tamanho de um brinquedo comum, com **partes reconhecíveis dos dois** e costura dourada grossa e visível.
- Expressão própria: um pouco torto, orgulhoso e fofo.
- Como são poucos, podem ser nós normais. Até 1.500 triângulos cada.
- Um ícone de cada Remendado vivo aparece no canto da tela.

## 6.6 Grandões
- A junção automática de 3 iguais continua, porque segura o limite da turma, mas passa a ser visível: um pulo, um som e um remendo no corpo.
- O aviso explica: "3 Sapos viraram 1 Sapo Grandão, com a força de 3".
- Três Grandões iguais viram um **Chefão**, com a força de 9.
- As palavras "veterano" e "fusão" somem do jogo.

## 6.7 A Furada costura armas
Ela não tem turma, então usa a Linha Dourada de outro jeito. Cada brinquedo libertado deixa uma **peça**. Com 1 Linha e 6 peças do mesmo tipo, ela costura a peça **numa arma**. Cada arma aceita uma.

| Peça | Efeito na arma |
|---|---|
| Sapo | O golpe salta para mais 1 inimigo |
| Aviãozinho | 30% mais alcance |
| Dinossauro | Críticos ferem por mais 3 s |
| Pião | Puxa o alvo para perto |
| Macaco | 15% de chance de atordoar por 0,5 s |
| Carrinho | Deixa fogo no chão |

A peça aparece no desenho da arma e no golpe.

## 6.8 Álbum de Remendados
Uma página do Álbum de Figurinhas mostra as 7 receitas, com silhueta até a descoberta. Completar o álbum libera um visual especial da turma.

### Entrega da Parte 2
Relatório curto, zip da versão Web, imagem de cada Remendado e um vídeo com a primeira costura guiada e os 7 em ação. Responda no relatório: **alguém que nunca jogou entenderia a Mesa em 10 segundos? Por quê?** Equilíbrio aproximado, com 12 seeds por meia.

---

# PARTE 3A: Loja, Portas, Achados e Retalhos (conteúdo)

## 7.0 Antes de começar
- **Desenhos por quadro:** o pior caso está em 99, com limite de 100. Junte desenhos e abra espaço para pelo menos 8 **antes** de acrescentar qualquer coisa. Os Achados visíveis e os Retalhos entram em desenhos já existentes ou num só para todos.
- **Tambor de Lata:** as baquetas batem de verdade, grandes e visíveis, antes da onda no chão.
- **Com 6 armas**, os números não podem esconder os golpes: menores e mais juntos quando a arena enche.
- **De Bebê paga 5 de Força** por tipo na Mesa de Costura, escrito na ficha. A Comum continua com 4, e as outras com 6.
- Aqui não há ajuste de equilíbrio. Meça 4 seeds por meia, só para achar algo quebrado.

## 7.1 Armas
Feitas na Etapa Arsenal (`docs/ARSENAL.md`). Aqui só entram no equilíbrio.

## 7.2 Achados: de 48 para 64
- 12 lendários que mudam a partida, no máximo um de cada. Exemplos:
  - *Meia Trocada*: os bônus de Dano das armas e de Força da turma trocam de lugar.
  - *Linha Infinita*: cabe mais 1 Remendado, mas a turma perde 20 lugares.
  - *Relógio Adiantado*: a Badalada enche com 8 marcas, mas dura metade.
- Todo Achado raro ou melhor tem vantagem **e** custo.

## 7.3 Três novidades na loja
- **Fiado:** compre uma oferta sem ter Retalhos. O Cofrinho cobra o preço mais 50% no fim da onda seguinte. Se não houver o suficiente, ele toma **aquele item** de volta, reclamando, e fica com o que você tinha juntado para pagar. Uma dívida por vez. Não vale na última loja.
- **Baú de elite:** no fim da onda, cada elite derrotada rende um Achado. Fique com ele ou troque por Retalhos.
- **Pechincha:** uma oferta por loja, com 60% de desconto e um defeito mostrado **antes** da compra.

## 7.4 Ritmo
- Ordem entre as ondas: Contagem, Baú, melhoria de Truque (ondas 4 e 8), Loja com a aba da Mesa de Costura, Portas.
- Um jogador que já conhece o jogo resolve tudo em menos de 45 segundos.
- Cada loja oferece pelo menos uma coisa boa para a meia e o caminho atual, e pelo menos uma tentação de outro caminho.

## 7.5 Portas: escolher a próxima onda
Depois da loja, duas portas do quarto se abrem, e o jogador escolhe por qual entrar. O objetivo é fazê-lo **planejar** a partida, não só reagir.

- **Quando:** antes das ondas 4, 6, 7, 8, 9, 11, 12, 13 e 14. As ondas 1 a 3 são fixas, para ensinar, e as 5, 10 e 15 são dos chefes.
- **O que cada porta mostra:** os 2 brinquedos mais comuns da onda, o perigo (1 a 3 luas) e o prêmio exato. Nada escondido.
- **A porta muda** quais brinquedos predominam e o que se ganha. A duração da onda e as elites que já viriam continuam iguais.
- Só aparecem brinquedos já apresentados até aquela onda.

| Porta | Perigo | O que muda | Prêmio ao vencer a onda |
|---|---|---|---|
| **Calma** | 1 lua | Nada a mais | 15% mais Retalhos |
| **Enxame** | 2 luas | 30% mais inimigos, mais fracos | Primeira troca de ofertas grátis e 1 oferta a mais na loja |
| **Bagunçada** | 2 luas | O dobro de ataques marcados | 1 Achado, entre 2 |
| **Elite** | 3 luas | 1 elite extra | 1 Linha Dourada, além da que a elite normal dá |

- As duas portas são sempre de tipos **diferentes** e com brinquedos **diferentes**.
- A porta Elite aparece de 3 a 4 vezes por partida, e a elite extra **não** dá outra Linha: o prêmio já é ela.
- Se o jogador está a um brinquedo de fechar uma receita, a porta que o traz mostra um pequeno ícone de agulha.
- O sorteio vem da seed. No Desafio Diário e no Código de Desafio, todos recebem as mesmas portas.
- **Nenhuma porta pode ser sempre a melhor.** Na prova final, nenhuma passa de 60% das escolhas do robô bom quando é oferecida.

## 7.6 Achados visíveis na meia
A meia vai mudando durante a partida, e olhar para ela conta a história das escolhas.

- 5 lugares: **cabeça, olhos, pescoço, corpo e costas**. O Achado mais recente de cada lugar é o que aparece. O efeito dos outros continua.
- Os **12 lendários têm peça própria**. Os demais dividem cerca de 12 peças, com cores diferentes. Os que não combinam com nenhuma ficam sem peça.
- Até 300 triângulos por peça. A silhueta de cada meia continua reconhecível, e a boca e a expressão nunca ficam cobertas.
- Aparecem na partida, na loja e na tela final. São só aparência: não mudam o tamanho de quem leva golpe.

## 7.7 Contagem da onda
No fim da onda, os números sobem um por um, cada vez mais rápido e com som mais agudo: brinquedos libertados, desvios perfeitos, prêmio da porta, Retalhos varridos pelo Cofrinho, dívida do Fiado e o total de Retalhos.

- Destaca **a estrela da onda**: a arma, o aliado ou o Remendado que mais ajudou, com o número.
- Até 3 segundos, e um toque pula. É só exibição, não muda quanto se ganha.
- Quem reduz efeitos nas opções vê o resultado direto.

## 7.8 Retalhos: dentro da luz, amigo; fora dela, tecido
Hoje o dinheiro não pede nenhuma decisão. Esta regra cria uma a cada inimigo.

- **Derrotado dentro da luz:** o fio é cortado, ele vira aliado e deixa 1 parte de Retalhos.
- **Derrotado fora da luz:** ele se desfaz e deixa **o dobro**. A escolha é entre crescer a turma e encher o bolso.
- **É preciso buscar.** Os Retalhos ficam onde caíram e só são puxados a 2 m da meia, ou mais com Achados.
- **Sobra:** no fim da onda, o Cofrinho varre o que ficou no chão, entrega **metade** e guarda o resto, reclamando. Nada de coleta automática completa.
- **Elites** deixam um rolo de tecido, que vale 10. **Chefes** soltam uma chuva de Retalhos.
- No máximo 60 no chão. Acima disso, o valor soma no mais próximo, que cresce.
- **Achado novo, *Sapo Catador*:** 3 aliados pequenos param de lutar e trazem os Retalhos até a meia. É a turma ajudando, mas com custo.
- Ajuste os preços para que a renda média por partida continue parecida com a de hoje.
- **Confira na prova:** nem ficar só dentro da luz nem só fora pode ser sempre melhor. Para a Furada, que não tem turma, o bônus por libertado precisa valer tanto quanto o dobro de Retalhos.

### Entrega da Parte 3A
Validação e testes limpos. Imagens da loja com Fiado, Baú e Pechincha, das Portas, da Contagem, dos Retalhos no chão e de uma meia com os 5 lugares ocupados, em 844×390. Vídeo de até 1 minuto. Desenhos e triângulos no pior caso. Diga a branch e o commit, e **pare antes da Parte 3B**.

---

# PARTE 3B: Equilíbrio e prova final

## 8. Prova final, uma vez só
**Antes de medir, conserte o robô.** 31% dos toques que a Furada levou aconteceram com ele andando na direção dos inimigos. Ele recua quando está perto demais, busca Retalhos quando há espaço e escolhe entre lutar dentro ou fora da luz. Guarde a nota do robô antigo para comparar.

**Problemas conhecidos, nesta ordem:**
1. **Furada:** é a mais fraca. Cai nas ondas 4 a 6, porque não tem turma na frente. Prefira defesa e fuga a mais dano. Tudo aparece na ficha, sem bônus escondido.
2. **General:** se perde a turma antes da Marionetista, não consegue mais causar dano, e a luta não acaba. Dê a **todas** as meias um jeito de voltar: na luta final, as caixas-surpresa sempre soltam brinquedos fáceis de libertar quando a turma está vazia. Nenhuma luta de chefe passa de 4 minutos com um robô que joga.
3. **De Bebê:** costura pouco, mesmo com o custo menor. Confira se 5 resolve sem passar de 60% de vitórias.

- O robô bom e o ao acaso também escolhem portas.
- Robô com atraso e erros. Ajustes com 20 seeds por rodada, no máximo 4 rodadas. No fim, 40 seeds novas na Noite 1.
- Cada meia, com boas escolhas, vence de **30% a 60%**.
- **Escolhas ao acaso vencem no máximo 15%.** É a meta mais importante. Se falhar, explique por meia o motivo.
- Quem nunca costura vence pelo menos 15 pontos a menos.
- Uma partida completa **com tela** para cada meia, sem erros nem avisos no registro.
- Se algo ficar fora da meta, relate com honestidade, sem repetir a prova até passar.

### Entrega da Parte 3B
Relatório curto, tabelas por meia e por arma, e um vídeo de até 2 minutos com uma partida bem jogada. Diga a branch e o commit, e **pare antes da Etapa 12**.

---

## 9. Se faltar tempo, corte nesta ordem
1. Pechincha
2. Achados visíveis: manter só as peças dos lendários
3. Segundo Truque de cada meia
4. Badaladas 5 a 8
5. Achados além dos 12 lendários novos
6. Receitas do Helicóptero e do Rei do Barulho

**Não corte:** Mesa de Costura, Portas, regras dos Retalhos, fichas específicas, atributos simplificados e a prova das escolhas. Recomende os cortes; o Diogo decide.

## 10. Guardado para a Steam: não fazer agora
- **Conversas no varal:** as meias comentam a última derrota, e a Marionetista lembra como venceu.
- **Caixa trancada:** um item lendário que some se a meia levar um golpe nos 10 segundos seguintes.
- **Modo Infinito** depois de vencer.
- As outras 8 receitas de Remendados.
