# Meia-Noite: Etapa Poderes das Meias

**Pedido do coordenador, a partir do que o Diogo sentiu jogando.** Entra depois da Parte 3B e antes da Etapa 12. Salve em `docs/PODERES.md`.

## 1. O problema
O Diogo jogou com a De Bebê e **não percebeu o que é desviar no último instante, nem quando explodiu alguém**. O código explica: a janela é de 0,4 s e nada na tela avisa quando ela começa; a explosão é um anel creme no meio da luta. As outras meias têm o mesmo defeito: o poder é uma porcentagem que ninguém vê.

## 2. A regra para todas
O poder de cada meia precisa de quatro coisas:
1. **Aviso antes:** dá para ver que ele está perto de acontecer.
2. **Causa clara:** dá para ver de onde veio e quem ele atingiu.
3. **Contador:** um medidor próprio no painel, abaixo da turma, com ícone e valor.
4. **Palavra e som próprios**, curtos e reconhecíveis.

**Teste:** quem nunca jogou assiste a 20 segundos com cada meia, sem ler a ficha, e diz o que ela faz de especial.

## 3. As quatro meias

### De Bebê: o balão que estoura
- **Aviso:** quando ela está dentro de uma marca, os últimos **0,6 s** ficam **dourados**. Um anel se fecha até a borda, aparece "!" sobre ela e toca um chocalho curto. É a hora de sair. Vale para círculos, linhas e golpes de chefe.
- O dourado e a janela são a **mesma coisa**: saiu durante o dourado, deu certo, sempre. A janela passa de 0,4 para 0,6 s. O Achado que aumenta a janela aumenta também o dourado.
- **Acerto:** no lugar **de onde ela saiu** fica um balão de chiclete rosa, que incha em 0,15 s e **estoura**. Os brinquedos atingidos voam para longe, com número de dano e confete.
- Câmera lenta de 0,2 s, no máximo uma vez a cada 3 s, e a palavra **"UFA!"**, depois "UFA! ×2", "×3".
- **Medidor:** "Desvios ×3 · Crítico +6%". Zera no fim da onda.
- Fora da janela, nada acontece, mas a marca não fica dourada para as outras meias. Para elas, o desvio perfeito que enche o relógio ganha só um brilho pequeno e um "tic".
- **Primeira partida:** a primeira marca dela é lenta, com a dica "Espere ficar dourado e saia!".

### Furada: costura os próprios furos
- Cada brinquedo libertado manda um **fio dourado** até ela, que fecha um furo do corpo.
- **As armas crescem e brilham** com o bônus: no máximo de +60%, ficam 1,5 vez maiores, junto com os projéteis. O alcance do golpe não muda.
- No máximo, aparece **"COSTURADA!"**, com brilho em volta dela até o fim da onda.
- A cada 6 libertados, um **coração** sai do brinquedo e voa até ela: "+1".
- No começo da onda, metade dos furos reabre, e dá para ver.
- **Medidor:** "Dano +45%", com a barra até 60%.

### General: o batalhão
- Troque "+1% de dano a cada 10 aliados" por **três postos bem marcados:**

| Aliados | Posto | Dano da turma |
|---|---|---|
| 30 | **Pelotão** | +4% |
| 70 | **Batalhão** | +9% |
| 120 | **Exército** | +15% |

- A cada posto, sobe uma **bandeira** atrás dela, toca um clarim, e a turma marcha no mesmo passo, com um contorno mais vivo.
- Se a turma encolhe, a bandeira cai, com aviso. O posto só cai 3 s depois, para não piscar.
- **Medidor:** "Pelotão · faltam 12 para Batalhão".

### Comum: remendos que seguram golpes
Hoje, durante a luta, ela não tem nada de especial. Ganha um poder:
- **A cada 25 brinquedos libertados**, costura um **remendo colorido** no próprio corpo, bem visível. No máximo 2.
- **O remendo segura um golpe inteiro:** descola, voa e empurra quem está em volta. Aparece "O remendo segurou!".
- Os remendos passam de uma onda para a outra. Começa a partida com 1.
- **Medidor:** os 2 remendos, com um deles enchendo.
- Entra na ficha como vantagem.

## 4. Fichas
Na "Escolha a meia", a primeira linha de cada uma passa a ser o poder, em uma frase:
- **De Bebê:** "Saia da marca **dourada** e deixe um balão que explode"
- **Furada:** "Libertar brinquedos **costura** você e faz as armas crescerem"
- **General:** "Com 30, 70 e 120 aliados, a turma sobe de **posto**"
- **Comum:** "A cada 25 libertados, ganha um **remendo** que segura um golpe"

A meia grande dessa tela mostra o poder numa animação curta, repetida a cada 4 s.

## 5. Pendências da Parte 3B
1. **Costurar precisa valer a pena.** Na prova, quem costura não venceu mais do que quem não costura. O Remendado vale mais do que os brinquedos que custou: comece com 1,5 vez o dano e a vida atuais, e ele não ocupa vaga na turma. Meta: quem costura vence pelo menos **10 pontos** a mais, na soma das quatro meias.
2. **De Bebê em 72%.** As linhas da Marionetista passam a arrebentar aos 3 minutos, mais depressa, mantendo o limite de 4. Se ainda passar de 60%, baixe o crítico por desvio, não a explosão.
3. **Bolinhas de Gude** causam menos de 1% do dano. Conserte: devem acertar os inimigos do caminho e valer tanto quanto as outras de Arremesso.
4. O remendo deixa a Comum mais forte. Se ela passar de 60%, aumente os libertados por remendo.

## 6. Limites
- Desenhos e triângulos dentro do limite atual. Efeitos juntos nos sistemas que já existem.
- Quem reduz efeitos não tem câmera lenta nem tremor, mas mantém o dourado, os medidores e as palavras.
- Dourado nunca é a única pista: há também o anel, o "!" e o som.
- Nada novo cobre marcas de ataque nem os Retalhos.

## 7. Equilíbrio
Use os robôs rápidos. O robô da De Bebê aprende a esperar o dourado, com atraso e erros humanos. No máximo 3 rodadas de 20 seeds. No fim, 40 seeds novas por meia, 40 ao acaso e 20 por meia sem costurar. Metas: cada meia de 30% a 60%, e ao acaso até 15%. Se algo ficar fora, relate e pare.

## 8. Se faltar tempo, corte nesta ordem
1. Animação do poder na escolha das meias
2. Marcha no mesmo passo da General
3. Furos que fecham no corpo da Furada (mantenha o fio e as armas que crescem)

**Nunca corte:** o dourado e o balão da De Bebê, os medidores e os remendos da Comum.

## 9. Entrega
Validação e testes limpos. Vídeo de 40 segundos com som, 10 por meia, mostrando o poder acontecer. Imagens dos 4 medidores e das 4 fichas em 844×390. Tabela da prova. Commit e push, sem PR nem tags. Registre no `PROGRESSO.md`, diga a branch e o commit, e pare antes da Etapa 12.
