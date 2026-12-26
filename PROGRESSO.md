# PROGRESSO — Meia-Noite (antes: Folkhorde)

> **Branch atual do trabalho: `claude/gifted-edison-3xhh12`** (desde 2026-12-26). Ela parte do commit `4d19d13` (fim da Parte 3A) e traz a Parte 3B da Grande Atualização. No GitHub Desktop, clique em **Fetch origin**, escolha esta em **Current branch** e clique em **Pull origin**.

> **Como voltar ao tema antigo:** no GitHub Desktop, escolha `claude/admiring-maxwell-g4uf8i` em **Current branch**. É o jogo do folclore, com as mesmas regras de hoje. Nada foi apagado.

> **Cópia de segurança (fim da Etapa Visual, antes da Etapa de Escolhas):** commit `86cd49ea6d2660c272d8d37baca0da3b0e1b2604`.
> O GitHub recusou o envio da tag `reserva-antes-das-escolhas` (erro 403: esta sessão só pode enviar branches), então a tag existe só na nuvem. **A reserva no GitHub é a branch `claude/eager-ptolemy-c5osbw`**, parada exatamente nesse commit. Ninguém deve enviar nada para ela.
>
> **Como voltar à reserva sem apagar o trabalho novo:**
> 1. No GitHub Desktop, clique em **Fetch origin**.
> 2. Clique em **Current branch** e escolha `claude/eager-ptolemy-c5osbw`. A pasta passa a mostrar o jogo antigo, e o trabalho novo continua guardado na outra branch.
> 3. Abra o projeto na Godot e jogue. Não faça commit nessa branch.
> 4. Para voltar ao trabalho novo, clique em **Current branch** e escolha `claude/gifted-noether-2qq4j8`.
>
> Se decidir ficar de vez com a versão antiga, peça ao Claude: "crie uma branch nova a partir do commit 86cd49e e continue nela". Nada é apagado.

## Etapa atual: Parte 3B da Grande Atualização (status: pronta na nuvem, com duas metas de equilíbrio não atingidas; falta o teste do Diogo)

> **Funcionalidades congeladas desde a Etapa 9**, com três exceções autorizadas: a Etapa de Escolhas, a Etapa Personagens e Arsenal e a Grande Atualização (`docs/GRANDE_ATUALIZACAO.md`).

A Parte 2 traz a Mesa de Costura: 7 Remendados, as peças da Furada, os Grandões visíveis e a página do Álbum. Sem tag, como na Parte 1. A Parte 3A traz 64 Achados, Fiado, Pechincha, Baú, Portas, Contagem e os Achados visíveis na meia. A Parte 3B traz os consertos, o robô novo e a prova final. **Parei antes da Etapa 12.**

> Daqui para baixo, os textos das etapas antigas usam os nomes de antes. A tradução está em "Decisões da Etapa Tema".

## Histórico de etapas (uma linha por etapa: data, tag, resumo)

- 2026-12-21, sem tag (pendente): Etapa 1 feita na nuvem, pelo celular. Projeto, Guardião, câmera, debug, scripts, testes e presets prontos; faltam a exportação Windows e o checklist manual.
- 2026-12-21, sem tag (pendente): Etapa 2 feita na nuvem. Multidão (CrowdManager), conversão pela Aura, ataque automático do Guardião, benchmark e 56 testes prontos; multidão a 3,4–3,7 ms por tick na nuvem (meta: até 6 ms); falta o benchmark de FPS no PC.
- 2026-12-21, sem tag (pendente): Etapa 3 feita na nuvem. Inimigos causam dano, aliados absorvem golpes, morte do Guardião com tela de Derrota, Fúria, Força da Legião, zoom dinâmico, HUD, valores conferidos com o documento de design; ajuste do coordenador (Fúria só depois de 15 aliados), controles de toque, contador de FPS e versão Web em zip para o itch.io; 80 testes; multidão a 2,9–3,0 ms por tick; faltam o playtest e o benchmark no PC.
- 2026-12-21, sem tag (pendente): Etapa 4 feita na nuvem. 15 ondas em `.tres`, fusão em veteranos, 3 formações, Onça e Saci, habilidades por dados, projéteis do Morcego, XP e cartas, Zarabatana e Borduna, 4 Dons, Luz no chão com ímã, loja com 4 relíquias; robô de teste e vídeo; 116 testes; multidão a 4,2 ms por tick, CPU 7,7 ms, 30 draw calls, 87 mil triângulos (tudo dentro do orçamento); faltam o checklist e o FPS no PC e na Web.
- 2026-12-21, sem tag (pendente): Etapa 5 feita na nuvem. Desempenho otimizado (custo real de um quadro de 3,8–4,3 para 2,9–3,2 ms; monitor da Godot de 7,7 para 6,7 ms), Investida em cunha, elites com escolta, Onda de Purificação com cadeia e efeito completo, juice básico, sons provisórios, Lobisomem com entrada de cinema, ataques e recrutamento; benchmark com purificação forçada; vídeos da onda 3 e do Lobisomem; 136 testes; faltam o checklist e o FPS no PC e na Web.
- 2026-12-22, sem tag (pendente): Etapa 6 feita na nuvem. Correções do coordenador (Escudo segura o anel, guarda do Guardião, cura de 25%, loja nunca vazia, clarão dourado), Curupira e Mula, bônus de tribo 3/9/27, Oferenda, 6 relíquias por gatilhos, Totens e Treinar, 6 armas, 8 Dons, Grito da Mata, Boitatá, Cuca com caldeirões e exército espelho, amanhecer, telas de vitória e derrota; 187 testes; sementes que passam da onda 5: de 3 para 10 em 10; faltam o checklist, o 2º playtest e o FPS no PC e na Web.
- 2026-12-22, sem tag (pendente): Etapa 7 feita na nuvem. Modelos low-poly das 6 criaturas, Iberê, Lobisomem, Boitatá, Cuca e caldeirões, construídos por código a partir de formas simples; paleta dourado/roxo, contorno e animação por shader; clareira com mata em volta; luz da noite ao amanhecer; 198 testes; multidão a 3,1 ms, 38 draw calls, 426 mil triângulos; faltam o checklist e o FPS no PC e na Web.
- 2026-12-22, sem tag (pendente): Etapa 8 concluída na nuvem (ataques marcados, caçadores, ondas mais difíceis, dois robôs, qualidade Alta e Baixa, relíquias 7 a 12, evoluções, altares, eventos raros, Caderno de Lendas, salvamento e Jaci).
- 2026-12-22, sem tag (pendente): Etapa 9 concluída na nuvem (correções da Etapa 8, luta completa da Cuca com falas, amanhecer, juice, replay do melhor momento, Card da Partida, Código de Desafio e Desafio Diário). **Funcionalidades congeladas.**
- 2026-12-23, sem tag (pendente): Etapa 10 concluída na nuvem (música em camadas e sons finais feitos por código, menus e HUD finais com fonte própria, opções salvas, controle em todos os menus, português e inglês completos, horda cheia legível, checagem automática do zip).
- 2026-12-23, sem tag (pendente): Etapa 11 concluída na nuvem (telemetria por onda, experiência e loja nas metas do documento, primeiras ondas mais justas, dificuldade final medida em 40 seeds novas, 6 cenários de pior caso no benchmark, casos de borda corrigidos, roteiro do 3º playtest).
- 2026-12-23, sem tag (pendente): Etapa Visual concluída na nuvem (mata viva, criaturas nas cores naturais com contorno dourado, personagens articulados, 39 ícones, efeitos novos; partidas dos robôs idênticas à base aprovada).
- 2026-12-23, sem tag (pendente): Etapa de Escolhas concluída na nuvem (armas compradas e combinadas na loja, 40 relíquias, 16 Dons, 13 atributos, 6 caminhos, 2 guardiões com estilos próprios, 5 Noites, prova com o robô).
- 2026-12-24, sem tag (pendente): Etapa Tema concluída na nuvem (o folclore virou brinquedos à meia-noite: arte, nome, textos, 88 ícones, música e sons; regras e partidas idênticas).
- 2026-12-24, sem tag (pendente): Etapa Personagens e Arsenal concluída na nuvem, com três meias fora da meta de vitórias (12 armas em 4 famílias, 4 meias jogáveis com regras próprias, tela em forma de varal, 8 achados exclusivos, ícone e tela de carregamento próprios, folga de triângulos, prova com o robô).
- 2026-12-24, sem tag (a pedido): Parte 1 da Grande Atualização concluída na nuvem (8 Truques com melhorias nas ondas 4 e 8, 8 Badaladas no relógio de 12 marcas, fichas geradas dos valores reais, 14 atributos).
- 2026-12-25, sem tag (como pedido): Painel de Tecido concluído na nuvem (painel da corrida, Retalhos no chão, loja, cartas e "Escolha a meia" com acabamento de pano; só aparência).
- 2026-12-25, sem tag (como pedido): Parte 1 e Painel de Tecido juntos na mesma branch.
- 2026-12-25, sem tag (como pedido): loja nova, "Escolha a meia" e cartas com número grande concluídas na nuvem (só a disposição das telas).
- 2026-12-25, sem tag (como na Parte 1): Parte 2 da Grande Atualização concluída na nuvem (Mesa de Costura, 7 Remendados, peças da Furada, Grandões, página do Álbum, loja e cartas com letra maior).
- 2026-12-25, sem tag (como pedido): Etapa Arsenal concluída na nuvem (16 armas que existem no mundo e atacam do lugar delas, 4 novas, efeito próprio no nível IV, famílias que crescem com um atributo, números de dano novos, dano por arma na pausa e no fim).
- 2026-12-25, sem tag (como pedido): Etapa Trilha concluída na nuvem (trilha sonora nova do coordenador, música própria na loja e crédito dos instrumentos nas opções).
- 2026-12-26, sem tag (como pedido): Parte 3A da Grande Atualização concluída na nuvem (64 Achados, Retalhos dentro e fora da luz, Fiado, Pechincha, Baú de elite, Portas, Contagem da onda e Achados visíveis na meia).
- 2026-12-26, sem tag (como pedido): Parte 3B da Grande Atualização concluída na nuvem (golpe sem sumir, dicas de toque, robô que busca Retalhos, volta por cima na luta final, prova única com 280 partidas; De Bebê e costura fora da meta).

## Parte 3B da Grande Atualização (2026-12-26, `docs/GRANDE_ATUALIZACAO.md`, seção 8)

**Pronta na nuvem, na branch `claude/gifted-edison-3xhh12`.** Vídeo de uma partida bem jogada em `docs/videos/grande-parte-3b.mp4`. Sem tag e sem PR. **Parei antes da Etapa 12.**

### Resultado da prova única (Noite 1, 40 seeds novas: 9101 a 9140)

| Meia | Vitórias | Meta | Resultado |
|---|---|---|---|
| Comum | 16 de 40 (40%) | 30% a 60% | **na meta** |
| General | 18 de 40 (45%) | 30% a 60% | **na meta** |
| Furada | 14 de 40 (35%) | 30% a 60% | **na meta** |
| De Bebê | 29 de 40 (72%) | 30% a 60% | **acima** |
| Escolhas ao acaso | 5 de 40 (12%) | até 15% | **na meta** |

Ao acaso, por meia sorteada: De Bebê 2 de 13, Furada 2 de 9, General 1 de 12, Comum 0 de 6.

**Fora da meta 1: a De Bebê vence demais.** Em 27 das 29 vitórias, a luta final passou de 2 minutos e as linhas da Marionetista já estavam arrebentando sozinhas. Ela quase não morre nessa luta (o robô desvia muito e o golpe dela é pequeno), então basta aguentar. Sugestão para o próximo ajuste: as linhas começarem a arrebentar mais tarde e mais depressa (por exemplo, aos 3 minutos), o que mantém o limite de 4 minutos.

**Fora da meta 2: costurar não compensa.** Mesmas 20 seeds (9101 a 9120), com e sem a Mesa de Costura:

| Meia | Costurando | Sem costurar | Diferença (meta: 15 pontos a menos) |
|---|---|---|---|
| Comum | 8 de 20 | 7 de 20 | 5 pontos a menos |
| General | 10 de 20 | 12 de 20 | 10 a mais |
| Furada | 8 de 20 | 10 de 20 | 10 a mais |
| De Bebê | 15 de 20 | 14 de 20 | 5 pontos a menos |
| Todas | 41 de 80 | 43 de 80 | **nenhuma vantagem** |

A explicação mais provável: o Remendado custa brinquedos da turma, e o dano dele (20% do dano da turma na Comum, 14% na General) só repõe o que eles faziam. Na De Bebê ele quase não aparece (5%). Com 20 seeds, diferenças de até umas 5 partidas podem ser sorte; a vantagem de 15 pontos, porém, não apareceu em nenhuma meia.

### As outras metas da prova

- **Lutas de chefe:** a mais longa durou 228 segundos (limite: 4 minutos).
- **Portas:** nenhuma passa de 60% das vezes em que aparece. Bagunçada 58%, Elite 55%, Calma 45%, Enxame 44%.
- **Brinquedos fáceis das caixas-surpresa:** apareceram em 44 das 160 partidas das quatro meias: 29 da De Bebê, 14 da Furada (todas as lutas finais dela) e 1 da Comum. A General não precisou: quando ela perde a turma, em geral cai antes da onda 15.

### Dano por arma (parte do dano das armas de cada meia; partidas em que apareceu)

| Meia | Armas |
|---|---|
| Comum | Estilingue 44% (37), Cabide 25% (32), Ioiô 16% (20), Régua 7% (23), Botão Saltitante 6% (4), Bolinhas de Gude 1% (21), Geleca 1% (1), Pistola de Água 0% (2) |
| General | Tambor de Lata 100% (40) |
| Furada | Alfineteiro 46% (23), Agulha e Linha 35% (40), Estilingue 13% (15), Tesoura 5% (19), Fita Métrica 2% (16), Cabide, Bolinhas de Gude e Ioiô menos de 1% |
| De Bebê | Ioiô 50% (39), Estilingue 26% (25), Cabide 19% (22), Alfineteiro 2% (14), Botão Saltitante 1% (1), Cama de Gato 1% (1), Bolinhas de Gude 0% (9) |

**As Bolinhas de Gude quase não causam dano:** o robô comprou em 35 partidas e elas nunca passaram de 1%. Vale olhar isso num próximo ajuste. Corneta, Vela, Chocalho e Caixinha de Música não foram escolhidos pelo robô, então esta prova não diz nada sobre eles.

### O que foi feito

- **Golpe:** a meia não some mais. Ela dá um brilho branco de 0,22 s, com a silhueta sempre visível.
- **Dicas no toque:** nenhuma cita tecla, mouse nem controle. Um teste procura textos novos que esqueçam disso.
- **Volta por cima:** na luta final, sem turma, todas as caixas-surpresa soltam brinquedos grandes que se libertam com um toque. Vale para todas as meias (na Furada, quando o bônus de libertados está baixo).
- **Fim garantido:** depois de 2 minutos de luta, as linhas da Marionetista arrebentam sozinhas, com aviso na tela.
- **Robô novo:** recua quando está perto demais, busca Retalhos quando chega antes dos inimigos, escolhe entre lutar dentro ou fora da luz e pesa as marcas em dobro da porta Bagunçada. Continua com atraso de 0,3 s e um ataque em cada cinco despercebido.
- **Robôs cerca de duas vezes mais rápidos:** `tools/fast_robot.sh` joga numa cópia com o motor de exportação. A partida é idêntica, conferida passo a passo.

### Números mudados (tudo aparece nas fichas)

| O quê | Antes | Agora | Motivo |
|---|---|---|---|
| Furada: armadura | 40% | 50% | defesa, porque caía na onda 4 |
| Furada: velocidade | +0% | +10% | fuga |
| Furada: 1 de vida a cada | 8 libertados | 6 libertados | defesa |
| General: vida | 36 | 48 | caía entre as ondas 4 e 8 |
| De Bebê: custo para costurar | 5 | 3 | com 5, só 3 de 10 partidas costuravam |
| De Bebê: Retalhos | -30% | -40% | vencia 70% |
| De Bebê: explosão ao desviar | 40 de dano, até 30% de crítico | 32 de dano, até 20% | vencia 70% |
| Estilingue de Botões: dano por nível | 13, 16, 24, 28 | 12, 14,5, 21,5, 25 | fazia 58% do dano das armas da Comum |

### Robô antigo e robô novo

| Meia | Robô antigo, números antigos (10 seeds) | Robô novo, números novos (40 seeds) |
|---|---|---|
| Comum | 7 de 10 | 16 de 40 |
| General | 4 de 10 | 18 de 40 |
| Furada | 2 de 10 | 14 de 40 |
| De Bebê | 6 de 10 | 29 de 40 |
| Ao acaso | 0 de 10 | 5 de 40 |

- **Toques na Furada:** de 4,3 para 3,4 por minuto. Mas a parte que acontece andando na direção dos inimigos **não caiu** (23% antes, 31% agora), porque ela agora se arrisca para buscar Retalhos.
- **Retalhos:** o robô pega uma parte maior (Comum: de 56% para 62%; General: de 49% para 59%), mas **ainda deixa mais de 100 no chão por onda**: Comum de 338 para 239, General de 306 para 243, Furada de 258 para 243, De Bebê de 307 para 258. A maior parte cai longe ou nos últimos segundos, e o Cofrinho devolve metade.
- **Preço, os 26% por onda ficam.** A Comum junta quase o mesmo até a onda 14: 8.339 antes, 8.404 agora. Só as três primeiras ondas rendem um pouco mais (171 → 192 até a onda 3).

### Como foi medido

- Foram 4 rodadas de ajuste, com **10 seeds por meia, e não 20**, para ganhar tempo (a regra de 2026-12-24 permite de 8 a 12). As três primeiras usaram as seeds 8001 a 8010; a quarta, 8011 a 8020.
- Depois da quarta rodada mudei só a vida da General (52 → 48), porque ela somava 13 vitórias em 20. Essa mudança não teve rodada própria.
- A prova rodou uma vez só, com os números congelados no commit `8b2b1a7`.

### Conferido na nuvem

- `tools/validate.sh`: OK, zero erros e zero avisos. `tools/test.sh`: 582 de 582 testes. Exportação Web: OK.
- **Uma partida inteira na tela com cada meia** (`tools/playthrough.sh`, seed 7001, robô invencível): as quatro venceram, com zero erros e zero avisos. A General da 7001, que antes ficava presa na luta final, venceu a Marionetista em 26 segundos. A luta mais longa foi a da De Bebê, com 180 segundos.
- **Luta normal:** multidão a 2,6 ms por tick (limite 6 ms).
- **Pior caso** (batalha final, 150 aliados, 6 armas no nível IV):

| Medida | Resultado | Limite |
|---|---|---|
| Multidão por tick, em média | 3,4 ms | 6 ms |
| Desenhos por quadro, no máximo | 86 | 100 |
| Triângulos no Baixo, no máximo | 187.232 | 200.000 |
| Triângulos no Alto, no máximo | **358 mil, 366 mil e 386 mil** (3 medições) | 370 mil |

**Triângulos no Alto: sem folga.** Uma das três medições passou do limite. Não veio desta parte: a versão anterior, medida ao lado das duas primeiras, deu 373 mil. O pico muda com os brinquedos que aparecem. O FPS real precisa do seu computador e do seu celular.

### Checklist manual (para o Diogo testar)

- [ ] Leve um golpe: a meia brilha em branco por um instante e não some.
- [ ] No celular, leia os avisos da primeira partida, as cartas e a escolha do Truque: nenhum fala de tecla, mouse ou controle.
- [ ] Jogue com a Furada: a ficha mostra 50% de armadura e +10% de velocidade. Veja se ela aguenta as ondas 4 a 6.
- [ ] Na luta final, perca a turma: as caixas-surpresa soltam brinquedos que se libertam com um toque.
- [ ] Demore mais de 2 minutos na luta final: aparece o aviso de que as linhas estão arrebentando, e ela perde vida sozinha.
- [ ] Com a De Bebê, costure um Remendado por 3 de Força e diga se vale a pena.
- [ ] Jogue uma partida costurando e outra sem costurar: sente diferença?

### Resumo para o coordenador

Parte 3B pronta na `claude/gifted-edison-3xhh12`. Prova única: Comum 40%, General 45%, Furada 35% e ao acaso 12%, na meta. **Fora da meta:** De Bebê com 72% e a costura, que não dá vantagem (41 de 80 costurando, 43 de 80 sem). Lutas de chefe de até 228 s, nenhuma porta acima de 60%. Os 26% por onda ficaram. Validação, 582 testes e quatro partidas na tela sem erros. Triângulos no Alto sem folga (358 a 386 mil, limite 370 mil), como na versão anterior. Decidir: ajustar o momento em que as linhas arrebentam (resolve a De Bebê) e deixar os Remendados mais fortes ou mais baratos.

## Parte 3A da Grande Atualização (2026-12-26, `docs/GRANDE_ATUALIZACAO.md`, versão 5, seção 7)

**Pronta na nuvem, na branch `claude/charming-turing-qtkwt2`.** Fotos em `docs/screenshots/grande-parte-3a/`, vídeo em `docs/videos/grande-parte-3a.mp4`. Sem tag e sem PR. Nada foi cortado. **Parei antes da Parte 3B.**

### O que foi feito

- **7.0 Folga:** o cenário virou menos desenhos. O Tambor bate de verdade antes da onda. Com muitas armas, os números ficam menores e mais juntos. A De Bebê paga 5 de Força por tipo na Mesa, escrito na ficha.
- **7.2 Achados: 64.** São 12 lendários novos, no máximo um de cada por partida. Todo Achado raro ou melhor tem vantagem e custo, os dois na carta.
- **7.3 Fiado:** sem Retalhos suficientes, o preço vira "Fiado". O primeiro toque mostra quanto o Cofrinho vai cobrar; o segundo leva o item. A dívida aparece no alto da loja. Se não der para pagar, ele toma aquele item de volta e fica com o que você juntou.
- **7.3 Pechincha:** uma oferta por loja com 60% de desconto e um defeito escrito na carta antes da compra.
- **7.3 Baú:** cada elite derrotada rende um Achado no fim da onda, para ficar ou trocar por Retalhos.
- **7.4 Ordem:** Contagem, Baú, melhoria do Truque (ondas 4 e 8), Loja com a Mesa, Portas. Cada loja tem uma coisa boa para o seu caminho e uma tentação de outro.
- **7.5 Portas:** Calma, Enxame, Bagunçada e Elite, antes das ondas 4, 6, 7, 8, 9, 11, 12, 13 e 14. Cada porta mostra os 2 brinquedos mais comuns, as luas de perigo e o prêmio exato. A agulha marca a porta que ajuda a fechar uma receita. A mesma seed dá as mesmas portas.
- **7.6 Achados visíveis:** cabeça, olhos, pescoço, corpo e costas. Os 12 lendários novos têm peça própria, e 49 dos outros dividem 12 peças em cores diferentes. Aparecem na partida, no alto da loja e na tela final (replay e Card). O chapéu de jornal da General sai quando ela ganha outro chapéu.
- **7.7 Contagem:** números que sobem em até 3 segundos, com a estrela da onda. Um toque pula, e quem reduz efeitos vê o resultado direto.
- **7.8 Retalhos:** 1 parte dentro da luz, o dobro fora. Ficam onde caíram e são puxados a 2 m. O Cofrinho varre a sobra e entrega metade. Elites deixam um rolo, chefes uma chuva. O Achado novo Sapo Catador põe 3 aliados para buscar.

### Conferido na nuvem

- `tools/validate.sh`: OK, zero erros e zero avisos. `tools/test.sh`: 577 de 577 testes.
- **Uma partida inteira na tela com cada meia** (`tools/playthrough.sh`, seed 7001, robô invencível): as quatro chegaram ao fim da onda 15 com zero erros e zero avisos. Depois delas mudei só três coisas pequenas, cobertas pelos testes e pela gravação do vídeo, mas não por outra partida inteira: o crescimento do preço (24% → 26%), a conta de brinquedos libertados na Contagem e o aviso da Mesa, que agora é dito pelo Cofrinho.
- **Pior caso** (batalha final, 150 aliados, 6 armas no nível IV, 60 Retalhos no chão e 5 Achados na meia):

| Medida | Resultado | Limite |
|---|---|---|
| Desenhos por quadro, no máximo | 86 | 100 |
| Triângulos no Alto | 365.597 | 370.000 |
| Triângulos no Baixo | 180.962 | 200.000 |
| Multidão por tick, em média | 3,4 ms (3 medições ao mesmo tempo) | 6 ms |

A onda 14 fica em 71 desenhos e 316.034 triângulos. O FPS real precisa do seu computador e do seu celular.

### Medição rápida: 4 seeds por meia (6001 a 6004), só para achar algo quebrado

| Meia | Vitórias antes → agora | Compras por partida antes → agora |
|---|---|---|
| Comum | 2 → 0 de 4 | 35,8 → 34,8 |
| General | 0 → 0 de 4 | 7,5 → 10,8 |
| Furada | 0 → 0 de 4 | 3,2 → 6,8 |
| De Bebê | 2 → 2 de 4 | 18,0 → 16,0 |

"Antes" são as mesmas seeds no commit da 7.0. Nada quebrado: nenhuma partida travou nem mostrou erro. Quatro seeds não servem para julgar vitórias: com os preços um pouco mais baixos, a Comum venceu 3 das mesmas 4.

### Avisos

- **Preço:** com a regra nova dos Retalhos, quem chega longe junta bem mais. Para a renda valer o mesmo que antes, subi o crescimento do preço por onda de 22% para 26% (`price_growth_per_wave`). As primeiras lojas quase não mudam. A conta foi feita pelo número de compras da Comum. O ajuste fino é da Parte 3B.
- **Mesa de Costura:** o balão da primeira aula cobria duas ofertas da loja. Agora o Cofrinho diz a frase, e a aba continua brilhando.
- **General:** quando perde a turma inteira nas primeiras ondas, ela quase não causa dano e não se recupera. O Tambor sozinho faz menos de 3 de dano por segundo. Isso já era assim antes. Sugiro tratar na Parte 3B.
- **Furada:** o robô quase não passa da onda 7, como antes. É assunto da Parte 3B, junto com a conferência de que o bônus por libertado vale tanto quanto o dobro de Retalhos.
- **Três Achados ficam sem peça na meia**, porque não combinam com nenhuma: Tesoura Encantada, Despertador e Giz Derretido. O efeito deles continua igual.
- O tempo de 45 segundos entre as ondas precisa do seu relógio: o robô não lê as cartas como uma pessoa.

### Checklist manual (para o Diogo testar)

- [ ] Derrote um inimigo dentro da luz e outro fora: o de fora deixa mais Retalhos.
- [ ] Deixe Retalhos no chão no fim da onda: a Contagem mostra o que o Cofrinho varreu e entregou.
- [ ] Toque na tela durante a Contagem: ela pula para o resultado.
- [ ] Derrote uma elite: o Baú abre depois da Contagem. Fique com um Achado e, em outra onda, troque por Retalhos.
- [ ] Na loja, compre algo sem ter Retalhos: o primeiro toque avisa o preço do Fiado, o segundo leva. O papel com a dívida aparece no alto.
- [ ] Termine a onda seguinte sem Retalhos para pagar: o Cofrinho leva o item de volta.
- [ ] Leia a Pechincha antes de comprar: o defeito está escrito na carta.
- [ ] Escolha uma porta e confira se o prêmio prometido chega no fim da onda.
- [ ] Junte Achados: eles aparecem na meia durante a onda, no alto da loja e no Card. A boca e os olhos continuam à vista.
- [ ] Marque quanto tempo você leva entre o fim de uma onda e o começo da outra (meta: menos de 45 segundos).
- [ ] Repita uma partida com o Código de Desafio: as portas são as mesmas.
- [ ] Jogue no celular pelo navegador: tudo dá para tocar e ler.

### Resumo para o coordenador

A Parte 3A inteira está pronta, sem cortes, na branch `claude/charming-turing-qtkwt2`. Validação e testes limpos, quatro partidas completas na tela sem erros, pior caso com 86 desenhos e 365.597 triângulos. Mudei um número de equilíbrio, a pedido do documento: o preço cresce 26% por onda (era 22%). Para a 3B: a General não se recupera quando perde a turma cedo, e a Furada continua fraca. Pendente: teste do Diogo, FPS no computador e no celular, e a Parte 3B (equilíbrio e prova final).

## Etapa Trilha (2026-12-25, pedido do coordenador)

**Pronta na nuvem, na branch `claude/zealous-noether-i1vp21`, por cima do Arsenal.** Sem tag e sem PR. Só instalei e conferi: não compus nem mudei nenhuma música.

### O que foi feito

- **Trilha nova:** `tools/generate_music.py` é o código do Anexo 1, sem alterar. As 12 faixas foram geradas com um tema só, a 140 BPM. A partida continua com as 4 camadas que entram com a Força da Turma.
- **A loja tem música própria** (`shop.ogg`). Ela entra no mesmo ponto do tema em que a partida estava, e a partida volta do ponto em que a loja parou. O Anexo 2 entrou sem conflito.
- **Crédito obrigatório:** fica no fim da tela de **Opções**, em português e em inglês, com o endereço da licença. Também está no `CREDITS.md`. **Ele não pode ser retirado enquanto estas músicas estiverem no jogo.** Foto: `docs/screenshots/etapa-trilha-opcoes-credito.png`.

### Conferido na nuvem

- **Durações, todas como pedido:** `run_*` e `shop` 82,286 s; `menu` e `cuca` 54,857 s; `boss` 41,143 s; `midnight` 17,143 s; `boss_entrance` 4,6 s; `victory` 13 s; `defeat` 8,5 s.
- `tools/validate.sh`: OK, zero erros e zero avisos. `tools/test.sh`: 546 de 546 testes, com 4 novos: a faixa da loja existe e tem a duração da partida, a música continua do mesmo ponto ao abrir e fechar a loja, `main` troca a música, e o crédito aparece nas duas línguas.
- **Exportação Web:** OK. Num projeto de teste separado, aberto no navegador da nuvem, a segunda faixa entrou com 0,17 s de atraso na primeira vez e sem atraso na volta.
- Não rodei testes de equilíbrio, como pedido.

### Avisos

- **Na nuvem não dá para ouvir.** A mistura e o volume entre as faixas precisam do seu ouvido.
- As músicas agora usam notas gravadas de outra pessoa (Frank Wen, CC BY 3.0). A licença permite vender o jogo, desde que o crédito apareça.

### Checklist manual (para o Diogo testar)

- [ ] Jogue uma onda e espere a loja abrir: a música muda sem quebrar o ritmo.
- [ ] Feche a loja: a música da partida volta no mesmo ponto do tema.
- [ ] Repita os dois no navegador do celular.
- [ ] Junte uma turma grande: a música vai ganhando instrumentos.
- [ ] Ouça o menu, um chefe, a Marionetista, uma Badalada, a vitória e a derrota: nenhum volume salta.
- [ ] Abra as Opções em português e em inglês: o crédito dos instrumentos aparece embaixo.

## Etapa Arsenal (2026-12-25, `docs/ARSENAL.md`)

**Pronta na nuvem, na branch `claude/zealous-noether-i1vp21`.** Fotos em `docs/screenshots/arsenal/`, vídeo de 42 s com som em `docs/videos/arsenal.mp4`. Sem tag e sem PR, como pedido. **Parei antes da Parte 3.**

### O que foi feito

- **As armas existem no mundo:** cada uma tem modelo próprio, flutua em volta da meia, mira, se prepara, ataca e volta. Se foi arremessada, o lugar dela fica vazio até voltar.
- **O tiro é um objeto que voa** (agulha, botão, alfinete, bolha, bolinha de gude, ioiô) e **o dano acontece quando ele chega**. Cada golpe deixa a sua marca no chão por até 1 segundo.
- **4 armas novas:** Fita Métrica, Bolinhas de Gude, Caixinha de Música e Pistola de Água, cada uma com ícone e som próprios. Agora são 16, 4 por família.
- **Nível visível:** no II a arma cresce, no III ganha um remendo dourado, no IV brilha e ganha o efeito único. As peças que a Furada costura aparecem na própria arma.
- **Efeito do nível IV na carta desde o nível I**, apagado. **Cada família cresce com um atributo** e a carta mostra o valor de agora.
- **Números de dano:** branco no normal; amarelo, maior e com "!" no crítico; vermelho no que a meia leva. Dano contínuo soma num número só. A turma não mostra números. No máximo 40 na tela.
- **Dano por arma:** barras com ícone, total e porcentagem na pausa e na tela final, mais "Turma" e "Outros" (Truque, Badalada e Achados). A soma dá 100%.
- **Som:** com muitas armas, só os 3 primeiros sons de cada instante tocam, cada um mais baixo que o anterior.
- **Os dois detalhes de tela:** a etiqueta "Combina: vira nível II" aparece inteira. "Um por Todos" agora diz "de dano seu e da turma a cada 10 aliados", porque o bônus também vale para as suas armas. Reescrevi as outras abreviações ("dano em presos", "ímã de Retalhos" e, em inglês, "dmg").

### Teste da foto, arma por arma (844×390, sem painel)

| Arma | Dá para ver que está equipada? | Dá para ver que atacou? |
|---|---|---|
| Agulha e Linha | Sim | Sim: linha vermelha esticada |
| Tesoura de Picotar | Sim, a mais clara de todas | Sim: salta no inimigo; corte em zigue-zague |
| Alfineteiro | Sim | Sim: cabeças coloridas espetadas e estouro (aumentei os alfinetes, que sumiam na foto) |
| Fita Métrica (nova) | Sim | Sim: tira amarela reta |
| Estilingue de Botões | Sim | Sim: botões coloridos e aros amarelos |
| Ioiô | Sim | Sim: sai do lugar com a corda |
| Cabide Bumerangue | Sim | Sim: gira longe da meia |
| Bolinhas de Gude (nova) | Sim | Sim: bolinhas coloridas rolando |
| Chocalho | Sim | Sim: anel no chão e notas amarelas |
| Tambor de Lata | Sim | **Mais ou menos:** as baquetas são pequenas; quem mostra o golpe é o chão que pulsa |
| Corneta de Festa | Sim | Sim: desenrola e abre um leque |
| Caixinha de Música (nova) | Sim | Sim: fica no chão com a bailarina |
| Régua de Madeira | Sim | Sim: gira em volta da meia |
| Vela de Aniversário | Sim | Sim, andando: o rastro de fogo. Parada, ela não ataca (é a regra dela, desde antes) |
| Pote de Geleca | Sim | Sim: bolha verde e poça |
| Pistola de Água (nova) | Sim | Sim: jato azul |

- **Com 1 e com 4 armas, passa. Com 6, passa com ressalva:** dá para dizer quais são as seis, mas com 100 ou mais bonecos em volta os números e as marcas cobrem parte do golpe. Aumentei a distância em que números vizinhos viram um só; o próximo passo seria mostrar menos números.
- Na Qualidade Baixa há menos marcas, mas armas e tiros continuam visíveis.

### Dano por segundo: antes e agora

Medido na nuvem, com as mesmas posições de inimigos, a meia andando em círculo, 40 inimigos em volta (número médio de dano por segundo somado em todos).

| Arma | Nível I, antes → agora | Nível IV, antes → agora |
|---|---|---|
| Agulha e Linha | 66 → 66 | 495 → 500 |
| Tesoura de Picotar | 190 → 205 | 804 → 895 |
| Alfineteiro | 27 → 27 | 213 → 198 |
| Estilingue de Botões | 20 → 20 | 226 → 289 |
| Ioiô | 35 → 35 | 192 → 173 |
| Cabide Bumerangue | 170 → 204 | 568 → 704 |
| Chocalho | 63 → 63 | 504 → 506 |
| Tambor de Lata | 43 → 43 | 403 → 368 |
| Corneta de Festa | 117 → 134 | 634 → 662 |
| Régua de Madeira | 182 → 184 | 773 → 834 |
| Vela de Aniversário | 895 → 895 | 6104 → 6104 |
| Pote de Geleca | 153 → 155 | 1515 → 1348 |

- Diferenças que ficaram: Estilingue IV e Cabide acima do antigo (cerca de 25%), Geleca IV e Ioiô IV um pouco abaixo (cerca de 10%). Não fiz ajuste fino, como pedido.
- **A medida achou dois erros meus, já corrigidos:** o Pote de Geleca errava quem se movia, e o Cabide passava ao lado do alvo.
- **4 seeds por meia (4001 a 4004), só para procurar arma quebrada:** antes 7 vitórias em 16, agora 6 em 16. Comum 3 → 2, General 1 → 2, De Bebê 2 → 2, **Furada 1 → 0**. A Furada caiu nas ondas 5, 5, 5 e 6; antes caía nas ondas 4, 5 e 6 e vencia uma. Com 4 partidas não dá para dizer se ela ficou mais fraca ou se foi azar. A Agulha dela não está quebrada: o dano medido é igual ou maior que o de antes. O ajuste fica para a Parte 3.

### Conferido na nuvem

- `tools/validate.sh`: OK, zero erros e zero avisos. `tools/test.sh`: 542 de 542 testes, com testes novos das 16 armas, dos efeitos do nível IV, dos números e da soma do dano (`tests/test_weapons_arsenal.gd`).
- **Triângulos no pior momento (luta final, 6 armas no nível IV):** com os 150 da General, pico de 357 mil na Alta (limite 370 mil) e 180 mil na Baixa (limite 200 mil). Draw calls: pico de 99 (limite 100), **sem folga**. Multidão: 3,2 a 3,6 ms.
- Nenhuma arma passa de 250 triângulos e nenhum tiro passa de 40.
- **Uma partida inteira na tela por meia** (`tools/playthrough.sh`, robô invencível, seed 7003): Comum, General e Furada chegaram ao fim sem erro nem aviso. A De Bebê também, na seed 4001. Na 7003 ela ficou mais de 27 minutos de jogo na luta final e eu interrompi: o robô é invencível, fugia demais e tinha armas fracas, e o chefe perdia vida bem devagar.
- **Aviso de um teste meu:** com as quatro partidas abrindo no mesmo segundo, uma leu pela metade um arquivo que a outra ainda gravava (cache de desenho). O roteiro agora abre uma de cada vez. No jogo normal isso não acontece, porque só há uma janela aberta.

### Avisos

- **FPS no celular e no PC não foi medido:** só vale nos aparelhos do Diogo.
- **Os sons foram feitos por código e conferidos por medição.** Na nuvem não dá para ouvir: confira se cada arma se reconhece de olhos fechados.
- **O replay do melhor momento ainda não mostra as armas**, só a meia e os bonecos.
- **O número vermelho aparece mesmo com os números desligados** nas opções, como o documento pede ("sempre aparece").

### Checklist manual (para o Diogo testar)

- [ ] Comece com cada arma inicial: ela flutua ao lado da meia, sai dali para atacar e volta.
- [ ] Encha as mãos com 4 armas diferentes e tire uma foto da tela: você consegue dizer quais são e qual acabou de atacar?
- [ ] Compre cada arma nova: Fita Métrica, Bolinhas de Gude, Caixinha de Música e Pistola de Água.
- [ ] Combine uma arma até o nível IV e veja o efeito que a carta mostrava apagado.
- [ ] Feche os olhos e ouça: dá para saber qual arma atacou?
- [ ] Faça um crítico (número amarelo com "!") e leve um golpe (número vermelho).
- [ ] Pause no meio da luta: as barras de dano por arma aparecem à esquerda, inteiras, no celular também.
- [ ] Termine uma partida e confira as mesmas barras na tela final.
- [ ] Na loja, no celular, veja a etiqueta "Combina: vira nível II" inteira.
- [ ] Com a Furada, costure uma peça numa arma e veja a peça na arma, no jogo.
- [ ] Olhe o FPS no celular com 6 armas na onda 14.

## Loja nova e "Escolha a meia" (2026-12-25, pedido do Diogo)

**Pronto na nuvem, na branch `claude/laughing-hypatia-74qnlq`.** Só a disposição mudou: nenhum preço, dano ou regra. Sem teste de equilíbrio, como pedido. Fotos em `docs/screenshots/loja-e-meias/` (844×390 e 1920×1080, português e inglês).

### O que mudou

- **Loja:** 5 ofertas na largura toda, com o efeito na carta (número verde para ganho, vermelho para perda). O preço é o botão de comprar; tocar no resto da carta só seleciona; o cadeado no canto guarda. A etiqueta de cima só aparece quando importa ("Combina: vira nível II", "Mãos cheias", "Só para a Furada", "Guardada").
- **Minhas armas:** área própria, com lugar para 6 e o dano por segundo de cada uma. Verde = a oferta combina com a minha. Amarelo = duas das minhas combinam, com um aviso. Tocar numa arma mostra **Combinar** e **Vender**.
- **Prévia:** com uma oferta selecionada, os números viram "40 → 42". Se ela muda um atributo que não está entre os 4 principais, ele entra no lugar de um deles.
- **Ver tudo:** os 14 atributos, todos os Achados (é aqui que se vende um), os bônus de família e o que cada cor de estilo quer dizer. O texto completo de uma oferta abre com toque longo, botão direito ou "Ver tudo".
- **Mesa de Costura:** a disposição é a mesma. Só abas, margens, tamanhos e botões ficaram iguais aos da loja. A aba mostra quantas receitas estão prontas.
- **Escolha a meia:** a escolhida fica grande e viva; as outras são retratos numa corda; as futuras viraram uma caixa "+3 Em breve". Os 4 números piscam em verde ou vermelho quando você troca de meia. Arma inicial, Truque e Badalada são botões que abrem as opções, com as trancadas e como liberar. "Ver mais" saiu: tocar na meia grande mostra luz, cura, limite por golpe e melhor Noite.
- **Cartas de nível e do Truque:** número grande e colorido primeiro, poucas palavras depois.
- **Manchas rosa do chão** (entrega anterior): menores e mais transparentes, só no desenho.

### Conferido na nuvem

- `tools/validate.sh`: OK, zero erros e zero avisos. `tools/test.sh`: 519 de 519 testes.
- Uma partida inteira de cada meia na tela (`tools/playthrough.sh`, robô invencível): as quatro chegaram ao fim da onda 15 sem erro nem aviso. **A primeira partida da General (semente 7001) não terminou:** sem turma, ela não conseguia derrubar a Marionetista, e o teste foi parado depois de uns 40 minutos de jogo, também sem erros. É o problema já anotado na Parte 1. A segunda (semente 7003) terminou.
- Testes novos em `tests/test_new_shop.gd`. O teste das cartas agora monta também as ofertas da loja nova e a tela das quatro meias, nas duas línguas, e falha se um texto sair da borda, passar de 2 linhas na oferta ou ficar menor que 12 px.

### Avisos

- **Oferta selecionada tem borda laranja**, não amarela como na imagem: o pedido diz que verde e amarelo valem só para combinar armas.
- **Dano por segundo é uma estimativa.** Conta dano num inimigo, os tiros de cada salva, ritmo, crítico e repetição. Não conta Fúria, aliados vivos nem bônus que duram só a onda.
- **Itens com 3 efeitos ou mais** mostram o primeiro ganho e a perda, com "…" no fim. O resto está no texto completo.
- **Noite** abre uma lista com as 5, em vez de trocar uma a uma.
- O toque de verdade no celular não foi testado: só os testes automáticos e as fotos.

### Checklist manual (para o Diogo testar)

- [ ] No celular, abra "Escolha a meia" e toque nas quatro meias: os 4 números piscam em verde ou vermelho e nada sai da borda.
- [ ] Toque na meia grande: abre a ficha dela. Toque em Arma inicial, Truque, Badalada e Noite: cada um abre as opções.
- [ ] Na loja, toque no meio de uma oferta: ela fica com borda laranja, os números mostram "antes → depois" e nada é comprado.
- [ ] Toque no preço: aí sim compra. Toque no cadeado, depois em "Trocar ofertas": a oferta guardada continua lá.
- [ ] Segure o dedo numa oferta (ou use o botão direito): abre o texto completo.
- [ ] Com duas armas iguais do mesmo nível, elas ficam com borda amarela. Toque numa e depois em **Combinar**.
- [ ] Repita uma compra só com o teclado ou o controle.
- [ ] Suba de nível: o número grande de cada carta se lê de longe.

## Parte 2 da Grande Atualização: Mesa de Costura (2026-12-25)

**Pronta na nuvem, na branch `claude/laughing-hypatia-74qnlq`.** Partiu do commit `5588a9d`. Só a Parte 2 foi feita.

### O que ficou pronto

- **Linha Dourada:** cada elite e cada chefe deixa 1. A primeira chega na onda 3.
- **Mesa de Costura:** é uma aba da loja, que brilha quando há algo a costurar. Mostra só os pares que têm receita. O custo é 1 Linha e 6 de Força de cada tipo (4 na Comum), e o troco volta para a turma.
- **7 Remendados**, cada um com modelo, voz, poder e 3 níveis em que o poder muda. O limite é de 4 diferentes (6 na General). Quando um cai, volta como 2 brinquedos pequenos de cada tipo e guarda o nível.
- **Primeira costura guiada em 3 passos.** O balão nunca tapa a soma. A cena da costura pode ser pulada a partir da segunda vez.
- **A Furada costura peças nas armas:** 6 peças diferentes, uma por arma, visíveis no desenho e no golpe.
- **Grandões:** pulo, som e remendo no corpo. O aviso diz "3 Sapos viraram 1 Sapo Grandão, com a força de 3". Três Grandões viram um Chefão, com a força de 9.
- **Álbum:** página nova com as 7 receitas em silhueta. Completar a página abre o visual "Turma de Retalhos".
- **Tecido** na Mesa, nos ícones dos Remendados vivos (no canto, com a vida de cada um) e no Álbum. As linhas das fichas que esperavam esta parte estão ligadas.

### Consertos em 844×390

- **Cartas:** a "Herança da Vovó" repetia a frase inteira na linha do total. Agora o total cabe em uma linha e a letra se ajusta ao espaço. Um teste monta **todas** as cartas, melhorias, ofertas e fichas em português e inglês e falha se algo sair da borda.
- **Loja:** só os 4 atributos principais ficam à vista. O botão "Ver os 14 atributos" abre os 14 por cima.
- **Ficha da meia:** letra maior, usando o espaço que sobrava.

### Alguém que nunca jogou entenderia a Mesa em 10 segundos? Por quê?

**Acho que sim, para fazer a primeira costura. As regras mais finas levam mais tempo.** Isto é uma avaliação minha, pelas telas e pelo vídeo: nenhuma pessoa testou.

- **A favor:** a tela é uma conta, "brinquedo + brinquedo = ?", e se entende sem ler. Só os brinquedos que servem brilham. São 3 toques, com uma frase curta em cada um, e no vídeo o robô chega à costura em cerca de 7 segundos. A silhueta dá vontade de descobrir.
- **Contra:** "19/6 de Força" não se explica sozinho. Quem nunca viu um Grandão pode achar que são 19 sapos. O limite de 4 e a subida de nível só ficam claros na segunda costura.
- **Como tirar a dúvida:** peça a alguém que nunca viu o jogo para abrir a Mesa e conte o tempo, sem ajudar.

### Equilíbrio aproximado (Noite 1, robô humano, boas escolhas, 12 seeds por meia: 1001 a 1012)

| Meia | Vitórias | Antes, na Parte 1 (outras seeds) | Onda média | Parte dos Remendados no dano da turma* |
|---|---|---|---|---|
| Comum | 7/12 (58%) | 6/12 | 14,2 | **23%** |
| General | 5/12 (42%) | 3/12 | 10,0 | **21%** |
| Furada | **4/12 (33%)** | **0/12** | 8,3 | não tem turma |
| De Bebê | 8/12 (67%) | 9/12 | 13,1 | **6%, fora da meta** |
| **Total** | **24/48 (50%)** | 18/48 (37,5%) | | meta: 20% a 35% |

*Só as partidas que chegaram à onda 10. Contando todas: Comum 22,5%, General 14,1%, De Bebê 4,7%.

- **A Furada venceu pela primeira vez**, 4 em 12. Nas 4 vitórias ela costurou 7 ou 8 peças.
- **A De Bebê quase nunca costura:** só em 2 das 12 partidas. Quando costura, os Remendados ficam em 21% e 35%. A turma dela raramente junta 6 de Força de dois tipos. **Não mudei a regra. Proposta para a Parte 3:** 4 de Força de cada tipo também para ela, como a Comum. É um número só, no arquivo dela.
- **A General ainda perde cedo:** 6 das 7 derrotas foram nas ondas 4 a 6, antes de a Mesa pesar.
- Houve 3 rodadas curtas de ajuste (4 a 6 seeds) e depois esta medição, feita uma vez só. Com 12 seeds, a margem de erro é grande. O equilíbrio final é da Parte 3.

### Conferências

| O quê | Resultado |
|---|---|
| Validação | zero erros, zero avisos |
| Testes | 509 passaram, 0 falharam |
| Multidão (limite: 6 ms) | 3,0 a 3,6 ms por passo em média, em 8 cenários; picos isolados de até 12,8 ms |
| Triângulos na Alta (limite: 370 mil) | pico de **360 mil** na luta final com 150 aliados e 6 Remendados; **369 mil** com uma Tesourada forçada a cada 2 s |
| Triângulos na Baixa (limite: 200 mil) | pico de 179 mil no mesmo caso |
| Uma partida inteira na tela com cada meia | as quatro chegaram ao fim da onda 15 com zero erros e avisos (General com as seeds 7, 8 e 9; veja o aviso abaixo) |
| Zip da Web | gerado e conferido, 46 MB antes de compactar |

### Avisos

- **Desenhos por quadro:** com os 6 Remendados da General na luta final, a média é de 98 a 102 (o orçamento é 100). Os limites pedidos no documento, de triângulos e de tempo da multidão, estão respeitados.
- **O pior caso passou do limite no meio do trabalho** (375 mil triângulos). Simplifiquei as joias e a coroa dos Grandões, que são minúsculas, e o contorno e as sombras dos Remendados. Nas imagens que comparei, a diferença quase não aparece.
- **Partida da General na seed 7001:** o robô desta conferência é invencível. Ele perdeu a turma toda na onda 15 e ficou mais de uma hora sem vencer a Marionetista, então parei essa partida. Não houve travamento nem erro, e um jogador normal teria perdido antes. Mostra que a General sem turma quase não tem dano; olhar isso na Parte 3.
- **Tempo da multidão:** foi medido antes de simplificar a coroa. Só o desenho mudou depois.
- **FPS real:** a nuvem não tem placa de vídeo. Falta medir no computador e no celular do Diogo.
- **Textos da Furada:** encurtei algumas linhas da ficha para a letra poder crescer. Nenhum número mudou.

### Checklist manual da Parte 2 (para o Diogo testar)

- [ ] Vença a onda 3. A aba **Mesa de Costura** brilha na loja e aparece o balão "1/3".
- [ ] Siga os 3 passos. O Sapo-Bomba acorda com o nome em letras grandes.
- [ ] Volte ao jogo: o Sapo-Bomba está na turma, e o ícone dele aparece no canto, com a vida.
- [ ] Costure de novo a mesma receita. Ele vai para o nível 2, e a cena pode ser pulada.
- [ ] Deixe um Remendado cair. Ele se descostura em brinquedos pequenos, e um aviso explica.
- [ ] Jogue com a Furada. Na Mesa, escolha uma arma e uma peça: a peça aparece na arma.
- [ ] Junte 3 brinquedos iguais. O Grandão pula, faz um som e tem um remendo no corpo.
- [ ] No menu, abra o **Álbum** e a página dos Remendados. As receitas não feitas estão em silhueta.
- [ ] No celular, leia a "Herança da Vovó", a loja e a ficha de cada meia. Nada sai da borda e a letra é confortável.
- [ ] Na loja, toque em "Ver os 14 atributos". Eles abrem por cima.
- [ ] Se tiver controle: RB abre a Mesa, A costura, LB volta para a loja.
- [ ] Mostre a Mesa a alguém que nunca jogou e conte os segundos até a primeira costura.

### Entrega

- **Versão Web:** `folkhorde-web-grande-parte-2.zip` (enviado na conversa; os zips não vão para o GitHub).
- **Vídeo:** `docs/videos/grande-parte-2.mp4`, com a primeira costura guiada e os 7 em ação.
- **Imagens:** `docs/screenshots/grande-parte-2/`.


## Parte 1 e Painel de Tecido juntos (2026-12-25, a pedido do Diogo)

**Pronto.** O painel tinha partido de uma branch antiga. Agora a `claude/busy-lovelace-h7l2ww` contém a Parte 1 inteira (commit `1436dd8`) com o acabamento de pano. Nenhum número do jogo mudou e não houve teste de equilíbrio.

### O que mudou

- **Regra dos conflitos:** funcionamento, números e nomes são da Parte 1; a aparência é do painel. O que a Parte 1 apagou continua apagado.
- **16 desenhos no estilo de pano**, um para cada Truque e cada Badalada. O Chulé é a peça pronta; o apito (Atacar!), a cambalhota e a agulha com linha (Linha Solta) vieram dos desenhos anteriores.
- **Relógio:** cada marca acesa é uma marca real da Badalada. O teste novo achou um erro de arredondamento que apagava uma marca em 4 das 13 posições; foi corrigido.
- **"Livres" da Furada:** mostra o bônus real das armas, com a metade guardada da onda anterior. O bônus da General ("Turma") e o da De Bebê ("Desvios") ficam ao lado do remendo.
- **Escolha a meia:** vantagens, desvantagens, arma, Truque e Badalada à vista. "Ver mais" mostra vida, velocidade, luz, cura, mãos, turma e os dois Truques.
- **Loja:** os 14 atributos em plaquinhas de pano.
- **Pausa, opções, álbum, cartas e melhoria do Truque** com feltro, costura e botões de roupa. Os volumes são fitas métricas com um botão que desliza. O álbum passou a 3 colunas, com letra maior.

### Conferido na nuvem

- `tools/validate.sh`: zero erros e zero avisos. `tools/test.sh`: **476 testes, todos passaram** (os das duas partes e 2 novos).
- **Mesma partida, tique a tique:** o robô jogou 6 ondas com cada meia na Parte 1 e nesta versão, com as mesmas sementes. Os resumos saíram idênticos nas quatro.
- **Uma partida inteira na tela com cada meia** (`tools/playthrough.sh`): as quatro terminaram sem erro e sem aviso. Comum, Furada e De Bebê com a semente 7001. A General precisou da 7002: na 7001, o robô invencível ficou com 1 de vida e sem aliados contra a chefe, sem conseguir vencer, e encerrei a partida depois de 1.890 s. Um jogador já teria perdido; não é um travamento, mas mostra que a General sem turma quase não causa dano (para a Parte 3).
- Batalha final na nuvem, sem placa de vídeo: 95 chamadas de desenho no pico (limite 100) e 338 mil triângulos (limite 500 mil). O FPS no PC e no celular não foi medido.
- A versão Web abriu no navegador até o título. Arquivo: `folkhorde-web-parte1-tecido.zip` (22 MB), entregue na conversa.
- Fotos em 844×390 e 1920×1080: `docs/screenshots/painel-tecido-parte-1/`.

### Avisos

1. Na loja do celular, a letra dos atributos e das descrições ainda é pequena. Aumentar pede reorganizar a tela, o que não estava no pedido.
2. O menu do título continua com o acabamento antigo: também não estava no pedido.

### Checklist manual (para o Diogo testar)

- [ ] Em "Escolha a meia", tocar em cada Truque e Badalada troca a explicação embaixo.
- [ ] "Ver mais" abre e fecha nas 4 meias, sem texto cortado.
- [ ] Durante a corrida, o relógio acende marca por marca e brilha quando as 12 estão acesas.
- [ ] Com a Furada, "Livres" sobe a cada brinquedo libertado e começa a onda seguinte com metade.
- [ ] Nas ondas 4 e 8, a tela de melhoria do Truque aparece em feltro.
- [ ] Na loja, "Ver todos" mostra os 14 atributos, e tocar em um deles explica o que faz.
- [ ] Pausa, opções e álbum estão fáceis de ler no celular, e os volumes deslizam com o dedo.

## Painel de Tecido (2026-12-25, pedido curto entre a Parte 1 e a Parte 2 da Grande Atualização)

**Pronto. Só mudou a aparência: nenhum número do jogo mudou e não houve teste de equilíbrio.** Sem tag e sem pull request, como pedido.

### O que mudou

- **Painel da corrida** montado com as peças prontas: fita métrica do nível no topo, vida de tricô com fio solto (abaixo de 35% o coração rasga e pulsa), remendo da turma com o brinquedo mais comum e "5/68", etiqueta da onda (vermelha e com pulinho nos últimos 5 segundos), Retalhos, pausa, Truque com anel e segundos, relógio de 12 marcas do Grande Show e direcional novo no mesmo lugar.
- **Sem palavras na corrida:** a frase "Força da turma" saiu. Os nomes aparecem por 3 segundos na primeira partida e sempre na pausa. O nome da formação aparece por 3 segundos quando ela muda.
- **Meia Furada:** tesoura e "Livres +45%" no lugar da turma.
- **Chefe:** barra de tricô roxa embaixo da etiqueta, que mostra só a onda. Se o chefe passar por trás, a barra vai para baixo da tela e volta.
- **Computador:** o direcional some e os botões mostram a tecla (ou o botão do controle).
- **Retalhos no chão:** as lascas laranja **eram os próprios Retalhos**. Agora são quadradinhos de pano com costura e contorno escuro. Pulam ao cair, quicam uma vez, balançam, voam até a meia e soltam um brilho que sobe até o remendo. Em sequência, o som fica mais agudo. O valor, o lugar e o ímã são os mesmos.
- **Loja e cartas:** feltro, costura, botões de roupa e o remendo dos Retalhos. O preço virou desenho e número. A cor da raridade é a barra da carta.
- **Escolha a meia:** só a vantagem e a desvantagem, em letra cerca de 40% maior. O botão **Ver mais** abre vida, velocidade, luz, armas, turma, cura, Truque e as regras da meia. A ficha da Furada cabe inteira, com as cinco linhas dos brinquedos livres, em português e em inglês (há um teste automático para isso).

### Avisos para o coordenador (de antes da junção; os itens 1, 2, 4 e 5 foram resolvidos acima)

1. O pedido fala em 8 Truques, mas **o jogo só tem 4**: Chulé (veio pronto), Assobio, Remendo e Cambalhota (desenhados agora). Os outros 4 não foram desenhados, porque ainda não existem.
2. A "Badalada" do pedido se chama **Grande Show** no jogo. O nome ficou, só o desenho mudou.
3. **O laço e o rolo de pano estão prontos, mas ainda não aparecem**, porque hoje todo Retalho vale 1. Laço a partir de 3 e rolo a partir de 10, em `data/luz_pickup_config.tres`. A foto dos Retalhos mostra os três de propósito.
4. O botão da formação não veio nas peças. Usei a base do Truque com o desenho que já existia.
5. O menu de pausa, as opções e o álbum continuam com o acabamento antigo: não estavam no pedido.

### Conferido na nuvem

- `tools/validate.sh`: zero erros e zero avisos. `tools/test.sh`: 451 testes, todos passaram (11 novos, só do painel).
- Medição rápida de 10 s na nuvem (sem placa de vídeo, então o FPS não vale): 53 chamadas de desenho (limite 100) e 286 mil triângulos (limite 500 mil). **O FPS no celular do Diogo ainda não foi medido.**
- Fotos em 844×390 e 1920×1080: `docs/screenshots/painel-tecido/` (as 4 meias com 100% e 20% de vida, chefe, loja, cartas, Retalhos no chão, "Escolha a meia" e "Ver mais").
- Web: `folkhorde-web-painel-tecido.zip` (21 MB), entregue na conversa. O arquivo não vai para o GitHub.

### Checklist manual (para o Diogo testar)

- [ ] No celular, na primeira partida, os nomes das peças aparecem por 3 segundos e somem.
- [ ] Dá para ler vida, turma, onda e Retalhos sem esforço, e nada fica atrás da câmera do aparelho.
- [ ] Com pouca vida, o coração rasga e pulsa.
- [ ] Um brinquedo derrotado fora da luz solta um pano que pula, quica e balança. Chegando perto, ele voa até você.
- [ ] Pegando vários em sequência, o som fica cada vez mais agudo.
- [ ] Um ataque marcado no chão continua visível por cima dos Retalhos.
- [ ] Na onda 5, a barra roxa do chefe fica embaixo da etiqueta e nunca cobre o chefe.
- [ ] Em "Escolha a meia", a vantagem e a desvantagem são fáceis de ler, e "Ver mais" abre e fecha com o toque.
- [ ] Na Furada, "Ver mais" mostra tudo sem cortar nada.
- [ ] No computador, os botões mostram Espaço, Shift, Q / E e Esc.

## O que foi feito nesta etapa (Grande Atualização, Parte 1)

Pedido: `docs/GRANDE_ATUALIZACAO.md`, seções 2 a 5, a partir do commit `48625f5`. Mesma Godot **4.8.stable.official.6b1d9928d**.

### O que ficou pronto

- **8 Truques, 2 por meia** (Espaço, A ou o botão na tela). A escolha é feita antes da partida, e a recarga vai de 6 a 8 s. Nas ondas 4 e 8, uma tela oferece 1 de 2 melhorias que mudam o funcionamento (32 no total). O segundo Truque abre ao chegar à onda 10 com a meia.
- **8 Badaladas** (Shift, X ou o botão do relógio). O relógio de 12 marcas enche com brinquedos libertados, desvios no último instante, Truques que acertam 5 ou mais e elites derrotadas. Ele não zera entre ondas. Quatro vêm liberadas, e vencer com cada meia libera mais uma. O sino toca, a luz do quarto e a música mudam, e olhos aparecem debaixo da cama.
- **Fichas das meias** no varal: verde para vantagem, vermelho para desvantagem, com os números lidos dos arquivos do jogo. As três linhas que dependem da Parte 2 estão prontas nos dados e fora da tela. O mesmo cuidado vale para armas, Achados, Bordados, Truques e Badaladas.
- **Bônus que cresce** em cima da barra de vida: "Livres", "Desvios" ou "Turma", com o valor do momento.
- **14 atributos**, com os 4 mais úteis da meia na frente e o resto num toque. Tocar explica com o valor atual.
- **Saíram do jogo:** as Oferendas (que sacrificavam aliados) e as habilidades antigas. Os arquivos antigos foram apagados com a autorização do Diogo (2026-12-25).

### Medição (Noite 1, robô humano, boas escolhas, 12 seeds por meia: 7101 a 7112)

| Meia | Com os poderes | Sem Truque e sem Badalada | Diferença | Dano do Truque + Badalada | Brinquedos libertados por eles |
|---|---|---|---|---|---|
| Comum | 6/12 (50%) | 2/12 (17%) | +33 pontos | 7% | 11% |
| General | 3/12 (25%) | 3/12 (25%) | 0 | 29% | 15% |
| Furada | **0/12** | **0/12** | 0 | 19% | 0% |
| De Bebê | 9/12 (75%) | 6/12 (50%) | +25 pontos | 12% | 0% |
| **Média** | **18/48 (37,5%)** | 11/48 (23%) | **+15 pontos** | | |

- **A média passou de 30%.** Pela regra do Diogo, a dificuldade não mudou e não houve segunda medição.
- **A Furada perdeu as 24 partidas**, quase sempre na onda 4. A ficha nova tirou o bônus escondido de +130% de dano dela, e os 60% a mais no dano base não cobriram a falta. **É o maior problema para a Parte 3.**
- **A General não ganhou nada com os poderes.** Com eles, 6 das 12 partidas acabaram até a onda 8 (sem eles, só 1). A causa provável é o "Atacar!": a turma dispara para longe e deixa a meia sem proteção. Falta confirmar.
- **A prova de utilidade passou só em parte.** O documento pede de 20% a 30% do dano ou das conversões e 20 pontos de vitória. A Comum e a De Bebê passam nos pontos; a General passa no dano; a média ficou em 15 pontos.
- Antes da medição, fiz sondagens com o robô invencível só para acertar o tamanho dos poderes e a mira do robô. Elas não medem vitórias e não contam como medição.
- Com 12 seeds por meia, a margem de erro é grande. Serve só como aproximação.

### Conserto da Furada (2026-12-25, a pedido do Diogo): **meta não atingida**

Meta: de 3 a 7 vitórias em 12. Foram quatro medições, todas autorizadas (Noite 1, boas escolhas, as mesmas seeds 7101 a 7112).

| | Vitórias | Onda média | Inimigos derrotados por segundo |
|---|---|---|---|
| 1. Guarda metade do bônus de libertados para a onda seguinte | 0/12 | 3,8 | 1,5 |
| 2. A regra acima e +300% de dano nas armas | 0/12 | 4,8 (uma chegou à onda 13) | 2,4 |
| 3. Regra do bônus, 40% de armadura e dano extra reduzido para +100% | 0/12 | 5,1 | 2,3 |
| 4. O mesmo, com cura de 1 de vida a cada 8 brinquedos libertados | 0/12 | 5,7 (uma chegou à onda 10) | 2,7 |

- As medições 3 e 4 foram autorizadas depois, também com 12 seeds. **Não há mais nenhuma: o ajuste final é da Parte 3.**
- **O que ficou no jogo, tudo na ficha:** 6 armas com +100% de dano e +15% de ritmo, 40% de armadura, +3% de dano por libertado (até 60%), metade desse bônus guardada para a onda seguinte e 1 de vida a cada 8 libertados.
- **O robô joga mal com ela? Só em parte.** Registros da medição 4 (12 partidas, 1.932 s):
  - Ele não fica parado: anda 99% do tempo, a 5,7 de 6 m/s, e passa só 1% do tempo com 3 ou mais inimigos a menos de 2 m. Nunca foi tocado sem ter um lado livre para sair.
  - Mas 69 dos 226 toques (31%) aconteceram com ele andando na direção dos inimigos, e 17 com ele parado. Fugindo, foram 81; andando de lado, 59.
  - O Puxão ajuda pouco a explicar: 27% dos toques vieram durante o Truque, que ocupa 21% do tempo.
  - A vida acaba aos poucos: um toque a cada 8,5 s, em média, e 82% do dano vem desses toques.
- **Para a Parte 3:** o robô precisa parar de andar na direção dos inimigos quando está sozinho. Depois disso, medir de novo antes de dar mais força a ela.
- O achado Buraco Sem Fundo agora soma com a regra nova: guarda mais 35% do bônus.

**Vida na loja e na partida:** o cálculo é o mesmo. Na imagem, a loja já mostrava 38 (42 menos 4 de um achado), e a barra atrás dela estava parada em 42 porque o jogo pausa na loja. Agora a barra muda na hora da compra. Achei também um erro de verdade: com a De Bebê, a loja podia mostrar mais que 15, o limite dela. Corrigido, com um teste para as quatro meias.

### Os quatro consertos pendentes: conferidos

- **Robô humano:** continua com 0,3 s de atraso e erra 1 em cada 5 ataques.
- **Cabeça da Comum no varal:** aparece inteira com a boca aberta (`docs/screenshots/grande-parte-1/ficha-comum.png`).
- **Contorno dos inimigos:** lilás longe da luz. O dourado só aparece dentro da luz.
- **Arquivos `.whl`:** nenhum na pasta.

### Conferências

| Conferência | Resultado |
|---|---|
| Validação | zero erros, zero avisos |
| Testes | 461 passaram, 0 falharam |
| Multidão (limite 6 ms) | 3,8 a 4,2 ms, sem janela |
| Processador por quadro (limite 8 ms) | até 5,1 ms |
| Pior caso: luta final com 150 aliados da General, com as Badaladas em sequência | **369 mil triângulos na Alta** (limite 370 mil), 178 mil na Baixa (limite 200 mil), 97 desenhos na tela (limite 100) |
| Uma partida inteira na tela com cada meia, do varal ao Card | Comum, Furada e De Bebê: zero erros e avisos. General: a primeira (seed 7001) **não terminou**; outras duas (7002 e 7003) terminaram sem erros nem avisos |

- **A partida da General que não terminou (seed 7001):** não houve travamento nem erro de código. Ela perdeu a turma toda na onda 2 e só a recuperou por instantes, porque tem uma arma só, com metade do dano. O robô desse teste é invencível, então ficou vivo na onda 15 até acabar o tempo (90 minutos). Uma pessoa teria perdido por volta da onda 4. **É um problema de equilíbrio para a Parte 3: a General sem turma quase não tem como se recuperar.**
- A primeira medição desse pior caso passou dos limites (385 mil triângulos e 157 desenhos). Os soldadinhos ficaram mais leves, e os poderes mostram no máximo 10 números de dano ao mesmo tempo.
- **O pior caso está a mil triângulos do limite.** A Parte 2 precisa tirar algo antes de pôr enfeite novo na luta final.
- FPS de verdade, no computador e no celular: ainda depende dos aparelhos do Diogo.

### Decisões da Parte 1

1. **As meias seguem só a ficha.** Os bônus escondidos de antes saíram (por exemplo, +130% de dano nas armas da Furada). Para compensar, **o dano base de todas as armas subiu 60%**.
2. **Truques e Badaladas crescem 8% por onda**, além de acompanhar a vida dos inimigos. Sem isso, eles somavam só 7% do dano, porque as armas crescem com as compras e eles não. O menu diz isso ao jogador.
3. **O que cada brinquedo libertado enche no relógio cai com as ondas**, porque a quantidade libertada cresce muito. Assim, sai cerca de uma Badalada por onda.
4. **Tempo Parado não causa dano**: a força dele é parar inimigos e ataques.
5. **"Vários inimigos" num Truque quer dizer 5 ou mais.**
6. **O robô mira os Truques onde há mais inimigos**, como uma pessoa faria. O jeito de desviar não mudou.

### Entrega

- `meia-noite-grande-parte-1.zip` (versão Web, não vai para o GitHub).
- `docs/screenshots/grande-parte-1/` (fichas e loja) e `docs/videos/grande-parte-1.mp4` (os 8 Truques e as 8 Badaladas).

## Checklist manual da Parte 1 (para o Diogo testar)

- [ ] No varal, toque em cada meia. A ficha mostra linhas verdes e vermelhas com números.
- [ ] Escolha uma arma, um Truque e uma Badalada. O quadro ao lado explica o que foi tocado.
- [ ] Na partida, use o Truque (Espaço ou o botão). Ele tem som, animação e recarga visível.
- [ ] Veja o relógio encher. Quando brilhar, solte a Badalada (Shift ou o botão).
- [ ] Durante a Badalada, as marcas dos ataques no chão continuam visíveis.
- [ ] Na onda 4 e na onda 8, escolha uma das 2 melhorias do Truque.
- [ ] Olhe acima da vida: com a Furada, "Livres" sobe quando você liberta brinquedos.
- [ ] Na loja, toque num atributo. A frase explica com o valor de agora.
- [ ] Toque em "Ver todos os atributos". São 14 no total (12 com a Furada, que não tem turma).
- [ ] Chegue à onda 10 com uma meia e volte ao varal: o segundo Truque dela abriu.
- [ ] Vença com uma meia: abre uma Badalada nova.
- [ ] Repita uma partida no celular e diga se os botões do Truque e do relógio estão confortáveis.

## Ajuste de equilíbrio antes da Parte 1 (interrompido a pedido do Diogo, 2026-12-24)

**O equilíbrio não está pronto. O equilíbrio final será feito na Parte 3 da Grande Atualização.** A prova final de 40 seeds não foi feita, e nenhuma meia tem a meta confirmada.

### Últimos resultados (Noite 1, robô humano; vitórias / partidas)

| | Rodada 1 (parada) | Rodada 2 (parada) | Rodada 3 (parada no começo) |
|---|---|---|---|
| Comum | 0/6 | 0/6 | 0/2 |
| General | 0/6 | 1/6 | 0/1 |
| Furada | 0/6 | 0/7 | 0/2 |
| De Bebê | 3/5 | 1/6 | 0/1 |
| Ao acaso (as quatro) | 1/23 | 1/24 | 0/3 |

- As três rodadas foram interrompidas antes das 20 seeds. A rodada 3 tem só 9 partidas e não prova nada. Os números mudaram entre uma rodada e outra.
- **Situação provável hoje: ao acaso dentro da meta (até 15%), e boas escolhas abaixo de 30%, ou seja, jogo difícil demais.** Antes de mexer nos números, a Parte 3 deve medir a versão atual.
- Fora das rodadas, houve partidas curtas em 4 seeds (9001 a 9004) para conferir o robô e o começo da Furada.

### Por que o acaso vencia 48% (200 partidas da prova anterior, com o robô antigo)

| Meia | Boas escolhas | Ao acaso |
|---|---|---|
| Comum | 40% | 2 de 8 |
| General | 20% | 2 de 11 |
| Furada | 82% | 8 de 8 |
| De Bebê | 85% | 7 de 13 |

- Os bônus se somam. A Furada começava com +220% de dano, e uma compra de +7% quase não aparecia.
- A Furada ganhava retalhos e cura sem limite por brinquedo libertado e podia comprar tudo.
- A De Bebê fazia cerca de 200 explosões por partida.
- Com o robô humano, a Comum e a General morrem quase só de ataques marcados e caçadores; as compras pesam pouco nisso. A Furada e a De Bebê morrem cercadas, nas ondas 3 a 8.

### O que ficou no jogo

- **Robô humano** (`DodgePilot`), para todas as medições: nota tudo com 0,3 s de atraso, não percebe 1 em cada 5 ataques, erra o tempo do desvio da De Bebê e, sozinho, corre para o lado vazio. `tools/paths.py` aceita `random_comum`, `random_general`, `random_furada` e `random_bebe`.
- **Furada:** vida 48 (era 56); dano das armas +130% (era +220%); proteção 40% (era 45%); bônus por libertado até +80% (era +150%); cura até 45 e retalhos até 30 por onda (não havia limite); ajuda no começo que acaba na onda 9.
- **De Bebê:** 2 s entre explosões (era 0,5 s); dano das armas +60% (era +100%); retalhos −40% (era −45%).
- **General:** vida 36 (era 32); dano dos aliados +15% (era +5%); vida dos aliados +20% (era +10%).
- **Comum:** vida 42 (era 38).
- **Todos:** o dano dos ataques marcados cresce 6% por onda (era 14%); caçadores com 5 vezes a vida normal (era 6).
- **Varal:** a boca aberta não é mais cortada (Comum, Furada e De Bebê).
- **Contorno:** o dourado longe da luz vinha do Pôster. Agora o inimigo marcado mantém o contorno lilás e tem o **fio dourado**.
- **Arquivos `.whl`:** os 9 foram apagados, com autorização do Diogo.
- Validação sem erros nem avisos; 440 testes passaram. **O zip da Web não foi refeito:** o último enviado (`meia-noite-web.zip`) é de antes deste ajuste.

## O que foi feito nesta etapa

Etapa Personagens e Arsenal: 12 armas em 4 famílias, quatro meias que se jogam de jeitos diferentes, o varal e 8 achados. Mesma Godot **4.8.stable.official.6b1d9928d**.

### Prova com o robô (Noite 1, 40 seeds novas: 5001 a 5040)

| Meia (boas escolhas) | Venceu | % | Meta | Resultado |
|---|---|---|---|---|
| Comum | 16 de 40 | 40% | 30% a 60% | **na meta** |
| General | 8 de 40 | 20% | 30% a 60% | **abaixo** (faltam 4 vitórias) |
| Furada | 33 de 40 | 82% | 30% a 60% | **acima** |
| De Bebê | 34 de 40 | 85% | 30% a 60% | **acima** |
| Ao acaso (meia sorteada) | 19 de 40 | 48% | até 15% | **acima** |

**Só a Comum ficou na meta.** A prova foi feita uma vez, sem repetir e sem mexer nos números depois.

- **O "ao acaso" passa por causa das duas meias fortes:** Furada venceu 8 de 8, Bebê 7 de 13, General 2 de 11 e Comum 2 de 8. Com a Comum e a General são 4 de 19 (21%).
- **Por que o ajuste não previu:** na última rodada, com 12 seeds, a Furada venceu 50% e a Bebê 42%. A amostra era pequena e enganou.
- **As regras são mesmo diferentes** (de onde vem o dano): Comum 43% armas e 39% turma; General 4% armas e 68% turma; Furada 97% armas e 0% turma; Bebê 45% armas e 42% efeitos, como a explosão do desvio.
- **O robô desvia melhor que uma pessoa.** Isso favorece a Bebê e a Furada, que dependem de desviar. O playtest pode mostrar números mais baixos.
- **Depois desta prova** houve um ajuste, interrompido. Veja "Ajuste de equilíbrio" acima.

### O que ficou pronto

- **Folga de desempenho:** a luta final com os 150 aliados da General, que é o pior caso, tem **360 mil triângulos** na Alta (limite 370 mil; antes, 397 mil com 120 aliados). Só saíram faces que a câmera nunca vê. Na Baixa, 183 mil (limite 200 mil).
- **Arsenal:** 7 armas viraram 12. Ter 2 ou 3 armas **diferentes** da mesma família dá um bônus que cresce, e a loja mostra o que você tem e o que ganharia.

| Família | Armas | Bônus |
|---|---|---|
| Alfaiataria | Agulha e Linha, Tesoura de Picotar, Alfineteiro | Crítico e velocidade |
| Arremesso | Estilingue de Botões, Ioiô, Cabide Bumerangue | Alcance e dano |
| Barulho | Chocalho, Tambor de Lata, Corneta de Festa | Controle e turma mais forte |
| Bagunça | Régua de Madeira, Vela de Aniversário, Pote de Geleca | Fogo, dano em quem está sob controle e alcance |

- **Quatro meias, todas liberadas:**
  - **Comum:** equilibrada, 3 armas, e cada aliado fortalece as armas.
  - **General:** turma de até 150, com só 1 arma.
  - **Furada:** nenhum aliado e 6 armas. Cada libertado vai para casa, fortalece as armas até o fim da onda, cura um pouco e deixa retalhos. A loja não mostra nada de turma, e o Grande Show dela é próprio.
  - **De Bebê:** a menor vida, pequena e muito rápida. Sair de um ataque marcado no último instante causa uma explosão. A habilidade é uma cambalhota.
- **Varal:** as meias dormem penduradas por pregadores. A escolhida acorda e mostra uma vantagem, uma desvantagem e a melhor Noite vencida com ela. Há três lugares "em breve", o varal rola para o lado, e os Códigos de Desafio têm espaço para 40 meias.
- **8 achados, 2 por meia:** Cabo de Guerra e Corda de Pular (Comum), Bandeirinha e Soldadinho de Chumbo (General), Linha Mágica e Buraco Sem Fundo (Furada), Chupeta e Mamadeira (Bebê). Cada um só aparece para a sua meia, e o cartão avisa.
- **Cores:** o carrinho aliado é vermelho e amarelo. Conferi os outros aliados e tirei os tons que chegavam perto do azul e do roxo.
- **Avisos de desafio:** viraram uma figurinha pequena num canto livre da tela.
- **Ícone e carregamento:** artes próprias, com a meia e o nome do jogo.

### Conferências

| Conferência | Resultado |
|---|---|
| Validação | zero erros, zero avisos |
| Testes | 437 passaram, 0 falharam |
| Partida completa com tela, uma por meia (varal, loja e cartas) | as 4 chegaram ao fim da onda 15, sem erros nem avisos (o robô joga invencível aqui) |
| Luta final com 150 aliados | 4,2 ms de multidão (limite 6), 6,7 ms de processador (limite 8), 79 chamadas de desenho (limite 100) |
| Os 6 piores casos | multidão entre 3,4 e 3,9 ms |
| Zip da Web | abre no navegador, sem erros |

**Testes mais rápidos:** o robô do equilíbrio agora joga sem desenhar nada (`--autoplay-blind`), com a mesma partida e cerca de 25% menos processador. A partida com tela (`tools/playthrough.sh`) confere o que ele não vê. As regras estão na seção 14 do `CLAUDE.md`.

O FPS no computador, no celular e na Web **continua sem medir**: só vale nos aparelhos do Diogo.

### Decisões da Etapa Personagens e Arsenal

- **O limite de 120 aliados virou 150 só para a General.** O `CLAUDE.md` foi atualizado.
- **Melhor Noite por meia:** o salvamento não registrava isso. Vitórias antigas não aparecem no varal; as novas, sim.
- **Códigos de Desafio antigos continuam valendo.** As meias novas entraram no fim da lista.
- **A Furada ganhou cura e retalhos por libertado.** Sem isso ela morria na onda 5, porque não tem quem segure os golpes nem dinheiro para encher 6 mãos.
- **A Bebê ganha 45% menos retalhos.** Sem isso ela comprava tudo e vencia 8 de 8, com vida que já não era mínima.
- **4 rodadas de ajuste**, o máximo permitido. As duas primeiras foram interrompidas assim que mostraram o problema.
- **As investidas em linha dos chefes** (como a do trem) não contam para o estouro da Bebê. Contam as marcas no chão e os círculos dos chefes.
- **Modelos antigos:** nenhum foi apagado.
- **Arquivos soltos na raiz:** há 9 arquivos `.whl` (pacotes do Python) enviados por engano numa etapa anterior. Apagados depois, com autorização do Diogo.

### Entrega

- Zip da Web: `releases/meia-noite-web.zip` (enviado na conversa; não vai para o GitHub).
- Imagens: `docs/screenshots/etapa-personagens/`. Vídeo: `docs/videos/etapa-personagens.mp4`.

## Checklist manual da Etapa Personagens e Arsenal (para o Diogo testar)

No celular ou no computador, com som: troque o arquivo da página do itch.io pelo zip novo (passo a passo em "Versão Web").

- [ ] O ícone e a tela de carregamento mostram a meia, e não a Godot.
- [ ] No varal, toquei em cada meia e ela acordou. Li a vantagem, a desvantagem e a melhor Noite.
- [ ] No celular, o varal cabe na tela e dá para tocar sem errar.
- [ ] Joguei uma partida com cada meia, e nenhuma pareceu igual à Comum.
- [ ] **General:** a turma ficou enorme, e o jogo não travou.
- [ ] **Furada:** ninguém virou aliado, e a loja não ofereceu nada de turma.
- [ ] **De Bebê:** consegui pelo menos uma explosão desviando no último instante.
- [ ] Comprei duas armas da mesma família e vi o bônus na loja.
- [ ] Achei um achado que diz "Só para a" minha meia.
- [ ] O carrinho aliado é vermelho e amarelo, e nenhum aliado parece inimigo.
- [ ] Completei um desafio, e o aviso não cobriu a luta.
- [ ] FPS no celular com a General na onda 14 (ligue em **Opções**): ____

## Etapa Tema (relatório anterior)

Etapa Tema: troca completa do folclore por **brinquedos à meia-noite**. Só mudaram aparência, nomes, textos e sons. Mesma Godot **4.8.stable.official.6b1d9928d**.

### Conferências

| O que foi conferido | Resultado |
|---|---|
| 12 partidas do robô, comparadas com a versão aprovada nas mesmas seeds | **12 de 12 idênticas (1.469 linhas de resumo iguais)** |
| `tools/validate.sh` | zero erros, zero avisos |
| `tools/test.sh` | **410 passaram, 0 falharam** |
| Pico de triângulos | **397 mil na Alta** (limite 400 mil) e **173 mil na Baixa** (limite 200 mil) |
| Zip da Web, aberto no Chromium | menu, escolha da meia e onda 1, sem erros |

O FPS no computador, no celular e na Web **continua sem medir**: só vale nos aparelhos do Diogo.

### O que ficou pronto

- **Nome:** "Meia-Noite" e "Sock O'Clock". Fica só na linha `GAME_TITLE` de `translations/strings.csv`.
- **Personagens:** a meia Comum (antes Iberê) e a Furada (antes Jaci), com as regras de antes. A General e a De Bebê aparecem como "em breve". Boca fechada quando parada, aberta no golpe e na vitória, e olhar mais voltado para o jogador.
- **Brinquedos e chefes:** as 6 criaturas, o Urso Rasgado, o Trem Elétrico, a Marionetista e as caixas-surpresa. Inimigo tem fio roxo; quando vira aliado, o fio é cortado.
- **Mapa:** o quarto à noite. Blocos e lápis ocupam as mesmas colisões das pedras e dos troncos. No fim, o sol entra pela janela.
- **Textos e ícones:** todos os textos em português e inglês e 88 ícones novos. Um teste procura os termos antigos nas duas línguas e falha se achar algum.
- **Loja:** quem vende é um cofrinho rabugento. Uma legenda explica as bolinhas coloridas: cada cor é um caminho que a compra ajuda.
- **Som:** trilha nova de caixinha de música, xilofone e percussão de brinquedo, ainda em 4 camadas que entram com a Força da Turma. 42 efeitos, 4 deles novos (Chulé, Assobio, apito do trem e risada da Marionetista). **Eu não ouço o som:** conferi volume, duração e sincronia; falta alguém escutar.

### Fechamento raro do jogo

**Não achei a causa.** O único registro antigo aponta para o misturador de áudio da Godot. Forcei o áudio de propósito em 7 testes de 45 segundos, com sons e volumes mudando muito mais rápido do que no jogo, e nenhum fechou. As 12 partidas desta etapa também terminaram normalmente. Se o jogo fechar com você, anote a onda e o que acontecia na tela.

### Decisões da Etapa Tema

- **Nomes internos continuam os antigos** (arquivos, ids, sinais), como pedido. O dicionário completo está no `CLAUDE.md`, em "Added in the theme stage".
- **Nomes que escolhi:** Luz virou Retalhos (pedido); relíquia, **Achado**; Dom, **Costura**; Totem, **Pôster**; Oferenda, **Grande Show**; Onda de Purificação, **Tesourada**; horda, **Turma**; Caderno de Lendas, **Álbum de Figurinhas**; Noite Eterna, **Insônia**; habilidades, **Chulé** e **Assobio**.
- **Códigos de Desafio:** as palavras mudaram, mas os códigos antigos ainda abrem a mesma partida.
- **Progresso salvo:** a pasta do salvamento manteve o nome antigo, para ninguém perder nada no computador.
- **Fonte dos títulos:** troquei a New Rocker pela Griffy (licença livre), que combina mais com o tema.
- **Modelos e texturas da mata** continuam no repositório, sem uso e fora do jogo exportado. Posso apagar se você quiser.
- **O documento de design** (`docs/`) ainda descreve o folclore. Não mexi nele.

### Entrega

- Zip da Web: `releases/meia-noite-web.zip` (enviado na conversa; não vai para o GitHub).
- Imagens: `docs/screenshots/etapa-tema/`. Vídeo: `docs/videos/etapa-tema.mp4`.

## Checklist manual da Etapa Tema (para o Diogo testar)

No celular ou no computador, com som: troque o arquivo da página do itch.io pelo `meia-noite-web.zip` (passo a passo em "Versão Web").

- [ ] O menu mostra "Meia-Noite", a Marionetista ao fundo e a meia na frente.
- [ ] Mudei o idioma em **Opções**, e o nome virou "Sock O'Clock".
- [ ] Na primeira onda entendi, sem ajuda, que o brinquedo que cai dentro da luz vira amigo.
- [ ] Sei dizer na hora quem é inimigo (roxo, com fio) e quem é aliado (colorido, sem fio), mesmo com a tela cheia.
- [ ] A General e a De Bebê aparecem como "em breve" e não dá para escolher.
- [ ] Na loja, entendi as bolinhas coloridas pela legenda.
- [ ] A música cresce junto com a turma e tem um toque sinistro. Nenhum som incomoda ou fica alto demais.
- [ ] Vi o Urso Rasgado (onda 5), o Trem Elétrico (onda 10) e a Marionetista (onda 15).
- [ ] Não vi nenhum nome, desenho ou fala do tema antigo.
- [ ] FPS no celular (ligue em **Opções**): ____


## Etapa de Escolhas (relatório anterior)

Etapa de Escolhas, pedida pelo coordenador como exceção ao congelamento. Meta: as escolhas do jogador mudam o estilo de jogo e decidem a vitória. Trabalho na nuvem, com a mesma Godot **4.8.stable.official.6b1d9928d**.

### 1. A prova: o mesmo robô, só as escolhas mudam

O mesmo robô, que desvia dos ataques, joga 40 seeds novas (3001 a 3040), que nenhum ajuste usou. Só muda o jeito de comprar e escolher cartas: seguindo um caminho ou ao acaso.

| Caminho (guardião) | Noite 1, meta 30% a 60% | Noite 5, meta até 15% | Dano armas / horda / efeitos (Noite 1) |
|---|---|---|---|
| Multidão (Iberê) | **52%** (21 de 40) | 2% (1 de 40) | 25 / 53 / 22% |
| Veteranos (Iberê) | **30%** (12 de 40) | 5% (2 de 40) | 35 / 52 / 13% |
| Oferenda (Iberê) | **28%** (11 de 40), abaixo por uma partida | 5% (2 de 40) | 35 / 33 / 32% |
| Armas (Jaci) | **62%** (25 de 40), acima por uma partida | **8%** (3 de 40) | 71 / 18 / 11% |
| Fogo (Jaci) | **35%** (14 de 40) | 0% (0 de 40) | 43 / 35 / 22% |
| Controle (Jaci) | **30%** (12 de 40) | 2% (1 de 40) | 46 / 30 / 24% |
| **Escolhas aleatórias** (meta até 15%) | **8%** (3 de 40) | não medido | 36 / 46 / 18% |

- **O que passou:** quem escolhe ao acaso quase nunca vence, e seguir um caminho multiplica a chance por 3 a 8.
- **O que não passou:** Armas (62%) e Oferenda (28%) ficaram fora da faixa por uma partida cada. Não ajustei depois da prova: mudar os números a invalidaria, e repetir com outras seeds até passar seria escolher o resultado.
- **Margem:** com 40 partidas, cada porcentagem pode variar uns 15 pontos para cima ou para baixo.
- **Esta é a segunda prova.** A primeira (seeds 2001 a 2040) reprovou: Multidão venceu 85% e o acaso, 20%. Ela virou material de ajuste, e a segunda usou seeds novas.
- **Noite 5:** o melhor caminho vence 8%. Também é a segunda prova, com as seeds 4001 a 4040. Na primeira, ninguém venceu e metade das partidas acabava na onda 2, antes de as escolhas pesarem; corrigi só as regras das Noites 2 a 5, e a Noite 1 ficou idêntica (conferi 4 partidas da prova).
- Nenhuma das 520 partidas das duas provas finais fechou sozinha nem mostrou erro.

### 2. Dano por guardião (Noite 1, partidas da prova)

| Guardião | Vitórias nos 3 caminhos dele | Armas | Horda | Efeitos | Maior Força da Legião (média) |
|---|---|---|---|---|---|
| **Iberê** (meta: 30% a 40% das armas) | 44 de 120 (37%) | **31%** | 46% | 23% | 476 |
| **Jaci** (meta: 60% a 70% das armas) | 51 de 120 (42%) | **59%** | 23% | 18% | 170 |

- A dificuldade dos dois ficou parecida, e o Iberê está na meta.
- **A Jaci ficou um ponto abaixo no total, e isso esconde uma diferença:** no caminho das Armas elas fazem 81% do dano; em Fogo e Controle, 48%. Nesses dois, o resto vem da horda e dos efeitos do próprio caminho.
- Aqui a conta soma o dano de todas as partidas. Na tabela dos caminhos, é a média por partida.

### 3. Guardiões e armas

- **Iberê, o comandante:** até 68 aliados no começo (cresce), mas destreinados: 25% menos dano e 15% menos vida, até as suas escolhas compensarem. 3 armas com 60% mais dano, e mais 2% por aliado vivo.
- **Jaci, a caçadora:** até 30 aliados no começo, 6 armas 15% mais rápidas. Liberada desde o início; o desafio 3 agora dá a relíquia **Colar de Dentes**.
- A escolha do guardião mostra uma frase sobre o estilo, a **arma inicial entre 3** e a **Noite**.
- Cada arma tem som próprio, golpe maior a cada nível, estilhaços no que derrota e destaque no golpe crítico. O que ela derrota na aura vira aliado.

### 4. Loja nova

- Armas compradas na loja; **duas iguais do mesmo nível se combinam** (níveis 1 a 4). Subir de nível dá só **Dons** e **atributos** (13).
- **40 relíquias**: 24 trazem vantagem e desvantagem. As comuns acumulam.
- **Vender** devolve metade do preço. O painel mostra cada atributo **antes → depois** da compra.
- O robô fez **2,4 a 3,0 compras por loja**, em média, conforme o caminho. Em 63% das lojas foram de 2 a 4; em 24%, menos; em 13%, 5 ou mais.

### 5. Caminhos, Dons e Noites

- **6 caminhos** (multidão, veteranos, armas, fogo, controle, Oferenda), marcados por cor nas ofertas. A loja e as cartas tendem um pouco para o caminho que o jogador segue.
- **16 Dons**. Mudam regras, por exemplo: Chama que Convida (quem morre no seu fogo vira aliado), Laço da Caipora (o mesmo com inimigos presos), Brasa Viva (golpes deixam fogo), Sangue Antigo (funde sempre), Caça Solitária (menos horda, mais dano das armas).
- **5 Noites**, cada uma com a regra das anteriores e mais uma:

| Noite | Regra nova |
|---|---|
| 1, A Noite da Cuca | o jogo normal |
| 2 | caçadores desde a onda 2 |
| 3 | a Cuca rouba parte da horda desde a onda 5 |
| 4 | elites em dupla, que soltam feitiços ao cair |
| 5, Noite Eterna | 30% mais inimigos, chefes sempre em Fúria e sem cura entre as ondas desde a onda 5 |

- **As Noites 2 a 5 ficam mais fortes aos poucos:** a onda 1 é igual à do jogo normal, e a força total chega na onda 9. Sem isso, metade das partidas da Noite 5 acabava na onda 2, antes de as escolhas pesarem.
- **Amostra das Noites do meio** (4 seeds por caminho, pequena): Noite 2, 10 vitórias em 24; Noite 3, 8 em 24; Noite 4, 10 em 24. A 3 e a 4 ainda não se separam nessa amostra.

### 6. Conferências

- `tools/validate.sh`: zero erros, zero avisos. `tools/test.sh`: **400 passaram, 0 falharam**.
- Desempenho: igual ao da Etapa Visual ou melhor. Pico de **393 mil triângulos na Alta e 145 mil na Baixa**, os mesmos de antes, e no máximo 78 draw calls (tabela em "Benchmark").
- Versão Web de produção: `folkhorde-web-escolhas.zip` (18 MB) aberto no Chromium em tamanho de celular: menu, escolha do guardião e primeira onda, sem erros.
- Imagens: `docs/screenshots/etapa-escolhas/`. Vídeo: `docs/videos/etapa-escolhas.mp4`.

## Checklist manual da Etapa de Escolhas (para o Diogo testar)

No celular: atualize a página do itch.io com o zip novo (passo a passo em "Versão Web").

- [ ] Escolhi o guardião, a arma inicial e a Noite sem me perder.
- [ ] Na loja, entendi o que cada compra mudava **antes** de confirmar.
- [ ] Combinei duas armas iguais e vendi uma arma ou relíquia.
- [ ] Em quase toda loja comprei de 2 a 4 coisas e deixei alguma que eu queria.
- [ ] Joguei uma partida com o Iberê e uma com a Jaci, e pareceram jogos diferentes.
- [ ] Segui dois caminhos diferentes (por exemplo, fogo e multidão) e senti a diferença.
- [ ] Os golpes das armas têm peso: vi e ouvi cada um.
- [ ] Li os textos da loja no celular sem esforço.
- [ ] Venci uma Noite e a próxima abriu.
- [ ] O jogo ficou tão fluido quanto antes. FPS no celular (ligue em Opções): ____

## Funcionalidades congeladas a partir da Etapa 9

Nenhuma mecânica, criatura, arma, relíquia ou modo novo entra depois desta etapa. **Única exceção:** a Etapa de Escolhas, pedida pelo coordenador; a lista abaixo já inclui o que ela trouxe.

### O que entrou

| Área | Conteúdo |
|---|---|
| Partida | 1 arena, 15 ondas, 3 chefes: Lobisomem (onda 5), Boitatá (10) e Cuca em 2 fases (15) |
| Guardiões | Iberê, o comandante (Grito da Mata) e Jaci, a caçadora (Chamado), com arma inicial entre 3 |
| Horda | 6 criaturas (Sapo-Cururu, Morcego, Onça, Saci, Curupira, Mula), fusão até o nível 3, bônus de tribo 3/9/27, 3 formações, Fúria, Oferenda |
| Conversão | Aura de Luz, elites, Onda de Purificação em cadeia, Elite Dourada, Maldição da Cuca |
| Perigos | ataques marcados no chão, caçadores, 4 surpresas (matilha, emboscada, chuva de feitiços, estouro da boiada) |
| Subir de nível | 16 Dons, 13 atributos, 5 evoluções de arma |
| Loja | 6 armas e o Arco da Lua (compradas, combinadas e vendidas), 40 relíquias, 6 Totens, Treinar, painel de atributos, Pedro Malasartes |
| Arena | 4 Altares da Mata |
| Progresso | Caderno de Lendas com 12 desafios, recordes, salvamento, 2 visuais especiais |
| Modos | 5 Noites (a última é a Noite Eterna), Desafio Diário, Código de Desafio |
| Compartilhar | replay do melhor momento e Card da Partida em 16:9 e 9:16 |
| Técnica | Windows e Web, teclado, controle e toque, qualidade Alta e Baixa, português e inglês (inglês provisório) |

### O que foi cortado

- **Dons Tribais** e **evoluções de tribo**, por decisão do coordenador na Etapa 8.
- **Mais nada.** Os outros 8 itens da ordem de cortes entraram no jogo.

### O que ainda falta, sem mecânica nova

Publicação e ajustes finos do playtest (Etapa 12). Música, sons, menus, opções e tradução entraram na Etapa 10; equilíbrio e correções, na Etapa 11.

## Checklist manual da Etapa Visual (para o Diogo testar)

### Antes do checklist

No celular: atualize a página do itch.io com o zip novo (passo a passo em "Versão Web").

### Checklist da Etapa Visual

- [ ] A arena parece uma mata viva (riacho, ruínas, árvores nas bordas, flores, vaga-lumes).
- [ ] Nada me enganou: só bati em pedras e troncos, e o riacho não atrapalhou.
- [ ] Vi todas as marcas de ataque no chão a tempo, mesmo com muitos efeitos na tela.
- [ ] Separei aliados (cores naturais, contorno dourado) de inimigos (roxos) sem pensar, nas ondas 1, 5 e 10.
- [ ] A horda cheia não parece uma massa amarela ou laranja.
- [ ] Iberê, Jaci e os três chefes andam, atacam, levam dano e caem de um jeito que gostei.
- [ ] Reconheço as cartas e os itens da loja pelo ícone.
- [ ] Li os nomes dos altares no celular sem esforço.
- [ ] No celular, o jogo ficou tão fluido quanto antes. FPS (ligue em Opções): ____

## Checklist manual da Etapa 11 (para o Diogo testar)

### Antes do checklist

1. No celular: atualize a página do itch.io com o zip novo (passo a passo em "Versão Web").
2. Para o playtest, siga o `PLAYTEST.md`: ele diz o que observar e o que perguntar.

### Checklist da Etapa 11 (3º playtest)
- [ ] Joguei 3 partidas inteiras sem debug. Duração: ____ / ____ / ____ minutos (meta: 13 a 15).
- [ ] Subi de nível mais ou menos uma vez por minuto.
- [ ] O primeiro "+25!" aconteceu antes de 2 minutos.
- [ ] Consegui virar o jogo pelo menos uma vez com a Fúria (menos de 10 aliados).
- [ ] Na onda 14 e na fase 2 da Cuca o jogo não travou nem engasgou.
- [ ] Na versão Web, a fase 2 da Cuca também rodou sem travar.
- [ ] Mesmo com a câmera bem afastada, sempre entendi o que estava acontecendo.
- [ ] Coloquei pelo menos 2 pessoas que nunca viram o jogo para jogar, sem explicar nada, e anotei as respostas no PLAYTEST.md.
- [ ] Elas entenderam sozinhas que "derrotou dentro da luz, virou seu"? (sim / não): ______
- [ ] Elas quiseram jogar de novo? (sim / não): ______

## Checklist manual da Etapa 10 (para o Diogo testar)

### Antes do checklist

1. No celular: atualize a página do itch.io com o zip novo (passo a passo em "Versão Web").
2. No computador, quando puder: abra o projeto na Godot 4.8 e aperte **F5**. Ligue um controle antes de abrir.

### Checklist da Etapa 10 (jogo completo e com som)
- [ ] A tela de título mostra o nome, a Cuca rindo e o slogan "Derrote. Recrute.".
- [ ] Naveguei por todos os menus só com o controle (sem mouse e sem teclado).
- [ ] Escolhi o guardião e comecei uma partida pelo menu.
- [ ] A música fica mais intensa e festiva conforme a horda cresce.
- [ ] Chefes, vitória e derrota têm música/som próprios.
- [ ] Em Opções, mudei o volume, a tela cheia e o idioma para English; todo o texto mudou para inglês.
- [ ] Fechei e abri o jogo e as opções continuaram salvas.
- [ ] Desliguei os números de dano e eles sumiram.
- [ ] O menu de pausa (Esc ou Start) funciona e "Desistir" volta para o título.
- [ ] O HUD mostra vida, Força da Legião, onda e tempo, Luz, recargas e a formação atual, tudo legível.

### Checklist extra (correção do coordenador)

- [ ] A música é agradável mesmo depois de uma partida inteira.
- [ ] Com a horda cheia, consigo reconhecer cada criatura.
- [ ] O nome e a barra do chefe nunca cobrem o chefe.
- [ ] Os números da tela final estão fáceis de ler.

## Checklist manual da Etapa 9 (para o Diogo testar)

### Antes do checklist

- **No computador:** no GitHub Desktop, clique em **Fetch origin** e depois em **Pull origin**. Abra o projeto na Godot 4.8, espere a importação e clique em ▶.
- **No celular:** suba o zip novo no itch.io (passo a passo em "Versão Web", mais abaixo).
- **Atalhos no computador (só na versão de teste):** F2 pula a onda, F5 deixa o Guardião invencível, F4 traz 100 aliados e 100 inimigos e F7 libera tudo, inclusive o Desafio Diário. Para chegar logo à Cuca, use F5 e aperte F2 até a onda 15.

### Checklist da Etapa 9 (funcionalidades congeladas)
- [ ] Na luta contra a Cuca, os caldeirões roubam meus aliados e eu consigo destruí-los.
- [ ] Na fase 2 apareceu o exército espelho; destruir os caldeirões purificou o exército dela de uma vez.
- [ ] A Cuca fala em balões ("Devolve minhas criaturas!" etc.).
- [ ] Ao vencer, o sol nasce e tudo fica dourado.
- [ ] Vi um Saci aliado roubar o gorro de um inimigo e sumir num redemoinho.
- [ ] Na tela de resultado passa o replay do melhor momento em câmera lenta.
- [ ] Salvei o Card da Partida nos formatos 16:9 e 9:16 e abri a imagem.
- [ ] O Card mostra um código (tipo SACI-4821). Digitei esse código no menu e a partida começou igual (mesmas primeiras ondas).
- [ ] Mandei o código para o meu amigo jogar a mesma partida.
- [ ] O Desafio Diário aparece (depois de vencer uma vez) e guarda o meu recorde do dia.
- [ ] Tudo tem som, partícula e impacto: golpes, mortes, conversões, fusões, loja, subir de nível.

### Checklist extra (correção do coordenador)
- [ ] No celular (e no iPad, se tiver), o menu abriu em qualidade **Baixa** sozinho.
- [ ] As marcas vermelhas aparecem com clareza por cima da horda, também nas ondas cheias.
- [ ] As ondas 3 a 6 ficam mais difíceis aos poucos; não morro sempre na onda 4.
- [ ] Joguei com a Jaci e passei da onda 3 sem sufoco.

## Checklist manual da Etapa 8 (para o Diogo testar)

### Antes do checklist (no computador)

1. Atualize a pasta do projeto (no GitHub Desktop, clique em **Fetch origin** e depois em **Pull origin**).
2. Abra o projeto na Godot 4.8 e espere a importação terminar. O painel **Saída** não deve ter nenhuma linha vermelha.
3. Clique em ▶ (canto superior direito). O jogo abre no **menu inicial**: clique em **Jogar**.

### Checklist da Etapa 8
- [ ] Aparecem 1 ou 2 altares por onda, com uma seta na borda da tela mostrando onde estão.
- [ ] Altar de Luz: fiquei 3 s dentro e o círculo dobrou de tamanho por um tempo.
- [ ] Altar do Desafio: chamou uma elite extra; venci e ganhei uma relíquia grátis na loja seguinte.
- [ ] Baú do Malasartes: paguei Luz e ganhei algo (ou uma piada).
- [ ] O Pedro Malasartes zoa comigo quando compro ou rerolo na loja.
- [ ] Peguei uma arma no nível 5 com a relíquia certa e apareceu uma carta dourada de evolução.
- [ ] O Caderno de Lendas mostra os 12 desafios com progresso; o que está bloqueado aparece como silhueta com dica.
- [ ] Cumpri um desafio (ex.: chegar à onda 5), fechei o jogo, abri de novo e o desbloqueio continuou lá.
- [ ] Os recordes (maior Força, maior Purificação, melhor onda) aparecem e continuam depois de reabrir o jogo.
- [ ] Usei a tecla de debug para zerar o save e tudo voltou a ficar bloqueado.
- [ ] (Se feito) A Jaci aparece na seleção de guardião depois de derrotar o Lobisomem.
- [ ] (Se acontecer) Vi a Maldição da Cuca a partir da onda 12 ou uma Elite Dourada.

### Checklist extra (correção do coordenador)
- [ ] A partir da onda 3 aparecem marcas vermelhas no chão. Saí de cima e não levei dano; fiquei em cima e levei, mesmo com a horda em volta.
- [ ] A partir da onda 4 vejo os caçadores vermelhos, que passam pela horda e vêm atrás de mim.
- [ ] Parado, eu morro cedo. Desviando, eu vou longe.
- [ ] As ondas 6 a 14 têm surpresas diferentes (matilha, emboscada, chuva, estouro da boiada).
- [ ] Os três chefes têm ataques que dá para ler e desviar.
- [ ] As setas dos altares, as frases e os botões não ficam um em cima do outro (também no celular).
- [ ] Joguei com a Jaci: a flecha atravessa inimigos e o Chamado (Espaço) lança a horda para a frente.
- [ ] No Caderno, liguei e desliguei um visual (Horda Encantada ou Guardião Dourado). Dica: F7 libera tudo.

## Checklist manual da Etapa 7 (para o Diogo testar)

### Antes do checklist (no computador)

1. Atualize a pasta do projeto (no GitHub Desktop, clique em **Fetch origin** e depois em **Pull origin**).
2. Abra o projeto na Godot 4.8 e espere a importação terminar (desta vez demora um pouco mais, por causa dos modelos). O painel **Saída** não deve ter nenhuma linha vermelha.
3. Clique em ▶ (canto superior direito).
4. Para ver a luz mudar rápido, use **F2** várias vezes (pula a onda) e **F4** (cria aliados e inimigos).

### Checklist da Etapa 7 (parece um jogo de verdade)
- [ ] Consigo reconhecer cada criatura: Sapo, Morcego, Onça, Saci (gorro vermelho, uma perna), Curupira (cabelo de fogo, pés virados) e Mula (chamas no lugar da cabeça).
- [ ] Aliados são dourados e inimigos são roxos com olhos brilhando; mesmo com a câmera bem afastada eu sei quem é quem.
- [ ] As unidades "pulam", balançam e se esticam enquanto andam.
- [ ] Os veteranos (nível 2 e 3) parecem diferentes dos normais.
- [ ] Todos os modelos têm contorno escuro (pelo menos Guardião, elites e chefes).
- [ ] A arena parece uma clareira na mata, com árvores na borda e pedras e troncos no lugar certo (as unidades desviam deles).
- [ ] A luz começa roxa e fica laranja (amanhecer) conforme as ondas passam.
- [ ] O jogo continua tão liso quanto antes (sem travadas novas).
- [ ] Gravei um trecho para o vídeo "Etapa 7: os cubos viraram lendas".

## Checklist manual da Etapa 6 (para o Diogo testar)

### Antes do checklist (no computador)

1. Atualize a pasta do projeto (no GitHub Desktop, clique em **Fetch origin** e depois em **Pull origin**).
2. Abra o projeto na Godot 4.8 e espere a importação terminar. O painel **Saída** não deve ter nenhuma linha vermelha.
3. Clique em ▶ (canto superior direito). Jogue com som.
4. Para ver um chefe rápido, use **F2** (pula a onda) e **F4** (cria aliados). No playtest de verdade, não use teclas de debug.

### Checklist da Etapa 6 (MARCO: jogo completo, 2º playtest)
- [ ] Curupiras aparecem na onda 8 (inimigos que pisam nas pegadas andam para trás).
- [ ] Mulas sem Cabeça aparecem na onda 11 e atravessam inimigos deixando fogo.
- [ ] Com 3, 9 ou 27 de Força de uma tribo, o bônus aparece (o texto só surge quando estou perto do limiar).
- [ ] A Oferenda destrava na onda 6; Shift (ou X) sacrifica unidades e solta um efeito enorme; tem recarga de 25 s.
- [ ] Espaço (ou A) usa o Grito da Mata e a horda fica mais rápida e forte por uns segundos.
- [ ] A loja vende Totens e relíquias; "Treinar" aparece só a partir da 3ª loja.
- [ ] Comprei um Totem e aquela tribo passou a aparecer mais.
- [ ] Vi as armas novas: Fogo de Tocha, Maracá, Boleadeira e Tambor de Guerra.
- [ ] Na onda 10 lutei contra o Boitatá e ele virou aliado depois.
- [ ] Na onda 15 a Cuca tem caldeirões que roubam meus aliados e, na metade da vida, chama um exército espelho.
- [ ] Destruir os caldeirões purifica o exército espelho.
- [ ] Vencer mostra a tela de vitória com o amanhecer; perder mostra a tela de derrota com as estatísticas.
- [ ] Joguei uma partida inteira sem teclas de debug. Tempo da partida: ______ minutos.
- [ ] Respondi o PLAYTEST.md (2º playtest). Veredito: ______

---

## Checklist manual da Etapa 5 (para o Diogo testar)

### Antes do checklist (no computador)
1. Faça antes os passos "Antes do checklist" das Etapas 1 a 4, mais abaixo (Godot 4.8 no Windows, projeto aberto). **Ligue o som do computador.**
2. Clique em ▶ (**Executar projeto**). Não aperte F5 nem F2 durante o checklist (o F5 deixa o Guardião sem morrer; o F2 pula as ondas e você perde a elite e o Lobisomem).
3. **Onda 3**: jogue as ondas 1 e 2 normalmente (cerca de 1 minuto). Na onda 3, a elite grande e roxa aparece logo no começo, numa beirada da arena, com os 25 Sapos colados nela. **Ande na direção dela** e deixe a horda e a Zarabatana derrubarem a elite.
4. **Números de dano**: na Loja (no fim de qualquer onda), o botão **"Números de dano: ligados"** desliga e liga.
5. **Onda 5 (Lobisomem)**: se ficar difícil chegar até ele, aperte **F5** antes da onda 5 (o Guardião não morre) e anote isso no checklist. **Fique longe do círculo vermelho** quando ele aparecer no chão: é o salto.
6. **Gravar a tela** (penúltimo item): no Windows, aperte **Windows + Alt + R** para começar e de novo para parar (Xbox Game Bar). O vídeo vai para a pasta **Vídeos → Capturas**. Comece a gravar quando a onda 3 começar.
7. Os vídeos do robô jogando estão em `docs/videos/` (`etapa-05_onda3_uau.mp4` e `etapa-05_lobisomem.mp4`), se quiser ver antes como deve ficar.

### Checklist da Etapa 5 (o momento "uau")
- [ ] Na onda 3 apareceu uma elite grande e roxa, com barra de vida, cercada de Sapos.
- [ ] Quando a elite caiu: câmera lenta, flash branco, os inimigos ficaram dourados, apareceu "+25!" (ou perto disso), a tela tremeu e a câmera se afastou.
- [ ] O som de sino/coral tocou na conversão em massa.
- [ ] Depois do efeito o jogo voltou à velocidade normal.
- [ ] Toda morte tem partícula e som; os números de dano aparecem (e dá para desligar).
- [ ] Na onda 5 o Lobisomem entrou com apresentação de cinema e o nome dele na tela.
- [ ] Ele uivou e chamou morcegos, deu um salto com área marcada no chão e ficou mais bravo com pouca vida.
- [ ] Ao derrotá-lo, apareceu "O LOBISOMEM SE JUNTA À LEGIÃO" e ele passou a lutar do meu lado, uivando para fortalecer a horda.
- [ ] Gravei a tela do momento "uau" para o vídeo de divulgação.
- [ ] Veredito: o momento "uau" impressiona? (sim / não / mais ou menos): ______

Dicas: a elite é o cubo roxo **3× maior**, com uma barrinha lilás em cima. Depois da conversão, ela continua grande, agora dourada, do seu lado. O Lobisomem é a cápsula escura com orelhas e olhos amarelos (vermelhos na Fúria). Depois de recrutado, ele fica dourado e brilha quando uiva. Se o tempo da onda 5 (90 s) acabar antes de você derrotá-lo, ele **foge** e não entra na horda: é o comportamento esperado.

## Checklist manual da Etapa 4 (para o Diogo testar)

### Antes do checklist (no computador)
1. Faça antes os passos "Antes do checklist" das Etapas 1, 2 e 3, mais abaixo (Godot 4.8 no Windows, projeto aberto).
2. Abra o projeto na Godot e clique em ▶ (**Executar projeto**). Não aperte F5 durante o checklist (ele deixa o Guardião sem morrer).
3. **Fusão**: ela só acontece com a **horda cheia** (80 aliados). Numa partida normal isso leva algumas ondas. Para ver mais rápido: aperte **F4** uma vez (cria 100 aliados + 100 inimigos e enche a horda); nas conversões seguintes, de 3 em 3 iguais viram 1 veterano maior, com faixas claras no corpo.
4. **Formações**: chegue à onda 4 (ou aperte **F2** três vezes para pular as ondas 1 a 3; cada F2 abre a loja, clique em **Próxima onda**).
5. **Vida do Sapo**: na Godot, no painel **Sistema de Arquivos** (embaixo à esquerda), abra `data` → `units` → dê dois cliques em `sapo.tres`. No **Inspetor** (à direita), mude **Max Hp** (por exemplo de 20 para 200), aperte **Ctrl+S** e clique em ▶ de novo. Os Sapos devem demorar muito mais para morrer. Depois volte o valor para 20 e salve.
6. **Versão Web**: siga "Versão Web: celular e benchmark (F9)", mais abaixo.

### Checklist da Etapa 4
- [ ] A onda 1 dura cerca de 20 s e cada onda seguinte dura um pouco mais.
- [ ] Depois de cada onda aparece a loja com 4 ofertas; consigo comprar, rerolar (o preço do reroll sobe) e travar uma oferta.
- [ ] Inimigos mortos fora do círculo deixam Luz no chão; ao passar perto, ela vem até mim.
- [ ] Na primeira fusão apareceu "3 iguais = 1 veterano!" e 3 unidades viraram 1 maior.
- [ ] Na onda 4 as formações destravaram; Q/E (ou LB/RB) troca entre Escudo, Investida e Caçada e dá para ver a diferença.
- [ ] Onças aparecem a partir da onda 4 e dão bote; Sacis aparecem na onda 6 e puxam inimigos.
- [ ] Morcegos inimigos atiram no Guardião e os aliados no caminho bloqueiam.
- [ ] Ao subir de nível o jogo pausa e aparecem 3 cartas; escolhi com 1/2/3, com o mouse e com o controle.
- [ ] O reroll grátis e o "Pular" (+10 de Luz) funcionam.
- [ ] Peguei a Borduna e vi o golpe giratório em volta do Guardião.
- [ ] Mudei a vida do Sapo no arquivo data/units/sapo.tres pelo Inspector e o jogo mudou sem mexer em código.
- [ ] Joguei da onda 1 até a 9 sem erro.
- [ ] Abri a versão Web no navegador seguindo os passos e o jogo rodou; FPS do benchmark Web (F9): ______

Dicas: no jogo, "rerolar" aparece como **Trocar ofertas** (loja) e **Trocar cartas** (cartas). A **Onça** é o cilindro roxo; o **Saci** é a cápsula roxa. O Morcego é a cápsula pequena que voa; os tiros dele são bolinhas lilás. Nas telas de cartas e de loja, no controle, use o direcional para mudar o foco e **A** para confirmar (1 / 2 / 3 também funcionam no teclado).

## Checklist manual da Etapa 3 (para o Diogo testar)

### Antes do checklist (no computador)
1. Faça antes os passos "Antes do checklist" das Etapas 1 e 2, mais abaixo (Godot 4.8 no Windows, projeto aberto e o `tools/benchmark.sh`).
2. Abra o projeto na Godot e clique em ▶ (**Executar projeto**). Não aperte F4 nem F5 durante o checklist (eles mudam o jogo).
3. Para o último item, siga o roteiro do arquivo `PLAYTEST.md` (3 partidas seguidas) e escreva as respostas nele.

### Checklist da Etapa 3 (1º playtest)
- [ ] A partida começa com 5 Sapos dourados em volta do Guardião.
- [ ] Nos primeiros 15 segundos a horda já cresceu.
- [ ] Os inimigos machucam os meus aliados e alguns aliados morrem.
- [ ] Quando tem aliado perto, o Guardião quase não perde vida (os aliados "se jogam na frente").
- [ ] Quando fico sozinho, o Guardião perde vida rápido.
- [ ] Com menos de 10 aliados o círculo fica vermelho e o Guardião fica mais rápido e forte.
- [ ] O número grande da Força da Legião aumenta e pulsa quando cresce.
- [ ] A câmera se afasta devagar conforme a horda cresce.
- [ ] Os inimigos ficam mais fortes com o tempo.
- [ ] Quando o Guardião morre aparece a tela de Derrota e "Tentar de novo" funciona.
- [ ] Joguei 3 partidas e respondi as perguntas do PLAYTEST.md.
- [ ] Veredito: com cubos, já é divertido? (sim / não / mais ou menos): ______

Dica: a Fúria começa **bloqueada**. O círculo fica dourado no começo, mesmo com só 5 aliados. Ela só pode ligar depois que a horda passar de 15 aliados pelo menos uma vez; aí, se cair para menos de 10, o círculo fica vermelho.

### Checklist extra (versão Web no celular)
- [ ] Baixei o zip, publiquei no itch.io como **Restricted** e o jogo abriu no navegador do celular.
- [ ] O joystick aparece à esquerda e move o Guardião; o botão redondo aparece à direita.
- [ ] O contador de FPS aparece no canto superior esquerdo. Anotei o FPS no começo e no meio da partida: ______ / ______
- [ ] No começo da partida o círculo é dourado (sem Fúria) e a Fúria só aparece depois de a horda passar de 15.
- [ ] Na tela de Derrota, tocar em "Tentar de novo" funciona.


## Checklist manual da Etapa 2 (ainda pendente, para o Diogo testar)

### Antes do checklist (no computador)
1. Faça antes os passos "Antes do checklist" da Etapa 1, mais abaixo (Godot 4.8 no Windows e o projeto aberto).
2. Peça ao Claude Code no computador para rodar `tools/benchmark.sh`. Ele abre uma janela por uns 35 segundos, com muitas unidades lutando, e fecha sozinha. No fim aparece `BENCHMARK OK` ou `BENCHMARK ABAIXO DA META`, com o FPS médio e o mínimo. Não mexa no computador enquanto ele roda.
3. Para o checklist, abra o projeto na Godot e aperte ▶ (Executar projeto).

### Checklist da Etapa 2
- [ ] Rodei o jogo e inimigos roxos (cubos/cápsulas) surgem nas bordas e vêm atrás do Guardião.
- [ ] O Guardião ataca sozinho o inimigo mais perto.
- [ ] Inimigos dentro do círculo ficam roxos com contorno dourado; fora dele, roxos com contorno cinza (mudou na Etapa 3).
- [ ] Inimigo derrotado DENTRO do círculo vira dourado e passa a lutar do meu lado.
- [ ] Inimigo derrotado FORA do círculo some e a Luz aumenta (F1 mostra).
- [ ] Com o tempo, a horda dourada cresce se eu fico perto da luta.
- [ ] As unidades não atravessam as pedras e os troncos e não ficam empilhadas no mesmo lugar.
- [ ] F4 cria 100 aliados e 100 inimigos e o jogo continua liso.
- [ ] Apertei F9 e a tela de benchmark rodou 30 segundos e mostrou o FPS.
- [ ] Anotei aqui o FPS médio e mínimo do benchmark: ______ / ______

## Checklist manual da Etapa 1 (ainda pendente, para o Diogo testar)

### Antes do checklist (uma vez só, no computador)
1. Entre em godotengine.org → **Download** → **Windows** e baixe a **Godot Engine 4.8 (Standard)**. Não pegue a versão ".NET". Se o site já mostrar uma versão mais nova, procure "4.8" em **Download → Archive**: tem que ser exatamente a 4.8 estável.
2. Descompacte o `.zip` numa pasta fácil, por exemplo `C:\Godot\`. Vão aparecer dois arquivos: `Godot_v4.8-stable_win64.exe` e `Godot_v4.8-stable_win64_console.exe`.
3. Baixe este projeto do GitHub (ou faça `git clone`) e abra a Godot com `Godot_v4.8-stable_win64.exe` → **Importar** → escolha o `project.godot` → **Abrir e editar**.
4. Instale os modelos de exportação: menu **Editor → Gerenciar Modelos de Exportação… → Baixar e Instalar**. Quando terminar, a janela mostra "4.8.stable" como instalado.
5. Avise o Claude Code no computador: ele grava o caminho da Godot do Windows em `tools/godot_path.txt`, roda `tools/validate.sh`, `tools/test.sh` e `tools/export.sh windows`.

### Checklist da Etapa 1
- [ ] Abri o projeto na Godot e não apareceu nenhum erro vermelho no painel "Saída".
- [ ] Cliquei no botão ▶ (Executar projeto), no canto superior direito do editor, e a arena escura apareceu com o Guardião (cápsula) no centro.
- [ ] O Guardião anda com WASD, com as setas e com o analógico esquerdo do controle, inclusive na diagonal.
- [ ] O Guardião não consegue sair da arena.
- [ ] A câmera segue o Guardião de cima, inclinada, sem tremer.
- [ ] O círculo dourado da Aura de Luz aparece no chão embaixo do Guardião.
- [ ] Dentro do jogo, F1 mostra/esconde o FPS e o tempo de frame.
- [ ] F3 aumenta a Luz em 100 (aparece no painel de debug ou na Saída).
- [ ] F5 liga/desliga a invencibilidade (aparece no painel de debug ou na Saída).
- [ ] Abri builds/windows/Folkhorde.exe direto pelo Windows e o jogo abriu igual ao editor.
- [ ] No terminal, o comando "git tag" mostra etapa-01.

Observação: o `.exe` normal (release) não tem as teclas de debug F1 a F5. Para testá-las fora do editor, use `tools/export.sh windows debug`.

## Versão Web: celular e benchmark (F9)

- **`meia-noite-web.zip`** (sem teclas de debug): para jogar no celular ou no computador. Foi enviado na conversa do app do Claude e não vai para o GitHub, porque o repositório é público.
- **Versão de debug**, para o benchmark (F9): não foi feita nesta etapa. Peça ao Claude: "gere o zip de debug". O comando é `tools/package_web.sh debug meia-noite-web-debug.zip`.

### Passo 1: atualizar a página do itch.io (pelo celular)
1. Na conversa com o Claude, toque no cartão **`meia-noite-web.zip`** → **Baixar** (no iPhone: **Salvar em Arquivos**). Não descompacte.
2. Entre em **itch.io** → menu → **Dashboard** → no projeto **Folkhorde (teste)**, toque em **Edit**. Se quiser, troque o **Title** para `Meia-Noite (teste)`.
3. Em **Uploads**, no arquivo antigo, toque no **X** (ou **Delete**).
4. Toque em **Upload files** e escolha o `meia-noite-web.zip`. Espere a barra terminar e marque **This file will be played in the browser**.
5. Confira que **Visibility & access** continua em **Restricted** e toque em **Save**.
6. Abra a página (**View page**) → **Run game**. **O que deve aparecer**: o menu inicial com o nome **Meia-Noite**, o quarto à noite, a Marionetista e a meia. Toque em **Jogar**, escolha a **Meia Comum** e toque em **Começar**.
7. Se ainda não tem a página, siga primeiro "Como publicar no itch.io (pelo celular)", logo abaixo, com este zip.

### Passo 2: benchmark Web (F9), num computador
1. No projeto **Folkhorde (debug)** do itch.io (criado na Etapa 4; se não existe, crie do mesmo jeito do passo a passo abaixo, com visibilidade **Restricted**), troque o arquivo pelo **`meia-noite-web-debug.zip`** (marque **This file will be played in the browser**).
2. No computador, abra essa página e clique em **Run game**. No menu inicial, clique em **Jogar**, escolha o guardião e espere a partida começar.
3. Aperte **F9**. **O que deve aparecer**: a arena inteira vista de longe, com muitas unidades lutando, e no alto à esquerda "[DEBUG] Benchmark: aquecendo..." e depois "medindo 30 s...".
4. Espere uns 35 segundos sem mexer. Aparece o resultado: **"FPS médio: …"**. Anote esse número (a meta é **45 ou mais**) e, se puder, tire um print do quadro todo e me mande.
5. Aperte **Espaço** (no celular, toque na tela). O jogo passa pelos **6 piores momentos**, 12 segundos cada, e mostra uma tabela com o FPS de cada um. Tire um print e me mande.
6. Aperte **Esc** para voltar ao jogo.

## Como publicar no itch.io (pelo celular)

O site do itch.io é em inglês. Os nomes dos botões abaixo estão do jeito que aparecem lá.
1. Abra o navegador do celular (Chrome ou Safari) e entre em **itch.io**. Se não tiver conta, toque em **Register** e crie uma; se tiver, toque em **Log in**.
2. Toque no menu (☰ ou na sua foto, no alto) → **Dashboard** → **Create new project**.
3. Preencha:
   - **Title**: `Folkhorde (teste)`.
   - **Kind of project**: escolha **HTML** (muito importante: é isso que faz o jogo abrir no navegador).
   - **Release status**: **Prototype** ou **In development**.
   - **Pricing**: **No payments**.
4. Em **Uploads**, toque em **Upload files**, escolha o zip que você baixou e espere a barra terminar.
5. Logo abaixo do arquivo enviado, marque **This file will be played in the browser**.
6. Em **Embed options**:
   - **Viewport dimensions**: `1280` × `720`.
   - Marque **Mobile friendly** e, em **Orientation**, escolha **Landscape** (deitado).
   - Marque **Fullscreen button**.
   - Deixe **SharedArrayBuffer support** **desmarcado** (o jogo não usa threads, não precisa).
7. Lá embaixo, em **Visibility & access**, escolha **Restricted** (só você e quem você autorizar vê a página). **Não escolha Public.**
8. Toque em **Save & view page**.
9. Toque em **Run game**, depois no botão de tela cheia (o quadradinho com setas), e **deite o celular**. Se aparecer tela preta, erro ou ficar travado no carregamento, tire um print e me mande.

## Benchmark (últimos resultados: Windows e, a partir da Etapa 4, Web)

**Windows: ainda não medido** (depende do PC do Diogo). Meta: FPS médio ≥ 60, mínimo ≥ 50, multidão ≤ 6 ms. Comandos: `tools/benchmark.sh` (luta normal) e `tools/benchmark.sh --all` (a normal e os 6 piores cenários, com tabela).

**Web de verdade: ainda não medido** (passo a passo em "Versão Web"; meta ≥ 45 FPS).

### Etapa Arsenal na nuvem (só os casos que as armas mudam)

| Cenário | Multidão, média (≤ 6 ms) | CPU de 1 quadro (≤ 8 ms) | Draw calls, pico (≤ 100) | Triângulos, Alta (≤ 370 mil) | Triângulos, Baixa (≤ 200 mil) |
|---|---|---|---|---|---|
| Luta normal, 1 arma | **3,6 ms** | 4,2 ms | não medido | não medido | não medido |
| Onda 14, 1 arma | não medido | não medido | 72 | 276 mil | não medido |
| Badaladas, 1 arma | não medido | não medido | 73 | 290 mil | não medido |
| Luta final, 6 armas no nível IV | **3,2 ms** | 4,7 ms | 98 | 331 mil | 169 mil |
| Luta final da General (150 aliados), 6 armas no nível IV | **3,6 ms** | 5,5 ms | **99** | **357 mil** | **180 mil** |

### Etapa Tema na nuvem: a luta normal e os 6 piores momentos

| Cenário | Multidão, média (≤ 6 ms) | Pior tick | CPU de 1 quadro (≤ 8 ms) | Draw calls (≤ 100) | Triângulos, Alta (≤ 400 mil) | Triângulos, Baixa (≤ 200 mil) |
|---|---|---|---|---|---|---|
| Luta normal (120 + 250) | **3,6 ms** | 5,8 ms | 4,1 ms | 54 | 360 mil | 133 mil |
| Onda 14: 2 elites, todos os tipos | **3,4 ms** | 5,7 ms | 3,9 ms | 56 | 353 mil | 132 mil |
| Fase 2 da Marionetista, 150 corpos no espelho | **3,9 ms** | 7,3 ms | 4,7 ms | **79** | **397 mil** | **173 mil** |
| Tesouradas em cadeia | **3,6 ms** | 10,6 ms | 4,1 ms | 64 | 370 mil | 136 mil |
| Os seis Grandes Shows juntos | **3,7 ms** | 7,2 ms | 4,4 ms | 55 | 386 mil | 155 mil |
| Lua Cheia + Fogo-Fátuo (nomes internos) | **3,6 ms** | 7,3 ms | 4,2 ms | 54 | 392 mil | 142 mil |
| Replay do melhor momento | **3,4 ms** | 6,5 ms | 2,6 ms | 59 | 355 mil | 130 mil |

- **O pico fica a 3 mil triângulos do limite da Alta**, na luta final. Qualquer enfeite novo ali precisa tirar outro.
- Tempos medidos sem janela, com a máquina livre, 8 s por cenário; draw calls e triângulos, na janela virtual, 12 s por cenário.
- **FPS no Windows, na Web e no celular: pendente**, só vale nos aparelhos do Diogo.

### Etapa de Escolhas na nuvem: a luta normal e os 6 piores momentos

| Cenário | Multidão, média (≤ 6 ms) | Pior tick | CPU de 1 quadro (≤ 8 ms) | Draw calls (≤ 100) | Triângulos, Alta (≤ 400 mil) | Triângulos, Baixa (≤ 200 mil) |
|---|---|---|---|---|---|---|
| Luta normal (120 + 250) | **2,0 ms** | 3,4 ms | 2,2 ms | 52 | 365 mil | 121 mil |
| Onda 14: 2 elites, todos os tipos | **2,0 ms** | 3,8 ms | 2,2 ms | 54 | 361 mil | 120 mil |
| Fase 2 da Cuca, 150 corpos no espelho | **2,2 ms** | 4,2 ms | 2,6 ms | **78** | 388 mil | **145 mil** |
| Purificações em cadeia | **1,9 ms** | 2,3 ms | 2,1 ms | 63 | 361 mil | 123 mil |
| As seis Oferendas juntas | **2,1 ms** | 4,5 ms | 2,5 ms | 55 | **393 mil** | **145 mil** |
| Lua Cheia + Fogo-Fátuo | **2,0 ms** | 3,4 ms | 2,3 ms | 52 | 381 mil | 124 mil |
| Replay do melhor momento | **1,9 ms** | 3,4 ms | 1,5 ms | 57 | 356 mil | 118 mil |

- **O pico é o mesmo da Etapa Visual** (393 mil na Alta, 145 mil na Baixa). Alguns cenários mais leves subiram até 33 mil triângulos, ainda abaixo desse pico: a medição foi mais longa (20 s) e as armas têm golpes maiores.
- **Tempos menores que na etapa anterior** (eram 3,5 a 4,1 ms) não provam otimização: a máquina da nuvem varia de um dia para o outro.
- Tempos medidos sem janela e com a máquina livre; draw calls e triângulos, na janela virtual.
- **FPS no Windows, na Web e no celular: pendente**, só vale nos aparelhos do Diogo.

### Etapa Visual na nuvem: a luta normal e os 6 piores momentos

| Cenário | Multidão, média (≤ 6 ms) | Pior tick | CPU de 1 quadro (≤ 8 ms) | Draw calls (≤ 100) | Triângulos, Alta (≤ 400 mil) | Triângulos, Baixa (≤ 200 mil) |
|---|---|---|---|---|---|---|
| Luta normal (120 + 250) | **4,1 ms** | 7,4 ms | 4,5 ms | 52 | 337 mil | 116 mil |
| Onda 14: 2 elites, todos os tipos | **3,9 ms** | 6,0 ms | 4,3 ms | 54 | 328 mil | 111 mil |
| Fase 2 da Cuca, 150 corpos no espelho | **4,1 ms** | 6,7 ms | 4,8 ms | **78** | 383 mil | 143 mil |
| Purificações em cadeia | **3,7 ms** | 5,8 ms | 4,1 ms | 62 | 354 mil | 118 mil |
| As seis Oferendas juntas | **3,5 ms** | 8,0 ms | 4,0 ms | 55 | **393 mil** | **145 mil** |
| Lua Cheia + Fogo-Fátuo | **3,7 ms** | 7,0 ms | 4,2 ms | 52 | 359 mil | 125 mil |
| Replay do melhor momento | **3,8 ms** | 6,0 ms | 2,8 ms | 54 | 337 mil | 116 mil |

- **Nenhum cenário passa do orçamento.** O das seis Oferendas fica a 7 mil triângulos do limite; ele junta as seis de propósito, o que não acontece numa partida.
- **A multidão mediu de 3,5 a 4,1 ms**, contra 2,8 a 4,2 ms na Etapa 11. A simulação é a mesma; a máquina da nuvem varia de um dia para o outro.
- **Tempos** medidos sem janela, com a máquina livre, 12 s por cenário; **draw calls e triângulos** são picos na janela virtual, com medição mais longa nos dois cenários mais pesados.
- **Web** (Chromium da nuvem, sem placa de vídeo): os 7 cenários rodam até o fim, sem erros. Multidão de 6,4 a 7,5 ms e CPU de um quadro de 7,6 a 9,7 ms, com o processador dividido com o desenho por software (na Etapa 11, 6,2 a 7,3 ms e 4,5 a 8,9 ms). O FPS de lá (3) não vale.
- **FPS no Windows, na Web e no celular: pendente**, só vale nos aparelhos do Diogo. É o número mais importante desta etapa, porque o chão pintado, a água e a névoa dão trabalho à placa de vídeo, e isso a nuvem não mede.

### Etapa 11 na nuvem: a luta normal e os 6 piores momentos

| Cenário | Multidão, média (≤ 6 ms) | Pior tick | CPU de 1 quadro (≤ 8 ms) | Draw calls (≤ 100) | Triângulos, Alta (≤ 400 mil) | Triângulos, Baixa (≤ 200 mil) |
|---|---|---|---|---|---|---|
| Luta normal (120 + 250) | **3,2 ms** | 6,6 ms | 3,5 ms | 39 | 343 mil | 112 mil |
| Onda 14: 2 elites, todos os tipos | **3,2 ms** | 5,7 ms | 3,6 ms | 41 | 340 mil | 109 mil |
| Fase 2 da Cuca, 150 corpos no espelho | **3,1 ms** | 5,0 ms | 3,6 ms | **64** | 358 mil | 129 mil |
| Purificações em cadeia (27 ondas, 517 conversões) | **3,1 ms** | 5,6 ms | 3,4 ms | 43 | 355 mil | 112 mil |
| As seis Oferendas juntas | **3,7 a 4,2 ms** | 9,8 ms (*) | 4,2 ms | 40 | **374 mil** | **136 mil** |
| Lua Cheia + Fogo-Fátuo (443 explosões) | **3,1 ms** | 9,2 ms | 3,5 ms | 39 | 366 mil | 118 mil |
| Replay do melhor momento | **2,8 ms** | 4,8 ms | 2,1 ms | 42 | 332 mil | 110 mil |

(*) Uma das quatro medições teve um tick isolado de 18 ms, que não se repetiu; as outras três deram de 8,5 a 9,8 ms. Um quadro de 60 FPS dura 16,7 ms.

- **Nenhum cenário passa do orçamento**, então não precisei cortar limites nem efeitos, nem na Web.
- **Tempos** medidos sem janela, com a máquina livre; **draw calls e triângulos**, na janela virtual.
- **Web** (Chromium da nuvem, sem placa de vídeo, F9 e depois Espaço): os 7 cenários rodam até o fim, sem erros. Multidão de 6,2 a 7,3 ms e CPU de um quadro de 4,5 a 8,9 ms, com o processador dividido com o desenho por software. O FPS de lá (4 a 7) não vale.
- **FPS mínimo por cenário no Windows e na Web: pendente**, só vale nos aparelhos do Diogo. O F9 seguido de Espaço mostra a tabela pronta.

### Etapa 10 na nuvem, com áudio (120 aliados + 250 inimigos, 30 s)

| Medida | Limite | Normal | **Batalha final** (`--final`) | Qualidade Baixa |
|---|---|---|---|---|
| Multidão (simulação + buffer), média | ≤ 6 ms | **2,51 ms** | **2,53 ms** | 2,34 ms |
| Custo real de 1 quadro (1 tick + 1 `_process`) | — | 2,71 ms | 2,99 ms | 2,58 ms |
| Monitor "CPU por quadro" da Godot | ≤ 8 ms | **3,55 ms** | — | — |
| Draw calls (máximo) | ≤ 100 | **41** | **68** | 36 |
| Triângulos (pico) | ≤ 400 mil (Baixa: 200 mil) | **353 mil** | **393 mil** | **115 mil** |

O servidor da nuvem está mais rápido hoje do que na Etapa 9 (4,08 ms no mesmo teste). A queda **não** vem do código: não compare os tempos entre etapas, só com o limite.

### Etapa 9 na nuvem (120 aliados + 250 inimigos, 30 s)

| Medida | Limite | Normal | Purificação a cada 2 s | **Batalha final** (`--final`) | Com o replay (`--replay`) |
|---|---|---|---|---|---|
| Multidão (simulação + buffer), média | ≤ 6 ms | **4,08 ms** | 3,71 ms | **3,99 ms** | 3,78 ms |
| Multidão, p50 / p90 / p99 | — | 4,07 / 5,04 / 5,75 ms | 3,58 / 4,75 / 5,58 ms | 3,77 / 5,13 / 5,78 ms | 3,68 / 4,81 / 5,52 ms |
| Custo real de 1 quadro (1 tick + 1 `_process`) | — | 4,40 ms | 4,02 ms | 4,56 ms | 2,62 ms |
| Monitor "CPU por quadro" da Godot | ≤ 8 ms | **6,50 ms** | 6,91 ms | **7,19 ms** | 5,75 ms |
| Draw calls, Alta (máximo) | ≤ 100 | **39** | — | **65** | 42 |
| Triângulos, **Alta** (pico) | ≤ 400 mil | **345 mil** | — | **370 mil** | 351 mil |
| Triângulos, **Baixa** (pico) | ≤ 200 mil | **112 mil** | — | **133 mil** | — |

- A batalha final é a fase 2 da Cuca, com **150 corpos** do exército espelho e uma Oferenda a cada 2 s.
- **Replay:** gravar custa 0,6 ms, 10 vezes por segundo, e usa 0,4 MB. Na tela de resultado, passar o replay custa 0,9 ms por quadro, com até 40 draw calls e 171 mil triângulos. Há um pico isolado de 28 ms quando a tela abre.
- **Por que a multidão parece mais lenta que na Etapa 8 (3,28 ms):** o servidor da nuvem está mais lento hoje. Rodei as duas versões lado a lado, duas vezes: a da Etapa 8 deu 3,84 e 3,89 ms; a atual, 4,11 e 3,90 ms. A diferença do código fica em torno de 4%.
- Tempos medidos sem janela; draw calls e triângulos, na janela virtual (sem placa de vídeo).
- **FPS no PC e no celular:** só valem medidos nos aparelhos do Diogo.

### Etapa 8 na nuvem (120 aliados + 250 inimigos, 30 s)

| Medida | Limite | Normal | Purificação a cada 2 s | **Batalha final** (`--final`) |
|---|---|---|---|---|
| Multidão (simulação + buffer), média | ≤ 6 ms | **3,28 ms** | 3,17 ms | **3,36 ms** |
| Multidão, p50 / p90 / p99 | — | 3,18 / 4,20 / 5,09 ms | 3,04 / 4,08 / 5,38 ms | 3,23 / 4,27 / 5,59 ms |
| Custo real de 1 quadro (1 tick + 1 `_process`) | — | 3,58 ms | 3,48 ms | 3,90 ms |
| Monitor "CPU por quadro" da Godot | ≤ 8 ms | **6,38 ms** | 6,27 ms | **6,72 ms** |
| Draw calls, Alta (máximo) | ≤ 100 | **39** | — | **67** |
| Triângulos, **Alta** (pico) | ≤ 400 mil | **350 mil** | — | **377 mil** |
| Triângulos, **Baixa** (pico) | ≤ 200 mil | **114 mil** | — | **134 mil** |

- Tempos medidos sem janela; draw calls e triângulos, na janela virtual (sem placa de vídeo).
- Houve um pico isolado de 18,6 ms em um dos 1.800 ticks da luta normal; nas outras duas medidas, o pior foi de 7,0 e 7,8 ms.
- **FPS no PC e no celular:** só valem medidos nos aparelhos do Diogo.

### Etapa 7 na nuvem, depois da arte (120 aliados + 250 inimigos, 30 s)

| Medida | Limite | **Normal** | Antes da arte | Purificação a cada 2 s | **Batalha final** (`--final`) | Antes da arte |
|---|---|---|---|---|---|---|
| Multidão (simulação + buffer), média | ≤ 6 ms | **3,10 ms** | 3,27 ms | 2,90 ms | **3,23 ms** | 3,44 ms |
| Multidão, p50 / p90 / p99 | — | 3,07 / 4,04 / 4,85 ms | 3,19 / 4,33 / 5,96 ms | 2,74 / 3,82 / 4,94 ms | 3,17 / 4,18 / 5,49 ms | 3,36 / 4,49 / 6,44 ms |
| Custo real de 1 quadro (1 tick + 1 `_process`) | — | **3,44 ms** | 3,60 ms | 3,24 ms | **3,85 ms** | 4,03 ms |
| Monitor "CPU por quadro" da Godot | ≤ 8 ms | **6,51 ms** | 7,75 ms | 6,34 ms | **7,31 ms** | 8,00 ms |
| Draw calls (janela virtual) | ≤ 100 | **38** (máx. 38) | 38 (máx. 41) | — | **57** (máx. 62) | 65 (máx. 87) |
| Triângulos (janela virtual) | ≤ 500 mil | **426 mil** (máx. 440 mil) | 81 mil | — | **453 mil** (máx. 492 mil) | 89 mil (máx. 101 mil) |
| Desenho por software, 1 quadro (só para comparar) | — | 125 ms | 41 ms | — | 139 ms | 43 ms |

- A CPU não subiu com a arte. A diferença para menos é variação entre execuções, não otimização.
- **Sem contorno** (`--no-outline`): 32 draw calls, 252 mil triângulos, 116 ms de desenho por software.
- O `tools/benchmark.sh` reprova pela **média**; os picos ficam nesta tabela para o coordenador ver.
- **Web** (F9 no Chromium da nuvem, sem placa de vídeo): multidão 5,2 ms, custo real de um quadro 5,9 ms, 38 draw calls, 413 mil triângulos, sem erros. FPS 3 (era 9 na Etapa 6): é desenho por software e não vale como resultado, mas confirma que o desenho ficou mais pesado.

### Etapa 6 na nuvem (120 aliados + 250 inimigos, 30 s)

| Medida | Limite | Normal | Purificação a cada 2 s | **Batalha final** (`--final`) | Etapa 5 (normal) |
|---|---|---|---|---|---|
| Multidão (simulação + buffer), média | ≤ 6 ms | **3,27 ms** | 3,07 ms | **3,44 ms** | 2,94 ms |
| Multidão, p50 / p90 / p99 | — | 3,19 / 4,33 / 5,96 ms | 2,95 / 4,08 / 5,88 ms | 3,36 / 4,49 / 6,44 ms | 2,90 / 3,81 / 4,67 ms |
| Custo real de 1 quadro (1 tick + 1 `_process`) | — | **3,60 ms** | 3,37 ms | **4,03 ms** | 3,18 ms |
| Monitor "CPU por quadro" da Godot | ≤ 8 ms | **7,75 ms** | 7,73 ms | **8,00 ms** | 6,71 ms |
| Draw calls (janela virtual) | ≤ 100 | **38** (máx. 41) | — | **65** (máx. 87) | 33 |
| Triângulos (janela virtual) | ≤ 500 mil | **81 mil** | — | **89 mil** (máx. 101 mil) | 96 mil |

- **Batalha final** = Cuca viva, 150 corpos do exército espelho dentro dos 250 inimigos e as seis Oferendas em rodízio, uma a cada 2 s. É mais pesado que o jogo real, em que a Oferenda tem recarga de 25 s.
- **A CPU do monitor está encostada no limite** (7,995 ms na batalha final). Esse monitor mostra o pior quadro de cada segundo; o custo médio de um quadro é 4,0 ms. Não há folga para crescer nesse número, então a Etapa 7 não pode somar trabalho por quadro na CPU.
- **Web** (F9 no Chromium da nuvem, sem placa de vídeo): multidão 5,0 ms, custo real de um quadro 5,7 ms, 38 draw calls, sem erros. O FPS de lá (9) não vale.

### Etapa 5 na nuvem (120 aliados + 250 inimigos, 30 s, todos os efeitos ligados)

| Medida | Limite | Normal | Com purificação a cada 2 s | Etapa 4 (antes) |
|---|---|---|---|---|
| Multidão (simulação + buffer), média | ≤ 6 ms | **2,94 ms** | **2,56 ms** | 4,24 ms |
| Multidão, percentis p50 / p90 / p99 | — | 2,90 / 3,81 / 4,67 ms | 2,46 / 3,41 / 4,37 ms | — |
| Custo real de 1 quadro (1 tick + 1 `_process`) | — | **3,18 ms** | **2,81 ms** | 3,8–4,3 ms |
| Monitor "CPU por quadro" da Godot | ≤ 8 ms | **6,71 ms** | **5,68 ms** | 7,73 ms |
| Draw calls (janela virtual) | ≤ 100 | **33** (máx. 36) | **34** (máx. 38) | 30 |
| Triângulos (janela virtual) | ≤ 500 mil | **96 mil** (máx. 98 mil) | **93 mil** (máx. 96 mil) | 87 mil |

- **Durante a purificação** (no segundo depois de cada uma das 13 ondas forçadas, 325 conversões no total): FPS mínimo **145** sem janela (o mesmo de fora do efeito; sem janela a Godot limita o ritmo do laço), multidão 2,46 ms em média e 6,6 ms no pior tick, pior quadro 13,7 ms. Na janela virtual (desenho por software, o FPS não vale): 21 FPS mínimo durante o efeito contra 20 fora dele. Ou seja, **o efeito não derruba o FPS**. O FPS mínimo de verdade durante o efeito só o PC e o navegador medem (o `--purify` mostra na linha `PERF purification`).
- A multidão ficou **mais rápida que na Etapa 4** (2,9 contra 4,2 ms), mesmo com elites, chefe e efeitos, por causa da otimização da seção 1.
- Os draw calls subiram de 30 para 33–38 (partículas, números de dano, barras de elite, telegrafia do salto): bem abaixo de 100.
- Todas as execuções estão em `benchmark/history.csv` (a coluna `machine` termina em `-purify` nas execuções com purificação forçada).

### Orçamento de desempenho do coordenador na Etapa 4 (para comparar)

| Medida | Limite | Medido na Etapa 4 |
|---|---|---|
| CPU por quadro (processo + física) | ≤ 8 ms | 7,73 ms (sem janela) |
| Draw calls | ≤ 100 | 30 (máximo 31) |
| Triângulos | ≤ 500 mil | 87 mil (máximo 88,5 mil) |
| Multidão (simulação + buffer) | ≤ 6 ms | 4,24 ms (sem janela) / 4,26 ms (janela virtual) |

- **Como ler a CPU**: a Godot atualiza esses monitores uma vez por segundo, com o maior valor daquele segundo, então a média é "do pior quadro de cada segundo" (é pessimista). Na janela virtual a CPU inclui o desenho feito por software (sem placa de vídeo), então **a CPU que vale é a do modo sem janela**. Já draw calls e triângulos só existem com janela (sem janela dão 0), então valem os da janela virtual.

### Tabela completa (nuvem)

| Etapa | Commit | Modo | Multidão (média) | Simulação | Buffer | Pico | CPU | Draw calls | Triângulos | FPS (não vale) |
|---|---|---|---|---|---|---|---|---|---|---|
| 5 | `6b339c8`+ | Sem janela (`--headless`) | **2,94 ms** | 2,80 ms | 0,14 ms | 10,3 ms | **6,71 ms** | — | — | — |
| 5 | `6b339c8`+ | Sem janela, purificação a cada 2 s | **2,56 ms** | 2,42 ms | 0,15 ms | 6,7 ms | **5,68 ms** | — | — | — |
| 5 | `6b339c8`+ | Janela virtual (`--sim-only`) | **2,70 ms** | 2,57 ms | 0,13 ms | 5,6 ms | (53 ms, não vale) | **33** | **95.786** | 25,8 médio / 19 mínimo |
| 5 | `6b339c8`+ | Janela virtual, purificação a cada 2 s | **2,47 ms** | 2,34 ms | 0,13 ms | 7,1 ms | (49 ms, não vale) | **34** | **93.312** | 24,1 médio / 20 mínimo |
| 4 | `8c55b4d`+ | Sem janela (`--headless`) | 4,24 ms | 4,10 ms | 0,14 ms | 14,0 ms | 7,73 ms | — | — | — |
| 4 | `8c55b4d`+ | Janela virtual (`--sim-only`, Xvfb + llvmpipe) | 4,26 ms | 4,12 ms | 0,13 ms | 10,5 ms | (55 ms, não vale) | 30 | 87.163 | 22,5 médio / 15 mínimo |
| 4 | `8c55b4d`+ | **Web**, F9 no Chromium da nuvem (SwiftShader) | 5,46 ms | 5,30 ms | 0,16 ms | 8,5 ms | (17 ms, não vale) | 30 | 87.119 | 11,1 médio / 9 mínimo |
| 3 | `6abca1e` | Sem janela (`--headless`) | 2,98 ms | 2,88 ms | 0,10 ms | 9,3 ms | — | — | — | — |
| 3 | `6abca1e` | Janela virtual (`--sim-only`) | 2,91 ms | 2,82 ms | 0,10 ms | 7,4 ms | — | — | — | 33,3 / 31 |
| 2 | `e936037` | Sem janela (`--headless`) | 3,70 ms | 3,57 ms | 0,13 ms | 16,9 ms | — | — | — | — |

(`6b339c8`+ = o código desta etapa antes do commit final; `8c55b4d`+ = o da Etapa 4.)

## O que falta / pendências

1. **Jogar a versão nova com som** (checklist da Parte 1 e da Etapa Personagens e Arsenal), com atenção ao FPS, à música e aos textos da loja no celular.
2. **3º playtest** com pelo menos 2 pessoas novas (`PLAYTEST.md`) e os checklists das Etapas 6 a 11, sem teclas de debug.
3. **Benchmark no PC do Diogo**, com janela: `tools/benchmark.sh`, `tools/benchmark.sh --all` e `tools/benchmark.sh --all --quality=low`.
4. **FPS da versão Web (F9, depois Espaço)** no celular e no computador, com o zip de debug.
5. Checklists das Etapas 1 a 5 e as pendências da Etapa 1 (Godot no Windows, `tools/godot_path.txt`, modelos de exportação, `Folkhorde.exe`, controle).
6. **Tags**: nenhuma criada, por ordem do coordenador.
7. **Branch**: o trabalho continua em `claude/gifted-edison-3xhh12` (o GitHub ainda não tem `main`). A `claude/eager-ptolemy-c5osbw` é a reserva.
8. **Ouvir a música de verdade**: na nuvem não há caixa de som; conferi volume, repetição e ausência de estalos por medição.

## Problemas conhecidos

- **De Bebê vence demais (72%)** e **costurar não dá vantagem**, medido na prova da Parte 3B.
- **Os caçadores inimigos são vermelhos, como o carrinho aliado.** O contorno e os fios roxos separam os dois; confira no celular.
- **O equilíbrio foi medido só com robôs.** Uma pessoa lê os avisos de outro jeito; o 3º playtest decide os ajustes finos.
- **O robô nunca erra por distração, mas também não planeja.** As vitórias dele dizem se a dificuldade é justa, não se é divertida.
- **Limpar os dados do navegador apaga o save da versão Web**, como em qualquer jogo de navegador.
- **O Desafio Diário usa a data do aparelho.** Quem muda o relógio joga o desafio de outro dia. Só importa se um dia houver ranking online (versão Steam).
- **O mesmo código abre a mesma partida enquanto os dois jogadores tiverem a mesma versão do jogo.** Os códigos anotados antes da Etapa de Escolhas abrem partidas diferentes agora, porque a loja e o equilíbrio mudaram.
- **Com `--fixed-fps`, o robô repete a mesma luta, do começo ao fim** (desde a Etapa Visual). No jogo de verdade, ondas, cartas e ofertas são iguais, mas a luta depende do jogador e da velocidade da máquina.
- **Desempenho no celular continua o maior risco**: o número de verdade é o F9 no aparelho. Os triângulos ficam no limite de antes, mas o chão pintado, a névoa e o riacho dão mais trabalho à placa de vídeo, e isso a nuvem não mede.
- **Na horda cheia, Morcegos e Mulas ainda têm cores parecidas** (marrom e laranja): a forma ajuda a separar, a cor nem tanto.
- **Dois caminhos ficaram fora da meta da Noite 1 por uma partida:** Armas (62%) e Oferenda (28%). A meta era de 30% a 60%.
- **Jaci em Fogo e Controle:** as armas fazem 48% do dano, abaixo dos 60% a 70% pedidos. No caminho das Armas são 81%; no total dela, 59%.
- **As Noites 2, 3 e 4 têm dificuldade parecida** na amostra pequena que medi (42%, 33% e 42% de vitórias).
- **Fechamento raro do jogo:** durante os ajustes, 2 de cerca de 560 partidas do robô fecharam no meio. Em uma delas, o registro aponta para o misturador de áudio da própria Godot; a outra não deixou registro. Não consegui repetir de propósito. Reduzi o que podia (a música só mexe no volume quando ele muda), e nas 760 partidas seguintes das provas não aconteceu. Se o jogo fechar com você, anote a onda e o que acontecia.
- Na nuvem, a janela virtual não tem placa de vídeo nem de som; o FPS daqui não vale.


## Avaliação de cortes (a partir da Etapa 4, seção 13; só recomendar, nunca cortar sozinho)

Continuam cortados só os **Dons Tribais** e as **evoluções de tribo** (decisão do coordenador na Etapa 8). O resto da ordem de cortes entrou no jogo. Não recomendo mais nenhum corte: com as funcionalidades congeladas, o tempo que sobra vai para áudio, menus e equilíbrio.

## Próximos passos

0. Diogo e coordenador: decidir se a De Bebê e a costura ganham mais um ajuste antes da Etapa 12.
1. Diogo: jogar uma partida com cada meia e seguir o checklist da Parte 3B.
2. Diogo: playtest com pessoas novas (`PLAYTEST.md`) e FPS no computador e no celular.
3. Diogo: pedir a Etapa 12 quando aprovar a Parte 3B.

## Decisões e desvios do documento de design (com motivo)

Etapa Arsenal (2026-12-25; o motivo geral é manter o dano por segundo antigo contando o efeito novo):

- **Dano no nível IV:** Agulha 30 → 25, mais 35% quando a linha aperta. Estilingue 35 → 28, com 3 quiques de 20%. Alfineteiro 13 → 11,5, com o estouro. Régua, do I ao IV: 24, 32, 43 e 56 → 22, 30, 40 e 44, com 15% no choque entre inimigos. Tambor 58 → 53, com 30% no pulo da turma.
- **Cabide no nível IV:** dano 50 → 40 e intervalo 2 s → 2,9 s, porque agora dá duas voltas. Em todos os níveis ficou mais largo e mais rápido, e a volta é estreita perto da meia, para acertar na ida e na volta.
- **Tesoura e Agulha** alcançam um pouco mais (0,25 m e 0,1 m), para compensar o tempo do golpe.
- **Corneta no nível IV** devolve os tiros com 130% do dano. **Tesoura no nível IV** corta quem tem menos de 15% da vida, menos chefes.
- **Crescimento das famílias, por conta minha:** Alfaiataria ganha metade do Crítico (até +40%), Arremesso metade do Alcance (até +40%), Barulho 2% a cada 10 aliados (até +30%), Bagunça 40% dos Efeitos (até +40%). A Vela fica fora, porque o fogo já cresce com Efeitos.
- **Tambor sem turma (Furada):** o chão bate de novo no lugar do pulo.
- **"Um por Todos":** usei "de dano seu e da turma", e não só "da turma", porque o bônus também vale para as armas.
- **Barra "Outros"** no dano por arma: sem ela, as porcentagens não somariam 100%.

Etapa 1:


1. **Godot 4.8 estável** (`4.8.stable.official.6b1d9928d`): era a versão estável mais nova publicada no GitHub oficial em 2026-12-21. Atende ao mínimo 4.3.
2. **Avisos do GDScript elevados a Erro**: a Godot 4.8 não escreve os avisos do GDScript no terminal, só os erros, e sai com código 0 mesmo com erro de script. Então, além de `untyped_declaration`, todo aviso que vem ligado por padrão foi elevado a **Erro**. Assim o `validate.sh` consegue de fato garantir "zero avisos" (testei: ele falha com uma variável não usada e com um `push_warning`). Um teste confere que nenhum aviso ficou no nível "Aviso".
3. **`validate.sh` carrega todos os scripts e recursos** (`tools/check_project.gd`), não só os da cena principal. Ele também procura `ERROR`/`WARNING` na saída, porque o código de saída da Godot não basta.
4. **Interpolação de física ligada** (`physics/common/physics_interpolation`): deixa o movimento suave em monitores de 120/144 Hz com física a 60 Hz. A câmera se move no `_process` usando a posição interpolada. **Atenção na Etapa 2**: o `CrowdManager` precisa levar isso em conta ao escrever o `MultiMesh.buffer` (por exemplo, desligar a interpolação no `MultiMeshInstance3D` e atualizar a cada frame).
5. **Valores provisórios do Guardião**: velocidade 6 m/s, aceleração 40 m/s², desaceleração 50 m/s², giro 14 rad/s, raio do corpo 0,45 m. HP 30 e aura 4,0 m vieram do prompt. Os outros números não estavam no prompt e o documento de design não estava disponível; todos ficam no `ibere.tres` para ajustar no Inspector.
6. **Escolhas no controle**: `choice_1/2/3` = direcional esquerda/cima/direita, para cumprir "toda ação com teclado e controle". Na Etapa 4, a tela de cartas vai usar foco + A; revisar lá se o direcional deve só mover o foco.
7. **Teclas pela posição física**: funcionam igual em teclado ABNT2 e americano.
8. **Guardião flutuante** (`CharacterBody3D` em modo *floating*, sem gravidade, sempre em y = 0): o jogo é plano visto de cima, e o limite da arena é garantido por paredes invisíveis e também por um limite no código.
9. **Mureta visível na borda** (0,25 m): só visual, para mostrar onde a arena acaba. A colisão continua nas paredes invisíveis.
10. **Troncos são caixas compridas** e pedras são cilindros de 7 lados, mas a colisão de todos é um círculo (como a Etapa 2 vai usar).
11. **A Godot apaga do `project.godot` as configurações que estão no valor padrão** (física 60 Hz e renderizador Web, que já é Compatibility). Os valores valem do mesmo jeito, e os testes confirmam os dois.
12. **Arquivos `.translation` fora do Git**: a Godot os gera a partir do `strings.csv` na importação.
13. **Build release sem teclas de debug**: `tools/export.sh windows` gera release, e `tools/export.sh windows debug` gera debug com F1 a F9 (necessário para o benchmark Web pelo F9 na Etapa 4).
14. **Branch `claude/eager-ptolemy-c5osbw` em vez de `main`**: o `CLAUDE.md` diz para trabalhar na `main`, mas a sessão na nuvem só tem permissão de push nessa branch, e o repositório no GitHub estava vazio. Conflito registrado. Proposta: abrir um Pull Request dessa branch para criar a `main` quando o Diogo aprovar.
15. **Prompts das etapas e `LEIA-ME.md` copiados para `docs/prompts/`**, para as próximas sessões na nuvem lerem direto do repositório.
16. **Correção do coordenador aplicada**: Etapa 1 feita na nuvem, sem tela; exportação Windows, teste de controle e checklist ficam pendentes; tag `etapa-01` não criada.


Etapa 2 (o documento de design não estava disponível; os números abaixo saíram do prompt ou foram escolhidos por mim, e estão todos nos `.tres` para ajustar no Inspector):

17. **Velocidades** (conferido na Etapa 3: o documento não dá número, mantido): escala que escolhi: lenta 2,0, média 3,5, alta 5,0, muito alta 7,0 m/s (o Guardião anda a 6,0). Sapo = média (3,5); morcego = muito alta (7,0).
18. **(Substituído na Etapa 3: o documento diz onda 1.)** Morcego com `first_wave = 2` e sapo com `first_wave = 1`. O spawner provisório usa os dois desde o início (pesos 70% / 30%); o campo vale a partir das ondas da Etapa 4.
19. **Interpolação**: a da própria Godot no `MultiMesh` (o buffer é escrito uma vez por tick de física), em vez de calcular posições interpoladas no script a cada frame. Fica mais barato e conferido na prática (26 contra 10 mudanças de posição em 12 ticks).
20. **Direção das unidades no shader**: a rotação vem dos dados da instância (`INSTANCE_CUSTOM.zw`), e a matriz da instância leva só posição e tamanho. Assim a escrita do buffer fica barata.
21. **Vagas fixas no desenho**: cada tipo tem um `MultiMesh` com 400 vagas (120 + 250 + 30 de folga); vaga livre fica com tamanho zero, e `visible_instance_count` vai até a vaga mais alta em uso.
22. **`enemy_killed` também é avisado quando o inimigo é convertido** (com `inside_aura = true`), porque o sinal já tem esse parâmetro; `unit_converted` vem logo depois.
23. **Aliados provisórios**: sem formação ainda; ficam num anel de 1,5 a 4 m em volta do Guardião e atacam inimigos a até 4,5 m do Guardião (procuram até 6 m). Primeiro testei um anel de 2,5 a 5,5 m e caça até 10 m: as lutas aconteciam fora da aura e a horda parava em ~28 aliados. Com os valores atuais, parado no meio, chegam a 65 aliados em 60 s.
24. **Inimigos miram o mais perto entre o Guardião e os aliados.**
25. **O Guardião empurra as unidades** (ninguém fica dentro dele); voadores passam por cima de pedras e troncos e só se separam de outros voadores.
26. **Separação**: olha as 2×2 células mais próximas, no máximo 10 vizinhos encostados e 32 unidades olhadas (limite de custo quando a multidão se aperta).
27. **Luz**: 1 a 3 por inimigo morto fora da aura, direto no contador (as moedas no chão são da Etapa 4); +5 quando o limite de aliados está cheio. A Luz sorteada usa a RNG de combate.
28. **`despawn_unit`** (remover sem conversão, sem Luz e sem sinal) foi adicionado à API para limpeza e fim de partida.
29. **Benchmark**: Guardião invencível e parado, câmera fixa mostrando a arena inteira, semente fixa (20260202), unidades repostas a cada tick para manter 120 + 250. O tempo da multidão inclui a simulação e a escrita do buffer.
30. **`benchmark.sh` na nuvem**: `--sim-only` (só confere a multidão) e `--headless`; sem tela no Linux usa `xvfb-run` com áudio `Dummy`, e ignora a mensagem de V-Sync só nesse caso.
31. **(Substituído na Etapa 3, ver 35.)** Cores ajustadas pelas capturas: aliados (1; 0,72; 0,2) dourados; inimigo dentro da aura mistura 80% de dourado e pulsa; fora da aura, 85% sem cor (cinza).
32. **Correção do coordenador (Etapa 2) aplicada**: feito na nuvem; benchmark de FPS, decisão 3D/2D e tags `etapa-01`/`etapa-02` ficam para o PC; nenhuma tag criada.

Etapa 3:

33. **Documento de design conferido** (`docs/Folkhorde_Design_v3.1.md`): diferenças corrigidas e mantidas na tabela "Comparação com o documento de design", acima.
34. **Passiva do Iberê (Aura +1 m) já ligada**: o documento a dá como passiva fixa; ficou em `ibere.tres` (`passive_aura_bonus`). A aura do Iberê é 5 m (6 m na Fúria).
35. **Legibilidade (correção do coordenador)**: inimigo sempre roxo; dentro da aura, contorno dourado grosso pulsando + borda dourada (fresnel) + um pouco mais claro; fora da aura, contorno cinza fino e um pouco mais escuro; aliado dourado cheio, com brilho, sem contorno. O contorno é um segundo passe do mesmo material (casca invertida), sem nó por unidade. Conferido nas capturas, inclusive com 80 aliados + 87 inimigos misturados.
36. **Absorção**: o aliado **mais perto** do Guardião, a até 3 m, leva o golpe (aliado que já está morrendo no mesmo tick é ignorado). O golpe absorvido pisca o aliado por 0,3 s (flash no alfa da cor da instância).
37. **Golpes no Guardião no mesmo tick**: vale só o maior (vários inimigos batendo juntos não somam além da invencibilidade de 0,5 s).
38. **F5 mudou de sentido**: antes era "invencível"; agora o Guardião leva golpe normalmente, mas a vida não cai abaixo de 1, para dar para ver a barra e a absorção sem morrer.
39. **Fúria com histerese**: liga abaixo de 10 aliados, desliga só com 12 ou mais; troca de cor e tamanho em 0,5 s.
40. **Valores base para aliados**: inimigo convertido volta ao HP e ao dano do `UnitData`, sem o bônus da onda.
41. **Aliados atrasados correm 2,2×** a mais de 5 m do lugar deles (`crowd_config.tres`). Sem isso, andar pela arena deixava a horda para trás.
42. **Anel inicial fixo**: os 5 Sapos começam em posições iguais em volta do Guardião (não usa sorteio).
43. **Ondas provisórias no `spawner_stub`**: usa a duração e a tabela de inimigos vivos do documento; F2 pula a onda. O `WaveManager` da Etapa 4 substitui.
44. **O painel de debug (F1) começa escondido**, para o playtest ver só o HUD.
45. **A tela de Derrota pausa o jogo**; "Tentar de novo" recarrega a cena com uma semente nova.
46. **Correção do coordenador (Etapa 3) aplicada**: feito na nuvem; documento conferido; legibilidade conferida com capturas; nenhuma tag criada; parei antes da Etapa 4.
47. **Fúria bloqueada até 15 aliados (ajuste do coordenador, desvio do documento)**: o documento só diz "< 10 aliados". Agora ela fica disponível só depois que a horda chega a 15 aliados pelo menos uma vez na partida (`unlock_at_allies` em `fury_config.tres`). Uma vez desbloqueada, vale até o fim da partida; "Tentar de novo" começa bloqueada outra vez. Os testes antigos da histerese passaram a desbloquear antes.
48. **Controles de toque**: joystick "flutuante" (nasce onde o dedo encosta, na metade esquerda) em vez de fixo, porque é mais fácil de achar sem olhar. Eles usam `Input.action_press`/`action_release` nas ações do Input Map, então o código do jogo continua lendo só as ações (`CLAUDE.md` seção 12). Só soltam uma ação que eles mesmos apertaram.
49. **Interface 1,4× maior com tela de toque** (`content_scale_factor` da janela, editável no nó `TouchControls`), para os textos ficarem legíveis num celular deitado.
50. **FPS na tela também na versão release** (pedido do coordenador para o celular). Fica em `Settings.show_fps`; o menu de opções da Etapa 10 vai poder desligar.
51. **Zip da Web fora do Git**: o repositório no GitHub é público, e colocar o zip nele seria publicar o jogo. O zip foi enviado direto ao Diogo na conversa; `releases/*.zip` está no `.gitignore`.
52. **Versão do itch.io = release** (sem teclas de debug), porque no celular não há teclado; o benchmark F9 na Web fica para a Etapa 4, com uma build de debug.
53. **Correção do coordenador (teste no celular) aplicada**: Fúria, modelos de exportação 4.8, exportação Web sem threads, controles de toque, FPS na tela, zip e passo a passo do itch.io. Não publiquei nada e não comecei a Etapa 4.

Etapa 4:

54. **Arquivos provisórios substituídos e apagados** (todos criados por mim nas Etapas 2 e 3, e o prompt pede para trocar): `spawner_stub.gd`, `spawner_stub_data.gd`, `data/waves/spawner_stub.tres` (viraram o `WaveManager` com `WaveData`) e `guardian_auto_attack.gd` (virou a Zarabatana, no `WeaponSystem`).
55. **Ondas de chefe (5, 10 e 15)** rodam como ondas normais (40, 40 e 60 s), marcadas com `is_boss_wave` e `boss_id` nos `.tres`. A onda 10 pela fórmula daria 60 s; o prompt pede 40 s, e ficou 40.
56. **Elites, horda e maldição da Cuca**: elites (ondas 3, 7, 9 com 1; 12 e 14 com 2) e maldição (12–14) ficam marcadas nos dados, sem efeito até as etapas delas. A "horda" da onda 13 (dobro de inimigos por 15 s) e a abertura da onda 3 (25 Sapos) já funcionam, porque são só números de nascimento.
57. **Mistura de inimigos por onda** (o documento não dá porcentagens): ondas 1–3 Sapo/Morcego 70/30; 4–5 Sapo/Morcego/Onça 50/25/25; 6 em diante os 4 tipos 40/20/20/20.
58. **Fim de onda**: os inimigos que sobraram somem (sem Luz, sem conversão), os tiros somem e toda a Luz do chão vem para o Guardião antes da loja. Assim a loja abre com a Luz da onda inteira, e a próxima onda começa limpa.
59. **Fusão quando a horda está cheia** (`fusion_mode = WHEN_FULL`, padrão). O documento fala em "fusão automática"; o prompt diz "quando a horda estiver cheia, fundir o tipo mais numeroso". Segui o prompt. O modo `ALWAYS` (fundir assim que existirem 3 iguais) está pronto no `crowd_config.tres`.
60. **Veterano**: vida e dano × 2,5 por nível (nível 3 = × 6,25), tamanho +25% por nível, marcado no shader com 1 ou 2 faixas claras; nasce no ponto médio dos 3.
61. **Formações**: Escudo = anel de 1,5 a 2,5 m e caça até 4,5 m; Investida = cunha 4 m à frente, +20% de dano; Caçada = anel de 3 a 7 m e caça até 12 m. Os números são meus (o documento descreve, sem números) e ficam em `data/formations/`. O "usou Escudo" só conta depois de 3 s seguidos no Escudo após o destravamento, para não contar a formação padrão sozinha.
62. **Habilidades**: Sapo salta com dano ×1,5 (recarga 3 s); bote da Onça a 15 m/s; redemoinho do Saci com força 3,5. Números meus, nos `.tres` de `data/abilities/`.
63. **Tiro do Morcego inimigo**: alcance 6,5 m (ele para a 4 m e atira), um tiro a cada 2,5 s, 60% do dano, 9 m/s. Números meus, depois de testar (ver "Problemas conhecidos"). Inimigos que atiram sempre miram o Guardião. Os tiros não passam pela absorção: só o aliado no caminho bloqueia.
64. **Empurrão da Borduna cancela salto e bote** em andamento (senão o inimigo "atravessava" o empurrão). Empurra a partir do nível 3.
65. **Relíquias únicas**: cada relíquia só aparece até ser comprada. Preços base meus (o documento não dá): Olho da Coruja 16, Dente do Lobisomem 20, Casco do Jabuti 22, Escama da Iara 24 de Luz, +6% por onda.
66. **Aura limitada a 7 m** (`aura_radius_max` no `ibere.tres`) antes da Fúria, para Aura Ampla + Escama da Iara não cobrirem a arena.
67. **Cartas**: quando faltam armas ou Dons para oferecer (espaços cheios ou tudo no nível 5), as cartas que sobram vêm do outro tipo; sem nada para oferecer, só o "Pular". Cartas sorteadas pela RNG de cartas (mesma semente = mesmas cartas).
68. **O aviso de fusão aparece uma vez por partida** (o prompt diz "uma vez só"; sem save, "para sempre" fica para a Etapa 10).
69. **Tela de vitória provisória** ("Amanhecer!") depois da onda 15, reaproveitando a tela de Derrota.
70. **Botão "Formação" no toque** (troca para a próxima), porque sem ele o celular não teria formações. Não muda nada no teclado e no controle.
71. **Robô de teste** (`--autoplay`, só em build de debug): ferramenta para achar erros, gravar o vídeo e testar a partida inteira na nuvem. Não entra na build release.
72. **Monitores de desempenho no benchmark** (CPU, draw calls, triângulos) e aviso de orçamento no `benchmark.sh` (não reprova a etapa, só avisa, porque o orçamento é do coordenador).
73. **Zip Web de debug** (`tools/package_web.sh debug`) para o benchmark F9 na Web; o zip release continua sem as teclas de debug.
74. **Correção do coordenador (Etapa 4 na nuvem) aplicada**: Fúria com 15 aliados (já estava feita), orçamento medido e registrado (nada passou), vídeo do robô em `docs/videos/`, versão Web testada na nuvem, nenhuma tag, commit e push.

Etapa 5:

75. **Fusão só com a horda cheia: aprovada pelo coordenador** ("é melhor que o documento"). O documento fala em "fusão automática"; o jogo funde só quando a horda está cheia e um inimigo vai ser convertido (`fusion_mode = WHEN_FULL`). O modo `ALWAYS` continua pronto no `crowd_config.tres`, sem uso.
76. **Separação revezada** (`separation_stride = 2`): metade das unidades calcula a separação em cada tick, com o empurrão dobrado (até 0,7). Visualmente igual nas capturas, e a multidão ficou 30% mais barata. Volta ao jeito antigo com `separation_stride = 1`.
77. **Formações adiantam pela velocidade do Guardião** e a Investida não deixa aliado atrás dele (`min_ahead_distance = 0,5`). A cunha da Investida ficou maior: 8,5 m / 6 m / 3,5 m à frente, com caça até 7 m e coleira de 5 m (eram 4 m). Os números são meus; o documento só diz "cunha à frente".
78. **Elite com 2× dano e 90% da velocidade**, além do 3× tamanho e 6× vida do documento: sem isso a elite parecia um saco de pancada. Tudo em `elite_config.tres`.
79. **A elite convertida continua elite** (3× maior, 6× vida, agora dourada) e **não entra em fusão** (seria estranho fundir um gigante com dois comuns). Ela não conta para "3 iguais".
80. **Escolta passiva**: enquanto a elite está viva, a escolta só a acompanha, sem lutar, e aliados e dardos que mirariam um Sapo da escolta miram a elite. Sem isso, a escolta lutava e morria antes da elite cair, e a purificação dava só +14 em vez de +25. Quando a elite cai, a escolta é convertida pela onda.
81. **Escolta também nas ondas 7, 9, 12 e 14** (10, 12, 12 e 14 Sapos). O documento só fala da escolta na onda 3; nas outras ondas a elite chega com um grupo menor, para a purificação também acontecer lá. Elite da onda 3 aos 3 s; nas outras, aos 8–10 s, e a segunda elite 20–25 s depois.
82. **XP da elite**: 10 pela elite (o documento) em vez de 1 + 10; o chefe dá 50.
83. **Câmera lenta e efeitos contam o tempo dos quadros sem a câmera lenta** (e não o relógio do computador): assim os 0,4 s duram 0,4 s também no vídeo gravado e no robô. Só um nó escreve a velocidade do jogo (`TimeScaleController`), e ela sempre volta a 1,0.
84. **Hit-stop de 0,05 s** no golpe forte (bote, salto, golpes na elite e no chefe), no máximo um a cada 0,35 s; o documento não dá números.
85. **Números de dano só nos golpes do Guardião e do chefe** (não em cada golpe dos aliados), para não encher a tela, com 40 no máximo. O botão para desligar fica na Loja até o menu de opções da Etapa 10.
86. **Sons gerados pelo projeto** (`tools/generate_sfx.py`, CC0) em vez de Kenney ou Freesound: a sessão na nuvem não acessa esses sites, e sons próprios não têm problema de licença. Trocar na Etapa 10.
87. **Lobisomem, números meus** (o documento só dá os ataques):
    - vida 3000, velocidade 3,2 m/s;
    - garras: 6 de dano em até 2 aliados e 4 no Guardião, a cada 1 s;
    - salto: 8 de dano em até 12 aliados (todos no círculo são empurrados) e 6 no Guardião, raio 4 m, marcado 1,1 s antes;
    - um ataque a cada 6 s (o primeiro aos 3 s);
    - Fúria abaixo de 30%: 45% mais rápido e ataques 45% mais seguidos;
    - como aliado: 30 de dano a cada 0,9 s em 2,6 m.
    - Comecei com garras de 10 em 3 aliados e salto de 10 em todos no círculo: no vídeo, ele derrubava uma horda de 113 até 0 em 20 s, porque o salto mira o Guardião e pega a horda inteira em volta dele. Com os números novos, o robô invencível termina a luta com cerca de 48 aliados em vez de 22.
    - O dano no Guardião é separado do dano nos aliados porque, com o mesmo número, o Guardião morria em segundos.
88. **Tempo limite do Lobisomem**: aos 90 s ele **foge** e não entra na horda (o prompt pede "documentar"; o documento não diz). A onda termina normalmente e a loja abre.
89. **Nome em inglês "WEREWOLF"** e "THE WEREWOLF JOINS THE LEGION" (o documento não traduz). No jogo em português: "LOBISOMEM" e "O LOBISOMEM SE JUNTA À LEGIÃO".
90. **Sinais novos no `EventBus`** (registrados no `CLAUDE.md`): `elite_defeated`, `strong_hit`, `luz_collected`, `boss_entered`, `boss_recruited`, `boss_fled`. Todos uma vez por evento (ou no máximo uma vez por tick), nunca por unidade por quadro.
91. **Barra de vida da elite levantada na direção da câmera**: vista de cima, a barra ficava em cima do próprio cubo e quase não aparecia; agora fica acima da silhueta, maior (2,4 × 0,32 m).
92. **Benchmark com purificação forçada**: o inimigo mais perto do Guardião vira elite e morre a cada 2 s, o mesmo caminho de uma elite de verdade. O benchmark normal também roda com todos os efeitos da Etapa 5 ligados.
93. **Cartas e loja esperam o recrutamento**: os 50 de XP do chefe faziam a tela de cartas abrir por cima de "O LOBISOMEM SE JUNTA À LEGIÃO" (vi no vídeo). Agora a tela de cartas e a loja esperam o texto sumir (3,2 s) e abrem em seguida.
94. **Correção do coordenador (Etapa 5 na nuvem) aplicada**: desempenho medido e otimizado (antes e depois acima), Investida em cunha conferida com capturas, fusão só com a horda cheia registrada, vídeos da onda 3 e do Lobisomem em `docs/videos/`, nenhuma tag, commit e push.

95. **Escudo mantém o anel (correção do coordenador)**: cada aliado fica no lugar dele no anel e só luta com o que chega a 2,4 m desse lugar, chefe incluído. Com uma horda pequena o anel seria fino demais, então o alcance vai de 5,5 m (até 10 aliados) a 2,4 m (45 ou mais), e nunca passa de 5,5 m do Guardião (longe disso a morte não converteria). Tudo em `data/formations/escudo.tres`.
96. **Guarda do Guardião na Investida e na Caçada (correção do coordenador)**: 12 aliados ficam num anel de 1,8 m em volta do Guardião e só lutam com o que chega a 3,2 m dele. São 12, e não 8, para ainda haver pelo menos 8 a até 3 m enquanto um guarda que caiu é substituído (o teste mede isso com 24 inimigos atacando de todos os lados).
97. **DESVIO DO DESIGN: o Guardião recupera 25% da vida máxima ao fim de cada onda** (pedido do coordenador; o documento não tem cura entre ondas). Valor em `data/guardians/ibere.tres` (`wave_end_heal_fraction`).
98. **Robô sem invencibilidade, antes e depois** (`tools/seeds.sh`): nas 10 sementes oficiais (1 a 10), passar da onda 5 foi de **3 de 10 para 8 de 10**. Como 10 sementes variam muito, medi também 30: de **7 de 30 para 22 de 30**. Quem ainda perde é quem chega à onda 4 com menos de uns 40 aliados.
99. **A loja nunca fica toda "Esgotado"**: os Totens (que são da Etapa 6) entraram já aqui, não acabam (cada cópia custa 10 de Luz a mais) e, se a última oferta for comprada, chegam 4 novas de graça.
100. **Nome do chefe separado do nível**: o nível foi para o lado da barra de XP e o nome do chefe começa abaixo do bloco da Força da Legião (com a Fúria ligada também); um teste mede os retângulos na tela.
101. **Clarão da purificação dourado, mais curto e transparente**: de branco 80% em 0,45 s para dourado 32% em 0,25 s; o do recrutamento do chefe também (era 70% durante 1,2 s congelado, por isso parecia cinza; agora 30% em 0,4 s). Valores em `data/juice_config.tres`.
102. **Duas etapas na mesma sessão** (correção do coordenador): isto altera a seção 3 do `CLAUDE.md`, que manda parar a cada etapa. Vale só para as Etapas 6 e 7 e está anotado lá.
103. **Tribo sem nenhuma unidade em campo não recebe bônus**, mesmo com Treinar e Elo da Tribo: senão haveria bônus de Mula sem Mula.
104. **Regra do sacrifício da Oferenda**: tira primeiro do nível com mais unidades que caiba nos 10 de Força; se sobrar um veterano grande demais, ele é desfeito e o **troco volta em unidades menores**, então o custo é sempre exatamente 10. **Elites não são sacrificadas** nem contam para isso.
105. **Pena do Uirapuru e Vigor do Guardião valem para o Grito da Mata e para a Oferenda** (o documento diz "habilidades").
106. **Dano dos efeitos cresce com a vida dos inimigos** (o mesmo +X% por onda): sem isso, a Oferenda e os bônus de 9 e 27 não fariam efeito nas ondas finais.
107. **Girino**: vale 1 de Força, tem metade dos números, 60% do tamanho e não volta de novo quando morre. "Metade volta" = 1 em cada 2 mortes, sem sorteio.
108. **Status duram metade do tempo nas elites**, para uma elite não ficar presa para sempre.
109. **Preços dos Totens por raridade** (18 a 44 de Luz) e do **Treinar** (18, +8 por nível, até 9 níveis): o documento só dá alguns exemplos.
110. **Boitatá, números meus**: vida 26.000. Com 16.000 ele caía em 10 a 15 s. Como aliado, ele orbita **na borda da aura**, para que quem ele queima ainda seja convertido.
111. **Cuca, números meus**: vida 42.000, caldeirão com 4.500, 4 aliados roubados a cada 5 s a até 5 m. No Guardião, os feitiços causam 5 e o leque causa 7 (baixei de 7 e 9 porque o robô só vencia 3 de 10).
112. **Caldeirões reacendem na fase 2** (com 80% da vida): quem destruiu todos na fase 1 não teria como purificar o exército espelho. **Cada caldeirão purifica a sua parte** (1/3, 1/2 e o resto), e o último purifica todos.
113. **Cópias do exército espelho** não recebem o bônus de vida da onda, mas têm 7× a vida básica: com 1× e 4× o exército sumia em poucos segundos.
114. **Aliado roubado e cópia do espelho mantêm o nível** quando são purificados (o inimigo comum entra no nível 1). **Elites convertidas resistem** ao roubo.
115. **A Cuca não é recrutada** (é a vilã), e o amanhecer transforma todos os inimigos em aliados sem olhar o limite da horda, porque a partida já acabou.
116. **Onda 15 sem limite de tempo** ("Até o fim") e com no máximo 90 inimigos comuns vivos, para sobrar espaço para o exército espelho dentro dos 250.
117. **F2 durante um chefe faz o chefe fugir** (tecla de debug): antes ele continuava lutando nas ondas seguintes.
118. **Sinais novos** (registrados no `CLAUDE.md`): `vortices_merged`, `offering_used`, `guardian_ability_used`, `ally_corrupted`, `boss_phase_changed`.

Etapa 7:
119. **Modelos construídos por código, não baixados** (o prompt aceita essa saída): os sites dos pacotes CC0 não são alcançáveis da nuvem e assim o Diogo não precisa baixar nem esperar nada.
120. **Detalhe dos veteranos dentro da mesma malha** (coroa de folhas e flor), escondido pelo shader nos níveis menores, em vez de um segundo MultiMesh por tipo: não gasta draw call.
121. **Contorno em todas as unidades**, não só em elites e chefes. O prompt pedia para tirar das unidades comuns só se passasse do orçamento, e não passou. Há um interruptor de emergência (`unit_outline`).
122. **Sem sombras de verdade em nada**, nem no Guardião: um disco escuro no chão faz o papel, dentro da mesma malha.
123. **Lado sul da clareira só com plantas baixas**: a câmera fica ao sul e árvores ali tapariam o Guardião.
124. **Névoa leve com a distância** (configuração simples do ambiente, sem pós-processamento): esconde o fim da mata e leva a cor do céu.
125. **Direção da luz corrigida** (apontava para cima desde a Etapa 1). É só visual.
126. **Números de dano somados em chefes e caldeirões** (janela de 0,35 s, em `data/juice_config.tres`), e piscar branco com descanso. Só muda o desenho; o dano é o mesmo.
127. **Menos plantas no cenário** (capim 500, arbustos 130, árvores 180, palmeiras 44): com a primeira quantidade, o pico da batalha final passava de 500 mil triângulos.
128. **As unidades paradas param de pular**: a direção guardada no `CrowdManager` cai pela metade a cada passo quando a unidade para. A metade é uma conta exata, então nem o arredondamento da luta muda.

Etapa 8 (correção do coordenador; ela muda regras do documento de design):
129. **A horda não protege mais de tudo** (seção 6.1 do design): absorve no máximo 2 golpes por segundo, e os ataques marcados e os caçadores passam direto. Motivo: "desviar precisa importar".
130. **Teto de 30% da vida máxima por golpe**, com 0,5 s de invencibilidade (já existia). Nada mata o Guardião de uma vez.
131. **Onça e Mula inimigas só atacam o Guardião com aviso.** Contra os aliados, o bote e o galope continuam como antes.
132. **A Mula marca faixas a partir da onda 11**, quando ela aparece. As ondas 4 a 10 usam as Onças.
133. **Caçadores não são uma criatura nova**: são Sapos, Sacis, Onças ou Mulas com outra cor e regras próprias (6× a vida, recebem 35% do dano dos aliados). Assim não custam modelo nem draw call. **O dano do Guardião neles é normal.**
134. **Lobisomem ataca com o dobro da frequência** (intervalo de 6 para 3 s) e ganhou as garras. Boitatá ganhou a cruz de fogo e a Cuca, a cruz de raios.
135. **O dano dos ataques marcados cresce 14% por onda** (8% nos da Cuca), acima dos 8% dos inimigos comuns: assim um erro na onda 14 pesa, mesmo com a vida extra das cartas.
136. **Eventos de onda usam a semente dos eventos**; quem ataca e para onde mira usam a do combate. A mesma semente repete os mesmos eventos.
137. **As criaturas não recebem mais a cor da luz da onda** (o design fala em luz que muda da noite ao amanhecer). Só o cenário muda; a leitura dos times vale mais.
138. **O Guardião aparece por cima de tudo**, até das marcas de perigo. A marca continua inteira em volta dele.
139. **Exército espelho dividido em cópias menores**: mais corpos com a mesma Força. A vida total dele também fica parecida, porque cada nível vale cerca de 3 do anterior.
140. **Menu de pausa provisório já nesta etapa**, porque a opção de qualidade precisava de um lugar. O botão dos números de dano saiu da Loja e foi para lá. O menu definitivo continua na Etapa 10.
141. **O texto gigante ("+25!") desceu** do centro para abaixo do Guardião, para não cobri-lo.
142. **O desbloqueio vale a partir da próxima partida.** Um desafio cumprido no meio da luta não muda as cartas e a loja daquela partida, para a mesma semente dar sempre as mesmas ofertas.
143. **Altares por onda de estreia**: Luz na 1, Baú na 2, Desafio na 3 e Corrompido na 8. O documento não diz quando cada um começa; assim as novidades chegam uma de cada vez.
144. **Preço do Baú: 12 de Luz, mais 8 a cada baú aberto.** O documento só diz "paga Luz".
145. **A Elite Dourada converte os inimigos a até 24 m do Guardião**, que é o que cabe na tela. Conta como uma Purificação para os recordes.
146. **Maldição da Cuca só nas ondas 12 a 14.** A onda 15 já é a luta contra ela.
147. **A vitória, que converte a horda inteira, não conta como recorde de Purificação**: senão todo recorde seria o da última partida vencida.
148. **Noite Eterna = +30% na quantidade de inimigos**, com o limite de 250 em campo mantido.
149. **Desafio 10 dá o visual Horda Encantada** (pinturas de luar nos aliados), no lugar dos Dons Tribais cortados (ordem do coordenador). Os dois visuais se ligam e desligam no Caderno.
150. **Menu inicial e escolha de guardião provisórios já nesta etapa**: o Caderno precisava de um lugar fora da partida.
151. **Arco da Lua: níveis definidos por mim** (o documento só dá o nível 1): 1, 1, 2, 2 e 3 flechas; atravessam 4, 5, 5, 6 e 8; dano 10, 12, 13, 15 e 17.
152. **Chamado: o golpe cresce com a Força da Legião** (12 + 0,12 por ponto, e acompanha a vida dos inimigos), com 0,4 s de atordoamento. O documento só diz "dano em área ao chegar".
153. **Ondas 11 a 15 com marcas mais frequentes**, para o robô que desvia voltar à meta. Intervalo entre botes: 2,4 → 2,1 s (onda 11), 2,4 → 1,9 s (12), 2,2 → 1,7 s (13 e 14) e 6 → 4 s (Cuca). Chuva de 14 para 18 feitiços na 12 e 17 na 14; caçadores e surpresas um pouco mais seguidos; dano das marcas de 12% para 14% por onda. Motivo: com altares, relíquias grátis e evoluções, o robô passou a vencer de 6 a 7 em 10.
154. **As marcas de um chefe somem quando ele é derrotado.** Antes, as garras do Lobisomem ainda acertavam depois da vitória.
155. **Menos triângulos escondidos.** Os fantasmas das Oferendas usam a malha simples, os projéteis vazios não são mais desenhados e as esferas dos projéteis e da Luz têm menos faces. Motivo: a batalha final em Alta tinha chegado a 401 mil, acima do limite de 400 mil.

Etapa 9:

156. **Força das marcas por onda** (`WaveData.mark_power`): 80%, 55%, 70% e 90% nas ondas 3 a 6. Os botes da onda 4 passaram de 3,2 para 6 s de intervalo e os caçadores chegam mais tarde nas ondas 4, 5 e 6. Motivo: o robô parado morria sempre na onda 4 (pedido do coordenador).
157. **Aura da Jaci: 4,0 → 4,6 m.** O documento diz 4 m. Motivo: sobreviver à onda 3 tanto quanto o Iberê (pedido do coordenador).
158. **Marcas em vermelho-carmim com borda clara**, no lugar do vermelho puro, para não se confundir com os caçadores nem sumir sob a horda dourada.
159. **Durante a luta, o balão da Cuca fica na lateral da tela**, e não sobre a cabeça dela, para nunca esconder uma marca no chão. Na entrada e na queda, fica ao lado dela.
160. **O gorro roubado pelo Saci é só visual**: não tira vida, não muda o alvo e usa o sorteio cosmético, então a mesma seed continua igual.
161. **A tela de resultado espera a cena final**: cerca de 7 s na vitória, com o amanhecer atravessando a arena, e uma pausa curta na derrota.
162. **Cartas e loja com sorteio estável.** Cada oferta usa sempre a mesma quantidade de sorteios, e um item bloqueado só troca ele mesmo. Motivo: o mesmo código precisa dar as mesmas ofertas para quem tem desbloqueios diferentes.
163. **Código com 64 palavras e 4 números** (`SACI-4821`). Guarda seed (0 a 79.999), guardião e modo, com espaço para mais 2 guardiões. Todas as partidas usam seeds dessa faixa, para toda partida ter código.
164. **Um código abre o guardião e o modo dele mesmo que ainda estejam bloqueados** para quem digitou, só naquela partida. Assim o amigo joga de fato a mesma partida.
165. **Desafio Diário sempre no modo normal, com o recorde medido pela maior Força da Legião.** O documento não define a medida.
166. **MVP da horda = a criatura que mais causou dano.** O documento deixa escolher entre dano e abates; o dano valoriza também as que não dão o último golpe.
167. **O número do replay é o da Onda de Purificação**, o mesmo do Card. As conversões da Aura no mesmo instante não entram na conta.
168. **Na tela de resultado, o 3D da partida é desligado** e fica só a última imagem ao fundo. O replay roda sozinho, com modelos leves.
169. **Card de uma partida sem Purificação** mostra as criaturas purificadas ou, se não houve nenhuma, os inimigos derrotados.
170. **Ondas 12 a 15 mais apertadas**, para o robô que desvia vencer de 30% a 50% (pedido do coordenador). Onda 12: botes a cada 1,7 s (era 1,9), caçadores a cada 9 s (10), chuva a cada 12 s (14). Onda 13: botes a cada 1,5 s (1,7), caçadores a cada 8 s (9), emboscada a cada 13 s (16) e matilha que se repete a cada 20 s. Onda 14: botes a cada 1,5 s (1,7), caçadores a cada 9 s (10), chuva a cada 13 s (17). Onda 15: botes a cada 2,6 s (4) e caçadores a cada 10 s (12).
171. **Cuca: pausa de 2,4 s entre ataques (era 3) e feitiços marcados que crescem 14% por onda (era 8%).** Na onda 15, o golpe da chefe final era mais fraco que o bote de uma Onça comum.
172. **O contador de FPS não aparece em vídeos gravados** (modo Movie Maker): na nuvem ele mostraria a velocidade da gravação, não a do jogo.
173. **Música e sons sintetizados por código** (os sites CC0 são bloqueados na nuvem; pedido do coordenador). Os limites da Força da Legião para cada camada estão em `data/audio/audio_config.tres`: 10–32, 45–90 e 170–320.
174. **O tema visual é instalado pelo código ao abrir o jogo**, e não pela configuração do projeto: na primeira importação, a fonte ainda não existe e daria erro.
175. **Aliados com contorno escuro e tom próprio por criatura** (pedido do coordenador). A seção 12.1 pede "dourado e âmbar"; os 6 tons ficam nessa família, do ouro-velho ao castanho.
176. **A barra do chefe fica embaixo, e não no topo**, porque a maioria dos chefes entra por cima da tela.
177. **Contador de FPS desligado por padrão** (liga em Opções). Em Opções há também a qualidade, que o documento não pede.
178. **Fechar um menu com A não dispara mais a habilidade do guardião** (é o mesmo botão): ela só volta a responder depois que o botão é solto.
179. **Experiência por nível: `10 + 6 × (nível − 1)` → `10 + 42 × (nível − 1)`.** A telemetria mostrou o robô no nível 45, com 3,8 subidas por minuto. O documento pede 15 a 18 níveis por partida, e a fórmula dele não chega lá, porque as ondas têm muito mais inimigos do que ela supõe.
180. **Preços da loja: +6% → +16% por onda.** Com o dinheiro que uma horda grande rende, dava para comprar 5 ou 6 itens por loja; a meta é 1 a 2.
181. **Luz por conversão que não cabe na horda: +5 → +1.** Com a horda cheia, essa era a maior fonte de dinheiro do jogo e tirava o sentido da escolha entre exército e Luz.
182. **Ondas 1 a 3 com nascimentos mais espaçados:** ondas 1 e 2, de 0,35 para 0,7 s entre grupos; onda 3, de 0,35 para 0,5 s. Motivo: os 5 Sapos iniciais eram atropelados em algumas seeds.
183. **Onda 1: 70% Sapos e 30% Morcegos → 55% e 45%.** O Morcego cai com 2 dardos e vira aliado rápido, então a horda cresce mais cedo.
184. **Onda 1 sem altar e sem aviso de tribo** (o Altar de Luz e as linhas de tribo começam na onda 2). O documento pede que a onda 1 ensine só movimento e aura.
185. **Golpes marcados mais leves nas ondas finais:** força 0,9 na onda 9; 0,85 na 11; 0,7 na 12; 0,65 na 13; 0,55 na 14 e na 15 (era 1 em todas). Motivo: com 18 níveis em vez de 45, o Guardião chega ao fim com menos vida e menos dano. A telemetria mostrou que a vida que sobra da onda 14 decide a luta da Cuca.
186. **Vida da Cuca: 42.000 → 34.000**, pelo mesmo motivo: a luta tinha ficado longa demais.
187. **O jogo pausa e silencia sozinho quando a aba ou a janela perde o foco** (o silêncio, só na Web e no celular). Ninguém perde a partida por atender uma mensagem.
188. **Volume geral 5 dB mais baixo** (`headroom_db` em `data/audio/audio_config.tres`), para o som não estourar nos momentos mais cheios.
189. **O ponto em que cada Luz cai no chão usa a semente da partida** (`GameState.rng_pickups`). Antes, dependia de um sorteio que variava com a velocidade da máquina, e a mesma seed não repetia a mesma partida. Área e quantidade não mudaram.
190. **Luz da noite: de roxa para um luar azul-esverdeado.** O documento (12.1) manda a luz ir do roxo ao laranja; o coordenador reservou o roxo para os inimigos e a Cuca. O amanhecer laranja continua.
191. **Aliados nas cores naturais, com contorno dourado fino**, e não no dourado/âmbar do documento (12.1), pela correção do coordenador.
192. **De longe, o contorno dourado escurece até 18%, e o fogo dos aliados virou chão queimado com chamas pequenas.** Sem isso, a horda cheia voltava a parecer uma massa laranja. O fogo dos inimigos, que machuca, continua inteiro.
193. **A raridade Épica continua roxa nos menus** (seção 10 do documento). A regra "roxo só para inimigos" vale para a arena.
194. **Armas e Dons têm a cor da moldura pelo nível**, porque não têm raridade no jogo.
195. **As ruínas e as árvores gigantes ficam fora da clareira.** Dentro dela, pareceriam obstáculo sem ser.
196. **Jaci sem mudança de equilíbrio:** 10 vitórias em 40 seeds novas (25%), abaixo do limite de 55% da correção.

Etapa de Escolhas (exceção ao congelamento, autorizada pelo coordenador):

197. **Armas compradas na loja, em cópias de nível 1 a 4**, e não mais pelas cartas de nível, com até 5 níveis. Duas iguais do mesmo nível se combinam. Pedido da correção.
198. **Loja com 5 ofertas e preços 22% mais altos a cada onda** (era 16%), para sobrar sempre algo desejável.
199. **Iberê: limite inicial de 68 aliados** (o documento diz 80), horda com 25% menos dano e 15% menos vida, armas com 60% mais dano e mais 2% por aliado vivo, bônus de aura de 0,6 m (era 1,0). Motivo: com a horda forte desde o início, Multidão vencia 85% e escolher ao acaso, 20%. Agora são as compras que deixam a horda forte.
200. **Jaci: limite inicial de 30 aliados, 6 armas, golpes 15% mais rápidos e liberada desde o início.** O desafio 3 dá a relíquia Colar de Dentes.
201. **Vida inicial dos guardiões: 30 → 36**, para as primeiras ondas não decidirem a partida antes das compras.
202. **5 Noites no lugar de uma Noite Eterna separada.** Ela virou a Noite 5 e continua com 30% mais inimigos.
203. **As Noites 2 a 5 chegam à força total na onda 9**, e a falta de cura da Noite 5 começa na onda 5. Motivo: na primeira prova, metade das partidas da Noite 5 acabava na onda 2.
204. **O painel da loja mostra só o que é permanente.** Bônus de poucos segundos (Grito da Mata, Lua Cheia, uivo) valem na luta, mas não aparecem ali.
205. **Duas provas por Noite.** As primeiras reprovaram ou mostraram um defeito e viraram material de ajuste. Os números finais são das segundas, com seeds nunca usadas, e nada foi ajustado depois delas.
206. **Tag da reserva só na nuvem:** o GitHub recusou o envio (erro 403). A reserva é a branch `claude/eager-ptolemy-c5osbw`, mais o código do commit no topo deste arquivo.

## Resumo para o coordenador (3 a 5 linhas, PT-BR: o que ficou pronto, benchmark, problemas, decisões pendentes)

**Etapa Trilha (2026-12-25):** pronta na `claude/zealous-noether-i1vp21`. Anexo 1 sem alterar, Anexo 2 sem conflito, durações exatas, crédito no fim das Opções (PT e EN) e no `CREDITS.md`. 546 de 546 testes e exportação Web OK. Falta ouvir: na nuvem não dá.

**Etapa Arsenal (2026-12-25):** pronta na `claude/zealous-noether-i1vp21`, sem cortes: 16 armas visíveis no mundo, 4 novas, efeito próprio no nível IV, famílias ligadas a atributos, números e barras de dano. Pior caso: 357 mil triângulos (limite 370 mil), 99 draw calls (limite 100, sem folga), multidão a 3,6 ms. 4 seeds por meia: 6 vitórias em 16 (antes 7), nenhuma arma quebrada; a Furada segue sem vencer. Teste da foto: passa com 1 e 4 armas; com 6 e a arena cheia, os números cobrem parte dos golpes. Decidir na Parte 3: menos números com 6 armas, a Furada e a prova de equilíbrio.

**Loja nova e "Escolha a meia" (2026-12-25):** prontas na `claude/laughing-hypatia-74qnlq`, seguindo as imagens do Diogo. Só a disposição mudou, sem mexer em números nem regras e sem teste de equilíbrio. Um desvio da imagem: a oferta selecionada é laranja, porque verde e amarelo ficaram só para combinar armas. Falta testar o toque num celular de verdade.

**Parte 2 da Grande Atualização (2026-12-25):** pronta na `claude/laughing-hypatia-74qnlq`: Mesa de Costura, 7 Remendados, peças da Furada, Grandões, página do Álbum, loja, cartas e fichas com letra maior. Medição única (Noite 1, 12 seeds por meia): 24/48 (50%); Comum 58%, General 42%, Furada 33% (antes 0%), De Bebê 67%. Remendados com 23% do dano da turma na Comum e 21% na General (meta de 20% a 35%). Decisão pendente: a De Bebê quase nunca junta 6 de Força de dois tipos; proposta de 4, como a Comum. Pior caso de 360 a 369 mil triângulos (limite de 370 mil) e cerca de 100 desenhos por quadro. FPS real depende dos aparelhos do Diogo.

**Parte 1 e Painel de Tecido juntos (2026-12-25):** pronto na `claude/busy-lovelace-h7l2ww`, sem mudar números e sem teste de equilíbrio. 16 ícones novos, relógio e "Livres" ligados às regras reais, fichas, loja, pausa, opções e álbum em pano. Pendente: na loja do celular, a letra dos atributos ainda é pequena; o FPS no celular não foi medido.

Parte 1 da Grande Atualização pronta na nuvem, sem tag: 8 Truques, 8 Badaladas, fichas geradas dos dados e 14 atributos. Oferendas e habilidades antigas saíram. Única medição (Noite 1, 12 seeds por meia, boas escolhas): média de 37,5%, com Comum 50%, General 25%, Furada 0% (continua 0 de 12 depois dos consertos de 2026-12-25, com onda média de 3,8 para 5,7) e De Bebê 75%; a dificuldade não foi mexida, porque a média passou de 30%. Sem os poderes, a média cai para 23% (15 pontos; o documento pede 20). Pendências para a Parte 3: a Furada não vence, a General não ganha com o Truque "Atacar!", e a prova de utilidade passou só em parte. A General que perde a turma cedo quase não se recupera (uma partida do teste na tela ficou presa por isso). Multidão até 4,2 ms; pior caso com 369 mil triângulos e 97 desenhos, no limite. FPS real depende dos aparelhos do Diogo.

**Painel de Tecido (2026-12-25):** pronto, só aparência, sem teste de equilíbrio. Decidir: os outros 4 Truques citados no pedido não existem no jogo; "Badalada" continua se chamando Grande Show; laço e rolo de pano só aparecem quando houver Retalhos que valem mais de 1.

Etapa Personagens e Arsenal pronta na nuvem, sem tag: 12 armas em 4 famílias, 4 meias com regras próprias, varal, 8 achados, ícone e carregamento próprios. Prova única com 40 seeds novas: Comum 40% (na meta), General 20%, Furada 82%, De Bebê 85% e ao acaso 48%, fora da meta. Depois dela, um ajuste com robô mais humano foi interrompido a pedido do Diogo: o acaso caiu para 2 vitórias em 50, mas as boas escolhas também perdem quase sempre. O equilíbrio final será feito na Parte 3 da Grande Atualização. Pior caso com 360 mil triângulos na Alta e 183 mil na Baixa.

## Anexo: o que foi feito na Etapa Visual

Etapa Visual, pedida pelo coordenador entre as Etapas 11 e 12. **Só a aparência mudou.** Trabalho na nuvem (Linux, sem tela), com a mesma Godot **4.8.stable.official.6b1d9928d**.

### A prova de que a jogabilidade é a mesma

O robô que desvia jogou as seeds 401 e 402 inteiras (15 ondas, com vitória) na base aprovada e na versão final. A cada 5 segundos, as duas anotam um resumo do estado: posição do Guardião, Luz, tropas e sorteios de combate. **Os 319 resumos saíram iguais** (166 e 153), e as linhas de golpes, compras e cartas também. Nenhum valor de equilíbrio mudou nos `.tres`.

A base é a versão das Etapas 10 e 11 com **uma única mudança**, feita antes de tudo e necessária para poder comparar: o ponto exato em que cada Luz cai no chão dependia de um sorteio que variava com a velocidade da máquina. Por isso, nem a versão aprovada repetia a própria partida. Agora esse sorteio usa a semente da partida. A quantidade de Luz e a área em que ela cai são as mesmas.

### 1. Arena

Mata à noite no lugar do chão azul: relva, folhas secas, trilhas de terra, clareira de pedra, riacho com pedras de atravessar, ruínas com musgo, árvores gigantes nas bordas, flores, cogumelos, vaga-lumes e névoa baixa.

- **Nada alto fica dentro da clareira.** Só parecem obstáculo as 6 pedras e os 4 troncos que já eram obstáculo, com as mesmas posições e tamanhos.
- **O riacho e as trilhas são só desenho:** não prendem, não atrasam e ficam embaixo das marcas dos ataques.
- **As pedras** agora são cinza com musgo.

### 2. Criaturas

- Aliados com as cores naturais e um **contorno dourado fino**. O **Sapo aliado é verde**.
- Na Onda de Purificação, o roxo escorre e a cor natural volta.
- **Roxo e magenta** ficaram só para os inimigos e a magia da Cuca. A única exceção é a raridade Épica, que continua roxa nos menus (o documento pede).
- De longe, o contorno dourado escurece um pouco e o fogo das Mulas aliadas virou chão queimado com chamas pequenas. Sem isso, a horda cheia voltava a parecer uma massa laranja.

### 3. Guardiões e chefes

Iberê, Jaci, Lobisomem, Boitatá e Cuca têm modelos mais detalhados e corpo articulado: andam, atacam (um movimento para cada arma), levam dano e caem.

### 4. Interface

- **39 ícones próprios:** cada arma, evolução, Dom, relíquia, Totem e o Treinar tem o seu. Um teste recusa ícone repetido.
- **Cor por raridade** na moldura de relíquias e Totens. Armas e Dons não têm raridade no jogo, então a moldura deles segue o nível.
- **Nomes dos altares** em placas legíveis no celular em qualquer distância da câmera. Com marcas de ataque no chão ou chefe na arena, sobra só o nome, sem fundo, para o texto nunca esconder um golpe.

### 5. Efeitos

Golpes com rastro e estrela, purificação com uma grande onda de luz e folhas, Oferendas com o espírito da criatura, evolução de arma com explosão de luz, e fogo, ácido, som e raízes redesenhados. **As marcas dos ataques são sempre desenhadas por cima de tudo**, e um teste confere isso.

### 6. Jaci (item 7 da correção)

O robô que desvia jogou 40 seeds novas (501 a 540) com a Jaci: **venceu 10 de 40 (25%)**, 37 chegaram à onda 10 e 2 morreram até a onda 6. Como não passou de 55%, **não mexi em nada**.

Atenção: esse número é menor que os 9 de 16 da Etapa 11 e que os 45% do Iberê (18 de 40, em outras seeds). Pela medição nova, a Jaci está **mais difícil** que o Iberê, e não mais fácil. A correção só permitia ajustar para cima de 55%, então a decisão fica com o coordenador.

### 7. Imagens e vídeo

- Antes e depois das ondas 1, 5, 10 e 15: `docs/screenshots/etapa-visual/`.
- Vídeo com som (2 min 38 s): `docs/videos/etapa-visual.mp4`. Do título ao fim da onda 3, depois o Boitatá e a Cuca. Nos dois chefes, o robô pulou direto para a onda com uma horda pronta e sem levar dano, só para mostrar a arte.

### Resultado das validações na nuvem

- `tools/validate.sh`: zero erros e zero avisos (492 arquivos).
- `tools/test.sh`: **377 testes passaram, 0 falharam**.
- Benchmark: triângulos e draw calls dentro do limite nos 7 cenários, na Alta e na Baixa (seção "Benchmark").
- Web, de produção e de depuração: aprovadas pela checagem automática; a de produção foi aberta e jogada num navegador.

## Anexo: o que foi feito na Etapa 11

Trabalho feito numa sessão na nuvem (Linux, sem tela), com a mesma Godot **4.8.stable.official.6b1d9928d**. Nenhuma mecânica nova: só valores em `.tres`, desempenho e correções.

### 1. Medir antes de mexer

Cada partida em versão de debug agora escreve um arquivo com o resumo de cada onda (tempo, Força, aliados, mortes dentro e fora da aura, Luz, compras, nível, purificação, tempo de Fúria). `tools/telemetry.py` compara uma pasta de partidas com as metas do documento. A versão final não escreve nada.

A telemetria mostrou dois desvios que ninguém tinha visto: **45 níveis por partida** (a meta é 15 a 18) e **5 ou 6 compras por loja** (a meta é 1 a 2).

### 2. Equilíbrio (tudo em `.tres`; de → para em "Decisões", itens 179 a 186)

| Meta do documento | Antes | Agora (mediana de 40 partidas do robô) |
|---|---|---|
| 15 a 18 níveis por partida | 45 | **18** |
| Cerca de 1 subida por minuto | 3,8 | **1,45** de luta (cerca de 1,1 contando os menus) |
| 1 a 2 compras por loja, no meio do jogo | 5,5 | **2,4** (o robô compra tudo o que pode pagar) |
| Partida de 13 a 15 minutos | 11,4 min de luta | **11,8 min** de luta (11,2 a 12,6), mais o tempo de cartas e lojas |
| Primeira elite e "+25!" antes de 2 min | 61 s | **58 s** (52 a 65) |
| Horda crescendo nos primeiros 15 s | de 5 para 9 em 10 s | de 5 para **9 em 10 s e 19 em 20 s** |

- **Duração:** o robô fecha cartas e lojas na hora. São cerca de 17 cartas e 14 lojas; com 5 s em cada carta e 8 s em cada loja, uma pessoa fica perto de 15 minutos. É estimativa: o playtest confirma.
- **Fúria:** cortei a horda para 8 aliados no meio da onda 6, 9 ou 12. O robô virou o jogo (sobreviveu às duas ondas seguintes) em **19 de 24** testes. É possível, mas não garantido.
- **Nenhuma compra ganha sozinha:** as relíquias e os Totens aparecem em 45% a 55% de vitórias, perto da média geral.

### 3. Primeiras ondas

Em 40 seeds novas (241 a 280), só com as 3 primeiras ondas:

| Robô que desvia | Antes | Agora | Meta |
|---|---|---|---|
| Iberê, derrotas até a onda 3 | 2 de 40 | **1 de 40** | no máximo 1 |
| Jaci, derrotas até a onda 3 | 0 de 40 | **0 de 40** | no máximo 1 |

O "antes" é das seeds 141 a 180. Nas 40 partidas inteiras da dificuldade final (seeds 281 a 320), o Iberê também não perdeu nenhuma até a onda 3.

A onda 1 ficou só com movimento e aura: altares e avisos de tribo começam na onda 2.

### 4. Dificuldade final

Em 40 seeds novas (281 a 320), com o Iberê e sem nada desbloqueado:

| Robô | Resultado | Meta |
|---|---|---|
| Desvia | **venceu 18 de 40 (45%)**; 39 de 40 chegam à onda 10 | 30% a 50% |
| Parado | **morreu até a onda 6 em 40 de 40** | sempre |

O robô que desvia perde na onda 4 (1 vez), na 12 (5), na 14 (6) e na Cuca (10). A primeira tentativa de ajuste deu 3 em 16 e foi descartada.

**Jaci** (só para informação, 16 seeds novas, 321 a 336): venceu **9 de 16 (56%)**. É um pouco mais fácil que o Iberê, mas 16 partidas são poucas para ajustar; deixo a decisão para o coordenador.

### 5. Os piores momentos

O benchmark ganhou 6 cenários: onda 14 com 2 elites e todos os tipos, fase 2 da Cuca com 150 corpos, purificações em cadeia, as seis Oferendas juntas, Lua Cheia com Fogo-Fátuo, e o replay. Rodam com `tools/benchmark.sh --all` ou dentro do jogo (F9 e depois Espaço). Resultados na seção "Benchmark".

### 6. Correções e casos de borda

- **Trocar de aba ou de janela** abre a pausa; na Web e no celular, o som também para.
- **Fim da partida com carta ou loja abrindo:** nenhuma tela aparece mais por cima do resultado.
- **Vencer e perder no mesmo instante:** vale o que aconteceu primeiro, sem duas telas.
- **Som estourando:** com a horda cheia, a música da Cuca e uma purificação juntas, a mistura passava 5 dB do teto e podia estalar. Agora há folga, e nenhum ponto da luta final chega ao limite.
- **Erro na versão de produção:** um script de depuração citava o benchmark, que fica fora do pacote, e o jogo registrava um erro ao abrir (sem travar). Corrigido. Agora **toda exportação abre o pacote pronto, fora do projeto**, e recusa se aparecer qualquer erro.
- **Horda branca na entrada do chefe:** se a horda estivesse piscando (Grito da Mata) quando o chefe entrava, ficava branca a cena inteira. Achado revendo o vídeo; corrigido, com teste.
- Testados sem problema: subir de nível durante a câmera lenta, pausar na entrada do chefe, Oferenda com poucas unidades, horda cheia durante a purificação e Maldição da Cuca com horda pequena.

### 7. Legibilidade com a câmera no ponto mais afastado

Conferi a onda 14 e a fase 2 da Cuca com o exército espelho: aliados, inimigos, marcas no chão, Guardião e caldeirões continuam fáceis de separar. Capturas em `docs/screenshots/etapa-11/`.

### 8. Playtest com pessoas novas

`PLAYTEST.md` tem o roteiro do 3º playtest: o que observar sem explicar, as perguntas para quem nunca viu o jogo e onde ficam os arquivos de telemetria. **O veredito está pendente** e não bloqueia, como o coordenador definiu.

### 9. Vídeo com som

`docs/videos/etapa-11_titulo-ate-onda-5.mp4`: da tela inicial até o fim da onda 5 (Lobisomem recrutado), com o robô jogando.

### Resultado das validações da Etapa 11 na nuvem

- `tools/validate.sh`: zero erros e zero avisos (474 arquivos).
- `tools/test.sh`: **357 testes passaram, 0 falharam**.
- Benchmark: passa nos 7 cenários (seção "Benchmark").
- Web e Windows, de produção e de depuração: aprovados pela checagem automática, que agora também abre o pacote.

## Anexo: o que foi feito na Etapa 10

Trabalho feito numa sessão na nuvem (Linux, sem tela), com a mesma Godot **4.8.stable.official.6b1d9928d**.

### 1. Música e sons, sem trabalho manual

Os sites de faixas livres são bloqueados na nuvem, então **compus e sintetizei tudo por código** (`tools/generate_music.py`). Nada é copiado: sem amostras, loops nem melodias de terceiros. Licença CC0.

- **Partida em 4 camadas** que tocam juntas e entram com a Força da Legião: base (alfaias, berimbau, ganzá), percussão cheia (a partir de 10), melodia (a partir de 45) e festa (a partir de 170). A troca é suave.
- **Temas próprios:** menu, entrada de chefe, luta de chefe, Cuca (uma cantiga de ninar que desafina), vitória e derrota.
- **Sons finais** no mesmo tom da música, inclusive a Oferenda de cada tribo, a risada do Pedro Malasartes e os cliques dos menus.
- **Volumes** separados: geral, música e efeitos.

### 2. Menus

Uma paleta só (noite, roxo e dourado) e duas fontes livres: Fredoka nos textos e New Rocker nos títulos.

- **Título:** Cuca rindo, slogan e os botões Jogar, Desafio Diário (com cadeado até vencer uma vez), Código, Caderno, Opções e Sair (some na Web).
- **Escolha do guardião**, com silhueta de quem está bloqueado e o que falta para liberar.
- **Opções:** 3 volumes, tela cheia (só no computador), idioma, qualidade, números de dano, tremor reduzido e contador de FPS. Ficam salvas e valem ao abrir o jogo.
- **Pausa, loja, cartas de nível, Caderno, código e resultado** refeitos no mesmo estilo.
- **Controle:** os testes novos descobriram que o botão **A não acionava nada** em nenhum menu, porque o Godot não liga esse botão sozinho. Corrigido: A confirma, B volta. Um teste atravessa todos os menus só com o controle.

### 3. HUD e chefes

- Vida com número, Força da Legião grande e pulsando, onda e tempo, Luz, e **ícones com recarga** de formação, Oferenda e habilidade. No celular, os ícones e a recarga ficam nos próprios botões.
- **Nome do chefe** escrito dentro da faixa preta da entrada. **Barra do chefe** fina, embaixo; se o chefe passar por trás dela, ela muda de lugar sozinha. A Força da Legião fica transparente quando um chefe está atrás.
- **Tela final:** os números ficam sobre um painel escuro.
- Cada criatura nova é apresentada uma vez por partida ("Saci na sua horda: o travesso de uma perna só!").

### 4. Horda cheia

Antes, 100 aliados viravam uma mancha amarela. Agora cada criatura tem **contorno escuro** e **um tom próprio** dentro da família quente do time: Sapo ouro-velho, Morcego bronze, Onça dourada com pintas, Saci castanho, Curupira âmbar e Mula cor de couro. O brilho caiu quase pela metade, a flor dos veteranos não ofusca mais e o redemoinho dos Sacis ficou transparente. Aliado e inimigo continuam fáceis de separar (quente com contorno escuro × roxo com contorno claro). **Antes e depois:** `docs/screenshots/etapa-10/horda-cheia_*.jpg`.

De quebra, corrigi os números de dano, que terminavam como uma mancha preta.

### 5. Zip de produção limpo

`bot.html` e qualquer arquivo de teste ficaram fora. Toda exportação passa por `tools/check_export.py`, que **falha** se houver teste, ferramenta, página de depuração ou arquivo fora da lista. A versão de produção também ignora as opções de linha de comando do robô.

### 6. Português e inglês

Todo texto visível tem as duas línguas, e a troca vale na hora, até com o jogo pausado. Em inglês, os nomes brasileiros ganham uma descrição curta. Um teste procura texto fixo no código e nas cenas, chave sem tradução e chave que ninguém usa.

### Resultado das validações da Etapa 10 na nuvem

- `tools/validate.sh`: zero erros e zero avisos (471 arquivos).
- `tools/test.sh`: **342 testes passaram, 0 falharam**.
- Benchmark: passa em todos os cenários (seção "Benchmark").
- Capturas conferidas em 1280×720, 1280×800, 1920×1080 e em tela de celular (1600×740).

## Anexo: o que foi feito na Etapa 9

Trabalho feito numa sessão na nuvem (Linux, sem tela), com a mesma Godot **4.8.stable.official.6b1d9928d**.

### Parte 1: correção do coordenador

**1. Qualidade no celular.** O jogo agora reconhece celular e tablet pelo navegador: sistema, tela de toque e tamanho da tela. O iPad, que se identifica como Mac, é reconhecido porque aceita vários toques. Testado em 7 aparelhos simulados: iPhone, Android, iPad e dois navegadores com toque simulado abriram em **Baixa**; computador e Mac de verdade, em **Alta**. Quem escolhe a qualidade no menu continua com a própria escolha.

**2. Marcas no chão.** Agora são desenhadas por cima da horda, em vermelho-carmim, com uma borda clara grossa e outra escura por fora, e um preenchimento que cresce até o golpe. Conferidas nas ondas 4, 11 e 15 e em tela de celular (`docs/screenshots/etapa-09/marcas_*.png`).

**3. Ondas 3 a 6 mais suaves.** Marcas mais fracas no começo (80%, 55%, 70% e 90% da força nas ondas 3, 4, 5 e 6), menos botes na onda 4 e caçadores mais tarde. O robô parado não morre mais sempre na onda 4, e continua morrendo até a onda 6 (tabela na Parte 6).

**4. Começo da Jaci.** A Aura dela passou de 4,0 para **4,6 m** (a do Iberê é 5 m). Medido com a versão final, nas mesmas 40 seeds (21 a 40 e 121 a 140): até a onda 3, o robô que desvia perdeu **4 vezes com a Jaci e 4 com o Iberê**. A horda dela ainda cresce mais devagar: aos 40 s, 30 aliados em média, contra 40 dele (seeds 21 a 40).

### Parte 2: a Cuca completa (onda 15)

- **Fase 1:** feitiços marcados no chão e 3 caldeirões com barra de vida. Antes de roubar aliados, o caldeirão **treme, transborda e brilha**; no golpe, ele salta com um clarão roxo.
- **Fase 2 (metade da vida):** o exército espelho sobe do chão com câmera lenta, clarão roxo e a câmera se afastando.
- **A decisão:** quebrar os caldeirões purifica o exército espelho em massa, com o efeito completo da Onda de Purificação.
- **Vitória:** o sol nasce, uma faixa de luz atravessa a arena e cada inimigo que ela toca vira dourado. Só depois aparece o resultado.
- **16 falas em balão**, em português e inglês, numa lista editável (`data/cuca_voice.tres`): quando a horda cresce (40, 110, 220, 380 e 560 de Força), quando um chefe dela é recrutado, na entrada, na fase 2, nos roubos, nos caldeirões, na derrota e na vitória dela. São raras: pelo menos 14 s entre uma e outra, menos nas falas importantes da luta.

### Parte 3: personalidade e impacto

- **Saci e o gorro:** de vez em quando, um Saci aliado rouba o gorro de um inimigo, ri e some num redemoinho. É só visual e não muda a partida.
- **Revisão de impacto:** golpes, mortes, conversões, fusões, subir de nível, compras, Oferendas, chefes, altares, vitória e derrota têm som, partícula e impacto. Os sons continuam provisórios até a Etapa 10.
- **Tremor reduzido:** a opção já existe no save. O botão entra na Etapa 10, com a tela de opções.

### Parte 4: replay, resultado e Card da Partida

- **Replay do melhor momento:** o jogo guarda os segundos em volta da maior purificação da partida e passa em câmera lenta na tela de resultado. Usa **0,4 MB** de memória (o limite era 20 MB).
- **Tela de resultado nova:** números da partida, MVP da horda (a criatura que mais causou dano), replay, código e os botões Jogar de novo, Card da Partida, Caderno e Voltar ao menu.
- **Card da Partida**, em 16:9 e 9:16: maior purificação, Força máxima, ondas, guardião, MVP e código. No computador, salva em `user://cards/` e tem o botão **Abrir pasta**. Na Web, o navegador baixa a imagem (testado no Chromium).

### Parte 5: Código de Desafio e Desafio Diário

- **Código de Desafio**, como `JACARE-8701`: guarda a seed, o guardião e o modo. São 80 mil partidas possíveis para cada guardião e modo. Digitar o código no menu abre a mesma partida: mesmas ondas, cartas e ofertas. Código inválido mostra um aviso.
- A tela do código tem **teclado próprio**, porque o teclado do celular não abre dentro do jogo no navegador.
- **Cartas e loja não dependem mais do que cada um já liberou.** Se um amigo ainda não tem uma relíquia, só ela é trocada; as outras ofertas continuam iguais.
- **Desafio Diário** (liberado ao vencer): a mesma partida para todo mundo no mesmo dia. O recorde do dia é a maior Força da Legião; aparece no menu e no resultado.
- **Noite Eterna** já existia desde a Etapa 8 e continua no menu.

### Parte 6: os dois robôs, em 20 seeds novas

Medição final nas **seeds 121 a 140**, que não foram usadas em nenhum ajuste, sem invencibilidade e com o Iberê:

| Seed | Parado | Desvia | | Seed | Parado | Desvia |
|---|---|---|---|---|---|---|
| 121 | onda 4 | onda 14 | | 131 | onda 6 | **venceu** |
| 122 | onda 4 | onda 3 | | 132 | onda 6 | onda 14 |
| 123 | onda 6 | onda 15 | | 133 | onda 6 | onda 15 |
| 124 | onda 6 | **venceu** | | 134 | onda 4 | onda 4 |
| 125 | onda 4 | onda 14 | | 135 | onda 4 | onda 14 |
| 126 | onda 4 | **venceu** | | 136 | onda 6 | onda 15 |
| 127 | onda 6 | onda 15 | | 137 | onda 4 | onda 12 |
| 128 | onda 6 | **venceu** | | 138 | onda 6 | **venceu** |
| 129 | onda 6 | **venceu** | | 139 | onda 6 | onda 9 |
| 130 | onda 6 | **venceu** | | 140 | onda 6 | **venceu** |

| | Meta | Resultado |
|---|---|---|
| Parado | morrer até a onda 6 | **20 de 20**: 7 na onda 4 e 13 na onda 6 |
| Desvia | vencer de 30% a 50% | **8 de 20 (40%)**; 17 de 20 chegaram à onda 10 |

- **Como cheguei aqui:** a primeira medição em seeds novas (101 a 120) deu **12 vitórias em 20 (60%)**, acima da meta. Apertei a luta da Cuca, descartei essas seeds e medi de novo em outras 20. O número que vale é o da tabela.
- **Margem:** com 20 partidas, o acaso pesa. Uma nova rodada pode dar de 6 a 10 vitórias sem nada ter mudado.
- O robô parado também jogou as seeds 101 a 120: morreu até a onda 6 em 20 de 20, e só 4 delas na onda 4.
- **Onde o robô que desvia perde:** 4 na Cuca, 4 na onda 14, 1 na 12, 1 na 9 e 2 nas ondas 3 e 4.

**O que mudou nas ondas 12 a 15:** botes, caçadores e chuvas um pouco mais seguidos; a onda 13 repete a emboscada e a matilha; a Cuca ataca a cada 2,4 s, e não mais 3 s; e os feitiços marcados dela crescem 14% por onda, como as outras marcas (antes, 8%). O tempo de aviso não mudou.

### Resultado das validações da Etapa 9 na nuvem

- `tools/validate.sh`: zero erros e zero avisos (447 arquivos).
- `tools/test.sh`: **318 testes passaram, 0 falharam**.
- **Um erro raro corrigido:** numa rodada, um teste falhou porque a partida começou congelada. Se uma carta de nível abria no mesmo instante em que a partida anterior era descartada, a pausa ficava ligada. Agora toda partida desliga a pausa ao começar, e há um teste para isso.
- Benchmark: seção "Benchmark", mais abaixo. Passa em todos os cenários, inclusive na fase 2 da Cuca com 150 corpos e com o replay.
- **Versão Web** aberta no Chromium: menu, escolha do guardião e partida sem erros; o Card foi baixado como imagem.
- **Código de Desafio:** testado ida e volta com muitas seeds e com códigos errados. A mesma seed dá as mesmas 3 primeiras ondas, cartas e ofertas, mesmo com desbloqueios diferentes.
- **Vídeo:** `docs/videos/etapa-09_cuca-replay-card.mp4` (1 min 17 s, 20,6 MB). Mostra a luta inteira da Cuca, o amanhecer, o replay e o Card. O robô joga **sem invencibilidade**. A gravação começa direto na onda 15, com o Guardião no nível 40 e uma horda montada para isso (seed 314).
- **Capturas:** `docs/screenshots/etapa-09/` (marcas, luta da Cuca, resultado, menu, código e os dois Cards).

## Anexo: o que foi feito na Etapa 8

Trabalho feito numa sessão na nuvem (Linux, sem tela), com a mesma Godot **4.8.stable.official.6b1d9928d**.

### Parte 1: habilidade do jogador

**1. Ataques com aviso no chão.** O aviso fica visível por 0,8 a 1,4 s, desenhado **por cima da horda**, e o golpe **atravessa os aliados**. Quem está fora da marca não leva nada.

| Ataque | Forma | Aviso | Quem faz | Começa |
|---|---|---|---|---|
| Salto da elite | círculo de 3 m | 1,15 s | elites | onda 3 |
| Bote da Onça | faixa de 13 m | 0,95 s | Onças | onda 4 |
| Bote do caçador | faixa curta, 7,5 m | 0,8 s | caçadores | onda 4 |
| Galope da Mula | faixa de 17 m | 1,1 s | Mulas | onda 11 |
| Garras do Lobisomem (3 + 2 faixas em leque) e salto | faixas e círculo | 0,95 s | Lobisomem | onda 5 |
| Cruz de fogo (3 + 1 faixas) e mergulho | faixas e círculo | 1,1 s | Boitatá | onda 10 |
| Feitiços em círculo e cruz de raios (2 + 1) | círculos e faixas | 1,2 a 1,3 s | Cuca | onda 15 |

- Onça e Mula inimigas **não atacam mais o Guardião de surpresa**: param, piscam, marcam e só então correm.
- O golpe marcado sai mesmo se quem marcou morrer; as marcas dos chefes somem quando eles são derrotados.

**2. Caçadores** (a partir da onda 4): vermelhos da cabeça aos pés, com contorno pulsante e sombra vermelha. Passam por entre os aliados, só perseguem o Guardião e dão botes curtos marcados. São um pouco mais lentos que ele (5,3 contra 6 m/s). Purificados, viram aliados comuns.

**3. A horda absorve no máximo 2 golpes por segundo.** O resto acerta o Guardião.

**4. Nenhum golpe tira mais de 30% da vida máxima**, com 0,5 s de invencibilidade depois de cada um.

**5. Ondas 6 a 14 com ameaças próprias**, além de inimigos em grupos maiores:

| Onda | O que ela tem de diferente |
|---|---|
| 6 | Sacis caçadores e a **Matilha** (4 caçadores juntos) |
| 7 | **Emboscada**: 20 Sapos fecham um círculo com uma saída |
| 8 | **Chuva de feitiços**: 10 círculos em sequência |
| 9 | Botes em dupla e emboscada de 10 Onças |
| 11 | **Estouro da boiada**: 5 faixas atravessam a arena, com uma livre |
| 12 | Saltos de elite mais rápidos e chuva de 18 feitiços |
| 13 | Botes em trio, emboscada de 14 Onças e matilha de 5 |
| 14 | Estouro de 6 faixas, chuva e grupos de 3 caçadores |

Cada novidade tem uma frase curta na primeira vez ("Caçadores! Os vermelhos ignoram a horda e só querem você", por exemplo).

**6. Dois robôs, 10 sementes cada, sem invencibilidade** (`tools/robots.sh`):

| Semente | Parado | Desvia |
|---|---|---|
| 1 | onda 4 | onda 12 |
| 2 | onda 4 | onda 12 |
| 3 | onda 4 | onda 14 |
| 4 | onda 4 | venceu |
| 5 | onda 4 | onda 14 |
| 6 | onda 4 | onda 14 |
| 7 | onda 4 | venceu |
| 8 | onda 4 | onda 12 |
| 9 | onda 4 | venceu |
| 10 | onda 4 | onda 14 |
| **Meta** | morrer até a onda 6 em 8 ou mais | chegar à onda 10 em 7 ou mais; vencer de 3 a 5 |
| **Resultado** | **10 de 10** | **10 de 10** chegaram; **3** venceram |

- **Ressalva:** ajustei as ondas 11 a 15 em várias tentativas, sempre olhando estas 10 sementes. Em outras 10 (11 a 20), com o mesmo ajuste, o robô venceu **8**. Somando tudo, **11 de 20** (55%), um pouco acima da faixa de 30% a 50%; 20 de 20 chegaram à onda 10.

- O robô que desvia só usa o que um jogador vê, demora 0,4 s para reagir a uma marca e, em 1 de cada 7, se distrai por mais 0,45 s.
- Todos os números ficam em `data/hazards/`, `data/hunter_config.tres` e nas ondas (`data/waves/`).

### Parte 2: visual e desempenho

**7. Guardião sempre visível.** Contorno claro, um anel azul que gira no chão e 1,1 m de espaço livre em volta dele (os aliados escorregam para fora). Ele é desenhado por cima da horda e das marcas vermelhas.

**8. Cores dos times fixas.** As criaturas usam uma luz própria: o amanhecer pinta a floresta, mas inimigo continua roxo e aliado continua dourado em todas as ondas. As bordas agora são claras: dourado pálido nos aliados, lilás nos inimigos. O conversível mantém a borda dourada grossa que pulsa.

**9. Exército espelho com pelo menos 100 corpos** quando a horda está cheia. A Cuca troca veteranos por cópias de nível menor com a mesma Força total (1 de nível 3 = 3 de nível 2 = 9 de nível 1). O limite de 250 inimigos continua.

**10. Qualidade Alta e Baixa**, no menu de pausa. A Baixa tira o contorno das criaturas, usa malhas simples (109 a 240 triângulos) e metade do cenário; as cores dos times e o pulso dourado do conversível passam para o próprio corpo. É o padrão no celular.

| Pico de triângulos (120 aliados + 250 inimigos) | Luta normal | Batalha final | Limite |
|---|---|---|---|
| Alta | 350 mil | **377 mil** | 400 mil |
| Baixa | 114 mil | **134 mil** | 200 mil |

**11. Avisos sem sobreposição.** As frases ficam embaixo, uma de cada vez, em fila; esperam o texto gigante, a entrada do chefe e os menus. O texto gigante saiu de cima do Guardião. Na entrada do chefe, as barras e os botões somem. O botão de toque da **Oferenda** já existia e foi conferido em tela de celular; ganhou a companhia do botão de **Pausa**.

O **menu de pausa** (Esc, Start ou o botão no canto) é provisório: continuar, qualidade, números de dano, Caderno, recomeçar e voltar ao menu. As **setas dos altares** também desviam das frases, dos botões de toque e umas das outras.

### Parte 3: conteúdo de `docs/prompts/Etapa-08.md`

**12.1. Relíquias 7 a 12:** Fogueira dos Ancestrais, Cocar do Cacique, Fogo-Fátuo, Lua Cheia, Pacto com a Noite e Coração da Mata. São 12 no total.

**12.2. Cinco evoluções de arma.** Arma no nível 5 + a relíquia certa = carta dourada na próxima subida de nível.

| Arma | Relíquia | Evolução |
|---|---|---|
| Zarabatana | Olho da Coruja | Dardo da Coruja: ricocheteia entre 3 inimigos |
| Maracá | Pena do Uirapuru | Canto do Uirapuru: atordoados e fracos viram aliados |
| Boleadeira | Escama da Iara | Rede da Iara: prende todos em volta e puxa para a aura |
| Tambor de Guerra | Dente do Lobisomem | Tambor do Lobisomem: +50% de dano e roubo de vida para a horda |
| Fogo de Tocha | Fogo-Fátuo | Trilha do Boitatá: o rastro vira uma serpente que caça |

**12.3. Altares da Mata.** 1 ou 2 por onda, com feixe de luz e seta na borda da tela. Ficar dentro do círculo ativa.

| Altar | A partir da | O que faz |
|---|---|---|
| Altar de Luz | onda 1 | 3 s parado: a aura dobra por 10 s |
| Baú do Malasartes | onda 2 | paga Luz e ganha um prêmio, ou uma pedra e uma piada |
| Altar do Desafio | onda 3 | chama uma elite extra; a vitória vale uma relíquia grátis na loja seguinte |
| Altar Corrompido | onda 8 | purificar leva 8 s (mais rápido com muitos aliados) e atrai uma leva extra; rende Luz |

**12.4. Eventos raros.** Elite Dourada: 1% de chance por elite, com feixe e brilho próprios; ao cair, converte todos os inimigos da tela (24 m em volta do Guardião) e rende 50 de Luz. Maldição da Cuca: 15% de chance nas ondas 12 a 14; ela surge rindo no céu e **um quarto da horda vira inimigo de novo** (dá para reconverter).

**12.5. Pedro Malasartes** na loja: retrato e frases próprias ao entrar, comprar, trocar as ofertas e quando falta Luz.

**12.6. Caderno de Lendas**, com os 12 desafios. O que está bloqueado aparece como silhueta, com a dica. Abre pelo menu inicial, pela pausa e pela tela final.

| # | Desafio | Libera |
|---|---|---|
| 1 | Chegar à onda 5 | Olho da Coruja |
| 2 | 50 de Força da Legião | Tambor de Guerra |
| 3 | Derrotar o Lobisomem | Jaci |
| 4 | Converter 25 numa Purificação | Coração da Mata |
| 5 | Ter uma unidade de nível 3 | Fogo de Tocha |
| 6 | 5 Oferendas numa partida | Fogo-Fátuo |
| 7 | Derrotar o Boitatá | Lua Cheia |
| 8 | 3 Altares numa partida | Pena do Uirapuru |
| 9 | Vencer | Desafio Diário (Etapa 9) e Noite Eterna |
| 10 | Vencer com 27 de Força de uma tribo | visual Horda Encantada |
| 11 | Vencer sem usar o Escudo | Pacto com a Noite |
| 12 | Ver uma Elite Dourada | visual Guardião Dourado |

**12.7. Salvamento** (`user://save.json`): desbloqueios, desafios, recordes, visuais, qualidade e números de dano. Testado na nuvem: continua depois de fechar e reabrir, também na **versão Web** (navegador de teste, página recarregada). Arquivo ausente, incompleto ou estragado não quebra o jogo: ele guarda uma cópia e usa o backup ou o padrão.

**12.8. Atalhos de teste:** F6 zera o progresso, F7 libera tudo, F8 chama uma Elite Dourada. No celular, a versão de teste tem dois botões no menu inicial.

**12.9. Jaci, a Caçadora (opcional, feita).** Modelo próprio, **Arco da Lua** (a flecha atravessa 4 inimigos; só dela), **Chamado** (a cada 12 s a horda dispara 6,5 m à frente e golpeia ao chegar) e +15% de dano dos aliados. O desafio 3 a libera, e a escolha aparece ao tocar em **Jogar**.

**Cortados pelo coordenador:** Dons Tribais e evoluções de tribo.

O **menu inicial** é provisório: Jogar, modo, Caderno e qualidade. O definitivo é da Etapa 10.

### Resultado das validações da Etapa 8 na nuvem

- `tools/validate.sh`: zero erros e zero avisos (416 arquivos).
- `tools/test.sh`: **278 testes passaram, 0 falharam**.
- Robôs: tabela da Parte 1, medida **com tudo desta etapa ligado**.
- Jaci: o robô que desvia jogou 10 sementes até a onda 5, sem nenhum erro; morreu na onda 3 em 2 delas (o Iberê, em nenhuma).
- Benchmark: seção "Benchmark", mais abaixo.
- **Versão Web** aberta no Chromium: menu inicial, escolha do guardião e partida, sem erros no console. O salvamento continua lá depois de recarregar a página.
- **Vídeo** do robô desviando, **sem invencibilidade**: `docs/videos/etapa-08_desviando.mp4` (1 min 50 s, 16,6 MB). Ondas 4, 5 (Lobisomem), 8, 11 (estouro da boiada) e 15 (Cuca). Cada trecho começa direto na onda, com uma horda montada para a gravação. Na onda 11 ele leva um golpe.

## Anexo: o que foi feito na Etapa 7

Trabalho feito numa sessão na nuvem (Linux, sem tela), com a mesma Godot **4.8.stable.official.6b1d9928d**. Fotos em `docs/screenshots/etapa-07/`; vídeos em `docs/videos/`.

### 1. Modelos (feitos pelo próprio projeto, licença CC0)

- **Nada para o Diogo baixar.** O prompt permitia pacotes prontos (Kenney, Quaternius) ou modelos feitos de formas simples. A nuvem não alcança esses sites, então todos os modelos são **construídos por código** (`tools/build_models.sh`) e salvos em `assets/models/`. Lista completa no `CREDITS.md`.
- **Criaturas**, uma malha por tipo (304 a 461 triângulos): Sapo gorducho, Morcego de asas largas, Onça com pintas, **Saci de gorro vermelho e uma perna só**, **Curupira de cabelo de fogo e pés virados para trás**, **Mula com chamas no lugar da cabeça**.
- **Veteranos**: +25% de tamanho por nível (como antes), mais uma **coroa de folhas** (nível 2) e uma **flor branca** (nível 3). As duas ficam dentro da mesma malha e o shader as esconde nos níveis menores, então não custam draw call.
- **Iberê** (cocar de penas brilhantes e cajado de luz), **Lobisomem** curvado com garras e juba, **Boitatá** (cabeça e corpo em chamas), **Cuca** (focinho de jacaré, cabelo loiro, chapéu torto) e os **caldeirões**. Os chefes olham para o Guardião na entrada.

### 2. Cores, contorno e animação (só no shader)

- **Aliados dourados, inimigos roxos com olhos brilhando**, até no fogo (laranja no aliado, magenta no inimigo). O roxo que escorre na conversão, o brilho de quem pode ser convertido e a aura das elites continuam.
- **Contorno** em tudo o que importa: escuro nos aliados e no Guardião, cinza nos inimigos, **dourado grosso em quem vira aliado**, roxo nas elites. A espessura acompanha o zoom.
- **Chefes legíveis no meio da briga**: o piscar branco de quem apanha agora descansa entre um golpe e outro (antes o chefe ficava branco o tempo todo), e os golpes que chegam juntos num chefe ou caldeirão **somam num número só**, em vez de empilhar e tapar o rosto dele.
- **Aliado enfeitiçado continua dourado**: a cor do feitiço entra em faixas (antes somava com o dourado e virava branco).
- **Movimento**: quem anda pula, balança e se estica; quem para respira; asas batem, patas andam, chamas tremem. Nenhum esqueleto e nenhum `AnimationPlayer` (há teste que procura).

### 3. Clareira e luz

- **Clareira 60×60 m** com chão verde-azulado em triângulos, capim, samambaias e cogumelos que brilham. Em volta, árvores, palmeiras e arbustos; o lado sul, perto da câmera, só tem plantas baixas, para nunca tapar o Guardião.
- **Pedras e troncos exatamente sobre os círculos de colisão** (há teste).
- **Luz da noite ao amanhecer** em `data/lighting_config.tres`: a cada onda a cor da luz, do ambiente e da névoa anda um passo, em 5 s, do roxo (onda 1) ao laranja (onda 15).
- **Defeito antigo corrigido**: a luz da lua apontava de baixo para cima desde a Etapa 1, e só a luz ambiente iluminava o jogo.

### 4. Legibilidade

Fotos tiradas do jogo de verdade com `tools/screenshots.sh` e conferidas uma a uma: onda 1, onda 8 (100 aliados e 150 inimigos) e onda 15 (Cuca e exército espelho), as duas últimas com a câmera afastada. Dourado e roxo se separam bem nas três. **Ponto fraco**: com mais de 100 aliados colados no Guardião, o miolo da horda vira uma massa dourada; dá para saber que são aliados, mas não para contar as criaturas.

### 5. Custo da arte

- **CPU: igual a antes.** Tudo na arte é feito pela placa de vídeo; a multidão continua em 3,1 ms e o custo real de um quadro em 3,4 ms.
- **Draw calls: iguais** (38), porque cada criatura é uma malha só e o cenário também usa MultiMesh.
- **Triângulos: de 81 mil para 426 mil** (limite 500 mil); no pior quadro da batalha final, 492 mil. Não há folga para modelos mais detalhados.
- **Contorno**: custa 6 draw calls, 174 mil triângulos e cerca de 8% do tempo de desenho por software (125 contra 116 ms por quadro). Coube no orçamento, então **ficou em todas as unidades**. Se faltar FPS, `unit_outline` em `data/crowd_config.tres` desliga o das criaturas (Guardião e chefes continuam com o deles).
- **Atenção à placa de vídeo**: sem placa, na nuvem, desenhar um quadro passou de 41 para 125 ms (3 vezes mais). Esse número não vale como FPS, mas mostra que **a placa de vídeo trabalha bem mais que na Etapa 6**. Numa placa de PC deve sobrar; **no celular é o maior risco**, e só o F9 num aparelho real responde. As plantas respondem por cerca de 10% desse tempo, o contorno por 8% e a névoa por quase nada: o grosso são as próprias criaturas.

### 6. Robô sem invencibilidade (10 sementes, depois da arte)

| Medida (10 sementes, 1 a 10) | Antes das correções | Depois das correções | Etapa 6 completa | **Etapa 7 (com a arte)** |
|---|---|---|---|---|
| Passaram da onda 5 | 3 de 10 | 8 de 10 | 10 de 10 | **10 de 10** |
| Chegaram à Cuca (onda 15) | — | — | 10 de 10 | **10 de 10** |
| Venceram a partida | — | — | 5 de 10 | **5 de 10** (as mesmas: 1, 3, 4, 6 e 9) |

- **A arte não muda a luta.** Comparei o registro das partidas das Etapas 6 e 7: as mesmas mortes, fusões, vida e golpes nos chefes. Só oscila o instante em que a Luz do chão é recolhida (também oscila rodando o mesmo código duas vezes).

### Resultado das validações da Etapa 7 na nuvem

- `tools/validate.sh`: **OK, zero erros e zero avisos** (301 arquivos, cena principal por 300 frames).
- `tools/test.sh`: **OK, 198 de 198 testes.** Novos: malha e material de cada unidade, limite de triângulos, ausência de esqueletos, modelos sobre os círculos de colisão, plantas fora do caminho, luz por onda.
- `tools/benchmark.sh`: **OK** em todas as variações (tabela em "Benchmark").
- Exportação Web: as versões release e debug abrem no Chromium da nuvem **sem erros**; o benchmark F9 roda até o fim (multidão 5,2 ms, custo real de um quadro 5,9 ms, 38 draw calls, 413 mil triângulos). O FPS de lá (3) é desenho por software e não vale.
- **FPS no Windows e no navegador de verdade: não medido** (depende do PC do Diogo).

## Anexo: o que foi feito na Etapa 6

Trabalho feito numa sessão na nuvem (Linux, sem tela), com a mesma Godot **4.8.stable.official.6b1d9928d**. Números conferidos com `docs/Folkhorde_Design_v3.1.md` (seções 6, 7, 8, 9 e 12); o que o documento não dá, eu escolhi e deixei num `.tres` (lista em "Decisões e desvios").

### 0. Correções do coordenador (antes da etapa)

- **Escudo** mantém o anel e só luta com quem chega perto; **Investida e Caçada** deixam uma guarda de 12 aliados colada no Guardião (sempre pelo menos 8 a até 3 m; há teste).
- **Cura de 25%** da vida máxima ao fim de cada onda (desvio do design, item 97).
- **Loja nunca toda "Esgotado"**; **nome do chefe** separado do nível; **clarão dourado**, mais curto e transparente.
- **10 sementes sem invencibilidade** (`tools/seeds.sh`): tabela em "Robô sem invencibilidade", abaixo.

### 1. Unidades: Curupira e Mula sem Cabeça

- **Curupira** (vida 35, dano 6, média, onda 8): deixa **pegadas** no chão; quem pisa fica confuso por 2 s e **anda para trás**.
- **Mula sem Cabeça** (vida 80, dano 12, onda 11): **galope em linha reta** que atravessa os inimigos e deixa um **rastro de fogo**.
- **Efeitos de chão** (`GroundEffects`): uma reserva fixa de zonas (pegadas, fogo, ácido, raízes, feitiços), consultada pela grade da multidão. Nenhum nó por segmento; um MultiMesh por aparência.
- Status por unidade (atordoar, prender, confundir, lentidão, fogo) guardados nos arrays do `CrowdManager`.

### 2. Bônus de tribo (3 / 9 / 27 de Força)

| Tribo | 3 | 9 | 27 |
|---|---|---|---|
| Sapos | +20% de vida | explosão de ácido ao morrer | metade volta como girino |
| Morcegos | +20% de velocidade | roubo de vida em dobro | revoada automática a cada 10 s |
| Onças | +15% de dano | bote a cada 2,5 s | bote atordoa 1 s |
| Sacis | redemoinho maior | redemoinho causa dano | redemoinhos próximos viram um tornado |
| Curupiras | confusão de 3 s | confusos levam +30% de dano | pegadas viram raízes |
| Mulas | rastro de fogo maior | imunes a lentidão | galopam juntas a cada 12 s |

Tudo em `data/tribes/`. O texto no canto só aparece quando falta pouco para um limiar ("Sapos 25/27") ou quando ele é atingido.

### 3. Oferenda (a partir da onda 6)

Shift (X no controle; botão no celular) sacrifica **10 de Força** da tribo mais numerosa e solta o efeito dela: chuva ácida, revoada, estouro das Onças, tornado de 4 s, raízes em todos os inimigos por 3 s ou estouro de fogo das Mulas. Recarga de 25 s, mostrada no HUD. Regra do sacrifício no item 104.

### 4. Relíquias, loja, armas, Dons e Grito da Mata

- **`RelicSystem`** com efeitos reutilizáveis (modificador, ao matar, ao morrer um aliado, ao converter, a cada X segundos, "enquanto a Força ≥ N"), ligados aos sinais do `EventBus`. São **6 relíquias**: as 4 de antes, mais a **Pena do Uirapuru** (recargas −20%) e o **Gorro do Saci** (1 em cada 5 mortes fora da aura também converte).
- **Loja**: 6 **Totens** (dobram a chegada daquela tribo nas próximas ondas; quem vem por causa do Totem chega com o brilho dourado) e **Treinar** (+3 de Força para os limiares; só da 3ª loja em diante). A raridade melhora com as ondas.
- **Armas**: Fogo de Tocha, Maracá, Boleadeira e Tambor de Guerra (6 no total). **Dons**: Passo Ligeiro, Elo da Tribo, Bênção da Fusão e Vigor do Guardião (8 no total).
- **Grito da Mata** (Espaço / A): a horda ganha +50% de velocidade e dano por 5 s, com recarga de 15 s. O Iberê também tem +1 m de aura.
- **Gancho dos Dons tribais**: `BoonData.tribal` e os pesos em `data/level_up_config.tres` já fazem esses Dons aparecerem mais nas ondas finais. O conteúdo é da Etapa 8.

### 5. Boitatá (onda 10)

Serpente de fogo feita de uma corrente de segmentos (um só MultiMesh). Ele **cerca** o Guardião, **cospe fogo em linha** (os aliados no caminho bloqueiam) e **mergulha** para voltar numa área marcada. Todos os segmentos podem ser atingidos. Derrotado, entra na Legião: dá voltas na borda da aura e queima quem chega perto. O tempo máximo é 90 s.

### 6. Cuca, versão simples (onda 15)

- **Fase 1**: feitiços em área (círculos e linha, sempre marcados antes) e **3 caldeirões** que roubam aliados a até 5 m (4 a cada 5 s). O aliado vira inimigo no mesmo lugar, com o mesmo nível.
- **Fase 2 (metade da vida)**: chama o **exército espelho**, com `min(60% da Força, 150 corpos)` na mesma proporção da sua horda, e reacende os caldeirões.
- **Destruir um caldeirão purifica** a parte dele do exército espelho; com todos destruídos, o exército inteiro vira aliado.
- **Vitória**: a Cuca some, a luz vira amanhecer e todos os inimigos ficam dourados. Depois aparece a tela de vitória.

### 7. Telas de vitória e derrota

Resultado, tempo, onda, maior Força, maior purificação, inimigos derrotados, convertidos, Oferendas usadas e "Jogar de novo". Os números vão no sinal `run_ended` (servirão ao Caderno e ao cartão da partida).

### 8. Robô sem invencibilidade (item 7 da correção)

| Medida (10 sementes, 1 a 10) | Antes das correções | Depois das correções | Etapa 6 completa |
|---|---|---|---|
| Passaram da onda 5 | **3 de 10** | **8 de 10** | **10 de 10** |
| Chegaram à Cuca (onda 15) | — | — | **10 de 10** |
| Venceram a partida | — | — | **5 de 10** (sementes 1, 3, 4, 6 e 9) |
| Erros no registro | 0 | 0 | 0 |

- A meta era 6 de 10 passando da onda 5. Em 30 sementes, antes e depois das correções: 7 de 30 e 22 de 30.
- A partida inteira dura de 653 a 714 s de jogo (**11 a 12 minutos**), sem contar a loja e as cartas, que o robô escolhe na hora.
- Lobisomem: 15 a 20 s. Boitatá: 24 a 52 s. Cuca (nas vitórias): 48 a 78 s. Maior Força: 642 a 1.014.
- Comando: `tools/seeds.sh --waves=15`. Também fiz passagens rápidas com `--autoplay-skip-to` até os chefes, sem erros.

### 9. Benchmark

Tudo dentro dos limites na nuvem, com a tabela em "Benchmark": a multidão leva 3,3 ms por tick (3,4 ms na batalha final). O benchmark ganhou a opção `--final`.

### Resultado das validações da Etapa 6 na nuvem

- `tools/validate.sh`: **OK, zero erros e zero avisos** (273 arquivos, cena principal por 300 frames).
- `tools/test.sh`: **OK, 187 de 187 testes.** Novos: limiares de tribo com Elo e Treinar, Oferenda (tribo mais numerosa, custo exato), gatilhos das relíquias, pesos dos Totens, tamanho do exército espelho, roubo de aliados sem trocar de índice, chefes e telas de fim.
- `tools/benchmark.sh`: **OK** nas cinco variações (tabela acima).
- Exportação Web: OK, abriu e rodou o benchmark no Chromium sem erros.
- **FPS no Windows e no navegador de verdade: não medido** (depende do PC do Diogo).

## Anexo: o que foi feito na Etapa 5

Trabalho feito numa sessão na nuvem (Linux, sem tela), com a mesma Godot **4.8.stable.official.6b1d9928d**. Números de jogo conferidos com `docs/Folkhorde_Design_v3.1.md` (seções 4, 8, 12 e 16); o que o documento não dá, eu escolhi e deixei num `.tres` (lista em "Decisões e desvios").

### 1. Desempenho primeiro (correção do coordenador)

Medi com um "profiler" próprio (`scripts/debug/perf_probe.gd`): cada sistema marca o tempo que gasta, e o benchmark e o robô escrevem linhas `PERF` no fim. Resultado no benchmark de 120 aliados + 250 inimigos (nuvem, sem janela, 30 s):

| Parte (por tick de física de 1/60 s) | Antes (Etapa 4) | Depois (Etapa 5, já com os efeitos novos) |
|---|---|---|
| Multidão: simulação | 3,48 ms | 2,66 ms |
| Multidão: escrita do buffer do MultiMesh | 0,12 ms | 0,14 ms |
| Armas (Zarabatana) | 0,010 ms | 0,03 ms |
| Projéteis | 0,054 ms | 0,006 ms |
| Sinais / eventos da multidão | 0,018 ms | 0,006 ms |
| Parâmetros de shader + visuais das armas + reposição do benchmark | 0,05 ms | 0,04 ms |
| Efeitos da Etapa 5 (partículas, números, barras, juice) | — | 0,03 ms |
| **Todos os scripts num tick de física** | **3,74 ms** | **2,95 ms** |
| Scripts do `_process` (interface, câmera, efeitos), por quadro | 0,05 ms | 0,09 ms |
| **Custo real de 1 quadro a 60 Hz (1 tick + 1 `_process`)** | **3,8–4,3 ms** | **2,9–3,2 ms** |
| Monitor "CPU por quadro" da Godot (o número de 7,7 ms) | 7,2–8,1 ms | **5,7–6,7 ms** |

- **De onde vinham os "3,5 ms fora da multidão"**: não eram armas, projéteis, Luz, interface nem sinais. Tudo isso somado dava **menos de 0,3 ms**. O monitor da Godot (`TIME_PROCESS + TIME_PHYSICS_PROCESS`) é atualizado uma vez por segundo com o **pior** quadro daquele segundo, e somar os dois piores exagera. O custo médio de verdade de um quadro era 3,8–4,3 ms, quase todo da multidão (a parte de mover e lutar, com a separação entre vizinhos).
- **O que eu otimizei**, dentro da arquitetura:
  - A grade espacial agora guarda uma cópia contínua de x, z, raio e "voa ou não" de cada unidade, na ordem das células, então a separação lê memória em sequência em vez de pular de índice em índice.
  - A separação é calculada para metade das unidades a cada tick, revezando (`separation_stride = 2` no `crowd_config.tres`), com o empurrão compensado (até `max_separation_strength = 0,7`), então a horda se espalha na mesma velocidade.
- O benchmark agora mostra também o **custo real por quadro** (`PERF cpu_frame_ms`) e os percentis do tick da multidão (p50 / p90 / p99), para não depender só do monitor pessimista.
- **Os efeitos da Etapa 5 cabem no orçamento**: partículas num conjunto fixo de 600 (no máximo 14 explosões por tick), 40 números de dano reaproveitados, 8 barras de elite, 16 tocadores de som com limite por som. O benchmark normal já roda com todos esses efeitos ligados.

### 2. Formação Investida (correção do coordenador)

- Agora a Investida é uma **cunha à frente do Guardião, na direção do movimento**: ponta a 8,5 m, depois 6 m e 3,5 m, com os aliados escalonados em "V". Antes ela ficava embolada em volta do Guardião porque os aliados não acompanhavam.
- O lugar de cada aliado na formação agora **adianta pela velocidade do Guardião** (os aliados vão para onde o Guardião vai estar, não para onde ele estava), e a Investida não deixa ninguém ficar atrás (`min_ahead_distance`).
- Conferido com capturas do Guardião andando: `docs/screenshots/etapa-05_formacoes_andando.png` (Escudo = anel apertado; Investida = cunha à frente; Caçada = espalhada e mais longe).

### 3. Elites e Onda de Purificação

- **Elites** (`data/elite_config.tres`): unidades comuns da multidão com uma marca de elite (sem nó próprio). São **3× maiores, com 6× a vida** (e 2× o dano, 90% da velocidade), têm **aura e contorno roxos** e uma **barra de vida própria** acima delas.
- **Ondas com elite**:
  - Onda 3: 1 elite (Sapo) aos 3 s, **escoltada por 25 Sapos colados nela**.
  - Onda 7: 1 elite com 10 de escolta.
  - Onda 9: 1 elite com 12 de escolta.
  - Ondas 12 e 14: 2 elites cada, com 12 e 14 de escolta.
- **Ao cair, a elite sempre vira aliada** (com a horda cheia, o jogo funde o tipo mais numeroso para abrir vaga) e dispara a **Onda de Purificação** (`scripts/systems/conversion_system.gd`):
  - converte os **25 inimigos comuns mais próximos num raio de 10 m**, do mais perto para o mais longe;
  - **toda elite** no raio também cai e solta a própria onda (**cadeia sem limite**, uma onda por tick numa fila fixa);
  - **respeita o limite da horda** (funde para abrir vaga).
  - Avisa `purification_wave`.
- **O efeito**, tudo ajustável em `data/juice_config.tres`:
  - câmera lenta de **0,4 s** (velocidade 25%);
  - **flash branco**;
  - o roxo **"escorre"** de cima para baixo e o corpo fica dourado (shader);
  - **"+N!"** gigante no meio da tela;
  - **tremor de tela**;
  - **câmera se afastando** por 2 s;
  - explosão de partículas douradas;
  - **sino com "coral"**.
- **O tempo sempre volta ao normal**: só um nó (`TimeScaleController`) mexe na velocidade do jogo. Quando nada está pedindo câmera lenta, ela é exatamente 1,0, e também volta a 1,0 ao reiniciar a partida ou trocar de cena. A câmera lenta conta o tempo dos quadros sem a câmera lenta, então dura 0,4 s também no vídeo gravado e com o jogo pausado.

### 4. Juice básico

- **Tremor por "trauma"**: cresce com o golpe e some aos poucos.
- **Pausa curta no golpe forte** (hit-stop de 0,05 s, no máximo uma a cada 0,35 s), por exemplo no golpe na elite e no bote.
- **Partículas de morte** reaproveitadas (inimigo: roxo; aliado: dourado), desenhadas num MultiMesh só, animadas no shader.
- **Números de dano** reaproveitados (40 no máximo), nos golpes do Guardião e no chefe. **Dá para desligar**: botão **"Números de dano: ligados/desligados"** na Loja (lugar provisório até o menu de opções da Etapa 10; fica em `Settings.show_damage_numbers`).
- O contador da **Força da Legião pula** quando sobe, e o aliado recém-convertido dá um **"squash"** (achata e estica).

### 5. Sons provisórios

- `AudioManager` com 16 tocadores reaproveitados. Cada som tem limite de instâncias ao mesmo tempo, intervalo mínimo e variação de altura (`data/audio/sfx_library.tres`).
- **11 sons gerados pelo próprio projeto** (`tools/generate_sfx.py`, CC0; lista em `CREDITS.md`): conversão, purificação, golpe, morte, Luz, fusão, elite caindo, rosnado, uivo, "se junta à legião" e loja.
- Corrigido um vazamento: ao fechar o jogo no meio de um som, a Godot acusava "resources still in use". Agora o robô, o benchmark e os testes calam os sons antes de sair.

### 6. Lobisomem (chefe da onda 5)

- Dados em `data/bosses/lobisomem.tres` (`BossData` + ataques `BossSummonAttack` / `BossLeapAttack`). Cena com formas simples em `scenes/bosses/lobisomem.tscn`. Código em `scripts/bosses/boss.gd`, **reutilizável para Boitatá e Cuca**: o chefe é um nó normal, como o `CLAUDE.md` permite.
- **A onda 5 dura até ele morrer, no máximo 90 s.** Se o tempo acabar, **ele foge** (corre para fora da arena, não entra na horda) e a onda termina. Avisa `boss_fled`.
- **Entrada de cinema**:
  - o jogo pausa, aparecem **faixas pretas** em cima e embaixo;
  - a **câmera voa até ele**;
  - aparece o **nome "LOBISOMEM"** e ele **rosna**;
  - em 2,8 s volta tudo e a luta começa. Avisa `boss_entered`.
- **Ataques**:
  - **Uivo**: chama **10 Morcegos** em volta dele.
  - **Salto**: **marca um círculo vermelho no chão** por 1,1 s, depois pula e causa dano em área (4 m) com empurrão.
  - **Garras**: dano de contato.
  - **Fúria abaixo de 30% de vida**: olhos vermelhos, 45% mais rápido, ataca quase 2× mais seguido.
  - A barra de vida dele fica no alto da tela.
- **Recrutamento** (quando a vida chega a 0):
  - a tela **congela**, com flash e tremor;
  - aparece em letras gigantes **"O LOBISOMEM SE JUNTA À LEGIÃO"** e toca o som;
  - ele fica **dourado e passa a lutar do nosso lado**, seguindo o Guardião e atacando inimigos;
  - **a cada 15 s ele uiva: aliados +30% de dano por 4 s**, com um brilho em toda a horda.
  - Avisa `boss_defeated` e `boss_recruited`.
  - O mesmo fluxo vale para todo chefe (`Main._on_boss_defeated`).
- XP: chefe dá 50 e elite dá 10, como no documento.

### 7. Ferramentas, testes, vídeos e capturas

- **Benchmark com purificação forçada** (`tools/benchmark.sh --purify`): a cada 2 s, o inimigo mais perto do Guardião vira elite e morre, disparando o efeito completo. Linha `PERF purification` com o FPS no segundo seguinte a cada onda.
- **Robô de teste**: desvia do círculo do salto e mantém distância do chefe. Opções novas: `--autoplay-report=S`, `--autoplay-skip-to=N`, `--autoplay-perf`.
- **19 testes novos** (18 em `tests/test_etapa5.gd` e 1 em `tests/test_progression.gd`), entre eles:
  - a purificação pega **no máximo 25 inimigos a até 10 m, do mais perto para o mais longe**;
  - a **cadeia dispara nas elites** (3 ondas seguidas);
  - a **velocidade do jogo volta a 1,0** (inclusive depois de uma purificação de verdade);
  - multiplicadores da elite;
  - a onda 3 com 25 de escolta;
  - limite da horda;
  - limite de partículas, números e sons;
  - o Lobisomem: luta, Fúria, salto marcado, fuga no tempo limite, recrutamento e uivo de +30%;
  - as cartas de subir de nível esperam o texto do recrutamento sumir.
- **Vídeos** em `docs/videos/`:
  - `etapa-05_onda3_uau.mp4`: a elite da onda 3 chegando com a escolta, caindo e convertendo todo mundo, com "+25!".
  - `etapa-05_lobisomem.mp4` (75 s, robô invencível, semente 5): entrada de cinema, uivo, salto, Fúria, recrutamento, as cartas e a loja só depois do texto, e ele lutando do nosso lado na onda 6.
- **Capturas** em `docs/screenshots/`:
  - `etapa-05_elite_barra.png`: elite com a barra de vida;
  - `etapa-05_purificacao_flash.png` e `etapa-05_purificacao_dourado.png`: o flash com "+25!" e, logo depois, a escolta dourada;
  - `etapa-05_elite_escolta.png`: a elite chegando com a escolta roxa;
  - `etapa-05_formacoes_andando.png`;
  - `etapa-05_lobisomem_entrada.png` (entrada de cinema, com o nome), `etapa-05_lobisomem_salto.png` (o círculo vermelho do salto), `etapa-05_lobisomem_furia.png` (ele vermelho, na Fúria), `etapa-05_lobisomem_recrutado.png` ("O LOBISOMEM SE JUNTA À LEGIÃO", sem cartas por cima) e `etapa-05_lobisomem_aliado.png` (ele dourado, lutando do nosso lado na onda 6).

### Resultado das validações na nuvem

- `tools/validate.sh`: **OK, zero erros e zero avisos** (164 arquivos carregados, cena principal rodada por 300 frames).
- `tools/test.sh`: **OK, 136 de 136 testes passaram** (rodei 4 vezes seguidas, para conferir que o vazamento de som ao sair não volta).
- `tools/benchmark.sh` (normal e `--purify`, sem janela e na janela virtual): **OK nas 4 execuções**, sem erro. Números em "Benchmark".
- **Robô de teste jogando a partida de verdade** (sem tela, `--fixed-fps 60`):
  - Onda 3 com as sementes 123, 7, 42 e 99: a elite caiu e a Onda de Purificação deu **+25** nas quatro (entre 12 e 22 s depois do começo da onda).
  - Onda 5, robô invencível, sementes 5 e 123: o Lobisomem entrou, uivou, saltou, entrou em Fúria, foi derrotado e **se juntou à Legião** nas duas.
  - Onda 5 sem invencibilidade: ver "Problemas conhecidos".
  - Nenhuma linha de erro ou aviso em nenhuma das execuções.
- **Vídeos e capturas**: gravados com o Movie Maker da Godot numa janela virtual da nuvem, a 30 quadros por segundo. **O FPS que aparece no canto (10–13) não vale**: é o desenho por software da nuvem. O vídeo em si roda liso.

## Anexo: o que foi feito na Etapa 4


Trabalho feito numa sessão na nuvem (Linux, sem tela), com a mesma Godot **4.8.stable.official.6b1d9928d**. Números de jogo conferidos com `docs/Folkhorde_Design_v3.1.md`; o que o documento não dá, eu escolhi e deixei no `.tres` (lista em "Decisões e desvios").

- **15 ondas de verdade** (`scripts/data/wave_data.gd` + `data/waves/wave_01.tres` … `wave_15.tres`, juntas em `data/waves/wave_set.tres`; quem roda é o `WaveManager`, que substituiu o `spawner_stub`):
  - Duração: onda 1 = 20 s, +5 s por onda, no máximo 60 s. **As ondas 5 e 10 (chefes) rodam como ondas normais de 40 s e a 15 como onda normal de 60 s** (marcadas com `is_boss_wave` e `boss_id` nos dados; os chefes vêm nas próximas etapas).
  - Inimigos vivos ao mesmo tempo: 20, 30, 45, 50, 40, 60, 75, 90, 100, 80, 120, 135, 150, 170, 170.
  - Mistura: ondas 1–3 Sapo/Morcego (70/30); ondas 4–5 com Onça (50/25/25); da onda 6 em diante com Saci (40/20/20/20). **As ondas 8 e 9 usam só os 4 tipos.** A onda 3 abre com 25 Sapos de uma vez e a 13 tem "horda" (dobro de inimigos por 15 s).
  - Elites (ondas 3, 7, 9, 12, 14) e a maldição da Cuca (12–14) já estão marcadas nos dados, mas só funcionam nas etapas delas.
  - **F2 termina a onda atual** (abre a loja e depois começa a próxima).
  - No fim de cada onda: os inimigos que sobraram vão embora, os projéteis somem, **toda a Luz do chão vem para o Guardião** e abre a **Loja**. Depois da onda 15 aparece a tela provisória de vitória ("Amanhecer!").
- **Fusão** (`CrowdManager.fuse()`): **3 aliados do mesmo tipo e nível viram 1 veterano** do nível seguinte (máximo nível 3), no ponto médio dos três. O veterano tem **2,5× a vida e o dano** por nível, fica **25% maior** por nível e ganha **faixas claras no corpo** (shader: 1 faixa no nível 2, 2 no nível 3). Avisa `units_merged`.
  - Quando a horda está cheia e um inimigo vai ser convertido, o jogo funde o tipo mais numeroso para abrir vaga. Se não der para fundir nada, ganha **+5 de Luz**.
  - Na primeira fusão da partida aparece por 2 s o aviso **"3 iguais = 1 veterano!"**.
- **Formações** (`scripts/data/formation_data.gd` + `data/formations/*.tres`): **Escudo** (anel apertado em volta, padrão), **Investida** (cunha à frente do Guardião, +20% de dano) e **Caçada** (espalhada, caça até 12 m).
  - Destravam na **onda 4** com um aviso na tela. **Q / E** (LB / RB no controle; no celular, o botão "Formação") trocam. O HUD mostra a formação atual.
  - As estatísticas guardam se a partida **usou o Escudo** (`used_escudo`) e o tempo em cada formação.
- **Habilidades por dados** (`scripts/data/ability_data.gd` e família, instâncias em `data/abilities/`), sem `if tipo == "saci"` no código:
  - **Sapo**: salto até um inimigo a até 4 m (`LeapAbility`).
  - **Morcego**: aliado rouba 1 de vida por golpe (`LifestealOnHit`); inimigo **atira projéteis** no Guardião (`ProjectileAttackData`), e **aliados no caminho bloqueiam** o tiro.
  - **Onça** (nova, `data/units/onca.tres`): HP 45, dano 10, rápida, **bote a cada 4 s com dano ×2** (`DashAbility`); aparece a partir da onda 4.
  - **Saci** (novo, `data/units/saci.tres`): HP 30, dano 5, rápido, **redemoinho a cada 6 s que puxa inimigos a até 3 m por 1,5 s** (`VortexPullAbility`); aparece a partir da onda 6.
  - Valem para aliado e para inimigo (o Saci aliado puxa inimigos; o inimigo puxa aliados).
- **Projéteis** (`scripts/systems/projectile_system.gd`): reaproveitados de um conjunto fixo de 160, desenhados num `MultiMesh` só, sem nó por tiro.
- **XP e nível** (`scripts/progression/level_up_system.gd`, `data/xp_config.tres`): inimigo comum dá 1, elite 10, chefe 50. O próximo nível pede **10 + 6 × (nível − 1)**. A **barra de XP** fica embaixo da Força da Legião, com o nível.
- **Subir de nível**: o jogo **pausa** e mostra **3 cartas** (1 / 2 / 3, mouse ou controle). Sempre **pelo menos 1 Arma e pelo menos 1 Dom** quando houver. **1 troca grátis** por nível e **"Pular" dá +10 de Luz**. Espaços: **4 armas + 4 Dons**, níveis 1 a 5. Avisa `level_up`.
- **Armas** (`scripts/weapons/`, dados em `data/weapons/`):
  - **Zarabatana** (inicial): 8 de dano, 1,5 por segundo, alcance 8 m. Níveis: +1 dardo, +dano, +velocidade.
  - **Borduna**: golpe giratório de 12 de dano em raio de 2,5 m a cada 2 s, com um anel visível. Níveis: +raio, +dano, e **empurra os inimigos** nos níveis altos.
- **Dons** (`data/boons/`): **Aura Ampla** (+0,5 m de aura), **Fileiras Maiores** (+8 no limite da horda), **Sangue Valente** (+8% de dano dos aliados), **Couro Grosso** (+10% de vida dos aliados), por nível.
- **Modificadores de atributo** (`scripts/systems/stat_modifiers.gd`, em `GameState.stats`): Dons e relíquias são só dados (`StatModifierData`) que somam num lugar só; as próximas armas, totens e evoluções usam o mesmo caminho.
- **Luz no chão** (`scripts/systems/luz_pickups.gd`): inimigo morto **fora da aura** deixa Luz no chão; ela **vem até o Guardião a 2 m** (ímã) e é recolhida sozinha no fim da onda. Também num `MultiMesh` só, com conjunto fixo.
- **Loja** (`scripts/shop/`, `data/shop_config.tres`): **4 ofertas**, **trocar ofertas** custa 3 de Luz (+2 a cada troca na mesma loja), **travar** uma oferta (ela continua na próxima loja), **preços +6% por onda** e **cor por raridade**. A oferta é "plugável" (`ShopOffer`): Totens e Treinar entram depois sem mexer na loja.
  - **4 relíquias** (`data/relics/`): **Dente do Lobisomem** (aliados atacam 10% mais rápido), **Escama da Iara** (aura +1 m), **Casco do Jabuti** (Guardião recebe −20% de dano e +10 de vida), **Olho da Coruja** (ímã de Luz +60%). Cada uma só pode ser comprada uma vez.
- **HUD**: tempo restante da onda, nível e barra de XP, formação atual, e um aviso curto no meio da tela (`scripts/ui/toast.gd`). Telas novas: cartas (`level_up_screen.gd`) e loja (`shop_screen.gd`), com foco para o controle.
- **Controles de toque**: botão novo **"Formação"** (troca para a próxima), acima do botão de habilidade.
- **Robô de teste** (`scripts/debug/autoplay_bot.gd`, só em build de debug, com `-- --autoplay`): anda em círculos, escolhe cartas (às vezes troca), compra e troca ofertas na loja, trava uma oferta, muda de formação a cada 9 s e escreve relatórios `[bot]` na Saída. Comandos no `README.md`.
- **Benchmark com os monitores da Godot**: além do tempo da multidão, agora grava **CPU por quadro (processo + física), draw calls e triângulos** no `benchmark/history.csv`, e o `tools/benchmark.sh` avisa se algum passar do orçamento do coordenador. O benchmark agora tem a Zarabatana atirando e os projéteis do Morcego.
- **Vídeo** do robô jogando: `docs/videos/etapa-04_robo.mp4` 37 s, 1280×720, 2,7 MB: onda 4 com as formações destravadas, o robô trocando entre Investida, Caçada e Escudo, a Borduna girando, a Luz no chão vindo até o Guardião, uma tela de cartas e a loja no fim da onda. Gravado com o Movie Maker da Godot numa janela virtual da nuvem e convertido para MP4. **O FPS que aparece no vídeo (13–14) não vale**: é a renderização por software da nuvem; o vídeo em si roda liso a 30 quadros por segundo.
- **Capturas** em `docs/screenshots/` `etapa-04_cartas.png` (tela de subir de nível), `etapa-04_loja.png` (loja; foi depois desta captura que escondi os botões do espaço vazio), `etapa-04_formacoes.png` (4 quadros: onda 2, Investida, Caçada com a Borduna girando, Escudo), `etapa-04_veteranos.png` (os 4 tipos nos níveis 1, 2 e 3: o veterano é maior e tem 1 ou 2 faixas brancas; Força da Legião 52 = 4 × (1 + 3 + 9)) `etapa-04_web_benchmark_nuvem.png` (o benchmark F9 na versão Web, no Chromium da nuvem) e `etapa-04_web_celular_cartas.png` (a versão release num celular simulado, com a tela de cartas e o botão "Formação").
- **Testes novos** (`tests/test_progression.gd` e `tests/test_crowd_etapa4.gd`, mais um no `test_touch_controls.gd` e um no `test_main_scene.gd`): fusão (3 → 1 no centro, nível máximo, vida e tamanho do veterano, horda cheia funde o mais numeroso, +5 de Luz quando não dá), curva de XP, regras do sorteio de cartas (1 arma + 1 Dom, espaços cheios, níveis máximos, mesma semente = mesmas cartas), troca grátis e "Pular", preço da loja (+6% por onda) e custo da troca (3, 5, 7…), travar oferta, relíquia única, duração das ondas lida dos dados, soma dos modificadores de atributo, formações (anel, cunha à frente, destravar na onda 4, `used_escudo`), salto do Sapo, bote da Onça, redemoinho do Saci, roubo de vida, projétil bloqueado por aliado, Borduna empurrando, Luz no chão e ímã, e partida da cena principal passando pelas cartas e pela loja.

### Resultado das validações da Etapa 4 na nuvem

- `tools/validate.sh`: **OK, zero erros e zero avisos** (137 arquivos carregados, cena principal rodada por 300 frames).
- `tools/test.sh`: **OK, 116 de 116 testes passaram.**
- **Robô de teste jogando a partida de verdade** (sem tela, `--fixed-fps 60`, da onda 1 até a 9):
  - Semente 123, andando em círculos, **sem invencibilidade**: **jogou da onda 1 até a 9 sem nenhum erro** e chegou vivo ao fim da onda 9 com 80 aliados (horda cheia), 22 fusões, nível 20, 19/40 de vida e 484 de Luz.
  - Semente 123 invencível: ondas 1 a 9 sem erro.
  - Semente 7: morreu na onda 5 (121 s, força máxima 27). Robô parado no meio: morreu na onda 3 (60 s, força máxima 38).
  - Nenhuma linha de erro ou aviso em nenhuma das execuções. O robô é burro (não foge, não mira): serve para achar erro, não para medir dificuldade.

## Anexo: o que foi feito na Etapa 3

Trabalho feito numa sessão na nuvem (Linux, sem tela), com a mesma Godot **4.8.stable.official.6b1d9928d**. O documento de design (`docs/Folkhorde_Design_v3.1.md`) chegou no meio da etapa; salvei, fiz commit e conferi todos os valores contra ele (tabela logo abaixo).

- **Combate nos dois sentidos** (`CrowdManager`): os inimigos agora machucam os aliados e o Guardião. Aliado com HP zero morre, libera a vaga e avisa `ally_died`.
- **Dificuldade por onda** (`scripts/data/difficulty_config.gd` → `data/difficulty_config.tres`): HP e dano dos inimigos × **1,08^(onda − 1)**, como no documento. Aliados e inimigos convertidos voltam aos valores base do `UnitData` (a conversão "limpa" o bônus da onda).
- **Ondas provisórias** (`spawner_stub`): contador de onda com a duração do documento (onda 1 = 20 s, +5 s por onda, no máximo 60 s) e a tabela de inimigos vivos do documento (20, 30, 45, 50, 40, 60, 75, 90, 100, 80, 120, 135, 150, 170). F2 pula para a próxima onda. Os sinais `wave_started` / `wave_ended` já são avisados. O `WaveManager` de verdade é da Etapa 4.
- **Os aliados "se jogam na frente"** (absorção): quando um inimigo acerta o Guardião, o aliado vivo **mais perto, a até 3 m**, leva o golpe no lugar dele e pisca branco por 0,3 s. Sem aliado perto, o golpe vai no Guardião. Tudo passa por `CrowdManager.hit_guardian()`, que já serve de gancho para os projéteis inimigos das próximas etapas.
- **Guardião com vida**: 30 HP, barra de vida no HUD, sinal `guardian_damaged`, 0,5 s de invencibilidade depois de cada golpe (o corpo pisca), e ao chegar em zero: `run_ended(false, stats)`, o jogo pausa e aparece a tela de **Derrota** (provisória) com tempo, força máxima, convertidos, mortes dentro/fora da aura, onda e o botão **"Tentar de novo"** (já focado, funciona com Enter, A no controle ou mouse). **F5 agora deixa a vida no mínimo 1** (o Guardião apanha, mas não morre).
- **Fúria** (`scripts/data/fury_config.gd` → `data/fury_config.tres` + `scripts/gameplay/fury_state.gd`): **bloqueada no começo da partida** (ajuste do coordenador): só fica disponível depois que a horda chega a **15 aliados pelo menos uma vez** na partida (`unlock_at_allies = 15` no `.tres`). Depois disso, com **menos de 10 aliados**: +40% de dano, +25% de velocidade, aura +1 m, cura 1 HP por conversão, círculo vermelho e o texto **FÚRIA!** no HUD. Para não ficar ligando e desligando, ela só desliga com 12 aliados ou mais (histerese), e a mudança de cor e tamanho é suave (0,5 s). O painel F1 mostra `locked` enquanto ela está bloqueada.
- **Força da Legião**: cada aliado vale 1 / 3 / 9 conforme o nível (1, 2 e 3), com total por tipo (para as tribos depois). O número grande fica no alto do HUD e **pulsa** quando cresce (fica vermelho na Fúria).
- **Zoom dinâmico** (`scripts/data/camera_config.gd` → `data/camera_config.tres`): a distância da câmera segue uma `Curve` editável no Inspector, de 15 m (força 0) a 34 m (força 120), sempre suave. Medido: 16,6 m com força 5, 20,3 m com 21, 26,7 m com 44, 29,2 m com 62.
- **Começo rápido**: a partida começa com **5 Sapos** em anel em volta do Guardião (`ibere.tres`: unidade, quantidade e raio). Parado no meio, a horda chega a ~27 aliados em 15 s.
- **Aliados que ficaram para trás correm** 2,2× mais rápido quando estão a mais de 5 m do lugar deles (sem isso, andar pela arena "largava" a horda e o Guardião morria em pouco mais de 1 minuto).
- **HUD mínimo** (`scripts/ui/hud.gd`): Força da Legião, onda, tempo para a próxima onda, Luz e vida. Todo texto via `tr()` em `translations/strings.csv` (PT-BR e inglês).
- **Estatísticas da partida** (`scripts/gameplay/run_stats.gd`): ao morrer, a Saída mostra a linha `[run] duration=… wave=… max_force=… conversions=… kills_inside=… kills_outside=… allies_lost=… damage_taken=… luz=… seed=…`.
- **Legibilidade (prioridade do coordenador)**: o **inimigo continua roxo** sempre. Dentro da aura ele ganha um **contorno dourado grosso que pulsa** e um brilho dourado na borda (fresnel); fora da aura ganha um **contorno cinza fino** (como diz o documento). O **aliado é dourado por inteiro**, com brilho próprio e sem contorno. O contorno é um segundo passe do material (`assets/shaders/unit_outline.gdshader`, casca invertida), um só material por tipo, sem nó nenhum por unidade; a parte comum dos dois shaders fica em `assets/shaders/unit_common.gdshaderinc`.
- **Controles de toque provisórios** (`scripts/ui/touch_controls.gd`, nó `TouchControls` na cena principal): só ligam quando a Godot detecta tela de toque (`DisplayServer.is_touchscreen_available()`).
  - **Joystick**: encostar em qualquer lugar da metade esquerda da tela cria o joystick ali; arrastar move o Guardião.
  - **Botão de habilidade**: fica no canto direito (a habilidade em si ainda não existe).
  - Os dois alimentam as **mesmas ações do Input Map** (`move_*`, `ability`) e só mexem nelas enquanto um dedo está em cima, então teclado e controle continuam iguais. Sem tela de toque, nada aparece e nada muda.
  - Com toque, a interface inteira fica 1,4× maior, para os textos ficarem legíveis no celular.
  - Tamanhos e posições são editáveis no Inspector.
- **Contador de FPS** no canto superior esquerdo do HUD, também na versão release (`Settings.show_fps`, ligado por enquanto; o menu de opções é da Etapa 10). Texto via `tr()` (`HUD_FPS`).
- **Modelos de exportação da Godot 4.8** baixados do GitHub oficial, com SHA-512 conferido (`tools/install_export_templates_linux.sh`).
- **Exportação Web** feita (`tools/export.sh web release`, threads desligadas) e **zip para o itch.io** (`tools/package_web.sh` → `releases/folkhorde-web-etapa03.zip`, 9,4 MB, com `index.html` na raiz). Testei o zip num celular simulado (Chromium com tela de toque e WebGL 2): o jogo carrega, a Godot 4.8 roda em modo Compatibility (WebGL 2.0, sem threads), o joystick aparece e move o Guardião, e o FPS aparece. O FPS do celular simulado (6) não vale: é placa de vídeo por software.
- **`tools/export.sh` agora cria `builds/.gdignore`**: sem isso, a Godot importava os ícones da exportação de volta para o projeto e os colocava no `.pck`.
- **Debug**: o painel F1 agora começa escondido e mostra também onda, Força da Legião, golpes no Guardião / absorvidos, vida e Fúria.
- **`PLAYTEST.md`**: roteiro do 1º playtest e as perguntas (divertido? entendeu a conversão? sentiu a horda crescer? fácil/difícil? quando ficou chato?) e o veredito.
- **Testes novos** (`tests/test_combat.gd` com 16 testes, mais 2 novos e 1 atualizado em `tests/test_main_scene.gd`): Fúria bloqueada até 15 aliados (e continua disponível depois), conta da Força da Legião (1/3/9, totais por tipo, conversão e morte), multiplicador de dificuldade, inimigos ficando mais fortes e convertidos voltando ao normal, tabela e avanço das ondas, inimigos matando aliados, absorção pelo aliado mais perto a até 3 m e golpe no Guardião sem aliado perto, vida/invencibilidade/F5/morte do Guardião, histerese e bônus da Fúria, zoom sempre crescente e suave, partida começando com 5 Sapos, e morte → tela de Derrota → "Tentar de novo" reinicia. Mais `tests/test_touch_controls.gd` (6 testes): desligado sem tela de toque, joystick → ações de movimento e soltura, botão + dois dedos, escala da interface só com toque, teclado segurado não é afetado, e cena principal com os controles e o FPS visível.
- **Capturas** em `docs/screenshots/`:
  - `etapa-03_inicio.png`: começo da partida, 5 Sapos dourados, círculo dourado (a Fúria agora está bloqueada no começo), inimigos roxos com contorno dourado dentro da aura.
  - `etapa-03_web_celular_toque.png`: a versão Web num celular simulado (deitado), com o joystick sendo arrastado, o botão de habilidade e o FPS.
  - `etapa-03_multidao_legivel.png`: 80 aliados + 87 inimigos misturados. **Dá para separar num relance**: aliado = dourado cheio; convertível = roxo com borda dourada; fora da aura = roxo com borda cinza.
  - `etapa-03_zoom_15s.png` e `etapa-03_zoom_70s.png`: a mesma partida com força 21 (câmera a 20 m) e força 62 (câmera a 29 m): a horda cresce e a câmera se afasta.

### Resultado das validações da Etapa 3 na nuvem

- `tools/validate.sh`: **OK, zero erros e zero avisos** (57 arquivos carregados, cena principal rodada por 300 frames).
- `tools/test.sh`: **OK, 80 de 80 testes passaram.**
- **Partidas simuladas** (robô sem tela, 5 Sapos iniciais, aura 5 m):
  - Robô **parado no meio**: 15 aliados em 10 s, 27 em 15 s, 36 em 20 s, limite de 80 aliados por volta de 65 s; a horda desmorona nas ondas 5–6 e o Guardião morre em ~157 s (509 convertidos, 514 aliados perdidos). Com a Fúria bloqueada no começo: 173 s (a Fúria só liga no fim, quando a horda cai).
  - Robô **andando em círculos** desde o primeiro segundo: antes da "corrida" dos aliados atrasados morria em 74 s; depois, chegou vivo aos 240 s (onda 7), oscilando perto de 10 aliados, com a Fúria ajudando a voltar. **Com a Fúria bloqueada no começo, morre em 32 s** (onda 2, força máxima 6): os 5 Sapos morrem nos primeiros 15 s e, sem a Fúria, o Guardião não se recupera. Ver "Problemas conhecidos".
  - Isso é só um indicativo: o playtest de verdade é o do Diogo.

### Comparação com o documento de design (valores provisórios das Etapas 1, 2 e 3)

Conferi tudo contra `docs/Folkhorde_Design_v3.1.md`. Onde estava diferente, **corrigi para o valor do documento**, menos onde explico o motivo.

| Item | Documento | Antes | Agora | Situação |
|---|---|---|---|---|
| HP do Guardião | 30 | 30 | 30 | igual |
| Aura de Luz | 4 m (até 7 m com melhorias) | 4 m | 4 m base | igual |
| Passiva do Iberê | Aura +1 m | não existia | +1 m (aura do Iberê = 5 m; 6 m na Fúria) | **corrigido** |
| Ataque básico | fraco (Zarabatana: 8 de dano, 1,5/s, 8 m) | 8 / 0,66 s / 8 m | igual | igual |
| Absorção | aliado a até 3 m leva o golpe | — | 3 m | igual (novo) |
| Fúria | < 10 aliados: +40% dano, +25% velocidade, aura +1 m, cura 1 por conversão, aura vermelha | — | igual, mas só depois de chegar a 15 aliados uma vez | igual + **regra do coordenador** (desbloqueio aos 15) |
| Força da Legião | 1 / 3 / 9 por nível | — | 1 / 3 / 9 | igual (novo) |
| Dificuldade | +8% por onda, multiplicativo | — | 1,08^(onda − 1) | igual (novo) |
| Limites | 80 aliados (até 120), 250 inimigos | 80 / 120 / 250 | igual | igual |
| Luz | 1 a 3 por inimigo fora da aura; +5 com o limite cheio | igual | igual | igual |
| Sapo-Cururu | HP 20, dano 4, velocidade média, onda 1, pulo de 4 m | HP 20, dano 4, 3,5 m/s, onda 1 | igual | igual (pulo: depois) |
| Morcego-Vampiro | HP 10, dano 3, velocidade muito alta, voa, **desde a onda 1**, projétil, drena 1 HP | HP 10, dano 3, 7,0 m/s, voa, onda 2 | onda 1 | **corrigido** (projétil e dreno: depois) |
| Duração das ondas | onda 1 = 20 s, +5 s por onda, máx. 60 s (chefes até 90 s) | 30 s fixos | 20 s + 5 s, máx. 60 s | **corrigido** (chefes: depois) |
| Inimigos vivos | tabela por onda: 20, 30, 45, 50, 40, 60, 75, 90, 100, 80, 120, 135, 150, 170 | 40 fixos | a tabela do documento | **corrigido** |
| Inimigo dentro da aura | brilho dourado | corpo quase todo dourado | roxo + contorno e borda dourados | **corrigido** (pedido do coordenador) |
| Inimigo fora da aura | contorno cinza | corpo acinzentado | roxo + contorno cinza fino | **corrigido** |
| Paleta | aliados dourado/âmbar, inimigos roxo/magenta | igual | igual | igual |
| Câmera | inclinada, vista de cima | 55° | 55° | igual |
| Começo rápido | 5 Sapos iniciais | — | 5 Sapos | igual (novo) |

**O documento não dá número** para estes, então mantive os meus valores provisórios (todos editáveis nos `.tres`):
- Velocidades em m/s: Guardião 6,0; Sapo (média) 3,5; Morcego (muito alta) 7,0. O documento só diz "média" e "muito alta". **Atenção:** o morcego continua mais rápido que o Guardião, então não dá para fugir dele; acho que é a intenção ("muito alta"), mas vale o Diogo sentir no playtest.
- Invencibilidade depois do golpe: 0,5 s.
- Fúria desliga só com 12 aliados (histerese), transição de 0,5 s.
- Zoom: 15 m perto, 34 m longe (força 120).
- Aliados atrasados correm 2,2× a mais de 5 m do lugar deles.

**Diferenças que ficaram de propósito (com motivo):**
- **Projétil e dreno de vida do Morcego, pulo de 4 m do Sapo**: são habilidades de unidade, e as habilidades ficam para uma etapa seguinte (o prompt da Etapa 3 diz para não fazer habilidades). O gancho para o projétil já existe (`hit_guardian`).
- **Ondas de chefe (5 e 10, até 90 s)**: ainda não há chefes; o spawner provisório usa a regra normal.
- **A aura na Fúria pode passar dos 7 m** só quando existirem as melhorias de aura (Etapas seguintes); hoje o máximo é 6 m (4 + 1 da passiva + 1 da Fúria), dentro do limite.

## Anexo: o que foi feito na Etapa 2

Trabalho feito numa sessão na nuvem (Linux, sem tela), com a mesma Godot **4.8.stable.official.6b1d9928d**.

- **Dados das unidades** (`scripts/data/unit_data.gd` → `UnitData`): papel, onda em que aparece, HP, dano, alcance, intervalo de ataque, habilidade (vazia por enquanto), velocidade, se voa, tamanho, forma, cor, XP e Luz que deixa. Tudo editável no Inspector.
  - `data/units/sapo.tres` (**Sapo-Cururu**): HP 20, dano 4, velocidade média (3,5 m/s), cubo roxo.
  - `data/units/morcego.tres` (**Morcego-Vampiro**): HP 10, dano 3, velocidade muito alta (7,0 m/s), voa a 1,4 m, cápsula roxo-rosada.
- **Configuração da multidão** (`scripts/data/crowd_config.gd` → `data/crowd_config.tres`): limites (80 aliados base, 120 no máximo, 250 inimigos, e valores próprios para a Web), célula da grade 2,5 m, reavaliação de alvo a cada 0,25 s em 15 lotes, aceleração, separação, empurrão dos obstáculos, comportamento provisório dos aliados, cor dos aliados, Luz quando o limite de aliados está cheio (5) e tamanho por nível (+25%).
- **`CrowdManager`** (`scripts/systems/crowd_manager.gd`), o dono único de todas as unidades comuns, como manda o `CLAUDE.md` seção 6:
  - dados em arrays fixos (posição, velocidade, HP, tipo, nível, time, alvo, recargas, status, flags), alocados uma vez só; lista de vagas livres; nada é criado durante o jogo;
  - grade espacial 24×24 refeita a cada tick por contagem (sem `Dictionary`);
  - movimento: ir até o alvo, separação dos vizinhos da grade e empurrão das pedras e troncos (círculos); unidades voadoras passam por cima dos obstáculos;
  - alvos reavaliados em lotes (cada unidade a cada 0,25 s, espalhadas em frames diferentes);
  - combate corpo a corpo dos aliados; inimigos já chegam no alvo e "atacam", mas o dano dos inimigos é da Etapa 3 (fica um gancho vazio);
  - **conversão**: inimigo derrotado dentro da Aura de Luz vira aliado no **mesmo índice**: muda só o time e a cor, volta ao nível 1 com o HP do `UnitData`, e o `EventBus` avisa `unit_converted(..., &"aura")`. Se o limite de aliados estiver cheio, dá +5 Luz. Fora da aura, a unidade some, libera a vaga, avisa `enemy_killed(..., false)` e dá 1 a 3 Luz direto no contador (as moedas de Luz no chão são da Etapa 4);
  - consultas para os outros sistemas: `get_units_in_radius`, `get_nearest`, `spawn_unit`, `kill_unit`, `despawn_unit`, `damage_unit`, `convert_unit`;
  - mede o próprio tempo (simulação + escrita do buffer) a cada tick.
- **Desenho das unidades**: um `MultiMeshInstance3D` por tipo de unidade, sem sombras, escrito de uma vez por tick em `MultiMesh.buffer`. Cor e time vão nos dados de cada instância; converter só troca esses valores.
- **Shader** (`assets/shaders/unit.gdshader`): pulinho, balanço e achatamento só no vértice (cada unidade com uma fase diferente), virar para onde anda, **brilho dourado pulsando nos inimigos dentro da aura** e **inimigos acinzentados fora dela**.
- **Movimento suave com a interpolação de física** (pedido do coordenador): usei a interpolação de física da própria Godot no `MultiMesh`. O buffer é escrito uma vez por tick de física e a Godot desenha cada frame entre a posição anterior e a atual. Unidade que acabou de nascer não "desliza" do lugar antigo (a interpolação é zerada na vaga). Conferi na nuvem, com renderização de verdade: em 12 ticks de física a posição desenhada mudou 26 vezes com interpolação e só 10 sem ela. O custo da escrita do buffer está incluído no tempo da multidão; o custo da interpolação em si fica no tempo de frame (FPS) e vai aparecer no benchmark do PC.
- **Spawner provisório** (`scripts/systems/spawner_stub.gd` + `data/waves/spawner_stub.tres`): inimigos surgem nas bordas da arena (até 40 vivos), escolhidos por peso, usando a RNG de spawn da semente. Será trocado pelo `WaveManager` na Etapa 4.
- **Ataque automático do Guardião** (`scripts/gameplay/guardian_auto_attack.gd`): a cada 0,66 s acerta o inimigo mais perto num raio de 8 m (dano 8), com um risco de luz rápido (com pool, sem criar nós durante o jogo). Valores no `ibere.tres`.
- **Debug**: F1 mostra o tempo da multidão (simulação + desenho), aliados e inimigos com os limites; **F4 cria 100 aliados e 100 inimigos** sem passar dos limites; **F9 abre o benchmark** dentro do jogo e mostra o resultado na tela (Esc volta).
- **Benchmark** (`scenes/benchmark/benchmark.tscn` + `scripts/debug/benchmark.gd`): 120 aliados + 250 inimigos lutando por 30 s, V-Sync desligado, Guardião invencível e parado, câmera fixa mostrando a arena inteira, semente fixa. Mede FPS médio e mínimo (depois de 2 s de aquecimento), 1% low, tempo de frame médio e máximo, tempo médio e máximo da multidão. Imprime uma linha `BENCHMARK_RESULT`, grava em `benchmark/history.csv` e fecha.
- **`tools/benchmark.sh`**: roda o benchmark **com janela** e falha se ficar abaixo da meta (60 FPS médio, 50 mínimo, multidão até 6 ms). `--sim-only` confere só a multidão (para máquinas sem placa de vídeo) e `--headless` roda sem janela nenhuma.
- **Testes novos** (`tests/test_crowd_manager.gd` com 18 testes, mais 1 teste novo e 1 atualizado em outros arquivos): consulta por raio e "mais perto" comparadas com força bruta, conversão no mesmo índice (time, nível, HP, cor no buffer, sinal), morte fora da aura (vaga livre, Luz, sinal), limites respeitados, limite cheio dá Luz, lista de vagas reaproveitada sem crescer (2000 ciclos), mortes durante o tick, inimigos indo atrás do Guardião e preferindo um aliado mais perto, ninguém dentro das pedras, separação, ninguém fora da arena, tamanho por nível, spawner igual com a mesma semente, procura no código por classes proibidas, F4 dentro dos limites e um teste de integração da cena principal (inimigos surgem, o Guardião mata, Luz ou aliados aumentam).
- **Capturas** em `docs/screenshots/`: `etapa-02_benchmark.png` (370 unidades) e `etapa-02_aura_dourado_cinza.png` (dourado dentro da aura, cinza fora).

### Resultado das validações da Etapa 2 na nuvem

- `tools/validate.sh`: **OK, zero erros e zero avisos** (44 arquivos carregados, cena principal rodada por 300 frames).
- `tools/test.sh`: **OK, 56 de 56 testes passaram.** Os testes novos acharam e eu corrigi um erro de verdade: a fila de "zerar a interpolação" podia estourar quando muitas unidades nasciam e morriam entre dois ticks.
- **Procura no código** (critério 4): `CharacterBody3D` só aparece no Guardião (`scripts/gameplay/guardian.gd` e `scenes/main/guardian.tscn`); `RigidBody3D`, `Area3D`, `NavigationAgent3D`, `AnimationPlayer`, `AnimationTree` e `Skeleton3D` não aparecem em lugar nenhum. As unidades comuns não têm nó, `Timer` nem `_process` próprio. Um teste automático repete essa procura.
- **Critério 5** (conversão dentro, Luz fora): coberto pelos testes e visto nas capturas; falta o Diogo ver na tela (checklist).

## Anexo: o que foi feito na Etapa 1


Trabalho feito numa sessão na nuvem (Linux, sem tela), com a Godot rodando em modo headless.

- **Godot**: baixei a **Godot 4.8 estável, versão padrão (não .NET), Linux x86_64**, do GitHub oficial da Godot, e conferi o SHA-512 com o arquivo oficial `SHA512-SUMS.txt`. Versão exata: **`4.8.stable.official.6b1d9928d`**. Na nuvem ela fica em `/opt/godot/Godot_v4.8-stable_linux.x86_64`. Registrei a versão no `CLAUDE.md`, no `README.md` e em `tools/godot_path.txt`. Numa sessão nova na nuvem, `tools/install_godot_linux.sh` baixa a mesma versão de novo.
- **`project.godot`**: nome "Folkhorde", renderizador **Compatibility** (desktop, mobile e web), cena principal `res://scenes/main/main.tscn`, janela 1920×1080 com stretch `canvas_items`/`expand`, física a 60 Hz, `untyped_declaration` = **Erro**, idioma padrão `pt_BR`.
- **Estrutura de pastas** igual ao `CLAUDE.md` seção 9, com `.gitkeep` nas pastas vazias. Pastas novas, registradas no `CLAUDE.md`: `scripts/gameplay/`, `data/arenas/`, `docs/prompts/` e `docs/screenshots/`.
- **Autoloads**: `GameState` (semente da partida, Luz, invencibilidade, e as streams de RNG `spawn`, `shop`, `cards`, `events`, `combat` e `cosmetic`, com `start_run(seed)`), `EventBus` (todos os sinais da seção 11, tipados, mais `debug_skip_wave_requested`), `SaveSystem` (stub com `user://save.json`), `AudioManager` (stub) e `Settings` (stub com volume, tela cheia, idioma e números de dano).
- **Input Map**: todas as ações da seção 12, com teclado e controle. Analógico esquerdo com zona morta de 0,2. As teclas usam a posição física, então funcionam em teclado ABNT2.
- **Traduções**: `translations/strings.csv` (`keys,pt_BR,en`), registrado no projeto. O painel de debug não é traduzido (marcado como debug).
- **Dados**: `GuardianData` (`scripts/data/guardian_data.gd`) e `data/guardians/ibere.tres` (HP 30, aura 4,0 m, velocidade, aceleração, desaceleração, giro e passiva como placeholders). Também `ArenaData` + `ArenaObstacle` e `data/arenas/arena_default.tres` (arena de 60 m, 6 pedras e 4 troncos guardados como círculos, para a Etapa 2).
- **Arena** (`scenes/arena/arena.tscn`): chão 60×60 verde-azulado escuro, paredes invisíveis mais uma mureta baixa visível na borda, pedras (cilindros de 7 lados) e troncos (caixas compridas), luz direcional azulada **sem sombras** e `WorldEnvironment` noturno.
- **Guardião** (`scenes/main/guardian.tscn`): cápsula clara com um "nariz" dourado que mostra para onde ele olha. Usa `Input.get_vector`, acelera e desacelera suavemente e vira na direção do movimento. Não sai da arena (paredes + limite no código). Círculo dourado da Aura de Luz no chão, com o raio vindo do `GuardianData`.
- **Câmera** (`FollowCamera`): vista de cima inclinada a 55°, segue o Guardião com suavização, tem `zoom_distance` e `target_zoom` (este será controlado pela Força da Legião na Etapa 3).
- **Debug** (`scripts/debug/debug_tools.gd`, só em build de debug): F1 painel (FPS, tempo de frame, contadores provisórios), F2 pedido de "pular onda" no `EventBus`, F3 +100 Luz, F4 mensagem "spawn 100+100 (Etapa 2)", F5 invencibilidade.
- **Scripts em `tools/`**: `validate.sh`, `test.sh`, `benchmark.sh` (avisa "disponível a partir da Etapa 2"), `export.sh`, `install_godot_linux.sh` e `known_warnings.txt` (vazio).
- **Testes**: um executor de testes feito à mão (`tests/test_runner.tscn`) e **37 testes**: sementes (`test_seed.gd`, pedido pela etapa), configuração do projeto, Input Map, matemática do movimento, dados, traduções, presets de exportação, teclas F1 a F5, e um teste de integração que roda a cena principal sem tela e confere o Guardião andando nas 8 direções, preso na arena, e a câmera seguindo a 55°.
- **Presets de exportação**: "Windows Desktop" (x86_64, `builds/windows/Folkhorde.exe`, um único `.exe`) e "Web" (**threads desligadas**, `builds/web/index.html`).
- **Capturas de tela**: mesmo sem monitor, renderizei a cena de verdade na nuvem (tela virtual Xvfb + OpenGL por software) e corrigi o que estava ruim: o chão quase não aparecia e o "nariz" do Guardião ficava escondido. Imagens em `docs/screenshots/`.
- **Git**: `.gitignore` da Godot, `.gitattributes` (finais de linha LF, importante para os `.sh` no Windows), commit e push para o GitHub.

### Resultado das validações da Etapa 1 na nuvem

- `tools/validate.sh`: **OK, zero erros e zero avisos** (31 arquivos carregados, cena principal rodada por 300 frames).
- `tools/test.sh`: **OK, 37 de 37 testes passaram.**
- `tools/export.sh windows`: o preset foi reconhecido, mas a exportação **não foi feita** porque os modelos de exportação não estão instalados na nuvem (pendente, ver abaixo).
