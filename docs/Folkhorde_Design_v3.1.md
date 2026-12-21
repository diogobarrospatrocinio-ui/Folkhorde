# FOLKHORDE: A Noite da Cuca — Documento de Design (v3.1, final)

> **Slogan:** *Derrote. Recrute.* (EN: *Beat them. Keep them.*)
> **Descrição em uma frase:** Todo inimigo que você derrota vira seu soldado.
> Versão 3.1 (final, com sistema de armas e dons): revisada por um tribunal de 5 especialistas (game design, mercado Steam, produção técnica Godot, jogador/jurado e marketing) e comparada com os maiores jogos do gênero (seção 19). Substitui as versões 1 e 2.

---

## 0. Mensagem para o engenheiro de prompts

Olá! Preciso que você crie os prompts para o **Claude Code** construir este jogo do zero na **Godot 4 (GDScript)**.

**O que preciso que você entregue:**

1. **Um `CLAUDE.md`** para a raiz do projeto, com as regras fixas da seção 14.1 (versão da Godot, renderizador, proibições, comandos de teste, definição de pronto). O Claude Code lê esse arquivo em toda sessão.
2. **Um prompt por etapa**, seguindo o plano da seção 15 (12 dias). Cada prompt deve ter: objetivo, o que construir, o que NÃO fazer ainda, entregáveis e critérios de pronto testáveis (seção 14.8), incluindo um **checklist manual** que eu (o Diogo) consiga seguir para testar.
3. **Começar pelo protótipo com formas simples** (cubos e cápsulas): a mecânica tem que ser divertida antes de qualquer arte.
4. **Respeitar a arquitetura de desempenho da seção 14** desde o primeiro prompt. Ela não é opcional: refazer depois custa dias.
5. **Dados em `.tres`** (Resources tipados), editáveis no Inspector, para eu balancear sem mexer em código.
6. Em todo prompt, pedir que o Claude Code **valide, rode o benchmark, faça commit, crie a tag do dia e atualize o `PROGRESSO.md`**.

**Quem sou eu e como trabalho:** sou estudante, não sou programador experiente. O Claude Code escreve o código e eu testo. Um chat separado do Claude atua como **coordenador do projeto** (seção 17): ele revisa o progresso e pode pedir ajustes nos prompts.

**Sobre as seções 19 e 20:** são contexto (referências de outros jogos e análise do nome). Não geram tarefas para o Claude Code.

**Modelo sugerido para o Claude Code:** Opus 5.5 com esforço alto (high); xhigh só em bugs difíceis.

**Prazo:** 12 dias, numa competição contra um amigo para ver quem faz o melhor jogo. Depois, se tiver potencial, o jogo será expandido e lançado na **Steam**, por isso o código precisa nascer organizado e expansível.

---

## 1. Visão geral

**Gênero:** roguelite de ação / survivors-like (inspirado em Vampire Survivors e Brotato), 3D low-poly, câmera de cima.

**Premissa:** a bruxa **Cuca** lançou a Noite Sem Fim sobre a mata e corrompeu as criaturas do folclore brasileiro (elas ficam roxas, com olhos brilhando). Você é um **Guardião** com um poder único: a **Aura de Luz**. Toda criatura derrotada dentro da sua aura é **purificada** e passa a lutar por você. Sobreviva até o amanhecer e derrote a Cuca numa batalha de exército contra exército.

**Fantasia do jogador:** começar com um punhado de aliados e terminar comandando uma horda de lendas que atropela tudo (o "levante-se" do Solo Leveling, com folclore brasileiro).

### Pilares (toda decisão deve servir a eles)
1. **Crescimento visível:** o jogador VÊ o próprio poder crescer na tela.
2. **Entendível em 10 segundos:** derrotou dentro da luz, virou seu.
3. **Escolhas de exército:** o "build" é a composição da horda, decidida pelo jogador.
4. **Caos legível:** muita coisa na tela, mas sempre se entende tudo (aliados dourados, inimigos roxos).
5. **Juice em tudo:** cada conversão, golpe e morte tem som, partícula e impacto.

### Diferenciais (o que deve aparecer nos primeiros 5 segundos de qualquer vídeo)
- A **Onda de Purificação**: uma elite cai e dezenas de inimigos viram aliados de uma vez ("+25!").
- **Formações controláveis** e a **Oferenda** (gastar a horda como recurso).
- **Chefes viram aliados lendários**, com entrada de cinema.
- **Batalha final de exército contra exército** contra a Cuca.

---

## 2. Loop de jogo

### Partida (versão da competição: 15 ondas, cerca de 13 a 15 minutos)
- Onda 1 dura 20s; cada onda seguinte, +5s, até o máximo de 60s. Ondas de chefe (5 e 10) duram até o chefe morrer (máximo 90s). **Onda 15 = Cuca.**
- Entre as ondas: **Loja** (seção 9).
- Fim: vitória (Cuca derrotada, amanhecer) ou derrota (Guardião morre).
- **Tela de resultado** com o **Card da Partida** compartilhável (seção 12.4) e o **replay automático do melhor momento** (o maior pico de conversões, em câmera lenta).

> Versão Steam: 20 ondas, mais chefes, mais biomas (seção 13).

### Durante a onda
1. Inimigos corrompidos surgem nas bordas da arena e vão atrás do Guardião e da horda.
2. Guardião e horda atacam automaticamente.
3. Inimigo derrotado **dentro da Aura de Luz** → vira aliado (seção 4). **Fora da aura** → vira **Luz** (moeda).
4. O jogador se move para: colocar a aura sobre a luta (crescer o exército) ou deixar a horda lutar longe (ganhar Luz). **Essa é a tensão central: exército × dinheiro.**
5. Toda morte dá **experiência**. Ao subir de nível, o jogo pausa e o jogador **escolhe 1 entre 3 opções**: uma Arma do Guardião ou um Dom da Legião (seção 8.5).

### Início rápido
- O Guardião começa com **5 Sapos aliados**. A horda precisa crescer já nos primeiros 15 segundos.

### Ensino progressivo (sem tutorial em texto)
- Onda 1: só movimento e aura. Inimigos fora da aura têm contorno cinza; **dentro da aura ficam com brilho dourado** ("convertível").
- Primeira fusão: pop-up de 2 segundos ("3 iguais = 1 veterano!").
- 1ª loja: só relíquias e Totens. "Treinar" aparece a partir da 3ª loja.
- **Formações destravam na onda 4** (pop-up curto). **Oferenda destrava na onda 6.**
- Texto de bônus de tribo só aparece quando o jogador está perto de um limiar.

### Meta (entre partidas)
- O **Caderno de Lendas** (desafios que desbloqueiam conteúdo) dá um objetivo a cada partida (seção 11).

---

## 3. Controles e câmera

| Ação | Teclado | Controle | Nome no Input Map |
|---|---|---|---|
| Mover | WASD / setas | Analógico esquerdo | `move_left`, `move_right`, `move_up`, `move_down` |
| Habilidade do Guardião | Espaço | A | `ability` |
| Oferenda | Shift | X | `offering` |
| Formação anterior/seguinte | Q / E | LB / RB | `formation_prev`, `formation_next` |
| Escolher opção ao subir de nível | 1 / 2 / 3 ou mouse | Direcional + A | `choice_1`, `choice_2`, `choice_3` |
| Pausa | Esc | Start | `pause` |
| Modo foto (versão Steam) | F | Select | `photo_mode` |

- Suporte a controle desde o dia 1 (Steam Deck).
- **Câmera:** top-down inclinada (~55°), segue o Guardião suavemente. O **zoom se afasta automaticamente** conforme a Força da Legião cresce. Esse afastamento é parte do "uau".

---

## 4. Conversão: a Aura de Luz

- O Guardião emite uma **Aura de Luz** (círculo dourado no chão), com **raio de 4m** (até 7m com upgrades).
- **Inimigo comum derrotado dentro da aura → sempre vira aliado.** Fora da aura → deixa 1 a 3 de Luz.
- Isso é **determinístico e visível**: o jogador sempre sabe por que algo converteu.
- Inimigos dentro da aura brilham em dourado (indicador de "convertível").
- **Aliado convertido usa os atributos da tabela de unidades (seção 7), sem o bônus de dificuldade da onda.** Os inimigos ficam mais fortes a cada onda e o exército não acompanha automaticamente: o jogador precisa de fusões, tribos e relíquias.
- **Limite da horda:** ao converter com a horda cheia, dispara uma fusão do tipo mais numeroso; se não for possível, vira +5 de Luz (seção 6.2).

### Elites e Onda de Purificação
- Elites **sempre** convertem, estejam onde estiverem, e disparam a **Onda de Purificação**: todos os inimigos comuns num **raio de 10m** viram aliados (máximo de **25**).
- **A primeira elite aparece na onda 3, escoltada por um enxame de 25 Sapos colados nela.** É o momento "uau", garantido antes dos 2 minutos.
- **Efeito (obrigatório e caprichado):** câmera lenta de 0,4s, flash branco, o roxo "escorre" e os corpos ficam dourados, som de sino/coral, número gigante "+25!", tremor de tela, câmera se afastando.

### Eventos raros (geram clipes e reações)
- **Purificação em cadeia:** se a Onda de Purificação pegar outra elite, ela também explode em purificação (chance real, sem limite de cadeia).
- **Elite Dourada (1% por elite):** brilha em ouro, e ao cair converte TODOS os inimigos da tela e dá 50 de Luz. Aparece um aviso "ELITE DOURADA!".
- **Maldição da Cuca (onda 12 em diante, 15% por onda):** a Cuca aparece no céu rindo e recorrompe 25% da horda (eles ficam roxos e viram inimigos). O jogador pode reconvertê-los.

### Altares da Mata (objetos no mapa, inspirados nos santuários do Megabonk e do Risk of Rain)
Dão motivo para o jogador se mover pela arena e criam decisões de risco e recompensa. A cada onda, 1 a 2 altares aparecem em pontos aleatórios da arena (marcados na borda da tela):
- **Altar de Luz:** fique 3s dentro dele e a Aura de Luz dobra de raio por 10s (ótimo para converter uma horda inteira).
- **Altar do Desafio:** ao ativar, chama uma elite extra agora; se vencer, ganha uma relíquia grátis na próxima loja. Opcional: o jogador escolhe arriscar.
- **Baú do Malasartes:** custa Luz (preço crescente) e dá uma recompensa aleatória, às vezes uma piada ("Era só uma pedra. Valeu!").
- **Altar Corrompido** (onda 8 em diante): destruí-lo dá 20 de Luz, mas dispara uma onda extra de inimigos por 10s.

---

## 5. Guardiões

O Guardião tem **30 de vida** (pouca, de propósito) e um ataque básico automático fraco.

| Guardião | Visual e fala | Arma inicial | Habilidade (recarga) | Passiva | Desbloqueio |
|---|---|---|---|---|---|
| **Iberê, o Pajé** | Jovem com cocar de penas luminosas e cajado. *"A mata ainda tem luz."* | Zarabatana | **Grito da Mata** (15s): aliados +50% de velocidade e dano por 5s | Aura +1m de raio | Inicial |
| **Jaci, a Caçadora** | Arqueira com pintura de lua no rosto. *"Ninguém escapa da lua."* | Arco da Lua (exclusivo dela) | **Chamado** (12s): toda a horda corre até à frente dela e causa dano em área ao chegar | Aliados +15% de dano | Desafio do Caderno |
| **Benta, a Benzedeira** *(versão Steam)* | Senhora com ramo de arruda. *"Benzi pior que você, menino."* | Ramo de Arruda (cura aliados próximos) | **Benzimento** (20s): revive até 10 aliados mortos nos últimos 5s | Começa com 3 Sapos extras | Versão Steam |

---

## 6. A horda

### 6.1 A horda é a sua vida
- **Golpe corpo a corpo no Guardião com um aliado a até 3m é absorvido pelo aliado** ("ele se joga na frente"). Sem aliados perto, o dano vai direto no Guardião.
- **Inimigos de projétil (Morcego, Boitatá) miram o Guardião.** Os projéteis também podem ser bloqueados por aliados no caminho.
- Se a vida do Guardião (30) zerar, a partida acaba.
- **Fúria do Último Guardião** (proteção contra espiral negativa): com menos de 10 aliados, o Guardião ganha +40% de dano, +25% de velocidade, aura +1m e **cura 1 de vida a cada conversão**. Aura vermelha. A virada tem que ser possível e emocionante.

### 6.2 Limite e fusão em veteranos
- **Limite de corpos aliados: 80** (até 120 com relíquias).
- **Fusão automática:** **3 unidades iguais do mesmo nível viram 1 veterano** do nível seguinte. **Nível máximo: 3.** Cada nível tem cerca de 2,5x o poder, é 25% maior e ganha um detalhe visual (coroa de folhas, brilho).
- **Força da Legião** (contador grande no HUD): Nível 1 = 1, Nível 2 = 3, Nível 3 = 9. O jogador sente que tem "300" com 80 corpos na tela.
- Unidades nível 3 não fundem mais; conversões extras desse tipo viram Luz quando o limite está cheio.

### 6.3 Formações (destravam na onda 4)
- **Escudo** (padrão): anel em volta do Guardião. Defensivo.
- **Investida:** cunha à frente, na direção do movimento. Mais dano, mais exposição.
- **Caçada:** a horda se espalha e caça num raio de 12m. Bom para Luz, ruim para converter (as mortes acontecem longe da aura).

### 6.4 Oferenda (destrava na onda 6)
- Sacrifica **10 unidades do tipo mais numeroso** (contadas em Força) para um efeito enorme daquela tribo. Recarga de 25s.
  - Sapos → **Chuva Ácida** na área.
  - Morcegos → **Revoada** que varre a tela.
  - Onças → **Estouro de Onças** em linha reta.
  - Sacis → **Tornado** que puxa e gira tudo por 4s.
  - Curupiras → **Mata Viva** (raízes prendem todos os inimigos por 3s).
  - Mulas → **Estouro da Boiada** de fogo atravessando a arena.
- A horda deixa de ser só um número e vira um recurso para gastar.

---

## 7. Unidades (versão da competição: 6)

Mesmos atributos como inimigo corrompido (roxo) e como aliado (dourado). Valores de Nível 1:

| Unidade | Papel | Vida | Dano | Vel. | Habilidade | Aparece na onda |
|---|---|---|---|---|---|---|
| **Sapo-Cururu** | Corpo a corpo barato | 20 | 4 | Média | Pulo em inimigos a até 4m | 1 |
| **Morcego-Vampiro** | Rápido, frágil, projétil quando inimigo | 10 | 3 | Muito alta | Voa (ignora obstáculos), suga 1 de vida por golpe | 1 |
| **Onça-Pintada** | Dano alto | 45 | 10 | Alta | Bote: a cada 4s, investida com dano dobrado | 4 |
| **Saci** | Controle | 30 | 5 | Alta | Redemoinho a cada 6s: puxa inimigos num raio de 3m por 1,5s | 6 |
| **Curupira** | Controle | 35 | 6 | Média | Pegadas invertidas: quem pisa fica confuso (anda para trás) por 2s | 8 |
| **Mula sem Cabeça** | Tanque/investida | 80 | 12 | Média | Galope em chamas: atravessa inimigos em linha reta, deixa rastro de fogo | 11 |

> Versão Steam: Boto (encanta e converte 1 inimigo a cada 8s), Capelobo (tanque que atrai a atenção), Iara, Corpo-Seco, Mapinguari e outras.

### Bônus de tribo (pela Força da Legião daquele tipo)
| Tribo | 3+ | 9+ | 27+ |
|---|---|---|---|
| Sapos | +20% de vida | Explodem em ácido ao morrer | Metade dos que morrem volta como girino |
| Morcegos | +20% de velocidade | Roubo de vida dobrado | Revoada automática a cada 10s |
| Onças | +15% de dano | Bote a cada 2,5s | O bote atordoa por 1s |
| Sacis | Redemoinho maior | Redemoinhos causam dano | Redemoinhos próximos se fundem num tornado |
| Curupiras | Confusão dura 3s | Inimigos confusos levam +30% de dano | Pegadas viram armadilhas que prendem |
| Mulas | Rastro de fogo maior | Imunes a lentidão | Galopam juntas a cada 12s (Estouro) |

### Evoluções de tribo (inspiradas nas evoluções de armas do Vampire Survivors)
Uma tribo com **27+ de Força** e a **relíquia certa** ganha, na loja seguinte, a oferta de **evolução**: todas as unidades daquele tipo viram uma versão lendária, com visual novo. Na competição, 3 evoluções (se houver tempo, dia 8); a lista completa fica para a Steam.

| Tribo + relíquia | Evolução |
|---|---|
| Sacis + Gorro do Saci | **Saci-Pererê Supremo:** o redemoinho vira um tornado que converte inimigos fracos |
| Mulas + Fogo-Fátuo | **Mula do Inferno:** galope deixa um rio de fogo permanente pela onda |
| Morcegos + Lua Cheia | **Morcegos da Lua de Sangue:** roubo de vida cura também o Guardião |

As evoluções aparecem no Caderno de Lendas como silhuetas com dicas, para o jogador descobrir as combinações.

### Personalidade (detalhes baratos que dão carisma)
- Um **Saci aliado** de vez em quando rouba o gorro de um inimigo, dá uma risada e some num redemoinho.
- A **Cuca** comenta em balões de fala conforme a horda cresce: *"Devolve minhas criaturas!"*, *"Isso não vai ficar assim!"*, *"Até o meu Lobisomem?!"*.

---

## 8. Inimigos, elites e chefes

### Escala de dificuldade
- Vida e dano dos inimigos: **+8% por onda (multiplicativo)**. Aliados NÃO herdam esse bônus.

### Elites
- Versão 3x maior de uma unidade, 6x a vida, aura roxa e barra de vida própria.
- Ao cair: viram aliado garantido + Onda de Purificação (seção 4).
- Ondas com elite: **3** (escoltada por 25 Sapos), 7, 9, 12 (2 elites), 14 (2 elites).

### Chefes
**Ao derrotar um chefe:** a tela congela, aparece em letras gigantes "O LOBISOMEM SE JUNTA À LEGIÃO" e ele entra na horda com um uivo que acende todo o exército. Vale para todo chefe.

| Onda | Chefe | Ataques | Como aliado lendário |
|---|---|---|---|
| 5 | **Lobisomem** | Uivo (invoca 10 morcegos), salto com área, fúria abaixo de 30% de vida | Uiva a cada 15s: aliados +30% de dano por 4s |
| 10 | **Boitatá** | Serpente de fogo que cerca o jogador, cuspe de fogo em linha (mira o Guardião), mergulho na terra | Orbita a horda e queima quem chega perto |
| 15 | **Cuca** (final) | **Fase 1:** feitiços em área e **3 caldeirões** que recorrompem aliados próximos. **Fase 2 (50% de vida):** invoca um exército espelho com **60% da sua Força da Legião (máximo 150 corpos)**. **Destruir os caldeirões purifica o exército espelho em massa**, e essa é a decisão-chave da luta | Vitória: o sol nasce, a luz varre a tela e tudo vira dourado |

> Versão Steam: Iara (onda 15), Cuca na onda 20 com 3ª fase, chefes de outros biomas.

### Tabela de ondas (versão da competição)
| Onda | Duração | Máx. inimigos vivos | Novidade |
|---|---|---|---|
| 1 | 20s | 20 | Sapos, Morcegos · começa com 5 Sapos aliados |
| 2 | 25s | 30 | |
| 3 | 30s | 45 | **1ª Elite + 25 Sapos (momento "uau")** |
| 4 | 35s | 50 | Onças · formações destravam |
| 5 | até 90s | 40 | **Chefe: Lobisomem** |
| 6 | 45s | 60 | Sacis · Oferenda destrava |
| 7 | 50s | 75 | Elite |
| 8 | 55s | 90 | Curupiras |
| 9 | 60s | 100 | Elite |
| 10 | até 90s | 80 | **Chefe: Boitatá** |
| 11 | 60s | 120 | Mulas sem Cabeça |
| 12 | 60s | 135 | 2 Elites · Maldição da Cuca possível |
| 13 | 60s | 150 | Onda de horda (o dobro por 15s) |
| 14 | 60s | 170 | 2 Elites, todos os tipos |
| 15 | até o fim | — | **Cuca** |

> Limite técnico: máximo de **250 inimigos** vivos. Todos os números ficam em `.tres` para balancear.

---

## 8.5 Subir de nível: Armas do Guardião e Dons da Legião

### A decisão de design (por que é um sistema misto)
Foram analisadas três opções para a escolha "1 entre 3" ao subir de nível:

| Opção | Prós | Contras | Veredito |
|---|---|---|---|
| **Só armas** (como Vampire Survivors e Brotato) | Familiar, divertido, visual | O Guardião fica forte sozinho e a horda perde importância; vira "mais um survivors-like" | ❌ |
| **Só melhorias do exército** | Reforça o gancho | É o modelo do concorrente direto, o Boneraiser Minions (lá, subir de nível invoca e melhora lacaios); o Guardião fica sem graça de jogar | ❌ |
| **Misto: Armas que comandam a horda + Dons da Legião** | O jogador sente o Guardião ficar poderoso E o exército crescer; muitas armas interagem com a horda e com a aura; nenhum concorrente faz assim | Mais conteúdo para balancear | ✅ **Escolhido** |

**Regra de ouro:** as armas do Guardião são **mais fracas** que as do Vampire Survivors. Metade delas ajuda a horda ou prende inimigos dentro da aura. O exército continua sendo a estrela.

### Experiência e nível
- Toda morte dá experiência: inimigo comum 1, elite 10, chefe 50. A barra fica logo abaixo da Força da Legião.
- Experiência para o próximo nível: `10 + 6 × (nível atual − 1)`. Meta: cerca de 1 subida por minuto (15 a 18 níveis por partida). Valores em `.tres`.
- Ao subir de nível: **pausa, efeito de luz, 3 cartas**. Regras de sorteio:
  - Se houver espaço livre ou arma para melhorar, pelo menos **1 Arma** e pelo menos **1 Dom** entre as 3.
  - Nas ondas finais, aumenta a chance de Dons Tribais.
  - **1 reroll por nível** (grátis) e a opção **Pular** (dá 10 de Luz).
- **Espaços:** 4 Armas + 4 Dons. Cada um vai do nível 1 ao 5. A arma inicial do guardião ocupa 1 espaço.

### Armas do Guardião (versão da competição: 6 + a exclusiva da Jaci)
| Arma | Nível 1 | Melhorias (níveis 2–5) | Papel |
|---|---|---|---|
| **Zarabatana** (inicial do Iberê) | Dardo no inimigo mais próximo: 8 de dano, 1,5/s, alcance 8m | +1 dardo, +dano, +velocidade | Dano básico |
| **Borduna** | Golpe giratório em volta do Guardião: 12 de dano, raio 2,5m, a cada 2s | +raio, +dano, empurra inimigos | Defesa de perto |
| **Fogo de Tocha** | Rastro de fogo por onde o Guardião anda: 5 de dano/s por 3s | Rastro mais longo e largo, +dano | Controle de área |
| **Maracá** | A cada 5s, onda sonora (raio 4m): atordoa inimigos por 0,5s e dá +20% de velocidade de ataque aos aliados por 3s | +raio, +atordoamento, +bônus | **Suporte da horda** |
| **Boleadeira** | A cada 4s, prende 3 inimigos no lugar por 2s | +alvos, +duração | **Segura inimigos dentro da aura** |
| **Tambor de Guerra** | A cada 6s, aliados num raio de 6m ganham +25% de dano por 3s | +raio, +bônus, +duração | **Suporte da horda** |
| **Arco da Lua** (inicial e exclusivo da Jaci) | Flecha que atravessa até 4 inimigos: 10 de dano, 1/s | +flechas, +perfuração | Dano em linha |

> Versão Steam: Lança de Ipê (bumerangue), Zunidor (círculo de vento), Cajado do Pajé (raios em cadeia), Rede de Pesca e outras.

### Evoluções de arma (arma no nível 5 + relíquia certa, como no Vampire Survivors)
A evolução aparece como uma carta dourada especial na próxima subida de nível.

| Arma + relíquia | Evolução |
|---|---|
| Maracá + Pena do Uirapuru | **Canto do Uirapuru:** inimigos atordoados com menos de 30% de vida dentro do raio viram aliados |
| Boleadeira + Escama da Iara | **Rede da Iara:** prende todos os inimigos numa área grande e os puxa para dentro da aura |
| Tambor de Guerra + Dente do Lobisomem | **Tambor do Lobisomem:** a cada batida, um uivo dá +50% de dano e roubo de vida a toda a horda |
| Fogo de Tocha + Fogo-Fátuo | **Trilha do Boitatá:** o rastro vira uma serpente de fogo que persegue inimigos |
| Zarabatana + Olho da Coruja | **Dardo da Coruja:** dardos ricocheteiam entre 3 inimigos |

As evoluções aparecem no Caderno de Lendas como silhuetas com dicas.

### Dons da Legião (versão da competição: 8)
Melhorias passivas do exército e do Guardião. Cada uma vai do nível 1 ao 5.

| Dom | Efeito por nível |
|---|---|
| **Aura Ampla** | Aura de Luz +0,5m de raio |
| **Fileiras Maiores** | Limite da horda +8 |
| **Sangue Valente** | Aliados +8% de dano |
| **Couro Grosso** | Aliados +10% de vida |
| **Passo Ligeiro** | Aliados +8% de velocidade |
| **Elo da Tribo** | Cada tribo conta +1 de Força para os limiares (3/9/27) |
| **Bênção da Fusão** | +8% de chance de um convertido já entrar no nível 2 |
| **Vigor do Guardião** | Guardião +6 de vida máxima e −5% de recarga das habilidades |

### Dons Tribais (se houver tempo; nível único)
Só aparecem se você tem 3+ de Força daquela tribo. Mudam como a tribo funciona e deixam cada exército com cara própria:
- **Sapos:** o pulo deixa uma poça de veneno.
- **Morcegos:** cada golpe tem chance de cegar o inimigo (ele erra o ataque).
- **Onças:** o bote passa a acertar todos os inimigos no caminho.
- **Sacis:** redemoinhos duram +1s e roubam Luz dos inimigos.
- **Curupiras:** inimigos confusos atacam outros inimigos.
- **Mulas:** o galope fica duas vezes mais longo.

---

## 9. Loja entre ondas

- Moeda: **Luz**. Ímã de coleta com raio de 2m (aumenta com relíquias). Ao fim da onda, a Luz do chão é recolhida automaticamente.
- **4 ofertas** sorteadas. **Rerolar:** 3 de Luz, +2 a cada reroll na mesma loja. É possível **travar** uma oferta.
- **A loja NÃO vende unidades comuns** (a conversão é a fonte de unidades). Ela vende:
  1. **Totens:** moldam a composição da horda. Ex.: *Totem da Onça* = Onças aparecem com o dobro de frequência nas próximas ondas e chegam já com brilho dourado. É assim que o jogador decide o build.
  2. **Treinar:** +1 nível de tribo para um tipo (conta como +3 de Força para os limiares). A partir da 3ª loja.
  3. **Relíquias** (seção 10).
- Melhorias do Guardião e de atributos do exército ficam no **subir de nível** (seção 8.5). A loja cuida do **rumo do build**: que tribos vão aparecer (Totens), força das tribos (Treinar) e relíquias, **incluindo as relíquias que liberam as evoluções de arma**.
- Raridades: comum (branco), rara (azul), épica (roxo), lendária (dourado). Raridades altas ficam mais frequentes nas ondas finais.
- Preços sobem ~6% por onda.
- **O vendedor é o Pedro Malasartes**, o malandro do folclore. Ele zomba do jogador a cada compra (*"Valeu, otário!"*, *"Essa relíquia era da minha avó... juro."*, *"Volte sempre, freguês sem dinheiro!"*). Humor barato que dá personalidade (inspirado nos vendedores do Megabonk).

---

## 10. Relíquias (versão da competição: 12)

Nomes inspirados em mitos e criaturas, não em objetos do dia a dia.

| # | Relíquia | Raridade | Efeito |
|---|---|---|---|
| 1 | **Dente do Lobisomem** | Comum | Aliados +10% de velocidade de ataque |
| 2 | **Escama da Iara** | Comum | Aura de Luz +1m de raio |
| 3 | **Pena do Uirapuru** | Comum | Recarga das habilidades −20% |
| 4 | **Casco do Jabuti** | Comum | Guardião recebe −20% de dano e +10 de vida |
| 5 | **Olho da Coruja** | Comum | Ímã de Luz +60% |
| 6 | **Gorro do Saci** | Rara | 1 de cada 5 inimigos mortos FORA da aura também vira aliado |
| 7 | **Fogueira dos Ancestrais** | Rara | Aliados perto do Guardião regeneram 1 de vida/s |
| 8 | **Cocar do Cacique** | Rara | Limite da horda +15 |
| 9 | **Fogo-Fátuo** | Épica | Aliados mortos explodem em chamas |
| 10 | **Lua Cheia** | Épica | A cada 30s, por 5s, aliados ficam 50% maiores e mais fortes |
| 11 | **Pacto com a Noite** | Lendária | Aura +2m, mas os aliados têm −20% de vida |
| 12 | **Coração da Mata** | Lendária | Ao chegar a 100 de Força, uma Onda de Purificação grátis a cada 20s |

> Implementar como dados + **efeitos reutilizáveis**: modificador de atributo, gatilho ao matar, ao morrer, ao converter, a cada X segundos. Assim criar relíquias novas depois é só dado.
> Versão Steam: mais 20+ relíquias (já há ideias: Raiz Amaldiçoada, Eco da Mata, Grito Coletivo, Espírito Protetor, Moeda do Garimpo, Cofrinho de Barro).

---

## 11. Progressão permanente: o Caderno de Lendas

Em vez de uma moeda para gastar num menu, o progresso vem de **desafios** (modelo do Vampire Survivors e do Megabonk): cada desafio cumprido desbloqueia algo novo. Isso dá ao jogador um objetivo em toda partida, e é conteúdo barato de fazer.

**Versão da competição: 12 desafios** (dados em `.tres`, mostrados numa tela "Caderno de Lendas" com o progresso de cada um)

| # | Desafio | Desbloqueia |
|---|---|---|
| 1 | Chegar à onda 5 | Relíquia Olho da Coruja |
| 2 | Ter 50 de Força da Legião | Arma Tambor de Guerra |
| 3 | Derrotar o Lobisomem | **Jaci, a Caçadora** |
| 4 | Converter 25 de uma vez numa Onda de Purificação | Relíquia Coração da Mata |
| 5 | Ter uma unidade nível 3 | Arma Fogo de Tocha |
| 6 | Usar a Oferenda 5 vezes numa partida | Relíquia Fogo-Fátuo |
| 7 | Derrotar o Boitatá | Relíquia Lua Cheia |
| 8 | Ativar 3 Altares numa partida | Relíquia Pena do Uirapuru |
| 9 | Vencer a partida | Desafio Diário + Modo Noite Eterna (inimigos +30%) |
| 10 | Vencer com 27+ de uma mesma tribo | Evoluções de tribo aparecem na loja |
| 11 | Vencer sem nunca usar a formação Escudo | Relíquia Pacto com a Noite |
| 12 | Ver uma Elite Dourada | Visual dourado para o Guardião |

- O conteúdo bloqueado aparece no Caderno com uma silhueta e a dica do desafio (gera curiosidade).
- **Recordes salvos:** maior Força da Legião, maior Onda de Purificação, melhor onda, vitórias, recorde do Desafio Diário.
- **Save** em `user://save.json` (progresso e recordes). Dados de jogo continuam em `.tres`.
- Versão Steam: 60+ desafios, Sementes da Mata e Árvore da Vida para melhorias permanentes, **Pactos da Cuca** (seção 13), Modo Infinito, fase secreta com final verdadeiro e créditos, conquistas da Steam espelhando o Caderno, menu de "segredos" com códigos (como no Vampire Survivors).

---

## 12. Arte, áudio, interface e divulgação

### 12.1 Arte
- **Low-poly, cores chapadas e saturadas, noite azulada.** Paleta fixa: **aliados dourado/âmbar**, **inimigos roxo/magenta com olhos brilhando**, cenário azul-esverdeado escuro.
- **Shader próprio de contorno** (outline) e paleta aplicada a todos os modelos, para o jogo ter identidade e não parecer "asset flip" de pacotes gratuitos.
- **Assets:** Kenney e Quaternius (CC0, uso comercial livre). Não existem modelos prontos de Saci, Curupira ou Mula: usar criaturas e humanoides genéricos com **acessórios simples feitos de primitivos** (gorro vermelho e uma perna só no Saci; cabelo de fogo e pés virados no Curupira; chamas no lugar da cabeça na Mula). Leitura por cor e silhueta.
- **Sem esqueleto e sem animação de modelo nas unidades:** squash, balanço e "pulinho" ficam num **shader de vértice** (seção 14).
- **Arena:** clareira da mata de 60x60m, árvores na borda, pedras e troncos como obstáculos. A iluminação vai do roxo (noite) ao laranja (amanhecer) ao longo das ondas.
- **Arte-chave / thumbnail (para a página e vídeos):** uma silhueta icônica em primeiro plano (Mula sem Cabeça em chamas ou o Saci) com a horda dourada atrás contra uma maré roxa.

### 12.2 Áudio
- Música: percussão brasileira com clima sombrio que ganha camadas conforme a horda cresce (mais intensa e festiva).
- Efeitos essenciais: conversão (sino/coral), golpes, mortes, coleta de Luz, fusão (som ascendente), elite caindo (impacto grave), chefe se juntando à legião, loja. Sons gratuitos (Kenney Audio, Freesound CC0). **Placeholders já no dia 5.**

### 12.3 Interface
- **HUD:** vida do Guardião, **Força da Legião** (grande, pulsa quando cresce), onda e tempo, Luz, recarga da habilidade e da Oferenda, formação atual.
- **Menus:** principal, seleção de guardião, Caderno de Lendas, opções (volume, tela cheia, idioma, números de dano on/off), pausa, loja, resultado.
- **Idiomas:** português e inglês desde o início (arquivos de tradução da Godot). Descrições curtas para o público de fora: *"Saci, the one-legged trickster"*.

### 12.4 Funcionalidades de divulgação (entram na versão da competição)
- **Card da Partida:** ao fim, uma imagem automática (16:9 e 9:16) com Força máxima, maior Onda de Purificação ("+73!"), unidade MVP, guardião e seed. Botão para salvar o PNG.
- **Desafio Diário:** mesma seed para todo mundo no dia, com recorde local. Perfeito para "bate meu recorde na seed de hoje" com o amigo.
- **Código de Desafio:** o Card da Partida mostra um código curto (ex.: `SACI-4821`). Digitar esse código no menu inicia exatamente a mesma partida (mesma seed). É o "duelo" entre amigos: os dois jogam a mesma run e comparam a Força máxima.
- **Replay do melhor momento:** o jogo registra o maior pico de conversões e mostra em câmera lenta na tela de resultado.
- Versão Steam: modo foto (pausa, esconde HUD, zoom e rotação livres).

### 12.5 Juice (obrigatório)
Tremor de tela, hit-stop curto em golpes fortes, partículas em toda morte, números flutuantes, flash e câmera lenta nas conversões em massa, squash and stretch nas unidades (shader), contador da Legião pulando, câmera se afastando conforme a horda cresce. **O juice básico entra no dia 5**, não no fim.

---

## 13. Escopo

### Versão da competição (12 dias): OBRIGATÓRIO
- 1 arena · **15 ondas** · Lobisomem, Boitatá e Cuca (2 fases)
- **6 unidades** com bônus de tribo · fusão até nível 3 · Oferenda
- 1 guardião obrigatório (Iberê) + Jaci se houver tempo · 3 formações
- Altares da Mata · Pedro Malasartes na loja · Caderno de Lendas com 12 desafios
- 3 evoluções de tribo (se houver tempo)
- Aura de Luz, elites, Onda de Purificação, eventos raros
- **12 relíquias** · loja com Totens, Treinar e relíquias
- **Subir de nível com 1 entre 3:** 6 armas + Arco da Lua, 8 Dons da Legião, 5 evoluções de arma
- Card da Partida, Desafio Diário, replay do melhor momento, recordes, save
- Menus, PT/EN, áudio e juice
- Exportação **Windows + Web** (itch.io)

### Ordem de cortes (avaliar a partir do dia 4, não só "se atrasar")
1. Desafios 8 a 12 do Caderno (ficam 7)
2. Jaci (fica 1 guardião)
3. Formação "Caçada"
4. Eventos raros (fica só a Purificação em cadeia)
5. Replay do melhor momento
6. Relíquias 9 a 12
7. Evoluções de tribo
8. Dons Tribais
9. Evoluções de arma (ficam 2: Canto do Uirapuru e Tambor do Lobisomem)
10. Altar Corrompido e Baú do Malasartes

### Versão Steam (depois)
- 20 ondas por partida e **3 biomas** como fases em sequência (mata → sertão → cidade assombrada), no modelo do Deep Rock Galactic: Survivor, que divide cada partida em várias fases curtas.
- **Missões opcionais por onda** (também do DRG: Survivor): proteger a Árvore Sagrada por 20s, escoltar um curandeiro, destruir 3 caldeirões. Recompensa extra para quem cumprir.
- **Pactos da Cuca** (modelo do Calor do Hades): antes da partida, o jogador ativa modificadores de dificuldade (inimigos mais rápidos, aura menor, elites com escudo...) em troca de mais Sementes. Dificuldade escolhida, não imposta.
- **Modo Noite Eterna** (como o Agony Mode do Halls of Torment, que muitos jogadores consideram o "jogo de verdade"): versão difícil desbloqueada após vencer.
- Iara, Corpo-Seco, Mapinguari, Benta, Boto, Capelobo e mais guardiões que **mudam as regras** (estilo Brotato: ex.: um guardião sem aura que converte só com elites; um que não ataca mas tem horda dobrada).
- 60+ desafios no Caderno, Sementes e Árvore da Vida, menu de segredos com códigos, fase secreta com final verdadeiro, conquistas, nuvem, modo foto, ranking online do Desafio Diário.
- Demo com as ondas 1 a 5 + Lobisomem para o Steam Next Fest.

---

## 14. Requisitos técnicos (obrigatórios)

### 14.1 Regras fixas (vão para o `CLAUDE.md`)
- **Godot 4, versão estável.** Na primeira sessão, o Claude Code detecta a versão instalada, anota a versão exata e o caminho do executável no `README.md` e no `CLAUDE.md`, e nunca troca de versão.
- **Renderizador Compatibility desde o dia 1** (é o único que exporta para Web/WebGL2).
- **GDScript com tipagem estática.**
- **PROIBIDO para unidades (aliados e inimigos comuns):** um nó por unidade, `CharacterBody3D`, `RigidBody3D`, `NavigationAgent3D`, `_process` individual, `AnimationPlayer`/esqueletos. Chefes e o Guardião podem ser nós normais.
- **Sem sombras em tempo real nas unidades.** Materiais simples.
- Todo dado de jogo em **`.tres` (Resources tipados)**. Nada de JSON para dados de jogo.

### 14.2 Arquitetura de multidão (decidida, não opcional)
- **`CrowdManager`**: um único sistema guarda TODAS as unidades comuns como **dados em arrays** (posição, velocidade, vida, tipo, nível, time, alvo, recarga).
- **Renderização: um `MultiMeshInstance3D` por tipo de unidade.** Time e cor via cor/`INSTANCE_CUSTOM` por instância. **Converter = trocar o time e a cor do índice**, sem criar nem destruir nada.
- **Animação por shader de vértice** (balanço, pulinho, squash), usando o tempo e um valor por instância.
- **Grade espacial em array fixo**: arena de 60m em células de 2,5m. Reconstruída de forma barata a cada frame (ou incremental). Nunca um Dictionary recriado a cada frame.
- **Movimento por steering simples:** seguir alvo/formação + separação dos vizinhos da grade. Nada de pathfinding.
- **Decisão de alvo escalonada:** cada unidade reavalia o alvo a cada 0,2–0,3s (dividir as unidades em lotes por frame).
- **Obstáculos** (pedras, troncos) são círculos com empurrão simples.
- **Pooling** para projéteis, partículas e números de dano.
- **Limites:** 120 aliados + 250 inimigos. Exército espelho da Cuca: `min(60% da Força, 150 corpos)`.

### 14.3 Estrutura de pastas
```
res://
  scenes/        (main, arena, ui, bosses, benchmark)
  scripts/
    systems/     (CrowdManager, WaveManager, ConversionSystem, ShopSystem, RelicSystem, SaveSystem, AudioManager)
    data/        (classes Resource: UnitData, WaveData, RelicData, GuardianData, BossData, TotemData, WeaponData, BoonData, AltarData, ChallengeData, EvolutionData)
    ui/
    debug/
  data/
    units/ waves/ relics/ guardians/ bosses/ totems/ weapons/ boons/ altars/ challenges/ evolutions/   (.tres)
  assets/
    models/ textures/ shaders/ audio/ fonts/
  translations/
  tests/
```

### 14.4 Autoloads
`GameState` (estado da partida e seed), `EventBus` (sinais globais), `SaveSystem`, `AudioManager`, `Settings`.

### 14.5 Sinais principais (no `EventBus`)
| Sinal | Parâmetros |
|---|---|
| `enemy_killed` | `unit_type, position, inside_aura: bool` |
| `unit_converted` | `unit_type, position, source` (aura/elite/relíquia) |
| `purification_wave` | `position, count` |
| `units_merged` | `unit_type, new_level` |
| `ally_died` | `unit_type, position` |
| `guardian_damaged` | `amount, hp_left` |
| `level_up` | `new_level, choices: Array` |
| `weapon_evolved` | `weapon_id, evolution_id` |
| `wave_started` / `wave_ended` | `wave_number` |
| `boss_defeated` | `boss_id` |
| `run_ended` | `victory: bool, stats: Dictionary` |

### 14.6 Debug (desde o dia 1)
| Tecla | Função |
|---|---|
| F1 | Mostrar/ocultar FPS, tempo de frame e contagem de unidades |
| F2 | Pular para a próxima onda |
| F3 | +100 de Luz |
| F4 | Spawnar 100 aliados + 100 inimigos |
| F5 | Guardião invencível |

### 14.7 Testes e validação
- **Validação de scripts** ao fim de toda etapa: rodar a Godot em modo `--headless` para carregar o projeto e garantir **zero erros** no console.
- **Cena de benchmark automática** (`scenes/benchmark`): spawna 120 aliados + 250 inimigos lutando por 30s e imprime FPS médio e mínimo e o tempo de frame. Rodar ao fim de toda etapa a partir do dia 2.
- **Meta de desempenho:** 60 FPS na versão Windows; mínimo de 45 FPS na versão Web. Se a Web não aguentar, reduzir os limites só na Web.
- **Regra de segurança do 3D:** se o benchmark do dia 2 não atingir a meta mesmo com a arquitetura acima, **migrar para 2D na hora** (mesma lógica, câmera e sprites 2D), sem insistir.
- **Presets de exportação Windows e Web criados no dia 1.** Web **sem threads** (para funcionar no itch.io sem configurar cabeçalhos). **Testar a exportação Web no dia 4.**

### 14.8 Definição de "pronto" (vale para TODA etapa)
1. O projeto abre e roda sem erros nem avisos novos no console.
2. O benchmark passa na meta (a partir do dia 2).
3. O checklist manual da etapa foi escrito no `PROGRESSO.md` para o Diogo testar.
4. Commit feito e **tag Git do dia** criada (`dia-01`, `dia-02`...), para poder voltar atrás.
5. `PROGRESSO.md` atualizado: o que foi feito, o que falta, problemas conhecidos, próximos passos.

---

## 15. Plano dos 12 dias

| Dia | Foco | Pronto quando... | Playtest |
|---|---|---|---|
| 1 | Projeto Godot (Compatibility), Git, `CLAUDE.md`, pastas, autoloads, Input Map, presets de exportação, arena com cubos, Guardião se move, câmera, debug F1–F5 | O Guardião anda com teclado e controle; exportação Windows abre | |
| 2 | `CrowdManager` + MultiMesh + grade espacial; inimigos surgem e perseguem; ataque automático; **Aura de Luz e conversão**; cena de benchmark | A horda cresce dentro da aura; **benchmark: 60 FPS com 120 + 250** (senão: 2D) | |
| 3 | Combate aliado × inimigo, absorção de dano pela horda, vida do Guardião, Fúria, Força da Legião, zoom dinâmico, início com 5 Sapos | **Divertido com cubos.** Se não for, ajustar antes de seguir | ✔ 1º playtest |
| 4 | Fusão em veteranos, formações, `WaveManager` com ondas em `.tres`, Luz e loja básica, 4 unidades com habilidades, **experiência e tela de subir de nível com 2 armas e 4 Dons**; **testar exportação Web** | Partida jogável da onda 1 à 9; Web roda | |
| 5 | Elites + Onda de Purificação + **juice básico** (flash, tremor, câmera lenta, números) + **sons placeholder**; chefe Lobisomem com entrada de cinema | O momento "uau" acontece na onda 3 e impressiona | |
| 6 | Unidades restantes, bônus de tribo, Oferenda, sistema de relíquias + 6 relíquias, Totens, **armas e Dons restantes**, Boitatá, Cuca (fase 1 e 2 simples), telas de vitória e derrota | **MARCO: jogo completo da onda 1 à 15, mesmo feio** | ✔ 2º playtest |
| 7 | Modelos low-poly + acessórios do folclore, shader de contorno e paleta, shader de animação, arena decorada, luz noite → amanhecer | Parece um jogo de verdade | |
| 8 | Relíquias restantes, **evoluções de arma**, Altares, eventos raros, Pedro Malasartes, Caderno de Lendas, save e recordes; Jaci, Dons Tribais e evoluções de tribo **se houver tempo** | Desafios desbloqueiam conteúdo; recordes salvam | |
| 9 | Cuca completa (caldeirões, falas), personalidade (Saci zoeiro), juice completo, Card da Partida, Desafio Diário, replay | **Funcionalidades congeladas** | |
| 10 | Música e áudio final, menus, opções, PT/EN | Jogo completo e com som | |
| 11 | Balanceamento, desempenho no pior caso (Windows e Web), correções | Jogadores novos entendem sozinhos e querem jogar de novo | ✔ 3º playtest |
| 12 | Só bugs. Exportar Windows + Web, testar as versões exportadas do início ao fim, publicar a Web no itch.io (privada ou pública) | Executável final e link Web testados | |

---

## 16. Riscos e como evitá-los

| Risco | Mitigação |
|---|---|
| Jogo trava com muitas unidades | Arquitetura da seção 14.2 desde o dia 2, benchmark diário, limites, fusão; plano B 2D |
| Web não roda | Compatibility desde o dia 1, Web sem threads, teste no dia 4, limites menores na Web |
| Tela ilegível | Paleta fixa por time, contorno, brilho de "convertível", zoom dinâmico |
| Bola de neve | Aliados sem bônus de onda, Guardião frágil, Maldição da Cuca, limites de purificação |
| Sistemas demais confundem | Ensino progressivo (seção 2), formações na onda 4, Oferenda na onda 6 |
| Partida longa para julgar | 15 ondas (~14 min) na competição |
| Parecer "mais um jogo de minions" (ex.: Boneraiser Minions) | Aura, Onda de Purificação, Oferenda, chefes aliados, batalha de exércitos, shader próprio. Atacar as duas maiores críticas ao Boneraiser: visual confuso (aqui: paleta fixa, contorno, 3D com zoom) e classes pouco distintas (aqui: guardiões que mudam regras) |
| Gastar dias com arte cedo | Formas simples até o dia 6 |
| Escopo estourar | Ordem de cortes avaliada desde o dia 4; congelamento no dia 9 |
| Claude Code não vê a tela | Validação headless, benchmark automático, checklist manual do Diogo, tags diárias |

---

## 17. Fluxo de trabalho e coordenação

| Papel | Quem | Responsabilidade |
|---|---|---|
| Dono do jogo | Diogo | Decide, testa no computador, leva os relatórios ao coordenador |
| Coordenador | Chat do Claude (projeto do jogo) | Mantém este documento, revisa o progresso diário, decide prioridades e cortes, escreve correções |
| Engenheiro de prompts | Projeto do Claude | Transforma este documento no `CLAUDE.md` e nos 12 prompts de etapa |
| Construtor | Claude Code, no computador do Diogo | Escreve o código, testa, faz commits, atualiza o `PROGRESSO.md` |

**Ciclo diário:**
1. O Diogo entrega o prompt do dia ao Claude Code.
2. O Claude Code constrói, valida, roda o benchmark, faz commit/tag e atualiza o `PROGRESSO.md`.
3. O Diogo segue o checklist manual e anota o que achou (e grava a tela para os vídeos de divulgação).
4. O Diogo leva ao coordenador: o `PROGRESSO.md`, o resultado do benchmark e as impressões (ou o coordenador lê o repositório no GitHub).
5. O coordenador ajusta o plano e, se preciso, escreve a correção que vai direto ao Claude Code antes do prompt do dia seguinte.

---

## 18. Divulgação

- **Durante os 12 dias:** gravar a tela todo dia e postar um vídeo curto por dia ("Dia 3: os cubos já viram exército"). O desafio "fiz um jogo em 12 dias com IA" é conteúdo por si só.
- **Vídeo principal:** 15s, câmera de cima. "Minuto 1:" com o Guardião e poucos sapos → corte seco no drop da música → "Minuto 14:" com a câmera se afastando para revelar a horda dourada atropelando o exército da Cuca. Legenda: *"fiz um jogo onde todo inimigo que você derrota vira seu soldado"*.
- **Dia 12:** versão Web no itch.io para testar se o gancho funciona com estranhos.
- **Depois da competição, se houver potencial:** página na Steam (taxa de US$ 100) o quanto antes para juntar wishlists; preço na faixa de US$ 4,99–6,99 com preço regional para o Brasil; demo (ondas 1–5 + Lobisomem) para o Steam Next Fest. **Antes de criar a página, confirmar que o nome "Folkhorde" está livre** (SteamDB, INPI e USPTO).

---

## 19. Referências: o que pegamos de cada jogo famoso

| Jogo | O que ele faz muito bem | O que o Folkhorde pega |
|---|---|---|
| **Vampire Survivors** | Simplicidade (só andar), evoluções de armas, enorme quantidade de desbloqueios por conquistas, segredos | Controle de um botão só, escolha de 1 entre 3 ao subir de nível, armas e evoluções de arma, evoluções de tribo, Caderno de Lendas, silhuetas com dicas, menu de segredos (Steam) |
| **Brotato** | Ondas curtas com loja entre elas, personagens que mudam as regras, níveis de perigo | Estrutura de ondas + loja, guardiões que mudam regras (Steam), Modo Noite Eterna |
| **Megabonk** | Salto para o 3D justificado por bom design de mapa, santuários e baús espalhados, humor absurdo, vendedor que zomba do jogador, missões que desbloqueiam itens, sucesso com streamers | Altares da Mata, Baú e Pedro Malasartes, humor da Cuca e do Saci, desafios que desbloqueiam conteúdo, foco em clipes |
| **Deep Rock Galactic: Survivor** | Objetivos além de sobreviver, partida dividida em fases curtas, controles simplificados mas jogo difícil | Missões opcionais por onda e biomas em sequência (Steam); controles simples e desafio de verdade |
| **Halls of Torment** | Profundidade de atributos e itens, modo difícil que vira o "jogo de verdade" | Modo Noite Eterna; profundidade de builds na versão Steam |
| **Boneraiser Minions** (concorrente direto) | Exército de lacaios, fusão de lacaios (qualidade × quantidade), muito conteúdo, chefe no fim de toda partida; subir de nível invoca e melhora lacaios | Não copiar o level-up só de exército dele (por isso o sistema misto da seção 8.5). Aprender com as críticas: visual confuso e classes parecidas. O Folkhorde resolve com paleta fixa, contorno, zoom e guardiões distintos, e se diferencia pela conversão de inimigos, Purificação e chefes aliados |
| **Hades** | Sistema de Calor (dificuldade escolhida pelo jogador), personagens com falas entre partidas | Pactos da Cuca (Steam), falas da Cuca e do Malasartes |
| **Balatro** | Partidas com seed, desafio de "só mais uma" | Desafio Diário e Código de Desafio |

**Lição comum a todos:** o núcleo é simples de entender e difícil de dominar, e o jogador sempre tem um próximo objetivo (um desafio, um desbloqueio, um recorde).

---

## 20. Análise do nome

**Nome escolhido: FOLKHORDE: A Noite da Cuca** (EN: *FOLKHORDE: Night of the Cuca*).

| Nome | Busca e unicidade | Comunica o jogo | Em português | Em inglês (Steam) | Para a competição | Nota |
|---|---|---|---|---|---|---|
| **Folkhorde** | Nenhum jogo encontrado com esse nome | Folclore + horda (o gênero) | "Fólk-hórdi", fácil | Claro e com cara de Steam | Diferente e marcante | **9** |
| Folklord | Nenhum jogo encontrado, mas soa quase igual a "folklore", e a busca seria afogada por esse termo | Comandante de lendas | Fácil | Bom, mas se confunde | Bom | 7 |
| Folklegion | Livre, mas "Legion" está saturado na Steam | Folclore + exército | Ok | Ok | Ok | 6,5 |
| Legião das Lendas | Lembra *League of Legends* (marca e busca) | Bom em português | Ótimo | Ruim | Ótimo | 5 |
| Encantados | Palavra comum em espanhol, difícil de achar | Opaco para estrangeiros | Lindo | Fraco | Bom | 5,5 |
| Mutirão das Lendas | Livre | Bom no Brasil | Ótimo | Ilegível para gringos | Ótimo | 5 |

**Por que Folkhorde:**
- Uma palavra só, curta e buscável. Nas buscas feitas, nenhum jogo da Steam usa esse nome.
- Diz o gênero (horda) e o tema (folclore) nas duas línguas.
- Funciona como marca para expansões: os biomas futuros viram novos subtítulos (*Folkhorde: O Sertão*, por exemplo).
- O subtítulo "A Noite da Cuca" traz o sabor brasileiro e já apresenta a vilã.

**Cuidados:**
- O prefixo "Folk" já aparece em outros jogos da Steam (Folk Hero, Folklands, Folktale, FolkOrigin). O **Folk Hero** é inclusive um roguelite de ação com folclore eslavo. Por isso o logo e a arte-chave precisam ser bem distintos, e o slogan *"Derrote. Recrute."* deve aparecer junto.
- Antes de criar a página na Steam: conferir o nome no SteamDB e registrar a marca no INPI (Brasil) se o jogo for lançado.
- **Na competição**, o jogo pode ser apresentado em português como *"Folkhorde: A Noite da Cuca"*, e a tela de título deve ter a Cuca rindo e o slogan.
