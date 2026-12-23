# Folkhorde: A Noite da Cuca

Folkhorde é um roguelite de sobrevivência em 3D low-poly, inspirado no folclore brasileiro. Você controla um Guardião numa clareira durante a noite. A sua **Aura de Luz** converte os inimigos derrotados em aliados, e a horda cresce até virar uma legião capaz de enfrentar a Cuca antes do amanhecer.

## Versão da Godot (fixa)

- **Godot 4.8 estável, versão padrão (não .NET)**. A versão exata é `4.8.stable.official.6b1d9928d`.
- Renderizador: **Compatibility** (`gl_compatibility`) em todas as plataformas.
- Caminho usado pelos scripts: `tools/godot_path.txt` (primeira linha). Também dá para usar a variável de ambiente `GODOT_PATH`.
  - Nuvem (Linux, sem tela): `/opt/godot/Godot_v4.8-stable_linux.x86_64`. Se a sessão for nova e a Godot não estiver lá, rode `tools/install_godot_linux.sh`.
  - Windows (computador do Diogo): **pendente**. Use o executável `Godot_v4.8-stable_win64_console.exe` (o "console", para os scripts verem as mensagens da Godot) e coloque o caminho dele em `tools/godot_path.txt`.
- Os scripts se recusam a rodar com qualquer outra versão.

## Como abrir o projeto (Windows)

1. Baixe a Godot 4.8 estável (versão padrão, "Standard", não a .NET) no site oficial godotengine.org e descompacte numa pasta, por exemplo `C:\Godot\`.
2. Abra `Godot_v4.8-stable_win64.exe`.
3. Na lista de projetos, clique em **Importar**, escolha o arquivo `project.godot` desta pasta e clique em **Abrir e editar**.
4. Na primeira abertura, a Godot importa os arquivos (alguns segundos). O painel **Saída**, embaixo, não deve mostrar nenhuma mensagem vermelha.
5. Para jogar, clique no botão ▶ (**Executar projeto**), no canto superior direito, ou aperte F5.

## Comandos (rodar na pasta do projeto; no Windows, pelo Git Bash)

| Comando | O que faz |
|---|---|
| `tools/validate.sh` | Importa o projeto, carrega todos os scripts e recursos e roda o menu inicial e a partida por 300 frames cada, sem janela. Falha com qualquer erro ou aviso. |
| `tools/test.sh` | Roda os testes automáticos (`tests/test_runner.tscn`), sem janela. |
| `tools/benchmark.sh` | Teste de desempenho: abre uma janela com 120 aliados e 250 inimigos lutando por 30 s, mostra FPS médio/mínimo e o tempo da multidão, grava uma linha em `benchmark/history.csv`. Falha se ficar abaixo da meta (60 FPS médio, 50 mínimo, multidão até 6 ms). |
| `tools/benchmark.sh --sim-only` | Igual, mas só confere o tempo da multidão (para máquinas sem placa de vídeo, como a nuvem). `--headless` roda sem janela nenhuma. |
| `tools/benchmark.sh --purify` | Igual, mas a cada 2 s uma elite cai e dispara a Onda de Purificação completa (câmera lenta, flash, partículas, som). Mostra o FPS no segundo depois de cada onda (linha `PERF purification`). Junta com `--sim-only` ou `--headless`. |
| `tools/benchmark.sh --final` | A batalha final: a Cuca, 150 corpos do exército espelho dentro dos 250 inimigos e uma Oferenda a cada 2 s. Junta com `--sim-only` ou `--headless`. |
| `tools/benchmark.sh --replay` | Grava o melhor momento na primeira metade e passa o replay na segunda, como na tela de resultado (linha `PERF replay`: memória, tempo e triângulos). |
| `tools/benchmark.sh --no-outline` | Igual, mas com as unidades sem contorno: serve para medir quanto o contorno custa no seu computador. |
| `tools/benchmark.sh --quality=low` | Igual, na qualidade Baixa (a do celular). |
| `tools/build_models.sh` | Constrói de novo todos os modelos 3D em `assets/models/` a partir de formas simples (sai sempre igual). |
| `python3 tools/generate_ground.py` e `python3 tools/generate_icons.py` | Pintam de novo as texturas do chão e os ícones (precisam do numpy e do Pillow; saem sempre iguais). |
| `tools/screenshots.sh PASTA` | Tira fotos do jogo de verdade nas ondas 1, 8 e 15 (para conferir a legibilidade). |
| `python3 tools/paths.py` | Prova de que as escolhas importam: o robô que desvia joga com as escolhas de cada caminho e ao acaso, e a tabela mostra quem vence. `--paths=`, `--seeds=1001-1010`, `--night=5`. |
| `tools/robots.sh` | Os dois robôs da meta de dificuldade (um parado, outro que desvia), 10 sementes cada, sem invencibilidade, com a tabela no fim. Leva uns 5 minutos. `--mode=still` ou `--mode=dodge` roda só um. |
| `tools/seeds.sh` | Robô sem invencibilidade em 10 sementes (várias ao mesmo tempo); mostra quantas passam da onda 5. `--waves=15` joga a partida inteira. |
| `tools/export.sh windows` | Exporta `builds/windows/Folkhorde.exe` (precisa dos modelos de exportação da Godot 4.8). |
| `tools/export.sh web` | Exporta `builds/web/index.html` (sem threads, para o itch.io). |
| `tools/export.sh windows debug` | Igual, mas build de debug (com as teclas F1 a F9). |
| `tools/package_web.sh` | Exporta a versão Web (release) e gera `releases/folkhorde-web-etapaNN.zip`, pronto para o itch.io (o zip não vai para o Git). `tools/package_web.sh debug` gera `folkhorde-web-etapaNN-debug.zip`, com as teclas de debug (F9 = benchmark Web). |
| `godot --path . res://scenes/main/main.tscn -- --autoplay` | Robô de teste (só build de debug): joga sozinho, escolhe cartas, compra na loja e troca de formação. Opções: `--autoplay-waves=9` (para depois da onda 9), `--autoplay-seconds=S`, `--autoplay-invincible`, `--autoplay-still` (fica parado), `--autoplay-dodge` (desvia das marcas), `--guardian=jaci` (joga com a Jaci), `--autoplay-unlocks` (tudo do Caderno liberado), `--autoplay-menu-delay=S` (espera nas telas, para vídeo), `--autoplay-report=S` (relatório a cada S segundos), `--autoplay-skip-to=N` (pula até a onda N), `--autoplay-force=N` (depois do pulo, completa a horda até N de Força), `--autoplay-perf` (tempos por sistema no fim), `--seed=N`. Some `--headless --fixed-fps 60` antes de `--path` para rodar rápido sem janela. |
| `python3 tools/generate_sfx.py` | Gera de novo os sons provisórios em `assets/audio/sfx/` (precisa do numpy; sai sempre igual). |
| `tools/install_godot_linux.sh` | Só na nuvem/Linux: baixa a Godot 4.8 e confere o SHA-512. |
| `tools/install_export_templates_linux.sh` | Só na nuvem/Linux: baixa os modelos de exportação da Godot 4.8 e confere o SHA-512. |

## Controles

| Ação | Teclado | Controle |
|---|---|---|
| Mover | WASD / setas | Analógico esquerdo |
| Habilidade do Guardião | Espaço | A |
| Oferenda | Shift | X |
| Formação anterior / próxima | Q / E | LB / RB |
| Escolha ao subir de nível | 1 / 2 / 3 ou mouse | Direcional (esquerda / cima / direita) + A |
| Pausa | Esc | Start |
| Modo foto (só na versão Steam) | F | Select |

Movimento, formações (Q / E, a partir da onda 4) e as escolhas de carta (1 / 2 / 3) já funcionam; as armas atacam sozinhas. **Espaço / A** usa a habilidade do guardião e **Shift / X** faz a Oferenda (a partir da onda 6). **Esc / Start** abre o menu de pausa. O modo foto fica para a versão Steam. Na loja e nas cartas, o controle usa o direcional para mudar o foco e A para confirmar.

**Celular e tablet:** quando o jogo detecta tela de toque, aparecem um joystick no lado esquerdo (encoste o dedo em qualquer lugar da metade esquerda e arraste) e botões no canto direito: habilidade, Oferenda, Formação e Pausa. A interface fica um pouco maior. Sem tela de toque eles não aparecem e não mudam nada no teclado nem no controle. O contador de FPS liga em **Opções**.

## Como jogar

- O jogo abre no **menu inicial**: Jogar, Desafio Diário, Código de Desafio, Caderno de Lendas, Opções e Sair.
- **Opções**: volumes, tela cheia, idioma (português ou inglês), qualidade, números de dano, tremor reduzido e contador de FPS. Ficam salvas.
- **A Cuca fala com você** em balões, durante a partida inteira. Na onda 15, quebre os caldeirões para purificar o exército espelho e ver o sol nascer.
- **No fim da partida** passa o replay do melhor momento. O **Card da Partida** salva uma imagem em 16:9 ou 9:16 (no computador, em `user://cards/`, com o botão **Abrir pasta**; na Web, o navegador baixa).
- **Código de Desafio** (como `SACI-4821`): está no Card e na tela de resultado. Digite no menu para jogar a mesma partida, com as mesmas ondas, cartas e ofertas.
- **Desafio Diário**: a mesma partida para todo mundo no dia. É liberado ao vencer uma vez.
- **Marcas vermelhas no chão são golpes que a horda não segura.** Saia de cima antes de encherem. Começam na onda 3.
- A partir da onda 4, os **caçadores** (vermelhos) passam pela horda e perseguem só você. A partir da onda 6, cada onda tem uma surpresa: matilha, emboscada, chuva de feitiços, estouro da boiada.
- **Altares da Mata** (da onda 2 em diante): 1 ou 2 por onda, com feixe de luz e seta na borda da tela. Fique dentro do círculo para ativar.
- **Evoluções**: arma no nível 4 com a relíquia certa vira uma carta dourada na próxima subida de nível.
- **Caderno de Lendas**: 12 desafios que liberam relíquias, armas, o Desafio Diário e dois visuais. Tudo fica salvo, junto com os recordes.
- **Antes da partida** você escolhe o guardião (**Iberê**, o comandante da multidão, ou **Jaci**, a caçadora de 6 armas), a **arma inicial** entre 3 e a **Noite**.
- **5 Noites**: vencer uma abre a próxima, e cada uma traz uma regra nova, somada às anteriores. A última é a **Noite Eterna**.
- **Seis caminhos** para vencer: multidão, veteranos, armas, fogo, controle e Oferenda. As bolinhas coloridas nas ofertas dizem de qual caminho elas são, e a loja tende um pouco para o caminho que você já segue.
- **Qualidade Alta ou Baixa** no menu inicial e na pausa (a Baixa é o padrão no celular).

### O que já existia


- A partida tem **15 ondas** (a onda 1 dura 20 s, cada uma dura 5 s a mais, até 60 s). Entre uma onda e outra os inimigos que sobraram vão embora, a Luz do chão vem toda para você e abre a **Loja**.
- Inimigo derrotado **dentro do círculo** (Aura de Luz) vira aliado; **fora dele**, deixa **Luz no chão**. Passe perto (2 m) e ela vem até você.
- Inimigo é **roxo com olhos brilhando** e contorno lilás; com **contorno dourado** ele está dentro da aura (vai virar aliado se morrer ali). Aliado é **dourado inteiro**, com borda clara. Veterano (fusão) é maior e usa uma **coroa de folhas** (nível 2) e também uma **flor branca** (nível 3).
- Com a horda cheia (80 aliados), cada nova conversão junta **3 aliados iguais do mesmo nível em 1 veterano** do nível seguinte (até o nível 3). Se não der, ganha +1 de Luz.
- Ao matar inimigos você ganha **XP** (barra azul embaixo da Força da Legião). A cada nível o jogo pausa e mostra **3 cartas** (**Dons**, que ocupam 4 espaços e podem mudar regras, e **atributos**, que sempre sobem): escolha com 1 / 2 / 3, o mouse ou o controle. Uma troca grátis por nível; **"Pular"** dá +10 de Luz.
- **Armas** (compradas na loja, níveis 1 a 4): **Zarabatana** (dardos), **Borduna** (golpe giratório), **Fogo de Tocha** (rastro de fogo), **Maracá** (atordoa e acelera a horda), **Boleadeira** (prende inimigos), **Tambor de Guerra** (+dano da horda) e o **Arco da Lua** da Jaci. Duas iguais do mesmo nível se **combinam** em uma do nível seguinte. São 16 Dons e 13 atributos.
- Na **Loja**: 5 ofertas (armas, relíquias, **Totens** e, da 3ª loja em diante, **Treinar**). Toque numa oferta para ler; o painel ao lado mostra seus atributos **antes → depois**. Aí use **Comprar** ou **Travar** (a oferta fica para a próxima loja). **Trocar ofertas** fica mais caro a cada uso. Toque numa arma ou relíquia sua para **Vender** (metade do preço) ou **Combinar**. São 40 relíquias: as comuns acumulam, e mais da metade ajuda de um lado e atrapalha do outro. Os preços sobem 20% por onda.
- A partir da **onda 4**: **formações** (Q / E ou LB / RB; no celular, o botão "Formação"): Escudo (anel, padrão), Investida (cunha à frente, mais dano) e Caçada (espalhada, caça até 12 m). Também chegam as **Onças** (dão bote). Na onda 6 chegam os **Sacis** (puxam inimigos com um redemoinho). Os **Morcegos** inimigos atiram no Guardião; aliados no caminho bloqueiam. Na onda 8 chegam os **Curupiras** (pegadas que confundem) e na 11 as **Mulas sem Cabeça** (galope com fogo).
- **Tribos**: com 3, 9 e 27 de Força de uma tribo, ela ganha bônus. O aviso no canto aparece quando falta pouco.
- **Grito da Mata** (Espaço): horda +50% mais rápida e forte por 5 s, a cada 15 s. **Oferenda** (Shift, da onda 6 em diante): gasta 10 de Força da tribo mais numerosa num efeito enorme, a cada 25 s.
- **Elites** (ondas 3, 7, 9, 12 e 14): unidades roxas **3× maiores**, com barra de vida, que chegam com uma escolta. Quando uma elite cai, ela vira aliada e solta a **Onda de Purificação**: os 25 inimigos mais perto (até 10 m) viram aliados de uma vez ("+25!"), com câmera lenta, flash e sino. Se a onda pegar outra elite, ela também explode (cadeia).
- **Onda 5: o Lobisomem.** Ele entra com apresentação de cinema, uiva chamando 10 morcegos, salta numa área marcada em vermelho no chão (saia dela!) e fica mais bravo com pouca vida. Derrote-o em até 90 s e ele **se junta à Legião**, uivando a cada 15 s para dar +30% de dano à horda. Se o tempo acabar, ele foge.
- **Onda 10: o Boitatá**, a serpente de fogo: cerca você, cospe fogo em linha e mergulha. Derrotado, entra na Legião.
- **Onda 15: a Cuca.** Os **caldeirões** roubam seus aliados; na metade da vida ela chama um **exército espelho**. Destruir os caldeirões purifica o exército. Vencer traz o amanhecer.
- **Números de dano** aparecem nos golpes das armas e no chefe; o menu de pausa liga e desliga.
- Aliados perto do Guardião (até 3 m) levam os golpes corpo a corpo no lugar dele, no máximo 2 por segundo; o resto acerta o Guardião. A **Fúria** funciona como na Etapa 3.
- No fim aparece a tela de **vitória** ou de **derrota**, com os números da partida e **"Jogar de novo"**. A Saída da Godot mostra uma linha `[run]` com os mesmos números.
- A luz acompanha a partida: **noite roxa** na onda 1, **amanhecer laranja** na onda 15.
- Roteiro do playtest: `PLAYTEST.md`.

## Teclas de debug (só em builds de debug: no editor ou com `export.sh ... debug`)

| Tecla | Função |
|---|---|
| F1 | Mostra/esconde o painel: FPS, tempo de frame, tempo da simulação da multidão, aliados/inimigos |
| F2 | Termina a onda atual (abre a loja e depois vem a próxima onda) |
| F3 | +100 Luz |
| F4 | Cria 100 aliados + 100 inimigos (sem passar dos limites de 120 aliados e 250 inimigos) |
| F5 | Guardião não morre: leva golpes, mas a vida não cai abaixo de 1 (liga/desliga) |
| F6 | Zera o progresso salvo (tudo bloqueado de novo) |
| F7 | Libera tudo no Caderno (vale a partir da próxima partida) |
| F8 | Chama uma Elite Dourada |
| F9 | Abre a cena de benchmark (30 s; mostra o resultado na tela). Depois, **Espaço** (A no controle, toque no celular) passa pelos 6 piores momentos do jogo; Esc volta ao jogo |

## Organização

- `CLAUDE.md`: regras fixas do projeto (para o Claude Code).
- `PROGRESSO.md`: andamento de cada etapa e checklist de testes.
- `PLAYTEST.md`: roteiro e perguntas do playtest.
- `CREDITS.md`: créditos e licenças (modelos, sons, motor).
- `docs/`: documento de design e prompts das etapas (`docs/prompts/`).
- `scenes/`, `scripts/`, `data/`, `assets/`, `translations/`, `tests/`: o jogo.
- `tools/`: scripts de validação, testes, benchmark e exportação.
