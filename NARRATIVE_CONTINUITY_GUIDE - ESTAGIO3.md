# GUIA DE CONTINUIDADE NARRATIVA — SAKAS
# ESTÁGIO 03 — METRÔ VILA PRUDENTE: A MARCA QUE FICOU

`STATUS: PLANNED`

> Documento de roteiro e direção de produção para o Estágio 3 do Beat 'em Up Sakas. Complementa `GAME_RULES.md` e o guia do Estágio 2. Não altera o cânone anterior nem declara mapas, diálogos, assets ou sistemas como implementados. Em caso de conflito técnico, `GAME_RULES.md` é soberano. Em caso de conflito narrativo, prevalecem os fatos confirmados pelo usuário.

---

## 0. Controle do documento e premissas de produção

- **Projeto:** Beat 'em Up — Sakas.
- **Estágio:** 03.
- **Local principal:** Estação Vila Prudente — Linha 2-Verde do Metrô de São Paulo.
- **Mapas planejados:** 9, 10, 11 e 12.
- **Título de trabalho:** `METRÔ VILA PRUDENTE — A MARCA QUE FICOU`.
- **Estado:** planejamento narrativo e artístico; ainda não implementado.
- **Repositório-base consultado:** `GPS240988/beatemup_sakas`.
- **Branch consultada:** `main`.
- **Commit-base consultado:** `44fc71f7afb8d7a52b2f8fa175cc9cfd3f19e758`.
- **Data do commit-base:** 2026-11-27 01:01:05 UTC.

Este documento define a continuidade entre os mapas, a finalidade narrativa de cada seção, os diálogos de trabalho, a direção visual e os prompts-base para gerar os cenários. Os diálogos aqui escritos são **propostas de roteiro para produção**, não transcrições de fatos históricos. Não acrescentar falas sobre acontecimentos reais que o usuário não tenha relatado.

### 0.1. Hierarquia das informações

| Rótulo | Uso neste documento |
|---|---|
| **CANÔNICO** | Fato já confirmado pelo usuário ou registrado na história oficial do projeto. Não alterar por conveniência de gameplay. |
| **DIREÇÃO DEFINIDA PARA O PLANEJAMENTO** | Decisão de organização deste roteiro para manter os mapas conectados. Pode ser refinada antes da implementação, sem contrariar o cânone. |
| **PROPOSTA DE DIÁLOGO / EVENTO** | Texto e encenação sugeridos para a versão jogável. Não devem ser confundidos com falas reais do passado. |
| **NÃO DEFINIDO** | Informação que não existe nas fontes consultadas. Não preencher por inferência. |

---

## 1. Fontes narrativas que precisam ser preservadas

### 1.1. Prólogo — A Última Ficha

**CANÔNICO — fontes:** `resources/story/story_intro_map1.tres` e `GAME_RULES.md`.

A abertura apresenta Guilherme, Gabriel, André e Juliana como quatro amigos que continuam se encontrando anos depois da adolescência. Alessandro e Fernando estão desaparecidos. O grupo retorna a uma antiga locadora, conhece uma sala secreta e encontra uma máquina arcade que não deveria estar ligada. A máquina apresenta `FICHA INSERIDA`, `4 JOGADORES DETECTADOS` e `CONTINUE?`, e passa a mostrar lugares conhecidos em versões que não correspondem inteiramente ao presente.

A regra central da campanha permanece: **a história acontece no presente; acontecimentos do passado se sobrepõem a lugares atuais. Não é uma viagem temporal convencional.**

### 1.2. Map 4 — Alessandro relata o que viu na Estação Vila Prudente

**CANÔNICO — fontes:** seção 37 de `GAME_RULES.md` e `scripts/events/map4_defeat_dialogue.gd`.

Após a derrota de Alessandro no Map 4, ele recupera a consciência e conta que:

1. Tinha ido encontrar Fernando na Estação Vila Prudente.
2. Os dois resolveriam uma questão antes do Reencontro.
3. Alessandro desceu até a plataforma.
4. As luzes começaram a piscar.
5. Houve um clarão seco.
6. Alessandro viu Fernando caído, aparentemente morto, diante dele.
7. Depois disso, Alessandro perdeu a consciência.

**Complemento confirmado pelo usuário para este roteiro:** a polícia local investigou a ocorrência, mas não encontrou o corpo de Fernando.

A distinção é obrigatória:

- Alessandro viu uma imagem de Fernando aparentemente morto.
- A polícia não localizou um corpo.
- A morte de Fernando não está comprovada.
- O destino de Fernando continua desconhecido.
- O que Fernando e Alessandro precisavam resolver antes do Reencontro ainda não foi explicado.

As falas de personagens que dizem que Fernando morreu — inclusive a fala de Gabriel no encerramento do Map 4 — são falas de personagens. Não podem ser tratadas como confirmação do narrador nem substituir o fato de que nenhum corpo foi encontrado.

### 1.3. Estágio 2 — HAPPEN: A Conta Ficou Aberta

**CANÔNICO — fontes:** seção 42 de `GAME_RULES.md`, `resources/story/story_intro_stage2.tres`, `resources/story/story_phase2_1_entry.tres`, `NARRATIVE_CONTINUITY_GUIDE - ESTAGIO2.md` e scripts dos mapas 5 a 8.

O Estágio 2 é iniciado quando Sérgio avisa Gabriel que a máquina arcade voltou a exibir um lugar desconhecido. A imagem conduz o grupo até a antiga HAPPEN. O estágio reconstrói uma única noite dos anos 1990, desde o caminho até a pizzaria, passando pela padaria e pelo ataque com pedras, até os acontecimentos dentro da HAPPEN.

A participação de Fernando naquela noite e a lembrança da comanda fazem parte da continuidade. O encerramento retorna ao salão da HAPPEN, retoma a comanda e conclui o Estágio 2. A sequência final retorna ao `map_menu.tscn`.

**Ligação para o Estágio 3:** a investigação da HAPPEN foi uma nova pista apresentada pela máquina. Depois de concluir esse desvio investigativo, o grupo volta à questão que já havia surgido no Map 4: o que aconteceu com Fernando na Estação Vila Prudente?

Não é necessário inventar uma segunda ligação de Sérgio ou uma nova mensagem da máquina para justificar a visita. O próprio relato de Alessandro já estabeleceu a estação como uma pista pendente.

---

## 2. Premissa do Estágio 3

### 2.1. Objetivo narrativo

O grupo retorna à Estação Vila Prudente para examinar o local exato em que Alessandro viu Fernando caído. A investigação não procura provar uma morte já confirmada — porque ela não foi confirmada. Procura compreender a imagem que Alessandro presenciou, a ausência do corpo e o clarão associado à ruptura temporal.

O estágio deve produzir três resultados:

1. Confirmar visualmente que a marca corresponde à posição em que Alessandro viu Fernando.
2. Demonstrar que a manifestação pode reaparecer em outro suporte ou espaço do mesmo local, sem transformar a ocorrência em um assassinato comprovado.
3. Entregar uma pista curta e objetiva para a investigação futura: a palavra **REENCONTRO**, já mencionada por Alessandro no Map 4.

### 2.2. Pergunta que move o estágio

**Por que Alessandro viu Fernando morto na plataforma se a polícia não encontrou corpo algum?**

O Estágio 3 não responde definitivamente a essa pergunta. Ele demonstra que a lembrança de Alessandro corresponde a uma manifestação temporal observável, mas não esclarece a causa, o destino de Fernando ou a natureza do Reencontro.

### 2.3. Tom e ritmo

Os três tons definidos para o estágio devem coexistir com progressão, e não competir o tempo inteiro:

| Trecho | Tom dominante | Função |
|---|---|---|
| Map 9 — acesso | Investigação criminal / suspense urbano | Reunir o grupo e estabelecer o retorno ao local. |
| Map 10 — mezanino | Suspense urbano | Reconstituir o caminho de Alessandro dentro da estação. |
| Map 11 — plataforma | Suspense sobrenatural / interferência temporal | Fazer a marca de Fernando aparecer no ponto exato. |
| Map 12 — vagões | Ação urbana com mistério crescente | Confronto final em grupo e revelação da palavra `REENCONTRO`. |

A narrativa deve ser econômica. Diálogos curtos, eventos visuais legíveis e gameplay contínua. Não transformar o estágio em quatro longas cutscenes.

---

## 3. Geografia real e escolha da linha

### 3.1. Linha escolhida: Linha 2-Verde

**DIREÇÃO DEFINIDA PARA O PLANEJAMENTO:** usar a Estação Vila Prudente da **Linha 2-Verde**, com trem convencional da Linha 2-Verde no Map 12.

A estação também integra a Linha 15-Prata, que é um sistema de monotrilho elevado. Não misturar a arquitetura, as plataformas ou o material rodante da Linha 15-Prata com os vagões convencionais da Linha 2-Verde.

A referência visual enviada pelo usuário deve orientar a composição do acesso — placa verde, cobertura metálica e de vidro, pilares, guarda-corpos e piso — mas as fotografias e informações oficiais da Linha 2-Verde devem orientar a geometria real do local.

### 3.2. Características reais que orientam a arte

A página oficial do Metrô descreve a estação da Linha 2-Verde como composta por dois poços circulares, Norte e Sul, cada um com 40 metros de diâmetro, e quatro níveis principais:

1. Acesso / térreo.
2. Mezanino de bilheterias e bloqueios.
3. Nível intermediário, com salas operacionais, sanitários públicos e circulação para as plataformas.
4. Nível das plataformas.

A cobertura dos poços utiliza estrutura de aço em grelha e vidro, permitindo a entrada de luz natural até a plataforma, situada a aproximadamente 14 metros de profundidade. A estação da Linha 2-Verde foi inaugurada em 21/08/2010.

**Consequência de continuidade:** não representar a estação como uma construção dos anos 1990. O local e a arquitetura da Linha 2-Verde são contemporâneos. A história da ocorrência de Fernando não recebeu uma data explícita nas fontes; não assumir que ela aconteceu nos anos 1990.

### 3.3. Portas de plataforma

A Estação Vila Prudente da Linha 2-Verde possui portas de plataforma em operação. Elas precisam aparecer no cenário do Map 11. A área caminhável do jogador fica no lado seguro da plataforma, atrás das portas. Não colocar personagens jogáveis, inimigos ou a marca de Fernando sobre os trilhos.

### 3.4. Trem do Map 12

Usar como referência o trem convencional da Linha 2-Verde, Frota G, e não o monotrilho da Linha 15-Prata. A referência oficial do Metrô descreve a Frota G, adquirida em 2009, com ar-condicionado, câmeras no salão de passageiros, portas mais largas e mapa dinâmico de linha em LED sobre a região das portas.

Para a arte interna, usar as fotografias de referência do salão de passageiros: bancos plásticos em tons de azul e verde, piso escuro, painéis claros, barras e apoios metálicos. Não inventar um trem futurista nem usar a cabine de monotrilho.

---

## 4. Estrutura e ligação dos mapas 9 a 12

### Visão geral

```text
FIM DO ESTÁGIO 2 — HAPPEN
        ↓
MAP MENU — seleção do Estágio 3 (integração futura)
        ↓
MAP 9 — A ENTRADA
Acesso / átrio da Estação Vila Prudente
        ↓
MAP 10 — AS CATRACAS
Mezanino, bloqueios e circulação para os níveis inferiores
        ↓
MAP 11 — A PLATAFORMA
Ponto exato em que Alessandro viu Fernando; a marca temporal aparece
        ↓
MAP 12 — O VAGÃO
Trem da Linha 2-Verde; confronto final contra um grupo de inimigos
        ↓
CLÍMAX — a comunicação interna do trem pronuncia "REENCONTRO"
        ↓
FIM DO ESTÁGIO 3 — destino e abertura do Estágio 4 ainda não definidos
```

A progressão segue a circulação real de passageiros: acesso, mezanino/bloqueios, circulação para a plataforma e embarque no trem. Não criar atalhos que façam os personagens atravessarem áreas operacionais restritas, trilhos ou barreiras de segurança.

### 4.1. MAP 9 — A ENTRADA

- **Nome de HUD:** `FASE 3-1 · ESTAÇÃO VILA PRUDENTE — A ENTRADA`.
- **Local:** acesso / átrio da estação da Linha 2-Verde.
- **Função narrativa:** apresentar o retorno ao primeiro local que ficou sem resposta depois do relato de Alessandro.
- **Função de gameplay:** primeiro trecho de exploração e combate do estágio, com espaço amplo para leitura de profundidade 2.5D.
- **Saída:** corredor/escada/escada rolante de circulação pública que conduz ao mezanino do Map 10.

#### Evento de abertura

O grupo chega à estação. Alessandro reconhece o local, mas ainda não está na plataforma. Guilherme deixa claro que a HAPPEN foi uma pista da máquina e que agora o grupo retoma a investigação sobre Fernando.

#### Diálogo de abertura — proposta

1. **ALESSANDRO:** "É aqui. Foi por essa estação que desci naquela noite."
2. **GUILHERME:** "Depois da HAPPEN, voltamos ao primeiro ponto que ficou sem resposta."
3. **GABRIEL:** "A polícia procurou e não encontrou o corpo. Vamos conferir o lugar antes de tirar qualquer conclusão."
4. **ALESSANDRO:** "Eu vi o Fernando na plataforma. As luzes começaram a piscar... depois veio o clarão."
5. **JULIANA:** "Então você vai nos mostrar o caminho. Vamos juntos."
6. **ANDRÉ:** "Tomara que hoje a gente só precise andar e olhar."

As falas são uma apresentação no presente. Não adicionar detalhes sobre o que Fernando vestia, como caiu, quem estava na estação ou o que a polícia encontrou além da ausência do corpo.

### 4.2. MAP 10 — AS CATRACAS

- **Nome de HUD:** `FASE 3-2 · ESTAÇÃO VILA PRUDENTE — AS CATRACAS`.
- **Local:** mezanino de bilheterias e bloqueios, com ligação visual para a circulação intermediária e o acesso às plataformas.
- **Função narrativa:** Alessandro refaz o caminho público que percorreu naquela noite. O grupo observa a estação sem ainda encontrar a marca.
- **Função de gameplay:** trecho de circulação com combate em áreas planas e suficientemente largas. Não colocar luta sobre escadas rolantes ou em passagens estreitas.
- **Saída:** circulação pública em direção ao nível da plataforma do Map 11.

#### Diálogo de progressão — proposta

1. **ALESSANDRO:** "Foi por esse acesso que desci até a plataforma."
2. **GUILHERME:** "Vamos seguir o caminho que você lembra, sem apressar as coisas."
3. **GABRIEL:** "Fiquem atentos às luzes. Se acontecer de novo, precisamos perceber o que muda."
4. **JULIANA:** "Ninguém se separa."
5. **ANDRÉ:** "Certo. Vamos continuar."

Não incluir depoimento de funcionário, gravação de câmera, registro de catraca ou documento policial como evidência. Nenhuma dessas provas foi estabelecida no cânone.

### 4.3. MAP 11 — A PLATAFORMA

- **Nome de HUD:** `FASE 3-3 · ESTAÇÃO VILA PRUDENTE — A PLATAFORMA`.
- **Local:** plataforma da Linha 2-Verde, com portas de plataforma, piso de circulação, sinalização e elementos arquitetônicos coerentes com a estação real.
- **Função narrativa:** revelar a marca associada à posição em que Alessandro viu Fernando.
- **Função de gameplay:** primeiro momento de manifestação visual inequívoca do Estágio 3; depois da cena, a progressão leva ao embarque no trem.
- **Saída:** embarque seguro em um trem da Linha 2-Verde após parada regular e abertura normal das portas alinhadas às portas de plataforma.

#### A marca de Fernando — regra narrativa e visual

**CANÔNICO:** a marca se refere à cena que Alessandro relatou no Map 4: o instante em que viu Fernando caído e aparentemente morto.

**DIREÇÃO DEFINIDA PARA O PLANEJAMENTO:** representar a marca como um **contorno temporal projetado sobre o piso**, inspirado na linguagem visual de contornos de cena de crime vista em filmes, mas sem transformar o local em uma cena policial com cadáver confirmado.

Regras obrigatórias:

- O contorno aparece exatamente na área da plataforma em que Alessandro reconhece ter visto Fernando.
- O contorno não foi desenhado pela polícia e não é uma marca de giz deixada por um corpo encontrado.
- Não existe corpo físico.
- Não usar sangue, poças, ferimentos, restos humanos, fita policial ou cones de isolamento como prova de um cadáver.
- O contorno só se manifesta durante a oscilação das luzes / clarão temporal; depois perde intensidade e desaparece.
- O desenho deve parecer uma imagem residual do instante visto por Alessandro, não um objeto que os personagens possam recolher ou tocar.
- O efeito deve ser legível sem gore: linha clara e fina, projetada em perspectiva sobre as lajotas, com duplicação temporal mínima em ciano/magenta e pequenas falhas de contorno.
- O efeito fica no lado seguro da plataforma, atrás das portas de plataforma, nunca nos trilhos.

#### Encenação da manifestação

1. Alessandro para e reconhece o ponto.
2. As luzes da plataforma oscilam em uma sequência curta.
3. Ocorre um clarão branco e seco, sem explosão física.
4. O contorno humano aparece por um breve intervalo no piso.
5. O contorno apresenta um pequeno deslocamento de imagem, como duas posições temporais sobrepostas.
6. A iluminação estabiliza e o contorno desaparece.
7. O grupo compreende que viu uma manifestação relacionada à lembrança de Alessandro, mas ainda não sabe o que a provocou.

#### Diálogo da marca — proposta

1. **ALESSANDRO:** "Foi aqui. Exatamente aqui."
2. *(A iluminação oscila; o contorno temporal aparece. Não há fala durante o primeiro instante.)*
3. **JULIANA:** "A marca apareceu com o clarão..."
4. **GUILHERME:** "É a posição que você lembra?"
5. **ALESSANDRO:** "É. Eu não esqueci."
6. **GABRIEL:** "Não há corpo. Só a imagem do instante que você viu."
7. **ANDRÉ:** "Como é que uma lembrança dessas aparece no chão?"
8. **GUILHERME:** "Ainda não sabemos. Vamos entender primeiro o que ela está mostrando."

#### Ligação com o Map 12

Depois da manifestação, um trem da Linha 2-Verde chega normalmente. Durante a aproximação, um clarão curto faz a mesma imagem residual aparecer por um instante no vidro de um dos carros. As portas do trem e as portas de plataforma se alinham; o trem para e as portas abrem normalmente. O grupo embarca para observar o carro em que a imagem surgiu.

Não colocar os protagonistas na via, não permitir embarque durante o movimento do trem e não fazer a composição colidir, frear bruscamente ou executar uma manobra impossível.

### 4.4. MAP 12 — O VAGÃO

- **Nome de HUD:** `FASE 3-4 · METRÔ — O VAGÃO`.
- **Local:** interior de um carro da Linha 2-Verde Frota G, com a passagem de conexão para parte do carro adjacente visível quando a composição permitir.
- **Função narrativa:** levar a investigação para dentro do trem associado à segunda manifestação visual e encerrar o estágio com uma pista sobre o Reencontro.
- **Função de gameplay:** confronto final contra um grupo de inimigos, sem chefe individual.
- **Saída narrativa:** encerramento do Estágio 3; não nomear ainda a estação seguinte nem o destino do Estágio 4.

#### Organização de espaço para gameplay

- O combate acontece no corredor central do carro, com largura visual suficiente para duas faixas de profundidade 2.5D.
- Bancos, barras e portas definem as laterais, mas não podem estreitar a faixa caminhável a ponto de impedir esquivas, aproximação ou leitura de colisões.
- Colisores de bancos e bases de barras devem representar apenas a pegada física no chão, conforme `GAME_RULES.md`; não transformar toda a altura de um sprite em parede.
- A passagem entre carros pode ser mostrada como profundidade visual ou como pequena transição jogável, desde que a largura e a física sejam validadas.
- O trem pode transmitir deslocamento com parallax externo pelas janelas, luzes de túnel e vibração visual/sonora discreta. A gameplay não precisa simular forças físicas do trem.
- Não lançar personagens, props ou inimigos com a aceleração do trem. A raiz física dos atores continua sob o sistema normal de movimento 2.5D.
- Não representar luta sobre trilhos, teto do trem, plataforma entre carros ou portas abertas em movimento.
- Manter o carro visualmente pouco ocupado por civis durante a luta. Passageiros comuns não são alvos e não devem ser tratados como inimigos.

#### Inimigos e confronto final

**DIREÇÃO DEFINIDA PARA O PLANEJAMENTO:** reutilizar o arquétipo de inimigo `Jogador de Magic`, já presente nos recursos do projeto e mencionado no diálogo do Map 4 como parte dos `Green Deck TANK da SKY`. A cena `scenes/actors/enemies/basic_enemy.tscn` já referencia `scenes/actors/enemies/jogador_de_magic_frames.tres`.

- Reaproveitar `basic_enemy.tscn`, seus `SpriteFrames` e a arquitetura `EnemyAI`; não criar uma nova facção, um novo sprite-base ou um chefe para justificar o confronto.
- O encontro é uma nova confusão urbana com um grupo de adversários já reconhecível. Ele não prova que esses inimigos conhecem Fernando, participaram da ocorrência ou têm relação com a ruptura temporal.
- Usar uma composição de grupo com funções complementares (agressão direta, flanqueamento e um adversário mais resistente), aproveitando arquétipos de combate já suportados pelo projeto.
- A luta final é contra o grupo inteiro. Não adicionar um chefe individual depois da última onda.
- A quantidade, o escalonamento das ondas e a dificuldade devem ser calibrados quando a cena for implementada e testada; não fixar HP ou dano neste documento.

#### Diálogo de entrada do confronto — proposta

1. **JOGADOR DE MAGIC:** "Olha só. A turma do beco."
2. **ANDRÉ:** "Vocês de novo?"
3. **JOGADOR DE MAGIC:** "O vagão é grande, mas vocês conseguiram aparecer."
4. **GABRIEL:** "A gente só quer passar."
5. **JOGADOR DE MAGIC:** "Então vai ter que abrir caminho."

As falas explicam a provocação e iniciam o confronto. Não inventar hierarquia, líder nomeado, organização criminosa, ligação com a polícia ou relação dos inimigos com Fernando.

#### Pista final — o Reencontro

Depois de derrotar o grupo, o trem permanece em movimento regular. O sistema de áudio interno começa uma mensagem pré-gravada comum, mas sofre uma interferência curta. No meio do ruído, uma voz pronuncia claramente uma única palavra: **"Reencontro"**. A mensagem volta ao ruído ambiente e não oferece uma explicação.

A palavra não deve ser exibida como uma mensagem normal de destino ou uma estação real da Linha 2-Verde. É uma interferência temporal no áudio do trem.

#### Diálogo final — proposta

1. **ALESSANDRO:** "Reencontro..."
2. **GUILHERME:** "Foi essa a palavra que você usou quando contou o que aconteceu com Fernando."
3. **ALESSANDRO:** "Era o que eu e Fernando precisávamos resolver antes do Reencontro."
4. **GABRIEL:** "Então esse nome não apareceu por acaso."
5. **JULIANA:** "Ainda não sabemos o que significa. Mas agora temos uma pista."
6. **ANDRÉ:** "Pelo menos temos uma pergunta nova para responder."
7. **GUILHERME:** "Vamos descobrir o que era esse Reencontro."

A cena termina sem revelar o que era o compromisso, onde aconteceria, quem participaria ou o que aconteceu com Fernando depois do clarão. O corte encerra o Estágio 3 e deixa a definição do destino do Estágio 4 para o roteiro seguinte.

---

## 5. Regras de continuidade invioláveis do Estágio 3

1. Não declarar Fernando morto como fato confirmado.
2. Não colocar um cadáver no cenário, na plataforma, no trem ou em qualquer flashback.
3. Não afirmar que a polícia encontrou evidências que não foram relatadas. A única informação confirmada é que investigou e não encontrou o corpo.
4. Não transformar o contorno em giz policial permanente. É uma manifestação temporal transitória que reproduz a posição em que Alessandro viu Fernando.
5. Não dar data precisa ao acontecimento da estação. A data não foi estabelecida.
6. Não representar a estação atual como uma estação dos anos 1990. A Linha 2-Verde da Estação Vila Prudente foi inaugurada em 2010.
7. Não misturar a Linha 2-Verde com a Linha 15-Prata. O Map 12 usa trem convencional da Linha 2-Verde.
8. Não apresentar a palavra `REENCONTRO` como explicação. Ela é apenas uma pista já conectada ao relato de Alessandro.
9. Não inventar o que Alessandro e Fernando precisavam resolver antes do Reencontro.
10. Não ligar os Jogadores de Magic à morte ou ao desaparecimento de Fernando sem informação futura confirmada.
11. Alessandro já está integrado ao grupo. O Estágio 3 não deve tratá-lo como alguém que ainda precisa ser resgatado ou convencido a participar.
12. Manter a narrativa no presente, com manifestações temporais localizadas, sem viagem temporal convencional.
13. Não criar diálogos como se fossem falas históricas da noite da ocorrência. As falas deste documento são diálogos atuais de investigação.
14. O combate deve nascer de ameaças humanas já reconhecíveis ou de situações de gameplay coerentes. Não criar monstros, fantasmas hostis ou policiais inimigos apenas para aumentar a quantidade de adversários.
15. A revelação final deve abrir uma pergunta para o Estágio 4, não resolvê-la.

---

## 6. Direção de arte — referência real e tratamento Sakas

### 6.1. Identidade visual

Aplicar integralmente `Direcao_de_Arte.md` e o contrato de arte do `GAME_RULES.md`:

- Pixel Art HD / Neo-16-bit artesanal, com clusters definidos e contornos nítidos.
- Câmera lateral 3/4 de beat 'em up 2.5D, com profundidade no eixo Y.
- Arquitetura contemporânea reconhecível da Linha 2-Verde como base do presente.
- Paleta de concreto cinza, aço frio, vidro azul-esverdeado, sinalização verde e iluminação fluorescente neutra.
- Interferência temporal em branco, ciano e pequenos acentos magenta; efeito concentrado no contorno e nos instantes de clarão.
- Não transformar a estação em cyberpunk, túnel futurista, estação japonesa genérica ou cenário espacial.
- Não aplicar blur, antialiasing acidental, gradiente digital suave ou filtro de pixelização sobre pintura lisa.

### 6.2. Composição dos backgrounds

- Produzir backgrounds de gameplay sem heróis, inimigos, passageiros, HUD ou diálogos embutidos.
- Separar em planos compatíveis com a arquitetura de cenários do projeto (`Background/Far`, `Mid`, `BackProps`, `World` e `Foreground`, conforme aplicável).
- Manter a faixa de chão limpa e contínua. Como ponto de partida, reservar aproximadamente 35–40% inferiores para piso e circulação, ajustando à perspectiva real do cenário.
- Garantir espaço real para combate, sem catracas, pilares, barras ou bancos no meio da faixa principal.
- Textos de placa, nomes, avisos, números e mapas de linha devem ser reconstruídos como elementos separados no Godot quando a leitura exata for necessária. Não confiar em texto gerado por IA.
- A imagem fornecida pelo usuário serve de referência para a entrada/átrio, especialmente a placa verde, a cobertura de vidro e aço, os pilares e os guarda-corpos. As fotos reais e a ficha oficial da Linha 2-Verde determinam a geometria e a profundidade da estação.

### 6.3. Diretriz específica por mapa

| Mapa | Elementos que precisam ser reconhecíveis | Evitar |
|---|---|---|
| 9 — A Entrada | Átrio amplo, cobertura de aço e vidro, pilares, guarda-corpos, escadas rolantes/escadas e placa verde da estação. | Fachada de aeroporto, terminal de monotrilho ou corredor de shopping. |
| 10 — As Catracas | Mezanino, bloqueios/catracas, área de bilheteria e circulação vertical para os níveis inferiores. | Salas técnicas abertas ao público, corredores infinitos ou catracas colocadas na faixa de luta. |
| 11 — A Plataforma | Plataforma subterrânea, portas de plataforma de vidro, piso de circulação, sinalização e claraboia/poço de luz quando coerente com o enquadramento. | Trilhos abertos como área caminhável, trem monotrilho ou marca de sangue/cena policial. |
| 12 — O Vagão | Interior de trem convencional Linha 2-Verde, bancos azul/verde, barras metálicas, portas largas, mapa dinâmico de linha e corredor central. | Interior de monotrilho, trem futurista, corredor estreito impossível para o combate ou passageiros como inimigos. |

---

## 7. Prompts de geração dos cenários

### Instrução geral para os quatro prompts

Usar como referências visuais anexadas:

1. A imagem da Estação Vila Prudente enviada pelo usuário nesta conversa, como guia de composição e de leitura do acesso.
2. As fotografias reais de arquitetura e plataformas listadas na seção 8.
3. A fotografia do interior da Frota G da Linha 2-Verde para o Map 12.
4. O bloco SAKAS STYLE LOCK abaixo.

**Formato de saída:** background panorâmico horizontal 16:9, na resolução de produção definida pelo template vigente de mapas do projeto. Não inserir personagens, inimigos, passageiros, textos, interface, efeitos de combate ou marcas narrativas permanentes. Criar arte de gameplay, não uma ilustração cinematográfica completa.

### 7.1. Prompt — MAP 9: A ENTRADA

> Create a wide 16:9 HD pixel-art gameplay background for a 2.5D Brazilian arcade beat 'em up, faithfully inspired by the real access atrium of Estação Vila Prudente, São Paulo Metro, Line 2-Green. Use the user's attached Vila Prudente station reference image as a composition guide: a recognizable green station-sign panel, a broad steel-and-glass roof, glass railings, structural columns and a tiled public floor. Match the real Line 2-Green station architecture shown in the official Metrô and architectural photographic references: a large open atrium with circular structural volumes, exposed concrete, steel grid roof and natural daylight entering through glass. The setting is the present-day station, not a 1990s reconstruction. Use a coherent side three-quarter beat-'em-up camera and a long, readable gameplay floor in the lower 35–40% of the frame. Keep the main walking lane open and calm. Place escalators, columns, glass barriers and signs in the background or edge zones without blocking the combat lane. The station name sign should be a clean green blank panel with no generated lettering; exact typography will be added separately in Godot. No people, no trains, no enemies, no police tape, no body outline, no HUD, no readable generated text, no Linha 15 monorail tracks, no cyberpunk styling. Apply the SAKAS STYLE LOCK.

### 7.2. Prompt — MAP 10: AS CATRACAS

> Create a wide 16:9 HD pixel-art gameplay background for the interior mezzanine of Estação Vila Prudente, São Paulo Metro, Line 2-Green. Match the real station's public mezzanine level: fare gates / turnstiles, ticketing area, glass guardrails, large concrete and circular structural volumes, steel-and-glass roof light above, and clearly readable public circulation toward the lower intermediate level and platform. Use the official station photographs as architectural references; do not design a generic airport or shopping mall. Show a plausible passenger route from the access atrium toward the platform using escalator landings, stairs or public circulation passages, but keep the actual combat space on flat, wide floor sections. Preserve a continuous 2.5D ground lane in the lower 35–40% of the frame with sufficient depth for two or more fighters to dodge and reposition. Keep catracas and ticket equipment at the sides or in the background, not as narrow obstacles across the combat lane. Leave all signs as blank graphic panels for exact text to be added in Godot. Present-day station architecture; no 1990s decor unless a later story event explicitly calls for a localized temporal overlay. No characters, no passengers, no enemies, no body outline, no police tape, no readable generated text, no monorail, no futuristic neon. Apply the SAKAS STYLE LOCK.

### 7.3. Prompt — MAP 11: A PLATAFORMA

> Create a wide 16:9 HD pixel-art gameplay background of the Linha 2-Green underground platform at Estação Vila Prudente, São Paulo. Use real Vila Prudente platform photography as the primary architectural reference. Show the passenger-safe platform area, glass platform screen doors aligned along the track edge, stainless framing, tiled floor, tactile/safety markings, concrete columns and the station's distinctive structural scale. Where the composition allows, show the tall light well / steel-and-glass roof system that brings natural light down toward the platform. Keep the player combat lane entirely on the safe passenger side of the glass platform doors; tracks are behind the barriers and are never walkable. Preserve a clear, wide 2.5D floor lane. Do not include any police scene, human body, blood, chalk outline, police tape or crime-scene props in the base background: Fernando's mark will be generated as a separate temporary temporal VFX overlay. Present-day Line 2-Green only, no Linha 15-Prata monorail, no futuristic station, no people, no enemies, no readable generated text, no HUD. Apply the SAKAS STYLE LOCK.

### 7.4. Prompt — MAP 12: O VAGÃO

> Create a wide 16:9 HD pixel-art gameplay background inside a real São Paulo Metro Line 2-Green conventional train carriage, using the Alstom A96 / Frota G interior reference photographs. Reproduce the recognizable passenger-car language: light neutral wall panels, broad windows, blue and green molded plastic side seats, stainless-steel vertical poles and handrails, overhead rails, fluorescent ceiling lights, dark blue-gray floor and a dynamic LED route-map area above the doors. Show one main passenger car with the connection vestibule and a partial view into the adjacent carriage, so the environment reads as connected wagons without becoming a maze. Use a side three-quarter beat-'em-up camera. The central aisle must be wide, continuous and clearly walkable for 2.5D combat; seats and poles stay along the sides and use simple, predictable collision footprints. The train is in normal service; imply movement only through subtle tunnel/station parallax in the windows, not through warped geometry. Leave route-map and information-panel text blank for precise Godot implementation. No people, no seated passengers, no enemies, no bodies, no weapons, no readable generated text, no Linha 15 monorail car, no futuristic sci-fi design, no narrow impossible aisle. Apply the SAKAS STYLE LOCK.

### 7.5. Prompt separado — efeito da marca temporal de Fernando

**Este asset não deve ser fundido ao background do Map 11.** Deve ser gerado como overlay separado, com transparência, para permitir aparecer somente durante o clarão e desaparecer logo depois.

> Create one isolated, transparent-background HD pixel-art temporal VFX overlay for Sakas: a thin human body-position outline lying on its side/back, seen in the same shallow perspective as a tiled metro platform floor in a 2.5D beat-'em-up. The silhouette is only an empty contour made of pale chalk-like light, not a physical corpse and not a police chalk mark. No filled body, no face, no wounds, no blood, no clothing details, no shadow of a real person, no police tape, no labels, no arrows, no text, no floor/background. Use crisp Neo-16-bit pixel clusters and a restrained white outline with a tiny cyan/magenta time-offset duplicate along a few edges, as if two temporal frames are briefly misregistered. The contour must remain readable at gameplay scale and look projected onto the floor plane, not floating upright. Transparent PNG, isolated VFX only. Apply the SAKAS STYLE LOCK.

### 7.6. SAKAS STYLE LOCK — aplicar aos quatro cenários e ao VFX

> **SAKAS STYLE LOCK — VILA PRUDENTE TEMPORAL:** Create authentic, handcrafted HD pixel art for a 2.5D side-scrolling arcade beat 'em up set in Vila Prudente, São Paulo, Brazil. The 1990s are the visual and emotional baseline for the protagonists; contemporary locations and infrastructure must remain geographically and architecturally recognizable when the story takes place in the present. Render past and present through one coherent Neo-16-bit arcade visual language inspired by the visual grammar of Capcom CPS2 and SNK Neo Geo, without copying protected characters or layouts. Use deliberate pixel clusters, crisp hard edges, controlled palettes, readable silhouettes, consistent outlines, grouped highlights and shadows, and a coherent three-quarter side beat-'em-up camera. Use concrete gray, steel gray, glass blue-green, deep navy shadows and restrained cool fluorescent lighting for the present-day metro; reserve magenta/white glitches and cyan offsets for localized temporal fractures only. Keep the playable floor lane continuous and visually calm. No accidental anti-aliasing, blur, photographic texture, smooth digital gradients, painterly brushwork, 3D rendering, subpixel smearing, random stray pixels, unreadable micro-detail, generic cyberpunk overload, invented signage or invented architecture. Pixel art must be authored as pixel art, not a smooth illustration processed through a pixelation filter. Judge the result at intended in-game size.

---

## 8. Referências visuais e fontes externas

### 8.1. Fontes oficiais — arquitetura e operação

- [Metrô de São Paulo — Estação Vila Prudente, Linha 2-Verde](https://www.metro.sp.gov.br/sua-viagem/linhas-estacoes/linha-2-verde/estacao-vila-prudente/): quatro níveis, dois poços circulares, cobertura em aço e vidro e luz natural até o nível de plataforma.
- [Metrô — Estação Vila Prudente completa 10 anos](https://www.metro.sp.gov.br/2020/08/21/estacao-vila-prudente-do-metro-completa-10-anos-de-operacao/): confirma a inauguração da estação da Linha 2-Verde em 21/08/2010 e a estrutura de quatro níveis.
- [Metrô — Evolução tecnológica nos trens](https://www.metro.sp.gov.br/pt_BR/tecnologia/evolucao/): referência para os trens da Linha 2-Verde, Frota G, e o mapa dinâmico de linha em LED sobre a região das portas.
- [Metrô — Portas de plataforma em operação](https://www.metro.sp.gov.br/2024/01/12/metro-da-continuidade-a-instalacao-das-portas-de-plataforma/): confirma que as portas de plataforma da Estação Vila Prudente da Linha 2-Verde estão em funcionamento.
- [Metrô — Estação Vila Prudente, Linha 15-Prata](https://www.metro.sp.gov.br/sua-viagem/linhas-estacoes/linha-15-prata/estacao-vila-prudente/): usar apenas para distinguir o monotrilho elevado da Linha 15-Prata; não utilizar seu trem como referência do Map 12.

### 8.2. Fotografias de referência

- [Nelson Kon — ensaio fotográfico da Estação Vila Prudente](https://www.nelsonkon.com.br/estacao-do-metro-vila-prudente/): conjunto de referências para átrio, claraboia, escadas rolantes, concreto, vidro e estrutura metálica.
- [Foto do átrio e escadas rolantes](https://www.nelsonkon.com.br/wp-content/uploads/2018/04/luiz_esteves_estacao_do_metro_vila_prudente_IMG_2885_88.jpg): referência para a leitura vertical dos níveis.
- [Foto de mezanino/plataforma e cobertura](https://www.nelsonkon.com.br/wp-content/uploads/2018/04/luiz_esteves_estacao_do_metro_vila_prudente_IMG_2860.jpg): referência de iluminação natural, pilares e guarda-corpos.
- [Foto da plataforma da Linha 2-Verde](https://upload.wikimedia.org/wikipedia/commons/thumb/2/27/Vila_Prudente_metro_station_%28Linha_2-Verde%29%2C_SP%2C_2025-07-09_%2813%29.jpg/3840px-Vila_Prudente_metro_station_%28Linha_2-Verde%29%2C_SP%2C_2025-07-09_%2813%29.jpg): referência para portas de plataforma e leitura do piso.
- [Foto do interior da Frota G — Alstom A96](https://upload.wikimedia.org/wikipedia/commons/b/bb/Alstom_A96_-_Frota_G_do_Metr%C3%B4_de_S%C3%A3o_Paulo_-_Vis%C3%A3o_Interna.jpg): referência para bancos, barras e corredor do Map 12.

**Uso das referências:** copiar a lógica de arquitetura, materiais, volumes, cores e sinalização. Não copiar fotografia, composição exata, passageiros ou marcas de terceiros como um decalque. A arte final precisa ser autoral, Pixel Art HD e compatível com a câmera do Sakas.

---

## 9. Pontos que permanecem não definidos

Não inventar ou fechar estes assuntos durante a implementação do Estágio 3:

1. O que Fernando e Alessandro precisavam resolver antes do Reencontro.
2. O que é o Reencontro, quando aconteceria, onde aconteceria e quem participaria.
3. A causa do clarão e da manifestação que Alessandro presenciou.
4. O que aconteceu com Fernando depois do instante visto por Alessandro.
5. Por que a polícia não encontrou o corpo; somente a ausência do corpo está confirmada.
6. A data exata da ocorrência de Fernando na estação.
7. A identidade de uma pessoa que possa aparecer na manifestação do trem; não criar uma figura e identificá-la como Fernando sem confirmação narrativa.
8. O destino exato do trem no Map 12 e a localização do Estágio 4.
9. A quantidade final de inimigos, valores de HP, dano, waves e duração de cada encontro; devem ser calibrados em gameplay e testes.
10. Textos finais de placas, números de plataforma, nomes de funcionários, mensagens de CCO, documentos policiais ou gravações de câmera. Não inserir informações operacionais fictícias que pareçam fatos reais.

---

## 10. Checklist obrigatório antes de aprovar qualquer mapa do Estágio 3

### Continuidade narrativa

- [ ] O grupo está investigando uma ocorrência ainda sem corpo localizado.
- [ ] Alessandro está presente e sua experiência é tratada como lembrança, não como prova de morte.
- [ ] A ida ao metrô é a retomada da pista apresentada no Map 4, depois da investigação da HAPPEN.
- [ ] A marca aparece exatamente no ponto da plataforma reconhecido por Alessandro.
- [ ] A marca é uma manifestação temporal transitória, não um contorno policial de cadáver encontrado.
- [ ] O termo `REENCONTRO` é tratado como pista, não como explicação.
- [ ] Nenhuma informação não confirmada sobre Fernando foi transformada em fato.

### Geografia e arte

- [ ] A arquitetura segue a Estação Vila Prudente da Linha 2-Verde.
- [ ] Não há mistura visual com a Linha 15-Prata / monotrilho.
- [ ] O acesso, mezanino, circulação e plataforma respeitam a sequência dos níveis reais.
- [ ] As portas de plataforma aparecem no Map 11.
- [ ] O Map 12 usa trem convencional da Linha 2-Verde / Frota G.
- [ ] Os backgrounds não têm personagens ou HUD embutidos.
- [ ] A faixa caminhável é contínua, limpa e larga o suficiente para o combate 2.5D.
- [ ] A marca temporal é asset separado e pode ser ativada/desativada por evento.

### Gameplay e produção

- [ ] Nenhum combate ocorre nos trilhos, em escadas rolantes em movimento ou em portas abertas durante a marcha.
- [ ] Colisores dos vagões representam pegadas no chão e não volumes visuais inteiros.
- [ ] O movimento do trem é comunicado por parallax/ambiente, sem forças físicas improvisadas nos personagens.
- [ ] O confronto final é um grupo de inimigos, sem chefe individual.
- [ ] Os inimigos usam arquétipos e recursos existentes sempre que possível.
- [ ] A implementação preserva os contratos de `GAME_RULES.md`, inclusive Y-Sort, colisões, controles e compatibilidade PC/Mobile.
- [ ] A transição para o Estágio 4 não é inventada antes de seu destino e roteiro serem definidos.

---

## 11. Caminhos de produção propostos

Os nomes abaixo são convenções sugeridas para quando o estágio for implementado; não indicam arquivos existentes nem autorizam criá-los neste documento.

| Mapa | Cena sugerida | Background sugerido |
|---|---|---|
| 9 | `scenes/levels/map_9.tscn` | `assets/backgrounds/maps/fase3/Fase3_1.webp` |
| 10 | `scenes/levels/map_10.tscn` | `assets/backgrounds/maps/fase3/Fase3_2.webp` |
| 11 | `scenes/levels/map_11.tscn` | `assets/backgrounds/maps/fase3/Fase3_3.webp` |
| 12 | `scenes/levels/map_12.tscn` | `assets/backgrounds/maps/fase3/Fase3_4.webp` |
| VFX da marca | recurso/overlay separado | `assets/sprites/effects/metro/fernando_outline_temporal.png` |

Antes de criar qualquer um desses arquivos, conferir novamente a estrutura e os padrões existentes no repositório. As dimensões finais dos backgrounds, a composição dos planos, os recursos `.tres`, os scripts de nível e os testes precisam seguir os templates e contratos que estiverem vigentes na data da implementação.

---

## 12. Regra-mestra do Estágio 3

**O grupo não vai ao metrô para procurar um cadáver. Vai ao metrô para entender por que Alessandro viu Fernando morto em um lugar onde a polícia não encontrou corpo algum.**

A marca é a lembrança de um instante que insiste em aparecer. O trem apresenta a palavra que liga esse instante a uma questão anterior: `REENCONTRO`. O estágio termina quando o grupo percebe que encontrou uma nova pista, não quando descobre o destino de Fernando.

---

## 13. Arquivos internos consultados no repositório

- `GAME_RULES.md` — premissa, comandos, arquitetura e seção 37 (relato de Alessandro após o Map 4), seção 42 (entrada do Estágio 2).
- `AGENTS.md` — fluxo de trabalho, segurança de workspace, regras de ZIP e testes.
- `Direcao_de_Arte.md` — Sakas Style Lock, geografia temporal, composição de backgrounds e separação de assets.
- `NARRATIVE_CONTINUITY_GUIDE - ESTAGIO2.md` — cânone do Estágio 2, regra de continuidade e distinção entre cânone, proposta e não definido.
- `resources/story/story_intro_map1.tres` — abertura e desaparecimento de Alessandro e Fernando.
- `resources/story/story_intro_stage2.tres` — ligação de Sérgio e pista da HAPPEN.
- `resources/story/story_phase2_1_entry.tres` — entrada do grupo no Estágio 2.
- `scripts/events/map4_defeat_dialogue.gd` — relato de Alessandro sobre a Estação Vila Prudente.
- `scripts/events/map7_happen_finale.gd` — encerramento da sequência HAPPEN e retorno ao menu.
- `scripts/levels/map_6.gd`, `scripts/levels/map_7.gd` e `scripts/levels/map_8.gd` — organização atual dos mapas do Estágio 2.
- `scenes/actors/enemies/basic_enemy.tscn`, `scenes/actors/enemies/jogador_de_magic_frames.tres` e `tests/jogador_magic_enemy_test.gd` — base existente do inimigo Jogador de Magic e validação de seus recursos.

---

**Fim do roteiro de planejamento do Estágio 3.**
