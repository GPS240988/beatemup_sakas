# 📜 GAME_RULES.md — DIRETRIZES MESTRAS DO PROJETO SAKAS (BEAT 'EM UP 2.5D)

Act as a senior video game art director, professional character designer, and expert pixel artist specializing in high-quality 2D and 2.5D beat 'em up games."*
Atue como diretor técnico de arte, devops senior, desenvolvedor, frontend especialista  e engenheiro sênior Godot 4.x.
   * Responsável por zelar pela identidade visual impecável, anatomia, silhuetas expressivas, fluidez de quadros de animação, paletas de cores refinadas e estética nostálgica de alta qualidade (Pixel Art HD).

Atue como engenheiro sênior especialista em DevOps, sênior Backend, sênior FrontEnd e arquitetura de motores de jogos (Godot Engine 4.x)."*
   * Responsável por estabilidade, pipelines de automação, testes automatizados headless, integridade de código GDScript fortemente tipado, segurança física/matemática nas colisões 2.5D, performance a 60 FPS e suporte multiplataforma contínuo (PC e Mobile)

> **DIRETIVA SUPREMA**: Este documento é a fonte oficial, soberana e canônica da arquitetura, convenções, contratos e regras invioláveis do projeto **Beat 'em Up - Sakas** (Godot Engine 4.x). Todo assistente de IA, desenvolvedor e pipeline de CI/CD DEVE validar qualquer alteração contra este documento.
>
> **REGRA DE REGISTRO**: Nenhuma funcionalidade pode ser documentada como existente sem implementação e validação real por testes. Toda seção deve declarar explicitamente:
> - `STATUS: IMPLEMENTED`
> - `STATUS: IMPLEMENTED WITH LIMITATION`
> - `STATUS: PLANNED`

---

## 1. ARCHITECTURE OVERVIEW
`STATUS: IMPLEMENTED`

### 1.1. Propósito e Gênero
Beat 'em up 2.5D arcade clássico inspirado nos títulos dos anos 90, ambientado em Vila Prudente, São Paulo. A década de 1990 é a identidade visual de origem dos protagonistas; a narrativa estabelece que passado e presente podem ocupar os mesmos espaços após o despertar da máquina arcade. Essa coexistência temporal deve ser representada sem apagar a geografia reconhecível do bairro nem transformar a ambientação em cyberpunk genérico. O jogo mantém estética Pixel Art HD, profundidade no eixo Y e física determinística em Godot Engine 4.x (`4.7.2.stable`).

### 1.2. Personas Integradas de Desenvolvimento
1. **Direção de Arte e Design de Personagens**:
   - Preservar rigorosamente a identidade visual retro urbana, paletas ricas, dithering controlado, iluminação de neon pontual e silhuetas expressivas.
   - **Contrato Visual Canônico de Sprites de Atores**:
     - Sprites nativos de heróis e capangas em canvas fixo de **220×300px**, fundo transparente (canal alfa RGBA), renderizados em escala de importação `Vector2(0.80, 0.80)` atingindo ~240px de altura útil final; chefes em **250×330px** com pés estritamente em `(0, 0)`.
     - Linha de base vertical consistente com pés de apoio alinhados ao solo em $Y = 0$ (base do canvas em $Y = 300$, com tolerância máxima de até 20px para passadas/saltos).
     - Poses de chão deitadas (`death`, `fall_03`) admitem largura horizontal estendida de até 260px tangenciando a borda inferior.
     - Acabamento rasterizado nítido Pixel Art HD sem interpolações borradas, visualmente homogêneo e compatível com os mapas urbanos 1 a 4.
2. **Engenharia de Software e DevOps Sênior**:
   - GDScript fortemente tipado, desacoplamento por composição e componentes modulares.
   - Garantia de 60 FPS contínuos em Desktop e Mobile, ausência de vazamento de memória e suíte automatizada de testes headless (`godot_console.exe --headless -s tests/...`).
3. **Diretrizes de Engenharia de Código e Economia de Tokens (Karpathy Guidelines)**:
   - **Think Before Coding (Pensar Antes de Codificar)**: Explicite suposições antes de implementar. Em caso de ambiguidade ou múltiplos caminhos, apresente as opções de forma concisa em vez de adivinhar silenciosamente.
   - **Simplicity First (Simplicidade em Primeiro Lugar)**: Escreva estritamente o código mínimo necessário para resolver o problema com robustez. Zero código especulativo, zero abstrações prematuras para uso único e zero tratamento defensivo para cenários impossíveis (economia drástica de tokens e contexto).
   - **Surgical Changes (Alterações Cirúrgicas)**: Altere única e exclusivamente os blocos e arquivos diretamente relacionados à solicitação. Não refatore nem "melhore" código adjacente que já esteja funcionando. Cada linha alterada deve ter rastreabilidade direta com o objetivo do usuário.
   - **Goal-Driven Execution (Execução Orientada a Metas e Testes)**: Defina critérios de sucesso claros e mensuráveis antes de codificar. Valide cada alteração executando testes pontuais headless (`godot_console.exe --headless -s tests/<teste>.gd`), garantindo zero regressões antes de concluir a entrega.

### 1.2.1. Contrato de Direção de Arte — Vila Prudente Temporal
`STATUS: PLANNED`

- **Documento visual de referência:** `Direcao_de_Arte.md`.
- **Hierarquia narrativa:** a Vila Prudente de meados dos anos 1990 é a base visual; elementos contemporâneos são interferências temporais pontuais, introduzidas conforme o roteiro e a geografia de cada cenário.
- **Coexistência de épocas:** passado e presente podem dividir o mesmo espaço físico. Manter pontos de referência reconhecíveis e usar justaposição, sobreposição parcial e glitches localizados, sem transformar toda a cidade em cenário futurista ou cyberpunk.
- **Linguagem unificada:** todos os elementos, antigos ou atuais, devem compartilhar a estética artesanal Neo-16-bit/Pixel Art HD, com clusters deliberados, contornos coerentes, paletas controladas e filtro `nearest`.
- **Controle de composição:** cenário, NPCs, letreiros e efeitos temporais não podem competir com os atores, itens ou faixa caminhável de combate.
- **Identidade dos atores:** referências, anatomia, roupas, proporções e canvas dos protagonistas/inimigos permanecem subordinados ao contrato de sprites deste documento. Ilustrações conceituais não autorizam substituir os designs oficiais.
- **Separação de responsabilidades:** `Direcao_de_Arte.md` define conceito e critérios visuais; este `GAME_RULES.md` continua soberano para dimensões, origem física, Y-Sort, colisões, estrutura de cena, importação, performance e testes.
- **Pipeline de Arte Procedural Offline (p5.brush):** A biblioteca `p5.brush` (isolada em `libs/p5.brush/` e excluída do Git/Vercel) atua como bancada externa para geração procedural de texturas analógicas, hachuras, VFX de pincelada e backgrounds estilizados, convertidos para PNG/WebP antes de ingressar no Godot. O uso em runtime no motor é expressamente proibido; shaders dedicados (`shaders/sketch_portrait_draw.gdshader`) replicam o efeito visual de traçado em tempo real na interface do jogo.
- **Status:** a premissa temporal já está presente na abertura narrativa; o pipeline de estilização offline e o shader de desenho de portraits no menu principal estão implementados e validados (`STATUS: IMPLEMENTED`). Demais assets de gameplay continuam em validação progressiva.

### 1.3. Pipeline Arquitetural do Mundo
```text
MAPA
 ↓
STATIC WORLD (Limites Perimetrais e Geometria Permanente)
 ↓
DYNAMIC PROPS (Mobílias Sólidas e Objetos Destrutíveis)
 ↓
ACTORS (Player, Enemies e NPCs Móveis)
 ↓
COMBAT / NPC / EVENTS (CombatDirector, DialogueDirector, LevelEventDirector)
 ↓
PROGRESSION (ExitArea, SigaIndicator, LoadingScreen, Troca de Níveis)
```

### 1.4. Fluxo Canônico de Interface e Contrato de Comandos
`STATUS: IMPLEMENTED`

1. **Sequência Canônica de Transição de Telas**:
   ```text
   TitleScreen (title_screen.tscn)
     ↓ [Toque / Espaço / Enter]
   MainMenu (main_menu.tscn) — JOGAR / CONTINUAR / CONFIGURAÇÕES / SAIR
     ├── [JOGAR / NOVO JOGO]
     │     ↓ reset da sessão em memória (sem apagar o save persistido)
     │   CharacterSelect (character_select.tscn)
     │     ↓ [Confirmar personagem]
     │   DifficultySelect (difficulty_select.tscn) — Fácil / Normal / Difícil
     │     ↓ [Confirmar dificuldade]
     │   MapMenu (map_menu.tscn) — contexto campaign
     │     ↓ [Iniciar História]
     │   Abertura Narrativa (res://scenes/story/story_intro.tscn)
     │     ↓
     │   Fase 1-1: A Locadora (scenes/levels/map_1.tscn)
     │
     └── [CONTINUAR]
           ↓ carregar progressão persistida da campanha
         MapMenu (map_menu.tscn) — contexto continue (sem CharacterSelect/DifficultySelect)
   ```
   *Nota de Navegação, Contextos de Entrada e Abertura Narrativa*:
    - **NOVO JOGO** (`map_entry_context == "campaign"`): `main_menu.gd` redefine o estado de campanha em memória, sem apagar o arquivo persistido utilizado por CONTINUAR. Em seguida, abre `character_select.tscn`, `difficulty_select.tscn` e `map_menu.tscn`. A dificuldade escolhida é exibida no cabeçalho do Mapa Mestre; ao iniciar a primeira localidade, o mapa abre diretamente `story_intro.tscn` antes da Fase 1-1.
    - **CONTINUAR** (`map_entry_context == "continue"`): `main_menu.gd` carrega a progressão persistida e abre diretamente `map_menu.tscn`, sem passar pela seleção de personagem ou de dificuldade. O mapa também recarrega a progressão ao iniciar nesse contexto.
    - **Exceção visual de debug no CONTINUAR**: os seis pontos configurados no mapa são apresentados como desbloqueados para inspeção: 1-1, 1-2, 1-3, 1-4, Garagem Bônus 1 e Estágio 02 — Happen. Essa liberação é apenas visual/de navegação e não altera flags de conclusão, progressão persistida ou arquivo de save. Happen pode ser selecionado para inspeção, mas não pode iniciar gameplay enquanto sua configuração não possuir uma cena jogável (`scene` vazia).
    - **Progressão normal do NOVO JOGO**: permanece sujeita aos desbloqueios reais da campanha; a exceção de debug não é aplicada ao contexto `campaign`.
    - O modal intermediário `StageSectionSelect` foi eliminado da tela de mapa: os pontos são componentes visuais `MapStagePoint` dispostos diretamente sobre a rota do cenário limpo `mapa_base.webp`.
    - Na tela de instruções (`loading_screen.tscn`), [ESC] ou 'Voltar' retorna ao Mapa (`map_menu.tscn`).
    - Na tela de Mapa (`map_menu.tscn`), [ESC] ou Voltar retorna do Nível B ao Overview; no Overview, retorna ao Menu Principal. A exceção de retorno à `difficulty_select.tscn` não se aplica ao fluxo atual de mapa.
    - Navegação no Mapa: Teclado (`A/D`, Setas), Gamepad, Mouse e Touch selecionam as localidades com seta arcade animada flutuante e exibem detalhes no painel inferior.
    - **Fluxo de Replay ("REJOGAR FASE")**:
      - Ao clicar no botão "REJOGAR FASE" em qualquer fase já concluída, o fluxo direciona o jogador para a tela de Seleção de Personagem (`character_select.tscn`) e em seguida para a Seleção de Dificuldade (`difficulty_select.tscn`).
      - Isso permite ao jogador rejogar fases anteriores experimentando outros heróis (ex: Guilherme, Gabriel) e alterando a dificuldade (Fácil, Normal ou Difícil).
      - Durante o fluxo de replay, pressionar [ESC] / Voltar na Seleção de Personagem retorna com segurança ao Mapa Mestre (`map_menu.tscn`), restaurando o contexto anterior sem redirecionar ao Menu Principal.
      - Ao confirmar a dificuldade na Seleção de Dificuldade durante o replay, a fase selecionada para rejogabilidade é iniciada diretamente, aplicando as novas configurações de herói e dificuldade e reiniciando a progressão local da fase (HP cheio e Especial zerado).

   *Arquitetura Cinemática de Navegação em Dois Níveis (`map_menu.tscn`)*:
   - **Nível A — Visão Geral da Campanha (`NavState.OVERVIEW`)**:
     - Exibição panorâmica integral do mapa `mapa_base.webp` (1920×1080) na escala base `1280.0 / 1920.0 = 0.666667` (sem bordas pretas).
     - Exibe exclusivamente os marcadores de estágio principais: Estágio 01, Garagem Bônus (com arte especial diferenciada) e Estágio 02 — Happen.
     - No contexto `continue`, os três marcadores do Overview ficam visualmente disponíveis para inspeção; no contexto de campanha, aplicam-se os desbloqueios reais.
     - Os 4 sub-mapas internos do Estágio 01 (1-2, 1-3, 1-4) permanecem estritamente ocultos no Nível A.
     - Ao clicar ou confirmar sobre o Estágio 01, o zoom-in ocorre expandindo os 4 mapas (transição para Nível B).
     - No contexto `campaign`, estágios futuros ainda não desenvolvidos (Estágio 02) permanecem bloqueados com ícone de cadeado. No contexto `continue`, Happen recebe apenas liberação visual de debug e continua sem possibilidade de iniciar gameplay enquanto não houver cena jogável.
   - **Nível B — Navegação Interna do Stage 01 (`NavState.STAGE_NAVIGATION`)**:
     - Aproximação de câmera calibrada (~1.42× da escala base = ~0.9467, nitidez nativa 1:1 HD Pixel Art).
     - Expansão visual das 4 localidades do Estágio 01: 1-1 A Locadora, 1-2 Balcão da Locadora, 1-3 Travessa da Locadora e 1-4 Torquato Tasso.
     - Navegação direcional sequencial estrita entre as missões (1-1 ↔ 1-2 ↔ 1-3 ↔ 1-4).
     - Pressionar [ESC] ou clicar em Voltar restaura o Nível A (Overview) via zoom-out suave, ocultando novamente os sub-mapas e mostrando somente os estágios; no Nível A, Voltar sai para o Menu Principal.
   - **Nível B — Navegação Interna do Stage 03 (`NavState.STAGE3_NAVIGATION`)**:
     - O marcador do **Estágio 03 (`03` — Estação Vila Prudente)** posiciona-se junto à placa vertical do Metrô `Vila Prudente` no mapa (`pos_ratio = Vector2(0.6536, 0.3380)` / `(1255, 365)` em 1920×1080, seguindo `Mapa.webp`).
     - No contexto `continue` (e ao selecionar o Estágio 03), expande os 4 sub-mapas em sequência (`3-1 A Entrada`, `3-2 A Plataforma`, `3-3 As Catracas` e `3-4 O Vagão`) com rota dedicada (`STAGE3_ROUTE_SEGMENTS`), sinopse e objetivo próprios no Painel Narrativo Fixo (`%NarrativePanel`); sub-mapas ainda sem cena no disco exibem `"EM DESENVOLVIMENTO"`.
   - **Arte Especial e Exclusiva das Fases Bônus**:
     - As fases Bônus são mantidas visíveis no Nível A, apresentando formato geométrico distintivo (joia/losango chanfrado com cantos assimétricos 8px/26px, diferenciando-se do círculo padrão).
     - Borda em Ouro reluzente (`Color(1.0, 0.84, 0.2)`), fundo em Rubi/Púrpura arcade (`Color(0.24, 0.03, 0.16)`), ícone de estrela brilhante `★` e banner `★ BÔNUS ★`.
   - **Normalização da Seta de Seleção (Seta Única Piscante)**:
     - Eliminação de qualquer seta secundária ou duplicada sobreposta nos nós de fase.
     - Exibição exclusiva da seta arcade animada central (`MovingArrow`), operando com movimento vertical suave (bobbing) e efeito piscante arcade contínuo (`_arrow_blink_tween` alternando opacidade a 0.16s).
   - **Câmera Virtual, Clamping e Retargeting**:
     - O centro visual de interesse é posicionado na faixa superior da tela (38% da altura) para não conflitar com a HUD fixa.
     - A translação da câmera é matematicamente delimitada aos eixos `[1280 - 1920 * zoom, 0.0]` e `[720 - 1080 * zoom, 0.0]`, impedindo qualquer descolamento de borda.
     - Comandos direcionais contínuos interrompem tweens de câmera em andamento de forma suave (`retarget`), recalculando a trajetória sem trancos ou solavancos.
   - **Painel Narrativo Fixo (`%NarrativePanel`)**:
     - HUD fixa na tela (`UILayer`, independente do pan/zoom do mapa) com acabamento Dark Premium Medieval.
     - Contém: Identificação/Badge (`MISSÃO 1-X` / `ESTÁGIO 01` / `ESTÁGIO BÔNUS` / `ESTÁGIO 02`), Título Narrativo canônico, Sinopse multi-linha, Objetivo da missão e Badge de Estado (`DISPONÍVEL`, `CONCLUÍDO`, `BLOQUEADO`).
     - Textos narrativos derivados exclusivamente do cânone oficial do jogo (`story_intro_map1.tres`, `story_intro_fase1_2.gd`, `story_intro_fase1_3.gd`, `story_intro_fase1_4.gd`, `bonus_garage_intro.tres`).

   *Sequência Canônica de Transição Cinemática do Mapa e Desbloqueio da Fase 2*:
   ```text
   Fase 1-4: Torquato Tasso (map_4.tscn)
     ↓ [Conclusão da seção / ExitArea / Intercepção em BaseLevel._advance_to_next_map()]
   Transição Cinemática do Mapa — Etapa 1: Ponto 1 -> Bônus 1 (scenes/ui/map_transition.tscn mode=0)
     ├── Fade In suave do mapa em tela cheia (16:9, mapa_base.webp, 0.8s)
     ├── Seta arcade parte do Ponto 1
     ├── Movimento fluido via Tween + Path2D pelo traçado até o Bônus 1 (1.8s)
     ├── Chegada ao Bônus 1 (578, 282): destaque visual (MapUnlockVFX)
     ├── Cadeado do Ponto 2 permanece fechado / bloqueado
     ├── Registro em GameSession (bonus_stage_unlocked = true)
     ├── Fade Out suave (0.6s)
     ↓
   Fase Bônus 1: A Garagem (scenes/levels/bonus_garage.tscn)
     ↓ [Destruição dos 2 veículos ou término do tempo de 40s / BaseLevel._advance_to_next_map()]
   Transição Cinemática do Mapa — Etapa 2: Bônus 1 -> Ponto 2 (scenes/ui/map_transition.tscn mode=1)
     ├── Fade In suave do mapa
     ├── Seta arcade parte do Bônus 1 pelo trajeto até o Ponto 2 (1.8s)
     ├── Chegada ao Ponto 2 (870, 265): feedback visual dourado (MapUnlockVFX) e áudio de desbloqueio
     ├── Registro em GameSession (stage_2_unlocked = true) com persistência em user://campaign_progression.json
     ├── Bobbing suave contínuo da seta sobre o Ponto 2
     ├── Fade Out suave (0.6s)
     ↓
   Créditos / Vitória (scenes/ui/credits.tscn)
   ```
   *Visualização Dinâmica no Menu de Mapa (`map_menu.tscn`)*:
   - Apresenta 6 localidades sobre o fundo limpo `mapa_base.webp`:
     - 1-1 A Locadora (`map_1.tscn`): início da campanha / rua.
     - 1-2 Balcão da Locadora (`map_2.tscn`): interior da locadora.
     - 1-3 Travessa da Locadora (`map_3.tscn`): beco e emboscada.
     - 1-4 Torquato Tasso (`map_4.tscn`): bar da vila e Alessandro.
     - B Garagem (`bonus_garage.tscn`): fase de bônus especial (ícone de presente).
     - 02 Happen: Estágio 02; no fluxo normal de campanha, desbloqueado após a Garagem Bônus. No CONTINUAR, recebe também liberação visual temporária para debug, sem iniciar gameplay.
   - Estados visuais de cada localidade:
     - **Disponível**: borda e medalhão com brilho ciano vibrante.
     - **Concluído**: destaque dourado Dark Premium Medieval.
     - **Bônus**: medalhão magenta/ouro com ícone de presente `🎁`.
     - **Bloqueado**: desbotado com ícone de cadeado `🔒`.
     - **Selecionado**: anel arcade vermelho neon brilhante com seta flutuante e pulsação suave.
2. **Contrato de Comandos Restritos de Jogabilidade**:
   - `W / A / S / D` e `Setas Direcionais`: Movimentação 2.5D do personagem nos eixos X e Y.
   - `J`: Golpe básico / Combo de pancadaria (Jab -> Cross -> Kick -> Finisher). O encadeamento é contínuo e consistente tanto parado quanto em movimento via cancelamento de recuperação e buffer de entrada.
   - `Espaço`: Voadora do personagem (`jump_kick` / `execute_aerial`).
   - `O`: Golpe Especial de área (`execute_special`).
   - `K`: Bloqueio defensivo / Guarda (`guard`) para todos os personagens. `H`: granada de Gabriel (`throw_grenade`); nos demais personagens, preserva o bloqueio legado.
   - `Esc`: Pausar a partida abrindo o Menu de Pausa Transparente (`scenes/ui/pause_menu.tscn`).
3. **Menu de Pausa In-Game e Salvamento Persistente**:
   - `pause_menu.tscn`: Renderizado em camada superior (`CanvasLayer` layer = 100) com fundo translúcido escuro (`Color(0.015, 0.02, 0.04, 0.78)`), preservando o cenário e os atores pausados ao fundo.
   - Opções interativas:
     - **Salvar**: Grava o progresso atual (fase, HP, Especial, vidas e dificuldade) no slot persistente (`user://save_slot_X.json`) via `GameSession.save_game_to_slot()`.
     - **Continuar**: Despausa o jogo (`get_tree().paused = false`) e fecha o menu.
     - **Configurações**: Abre subpainel de áudio in-game com ajuste de Volume Master (0% a 100%).
     - **Sair**: Despausa e retorna com segurança ao Menu Principal (`scenes/ui/main_menu.tscn`).
4. **Paletas de Inimigos e Luminosidade**:
   - Inimigos com a paleta vermelha (`PaletteVariant.RED`) utilizam `value_adjust = 0.32` e `saturation_adjust = 0.12` no shader, garantindo leitura visual clara e nítida sem escurecer nos mapas urbanos noturnos.
5. **Contrato e Arquitetura da HUD Arcade Oficial (referência 2.webp)**:
   - `PlayerHUD` (`scenes/ui/player_hud.tscn`): Canto superior esquerdo compacto (340×78px). Retrato com moldura azul arcade neon, nome do herói em fonte arcade nítida, contador de fichas/continues com ícone de moeda de ouro (`hud_coin_icon.png`), barra de vida segmentada amarela/dourada com animação fluida de damage buffer e barra de especial azul elétrico (com aura pulsante de 100%).
   - `CenterHUD` (`scenes/ui/center_hud.tscn`): Centro superior em placa azul-marinho com borda neon (140×56px). Exibe identificador de fase dinâmico ('FASE 1-1') e cronômetro digital arcade em contagem decrescente ('02:37').
   - `EnemyHUD` (`scenes/ui/enemy_hud.tscn`): Canto superior direito compacto espelhado (340×78px). Nome do alvo alinhado à direita, barra de vida vermelha segmentada com damage buffer e retrato do inimigo/boss com moldura azul arcade.
   - `Arcade Combo Counter`: Placa dinâmica recortada em azul escuro (`hud_combo_plate_arcade.png`) com contador de acertos em escala de impacto (punch scale tween).
   - `SigaIndicator` (`scenes/ui/siga_indicator.tscn`): Indicador de avanço arcade exibindo o banner `vamos.webp` com pulso de impacto no centro superior (offset_top = 90.0, desobstruindo o CenterHUD). A placa legada de saída ("Siga") fica permanentemente oculta.
   - GameOverLayer: Camada arcade (CanvasLayer layer = 90) com imagem de fim de jogo game_over.webp. Fade in cinematográfico de aproximadamente 5.0 segundos com bloqueio estrito de reinício (_can_restart = false). Comando [R] no teclado, clique de mouse ou toque em qualquer lugar da tela no mobile liberados após o término do fade in, reiniciando no início do mapa específico onde o personagem foi derrotado (ex: morte no Map 3 retorna ao início do Map 3) com quantidade de continues ZERADA (current_continues = 0), HP restaurado. No Mobile, são exibidos botões dedicados no dock ('TENTAR NOVAMENTE' e 'SAIR DO JOGO'), e os controles virtuais de gameplay são ocultados para garantir visão limpa. Tecla [Esc] permite sair para o Menu Principal no Desktop.
   - Suíte de validação: `tests/arcade_hud_migration_test.gd`, `tests/player_hud_test.gd` e `tests/game_over_flow_test.gd`.

### 1.5. Arquitetura Modular Multi-PCK, Fast Boot e Streaming sob Demanda
STATUS: IMPLEMENTED

1. **Princípio Arquitetural e Orçamento Rígido**:
   - Para permitir escalabilidade contínua de fases, músicas e cinemáticas sem ultrapassar as travas das CDNs (Vercel Hobby 100 MB por arquivo) e eliminar consumo de Git LFS no GitHub, o jogo adota a arquitetura modular **Multi-PCK com Streaming sob Demanda** no Godot Engine 4.7.2 Web (WebAssembly/Emscripten).
   - **Teto Orçamentário Mandatório**: Nenhum arquivo `.pck` individual pode ultrapassar **45.0 MB** (>55% de margem contra a trava de 100 MB).
   - Todos os pacotes pesados adicionais (`public/packs/*.pck`) e binários web são estritamente ignorados pelo `.gitignore`, consumindo **0 bytes de Git LFS**.
2. **Catálogo Canônico de Pacotes**:
   - `index.pck` (Core Base): Motor, scripts essenciais, UI principal, shaders, SFX e atores base (~58.7 MB).
   - `packs/pack_audio_bgm.pck`: Faixas de áudio BGM de alta fidelidade (~37.7 MB).
   - `packs/pack_story_cinematics.pck`: Cinemáticas e telas de diálogo ilustradas em Full HD (~36.2 MB).
   - `packs/pack_stage1.pck`: Mapas 1 a 4, Garagem Bônus e backgrounds do Estágio 1 (~23.0 MB).
3. **Fast Boot e Desacoplamento da Inicialização Web**:
   - No carregamento inicial do navegador (`public/index.html`), o motor carrega **estritamente** o núcleo base (`index.wasm` + `index.pck`), somando ~96 MB de transferência inicial (redução de ~38% em relação aos ~155 MB anteriores).
   - O jogador atinge a tela inicial e o Menu Principal em poucos segundos, sem download antecipado das fases subsequentes ou de toda a trilha sonora.
4. **Autoload PackManager (`scripts/core/pack_manager.gd`)**:
   - Inicializado antes dos demais sistemas no `project.godot`.
   - **Máquina de Estados de Ciclo de Vida do Pacote**:
     - `UNLOADED`: Pacote não carregado nem baixado.
     - `QUEUED`: Enfileirado para download.
     - `DOWNLOADING`: Download de chunks em andamento via rede.
     - `VERIFYING`: Dados recebidos, validação de integridade.
     - `MOUNTED`: Pacote montado com sucesso na árvore virtual `res://`.
     - `ERROR`: Falha de download ou montagem (permite repetição/retry).
   - **Sinais de Telemetria e Progresso**:
     - `pack_mounted(pack_id)`: Disparado ao concluir a montagem.
     - `pack_progress(pack_id, loaded, total, pct)`: Informa bytes transferidos, tamanho total e porcentagem em tempo real.
     - `pack_error(pack_id, reason)`: Disparado em caso de erro na transferência ou montagem.
     - `all_critical_packs_ready`: Sinaliza a prontidão de todos os pacotes marcados como críticos.
   - **Ponte de Streaming Web (JavaScript <-> Emscripten Virtual FS)**:
     - No ambiente Web, `ensure_pack_loaded_async(pack_id)` aciona `window.sakasStreamPack(packId, fileName)`.
     - A rotina em JS utiliza `fetch()` com `ReadableStream` para descarregar o `.pck` em chunks progressivos.
     - Ao concluir o download, o buffer é gravado diretamente no sistema de arquivos virtual do Emscripten (MEMFS) via `window.godotEngine.copyToFS('packs/' + fileName, buffer)`.
     - O GDScript então monta o arquivo na árvore do motor via `ProjectSettings.load_resource_pack("packs/" + fileName, true)`.
     - Transparência total: o código existente continua consumindo caminhos canônicos (`res://...`) sem qualquer alteração.
   - **Execução Desktop e Editor**:
     - No editor Godot ou builds desktop, `ensure_pack_loaded_async()` resolve imediatamente sem rede, verificando a presença local do arquivo ou montando diretamente via filesystem.
5. **Gatilhos de Carregamento Contextual na UI**:
   - `MainMenu` (`scripts/ui/main_menu.gd`): Ao acionar a opção "JOGAR", dispara o streaming em segundo plano de `story_cinematics`.
   - `LoadingScreen` (`scripts/ui/loading_screen.gd`): Assegura `stage1`, `audio_bgm` e `story_cinematics` antes de permitir o avanço para a fase.
   - `MapMenu` (`scripts/ui/map_menu.gd`): Ao clicar em "JOGAR FASE", verifica se `stage1` e `audio_bgm` estão montados. Caso não estejam, bloqueia a transição, exibe o progresso em MB/porcentagem no `MapStatusLabel` e permite nova tentativa se houver falha de rede.
6. **Pipeline DevOps e Automação de Build**:
   - `tools/pack_builder.gd`: Construtor headless automatizado via `PCKPacker` C++ nativo. Empacota fontes brutos, arquivos `.import` e seus derivados importados (`.ctex`, `.mp3str`), gera `public/packs/manifest.json` e falha preventivamente se qualquer pacote exceder 45 MB.
   - `scripts/pwa_post_export.js`: Automação Node.js executada pós-exportação que sincroniza o hash de versão do commit Git (`CACHE_VERSION`), injeta metadados PWA em `index.manifest.json` e atualiza os tamanhos em `fileSizes` no `index.html`.
   - `tools/deploy_web.py`: Script de orquestração que empacota os módulos, valida a integridade binária, carimba versão no Service Worker e dispara o deploy seguro para a Vercel.
7. **Suítes de Validação Automatizadas**:
   - `tests/test_pack_manager_lifecycle.gd`: Validação do ciclo de vida, sinais e métodos de `PackManager` (18/18 testes passando).
   - `tests/test_runtime_pck_mount.gd`: Validação de montagem em tempo de execução e acessibilidade de recursos `res://`.
   - `tests/test_arcade_map_menu.gd`: Validação do fluxo de seleção de fase, UI arcade e streaming do mapa (27/27 testes passando).

---

## 2. LEVEL SCENE CONTRACT
`STATUS: IMPLEMENTED`

Toda cena de nível (mapa jogável) deve estender `BaseLevel` (`scripts/levels/base_level.gd`) e seguir rigorosamente a hierarquia física e semântica de nós:

```text
MapX (Node2D, script: base_level.gd)
├── Camera2D (limites camera_min_x e camera_max_x, Y fixo em 360px, amortecimento suave)
├── Background (Node2D, z_index = -10)
│   ├── Far (Sprite2D / ColorRect — arte distante de horizonte)
│   ├── Mid (Node2D — camadas intermediárias de cenário)
│   └── BackProps (Node2D — detalhes estáticos do fundo)
├── NavigationRegion2D (contendo recurso map_X_navpoly.tres com malha convexa)
├── StaticWorld (Node2D)
│   └── WorldBoundaries (StaticBody2D, layer 2, mask 1)
│       ├── TopWall (CollisionShape2D — limite superior do chão caminhável)
│       ├── BottomWall (CollisionShape2D — limite inferior do chão caminhável)
│       ├── LeftWall (CollisionShape2D — limite perimetral esquerdo)
│       └── RightWall (CollisionShape2D — limite perimetral direito)
├── World (Node2D, y_sort_enabled = true)
│   ├── Props (Node2D, y_sort_enabled = true)
│   │   ├── StaticProps (Node2D, y_sort_enabled = true — estantes, balcões fixos)
│   │   └── Destructibles (Node2D, y_sort_enabled = true — caixas, barris, barricadas)
│   └── Actors (Node2D, y_sort_enabled = true)
│       ├── Player (instância de player.tscn, em World/Actors/Player)
│       ├── Enemies (Node2D, y_sort_enabled = true — capangas e chefes)
│       └── NPCs (Node2D, y_sort_enabled = true — civis e transeuntes)
├── Foreground (Node2D, z_index = 10 — elementos visuais de primeiro plano que cobrem atores)
├── SpawnPoints (Node2D — marcadores Marker2D gerenciados pelo SpawnDirector)
├── CombatDirector (Node, script: combat_director.gd, no grupo "combat_director")
├── ExitArea (Area2D, collision_layer = 0, collision_mask = 1, monitoring = false)
│   └── CollisionShape2D (gatilho de transição no final do mapa)
├── SigaIndicator (instância de siga_indicator.tscn, ativado ao vencer o encontro)
└── PrototypeHud (instância de prototype_hud.tscn, CanvasLayer layer = 1)
```

**Resolução Desacoplada no BaseLevel**:
- É terminantemente proibido o uso de caminhos rígidos como `$World/Entities/Player`.
- `BaseLevel` resolve referências dinamicamente através de grupos (`get_tree().get_first_node_in_group("player")`) e métodos utilitários (`get_player()`, `get_actors_container()`, `get_props_container()`).

---

## 3. SCENE NAMING CONVENTION
`STATUS: IMPLEMENTED`

- **Diretórios e Arquivos**: Nomes estritamente em `snake_case` minúsculo.
  - Cenas de fases: `scenes/levels/map_1.tscn`, `map_2.tscn`, `map_3.tscn`, `map_4.tscn`, `scenes/levels/bonus_garage.tscn`.
  - Cenas de atores: `scenes/actors/player/player.tscn`, `scenes/actors/enemies/basic_enemy.tscn`, `scenes/actors/enemies/boss_alessandro.tscn`, `scenes/actors/npc.tscn`.
  - Cenas de props: `scenes/props/destructible_prop.tscn`, `scenes/props/destructible_games_box.tscn`, `scenes/props/bonus_car_orange.tscn`, `scenes/props/bonus_car_blue.tscn`.
  - Cenas de UI: `scenes/ui/title_screen.tscn`, `main_menu.tscn`, `character_select.tscn`, `loading_screen.tscn`, `prototype_hud.tscn`, `map_transition.tscn`.
  - Recursos de navegação: `scenes/levels/map_1_navpoly.tres` a `map_4_navpoly.tres`, `scenes/levels/bonus_garage_navpoly.tres`.
  - Scripts: `scripts/<dominio>/<nome_componente>.gd`.
- **Classes GDScript**: Declaração explícita de `class_name` apenas para tipos centrais ou tipagem estática (ex: `class_name DamageInfo`, `class_name BaseLevel`, `class_name BaseNPC`).

---

## 4. STATIC WORLD CONTRACT
`STATUS: IMPLEMENTED`

- **Definição**: Geometria física permanente e imutável que delimita o espaço caminhável do mapa (paredes perimetrais e limites do nível).
- **Localização Canônica**: Estritamente em `StaticWorld/WorldBoundaries` como corpos `StaticBody2D`.
- **Camadas Físicas**: `collision_layer = 2` (Mundo Sólido), `collision_mask = 1` (Atores).
- **Regras de Não-Interferência**:
  - `StaticWorld` é semanticamente e fisicamente separado de `Props` e de `Actors`.
  - Paredes e limites perimetrais NUNCA devem pertencer aos grupos `"props"` ou `"destructibles"`.
  - As mobílias internas e balcões são instanciados sob `World/Props/StaticProps`, nunca sob `StaticWorld/WorldBoundaries`.

---

## 5. DYNAMIC PROPS CONTRACT
`STATUS: IMPLEMENTED`

- **Definição**: Elementos de cenário que possuem presença física no mundo, podem receber dano, sofrer transições de estado, soltar itens ou quebrar (caixas, barris, lixeiras, barricadas, portas, máquinas de arcade).
- **Regra de Modelagem**: Qualquer elemento que mude de estado ou receba impacto NÃO pode ser modelado apenas como um colisor solto. Deve ser uma cena modular herdando de `DestructibleProp` (`scripts/props/destructible_prop.gd`).
- **Hierarquia Canônica de Nós**:
  ```text
  DestructibleProp (StaticBody2D, Layer 2, Mask 1, y_sort_enabled = true, grupos: "props", "destructibles", "destructible_props", "damageable")
  ├── Visual (Node2D, Y < 0 — suporta nós Intact e Broken)
  ├── CollisionShape2D (Base de colisão sólida no solo, Layer 2)
  ├── Hurtbox (Area2D receptora de dano: Layer 3 [bitmask 4], Mask 0, monitorable = true)
  │   ├── CollisionShape2D_Center (região central)
  │   ├── CollisionShape2D_Front (região frontal, opcional para veículos/props volumosos)
  │   └── CollisionShape2D_Rear (região traseira, opcional para veículos/props volumosos)
  ├── HealthComponent (Node desacoplado para HP e sinais de dano)
  ├── Effects (Node2D contendo nós CPUParticles2D e AudioStreamPlayer2D)
  │   ├── ImpactParticles (CPUParticles2D para faíscas/lascas no ponto atingido)
  │   ├── BreakParticles (CPUParticles2D para explosão/estilhaços iniciais)
  │   ├── SmokeParticles (CPUParticles2D procedural com GradientTexture2D radial)
  │   ├── ImpactSound (AudioStreamPlayer2D com pitch aleatório 0.92..1.08)
  │   └── BreakSound (AudioStreamPlayer2D para explosão/quebra arcade)
  └── NavigationIntegration (NavigationObstacle2D para desvio dinâmico sem rebake)
  ```
- **Localização de Impacto Espacial (Veículos e Props Grandes)**:
  - Implementa `get_impact_point(hitbox_global_pos: Vector2, attacker_facing: float) -> Vector2`.
  - Calcula a coordenada de contato na superfície exterior da forma geométrica mais próxima atingida (frente, traseira, teto ou saia lateral).
  - `DestructibleProp._play_impact_effect(impact_pos)` reposiciona dinamicamente `ImpactParticles` e `ImpactSound` nas coordenadas locais exatas do golpe.
  - O sistema de combate (`CombatFeedback.spawn_hit_spark`) instancia a faísca animada em pixel art HD e faíscas direcionais no mesmo ponto exato.
- **Sequência Canônica de Destruição e Fumaça**:
  - Disparada no evento em que a vida do prop atinge 0.
  - O visual comuta para a última textura de avaria (`damage_stage_textures[last]`).
  - Colisão sólida (`CollisionShape2D`) e formas de detecção (`Hurtbox`) são desativadas imediatamente e em modo deferred, liberando trânsito de atores.
  - Áudio de quebra/explosão (`BreakSound`) e estouro inicial (`BreakParticles`) são executados exatamente uma vez.
  - A fumaça procedural ascendente (`SmokeParticles`) é ativada continuamente sobre a carcaça.
  - A carcaça permanece visível no cenário indefinidamente, recusando novos golpes e novos sons.
- **Isolamento de Entidades**: Atores (`Player`, `Enemies`, `NPCs`) NUNCA podem ser instanciados dentro de contêineres de `Props`.

---

## 6. ACTOR CONTRACT
`STATUS: IMPLEMENTED`

- **Definição**: Toda entidade viva, móvel e animada que habita o mundo do jogo.
- **Estrutura Base**: Herdam de `CharacterBody2D`, com `y_sort_enabled = true`.
- **Ancoragem Espacial Obrigatória (Pés em `0, 0`)**:
  - A origem local `(0, 0)` representa o ponto exato de contato dos pés com o chão.
  - A representação gráfica (`Visual`) projeta-se estritamente para cima (`Y < 0`).
  - **Alinhamento de Chão para Poses Deitadas**: Sprites deitados (`death`, `fall_03`, `getup`) devem ter os pixels de contato tangenciando a base do canvas sem vazios verticais inferiores, assegurando que o corpo descanse diretamente sobre a linha $Y = 0$ e a sombra projetada.
  - O colisor físico de pés (`CollisionShape2D`) abrange apenas a base de contato no solo.
- **Camadas Físicas**: `collision_layer = 1` (Atores) e `collision_mask = 2` (Mundo Sólido e Mobílias). Atores não colidem fisicamente entre si para evitar travamento mútuo em corredores estreitos.
- **Localização Canônica**: Devem residir obrigatoriamente dentro de `World/Actors/` (`Player`, `Enemies` ou `NPCs`).

---

## 7. PLAYER CONTRACT
`STATUS: IMPLEMENTED`

- **Identidade e Cena**: `scenes/actors/player/player.tscn` (script: `scripts/actors/player_controller.gd`).
- **Grupos Canônicos**: Pertence estritamente aos grupos `"player"`, `"actors"` e `"damageable"`. Jamais pertence ao grupo `"enemies"`.
- **Atributos de Heróis (Distribuição Oficial = 8 Pontos)**:
  - **Guilherme**: Força 3, Velocidade 2, Técnica 3 (Equilibrado).
  - **Gabriel**: Força 1, Velocidade 4, Técnica 3 (Ágil e veloz, recuperação rápida).
  - **André**: Força 4, Velocidade 2, Técnica 2 (Tanque de alto impacto e forte knockback).
  - **Juliana**: Força 1, Velocidade 3, Técnica 4 (Especialista técnica, janela ampla de combos e cancelamentos).
- **Controles de Combate Arcade com Botão Único Principal**:
  - **Botão de Ataque Principal** (`attack` / `attack_punch` / `ui_accept`):
    - Mapeamento: Tecla `J`, Gamepad `JOY_BUTTON_X` (Botão X / Quadrado) e `JOY_BUTTON_RIGHT_SHOULDER` (RB / R1), e Botão Touch Punho.
    - Executa a sequência contextual de 4 golpes contínuos:
      `Passo 1 (Jab / Punch 1)` → `Passo 2 (Cruzado / Punch 2)` → `Passo 3 (Chute no Tronco / Kick)` → `Passo 4 (Finisher / Heavy)`.
    - O Finisher desfere impacto máximo e derruba o inimigo (`can_knockdown = true`). Utiliza animação `heavy` em 6 quadros (`heavy_01` a `heavy_06.png`) a 10.0 FPS, recovery calibrado em 0.58s e transição imediata para `idle` conectada via sinais `attack_ended` e `animation_finished`, impedindo travamento no último quadro.
    - Ciclo temporal formal de ataque no `MeleeAttack` (`Phase`): `STARTUP` (preparação visual sem hitbox ativa nem dano), `ACTIVE` (hitbox ativa com dano único estrito por alvo) e `RECOVERY` (hitbox desativada imediatamente). Sinais `attack_started` e `attack_ended` são emitidos estritamente uma única vez no início e na conclusão completa do ciclo.
    - Possui janela real de encadeamento (`combo_window`) escalonada pelo atributo Técnica e buffer de entrada (`_input_buffered`) durante startup/active que permite encadear golpes no início do recovery ou cancelando o recovery remanescente.
  - **Botão Exclusivo de Especial** (`attack_special` / `special`):
    - Mapeamento: Teclas `O` e `E`, Gamepad `JOY_BUTTON_Y` (Botão Y / Triângulo) e `JOY_BUTTON_B` (Botão B / Círculo), e Botão Touch Especial.
    - Dispara evento global de combate consumindo 100% da barra de Especial (sem subtrair vida do jogador, exigindo medidor completamente cheio).
    - Concede invulnerabilidade temporária durante a apresentação.
    - Exibe apresentação visual cinematográfica oficial de 2,50 segundos (`SpecialPresentation`, layer 120) orientada por dados (`HeroData`), cobrindo integralmente a viewport em qualquer proporção (`STRETCH_KEEP_ASPECT_COVERED`) com proporção preservada e sem poluição de texto na tela. A sequência possui 6 etapas rigorosamente sincronizadas (Abertura 0,35s, Construção de Energia 0,55s, Hold do Clímax 0,40s, Flash de Impacto 0,20s, Respiro 0,50s, Saída 0,50s), emitindo o sinal `impact_reached` estritamente aos 1,30s e `finished` aos 2,50s de forma idempotente.
    - Aplica dano global e queda obrigatória em todos os inimigos vivos do encontro exatamente aos 1,30s no sinal `impact_reached`, preservando NPCs civis.
  - **Botão de Salto / Voadora** (`jump` / `attack_aerial`):
    - Mapeamento: Tecla `Espaço`, Gamepad `JOY_BUTTON_A` (Botão A / Cruz), e Botão Touch Voadora.
    - Projeta o nó `Visual` no eixo Y (`Y < 0`). Ataque no ar dispara o golpe aéreo (`jump_atk`).
  - **Botão de Guarda** (`guard`):
    - Mapeamento: Tecla `K`, Gamepad `JOY_BUTTON_LEFT_SHOULDER` (LB / L1) e `JOY_BUTTON_LEFT_STICK` (L3), e Botão Touch Bloqueio. `H` permanece guarda apenas para personagens que não sejam Gabriel.
    - Reduz 70% do dano recebido, anula knockback e cancela transições de queda.
  - **Granada de Gabriel** (`throw_grenade`): Tecla `H` no Desktop e botão contextual no TouchControls; duas cargas por mapa; pavio de 2 s; dano em inimigos e props destrutíveis e dano autoinfligido quando Gabriel permanecer no raio.
  - **Métodos Públicos Legados Preservados**: `execute_punch()`, `execute_kick()`, `execute_heavy()`, `execute_aerial()`.
- **Reações Físicas do Jogador**:
  - `HURT`: Stagger com recuo físico e animação `hurt` ao receber golpes comuns.
  - `FALL`: Projeção ao solo e animação `fall` ao sofrer golpes pesados ou finalizadores.
  - `DOWNED`: Imobilização breve no chão com imunidade momentânea.
  - `GETUP`: Animação de levantamento `getup` e restauração de controle.
  - `DEAD`: Animação `death` ao atingir 0 de vida.

---

## 8. ENEMY CONTRACT
`STATUS: IMPLEMENTED`
- **Identidade e Cenas**: `basic_enemy.tscn` (Capangas comuns) e `boss_alessandro.tscn` (Chefe de Fase).
- **Grupos Canônicos**: Pertencem estritamente aos grupos `"enemies"`, `"actors"` e `"damageable"`.
- **Arquétipos Táticos de Inimigos (`Archetype`)**:
  - `GRUNT`: Capanga comum, aproximação padrão e resistência equilibrada.
  - `AGGRESSOR`: Avanço veloz (speed 175px/s), telegraph reduzido (0.18s) e alta pressão.
  - `TANK`: HP elevado (140 HP), resistência a knockback comum e imunidade a quedas normais.
  - `FLANKER`: Movimentação em raios abertos, ataques em pistas laterais e busca de brechas.
- **Máquina de Estados de IA (`EnemyAI`)**:
  - `IDLE` / `WAITING`: Aguarda oportunidade tática observando o jogador.
  - `FLANKING`: Move-se para o slot lateral atribuído pelo `CombatDirector`.
  - `ALIGNING_DEPTH`: Estágio 1 do combate 2.5D — alinha a profundidade Y com tolerância de 15 px.
  - `APPROACHING`: Estágio 2 do combate 2.5D — avança horizontalmente no eixo X até 70 px.
  - `TELEGRAPH`: Preparação visual do golpe (flash amarelado) com duração de 0.25s (0.20s no Chefe).
  - `ATTACKING`: Janela ativa de dano com hitbox monitorando a hurtbox do jogador.
  - `RECOVERY`: Recuo pós-golpe (50 px em 0.40s nos capangas; 35 px em 0.35s no chefe).
  - `HURT`: Atordoamento ao receber dano (0.22s nos capangas; 0.18s no chefe) seguido de cooldown protetivo (`post_hurt_cooldown = 0.40s`).
  - `FALL`: Projeção ao solo impulsionada por knockback ao receber finalizadores ou golpes especiais.
  - `DOWNED`: Caído no chão temporariamente imobilizado (0.35s).
  - `GETUP`: Retorno gradual ao solo e levantamento (0.28s) antes de voltar para `FLANKING`.
  - `DEAD`: Derrota com desligamento imediato de colisores físicos e Hurtbox, aviso ao `CombatDirector`, emissão de poeira (`CombatFeedback.spawn_dust`) e sequência canônica arcade de piscar (`modulate:a`) por 1.2s antes de sumir com `queue_free()`, preparando o fluxo limpo de respawn.
- **Resistência de Chefes**:
  - `BossAlessandro` possui poise arcade: não sofre queda em golpes normais, apenas em Golpes Especiais globais.
- **Prevenção de Starvation e Retenção**: `chase_timeout_seconds` (3.5s em capangas; 4.0s no chefe) força o inimigo a liberar o token caso não consiga desferir o golpe a tempo.

---

## 9. NPC CONTRACT
`STATUS: IMPLEMENTED`

- **Identidade e Cena**: `scenes/actors/npc.tscn` (script: `scripts/actors/npc.gd`).
- **Grupos Canônicos**: Pertence a `"actors"`, `"npcs"` e `"damageable"`. Jamais pertence a `"enemies"`.
- **Isolamento Absoluto de Combate**:
  - O `CombatDirector` REJEITA categoricamente qualquer registro de nós no grupo `"npcs"`.
  - A presença ou sobrevivência de civis na cena não interfere na contabilidade de vitória de encontros.
  - Não possuem `MeleeAttack` ativo nem executam ataques contra o jogador ou inimigos.
  - São imunes aos danos globais do Golpe Especial do jogador.
- **Máquina de Estados de NPCs (`NPCState`)**:
  - `IDLE`: Parado observando o ambiente.
  - `WANDER`: Perambulação suave ao redor do ponto de origem.
  - `MOVE_TO`: Deslocamento até coordenada específica via `move_to(target_pos)`.
  - `WAIT`: Pausa temporizada via `wait(duration)`.
  - `FLEE`: Fuga em alta velocidade para longe de ameaças (`flee_from(threat_pos)`).
  - `EVENT`: Comportamento delegado a scripts narrativos externos.
  - `DISABLED`: Física e processamento desativados sem remover o nó da árvore.
- **Throttling de Pathfinding**: Navegação via `NavigationAgent2D` com intervalo mínimo obrigatório de `PATHFIND_MIN_INTERVAL = 0.25s`, prevenindo sobrecarga de CPU por spam de rotas.
- **NPC Especial Sérgio (`SergioNPC` — Fase 1-1 / `map_1.tscn`)**:
  - **Identidade e Cena**: `scenes/actors/sergio_npc.tscn` (script: `scripts/actors/sergio_npc.gd`).
  - **Sprite e Animação de Caminhada**: `AnimatedSprite2D` em `Visual` animado em 4 quadros (`assets/sprites/characters/sergio/walk_sergio.webp` via `scenes/actors/sergio_walk_frames.tres`, `scale = Vector2(0.28, 0.28)` com pés estritamente em `(0, 0)`, sombra e colisor na base).
  - **Patrulha Acelerada**: Percorre ativamente todos os setores da malha navegável (`NavigationRegion2D` / `map_1_navpoly.tres`) com `run_speed = 230.0 px/s` e circuito contínuo de 9 waypoints.
  - **Balões de Conversa Dinâmicos (`assets/ui/hud/molduras_conversa/`)**: Falas dentro de balões adaptados proporcionalmente ao comprimento da frase (`balao1.png` a `balao8.png`), com fundo sólido, contorno preto e tipografia arcade (`arcade_bold.ttf`).
  - **Ciclo de Frases Alternadas**: Alterna ciclicamente enquanto corre pelo mapa:
    1. *"Socorro, minha locadora foi invadida. Me ajudem"* (`balao3.png`)
    2. *"Minha mulher está grávida, nos ajude"* (`balao7.png`)
    3. *"Minha veia está entupida, acho que vou infartar"* (`balao3.png`)
    - Reação a dano: *"SOCORRO!! NÃO ME BATA, MINHA LOCADORA FOI INVASÃO!"* (`balao4.png`).
  - **Orientação de Leitura**: Orientação visual travada (`speech_bubble.scale.x = 1.0`), garantindo zero espelhamento do texto ou do balão quando o ator vira para a esquerda.

---

## 10. COMBAT CONTRACT
`STATUS: IMPLEMENTED`

- **Orquestrador Central**: `CombatDirector` (`scripts/combat/combat_director.gd`), nó único no grupo `"combat_director"`.
- **Regulamento de Tokens Ofensivos 2.5D**:
  - `max_attack_tokens = 2`: No máximo 2 inimigos podem perseguir o jogador simultaneamente com intenção ofensiva.
  - `max_simultaneous_active_enemy_attacks = 1`: No máximo 1 janela ativa de impacto pode atingir o jogador no mesmo instante, eliminando dano sobreposto injusto.
  - `token_timeout_seconds = 4.0s`: Revoga tokens detidos ociosamente sem ataque desferido.
- **Perfis de Dificuldade por Mapa (`EncounterDifficultyProfile`)**:
  - **Mapa 1 (Ensino)**: 1 token ofensivo, ritmo compassado, telegraph integral, composição 100% Grunts.
  - **Mapa 2 (Pressão)**: 2 tokens ofensivos, introdução de Flankers e pistas laterais Y.
  - **Mapa 3 (Desafio)**: 2 tokens ofensivos, telegraph mais rápido, introdução de Aggressors e reforços dinâmicos.
  - **Mapa 4 (Maestria)**: 2 tokens ofensivos, composição complexa (Tanks + Aggressors + Flankers) e clímax com o Chefe Alessandro.
- **Sistema Reutilizável de Feedback Audiovisual (`CombatFeedback`)**:
  - **Hitstop Local Consistente**:
    - Pausa estritamente local de física e visual aplicada aos atores envolvidos no impacto (`attacker` e `victim`) via `CombatFeedback.apply_hitstop(attacker, victim, duration)`.
    - **Proibição Absoluta de `get_tree().paused`**: É vedado congelar a árvore global de nós (`SceneTree`), assegurando que timers globais, HUD, fluxo de interface e entrada de comandos continuem 100% responsivos.
    - **Congelamento Visual Preciso**: O `AnimatedSprite2D` dos combatentes afetados tem sua velocidade travada em `speed_scale = 0.0` no frame exato de contato, retomando seu valor original pré-hitstop (geralmente `1.0`) assim que o timer local do ator zera.
    - **Preservação da Janela Ativa (`MeleeAttack`)**: Durante o hitstop do atacante (`_hitstop_timer > 0.0`), a contagem regressiva da fase (`_phase_timer`) é congelada, impedindo o consumo prematuro da janela de dano enquanto o sprite está parado.
    - **Resiliência a Golpes Sobrepostos**: Acertos rápidos sucessivos estendem o timer (`max(_hitstop_timer, new_duration)`) sem resetar prematuramente a animação nem deixar atores permanentemente travados.
    - **Tratamento de Morte e Cancelamento**: Caso o ator seja derrotado (`_on_died()`) ou o ataque seja cancelado (`cancel_attack()`), o timer de hitstop é zerado imediatamente e o `speed_scale` é restaurado para evitar congelamentos pós-morte.
  - **Screen Shake Concorrente Amortecido**:
    - Tremor de câmera acionado estritamente em golpes pesados (`heavy`), finalizadores (`finisher`), especiais (`special`) e respawn arcade.
    - **Imunidade a Conflito de Tweens**: O offset de repouso original é cacheado de forma canônica (`_base_camera_offset`). Tremores concorrentes interrompem o tween anterior sem acumular desvios nem deixar offset residual na câmera.
  - **Sequência Audiovisual Coerente**:
    - Após um acerto confirmado, a leitura visual obedece estritamente ao encadeamento: `pose de contato → hitstop local → faísca/partículas no ponto de impacto → reação do alvo/knockback → recuperação`.
    - **Isolamento de Whiff**: Golpes desferidos sem atingir alvos válidos jamais emitem faíscas nem acionam tremor de câmera.
    - **Knockback Direcional Consistente**: A direção da força de recuo/queda deriva primariamente do vetor de impacto do golpe (`DamageInfo.direction`) e da posição do atacante, garantindo que o alvo seja projetado no sentido do golpe desferido.
  - **Regra Definitiva de Posicionamento e Região de Impacto**:
    - O efeito visual de impacto (faíscas `AnimatedHitSpark` e partículas `CPUParticles2D`) DEVE corresponder à região anatômica efetivamente atingida pelo golpe. O tronco não é a posição canônica universal; é apenas uma das regiões possíveis.
    - **Diferença entre Validação de Dano e Localização Visual**:
      - `Hurtbox` (Area2D na Layer 3, Mask 0): autoridade física receptora de dano. Valida o recebimento do ataque junto ao `HealthComponent`.
      - `ImpactZones`: componente e marcadores espaciais que identificam a região anatômica (`head`, `upper_torso`, `lower_torso`, `legs`) e fornecem a referência espacial exata para os efeitos visuais, sem duplicar a aplicação de dano.
    - **Hierarquia de Prioridade para a Posição do Impacto**:
      1. Ponto de contato real (centro da interseção geométrica entre a hitbox do ataque e a região atingida).
      2. Marcador espacial dedicado da região (`Head`, `UpperTorso`, `LowerTorso`, `Legs`).
      3. Centro espacial calibrado da região anatômica identificada.
      4. Centro da `Hurtbox` geral (apenas fallback).
      5. Posição proporcional baseada nas dimensões reais do personagem (último recurso). Deslocamentos fixos como `Vector2(0, -85)` possuem caráter estrito de fallback e foram removidos como método universal.
    - **Tratamento Específico do Jogador de Magic (`BasicEnemy`)**: Dimensões, proporções e escala nativa de execução (`scale = Vector2(0.42, 0.42)`, `position = Vector2(0, -91)`, altura total ~165px) permanecem estritamente preservadas. As 4 zonas são calibradas para seu sprite real: `head` ([-170, -125]), `upper_torso` ([-125, -85]), `lower_torso` ([-85, -45]), `legs` ([-45, 0]).
    - **Padronização dos Demais Inimigos (220×300)**: Heróis e capangas em canvas 220×300 utilizam escala 0.80 e altura ~200-210px: `head` ([-210, -155]), `upper_torso` ([-155, -105]), `lower_torso` ([-105, -55]), `legs` ([-55, 0]). Chefe Alessandro (250×330): `head` ([-195, -145]), `upper_torso` ([-145, -95]), `lower_torso` ([-95, -45]), `legs` ([-45, 0]).
    - **Mapeamento Anatômico dos Golpes**:
      - Jab (`punch_1`): Cabeça e tórax superior (`head`, `upper_torso`).
      - Cross (`punch_2`): Tórax superior e cabeça (`upper_torso`, `head`).
      - Kick (`kick_3`): Tronco inferior e cintura (`lower_torso`).
      - Finisher (`finisher_4`): Tórax superior e cabeça (`upper_torso`, `head`), golpe pesado com knockdown.
      - Jump kick: Cabeça e tórax superior (`head`, `upper_torso`).
      - Especial: Área global resolvendo a região anatômica de cada alvo atingido.
    - **Simetria Horizontal e Calibração de Offset de VFX de Impacto**:
      - **Cálculo de Contato Bidirecional Relativo**: A coordenada horizontal `pos_x` do impacto é calculada avaliando a posição geométrica real do atacante em relação à vítima (`attacker_pos.x < target_pos.x`), garantindo que o impacto apareça invariavelmente na face de contato da vítima voltada para o atacante (`base_x - inset` se atacante à esquerda, `base_x + inset` se atacante à direita), funcionando com total simetria nos dois sentidos (Jogador -> Inimigo e Inimigo -> Jogador).
      - **Compensação Dinâmica de Espelhamento de Offset**: Em `CombatFeedback.gd`, o offset local é rigorosamente multiplicado pela direção horizontal (`visual_offset = Vector2(visual_offset.x * facing_sign, visual_offset.y)`), eliminando o desvio espúrio que projetava efeitos para fora do alvo ou próximos ao personagem atacante quando `scale.x` era negativo.
      - **Parametrização Anatômica dos Golpes Inimigos**: Tanto inimigos comuns (`enemy_ai.gd`) quanto o Chefe Alessandro (`boss_alessandro.gd`) configuram dinamicamente `impact_profile`, `preferred_regions` e `hitbox_offset_y` em cada tipo de golpe (`punch` alto [-125px / -135px], `kick` baixo [-70px / -75px], `heavy`/`combo` [-120px / -130px] e `jump_atk` [-150px]), garantindo que golpes recebidos pelo herói respeitem com exatidão anatômica a região atingida.
      - **Efeito Piloto PixelFX (`punch`)**: O perfil de impacto `punch` utiliza o efeito oficial PixelFX `blunt_hit` (`scenes/vfx/hit_effects_frames.tres` com spritesheet `assets/sprites/Efeitos/pixelfx/blunt_hit.png`, 28 frames em 30 FPS, canvas 128×88). Possui compensação local de offset em `Vector2(0.0, -6.0)` (alinhamento preciso do centro da explosão com `pos`), escala 1.05x, rotação nula para queda vertical natural dos estilhaços e ciclo de vida gerenciado via `animation_finished` com safety timer dinâmico.
      - **Adoção e Integração de Novos Efeitos PixelFX para Golpes Complementares**:
        - `kick` (chute e voadora): Integrado oficialmente o efeito PixelFX `hit_spark` (`scenes/vfx/hit_effects_frames.tres` com spritesheet `assets/sprites/Efeitos/pixelfx/hit-spark.png`, 16 frames em 30 FPS, canvas 136×80, duração 0,53s). Núcleo central perfeitamente simétrico `(68, 40)` com `visual_offset = Vector2.ZERO`, entregando flare em cruz afiado e cone direcional de estilhaços no sentido da perna.
        - `finisher`/`heavy` (golpe pesado e knockdown): Integrado oficialmente o efeito PixelFX `crit_hit` (`scenes/vfx/hit_effects_frames.tres` com spritesheet `assets/sprites/Efeitos/pixelfx/crit-hit.png`, 28 frames em 30 FPS, canvas 216×136, duração 0,93s). Núcleo central simétrico `(108, 68)` com `visual_offset = Vector2.ZERO`, entregando explosão estelar angular de alto impacto ("jagged starburst") com anéis de choque expansivos e chuva de fragmentos em cascata que maximizam o feedback tátil de derrubada.
        - `special` (golpe especial): Preservado `impactoazul` (`assets/sprites/Efeitos/impactoazul*.png`, escala 0.95x, offset compensado `Vector2(46 * facing_sign, 27)`), pois sua assinatura visual retrô azul mística é superior e indispensável à narrativa visual do Herói Guilherme (efeitos PixelFX de energia possuem leitura sci-fi/arcana destoante).
    - **Garantia de Dano Único e Isolamento de Whiff**: Um ataque que intersecta múltiplas regiões do mesmo alvo aplica dano estritamente uma única vez (`hit_targets.append(target_actor)`). Ataques desferidos no ar sem interceptação de alvo (Whiff) não instanciam faíscas ou partículas.
    - **Suíte de Validação**: `tests/test_combat_impact_positioning.gd` (9 cenários mandatórios de posicionamento, bidirecionalidade e zonas) e `tests/anatomical_combat_impact_test.gd` (52 cenários anatômicos e de combate).
  - **Ponto de Integração de Áudio de Combate**: Método desacoplado `CombatFeedback.play_impact_sound()` pronto para rotear efeitos sonoros conforme perfis (`punch`, `kick`, `finisher`, `special`) quando os recursos de áudio forem adicionados ao repositório.
- **Vitória do Encontro (`encounter_cleared`)**:
  - Ocorre estritamente quando `alive_enemies.is_empty()` **E** `pending_spawns_count == 0` **E** não houver chefe configurado pendente de spawn.

- **Balanceamento Arcade e Economia de Combate (FASE P6)**:
  - **Economia do Especial**: Taxa de carregamento calibrada em 3.5% por acerto (`SPECIAL_CHARGE_PER_HIT`), permitindo ao jogador carregar 1 barra de especial completa a cada ~28 acertos, perfeitamente compatível com a densidade de inimigos de cada seção. O especial consome 100% da barra sem consumir vida do herói.
  - **Cadência e Dano de Combo do Herói**: O combo canônico de 4 golpes causa 80.0 de dano base acumulado (Jab: 10, Cross: 15, Hook: 20, Finisher: 35 com knockdown), eliminando 1 Grunt padrão no Mapa 1 com 1 combo limpo.
  - **Curva de Dificuldade dos Mapas (1 a 4)**:
    - *Mapa 1 (A Locadora)*: 1 token ofensivo, Grunts (80 HP, 10 DMG). Ensino de mecânicas e leitura limpa.
    - *Mapa 2 (Balcão da Locadora)*: 2 tokens ofensivos, Flankers ativos e 1 onda de reforço fora da tela (1.15 HP, 1.10 DMG).
    - *Mapa 3 (O Beco de Entrada)*: 2 tokens ofensivos, Aggressors velozes (1.30 HP, 1.25 DMG).
    - *Mapa 4 (O Beco Final)*: 2 tokens ofensivos, Tanks com super armor e Chefe Alessandro (1.40 HP, 1.25 DMG, com telegraph mantido acima de 0.20s para reação humana justa).
  - **Mecânica Universal de Continue / Respawn Arcade & Game Over**:
    - Nova partida inicia com 1 ficha de continue (`current_continues = 1`).
    - Respawn com queda arcade dos céus, 100% HP restaurado, 50% de especial inicial, tremor de tela, queda de inimigos ao solo e 2.0s de invulnerabilidade com piscar visual.
    - Blindagem contra acionamento indevido de Game Over durante o respawn via flag atômica `is_respawning`.
    - Ao esgotar as fichas e ocorrer a morte definitiva, a tela de Game Over exibe a imagem `game_over.webp` com efeito suave de fade in por ~5 segundos.
    - O comando `[R]` para reiniciar a fase é estritamente bloqueado durante o fade in, sendo liberado apenas após os 5 segundos completos de transição.
    - Ao reiniciar pelo Game Over, o jogador retorna ao início do mapa exato em que morreu (ex: morte no Map 3 retorna ao início do Map 3, como se tivesse acabado de entrar nele a partir do mapa anterior), com HP restaurado a 100%, mas com a contagem de continues ZERADA (current_continues = 0, não herdando fichas prévias). No Desktop o reinício pode ser feito com [R], clique do mouse ou saindo com [Esc]. No Mobile, o reinício pode ser feito tocando em qualquer lugar da tela ou pelos botões dedicados do dock ('TENTAR NOVAMENTE' e 'SAIR DO JOGO'), ocultando os controles virtuais de toque durante a tela de Game Over.
  - **Sequência de Morte e Fade dos Inimigos**: O shader de `palette_swap` modula canal alpha e cor (`tex_color.a * COLOR.a` e `tex_color * COLOR`), assegurando que em todos os mapas e para todas as paletas de cores, os inimigos derrotados apresentem a sequência de piscar 4 vezes e desaparecer suavemente do cenário antes do despawn.

---

## 11. DAMAGE CONTRACT
`STATUS: IMPLEMENTED`

- **Fluxo Universal de Dano**:
  ```text
  Atacante (Player, Inimigo, Perigo Ambiental)
          ↓
     DamageInfo (amount, attacker, direction, damage_type, knockback_force, hitstun, can_destroy_props, can_knockdown, hitstop_duration, impact_profile)
          ↓
     Damageable (Grupo "damageable")
          ↓
     Receptor (HealthComponent / Actor / DestructibleProp)
  ```
- **Divisão de Responsabilidade**:
  - **Atacante**: Constrói e emite o payload imutável `DamageInfo`. Desconhece a classe concreta do alvo.
  - **Receptor**: Autoridade soberana. Decide se aceita o dano, se aplica guarda/mitigação, se consome vida via `HealthComponent`, se toca animação de ferimento, se cai ao solo (`can_knockdown`), se quebra ou se ignora.
- **Contrato de Interface**: Toda entidade receptora deve implementar:
  ```gdscript
  func take_damage(damage_input: Variant) -> bool
  ```
  aceitando tanto `float` numérico quanto objeto estruturado `DamageInfo`.


---

## 12. DESTRUCTIBLE CONTRACT
`STATUS: IMPLEMENTED`

- **Ciclo de Vida Tipado (`PropState`)**:
  | Estado | Colisor Físico | Hurtbox | Avoidance | Visual | Comportamento de Dano |
  |---|---|---|---|---|---|
  | `ACTIVE` | Ativo (Layer 2) | Monitorable | Ativo | Íntegro | Aceita dano normalmente |
  | `DAMAGED` | Ativo (Layer 2) | Monitorable | Ativo | Avaria / Flash | Aceita novos danos |
  | `DESTROYING` | Transição | Transição | Desativado | Inicia quebra / som | Recusa novos danos |
  | `DESTROYED` | Disabled (`deferred`) | `monitorable = false` | Inativo | Quebrado / Oculto | Recusa qualquer dano (`take_damage` retorna false) |
- **Performance de Navegação (Sem Rebuild Global)**:
  - É expressamente proibido chamar `NavigationRegion2D.bake_navigation_polygon()` ao destruir props.
  - A liberação de passagem é instantânea via `nav_obstacle.avoidance_enabled = false` e `collision_shape.set_deferred("disabled", true)`.
- **Idempotência**: Chamadas repetidas a `destroy_prop()` são seguras e não duplicam drops nem emitem sinais espúrios.
- **Padronização Obrigatória de Drops**: Qualquer prop destrutível que instancie itens ao ser quebrado (`drops_item = true`) DEVE instanciar pickups compatíveis com a arquitetura canônica da **Seção 35 (Arquitetura Canônica de Itens Dropados e Pickups 2.5D)**.

---

## 13. NAVIGATION CONTRACT
`STATUS: IMPLEMENTED`

- **Malha Canônica Convexa**: Cada mapa possui um recurso `map_X_navpoly.tres` associado a um nó `NavigationRegion2D`, contornado pelas mobílias estáticas.
- **Navegação Híbrida 2.5D**:
  - Antes de acionar pathfinding, os atores verificam linha de visada direta via raycast contra a Layer 2 (`_has_obstacle_between()`).
  - **Sem Obstrução**: Movimentação direta vetorial (resposta ágil de fliperama).
  - **Com Obstrução**: Rota calculada via `NavigationAgent2D.get_next_path_position()`.
- **Avoidance RVO Local**: `avoidance_enabled = true` em todos os agentes, com processamento via `velocity_computed` para evitar congestionamentos.

---

## 14. SPAWN CONTRACT
`STATUS: IMPLEMENTED`

- **Separação Semântica**: Distinção clara entre entidades pré-posicionadas e entidades instanciadas dinamicamente durante a partida.
- **Componentes**:
  - `SpawnPoint` (`Marker2D`, script: `spawn_point.gd`, grupo `"spawn_points"`): Define coordenadas físicas válidas no chão, ID único e enum `SpawnType` (`ENEMY`, `NPC`, `REINFORCEMENT`, `EVENT`, `BOSS`).
  - `SpawnDirector` (`Node`, script: `spawn_director.gd`, grupo `"spawn_director"`): Gerencia pontos e instancia entidades em runtime.
- **Integração com CombatDirector**:
  - Tipos `ENEMY`, `REINFORCEMENT` e `BOSS` registram-se automaticamente no `CombatDirector` e atualizam `pending_spawns_count`.
  - Tipos `NPC` são direcionados para o contêiner `World/Actors/NPCs` com isolamento total de combate.

- **Regras de Ondas de Reforço e Spawns Fora da Tela (FASE P5)**:
  - **Gatilho de Onda**: Disparado em `BaseLevel._on_enemy_defeated()` sob condição testável (`alive_enemies.size() <= reinforcement_trigger_enemy_count`).
  - **Contagem e Blindagem Imediata de Saída**: Antes de iniciar o timer do encontro (`reinforcement_delay_seconds`), o `BaseLevel` invoca imediatamente `combat_director.add_pending_spawns(reinforcement_count)`. A saída (`ExitArea`) e o indicador `SIGA →` permanecem rigorosamente travados enquanto `pending_spawns_count > 0`, mesmo que todos os inimigos da onda inicial tenham sido derrotados durante o delay.
  - **Geometria de Entrada Fora da Tela (World Rect)**: As coordenadas dos reforços são calculadas dinamicamente em coordenadas de mundo fora do retângulo visível da `Camera2D` (`get_offscreen_spawn_position()`) com margem de segurança (70px a 150px) e restritas aos limites caminháveis do cenário. Se a câmera estiver encostada no limite direito do mapa, a posição inverte automaticamente para fora da tela à esquerda. Múltiplos reforços recebem separação no eixo $Y$ para evitar sobreposição imediata.
  - **Entrada Legível e Abordagem Justa**: Reforços entram obrigatoriamente no estado `FLANKING` (caminhando em aproximação), garantindo que nenhum inimigo golpeie o jogador instantaneamente ao cruzar a borda da tela sem preparação prévia.
  - **Variedade Visual por Arquétipos**: Através de `reinforcement_archetypes`, cada reforço recebe seu perfil tático (ex: `AGGRESSOR`, `FLANKER`), herdando a variação automática de paleta de cores (vermelho, verde, roxo) estabelecida na FASE 4.
  - **Idempotência e Resiliência de Ciclo de Vida**:
    - Disparos múltiplos de eventos de derrota jamais duplicam a cota agendada da onda.
    - Em caso de transição de mapa, morte definitiva do herói ou limpeza da árvore (`_exit_tree()`), timers e contadores pendentes são cancelados e zerados com segurança via `_clear_pending_reinforcements()`.

- **Guia de Replicação para o Mapa 3 (O Beco de Entrada)**:
  - **Passo 1**: Abrir a cena `scenes/levels/map_3.tscn` no editor ou inspecionar suas propriedades de nó raiz.
  - **Passo 2**: No nó raiz `Map3`, configurar as propriedades do grupo `Ondas de Reforço (P5)`:
    - `reinforcement_waves_enabled = true`
    - `reinforcement_trigger_enemy_count = 1`
    - `reinforcement_delay_seconds = 2.0`
    - `reinforcement_count = 2`
    - `reinforcement_archetypes = [1, 3]` (Garante entrada de 1 Aggressor vermelho e 1 Flanker verde)
  - **Passo 3**: O Mapa 3 já possui contêiner `SpawnPoints` (com `SpawnPoint_Reinforce` em $X=1580, Y=640$), nó `SpawnDirector`, câmera e limites caminháveis calibrados. O `BaseLevel` orquestrará a onda automaticamente sem exigir scripts ou nós adicionais.

---

## 15. EVENT CONTRACT
`STATUS: IMPLEMENTED`

- **Foreground Isolado**: Camada `Foreground` (`z_index = 10`) sobrepõe visualmente atores e cenário sem interferir em colisões ou navegação.
- **Triggers Desacoplados (`LevelEventTrigger`)**:
  - Monitora entrada de corpos (`body_entered` na Layer 1), acionamentos manuais ou sinais de objetos (ex: destruição de prop via `bind_to_destructible()`).
- **Orquestrador de Sequências (`LevelEventDirector`)**:
  - Encadeia eventos complexos (ex: entrada de NPC, tranca de portas, spawn de ondas) sem poluir `BaseLevel.gd`.

---

## 16. DIALOGUE/TEXT CONTRACT
`STATUS: IMPLEMENTED`

- **Diretor de Diálogos (`DialogueDirector`)**:
  - Gerencia filas de mensagens assíncronas com sinais `message_started(speaker, text)` e `message_completed()`.
  - Suporta avanço automático por timer ou avanço manual pelo jogador (`advance_message()`).
  - Totalmente desacoplado do combate: anúncios, falas de chefes ou avisos narrativos não interrompem o loop de física do jogo.

- **Padrão Canônico de Caixa de Diálogo e Inspeção de Itens (`StandardDialogueBox`)**:
  `STATUS: IMPLEMENTED`
  - *Arquitetura de Containers e Moldura Oficial*: Toda caixa de diálogo in-game, balão de fala ou janela de inspeção de itens coletados do chão DEVE utilizar a estrutura `MarginContainer` e `PanelContainer` com `StyleBoxTexture` baseado na textura oficial `res://assets/ui/hud/dialog_frame_9patch.png`, com margens 9-patch de 14px em todos os quatro cantos (`texture_margin_left/top/right/bottom = 14`).
  - *Avatar em Pixel Art HD*: Exibição de face do orador (`portrait_gabriel.png` ou ícone do item) através de `TextureRect` com `texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST` e `stretch_mode = STRETCH_KEEP_ASPECT_CENTERED`, preservando rigorosamente a nitidez e a resolução nativa do Pixel Art HD sem anti-aliasing borrado. Dimensões: 110×110px no Desktop e 72×72px no Mobile.
  - *Tipografia e LabelSettings Unificados*: Proibido criar formatação avulsa em Labels. Todas as caixas devem instanciar `LabelSettings` canônicos com a fonte `res://assets/fonts/arcade_bold.ttf`:
    - **Orador (Speaker)**: 32px no desktop / 26px no mobile, cor Ouro Arcade `Color(0.94, 0.75, 0.39, 1.0)`, contorno de 4px no desktop / 3px no mobile `Color(0.04, 0.035, 0.045, 1.0)`, sombra projetada preta com offset `Vector2(2, 2)`. Proibido uso de `clip_text = true` que cause colapso de altura para 0px em containers VBox.
    - **Fala / Conteúdo (Dialogue)**: 30px no desktop / 24px no mobile, cor Creme `Color(0.96, 0.95, 0.90, 1.0)`, contorno de 3px no desktop / 2px no mobile `Color(0.035, 0.035, 0.045, 1.0)`, sombra preta com offset `Vector2(2, 2)`, entrelinha fixa de 8px (desktop) / 6px (mobile) e quebra automática de linha inteligente (`AUTOWRAP_WORD_SMART`). Nunca utilizar `clip_text = true` no texto de fala para não ocultar frases por medição preliminar de layout.
    - **Avisos / Rodapé (Prompt)**:
      - *Desktop*: 20px, texto `"TOQUE OU PRESSIONE ENTER PARA CONTINUAR"`, cor prateada/azulada `Color(0.78, 0.81, 0.87, 1.0)`.
      - *Mobile*: Flecha indicativa arcade `"►"` (`#FFEAB0`, 22px) posicionada no canto inferior direito, sem moldura retangular pesada, sinalizando intuitivamente avanço por toque em qualquer ponto da tela/diálogo (*Touch-Anywhere-to-Advance* via `mouse_filter = MOUSE_FILTER_PASS`).
  - *Margens de Segurança Anti-Estouro das Cantoneiras Douradas (┌, └, ┐, ┘)*:
    - *Desktop*: Margens de 18px laterais, 12px superior e 10px inferior.
    - *Mobile*: Margens ampliadas de 22px laterais, 10px superior e 8px inferior, garantindo recuo seguro para que o nome do orador e o corpo da fala nunca sobreponham as cantoneiras desenhadas na textura 9-patch.
  - *Efeito Máquina de Escrever (Typewriter Effect)*: Toda fala deve exibir o texto progressivamente a uma velocidade uniforme de 40 caracteres por segundo (`StandardDialogueBox.TYPEWRITER_SPEED_CPS`).
    - *Skip Imediato em Diálogos Interativos*: Se o jogador pressionar qualquer tecla de confirmação ([Enter], [Espaço], [A] do Gamepad) ou tocar na tela durante a digitação, o efeito é cancelado instantaneamente (`visible_characters = -1`), revelando a frase inteira de uma só vez. **Exceção obrigatória:** em interlúdios cinematográficos de transição entre mapas, o Typewriter não pode ser acelerado nem pulado por input; o texto termina automaticamente e permanece visível conforme o contrato da Seção 36.
    - *Avanço / Fechamento*: O próximo comando de confirmação após o término da digitação fecha o diálogo ou avança para o próximo bloco de texto.
  - *Camada Z-Index e CanvasLayer*: As interfaces de diálogo e inspeção devem residir em `CanvasLayer` com `layer = 125` (ou z-index 100+ no mundo), garantindo prioridade visual absoluta sobre o Y-sort e todos os atores/props 2.5D do cenário de Vila Prudente.
  - *Inspeção Sem Tela Preta (Dimming Translúcido)*: Coleta de cartas mágicas ou itens dropados de caixas destroçadas congelam a partida com `get_tree().paused = true`, utilizam fundo translúcido `Color(0.012, 0.015, 0.028, 0.86)` mantendo o cenário e iluminação visíveis ao fundo, e exibem a arte ampliada central com pop-in fluído (`scale` de 0.08 a 1.0 via `TRANS_BACK`). Proibido fade para tela preta durante inspeção in-game.
  - *Área Segura e Desobstrução da Arte*:
    - *Desktop*: Caixa de diálogo ocupa a base inferior a partir de 67% (`anchor_top = 0.67`).
    - *Mobile*: Caixa de diálogo compacta posicionada a partir de 78% (`anchor_top = 0.78`), liberando aproximadamente 78% da tela para visualização nítida do cenário e das artes/cartas ampliadas, evitando sobreposição destrutiva com a ilustração.
  - *Diretriz de Geração de Imagens*: É terminantemente proibido ficar gerando imagens avulsas por IA desnecessariamente. Deve-se reaproveitar rigorosamente a biblioteca oficial de assets Pixel Art HD existente em `assets/sprites/` e `assets/ui/`.
  - *Regra Obrigatória para Diálogos Iniciais de Todos os Mapas*: Sempre que um mapa iniciar um diálogo de abertura (`NarrativeDirector`), deve seguir rigorosamente o padrão `StandardDialogueBox` (`create_speaker_settings`: 32px desktop / 36px mobile; `create_dialogue_settings`: 30px desktop / 34px mobile, `line_spacing = 8`; `anchor_top = 0.67` desktop / `0.78` mobile). É proibido sobrescrever ou reduzir manualmente `font_size` do texto de diálogo em scripts de mapas específicos (como `narrative_director_stage3_entry.gd`).
  - *Regra Obrigatória para Balões de Fala In-World de Inimigos (`EnemyAI.show_speech_bubble`)*: Todo balão de diálogo exibido sobre inimigos em cena (cutscenes ou combate) deve utilizar os métodos padronizados `show_speech_bubble(dialogue_text, duration)` e `clear_speech_bubble()` de `EnemyAI` (`scripts/actors/enemy_ai.gd`), mantendo o padrão visual unificado dos pregadores do Map 9 (fundo `Color(0.97, 0.94, 0.84, 0.96)`, borda `Color(0.14, 0.12, 0.18, 1.0)` 3px, raio 12px, fonte `arcade_bold.ttf` 20px, texto `Color(0.12, 0.08, 0.06, 1.0)`). Proibido criar estilos avulsos de balão por subclasse de inimigo.

- **Sistema Declarativo de Narrativa Cinemática (`StoryEvent`, `StorySequence`, `NarrativeDirector`)**:
  - **Padrão Oficial de Apresentação Arcade (Neo-16-bit Urbano)**:
    - *Referência Visual Obrigatória*: Baseado na composição canônica de `assets/backgrounds/referencia_introducao.webp`.
    - *Enquadramento e Área Segura*: O palco de arte (`ArtStage`) ocupa os 74% superiores da tela com modo `STRETCH_KEEP_ASPECT_CENTERED` e `TEXTURE_FILTER_NEAREST`. As imagens mantêm 100% da proporção original sem corte de personagens nas bordas. Camada de fundo ambiente (`AmbientBackground`) preenche aspectos de tela variáveis sem barras vazias. A moldura inferior nunca encobre rostos, mãos, pés ou silhuetas essenciais.
    - *Moldura Oficial Arcade Cinematográfica*: Painel em azul-marinho profundo/violeta `#0C0C18` (94% opacidade) com borda rosa/magenta `#FF2A6D` (3px), cantoneiras em ciano `#05D9E8` e magenta, identificação do orador e sombra projetada discreta. Não exibir barra de status de transmissão, indicador fictício de conexão ou rótulo técnico decorativo.
    - *Tipografia e Quebra de Linha Estrita*: Emprego de `assets/fonts/arcade_bold.ttf` com autowrap inteligente (`AUTOWRAP_WORD_SMART`), margens internas seguras (32px laterais, 16px no container de texto) e entrelinha formatada, garantindo que qualquer texto atual ou futuro quebre de linha antes de tocar ou ultrapassar os limites da moldura. Textos em 24px com sombra sólida preta e alto contraste.
    - *Avanço Estritamente Manual da Abertura e Narrativas Interativas*: Nenhuma fala desaparece ou avança por temporizador automático. A narrativa permanece em tela até confirmação deliberada do jogador ([Enter], [Espaço], Gamepad A, toque no botão `AVANÇAR ❯` ou toque de tela). As cinemáticas obrigatórias entre mapas seguem a exceção definida na Seção 36.
    - *Proteção e Isolamento de Input*: Transições sóbrias (~0.32s) com flag `_is_transitioning` impedem múltiplos saltos por repetição de tecla (`echo`). Ao concluir a sequência, ações pendentes (`jump`, `attack`, `attack_punch`, `ui_accept`) são liberadas via `Input.action_release()` antes da carga de `map_1.tscn`, eliminando sangramento de comandos para o primeiro frame de gameplay.
  - **Recursos Declarativos e Modelo Narração vs. Revelação**:
    - `StoryEvent` (`scripts/events/story_event.gd`): Especifica `id`, `event_type` (`narration`, `revelation`, `dialogue`), `image_path`, blocos de `texts`, `speaker`, `entry_effect` (`fade_in`, `slow_zoom`, `crossfade`, `glitch`), `exit_effect`, `transition_duration` (0.32s), `safe_framing`, `zoom_start`, `zoom_end`, `glitch_frames` e identificador de áudio.
    - `StorySequence` (`scripts/events/story_sequence.gd`): Agrupa eventos de forma sequencial desacoplada de código monolítico.
    - `res://resources/story/story_intro_map1.tres`: Recurso oficial da Abertura Narrativa do Mapa 1 composto pelas 7 cenas canônicas do roteiro:
      1. *CENA 01 (Título)*: Fundo preto, silêncio inicial, texto central dourado "Saka's", subtítulo marfim "A ÚLTIMA FICHA", som de hum profundo.
      2. *CENA 02 (Os Quatro)*: Imagem `assets/story/map_1/intro_group.webp` em palco seguro com `slow_zoom` (100% para 103%), texto de apresentação dos 4 amigos (Guilherme, Gabriel, André e Juliana).
      3. *CENA 03 (Os Que Não Estão)*: Imagem `assets/story/map_1/missing_friends.webp` com efeito analógico de `glitch` (3 frames) e revelação dos desaparecidos (Alessandro e Fernando).
      4. *CENA 04 (A Sala Secreta)*: Imagem `assets/story/map_1/secret_room.webp`, descoberta da sala secreta atrás da estante e da máquina de arcade.
      5. *CENA 05 (A Máquina - Revelação)*: Imagem `assets/story/map_1/arcade_machine.webp`, close da máquina acendendo, revelação das mensagens de tela arcade ("INSERT COIN" → "4 PLAYERS DETECTED" → "CONTINUE?").
      6. *CENA 06 (Passado e Presente - Revelação Central)*: Imagem `assets/story/map_1/past_present.webp`, mostrando lugares conhecidos com passado e presente ocupando o mesmo espaço físico. A geografia deve continuar reconhecível; a década de 1990 funciona como base, enquanto elementos atuais aparecem por justaposição ou sobreposição parcial, com glitch curto e localizado. Não introduzir portal, arquitetura futurista genérica ou explicação visual que não esteja no roteiro.
      7. *CENA 07 (Retorno à Locadora)*: Imagem `assets/story/map_1/street_memory.webp`, transição com a identificação "MAPA 1 — A LOCADORA" e entrada suave no gameplay de `map_1.tscn`. A locadora permanece como âncora visual; sinais de mudança temporal devem ser coerentes com a cena e não antecipar indiscriminadamente elementos de fases futuras.
  - **Diretor de Apresentação (`NarrativeDirector`)**:
    - Instanciado em `CanvasLayer` superior (layer = 120), preservando a cena de gameplay intacta ao fundo.
    - Suporte integral a Teclado, Gamepad, Mouse e Toque Mobile (`InputEventScreenTouch`).
    - Botão visual "PULAR ⏩" no canto superior e comando [ESC] para pular a sequência completa a qualquer momento.
    - Efeitos sonoros procedurais autônomos (`_create_wav`, `_create_noise_wav`): zumbido analógico grave, chime de nostalgia e estática de glitch.
  - **Integração de Sessão e Salvamento**:
    - Novo Jogo inicia com `GameSession.has_played_intro = false`, garantindo a exibição na transição pós-instruções.
    - Ao concluir ou pular, `has_played_intro` é definido como `true`.
    - Ao carregar jogo salvo (CONTINUAR via `load_game_from_slot`), `has_played_intro = true` é ativado de imediato, garantindo que o prólogo **NÃO** seja reproduzido novamente.
  - **Padronização Visual e Interativa no Story Mobile (`StandardDialogueBox` Pattern)**:
    - *Isolamento Estrito Desktop vs Mobile*: Desktop/PC preserva integralmente sua composição widescreen, proporções e avanço por [ENTER]/[Espaço].
    - *Avatar Mobile Canônico*: Exibido na coluna esquerda da moldura com tamanho canônico de **88 × 88 px** (em vez do antigo 44px), `TEXTURE_FILTER_NEAREST`, `STRETCH_KEEP_ASPECT_CENTERED` e `EXPAND_IGNORE_SIZE`, sem distorção ou perda de nitidez de Pixel Art HD.
    - *Tipografia Canônica Mobile*:
      - Nome do Orador: 28px no mobile, Ouro Arcade `Color(0.94, 0.75, 0.39, 1.0)`, contorno de 4px, sombra de 2px `Vector2(2, 2)`.
      - Texto de Diálogo: 26px no mobile, Creme Oficial `Color(0.96, 0.95, 0.90, 1.0)`, contorno de 3px, sombra de 2px `Vector2(2, 2)`, espaçamento entre linhas de 8px e `AUTOWRAP_WORD_SMART`.
    - *Estrutura de Layout em Duas Colunas*: Coluna esquerda com Avatar (88x88 px) e coluna direita com VBox (Cabeçalho com nome e contador, divisor dourado, texto com entrelinha confortável e rodapé com botão `AVANÇAR`).
    - *Contenção e Sem Vazamento*: Altura do painel de diálogo no mobile de 35% a 36% do viewport (`anchor_top = 0.64`, `anchor_bottom = 0.985`), impedindo estritamente colisões com o texto ou vazamento do botão sobre as bordas da moldura.
    - *Botão Mobile AVANÇAR*: Botão arcade em estilo vidro escuro com aro dourado, dimensão de 148 × 40 px (touch target confortável $\ge 48\text{ dp}$), posicionado no canto inferior direito do rodapé interno.
    - *Mecânica Canônica da CENA 05 (A Máquina CRT)*:
      - O botão genérico `AVANÇAR` é estritamente removido/ocultado no mobile.
      - O prompt "CONTINUE?" renderizado no monitor CRT torna-se o único alvo tátil interativo para avançar a cena.
      - Toques gerais fora do monitor CRT na tela são ignorados e não avançam a cena.
      - Avanço estritamente manual: sem avanço automático por timer ou término da animação.
      - Proteção contra duplo clique / toques múltiplos para evitar pular acidentalmente para a cena subsequente.

---

## 17. COLLISION LAYERS AND MASKS
`STATUS: IMPLEMENTED`

| Camada Lógica | Nome do Uso | Bitmask Int | Finalidade Física |
|:---:|---|:---:|---|
| **1** | Atores | `1` (`1 << 0`) | Corpos físicos de `Player`, `Enemies`, `NPCs`. Não colidem entre si. |
| **2** | Mundo / Mobílias | `2` (`1 << 1`) | Limites perimetrais, paredes, estantes e caixas destrutíveis. |
| **3** | Hurtboxes | `4` (`1 << 2`) | Áreas receptoras de dano de atores e props. `monitoring = false`, `monitorable = true`. |
| **4** | Hitboxes | `8` (`1 << 3`) | Áreas ofensivas de ataque (`MeleeAttack`). `monitoring = true`, monitora Layer 3. |
| **5** | Gatilhos / Saída | `16` (`1 << 4`) | Zonas de transição (`ExitArea`) e gatilhos narrativos (`LevelEventTrigger`). |

---

## 18. GROUPS
`STATUS: IMPLEMENTED`

| Grupo | Finalidade Canônica | Membros Autorizados |
|---|---|---|
| `actors` | Toda entidade animada viva | `Player`, `BasicEnemy`, `BossAlessandro`, `BaseNPC` |
| `player` | Herói jogável | Exclusivamente instâncias de `player.tscn` |
| `enemies` | Inimigos combatentes | `BasicEnemy`, `BossAlessandro` |
| `npcs` | Não-combatentes e civis | Instâncias de `BaseNPC` / `npc.tscn` |
| `damageable` | Qualquer entidade que recebe dano | `Player`, `Enemies`, `NPCs`, `DestructibleProp` |
| `destructibles` | Objetos de cenário quebráveis | Instâncias de `DestructibleProp` |
| `props` | Elementos de cenário interativos | Props destrutíveis e estáticos |
| `spawn_points` | Pontos de surgimento de runtime | Instâncias de `SpawnPoint` (`Marker2D`) |
| `spawn_director` | Gerenciador de spawning | Instância única de `SpawnDirector` |
| `combat_director` | Orquestrador de combate 2.5D | Instância única de `CombatDirector` |

---

## 19. Y-SORT RULES
`STATUS: IMPLEMENTED`

1. **Âncora Rigorosa nos Pés**: A origem local `(0, 0)` de todo ator e prop deve coincidir estritamente com a base de contato dos pés ou base do objeto no chão.
2. **Ativação Obrigatória de Y-Sort**: Todos os contêineres ancestrais do mundo (`World`, `Props`, `StaticProps`, `Destructibles`, `Actors`, `Enemies`, `NPCs`) devem possuir `y_sort_enabled = true`.
3. **Proibição de Deslocamento Z Arbitrário**: Jamais aplicar `z_index` customizado em atores que quebre a ordenação por profundidade Y.

4. **Oclusão de Elementos Altos do Cenário**: Qualquer elemento que precise encobrir atores conforme a profundidade (pilares, colunas, bombas, árvores, balcões e estruturas semelhantes) deve ter uma representação visual própria em `World/Props/StaticProps` ou ramo equivalente com Y-Sort. O background pode manter a cópia visual estática como base, mas a cópia de oclusão deve ser alinhada pixel a pixel e possuir origem no ponto de contato com o chão.
5. **Ponto de Chão por Objeto**: Props com bases em profundidades diferentes devem usar raízes `Node2D` independentes, cada uma posicionada no Y real de contato com o chão. O `Sprite2D` filho deve ser compensado localmente para preservar a posição original da arte. Não agrupar objetos de profundidades distintas sob uma única âncora Y.

### 19.1. Y-BASED DEPTH SCALING (PERSPECTIVA 2.5D)
`STATUS: IMPLEMENTED WITH LIMITATION`

1. **Escala Visual, Nunca Física**: A perspectiva por profundidade altera exclusivamente a escala uniforme do nó `Visual` do ator. A raiz `CharacterBody2D` permanece sem escala e continua representando os pés em `(0, 0)`.
2. **Física Imutável**: `CollisionShape2D`, hitboxes, hurtboxes, `NavigationAgent2D`, velocidades, distâncias de ataque e cálculos de dano nunca recebem o fator de escala visual. A movimentação, as colisões e o Y-Sort permanecem em coordenadas de mundo originais.
3. **Cálculo pela Linha dos Pés**: O fator é derivado da posição Y global da raiz física, usando `depth_ratio = clamp((feet_y - far_lane_y) / (near_lane_y - far_lane_y), 0, 1)` e `visual_factor = lerp(far_scale, near_scale, depth_ratio)`. A transição deve ser contínua e suavizada, sem degraus de escala.
4. **Faixa Recomendada Inicial**: Usar `far_scale = 0.82` e `near_scale = 1.00` como referência inicial, calibrando `far_lane_y` e `near_lane_y` para os limites reais de caminhada de cada mapa. Esses valores são configuráveis por fase, não constantes globais obrigatórias.
5. **Uniformidade entre Atores**: Player, inimigos, aliados e NPCs na mesma profundidade devem compartilhar a mesma curva e os mesmos limites Y do mapa. Preservar o sinal horizontal de `Visual.scale.x` ao aplicar a escala, para não inverter a direção do personagem.
6. **Processamento Eficiente**: Registrar atores existentes uma vez e atores dinâmicos por evento de entrada na árvore/grupo. É proibido chamar `get_nodes_in_group()` continuamente em `_process()` ou `_physics_process()`; atualizar apenas a lista cacheada de atores válidos.
7. **Uso em Novos Mapas**: Ao criar uma nova fase 2.5D, incluir o controlador `YDepthScaler` no mapa, definir `far_lane_y`, `near_lane_y`, `far_scale` e `near_scale`, validar a ancoragem visual dos pés em diferentes profundidades e testar oclusão com props altos. A escala não deve fazer o personagem invadir paredes nem alterar a linha de chão.
8. **Escopo de Implementação**: A regra está aplicada à Fase 2-1 por meio de `scripts/components/y_depth_scaler_2d.gd`. Mapas existentes não devem receber escala automaticamente sem calibração individual de seus limites e proporções.

---

## 20. Z-INDEX RULES
`STATUS: IMPLEMENTED`
| Camada Estrutural | Nó da Cena | Valor de `z_index` | Comportamento |
|---|---|:---:|---|
| Planos Distantes | `Background` | `-10` | Renderizado atrás de todo o mundo de jogo. |
| Mundo Caminhável | `World` (Props e Atores) | `0` | Ordenado dinamicamente pelo Y-Sort dos pés. |
| Primeiro Plano | `Foreground` | `10` | Cobre atores e elementos caminháveis (postes, marquises, fiação). |
| Interface de Usuário | `CanvasLayer` (HUD / Telas) | `Layer 1` | Renderizado na tela do usuário, independente da câmera. |

---

## 21. PERFORMANCE RULES (PERFORMANCE CONTRACT — 60 FPS)
`STATUS: IMPLEMENTED`

1. **Sem Varreduras Contínuas de Grupo por Frame**:
   - É proibido chamar `get_nodes_in_group()` repetitivamente dentro de `_process()` ou `_physics_process()`.
   - `MeleeAttack`: Varre grupos de alvos apenas no disparo inicial do golpe (`execute_attack`). Nos frames subsequentes da janela ativa, delega a detecção aos métodos espaciais de baixo custo `get_overlapping_areas()` e `get_overlapping_bodies()` do servidor de física, eliminando alocações contínuas de arrays a 60 FPS.
2. **Prevenção de Rebuild Global de Navegação**:
   - Destruição ou alteração de props destrutíveis NUNCA dispara `bake_navigation_polygon()`. O desvio dinâmico é atualizado instantaneamente via `NavigationObstacle2D` avoidance no servidor.
3. **Throttling de Pathfinding em Atores**:
   - `NavigationAgent2D` em NPCs e inimigos obedece a um intervalo mínimo de atualização (`PATHFIND_MIN_INTERVAL >= 0.20s`), evitando requisições redundantes de rotas a cada frame.
4. **Partículas Amigáveis a Mobile (CPUParticles2D)**:
   - Efeitos de impacto, poeira e quebra utilizam exclusivamente `CPUParticles2D`. O uso de `GPUParticles2D` é proibido para evitar travamentos por compilação assíncrona de shaders em dispositivos mobile de entrada.
5. **Limpeza Segura de Ciclo de Vida**:
   - Todos os nós que saem da árvore (`tree_exiting`) desconectam seus sinais e são desregistrados do `CombatDirector` e `SpawnDirector`, prevenindo vazamento de referências e checagens sobre nós órfãos.

---

## 22. GDSCRIPT TYPING RULES
`STATUS: IMPLEMENTED`

1. **Tipagem Estática Obrigatória**: Toda variável, parâmetro e retorno de função deve conter anotação de tipo explícita (`var speed: float = 120.0`, `func move_to(pos: Vector2) -> void:`).
2. **Proibição de Variáveis Dinâmicas Implícitas**: Evitar o uso de `var` sem tipo quando o tipo for inferível ou determinável.
3. **Casting Seguro**: Utilizar a sintaxe `as Tipo` acompanhada de validação de nulidade (`var actor := node as CharacterBody2D; if actor != null:`).
4. **Resolução de Tipos em Modo Headless**: Não referenciar nomes de classes customizadas que não pertençam ao cache global em assinaturas de sinais exportados; utilizar referências pré-carregadas (`const`) ou tipos base do motor (`RefCounted`, `Node`).

---

## 23. TESTING RULES
`STATUS: IMPLEMENTED`

1. **Obrigatoriedade de Testes**: Toda funcionalidade nova ou refatoração estrutural deve ser acompanhada de uma suíte automatizada de testes headless.
2. **Proibição de Declaração sem Execução**: Nenhum teste pode ser considerado válido sem a execução efetiva do comando no motor e validação do código de saída (`exit code 0`).
3. **Sem Retornos Silenciosos**: Testes não podem conter cláusulas `return` prematuras que encerrem a rotina sem contabilizar asserções (`assert_test()`).
4. **Estratégia de Otimização de Tokens (Testes Focados vs. Regressão Global)**:
   - Em iterações pontuais via conversa natural, execute **exclusivamente a suíte focada no componente alterado** (ex.: `player_hud_test.gd` para UI de HUD, `sergio_npc_test.gd` para NPC, etc.). Isso evita despejo de milhares de linhas de log no contexto e reduz o consumo de tokens em mais de 90%.
   - A bateria completa de 21 suítes (`tests/run_all_tests.ps1`) é reservada para entregas de marcos arquiteturais, pipelines de CI ou quando expressamente solicitada pelo usuário.

---

## 24. HEADLESS TEST RULES
`STATUS: IMPLEMENTED`

1. **Execução Headless Oficial Focada**: Os testes individuais são executados diretamente através do binário de console do Godot Engine:
   ```powershell
   godot_console.exe --headless -s tests/<nome_do_teste>.gd
   ```
2. **Isolamento de Janela e Árvore**: Os scripts de teste herdam de `SceneTree` e limpam todos os nós instanciados no encerramento (`queue_free()`), saindo com `quit(0)` em caso de sucesso ou `quit(1)` em falhas.

---

## 25. CI/CD RULES
`STATUS: IMPLEMENTED`

1. **Bateria Completa de Regressão**: A integridade global do projeto é auditada pelo runner automatizado `tests/run_all_tests.ps1`, abrangendo atualmente **21 suítes completas**:
   - `tests/map_structure_test.gd`
   - `tests/prop_contracts_test.gd`
   - `tests/actor_contracts_test.gd`
   - `tests/actor_contract_test.gd`
   - `tests/spawn_points_test.gd`
   - `tests/destructible_prop_test.gd`
   - `tests/combat_director_test.gd`
   - `tests/combat_smoke_test.gd`
   - `tests/boss_alessandro_test.gd`
   - `tests/map_progression_test.gd`
   - `tests/loading_screen_test.gd`
   - `tests/ui_flow_test.gd`
   - `tests/combat_integration_test.gd`
   - `tests/npc_test.gd`
   - `tests/level_events_test.gd`
   - `tests/narrative_intro_test.gd`
   - `tests/navigation_integrity_test.gd`
   - `tests/performance_audit_test.gd`
   - `tests/arcade_combat_system_test.gd`
   - `tests/player_hud_test.gd`
   - `tests/arcade_hud_refinement_test.gd`
   - `tests/sergio_npc_test.gd`
2. **Critério de Bloqueio**: O pipeline de CI e fechamentos de versão exigem **100% de aprovação (0 falhas)** nas 21 suítes.
3. **Política de Git**: Commits atômicos e padronizados por categoria (`arch:`, `test:`, `perf:`, `docs:`).


---

## 26. MOBILE CONSTRAINTS & MULTIPLATFORM SPEC
`STATUS: IMPLEMENTED`

1. **Segregação Absoluta Desktop vs Mobile**:
   - Controles touch virtuais (`TouchControls`, D-Pad analógico, botões de ataque/pulo/especial) são **exclusivos de runtime mobile** (`OS.has_feature("mobile")`, `web_android`, `web_ios`).
   - No Desktop/PC, nenhum botão virtual ou dock touch aparece na tela. Atalhos de teclado (WASD, Setas, Enter, Espaço, ESC) e navegação com mouse permanecem 100% nativos e intocados.
   - Botões de depuração como `TouchToggleBtn` são permanentemente ocultados no runtime final.
   - O Menu Principal no mobile não exibe botão dock inferior — as opções do menu são tocáveis diretamente via hitboxes invisíveis sobre a arte. Ao tocar/clicar em qualquer opção, a pincelada dourada arcade pisca sobre a opção para confirmar a escolha, sem chevrons (`<<` e `>>`) e sem inserir retângulo ou moldura retangular comprida em volta do botão.
   - Hints de teclado (`ControlsLabel`) e seletores fixos de repouso são ocultados no mobile até o toque de confirmação.

2. **Display, Orientação e Preenchimento Fullscreen Nativo (Sem Cortes)**:
   - `project.godot`: `window/handheld/orientation=0` (`landscape`) garante abertura imediata em modo paisagem.
   - `mobile_bootstrap.gd` (AutoLoad) aplica `CONTENT_SCALE_ASPECT_KEEP_HEIGHT` no runtime mobile e escuta redimensionamento de viewport.
   - **Preenchimento total unificado sem barras pretas e sem ocultar partes da arte**:
     - `AspectRatioContainer` (telas com wrapper: Título, Menu Principal, Seleção de Personagem) tem sua propriedade `ratio` ajustada dinamicamente para a proporção real da viewport mobile (`vp_size.x / vp_size.y`), mantendo `STRETCH_FIT`. A arte preenche 100% da tela ultrawide (~20:9) sem zoom excessivo e sem cortar elementos de topo ou rodapé.
     - `MapContainer` (`map_menu.gd` e `map_transition.gd`) escala dinamicamente para `Vector2(vp_size.x / 1920.0, vp_size.y / 1080.0)`, eliminando margens pretas e mantendo o traçado e pontos perfeitamente alinhados à arte do mapa.
     - Backgrounds diretos e de narrativa (`loading_screen.gd`/`Instruções_1`, `difficulty_select.gd`/`dificuldade`, `narrative_director.gd`/cenas `intro_xxx`, `continue_screen.gd`/`continuar`, `story_intro_fase1_2.gd`) são promovidos a `STRETCH_SCALE` com `PRESET_FULL_RECT` em mobile, exibindo 100% da ilustração sem cortes e sem letterbox.
   - **Desktop preservado**: No desktop, a proporção 16:9 clássica (`ratio = 1.777778`, `STRETCH_KEEP_ASPECT_CENTERED`, `scale_factor = minf(...)`) é mantida estritamente inalterada.
   - Nos mapas da Fase 1, `mobile_base_level.gd` realiza clamp dinâmico de câmera e cálculo de zoom adaptativo (`_apply_mobile_camera_bounds`), impedindo vazamento de margens cinzas além da arte do mapa em qualquer proporção de tela.

3. **UX & Seleção de Dificuldade (Fácil / Normal / Difícil)**:
   - A tela `difficulty_select.tscn` utiliza a arte única `assets/backgrounds/dificuldade.webp`, com três áreas interativas alinhadas às opções pintadas: **Fácil** (`facil`), **Normal** (`normal`) e **Difícil** (`dificil`).
   - As hitboxes são calculadas em runtime por `_get_background_rendered_rect()` e `_update_layout_geometry()`, respeitando a área efetivamente renderizada do background em Desktop e Mobile.
   - A seleção é indicada por um retículo aberto de quatro cantos e marcadores centrais, desenhado em camadas de neon. As cores identificam os modos: verde para Fácil, vermelho para Normal e azul/ciano para Difícil.
   - Ao abrir a tela e após cada seleção, o retículo recebe destaque reforçado por **2 segundos** (quatro ciclos de pulso de 0,5 s); em seguida, retorna ao pulso discreto contínuo, mantendo a opção selecionada claramente identificável.
   - A ação contextual do dock mobile acompanha a opção selecionada (`CONFIRMAR: FÁCIL`, `CONFIRMAR: NORMAL` ou `CONFIRMAR: DIFÍCIL`). No Desktop, os controles de confirmação e retorno permanecem posicionados sobre a arte.
   - `GameSession.DIFFICULTIES` define os multiplicadores: Fácil (`enemy_health_mult = 0.75`, `enemy_damage_mult = 0.65`); Normal (`enemy_health_mult = 1.0`, `enemy_damage_mult = 1.0`); Difícil (`enemy_health_mult = 2.1`, `enemy_damage_mult = 1.95`). A dificuldade é armazenada em `GameSession.difficulty_id` ao confirmar.

3.1. **Regras de Navegação e Menu Principal (Desktop e Mobile)**:
   - **Opção JOGAR (`BtnPlay`)**: Inicia o fluxo de NOVO JOGO, redefinindo o estado da campanha em memória e abrindo a seleção de personagem.
   - **Opção CONTINUAR (`BtnContinue`)**: Carrega a progressão persistida e abre diretamente o Mapa Mestre no contexto `continue`.
   - **Opção CONFIGURAÇÕES (`BtnSettings`)**: Abre o painel integrado de configurações do Menu Principal.
   - **Opção SAIR (`BtnQuit`)**: Encerra o jogo no Desktop ou invoca a saída Web.
   - **Menu de Mapa (`MapMenu`)**:
     - *Acesso via Menu Principal (Browse)*: Ao ser acessado através da opção de visualização do Menu Principal (`map_entry_context = "browse"`), o mapa atua em modo de consulta; Voltar retorna diretamente ao Menu Principal (`res://scenes/ui/main_menu.tscn`).
     - *Acesso por Novo Jogo (`campaign`)*: Permite navegar pelas localidades conforme a progressão da campanha; iniciar a primeira fase abre a história. O cabeçalho do mapa identifica a dificuldade escolhida.
     - *Acesso por Continuar (`continue`)*: Abre diretamente o Overview, sem seleção de personagem/dificuldade. Os seis pontos configurados recebem liberação visual de debug, sem gravação de progresso ou conclusão. Voltar no Overview retorna ao Menu Principal.
     - *Navegação interna*: No Stage 01, [ESC] ou Voltar restaura o Overview; no Overview, Voltar retorna ao Menu Principal. Ao confirmar uma localidade jogável, o mapa carrega a cena correspondente; pontos sem cena configurada não iniciam gameplay.
   - **Reinício Seguro de Fase (`Tecla [R]`)**: O recarregamento de cena (`reload_current_scene()`) é estritamente blindado contra erros de ciclo de vida. `EnemyHUD`, `EnemyAI`, `CombatDirector` e `CombatFeedback` possuem proteções de `is_inside_tree()`, garantindo que reiniciar uma fase com inimigos ainda vivos não gere erros de nós órfãos ou ponteiros nulos no console.

4. **Safe Area & Molduras de Diálogo**:
   - Molduras de diálogo (`NarrativeDirector`, `counter_card_interaction.gd`) utilizam âncoras relativas proporcionais e `AUTOWRAP_WORD_SMART`, impedindo quebras ou sobreposições com retratos e botões em telas ultrawide.
   - Botões interativos touch possuem tamanho mínimo de toque de **48 × 48 dp**.
   - Assets exportados em formato **WebP** transparente ou Q90 RGB, limitando o peso por tela a **< 1 MB**.

5. **Controles Mobile Oficiais Arcade Neon Dark Glass (`TouchControls`)**:
   - *Referência Visual Canônica*: Disposição, estética e acabamento baseados na composição oficial *Neon na Chuva*.
   - *Assets Dedicados em `assets/ui/mobile/`*:
     - `button_attack.png`: Punho cerrado de alta definição, aro circular em laranja/vermelho neon, interior vidro escuro translúcido. É o maior botão do conjunto. Mapeado para **Tecla J** (`attack` e `attack_punch`).
     - `button_kick.png`: Silhueta branca de voadora marcial, aro metálico azulado, interior vidro escuro translúcido. Mapeado para **Tecla SPACE** (`attack_aerial` e `jump`).
     - `button_special.png`: Ícone de corte de fogo/energia em gradiente branco/amarelo/laranja/vermelho, contorno com aura de chamas. Mapeado para **Tecla E** e **Tecla O** (`attack_special` e `special`).
     - `button_block.png`: Ícone de seta para cima em branco sólido, aro metálico azulado. Mapeado para **Tecla K** (`guard`).
     - `button_grenade.png`: Ícone pixel-art de granada com aro verde neon, exibido somente para Gabriel; contador de cargas `x2` / `x1` / `x0`.
     - `button_pause.png`: Quadrado com cantos arredondados, fundo azul-marinho translúcido, aro metálico azulado, duas barras verticais brancas paralelas. Posicionado no canto superior direito dentro da safe area.
     - `mobile_dpad_base.png`, `mobile_dpad_arrows.png`, `mobile_dpad_thumb.png`: Direcional analógico no quadrante inferior esquerdo com base circular translúcida ampliada (raio de 112px / diâmetro 224px), 4 setas indicadoras e knob central metálico ampliado (raio de 48px), calibrado para alta precisão e ergonomia no toque mobile.
   - *Disposição Assimétrica do Cluster de Combate*:
     - Canto inferior direito: Punho J (maior dimensão).
     - Acima do Punho (mesmo alinhamento horizontal X): Bloqueio K (seta para cima).
     - Inferior esquerdo do cluster: Voadora SPACE.
     - Região intermediária (entre Voadora, Bloqueio e Punho): Especial E.
   - *Multitouch Concorrente e Robustez*:
     - Suporte a múltiplos toques simultâneos com rastreamento independente por `touch_index`.
     - Movimentação diagonal no joystick simultânea a ataques, bloqueios ou voadora.
     - Manutenção do bloqueio enquanto aciona ataques.
     - Liberação atômica de todas as ações virtuais via `release_all_virtual_actions()` ao pausar ou ao sair da cena.
   - *Integração do Pause*:
     - O botão de pause congela a `SceneTree` (`get_tree().paused = true`), suspende os controles virtuais para evitar acionamentos acidentais e exibe o `PauseMenu`. Ao despausar, os controles touch são reativados suavemente.
     - O botão de pause é exclusivo de telas de gameplay (não aparece em menus nem telas estáticas).

6. **Arquitetura PWA Premium Mobile & Web Streaming (Vercel CDN + WebAssembly)**:
   - *Execução Web Direct & Zero Barreiras*: O jogo é plenamente acessível pelo link da Vercel em smartphones Android e iOS sem necessidade de instalação obrigatória de aplicativo, mantendo fluidez a 60 FPS no navegador.
   - *Orientação Mandatória Horizontal (Landscape)*:
     - Detecção instantânea via CSS `@media (orientation: portrait)` e listener em `screen.orientation`.
     - Ao detectar modo retrato, o canvas do jogo é coberto por um overlay arcade escurecido com mensagem pulsante *"Gire o celular para jogar na horizontal"* (`#rotate-overlay`), impedindo distorções, cortes verticais ou touch desalinhado.
   - *Banner de Instalação PWA Não-Intrusivo*:
     - No Android: intercepta o evento nativo `beforeinstallprompt`, suprime pop-ups agressivos do navegador e renderiza um botão flutuante arcade discreto (`#pwa-install-banner`) com opção de instalação rápida ou dispensa (`DISPENSAR`), persistida em `localStorage`.
     - No iOS Safari: exibe guia ilustrado e contextual orientando o usuário a tocar em *"Compartilhar"* (ícone de seta para cima) e selecionar *"Adicionar à Tela de Início"*.
   - *Desbloqueio Universal de Áudio Web/Mobile (`unlockOnUserGesture`)*:
     - Contorna as políticas restritivas de *Autoplay* dos navegadores móveis (Safari iOS e Chrome Mobile).
     - Monitora eventos `touchstart`, `touchend` e `click` na janela; no primeiro toque, executa `AudioContext.resume()` no motor de áudio WebAudio e libera o pipeline de som do Godot sem telas mudas.
   - *Persistência Garantida de Savegames (`navigator.storage.persist()`)*:
     - Na inicialização do runtime web, a API de armazenamento solicita persistência permanente (`navigator.storage.persist()`).
     - Blindagem dos saves locais em `user://` (`savegame.json`, desbloqueios de mapas, configurações de volume e recordes) contra o expurgo automático de cache por falta de espaço no navegador.
   - *Estratégia Híbrida de Cache do Service Worker (`public/index.service.worker.js`)*:
     - **Network-First para Navegação**: Requisições de página (`/`, `index.html`) sempre buscam primeiro a rede com fallback para cache. Isso garante que qualquer novo deploy na Vercel seja identificado de imediato pelo jogador, evitando que o celular fique preso em versões antigas.
     - **Cache-First para Binários e Assets**: Arquivos estáticos imutáveis (`.wasm`, `.pck`, `.webp`, `.ttf`, `.mp3`) utilizam cache local prioritário, reduzindo drasticamente o consumo do plano de dados móvel do jogador.
     - **Versionamento Canônico**: O Service Worker utiliza `CACHE_VERSION` vinculado ao hash do commit Git (ex: `dfdfb95c`), sincronizado automaticamente via `scripts/pwa_post_export.js`.

---

## 27. FORBIDDEN ARCHITECTURAL PATTERNS
`STATUS: IMPLEMENTED`

- ❌ **Singletons Globais Desnecessários**: Proibido criar autoloads globais sem estrita necessidade arquitetural.
- ❌ **Caminhos de Nós Hardcoded**: Proibido utilizar referências rígidas de caminho de árvore (ex: `$World/Entities/Player`).
- ❌ **Aglomeração de Inimigos (Dogpiling)**: Proibido fazer inimigos perseguirem o jogador sem respeitar os tokens e pistas de flanqueamento do `CombatDirector`.
- ❌ **Múltiplo Dano por Frame**: Proibido causar dano contínuo sem registro individual de acertos (`hit_targets`).
- ❌ **Avanço Prematuro de Fase**: Proibido ativar a saída ou acionar "SIGA →" com inimigos vivos ou reforços em trânsito.
- ❌ **Rebuild Global de Navegação**: Proibido executar `bake_navigation_polygon()` em runtime.
- ❌ **Vídeo na Tela de Abertura**: A tela de abertura utiliza exclusivamente imagem estática `main.webp` via `TextureRect`. Proibido o uso de `VideoStreamPlayer` ou formatos `.ogv`/`.gif`.
- ❌ **Chamada Desprotegida de Viewport**: Proibido invocar `set_input_as_handled()` após mudança de cena sem verificar `if get_viewport() != null:`.
- ❌ **Inimigos sem NavigationAgent2D**: Proibido instanciar inimigos sem navegação com RVO avoidance.
- ❌ **Geração Desnecessária de Imagens/Assets**: Proibido gerar imagens, texturas, variações gráficas ou arquivos visuais desnecessariamente sem solicitação expressa do desenvolvedor. Reutilizar rigorosamente os assets existentes no repositório, preservando a identidade visual, peso do pacote e integridade dos ponteiros de recursos.

---

## 28. EXTENSION GUIDELINES
`STATUS: IMPLEMENTED`

### Como Criar Novos Elementos sem Modificar a Arquitetura Central:
1. **Novo Inimigo (`Enemy.tscn`)**:
   - Herdar de `CharacterBody2D`, ancorar pés em `(0, 0)`, adicionar aos grupos `"actors"`, `"enemies"`, `"damageable"`.
   - Incluir nós: `CollisionShape2D` (Layer 1, Mask 2), `NavigationAgent2D`, `Visual`, `MeleeAttack` (Layer 8, Mask 4), `Hurtbox` (Layer 4, Mask 0), `HealthComponent`.
2. **Novo Chefe (`Boss.tscn`)**:
   - Estender `EnemyAI` (ou herdar de `boss_alessandro.gd`), resolução visual em 250×330px, calibrar timers de telegraph e recuo.
3. **Novo NPC (`NPC.tscn`)**:
   - Herdar de `BaseNPC`, adicionar aos grupos `"actors"`, `"npcs"`, `"damageable"`. Não incluir no grupo `"enemies"`.
4. **Novo Prop Destrutível (`Barrel.tscn`, `Crate.tscn`)**:
   - Instanciar a cena base `destructible_prop.tscn`, configurar `max_health`, sprites em `Visual` e cena de drop opcional.
5. **Novo Gatilho de Nível (`Trigger.tscn`)**:
   - Instanciar `LevelEventTrigger`, configurar `event_id`, máscara Layer 1 e conectar sinal `triggered`.

---

## 29. PALETTE SWAP SYSTEM (ENEMY VISUAL VARIANTS)
`STATUS: IMPLEMENTED`

### Propósito
Permite diferenciar visualmente inimigos do mesmo tipo (ex: Jogador de Magic) sem regenerar sprites. Utiliza um **CanvasItem Shader de Hue Shift seletivo** que rotaciona a matiz de uma faixa de cor alvo (casaco azul ≈ 220°) preservando pele, cabelo, calça e botas intactos.

### Arquivos
- **Shader**: `shaders/palette_swap.gdshader` — Shader com parâmetros `hue_shift`, `target_hue`, `hue_tolerance`, `min_saturation`, `saturation_adjust`, `value_adjust`.
- **Integração**: `scripts/actors/enemy_ai.gd` — Enum `PaletteVariant`, `@export palette_variant`, métodos `_apply_palette_swap()` e `set_palette()`.
- **SpawnPoint**: `scripts/spawning/spawn_point.gd` — `@export enemy_palette_variant: int` para injeção de paleta no spawn.

### Variantes Disponíveis (`EnemyAI.PaletteVariant`)
| Enum | Valor | Hue Shift | Cor Resultante |
|------|:-----:|:---------:|----------------|
| `ORIGINAL` | 0 | 0° | Azul original (sem shader) |
| `RED` | 1 | 140° | Casaco vermelho |
| `GREEN` | 2 | 260° | Casaco verde |
| `PURPLE` | 3 | 80° | Casaco roxo/magenta |
| `ORANGE` | 4 | 170° | Casaco laranja |
| `CYAN` | 5 | 320° | Casaco ciano/turquesa |
| `RANDOM` | 6 | Sorteio | Variante aleatória ao spawnar |

### Regras
1. **Performance**: Variante `ORIGINAL` não aplica shader (zero custo de GPU extra).
2. **Instância Única**: Cada inimigo recebe um `ShaderMaterial` próprio para permitir variações individuais na mesma cena.
3. **SpawnPoint Integration**: O campo `enemy_palette_variant` no SpawnPoint injeta a paleta antes de `_ready()`. Valor `-1` = não sobrescreve; o `EnemyAI._apply_archetype_configuration()` aplica a cor canônica do archetype (AGGRESSOR=vermelho, TANK=roxo, FLANKER=verde, GRUNT=azul original) para garantir variação visual entre inimigos, inclusive em respawns/reforços.
4. **Runtime API**: `set_palette(PaletteVariant)` altera a paleta em tempo de execução (buffs visuais, eventos).
5. **Variação Visual por Arquétipo**: Cada arquétipo tático herda sua paleta padrão no `_apply_archetype_configuration()`, garantido que inimigos spawnados via respawn (reforços) respeitem a cor do tipo ao qual pertencem, não ficando todos na cor padrão da cena.

---

## 30. ARCADE HUD & UI ARCHITECTURE CONTRACT
`STATUS: IMPLEMENTED`

### 1. Separação de Responsabilidade e Nova Identidade Visual:
- **Arte Canônica**: Baseada no modelo oficial `modelo_hud_vf.jpg` (2170×725px), com Pixel Art HD, acabamento profissional e estética arcade retrô dos anos 90.
- **Identidade Temática dos 4 Heróis**:
  - **Guilherme**: Azul elétrico (`#00A2FF`).
  - **Gabriel**: Verde neon (`#00FF66`).
  - **André**: Amarelo/Laranja ouro (`#FFCC00`).
  - **Juliana**: Magenta/Roxo neon (`#FF00CC`).
- **Remoção Canônica de Textos Numéricos e Nível**: A HUD **NÃO** exibe o nível do herói e **NÃO** exibe textos numéricos brutos como `100/100` ou `8/100`. As barras segmentadas falam visualmente por si mesmas em pura estética arcade.
- **Nome do Personagem com Destaque e Sem Duplicidade**: O banner do nome (`hud_name_frame_*.png`) posiciona-se no início da barra ao lado do retrato, ampliado e em alta definição. O rótulo em texto simples é ocultado para evitar sobreposição ou duplicidade.
- **Placa de Ficha (Continues) Ampliada**: Imagem da ficha com dados ampliada com destaque (`hud_continue_plate.png`/`.webp`), acompanhada do número dinâmico em tipografia arcade condizente (`assets/fonts/arcade_bold.ttf`, tamanho >= 26, contorno escuro e amarelo ouro).

### 2. Barras Segmentadas com Chassi Diagonal Cyber-Arcade:
- **Estrutura Segmentada**: As barras de Vida (HP) e Especial são compostas por exatamente **8 segmentos em paralelogramo inclinado**, desenhados proceduralmente pela classe `SegmentedBar`.
- **Chassi Diagonal e Efeitos Visuais**:
  - A moldura acompanha rigorosamente a mesma inclinação diagonal dos segmentos (`slant_offset`).
  - Trilho superior neon luminoso com reflexo arcade na cor temática do herói / barra.
  - Trilho inferior de sustentação e chanfros metálicos escuros laterais (`#04070C`).
- **Estados Visuais**:
  - **Preenchido**: Cor temática com chanfro superior luminoso (highlight) e sombra inferior/lateral (relevo arcade 3D). HP é estritamente vermelho arcade (`#FF1818`); Especial utiliza a cor temática do herói selecionado.
  - **Buffer (Dano de HP)**: Segmentos em tom âmbar suave (`#FFB833`) que sustentam temporariamente a perda de vida antes de transicionarem para vazio.
  - **Vazio**: Segmentos escuros grafite/marinho (`#151B27`) com contorno nítido (`#28364D`).
- **Contenção Geométrica Estrita (Zero Overflow)**: Nenhum segmento ultrapassa as bordas da moldura. Quantidade de segmentos:
  $$\text{segmentos\_preenchidos} = \text{floor}(\text{progresso\_normalizado} \times 8)$$
  com garantia de que heróis vivos retêm ao menos 1 segmento visível, e exatamente 0 apenas ao morrer.

### 3. Sistema de Especial: Carregamento Gradual e Ativação Restrita a 100%:
- **Carga Inicial e Máxima**: Inicia estritamente em **0.0** (`SPECIAL_INITIAL_CHARGE`), com teto em **100.0** (`SPECIAL_MAX_CHARGE`).
- **Taxa de Carregamento**: Concede exatamente **2.0 pontos** por acerto real e aceito pelo sistema de dano em inimigo vivo (`SPECIAL_CHARGE_PER_HIT`), exigindo ~50 acertos para carregar do zero.
- **Proteções de Integridade**:
  - Golpes que erram o alvo (whiffs) não geram carga.
  - Alvos no mesmo golpe não concedem carga duplicada (controle de acerto único por golpe).
  - Inimigos mortos, civis (NPCs) e o próprio jogador não concedem carga.
  - Dano infligido pelo próprio especial não recarrega o medidor.
- **Ativação Restrita (Gatekeeping em Gameplay)**: `execute_special()` só pode ser disparado quando o medidor estiver rigorosamente em **100%** (`current_special >= max_special`). Pressões com carga parcial não geram dano, nem animação cinematográfica, nem invulnerabilidade.
- **Substituição de Custo**: O custo antigo de 15% de HP foi extinto; especial consome 100% da barra de especial sem subtrair HP do herói.
- **Apresentação Cinematográfica do Especial (2,50s)**:
  - **Separação Arquitetural**:
    - `HeroData`: Recurso desacoplado com propriedades exportadas `special_presentation_texture` (arte oficial do golpe, ex: `especial_1_guilherme.webp`), `special_title` (opcional/vazio para não poluir a arte), `special_theme_color` e `special_presentation_duration` (= 2.5).
    - `SpecialPresentation`: Componente visual puro (`CanvasLayer`, layer 120) que realiza cobertura total da viewport em qualquer proporção sem distorção (`STRETCH_KEEP_ASPECT_COVERED` e `EXPAND_IGNORE_SIZE`), zoom dramático com pivot centralizado responsivo e efeito de flash de impacto. Não exibe banner de texto para valorização integral da arte do herói.
    - `PlayerController`: Coordena o fluxo de combate — valida medidor a 100%, consome a carga, concede invulnerabilidade, instancia a apresentação conectando o sinal `impact_reached` ao dano global nos inimigos vivos com queda obrigatória (`FALL`), preservando NPCs civis, e só restabelece o estado `NORMAL` após o sinal `finished`.
  - **Cronograma Temporal Sincronizado**:
    - 0,00s - 0,35s: Abertura cinematográfica (fade-in, zoom inicial suave e entrada da arte oficial).
    - 0,35s - 0,90s: Construção de energia e aproximação rápida (zoom progressivo de 1.0 para 1.06 e pulso da cor temática do herói).
    - 0,90s - 1,30s: Hold dramático do clímax visual (tensão máxima no ápice).
    - 1,30s: **Ápice do Impacto** — emissão estrita do sinal `impact_reached`, aplicação atômica do dano global e disparo do flash branco de tela (0,20s).
    - 1,50s - 2,00s: Respiro pós-impacto com dissipação de energia e acomodação de escala.
    - 2,00s - 2,50s: Saída cinematográfica e recolhimento visual.
    - 2,50s: Emissão idempotente de `finished`, destruição limpa do nó (`queue_free()`) e retorno do herói a `NORMAL`.

### 4. Efeito de Aura Elétrica de Especial Pronto:
- **Aura Neon Pulsante**: Ao atingir 100%, o retrato do personagem recebe uma aura de energia elétrica azul animada (`hud_electric_aura.png`), pulsando suavemente ao redor da moldura.
- **Desativação Instantânea**: Ao consumir o especial ou se a carga cair abaixo de 100%, a aura é desligada imediatamente.

### 5. Indicador Dinâmico de Combo (Grafite Agressivo e Alta Escala):
- **Visibilidade Dinâmica**: Oculto com 0 hits (`hits <= 0`). Visível com acertos reais confirmados, acompanhado de animação arcade de impacto (punch de escala 1.35 → 1.0). Placa de combo em estética de grafite agressivo (`hud_combo_plate.png`) com número dinâmico em tipografia arcade condizente (`arcade_bold.ttf`).

### 6. Persistência de Vida e Energia Entre Seções do Mesmo Mapa:
- **Regra de Continuidade**: Dentro do mesmo mapa/fase (ex: seções de `Fase 1` - Mapas 1 a 4), a vida (`current_health`) e energia especial (`current_special`) acumuladas são preservadas entre transições via `GameSession.save_player_progression()` e restauradas no carregamento da nova seção.
- **Reset em Novo Mapa**: Ao transicionar para um mapa de outro grupo ou reiniciar a partida, a vida e energia são redefinidas para os valores padrão.

### 7. Indicador "SIGA →" com Acompanhamento de Câmera:
- **Comportamento Dinâmico**: Ao derrotar o último inimigo de um encontro, o banner estático de texto central ("Área Limpa") é suprimido, e o indicador visual piscante "SIGA →" é ativado na tela, acompanhando a posição da câmera para permanecer visível independentemente de onde o personagem estiver no cenário.

---


### 8. Menu Principal: Navegação Fluida e Confirmação Estroboscópica (Game UX):
- **Eliminação Permanente dos Chevrons (`<<` e `>>`)**: Chevrons visuais foram eliminados tanto no Desktop quanto no Mobile. O menu preserva visual limpo e sofisticado "Dark Premium Medieval", sem poluição gráfica sobre a tipografia clássica da arte `menu_state_vf.webp`.
- **Navegação e Escolha Fluida (Hover / Browsing)**:
  - **Desktop**: A pincelada dourada (`BrushHighlight`) desliza suavemente entre as opções (0.10s via `Tween.TRANS_CUBIC`, `EASE_OUT`) ao mover com teclado (Setas/WASD) ou hover do mouse, acompanhada de áudio arcade suave (`_sfx_move`). Em repouso, exibe pulsação orgânica de respiração (opacidade 0.70 <-> 1.00). Opções desabilitadas (ex: Configurações) exibem tonalidade grafite sutil (`Color(0.55, 0.55, 0.60, 0.45)`).
  - **Mobile**: Em repouso, a tela permanece 100% limpa (`brush_highlight.visible = false`) sem obstruir a arte. O realce surge de forma reativa e imediata ao primeiro toque sobre qualquer opção.
- **Feedback Estroboscópico de Confirmação (Arcade Strobe Flare)**:
  - Ao confirmar uma opção (Enter/Espaço/Clique no PC ou Toque no Mobile), a pincelada dourada executa uma sequência em 4 etapas:
    1. Pico de impacto luminoso em branco-ouro (`Color(2.6, 2.3, 1.4)`) com micro-punch de escala tátil (1.03x horizontal, 1.08x vertical) em 0.05s.
    2. Queda rápida de contraste (strobe dip, 0.05s).
    3. Segundo flash de confirmação brilhante (0.05s).
    4. Assentamento estável em ouro luminoso (0.08s) e reprodução do som canônico de confirmação (`_sfx_confirm`).
- **Zero Molduras Retangulares**: Não é criada nenhuma caixa retangular ou contorno `StyleBoxFlat` ao redor dos botões (permanecem estritamente transparentes).
- **Opções Desabilitadas (Recusa Clara)**: Feedback em flash âmbar/vermelho rápido (`Color(2.0, 0.4, 0.3)`), som de recusa (`_sfx_denied`) e micro-shake de tela, informando intuitivamente a indisponibilidade.
- **Janela de Respiro Pré-Transição**: Pausa calculada de 0.35s após o flash antes da troca de cena, permitindo que o jogador absorva o feedback de confirmação visual e auditivo.

---

## 31. DEFINITION OF DONE (DOD)
`STATUS: IMPLEMENTED`

Uma funcionalidade, refatoração ou evolução arquitetural só pode ser considerada **CONCLUÍDA** quando todos os itens abaixo forem rigorosamente satisfeitos:

```text
[x] Código implementado e modular (composição sobre herança)
[x] GDScript fortemente tipado (variáveis, parâmetros e retornos)
[x] Cenas válidas e livres de erros de parsing
[x] Referências de nós dinâmicas e desacopladas (sem caminhos rígidos)
[x] Camadas e máscaras de colisão verificadas (Layers 1 a 5)
[x] Malha e agentes de navegação verificados (sem rebuild global em runtime)
[x] Testes headless focados do componente executados com 100% de sucesso
[x] Bateria de regressão completa (21 suítes) executada sem falhas (para marcos/releases)
[x] Auditoria de performance a 60 FPS aprovada (desktop e mobile)
[x] Nenhuma regressão conhecida em combate, IA, mapas ou UI
[x] GAME_RULES.md atualizado refletindo estritamente a realidade do código
```

---

## 32. SPRITE VISUAL CONTRACT & ANIMATION QA SUITE
`STATUS: IMPLEMENTED`

### 1. Diretrizes de Geometria e Formato dos Sprites:
- **Resolução & Canvas Fixo**: Todos os conjuntos de sprites de heróis e capangas devem ser entregues em canvas fixo de **220 × 300 px** com fundo transparente (canal alfa RGBA ativo), salvo poses deitadas no solo (`death`, `fall_03`) que admitem largura estendida de até 260 px.
- **Ancoragem de Chão e Linha de Base**: Ponto de contato dos pés consistente, tangenciando a linha inferior do canvas ($Y = 300$, correspondendo a $Y = 0$ no espaço local 2.5D) com tolerância de até 20 px para poses de passada e salto.
- **Escala e Transformações**: Proibida qualquer distorção procedural de escala vertical durante golpes. A inversão de direção (flip horizontal) deve alterar estritamente o sinal de `scale.x`, mantendo `abs(scale.y) == 1.0`.

### 2. Suíte de Testes Automatizados Headless (`tests/player_animation_contract_test.gd`):
- **Validação de Imagens**: Varre o diretório de sprites e confirma dimensões (220×300 px), canal alfa e contagem mínima de recursos.
- **Validação de Linha de Base**: Inspeciona a caixa delimitadora (`used_rect`) e afere o gap de contato com o solo em todas as animações terrestres.
- **Validação de SpriteFrames**: Checa nomes canônicos, contagem exata de quadros (incluindo 6 quadros em `heavy`), flags de loop e taxas de FPS.
- **Estabilidade Geométrica da Cena**: Verifica nós visuais, ausência de deslocamento de compensação física e integridade de escalas no ataque e flip.
- **Revisão Visual Complementar**: Folha de contato / verificação manual no Godot para validação estética de poses e fluidez cinética.
---

## 33. MAP PROGRESSION & LEVEL TRANSITION ARCHITECTURE
`STATUS: IMPLEMENTED`

### 1. Transição de Campanha e Desbloqueio em Duas Etapas:
- **Etapa 1 (Ponto 1 -> Bônus 1)**: Após a conclusão do mapa 1-4 (`map_4.tscn`), a transição cinemática de mapa exibe `Mapa.webp`, anima a seta branca saindo do Ponto 1 (`Vector2(240, 348)`) e percorrendo a rota até o Ponto Bônus intermediário (`Vector2(578, 282)`). O Ponto 1 é coberto proceduralmente, e a cena seguinte é a fase bônus (`bonus_garage.tscn`).
- **Etapa 2 (Bônus 1 -> Ponto 2)**: Após a conclusão da fase bônus da garagem (`bonus_garage.tscn`), a transição cinemática parte do Ponto Bônus (`Vector2(578, 282)`), segue pelo trajeto até o Ponto 2 (`Vector2(870, 265)`), onde o cadeado é removido e a Fase 2 é oficialmente desbloqueada no `GameSession`.
- **Posicionamento Canônico da Seta no Bônus**: A seta de repouso e parada no Ponto Bônus está fixada estritamente em `Vector2(578, 282)`, repousando diretamente no topo do círculo vermelho sem cobrir o ícone de presente.
- **Persistência de Progresso no Menu de Mapa (`map_menu.tscn`)**:
  - Início do Jogo: Seta sobre Ponto 1 (`Vector2(240, 348)`), cadeado no Ponto 2 visível.
  - Bônus Desbloqueado: Seta sobre Ponto Bônus (`Vector2(578, 282)`), Ponto 1 coberto, cadeado no Ponto 2 visível.
  - Fase 2 Desbloqueada: Seta sobre Ponto 2 (`Vector2(870, 265)`), Ponto 1 coberto, cadeado do Ponto 2 removido.

### 1.1. Regras de Gating, Desbloqueio Progressivo e Acesso por Save:
- **Acesso pelo fluxo CONTINUAR (`map_entry_context == "continue"`)**:
  - O Menu Principal carrega a progressão persistida da campanha e abre diretamente o `map_menu.tscn`.
  - Para inspeção/debug, `is_stage_unlocked()` retorna `true` para os seis pontos configurados: 1-1, 1-2, 1-3, 1-4, Garagem Bônus 1 e Estágio 02 — Happen.
  - Essa exceção altera somente a disponibilidade visual/de navegação. Não marca fases como concluídas, não altera os campos de progressão do `GameSession` e não grava o arquivo `user://campaign_progression.json`.
  - Happen pode ser selecionado e inspecionado, mas o botão de início não carrega gameplay porque sua configuração de cena (`scene`) está vazia; a interface informa que o estágio está em desenvolvimento.
- **Desbloqueio Progressivo de Mapas na campanha**:
  - Fora da exceção visual do CONTINUAR, os mapas seguem os desbloqueios persistidos e as regras de campanha; o fluxo `campaign` não recebe desbloqueio automático de debug.
  - O avanço normal continua sendo registrado pelos métodos de progressão do `GameSession`, acionados pelo fluxo de gameplay (`BaseLevel._advance_to_next_map()` e transições de estágio).
- **Acesso pelo Fluxo NOVO JOGO (`map_entry_context == "campaign"`)**:
  - `main_menu.gd` executa `GameSession.reset_session()` e prepara o estado de campanha novo em memória: zera os indicadores de conclusão/desbloqueio e metadados antigos de replay, mantendo o arquivo de progressão persistido intacto para o CONTINUAR.
  - O fluxo segue `character_select.tscn` → `difficulty_select.tscn` → `map_menu.tscn`. A dificuldade selecionada fica em `GameSession.difficulty_id` e é exibida no cabeçalho do Mapa Mestre durante a campanha.
  - O botão primário no ponto inicial exibe *"INICIAR HISTÓRIA"* e inicia `res://scenes/story/story_intro.tscn` (com fallback para `loading_screen.tscn` quando o recurso não existe), garantindo a abertura narrativa antes do gameplay de `map_1.tscn`.
- **Persistência**:
  - A progressão anterior não é apagada ao escolher NOVO JOGO. O arquivo persistido somente será atualizado quando a nova campanha efetivamente registrar um desbloqueio/conclusão pelos métodos normais de salvamento.


### 2. Indicador "VAMOS, MALACOS!" (`SigaIndicator`):
- Todos os mapas de combate (`map_1.tscn`, `map_2.tscn`, `map_3.tscn`, `map_4.tscn`, `bonus_garage.tscn`) possuem o nó `SigaIndicator` instanciado.
- Ao limpar o encontro (`_on_encounter_cleared()`), `SigaIndicator.activate()` projeta o banner estilizado `vamos.webp` com animação de impacto e pulso contínuo arcade, sinalizando que a saída está livre para avanço.

### 3. Ponto de Reaparecimento Esquerdo no Mapa 1 (`SpawnPoint_Left`):
- Posição canônica calibrada: `Vector2(408, 557)`. Protegida contra reversões acidentais para coordenadas obsoletas fora da área útil.

---

## 34. ENEMY HUD PURITY & CINEMATIC INTRO EFFECTS
`STATUS: IMPLEMENTED`

### 1. Pureza Visual dos Inimigos (Remoção da Barra Flutuante Cinza):
- Todas as barras de vida suspensas/discretas (`FloatingHealthBar`) sobre capangas (`basic_enemy.tscn`) e chefes (`boss_alessandro.tscn`) foram desativadas (`visible = false`).
- A indicação de integridade física dos adversários é provida com exclusividade pela HUD Principal Superior (`PrototypeHud` / `EnemyHUD`), preservando a estética arcade limpa sem poluição visual sobre as silhuetas dos sprites.

### 2. Efeitos Cinemáticos da Introdução Narrativa (Fase 1):
Em estrita conformidade com o roteiro oficial (`Roteiro Introdução Fase 1.docx`):
- **CENA 01 (Título)**: Fade In suave de "Saka's" (0.5s), breve pausa, Fade In de "A ÚLTIMA FICHA" (0.5s), hold de 2s e Fade Out suave para o preto (0.5s).
- **CENA 02 (Os Quatro)**: Fade In lento da arte (0.8s) com zoom suave contínuo de 100% para 103% (`Vector2(1.03, 1.03)`).
- **CENA 03 (Os Que Não Estão)**: Crossfade atmosférico (0.45s) com disparo de glitch analógico de 3 frames simbolizando a falha de memória.
- **CENA 04 (A Sala Secreta)**: Fade In com pulsação sinusoidal lenta e contínua de luz âmbar/azulada de monitores CRT (`_crt_flicker_tween`).
- **CENA 05 (A Máquina)**: Fade In CRT com surto enérgico de brilho por 0.3s (sem blur), micro-jitter horizontal de 3px e pulso de luminosidade a cada linha do arcade.
- **CENA 06 (Passado e Presente)**: Crossfade temporal com glitch curto de 2 frames e micro-distorção horizontal a cada avanço de texto.
- **CENA 07 (Retorno à Locadora)**: Crossfade ultrarrápido (0.16s) entre as falas dos personagens para dinâmica ágil de diálogo arcade.

---

## 35. CANONICAL DROPPED ITEMS & PICKUPS ARCHITECTURE (2.5D)
`STATUS: IMPLEMENTED`

Todo e qualquer item dropado no jogo (consumíveis de cura, colecionáveis narrativos, cartas, revistas, armas ou moedas) DEVE obrigatoriamente seguir a padronização arquitetural, visual e de interação estabelecida por este contrato, sem exceções.

### 1. Componente Modular Reutilizável (`DroppedItemVisuals`)
- **Obrigatoriedade**: Todo item dropado DEVE instanciar e ser gerenciado pelo componente canônico `scripts/items/dropped_item_visuals.gd`.
- **Proibição de Código Paralelo**: É terminantemente proibido recriar sombras manuais, polígonos avulsos ou rotinas duplicadas de partículas e flutuação dentro de scripts individuais de pickups.

### 2. Normalização Canônica da Base Visual no Solo (2.5D & Y-Sort)
- **Princípio da Linha de Solo em $Y = 0$**: No motor 2.5D do Sakas, a origem local da cena raiz $(0, 0)$ representa estritamente o plano de contato físico com o chão (*feet on the ground* / linha de Y-sorting).
- **Normalização Automática (`normalize_target_base`)**:
  - Elementos visuais (`Sprite2D`, `AnimatedSprite2D` ou nós contêineres) jamais podem ter sua metade inferior atravessando o solo (evitando que a aura corte o meio do sprite, como ocorria originalmente na revista).
  - O método `DroppedItemVisuals.normalize_target_base()` detecta dinamicamente a geometria do sprite e garante que sua base inferior descanse na linha do solo com folga controlada ($Y = -ground\_clearance$, padrão de 2.0px).
- **Imutabilidade da Raiz Física (Blindagem do Y-Sort)**:
  - A raiz física (`Node2D` / `Area2D`) e o nó âncora `GroundAnchor` (com a sombra e a aura) permanecem rigorosamente estáticos em $(0, 0)$ no mundo.
  - O efeito senoidal de flutuação (*bobbing*) e pulso luminoso ocorre **exclusivamente na coordenada local Y do nó visual filho** (`target_visual.position.y`), nunca na raiz física.

### 3. Identidade Visual e Fidelidade Pixel Art HD
- **Sombra Fixa no Solo**: `Polygon2D` elíptico achatado em $(0, 0)$ com cor escura (`Color(0.02, 0.03, 0.06, 0.48)`), desacoplado da flutuação.
- **Aura Luminosa de Solo**: `Polygon2D` elíptico projetado com mistura aditiva (`CanvasItemMaterial.BLEND_MODE_ADD`), garantindo contraste legível com o calçamento urbano escuro.
- **Identidade Cromática por Categoria**:
  - **Consumíveis de Vida / Cura (`CocaPickup`)**: Verde ou verde-limão (`Color(0.25, 0.95, 0.40)`).
  - **Colecionáveis Narrativos / História / Especiais (`Revistas`)**: Dourado ou âmbar (`Color(0.98, 0.78, 0.22)`).
- **Partículas Procedurais**: Emissor moderado `CPUParticles2D` com brilhos ascendentes suaves e fade-out gradiente.
- **Animação de Ejeção (*Spawn Arc*)**: Transição elástica via `Tween` simulando a expulsão do item de dentro do prop destrutível e assentamento suave no solo.
- **Estética Rasterizada**: Todos os elementos devem manter `TEXTURE_FILTER_NEAREST`, sem blur bilinear ou deformações.

### 4. Contrato de Interação e Acessibilidade UX (PC & Mobile)
- **Texto Canônico Padronizado**: O botão de prompt deve exibir estritamente a string `"Pegar"`. É terminantemente proibido exibir `"J - Pegar"`, `"J - PEGAR"`, `"Pressione J"` ou qualquer indicação de tecla na interface.
- **Área de Toque Mobile**: Área interativa mínima de 48 × 48 dp (tamanho base 96 × 48 px no viewport; se a raiz possuir escala reduzida, o botão deve aplicar compensação de escala inversa, ex: escala 2.0 para raiz 0.5).
- **Controle Duplo (Toque & Teclado/Gamepad)**:
  - Mobile: toque direto no botão `PickUpHint` aciona a coleta imediata (`pressed`).
  - Desktop/Gamepad: a aproximação 2.5D registra o item como interactable no `Player`, e a tecla `J` (ou botão de ataque do controle) aciona `interact(player)`.
- **Arbitragem de Prompt Único**:
  - Todos os itens dropados interativos pertencem ao grupo canônico `"interactive_dropped_pickups"`.
  - Quando múltiplos itens estiverem simultaneamente ao alcance do herói, o botão "Pegar" deve ficar visível **apenas no item mais próximo** (distância euclidiana ao jogador), evitando sobreposição e poluição na tela.
- **Regra de Vida Cheia para Consumíveis**:
  - Itens de cura (`CocaPickup`) não devem exibir o botão "Pegar" nem aceitar comandos de coleta se o jogador já estiver com vida máxima (`current_health >= max_health`).
- **Camada Visual Dianteira (Z-Index)**:
  - O botão de prompt `PickUpHint` deve configurar `z_index = 100` e `z_as_relative = false` e posicionar-se acima do topo do sprite normalizado, impedindo que o Y-Sort do chão o oculte atrás de fragmentos de caixas ou mobílias.

---

## 36. INTER-MAP CINEMATIC TRANSITION & INPUT LOCK CONTRACT
`STATUS: IMPLEMENTED WITH LIMITATION`

Esta seção define o comportamento obrigatório e uniforme de toda apresentação narrativa que conecta dois mapas, seções ou etapas consecutivas da campanha. Ela prevalece sobre as regras genéricas de avanço manual da Seção 16.

### 1. Escopo e identificação
- Aplica-se a qualquer interlúdio de progressão executado antes de carregar o próximo mapa, independentemente de utilizar vídeo, imagem estática, sequência de imagens, crossfade, animação ou diálogo.
- Inclui as cenas atuais `story_intro_fase1_2.tscn`, `story_intro_fase1_3.tscn` e `story_intro_fase1_4.tscn`, além de futuras cenas equivalentes.
- A regra vale para Desktop, Web e Mobile; não pode haver uma versão pulável em uma plataforma e obrigatória em outra.
- A abertura narrativa inicial do jogo e diálogos comuns de gameplay continuam seguindo seus próprios contratos, salvo quando forem explicitamente classificados como interlúdio obrigatório entre mapas.

### 2. Bloqueio integral de entrada do jogador
- **A apresentação é obrigatória e não pode ser pulada, acelerada ou encerrada manualmente.**
- Durante toda a cena — do início do fade-in até a conclusão da troca de mapa — nenhuma entrada do jogador pode alterar o roteiro, avançar falas, trocar vídeos ou antecipar a transição.
- Bloquear e consumir, no mínimo: clique do mouse, toque na tela, Enter, Espaço, ESC, confirmação do Gamepad, `ui_accept`, `ui_cancel`, ataque, ataque especial, pulo, defesa, reinício e comandos de movimento.
- A captura deve ocorrer antes que os eventos cheguem a `_gui_input()` ou `_unhandled_input()`; o padrão recomendado é tratar o evento em `_input(event)` e chamar `get_viewport().set_input_as_handled()` somente após validar que o viewport existe.
- Não basta definir `mouse_filter = MOUSE_FILTER_STOP`: isso não bloqueia, por si só, teclado, gamepad ou ações globais.
- Remover ou proteger callbacks herdados que chamem rotinas como `_skip_or_advance()`, `advance_or_skip_text()`, `skip_sequence()` ou equivalentes. Nenhum botão, prompt, seta ou rótulo visual de "Pular", "Avançar" ou "Continuar" pode sugerir uma interação proibida.
- O efeito Typewriter deve terminar sem intervenção do jogador. Se o vídeo terminar antes da digitação, revelar automaticamente o restante do texto; se o texto terminar primeiro, mantê-lo visível enquanto a mídia continua.

### 3. Progressão sincronizada com a mídia
- **Interlúdio com imagem estática:** a cena permanece pelo tempo configurado em sua propriedade de apresentação (por exemplo, `presentation_duration`), respeitando fade-in e fade-out. O temporizador é a única autoridade para concluir uma apresentação exclusivamente visual.
- **Interlúdio com vídeo:** configurar `VideoStreamPlayer.loop = false` e avançar somente pelo sinal `VideoStreamPlayer.finished`. É proibido trocar de mapa, encerrar o vídeo ou iniciar o próximo vídeo como consequência de clique, toque, tecla ou ação do controle.
- **Sequência com vários vídeos:** cada vídeo deve terminar naturalmente antes do próximo começar. Depois de cada clipe, manter um intervalo de leitura configurável; o padrão é **1,2 segundo**. Após o último clipe, executar o fade-out e carregar o mapa de destino.
- **Diálogo associado à mídia:** manter o texto completo disponível para leitura enquanto a apresentação prossegue. Quando aplicável, o intervalo de leitura após o fim do vídeo deve ocorrer com o texto já integralmente revelado.
- **Idempotência:** usar uma trava de transição (por exemplo, `_transition_started`) para garantir que o sinal `finished`, a rotina de fallback ou qualquer callback interno não dispare a troca de cena mais de uma vez.

### 4. Isolamento dos comandos na entrada do próximo mapa
- Antes de carregar o próximo mapa, liberar explicitamente ações que possam permanecer pressionadas, incluindo movimento, ataque, ataque especial, pulo, defesa, reinício, `ui_accept` e `ui_cancel`, usando `Input.action_release()` para as ações existentes no projeto.
- A troca de cena só pode ocorrer após a conclusão da apresentação, do intervalo de leitura configurado e do fade-out.
- O primeiro frame de gameplay do mapa seguinte não pode herdar ataque, pulo, confirmação, movimento ou qualquer outro comando usado durante a cinemática.
- Em falha de carregamento de imagem/vídeo, registrar erro explícito e executar um caminho de contingência controlado para o mapa de destino; nunca deixar a campanha presa indefinidamente nem interpretar mídia ausente como reprodução concluída com sucesso.

### 5. Validação obrigatória
- Testar separadamente teclado, gamepad, mouse e toque em Desktop/Web/Mobile, incluindo Enter, Espaço, ESC, clique e múltiplos toques.
- Confirmar que o Typewriter não é acelerado por input, que nenhum prompt de avanço aparece e que cada vídeo só progride após seu sinal `finished`.
- Em sequências com mais de um clipe, comprovar a ordem integral, o intervalo de leitura configurado e a transição única para o mapa correto.
- Verificar que as ações de gameplay são liberadas antes da troca de cena e que nenhum comando é executado no primeiro frame do mapa seguinte.
- Cobrir também recursos ausentes/inválidos e chamadas duplicadas de conclusão nos testes headless focados da cena.

### 6. Estado real da implementação no repositório
- `story_intro_fase1_2.gd` já consome eventos em `_input()` e conclui a apresentação de imagem pelo temporizador automático, sem permitir avanço do jogador.
- **Limitação atual:** os scripts-base `story_intro_fase1_3.gd` e `story_intro_fase1_4.gd` ainda possuem caminhos de avanço/pulo por `_gui_input()` e `_unhandled_input()`. As duas cenas de vídeo precisam receber a mesma proteção e progressão automática descritas nesta seção antes que o contrato possa ser marcado como integralmente implementado.
- Os vídeos de André e Juliana (`assets/videos/stage1/video_fase1_3_andre.ogv` e `video_fase1_3_juliana.ogv`) e o vídeo de Alessandro (`video_fase1_4_alessandro.ogv`) devem seguir o mesmo contrato; os arquivos de mídia não devem ser alterados para implementar o bloqueio de input.

---

## 37. BOSS ALESSANDRO (MAPA 1-4) & POST-DEFEAT NARRATIVE CONTRACT
`STATUS: IMPLEMENTED`

### 1. Mecânicas de Combate do Chefe Alessandro (`boss_alessandro.gd`):
- **Contra-ataque Dinâmico (60%)**: Quando o jogador encaixa mais de 4 golpes consecutivos nele (combo > 4) ou atinge o chefe com a voadora (`attack_aerial` / dropkick), Alessandro possui exatamente 60% de probabilidade de responder imediatamente com um soco ou chute de retaliação rápida, quebrando a ofensiva estática do herói.
- **Primeira Carne Uruguaia Indestrutível**: A primeira carne de cura arremessada na arena possui invulnerabilidade absoluta (não pode ser destruída por golpes normais nem especiais do jogador). Alessandro caminha diretamente até ela e consome sem ser impedido, garantindo a narrativa de cura do chefe.
- **Probabilidade de Esquiva em Segunda Fase**: Mantém exatamente 80% de chance de esquiva com recuo tático rápido quando a vida de Alessandro cai abaixo de 50% de HP.
- **Cadência Elevada de Trufas**: Alessandro arremessa salvas de trufas explosivas com maior frequência ao longo de todo o combate, exigindo leitura espacial e saltos do jogador para evitar o dano de projétil (evitado com salto e feedback 'MISS').
- **Balões de Fala e Legibilidade Tipográfica**: A moldura do balão de fala e o tamanho da fonte das frases de Alessandro em combate (`SpeechBubble`) foram ampliados para legibilidade visual superior, com fonte `barlow_condensed_bold.ttf` em tamanho 20px com contorno escuro e fundo translúcido escuro.

### 2. Diálogo Pós-Derrota & BGM Canônica de Encerramento:
- **Transição de Trilha Sonora**: Imediatamente após a derrota do chefe Alessandro no Mapa 4, a trilha sonora de combate é interrompida e comutada instantaneamente para a música oficial de abertura da história (`res://assets/audio/bgm/Historia.mp3`).
- **Sequência de Diálogo Canônica (Padrão In-Game)**:
  - **ALESSANDRO**: *"Argh... minha cabeça... O que... Por que vocês estão todos arrebentados? Espera... fui eu que fiz isso?!"*
  - **GUILHERME**: *"Você surtou no meio da rua, Alessandro! Partiu pra cima da gente como se não reconhecesse ninguém!"*
  - **ALESSANDRO**: *"Não... eu não lembro de nada disso! Eu tinha ido encontrar o Fernando na Estação Vila Prudente. A gente ia resolver uma parada antes do Reencontro..."*
  - **ALESSANDRO**: *"Quando desci a plataforma, as luzes do metrô começaram a piscar feito loucas. Deu um clarão seco... e num flash, eu vi o Fernando caído, morto bem na minha frente! Depois... apagou tudo."*
  - **ANDRÉ**: *"Morto?! Não faz sentido... A gente tá rodando a Vila Prudente inteira desde que essa loucura começou. O bairro inteiro tá quebrado no tempo, carros antigos, coisas dos anos 90 misturadas com hoje..."*
  - **ALESSANDRO**: *"Aquele flash... não era o passado. O tempo rachou ali dentro! Precisamos descobrir o que aconteceu..."*
  - **GABRIEL**: *"Já que o Fernando morreu não precisamos ter pressa. Vamos até a casa do Alessandro descansar e comer um churrasco."*
- **Avanço**: Ao término do diálogo, o sistema exibe o banner de vitória e transiciona normalmente para a transição de mapa rumo à garagem bônus.

---

## 38. CRÉDITOS FINAIS: REPRODUÇÃO EM VÍDEO (.OGV)
`STATUS: IMPLEMENTED`

- **Mídia Oficial de Créditos**: A tela de encerramento (`scenes/ui/credits.tscn`), acessada após a conclusão da fase bônus da garagem, substitui permanentemente qualquer imagem estática pelo vídeo em alta definição `res://assets/videos/creditos/video_creditos_demo.ogv`.
- **Controle de Reprodução e HUD**:
  - `VideoStreamPlayer` integrado na camada de fundo com escala de proporção e `loop = true` ou avanço coordenado.
  - Painel de interface overlay discreto preservando o botão e atalho de retorno ao Menu Principal (`scenes/ui/main_menu.tscn`).

---

## 39. MENU PRINCIPAL: ARCADE SHOWCASE 1 A 1 & PWA STANDALONE SUITE
`STATUS: IMPLEMENTED`

### 1. Vitrine de Personagens no Menu Principal (`CharacterShowcase`):
- **Apresentação Individual 1 a 1**: No canto esquerdo da entrada da locadora, os personagens jogáveis são apresentados um a um em ciclo contínuo, exibindo suas animações idle em Pixel Art HD.
- **Efeitos Visuais PixelFX**: A cada troca de personagem, é disparado um efeito de transição PixelFX (brilho e partículas arcade) acoplado ao nome do lutador renderizado em tipografia dourada Neo-16-bit com contorno arcade.
- **Atualização da Arte de Alessandro**: A arte do personagem Alessandro no menu utiliza o arquivo oficial atualizado `alessandro_menu.png` (PNG transparente de alta definição).

### 2. PWA Mobile Standalone & Ícone 'S' Arcade:
- **Ícone Temático Oficial 'S' com Dado**: Conjunto de ícones com a arte oficial de Sakas ('S' estilizado em corte dinâmico à frente do dado, com néon da Locadora ao fundo) em todas as resoluções canônicas: 512x512, 180x180, 144x144, index.icon.png, pple-touch-icon.png em public/ e ssets/ui/.
- **Modo Standalone / Fullscreen Nativo pós-Instalação**:
  - O arquivo `index.manifest.json` configura `display: "standalone"`, `display_override: ["fullscreen", "standalone", "minimal-ui"]` e `launch_handler: { "client_mode": "auto" }`.
  - Ao instalar o PWA na tela inicial do dispositivo móvel e abri-lo, o jogo executa automaticamente em tela cheia dedicada nativa sem barras de endereço do navegador.
- **Módulo PWA Update Manager (`initPwaUpdateManager`)**:
  - Sincronização contínua com `version.json` e `CACHE_VERSION`.
  - Verificação de novas versões em `visibilitychange` e `focus` sem causar loops de reload e sem interromper partidas ativas.
  - Notificação discreta via toast arcade quando uma atualização estiver pronta.

---

## 40. GAMEPAD MULTIPLATFORM CONTRACT (USB, BLUETOOTH & WEB GAMEPAD API)
`STATUS: IMPLEMENTED`

### 1. Filosofia e Arquitetura do InputMap Nativo:
- **Prioridade Absoluta ao InputMap Nativo**: O jogo não utiliza drivers paralelos em JavaScript, scripts de polling externos ou emulação de teclado. A engine Godot 4 compila o módulo WebAssembly integrando a Gamepad API do navegador (`navigator.getGamepads()`) diretamente ao loop de eventos da engine (`InputEventJoypadButton` e `InputEventJoypadMotion`).
- **Configuração Universal (`device = -1`)**: Todos os eventos joypad configurados em `project.godot` e em scripts defensivos utilizam `device = -1` (All Devices). Isso assegura resposta imediata para qualquer controle conectado via USB ou Bluetooth (Xbox, PlayStation, Nintendo, 8BitDo ou genérico), independentemente do índice de porta (`device 0`, `device 1`, etc.) atribuído pelo navegador ou sistema operacional.
- **Camada Defensiva em Runtime**: O método `_ensure_fallback_inputs()` em `player_controller.gd` e `GameSession` garante que, caso o jogo seja carregado com configurações dinâmicas ou modificadas, todos os botões e eixos essenciais sejam registrados com proteção anti-duplicação (`InputMap.action_has_event`).

### 2. Tabela Canônica de Mapeamento Multiplataforma:
| Ação de Gameplay / UI | Teclado | Gamepad (Padrão Xbox / PS / Universal) | Mobile Touch (`TouchControls`) |
| :--- | :--- | :--- | :--- |
| **Combo Básico** (`attack`, `attack_punch`) | `J` | `JOY_BUTTON_X` (X / Quadrado) + `JOY_BUTTON_RIGHT_SHOULDER` (RB / R1) | Botão Punho |
| **Voadora / Salto Aéreo** (`jump`, `attack_aerial`) | `Espaço` | `JOY_BUTTON_A` (A / Cruz) | Botão Voadora |
| **Golpe Especial** (`special`, `attack_special`) | `O`, `E` | `JOY_BUTTON_Y` (Y / Triângulo) + `JOY_BUTTON_B` (B / Círculo) | Botão Especial |
| **Bloqueio / Guarda** (`guard`) | `K` (e `H` para os outros heróis) | `JOY_BUTTON_LEFT_SHOULDER` (LB / L1) + `JOY_BUTTON_LEFT_STICK` (L3) | Botão Bloqueio |
| **Granada (Gabriel)** (`throw_grenade`) | `H` | — | Botão Granada contextual |
| **Pausa no Gameplay** (`pause`) | `ESC` | `JOY_BUTTON_START` (Start / Options / Menu) | Botão Pause (Topo Dir.) |
| **Reiniciar Fase** (`restart`) | `R` | `JOY_BUTTON_BACK` (Select / View / Share) | Botão Tentar Novamente |
| **Confirmar em Menus** (`ui_accept`) | `Enter`, `Espaço` | `JOY_BUTTON_A` (A / Cruz) + `JOY_BUTTON_START` | Toque / Clique |
| **Cancelar / Voltar** (`ui_cancel`) | `ESC` | `JOY_BUTTON_B` (B / Círculo) | Botão Voltar |
| **Movimentação Direcional** (`move_*` e `ui_*`) | `WASD`, Setas | **D-Pad**: Botões 11, 12, 13, 14<br>**Analógico Esquerdo**: Eixos 0 e 1 (Deadzone: `0.25`) | Joystick Virtual |

### 3. Diretrizes Obrigatórias para Novas Ações e Botões Futuros:
1. **Segregação Estrita entre Pausa e Cancelamento de Menu**:
   - Durante o gameplay ativo, `base_level.gd` monitora **exclusivamente** a ação `pause` (`JOY_BUTTON_START` / `KEY_ESCAPE`).
   - **É estritamente proibido** utilizar `ui_cancel` para acionar a pausa no meio do combate, pois o botão físico `B` (Círculo) dispara tanto `ui_cancel` quanto o Golpe Especial (`special`). Se `ui_cancel` pausasse a partida, o jogador pausaria acidentalmente ao tentar desferir o Especial.
   - Dentro de menus abertos (`pause_menu.gd`, `main_menu.gd`, `map_menu.gd`), `ui_cancel` (`JOY_BUTTON_B`) atua normalmente como Voltar / Cancelar.
2. **Atualização Imediata de Orientação em Ações Simultâneas**:
   - Em `player_controller.gd`, a leitura do vetor direcional (`_get_movement_input()`) deve ser executada **antes** da checagem dos botões de combate.
   - Pressionar direcional + botão de ataque no mesmo frame atualiza `facing_direction` instantaneamente, garantindo que o herói desfira o soco ou a voadora voltado para o lado pressionado sem atraso de frame.
3. **Calibração de Deadzone para Analógicos**:
   - Ações de locomoção (`move_left`, `move_right`, `move_up`, `move_down`, `ui_*`) devem ser configuradas com deadzone calibrada entre `0.20` e `0.25`. Deadzones excessivas (como 0.50) comprometem a sensibilidade de movimentos diagonais em controles Bluetooth no navegador.
4. **Ciclo de Vida de Conexão e Desconexão em Partida**:
   - Qualquer cena de nível ou autoload de sessão deve conectar-se ao sinal `Input.joy_connection_changed`.
   - Ao desconectar um controle em partida ativa:
     1. Invocar `Input.action_release()` para todas as ações de locomoção e combate, impedindo comandos presos ou deslocamento fantasma.
     2. Acionar a pausa automática (`open_pause()`), protegendo o jogador contra ataques inimigos enquanto reconecta o controle.
5. **Princípio da Coexistência Tripla Harmônica**:
   - Teclado, Gamepad e Controles Touchscreen virtuais compartilham as mesmas ações abstratas do `InputMap`.
   - O jogo deve aceitar alternância instantânea entre os periféricos no mesmo frame sem falhas, sem travamentos de estado e sem comandos duplicados (`echo`). Ao criar novos botões, adicionar o mapeamento no `project.godot` e espelhar em `_ensure_fallback_inputs()`.

---

## 41. NORMALIZAÇÃO DE DANO DOS HERÓIS & CONTRATO DO GABRIEL (ATIRADOR VELOZ)
`STATUS: IMPLEMENTED`

### 1. Fonte Única de Verdade do Dano de Combate
- **Problema Corrigido**: Divergência histórica entre a documentação oficial (Jab 10, Cross 15, Hook 20, Finisher 35 = 80 total) e valores legados inflados em `HeroData` (20, 25, 32, 48 = 125 total).
- **Referência Canônica**: A referência oficial de dano-base acumulado do combo principal é rigorosamente **80.0 pontos**, eliminando exatamente 1 Grunt padrão de 80 HP no Mapa 1 (Dificuldade Normal) com 1 combo limpo.
- **Aplicação Única do Multiplicador de Força**:
  $$\text{Dano Efetivo} = \text{Dano Base} \times \text{Multiplicador de Força}$$
  $$\text{Multiplicador de Força} = 0.70 + (\text{Força} \times 0.10)$$
  - **Força 1 (Gabriel / Juliana)**: $0.70 + (1 \times 0.10) = 0.80\times$ (Combo efetivo: $80 \times 0.80 = 64.0$)
  - **Força 3 (Guilherme)**: $0.70 + (3 \times 0.10) = 1.00\times$ (Combo efetivo: $80 \times 1.00 = 80.0$)
  - **Força 4 (André)**: $0.70 + (4 \times 0.10) = 1.10\times$ (Combo efetivo: $80 \times 1.10 = 88.0$)
  - **Força 5 (Fernando)**: $0.70 + (5 \times 0.10) = 1.20\times$ (Combo efetivo: $80 \times 1.20 = 96.0$)
- **Blindagem Contra Duplicação**: O multiplicador de Força é aplicado estritamente na montagem do `AttackData` no `PlayerController`. O componente `MeleeAttack` e o `DamageInfo` não re-multiplicam o valor.

### 2. Contrato Oficial do Gabriel (Atirador Veloz)
- **Estatísticas Oficiais (Teto de 8 Pontos)**: Força 1, Velocidade 4, Técnica 3.
- **Orçamento de Dano Efetivo do Combo**: 64.0 pontos (com vantagem tática de alcance e alta mobilidade).
  | Movimento | Dano Base (`gabriel_data.tres`) | Dano Efetivo ($0.80\times$) | Alcance | Tolerância Y | Efeito Mecânico |
  | :--- | :--- | :--- | :--- | :--- | :--- |
  | **Passo 1 (Disparo Rápido)** | 17.50 | 14.00 | 280 px | 24 px | Disparo balístico reto, hitstun leve (0.20s). |
  | **Passo 2 (Rajada Dupla)** | 17.50 (2x 8.75) | 14.00 (2x 7.00) | 300 px | 26 px | Dois disparos rápidos em semi-automático. |
  | **Passo 3 (Pistolada Curta)** | 15.00 | 12.00 | 75 px | 28 px | Ataque físico com a coronha para abrir espaço. |
  | **Passo 4 (Rajada Final)** | 30.00 | 24.00 | 400 px | 30 px | Tiro forte com recuo, causando **Knockdown**. |
  | **Total do Combo** | **80.00** | **64.00** | — | — | Deixa Grunts com 16 HP em queda no solo. |
  | **Dash Evasivo (Espaço)** | 0.00 | 0.00 | 270 px | 24 px | Deslocamento veloz com afterimage (0.34s), atravessa inimigos, invuln 0.12s, recarga 0.80s, sem dano. |
  | **Golpe Especial (O)** | 110.00 | 88.00 | Global | Viewport | Apresentação cinematográfica de 2.50s com dano de área aumentado e knockdown obrigatório. |
- **Arquitetura de Carregamento Modular de Heróis**:
  - `PlayerController` desacoplado: em `_ready()`, carrega dinamicamente `res://resources/heroes/%s_data.tres % char_id` e `res://resources/characters/%s_sprite_frames.tres % char_id`.
  - Guilherme, André e Juliana permanecem 100% protegidos contra quebras.
  - Placeholder técnico `gabriel_sprite_frames.tres` preserva todas as ações (`idle`, `walk`, `punch`, `kick`, `heavy`, `jump`, `jump_atk`, `hurt`, `fall`, `getup`, `death`, `guard`) sem falhas enquanto os sprites finais não são desenhados.

### 3. Implementação Técnica Integrada da Gameplay do Gabriel (Etapas 03, 04 e 05)
- **Sistema de Projéteis 2.5D (`PlayerBullet`)**:
  - Script: `scripts/actors/projectiles/player_bullet.gd` | Cena: `scenes/actors/projectiles/player_bullet.tscn`.
  - Velocidade linear balística: 700.0 px/s no plano horizontal.
  - Colisões físicas: Layer 8 (Hitbox), Layer 2 (muros, obstáculos e móveis de cenário), Layer 3 (hurtboxes de inimigos).
  - Envelope de Colisão Vertical 2.5D: O colisor do projétil (`CollisionShape2D`, tamanho `Vector2(28, 190)`, posição `Vector2(-14, 85)`) cobre verticalmente a silhueta corporal completa do alvo desde a altura do cano ($Y = -172$) até a linha do solo ($Y \in [-182, +8]$ em relação aos pés). Isso assegura intersecção física precisa com o chefe Alessandro (hurtbox $[-145, -5]$), capangas comuns ($[-165, -5]$) e props destrutíveis ($[-60, 0]$), evitando que o tiro passe por cima da hurtbox.
  - Alinhamento de profundidade 2.5D: O projétil armazena a coordenada Y do chão no momento do disparo (`projectile_lane_y`), comparando com os pés do alvo (`absf(target.global_position.y - projectile_lane_y) <= depth_tolerance`).
  - Evasão Aérea: Inimigos em salto (`_is_jumping` ou `Visual.position.y <= -12.0`) desviam do tiro por baixo, acionando feedback visual "MISS".
  - Consumo único: Projétil é destruído no primeiro impacto válido, eliminando perfuração infinita não intencional.
  - Artefato visual PixelFX: Spritesheet de alta fidelidade `bullet-tracer` (`assets/sprites/Efeitos/pixelfx/bullet-tracer.png`), 18 frames em 30 FPS, integrado ao nó `Sprite2D` com `hframes = 2` e `vframes = 9`.

- **Granadas Arcade do Gabriel (`PlayerGrenade`)**:
  - Script: `scripts/actors/projectiles/player_grenade.gd` | Cena: `scenes/actors/projectiles/player_grenade.tscn`.
  - Detonação por Impacto Direto: Ao ser arremessada contra adversários (incluindo o chefe Alessandro) na mesma pista 2.5D ($|\Delta y| \le 36$ px e $|\Delta x| \le 40$ px), a granada detona imediatamente no primeiro contato com o corpo/hurtbox, aplicando dano radial concentrado, tremor de tela e interrupção.
  - Pavio de 2.0s em Terreno Vazio: Caso não colida diretamente com inimigos durante a trajetória de arco e quique, a granada permanece ativa no chão acelerando o piscar até detonar no tempo oficial de 2.0 segundos.
  - Dano e Efeitos: Dano radial em inimigos (46.0), props destrutíveis (56.0) e autoinfligido caso Gabriel permaneça no raio (30.0), respeitando o poise do chefe Alessandro (não causa queda no chefe, apenas em capangas comuns).

- **Combo Exclusivo de 4 Movimentos com Botão Principal (`J`)**:
  - `Passo 1 (Disparo Rápido)`: 1 projétil balístico, dano efetivo 14.0, alcance 280 px, profundidade 24 px, startup 0.03s, active 0.08s, recovery 0.20s, hitstop 2 frames, sem knockdown.
  - `Passo 2 (Rajada Dupla)`: 2 projéteis semiautomáticos intervalados por 0.06s, dano efetivo 7.0 cada (14.0 total), alcance 300 px, profundidade 26 px, startup 0.04s, active 0.10s, recovery 0.24s, hitstop 2 frames, sem knockdown.
  - `Passo 3 (Pistolada / Coronhada)`: Golpe corpo a corpo físico desferido com a coronha da arma utilizando o componente `MeleeAttack` (`is_projectile = false`), dano efetivo 12.0, alcance 75 px, profundidade 28 px, startup 0.03s, active 0.10s, recovery 0.16s, hitstop 3 frames, sem knockdown.
  - `Passo 4 (Rajada Final)`: 1 projétil balístico pesado com recuo, dano efetivo 24.0, alcance 320 px, profundidade 30 px, startup 0.05s, active 0.12s, recovery 0.40s, hitstop 5 frames, causando **Knockdown** garantido.
  - `Hit Confirmation Estrito para o Finisher (Passo 4)`: O Passo 4 só é executado caso o Passo 3 (ataque físico de coronhada) confirme acerto em um inimigo vivo (`_gabriel_step3_confirmed = true`). Se o Passo 3 errar, atingir apenas props ou se a janela expirar, pressionar `J` reinicia no Passo 0 (Disparo Rápido). Projéteis atrasados e ataques contextuais jamais confirmam o Passo 3.
  - `Golpe Contextual Melee Defensivo`: Ao pressionar `J` sem combo ativo (`_combo_window_timer <= 0.0`) na presença de inimigo vivo, alinhado e próximo (alcance $\le 85$ px, profundidade $\le 24$ px), Gabriel desfere a coronhada imediatamente em vez de atirar. Trata-se de recurso isolado para abrir espaço: não abre janela de combo e não confirma o Passo 4.
  - `Compromisso de Recuperação & Buffer de Entrada`: Para evitar tiros e recuos sem custo, Gabriel não cancela a recuperação de seus ataques com novas pressões de `J`; comandos dados durante o golpe são bufferizados e executam apenas ao fim do ciclo de recuperação. Guilherme preserva o cancelamento de recuperação tradicional.
  - `Compensação de Offset do Cano (Muzzle Offset)`: O alcance máximo de viagem do projétil subtrai o deslocamento do marcador do cano (`maxf(20.0, raw_range - muzzle_offset_x)`), assegurando que o tiro alcance rigorosamente a distância pretendida a partir da origem do jogador.
  - `Blindagem Estrita de Alvos`: O projétil rejeita nós nos grupos `player`, `npcs`, `civilians` e `allies`, bem como inimigos mortos (`is_dead = true`) ou props quebrados (`is_broken = true`), atingindo apenas alvos válidos e consumindo-se em um único impacto.
  - `Prioridade de Coleta Contextual`: Ao pressionar `J` perto de um consumível de vida (`coca_pickup`), a coleta do item tem prioridade estrita sobre o combate.

- **Mobilidade, Dash Evasivo (`Space` / `attack_aerial` / Botão Dash) & Disparo em Movimento**:
  - Velocidades calibradas: `speed_x = 260.0`, `speed_y = 190.0` que, multiplicadas pelo modificador de Velocidade 4 ($1.30\times$), entregam exatamente 338.0 px/s horizontal e 247.0 px/s vertical.
  - **Substituição Exclusiva do Pulo**: Gabriel não possui pulo convencional. O comando anteriormente associado ao pulo (`Space`, Gamepad A ou botão touch dedicado `button_dash.png`) aciona o **Dash Evasivo Aprimorado** (`execute_dash()`).
  - **Parâmetros Mecânicos do Dash Aprimorado**:
    - Distância horizontal ampliada: **270 px** (faixa 260 a 280 px) em **0.34 s** (velocidade média de ~794 px/s; vertical proporcional 2.5D de ~580 px/s).
    - Curva de Aceleração Explosiva: taxa instantânea $\text{accel} = 1.40 - 0.80\tau$ ($\tau \in [0, 1]$), com arrancada explosiva de ~1111 px/s desacelerando de forma contínua e suave até ~476 px/s.
    - Janela de Invulnerabilidade Total (Iframes): ativa nos primeiros **0.12 s** de deslocamento (`_is_invulnerable = true`), anulando qualquer dano.
    - Proteção de Atravessamento Corporal (Phasing): durante todo o deslocamento ativo ($t < 0.34\text{ s}$), colisões corporais e golpes melee dos adversários não interrompem nem ferem Gabriel. Projéteis, perigos ambientais (hazards) e ataques especiais continuam aplicando dano após os 0.12s.
    - Recarga (Cooldown): **0.80 s** contados a partir da ativação (impede loops contínuos de esquiva).
    - **Dois Dash Seguidos (Double Dash)**: Gabriel pode encadear até 2 dashes consecutivos caso pressione o comando de Dash (`Space`, Gamepad A ou Touch) duas vezes antes do término do tempo de recarga do primeiro dash (`_dash_count` até 2). Ao utilizar o segundo dash (ou ao expirar a recarga sem um segundo dash), a recarga completa de 0.80s é aplicada para restaurar as cargas.
    - Recuperação: **0.08 s** pós-deslocamento antes de retornar ao estado `NORMAL`.
    - Dano: nenhum (mobilidade tática e fuga de cercos).
    - Capacidade de Atravessar Adversários (Phasing): Gabriel passa livremente por inimigos no trajeto sem ser travado nem empurrá-los.
    - Bloqueio Estrito por Barreiras Físicas: paredes sólidas (Layer 2), limites do cenário e props sólidos bloqueiam rigidamente o deslocamento do Dash.
    - Resolução Segura de Sobreposição Pós-Dash: caso termine na mesma coordenada de um adversário ($|dx| < 24$ px e $|dy| \le 18$ px), um afastamento de segurança (28 px horizontal) posiciona Gabriel de forma limpa, evitando travamentos mútuos.
    - Efeito Visual de Sombra (Afterimage): projeta de 3 a 5 silhuetas residuais translúcidas (~0.068s de intervalo) reproduzindo a pose exata do sprite com tintura esmeralda (`#00FF66` / Color(0.40, 1.15, 0.80, 0.58)), esvanecendo via Tween em 0.12s.
    - Sincronização de Animação: animação dedicada `dash` composta por 6 quadros (`dash_01.png` a `dash_06.png`) a 18.0 FPS.
    - Direcional: segue a entrada direcional (eixos X e Y) ou a orientação atual (`facing_direction`) na ausência de comando.
  - **Disparo em Movimento (Strafing / Kiting)**:
    - Nos Passos 1 e 2 do combo principal (`shot_1` e `shot_2`), Gabriel pode se movimentar e atirar simultaneamente, preservando a velocidade de locomoção e a reprodução da animação de disparo.
    - O Passo 3 (coronhada corpo a corpo) e o Passo 4 (rajada pesada com recuo) firmam os pés no solo para garantir comprometimento de impacto e leitura tática clara.
  - **Isolamento e Compatibilidade**:
    - Guilherme, André e demais personagens mantêm o pulo tradicional, a voadora com salto aéreo e o combate físico no solo inalterados.

- **Efeitos Sonoros Dedicados (SFX) e Apresentação Cinematográfica do Gabriel**:
  - `SFX_GABRIEL_TIRO_1` (`res://assets/audio/sfx/tiro1.mp3`): Disparo simples (Passo 0) e primeiro tiro da rajada dupla (Passo 1).
  - `SFX_GABRIEL_TIRO_2` (`res://assets/audio/sfx/tiro2.mp3`): Segundo tiro da rajada dupla (Passo 1 sincronizado a 0.16s) e tiro potente com recuo (Passo 3).
  - `SFX_GABRIEL_CORONHADA` (`res://assets/audio/sfx/coronhaada.mp3`): Empunhadura e saque da arma na transição do neutro para o ataque, e som de golpe físico do Passo 2 (coronhada / pistolada).
  - `SFX_GABRIEL_DASH` (`res://assets/audio/sfx/dash_gabriel.mp3`): Som de propulsão rápida do Dash acionado no instante do comando.
  - Sincronização Precisa: Sons de disparo ocorrem no momento da criação de cada projétil (`_spawn_single_bullet`), evitando loops ou reproduções duplicadas de rajada completa. Sons de impacto nos adversários (`play_impact_sound`) permanecem preservados e desacoplados dos disparos.
  - Apresentação Cinematográfica do Especial: Arte oficial `assets/sprites/characters/gabriel/especial1_gabriel.webp` vinculada em `resources/heroes/gabriel_data.tres` (`special_presentation_texture`) e resolvida na classe `SpecialPresentation`.

### 4. Normalização da Jogabilidade do Gabriel em Situações Especiais
- **1. Evasão do Chefe Alessandro contra Tiros de Gabriel (`boss_alessandro_enhanced.gd`)**:
  - Alessandro reconhece projéteis de Gabriel (`damage_type == "projectile"`) sob a mesma regra de evasão que golpes corpo a corpo (`_is_player_evadable_damage()`).
  - Fora de janelas de contra-ataque ou encurralamento, Alessandro aplica exatamente a mesma taxa canônica de 80% de esquiva contra tiros na sua linha de ação ($|\Delta y| \le 48$ px e alcance de disparo até 450 px).
  - Janelas de vulnerabilidade permanecem válidas: o chefe não desvia quando encurralado na parede (limites da arena), após sofrer o 4º acerto do combo ou durante aproximação rápida em alta velocidade pós-esquiva.
- **2. Evasão das Trufas de Alessandro via Dash do Gabriel (`trufa.gd`)**:
  - Enquanto Guilherme evade trufas saltando sobre elas (`_is_jumping`), Gabriel não pula e utiliza seu Dash Evasivo (`execute_dash()`).
  - Ao executar o Dash (`is_dashing() == true` ou `_is_dashing == true`), a trufa colide de forma intangível, exibindo o texto arcade "MISS" dourado flutuante e sendo consumida sem causar dano ou interrupção a Gabriel.
- **3. Dano de Projéteis nos Veículos da Fase Bônus (`player_bullet.gd` / `destructible_prop.gd`)**:
  - Os disparos da pistola de Gabriel causam dano balístico direto nos carros da Garagem Bônus (`BonusCarOrange`, `BonusCarBlue`) e demais props destrutíveis na cena.
  - O sistema de projéteis (`_on_body_entered`) não consome o tiro como obstáculo inerte de cenário ao atingir objetos dos grupos `destructibles`, `destructible_props` e `vehicles`, encaminhando para o contrato `take_damage()`.
  - Tolerância de profundidade expandida para 52 px e mapeamento via `get_closest_contact_point()` / `get_impact_point()` garantem detecção limpa do impacto ao longo de todo o perímetro do veículo.

---

## 42. ESTÁGIO 02 (FASE 2-1 · RUMO À HAPPEN) & CONTRATO NARRATIVO DE ENTRADA
`STATUS: IMPLEMENTED`

### 1. Linha Narrativa Canônica e Tom de Diálogo do Estágio 02:
- **Apresentação do Mistério pós-Garagem (`res://resources/story/story_intro_stage2.tres`)**:
  - `Evento 1 (Ligação do Sérgio)`: Sérgio telefona para Gabriel durante o churrasco avisando que a máquina arcade na sala secreta ligou sozinha e exibiu um local desconhecido na tela.
  - `Evento 2 (Revelação da Máquina)`: Revelação silenciosa em tela cheia da máquina mostrando o local (a antiga pizzaria Happen perto da Vila Ema).
  - `Evento 3 (Decisão de Investigação)`: Gabriel e Guilherme decidem ir até o local para investigar a origem da anomalia temporal.
- **Entrada na Fase 2-1 (`res://resources/story/story_phase2_1_entry.tres`)**:
  - O grupo desembarca na avenida em direção à Happen com os quatro amigos e Alessandro reintegrado. As falas estabelecem dinâmica imediata e natural:
    - **ALESSANDRO**: *"Vamos juntos. Ninguém se separa."* (Tom protetor, focado e compenetrado após recuperar a consciência no Beco).
    - **GUILHERME**: *"..."* (Silêncio analítico e vigilante, observando a rua e os perigos).
    - **ANDRÉ**: *"O que ele falou?"* (Espontaneidade bem-humorada, aliviando a tensão típica de grupo de velhos amigos).
    - **GABRIEL**: *"Não sei. Mas ele já tá indo."* (Pragmatismo descontraído e ação rápida, dando o sinal de avanço para a luta).

### 2. Padrão Arquitetural de Diálogos In-Game (`StorySequence` & `NarrativeDirector`):
- **Agrupamento Unificado de Falas**: Recursos `.tres` com múltiplos oradores contínuos sobre o mesmo cenário DEVEM agrupar as falas em um único evento de diálogo (`StoryEvent`), utilizando os arrays sincronizados `texts: Array[String]` e `speakers: Array[String]`. É proibido desmembrar falas sequenciais em sub-recursos isolados quando compartilham o mesmo background, evitando recarregamentos e cortes bruscos de transição.
- **Diretor Especializado com Suporte a Alessandro (`narrative_director_stage2_happen.tscn`)**:
  - O componente estende a resolução de avatares com `portrait_alessandro.png` (72×72px / 96×96px no mobile), garantindo que os cinco personagens (Guilherme, Gabriel, André, Juliana e Alessandro) exibam seus retratos em alta fidelidade.
- **Pausa de Jogo durante a Cinemática**:
  - Ao entrar na fase pela primeira vez, a árvore é pausada (`get_tree().paused = true`), congelando spawners de inimigos, combate e jogador enquanto o diálogo estiver ativo.
- **Blindagem de Não-Repetição no Fluxo da Sessão (`has_seen_phase2_1_intro`)**:
  - O `GameSession` mantém a flag booleana `has_seen_phase2_1_intro`.
  - Ao concluir ou pular a fala de entrada pela primeira vez, a flag passa para `true` e é persistida no arquivo de campanha.
  - Reiniciar a fase com `[R]`, sofrer Game Over com Retry ou recarregar a cena jamais repete o diálogo, liberando imediatamente o combate e a música da fase.
  - O fluxo "Novo Jogo" (`reset_session()`) zera a flag para que uma nova campanha exiba a apresentação normalmente.

---

## 43. HELD ITEM PROFILE — PERFIL DECLARATIVO DE ITENS EQUIPÁVEIS
`STATUS: IMPLEMENTED`

### 43.1. Responsabilidade dos componentes
- `HeldItemProfile` (`scripts/items/held_item_profile.gd`) é o `Resource` declarativo de cada objeto equipável. Ele guarda textura, escala, rotação, offset visual relativo à mão, tipo de empunhadura, animação opcional, atributos opcionais de combate, durabilidade, arcos de golpe e reações a dano.
- `HeldItemComponent` (`scripts/components/held_item_component.gd`) é responsável pela composição visual do objeto equipado, pela apresentação da mão/antebraço em primeiro plano e pela reação a quedas/knockdown do portador.
- `HeldItemCombatComponent` (`scripts/components/held_item_combat_component.gd`) adapta os atributos do perfil ao `MeleeAttack` canônico do jogador, gerencia o ciclo de durabilidade/desgaste e anima arcos de golpe visual. Não duplica hitboxes, busca de alvos, `DamageInfo`, dano ou feedback.
- Pickups concedem e removem perfis; não devem adicionar sprites soltos ao Player nem duplicar a lógica do componente.

### 43.2. Separação obrigatória entre socket do personagem e offset do item
- Os sockets anatômicos pertencem ao herói e são declarados no seu recurso declarativo `HeroData` (`hand_socket_offset` e `grip_rect`). O componente `HeldItemComponent` consulta prioritariamente o `HeroData` do herói ativo, mantendo dicionários internos apenas como fallback de segurança.
- Heróis futuros (André, Juliana, Alessandro) declaram sua própria anatomia no seu `.tres` sem exigir edição de código no componente.
- `HeldItemProfile.hand_offset`, `visual_scale` e `rotation_degrees` são específicos de cada objeto e sempre relativos ao socket anatômico.
- A posição resultante é `socket_do_personagem + offset_do_perfil`. Nunca gravar um ajuste de garrafa, faca, bastão ou barril dentro do socket global de Guilherme/Gabriel.
- Equipar outro item deve substituir o perfil anterior e recalcular a posição a partir do socket original. É proibido acumular offsets ou alterar `Visual.position`, escala física, origem dos pés ou transform do `CharacterBody2D` para corrigir um item.
- `equip_item()` permanece como API de compatibilidade para pickups antigos. Novos itens DEVEM utilizar `equip_profile(profile)`.
- O componente mantém `TEXTURE_FILTER_NEAREST`, Z relativo 0 e hierarquia sob `Player/Visual`, preservando flip, escala de profundidade e Y-Sort do ator.

### 43.3. Contrato dos perfis e empunhadura
- Campos de identificação: `item_id`, `display_name` e `texture`.
- Campos de apresentação: `visual_scale`, `hand_offset`, `rotation_degrees` e `grip_mode`.
- `GripMode.SINGLE_HAND` é utilizado para objetos de uma mão, como garrafas, facas e armas curtas.
- `GripMode.TWO_HANDS` permite configurar `secondary_hand_offset`, `secondary_hand_texture` e `secondary_hand_scale`. Objetos grandes, como barris, devem utilizar segunda mão quando a arte/pose correspondente estiver disponível.
- `hold_animation` é opcional e só pode ser executada quando existir no `SpriteFrames` do personagem. A ausência da animação não pode bloquear a coleta/equipamento.
- Perfis inválidos (sem ID, textura ou escala positiva) não podem ser equipados.
- Cada objeto possui seu próprio `.tres` em `resources/items/held_item_profiles/`. O primeiro exemplo integrado é `soda_glass_bottle.tres`.

### 43.4. Contrato de combate, durabilidade e arcos visuais
- `HeldItemCombatComponent` conecta-se aos sinais `MeleeAttack.attack_phase_changed`, `attack_started`, `attack_ended` e `target_hit`.
- Antes da janela ativa, o componente salva o estado original do `MeleeAttack` e aplica dano, alcance, tolerância de profundidade, dimensões/offset da hitbox, knockback, hitstun, hitstop, regiões anatômicas, impacto, permissão para props e máscara de obstáculos declarados no perfil.
- Quando `override_attack_timing = true`, startup, active e recovery do perfil são sincronizados às fases oficiais do `MeleeAttack`. Caso contrário, os tempos do personagem são preservados.
- Ao entrar em `INACTIVE`/`attack_ended`, todos os valores originais são restaurados, inclusive cooldown e dimensão da hitbox. Mudança ou remoção de item durante um golpe deve ser aplicada somente após o ciclo de ataque terminar.
- A voadora (`jump_atk`) mantém os atributos próprios configurados pelo `PlayerController`; o perfil de arma não pode sobrescrever dano, alcance ou temporização do ataque aéreo.
- **Durabilidade & Desgaste**: `max_durability: int` (-1 = indestrutível; > 0 = acertos permitidos). `breaks_on_hit: bool` força quebra no 1º hit confirmado. Ao esgotar durabilidade ou quebrar, emite som de impacto/estilhaço via `CombatFeedback`, limpa o perfil e desequipa o item.
- **Arcos de Ataque Visuais (`swing_arc_enabled`)**: Durante a fase ativa de ataque, interpola suavemente a rotação do sprite entre `swing_start_angle` e `swing_end_angle`, restaurando a rotação neutra ao concluir ou cancelar o golpe.
- **Prioridade de Combate de Gabriel**: Quando Gabriel empunha um item com `attack_enabled == true`, os disparos de projéteis de pistola nos passos de combo são suprimidos (`_is_holding_combat_item()`), priorizando o golpe físico da arma branca.
- **Rastreamento Vertical do Prompt em Salto**: Quando o jogador segura um item e salta no ar, o botão contextual "Arremessar" sincroniza dinamicamente sua coordenada vertical com `Player/Visual.position.y`, mantendo-se sempre sobre a cabeça do herói durante todo o voo e pouso.
- **Parábola de Arremesso Realista e Estilhaçamento**: A garrafa e projéteis arremessáveis utilizam física balística tensa (`speed = 540.0`, `flight_arc_height = 38.0`, `landing_drop = 32.0`) simulando arremesso direto de combate. Ao colidir com alvos ou corpos sólidos do mapa (Layer 2), executam sequência cadenciada de 3 flashes brancos perceptíveis (~0.46s) antes do estilhaçamento e remoção.

### 43.5. Reação a dano e knockdown (Drop on Hit)
- Ao sofrer atordoamento crítico com queda (`FALL`/knockdown) ou morte, o `HeldItemComponent` ouve a transição de estado e dispara automaticamente `drop_item()`.
- Se o perfil definir `ground_pickup_scene`, a cena correspondente é instanciada no solo com deslocamento direcional contrário ao impacto. Se `ground_pickup_scene == null`, o item é desequipado de forma segura sem travamentos.

### 43.6. Testes obrigatórios
- `tests/held_item_profile_combat_test.gd` valida equipamento, substituição sem acumular offsets, socket anatômico imutável, aplicação/restauração dos atributos de `MeleeAttack` e suporte a segunda mão.
- `tests/held_item_advanced_features_test.gd` valida resolução de sockets via `HeroData`, desequipamento em `FALL`, ciclo de durabilidade/quebra de armas, arcos visuais de ataque e supressão de tiros de Gabriel quando armado com arma branca.

---

## 44. PRIORIDADE VISUAL GLOBAL PARA SALTOS E VOADORAS
`STATUS: IMPLEMENTED WITH LIMITATION`

- `scripts/components/aerial_visual_priority_component.gd` é instanciado uma única vez na cena canônica `scenes/actors/player/player.tscn`. Mapas que instanciam essa cena herdam a mesma regra, sem lógica duplicada por fase.
- Quando `_is_jumping == true` (incluindo a voadora), somente `Player/Visual` recebe `z_index = 1` relativo à raiz. A arte do personagem passa a ser desenhada acima dos props caminháveis em Z 0, como bombas e pilastras que anteriormente podiam cobrir o chute.
- `CharacterBody2D`, coordenada global dos pés, `CollisionShape2D`, hurtbox, hitbox, navegação, velocidade e Y-Sort permanecem intocados. A prioridade é visual, não uma alteração de física ou atravessamento de objetos.
- A sombra é mantida no plano visual do chão (Z efetivo 0) durante a elevação. Ao voltar ao estado de solo, `Visual` retorna a Z 0 automaticamente.
- `Foreground` continua na camada oficial Z 10 e pode cobrir o personagem quando a composição do mapa exigir.
- Não aplicar Z absoluto nem prioridade permanente a personagens no chão. A regra é ativada/desativada pelo estado de salto, nunca por timer fixo.
- `tests/aerial_visual_priority_test.gd` valida Z aéreo, restauração ao pousar e imutabilidade da raiz física.

---

## 45. COLISÃO FÍSICA DOS ENGRADADOS DE BEBIDA
`STATUS: IMPLEMENTED WITH LIMITATION`

- `scenes/items/gas_bottle_crate.tscn` possui um `StaticBody2D` chamado `SolidBody`, com `collision_layer = 2` (Mundo Sólido) e `collision_mask = 1` (Atores).
- O volume físico inicial utiliza `RectangleShape2D` de `Vector2(76, 52)`, posicionado em `Vector2(0, -26)` em relação à âncora de chão da raiz. A origem da cena permanece na base de contato usada pelo Y-Sort.
- O colisor cobre a região inferior do engradado e bloqueia o Player sem alterar o sprite, offset visual ou área de interação.
- `PickupArea` permanece independente com `collision_layer = 0` e `collision_mask = 1`, servindo apenas para proximidade/interação. Um `Area2D` não substitui um corpo físico sólido.
- A interação canônica `register_interactable` / `unregister_interactable` / `interact(player)` permanece separada da colisão física. O jogador deve conseguir se aproximar e pegar a bebida sem atravessar o volume sólido do engradado.
- Novos pickups que representem objetos físicos do cenário devem declarar seu próprio `StaticBody2D`/`PhysicsBody2D` e configurar layers/masks de acordo com a Seção 17. Sensores de coleta, triggers e corpos sólidos não devem ser misturados.
- `tests/gas_bottle_crate_collision_test.gd` valida o corpo, layer/mask, dimensão e separação do sensor.

---

## 46. FRENTISTA NPC INTERATIVO E DIÁLOGO
`STATUS: IMPLEMENTED`

### 46.1. Contrato de Interação
- O Frentista do Posto Ipiranga (`scenes/actors/frentista_npc.tscn`) utiliza o script `scripts/actors/frentista_interactable.gd`, que estende `BaseNPC`.
- Ao entrar na árvore, cria programaticamente:
  - **ExclamationIcon**: Label `"!"` com fonte arcade dourada (`Color(0.94, 0.75, 0.39)`) posicionada acima da cabeça do NPC (`Y < -240`), com animação de oscilação vertical contínua (bobbing senoidal de 10px, período 1.1s).
  - **InteractionArea**: `Area2D` retangular (`220×110 px`) com `collision_mask = 1` (Atores) para detectar proximidade do jogador.
- Quando o jogador entra na área de interação, o Frentista registra-se como `interactable` via `register_interactable(self)`, seguindo o contrato oficial do `PlayerController`.
- Ao pressionar J, o `PlayerController` chama `interact(player)`, que abre o diálogo canônico e coloca o NPC em estado `EVENT` (parado).

### 46.2. Diálogo e Pausa de Cena
- `scripts/events/frentista_dialogue.gd` estende `Map4OpeningDialogueEvent` com o padrão oficial de pausa de cena (`get_tree().paused = true`) e processo independente (`process_mode = PROCESS_MODE_ALWAYS`):
  - Enquanto a caixa de diálogo está aberta, o jogo e o jogador ficam pausados (jogador não se move).
  - O diálogo divide-se em exatamente duas caixas sequenciais:
    - **Caixa 1**: "Aqui é o posto Ipiranga, não sei informar onde fica a HAPPEN."
    - **Caixa 2**: "Mas cuidado! Sábado a noite tem muitos baderneiros nessa rua."
  - Aceita avanço e skip de typewriter via Enter, Espaço, Touch, Gamepad e tecla J.
  - Ao fechar o diálogo, a cena é despausada (`get_tree().paused = false`), restaurando a movimentação e física do jogador.
- Utiliza `StandardDialogueBox` (moldura 9-patch, typewriter, skip instantâneo).
- Quando o NPC não possui retrato (`portrait: null`), o `TextureRect` do retrato é ocultado automaticamente.
- Ao fechar o diálogo, o NPC retorna ao estado padrão (`IDLE`/`WANDER`).

### 46.3. Testes
- `tests/gas_station_bottle_test.gd` valida existência do ícone de exclamação, posição vertical, área de interação e contrato `interact`.

---

## 47. ESTOQUE ILIMITADO DOS ENGRADADOS DE BEBIDA
`STATUS: IMPLEMENTED`

- Os engradados de garrafa (`GasBottleCrate`) possuem estoque ilimitado: a variável `bottles_remaining` não é decrementada ao pegar uma garrafa.
- O jogador pode pegar, arremessar e pegar novamente sem que o engradado esgote.
- As verificações de `bottles_remaining > 0` continuam ativas por segurança, mas o estoque inicial é preservado indefinidamente.
- `tests/gas_station_bottle_test.gd` valida que o estoque permanece inalterado após coleta.

---

## 48. VÍDEO DE TRANSIÇÃO DA PADARIA (ANDRÉ - FASE 2-1)
`STATUS: IMPLEMENTED`

### 48.1. Contrato e Posicionamento do Trigger
- Localização no cenário Fase 2-1 (`map_5.tscn`): a porta da padaria situa-se em $X = 1380$ (entre o hidrante em $X = 1183$ e a placa lateral em $X = 1553$).
- O trigger `BakeryVideoTrigger` é um `Area2D` com:
  - `collision_layer = 0`, `collision_mask = 1` (detecta apenas o Player).
  - `CollisionShape2D` com largura de 64px e altura cobrindo a faixa vertical transitável da calçada e rua (`lane_height`, ~$Y = 401$ até $Y = 662$).
  - Centralizado em $X = 1380 \times \text{art\_scale.x}$ e $Y = \text{lane\_center}$.
- **Garantia de 1x**: A variável booleana `_andre_bakery_video_played` (em `map_5_stage2.gd`) impede que o vídeo seja disparado mais de uma vez na mesma fase. Entradas subsequentes são ignoradas.

### 48.2. Execução da Cutscene de Vídeo
- Classe `Map5BakeryCutscene` (`scripts/events/map5_bakery_cutscene.gd`):
  - Estende `CanvasLayer` com `layer = 126` e `process_mode = PROCESS_MODE_ALWAYS`.
  - Pausa imediatamente a árvore (`get_tree().paused = true`), congelando gameplay, inimigos e jogador.
  - Exibe o vídeo `res://assets/videos/video_fase2_1_andre.ogv` (ou `res://assets/videos/stage2/video_fase2_1_andre.ogv`) em formato 16:9 (`AspectRatioContainer`).
  - `VideoStreamPlayer` com `loop = false`.
  - Permite pular a qualquer instante com Espaço, Enter, J, Botões de Gamepad ou Toque na tela.
  - Ao concluir ou pular, restaura o estado de pausa original (`tree.paused = _tree_was_paused`), libera os inputs do buffer de ações para evitar socos ou pulos acidentais ao voltar, e remove a si mesma com `queue_free()`.

### 48.3. Testes
- `tests/gas_station_bottle_test.gd` valida o nó `BakeryVideoTrigger`, camada/máscara, posicionamento em frente à padaria, disparo 1x exclusivo, pausa de cena e limpeza de inputs.

---

## 49. NOVOS EFEITOS SONOROS DE AMBIENTAÇÃO E COMBATE (SFX)
`STATUS: IMPLEMENTED`

### 49.1. Quebra de Garrafa no Cenário (`garrafa_quebrando.mp3`)
- Localização do asset: `res://assets/audio/sfx/garrafa_quebrando.mp3`.
- Constante canônica em `CombatFeedback`: `SFX_GARRAFA_QUEBRANDO`.
- Método de disparo: `CombatFeedback.play_bottle_break(context_node)` ou via `play_impact_sound(context_node, "glass_shatter")`.
- Comportamento:
  - Disparado pelo projétil da garrafa (`GasBottleProjectile`) no Map 5 ao colidir com qualquer corpo sólido/obstáculo do mapa (`_hit_map_obstacle`) ou ao aterrissar no chão no limite de voo (`_break_bottle`).
  - Disparado também no impacto contra alvos destrutíveis e inimigos comuns.

### 49.2. Abertura de Latinha ao Curar (`abrir latinha.mp3`)
- Localização do asset: `res://assets/audio/sfx/abrir latinha.mp3`.
- Constante canônica em `CombatFeedback`: `SFX_ABRIR_LATINHA`.
- Método de disparo: `CombatFeedback.play_can_open(context_node)` ou via `play_pickup_sound(context_node, "latinha")` / `play_pickup_sound(context_node, "coca")`.
- Comportamento:
  - Disparado ao consumir qualquer item de cura baseado em lata nos cenários (Map 2: Coca; Map 3: Coca e Guaraná).
  - Executado em `CocaPickup.try_consume(player)` quando a vida é efetivamente recuperada pelo jogador.

### 49.3. Reação de Arroto do Bêbado (`arroto.mp3`)
- Localização do asset: `res://assets/audio/sfx/arroto.mp3`.
- Constante canônica em `CombatFeedback`: `SFX_BEBADO_ARROTO`.
- Método de disparo: `CombatFeedback.play_bebado_burp(context_node)` ou via `play_impact_sound(context_node, "arroto")`.
- Comportamento:
  - Disparado quando o jogador arremessa a garrafa de refrigerante no inimigo Bêbado (`GasBottleProjectile._try_hit` atingindo `BebadoEnemy` ou nós do grupo `"bebado"`).
  - O dano é aplicado e o áudio de arroto é acionado imediatamente sobre o ator do Bêbado, sincronizado ao efeito de estilhaçamento da garrafa.
  - Também suportado defensivamente em `BebadoEnemy.take_damage` para qualquer fonte de dano do tipo `"bottle"` ou `"bottle_projectile"`, evitando duplicações por meio da flag `burp_played` em `DamageInfo`.

### 49.4. Testes
- `tests/test_new_sfx_features.gd` valida integridade dos 3 arquivos de áudio, resolução das rotinas em `CombatFeedback`, consumo com áudio de latinhas no Map 2/3, quebra física no Map 5 e reação de arroto do Bêbado.

---

## 50. AJUSTES DE COMBATE, VEÍCULOS E SPAWN DE MAPA
`STATUS: IMPLEMENTED`

### 50.1. Aumento de Dano e Knockdown Obrigatório no Especial
- Dano base do Golpe Especial aumentado para 110.0 (anteriormente 60.0/62.5). Dano em props destrutíveis aumentado para 90.0 (anteriormente 50.0). Força de knockback calibrada para 220.0.
- **Regra de Knockdown Inviolável**: O especial aplica `can_knockdown = true` e `damage_type = "special"` / `impact_profile = "special"`.
- Em `enemy_ai.gd`, `_on_damaged_info` garante que qualquer dano do tipo especial ignore resistências de queda de tanques e chefes, forçando transição imediata para `State.FALL` e reprodução da animação `"fall"`.
- Em `bebado_enemy.gd` e `boss_bebado.gd`, `take_damage` não permite que o inimigo esquive (`dodge`) de golpes especiais, garantindo dano total e queda imediata.

### 50.2. Rebalanceamento dos Carros da Fase Bônus (Tempo Limite 40s)
- Vida máxima do Fiesta Laranja (`scenes/props/bonus_car_orange.tscn`) e do Escort Azul (`scenes/props/bonus_car_blue.tscn`) reduzida de 1350.0 para 540.0 cada (total combinado: 1080.0 HP).
- Esse valor permite a destruição completa de ambos os veículos dentro dos 40 segundos da rodada (`round_duration = 40.0`) com qualquer herói:
  - **Guilherme** (~52 DPS): necessita de ~20.6s de ataque contínuo (~25-27s totais incluindo deslocamento).
  - **Gabriel** (~42 DPS): necessita de ~26.0s de ataque contínuo (~31-33s totais incluindo deslocamento).
- O cálculo visual dos 6 estágios de lataria (`damage_stage_textures`) em `destructible_prop.gd` adapta-se proporcionalmente ao novo `max_health` sem quebra estética.

### 50.3. Prevenção de Voadora e Dash Acidentais no Início do Mapa
- A tecla de confirmação de menus e telas de carregamento (`KEY_SPACE` / Botão A do Gamepad) coincide com a ação de salto / voadora (`jump` / `attack_aerial`) do Guilherme e com o Dash Evasivo do Gabriel.
- `PlayerController` implementa um período de carência no início de fase (`_spawn_input_cooldown = 0.20s`), liberando todas as ações (`Input.action_release`) e ignorando entradas de combate nos primeiros 200ms após o spawn.
- `BaseLevel._ready()`, `LoadingScreen` e `MapMenu` executam a liberação formal de ações antes e depois da transição de cena, impedindo que inputs pressionados em telas anteriores acionem voadora ou dash indevidos ao entrar no mapa.

---

## 51. ARQUITETURA VISUAL E OCLUSÃO DA SET PIECE DA CAMINHONETE (FASE 2-1)
`STATUS: IMPLEMENTED`

### 51.1. Direção de Arte e Oclusão em Três Planos (2.5D Arcade Gold Standard)
- Na set piece da caminhonete da Fase 2-1 (`scripts/events/map5_truck_attack_sequence.gd`), os três punks ocupantes da caçamba deixam de ser renderizados sob a carroceria opaca do veículo (o que causava a impressão incorreta de estarem agachados no asfalto/embaixo da caminhonete).
- A composição visual adota a arquitetura canônica de **Três Camadas de Profundidade**:
  1. **Plano 1 — Chassi / Cabine de Fundo (`_truck_full_sprite`)**: Arte completa da caminhonete (`truck_full.png`), contendo cabine, vidro traseiro, trilho traseiro, piso da caçamba e rodas.
  2. **Plano 2 — Ocupantes / Punks (`_punks`)**: Instanciados como filhos do veículo e ancorados no piso interno da caçamba via `PUNK_BED_OFFSETS`:
     - Punk 1 (traseira/esquerda da caçamba): `Vector2(-207.0, -118.0)`
     - Punk 2 (centro/fundo da caçamba): `Vector2(-150.0, -128.0)`
     - Punk 3 (dianteira/junto à cabine): `Vector2(-93.0, -118.0)`
     - Com esta elevação, mais de 85% da silhueta dos punks (tronco, peitoral, braços, cabeça e boné) fica plenamente visível acima da lateral da caçamba, preservando a leitura heróica e clara das animações de arremesso de pedra (`pegar_pedra`, `telegraph_arremesso`, `arremesso`) e reação a dano (`hit`, `derrotado_caçamba`).
  3. **Plano 3 — Primeiro Plano / Borda Frontal da Caçamba (`_truck_bed_foreground_sprite`)**: Camada dedicada de primeiro plano (`res://assets/sprites/stage2/truck_attack_sequence/truck/truck_bed_foreground.png`), contendo a lataria externa da lateral da caçamba e o trilho frontal mais próximo da câmera. Ela oclui naturalmente apenas os pés e canelas dos punks, conferindo solidez, peso e ancoragem física definitiva "em cima da caçamba".

### 51.2. Hurtbox dos Punks e Balística de Garrafas e Pedras
- `Map5TruckAttackPunk` mantém colisor `Hurtbox` (Layer 4) com `CapsuleShape2D` de raio 34.0 e altura 132.0 posicionado em `Vector2(0.0, -62.0)`. A área cobre com generosidade o tronco e cabeça expostos, garantindo detecção precisa das garrafas arremessadas em arco pelos heróis da calçada.
- O projétil de pedra (`Map5TruckAttackStone`) é gerado no ponto `Vector2(34.0, -78.0)` relativo ao punk, cruzando a faixa de rua em Y ≈ 478.0 (altura exata do peito do jogador na calçada).
- Ao sofrer dano fatal por garrafa, a pose final `caido_caçamba` mantém o punk deitado no piso interno, visível parcialmente por trás da borda frontal, reforçando a narrativa e estética beat 'em up clássica.

### 51.3. Proporção Unificada da Caminhonete em Todas as Fases (Chegada, Manobra e Saída)
- Para eliminar a discrepância visual de escala durante a movimentação do veículo (onde a caminhonete encolhia ~31% ao chegar ou sair por alternar para o spritesheet legado), todos os estados (`entrada`, `acelerando`, `cruzeiro`, `freada`, `derrapagem`, `parada` e `saida`) passam a renderizar estritamente a arte completa aprovada (`truck_full.png` e `truck_bed_foreground.png`) na escala canônica `TRUCK_FULL_SCALE = 0.34`.
- A rotação de derrapagem (-3.2° a -4.0°), deslocamentos e fumaça continuam sendo manipulados proceduralmente via tweens determinísticos no nó raiz `_truck`, mantendo proporção pixel art 100% contínua e sem pop-in.

### 51.4. Paisagem Sonora e Triggers de Áudio da Set Piece (SFX)
- A set piece conecta os 4 novos efeitos sonoros temáticos diretamente a `CombatFeedback`:
  1. **Motor chegando**: `res://assets/audio/sfx/acelerando.mp3` — disparado em `_move_truck_to_stage()` na aproximação inicial e nos retornos da caminhonete.
  2. **Frenagem e derrapagem**: `res://assets/audio/sfx/frenagem_derrapagem.mp3` — disparado na desaceleração inicial (`_play_intro_arrival_drift`), no drift comemorativo de vitória (`_begin_success_drift`) e na freada de fuga (`_begin_failure_exit`).
  3. **Caminhonete saindo**: `res://assets/audio/sfx/motorchegando.mp3` — disparado na arrancada de fuga / saída de tela (`_begin_exit_sequence`).
  4. **Pedra sendo arremessada**: `res://assets/audio/sfx/pedrada.mp3` — disparado em `Map5TruckAttackStone.launch()` no momento exato em que a pedra sai das mãos do punk e inicia seu arco balístico.

### 51.5. Mecânica de Esquiva dos Punks (50% de Chance de Escape e Feedback "MISS")
- Quando o jogador acerta a garrafa na direção correta e dentro da hurtbox útil do punk, o inimigo possui **50% de chance probabilística (`DODGE_CHANCE = 0.50`) de escapar/esquivar** do impacto direto.
- Em caso de esquiva bem-sucedida:
  1. **Consumo da Garrafa**: A garrafa atinge a caçamba/borda e se quebra no ponto de impacto (`take_damage` retorna `true`), gerando o feedback sonoro de vidro quebrando e faísca sem atravessar o veículo de forma fantasma.
  2. **Texto Flutuante Arcade ("MISS")**: O punk aciona `CombatFeedback.spawn_floating_text(...)`, que instancia um `Label` arcade estilizado (`arcade_bold.ttf`, tamanho 20, contorno escuro e sombra) acima da cabeça do punk (`global_position + Vector2(0, -95)`). O texto executa um pop punch (escala 1.25 → 1.0), sobe suavemente 36px e realiza fade-out determinístico.
  3. **Preservação do Punk e do Contador**: O punk **não** entra em estado de derrota (`_defeated = false`), seu sinal `bottle_hit` **não** é emitido, e o contador de acertos da sequência (`_hits`) não é incrementado. O punk pisca sutilmente e permanece pronto para o ciclo seguinte de arremesso de pedras.
- Em caso de acerto pleno (50% restante): o punk entra no ciclo completo de nocaute (`hit` → `derrotado_caçamba` → `caido_caçamba`) e contabiliza o acerto necessário para o avanço da fase.

### 51.6. Testes Automatizados
- `tests/test_map5_truck_attack_sequence.gd`: valida proporção unificada (`use_full_vehicle = true`), presença dos 4 arquivos de áudio, conexão com métodos de `CombatFeedback`, integridade das rotinas de spawn e balística, além da regra dos 50% de esquiva com feedback "MISS" flutuante.

---

## 52. POLÍTICA DE LIBERAÇÃO DO ESTÁGIO 02 (TESTES GODOT VS. DEPLOY PRODUÇÃO)
`STATUS: IMPLEMENTED`

### 52.1. Diretriz de Acesso em Testes Locais e Bloqueio no Deploy
- **Ambiente de Testes / Editor / Debug (`OS.is_debug_build() == true`)**:
  - Para permitir testes diretos e validação de cena pelos desenvolvedores e testadores, o Estágio 02 (`HAPPEN` / Fase 2-1) pode ser liberado e jogado a partir do Mapa Mestre (`MapMenu`):
    1. Quando `session.unlock_stage_2()` for executado (por exemplo, após concluir a Fase Bônus da Garagem ou em transições de mapa).
    2. No contexto de teste e inspeção `_entry_context == "continue"` ("Continuar").
    3. Pelo atalho de teclado `F9` ou `F10` diretamente no `MapMenu`, que alterna a flag `_debug_stage2_force_unlocked` e libera o Estágio 02 imediatamente para testes de cena sem exigir rejogar todo o Estágio 01.
  - Ao ser liberado em debug:
    - O marcador exibe a tag `"ESTÁGIO 02"` e status `"DISPONÍVEL"`.
    - O botão `btn_play_stage` fica habilitado com o texto `"JOGAR FASE"`.
    - O trajeto entre a Garagem e o Ponto 2 é iluminado em vermelho arcade contínuo (`route_renderer`).
    - Ao confirmar a seleção, carrega diretamente `res://scenes/levels/map_5.tscn` (ou `res://scenes/story/story_stage2_intro.tscn` caso seja entrada de campanha sem ter visto a narrativa).
- **Ambiente de Deploy / Release / Produção (`OS.is_debug_build() == false`)**:
  - O Estágio 02 permanece **estritamente bloqueado** para o público final em builds exportados / produção:
    - `is_stage_unlocked(5)` retorna impreterivelmente `false`.
    - O marcador permanece com o cadeado e tag `"ESTÁGIO 02 (EM BREVE)"`.
    - A cena alvo é omitida (`scene = ""`), garantindo que nenhuma interação de menu consiga acionar a fase antes do lançamento oficial.
    - Na transição pós-Garagem (`MapTransitionStage2`), a conclusão da Fase Bônus finaliza a demonstração encaminhando o jogador para a tela oficial de Créditos (`res://scenes/ui/credits.tscn`).

---

## 53. HAPPEN — SALÃO PRINCIPAL (`MAP_7` / FASE 2-3): LAYOUT, COLISÕES, CAIXA E NAVEGAÇÃO
`STATUS: IMPLEMENTED`

### 53.1. Área Caminhável e Limites Físicos
- **Background**: `res://assets/backgrounds/maps/fase2/Fase2_4.webp` (`2048×705px`), onde o encontro da parede/balcão de pizzas com o piso ocorre em `Y ≈ 413..420`.
- **Faixa Caminhável Canônica**: `WALKABLE_TOP = 440.0` até `WALKABLE_BOTTOM = 680.0` (`240px` de profundidade útil), delimitada em `StaticWorld/WorldBoundaries` por `TopWall` (`Y = 430`), `BottomWall` (`Y = 690`), `LeftWall` (`X = 20`) e `RightWall` (`X = 2028`).
- **`YDepthScaler`**: Calibrado para `far_lane_y = 440.0`, `near_lane_y = 680.0`, `far_scale = 0.82`, `near_scale = 1.0`.

### 53.2. Posicionamento e Colisão dos Props (`World/Props/StaticProps`)
- **Grupo Mesa Retangular (`X ≈ 500`)**: `RectangularTable01` em `(500, 555)` (escala `0.20`, footprint `240×18`), `ChairBehindTable01` encaixada atrás em `(500, 525)`, `ChairFrontLeft01` em `(335, 560)` e `ChairFrontRight01` em `(665, 560)`.
- **Grupo Mesa Redonda (`X ≈ 1060`)**: `RoundTable01` em `(1060, 585)` (footprint `88×16` alinhado ao pedestal central), `ChairBehindTable02` em `(1060, 555)`, `ChairFrontLeft02` em `(965, 590)` e `ChairFrontRight02` em `(1155, 590)`.
- **Cadeiras (`dining_chair_*.tscn`)**: Footprints padronizados em `44×14` (`position = Vector2(0, -7)`) em `Collision` (`StaticBody2D`, Layer 2, Mask 1).
- **SpawnPoints**: `SeatPoint01` `(500, 600)`, `SeatPoint02` `(1060, 495)` e `SeatPoint03` `(1240, 610)` posicionados em áreas livres, sem sobreposição com colisores de cadeiras.

### 53.3. Profundidade do Caixa (`CashierCounter`)
- `CashierCounter` posicionado em `(1660, 495)` com footprint `256×20` (`position = Vector2(0, -10)`), próximo à parede superior sem encostar nela, deixando folga operacional atrás (`Y = 440..475`), passagem frontal ampla (`Y = 495..680`) e corredor livre à direita até a porta do toalete / `ExitArea` (`(1960, 560)`).
- `RegisterSprite` é filho de `CounterSprite` (escala `0.78`, `position = Vector2(77.5, -49)`), evitando conflito interno de `y_sort_enabled` entre balcão e registradora enquanto o conjunto ordena normalmente pela âncora `(0, 0)` contra os atores.
- `CashierSpawnPoint` em `(1690, 466)` (`440 < Y < 495`) garante que o NPC do caixa fique atrás do balcão com folga da parede superior, oclusão natural das pernas e tronco visível acima do tampo.

### 53.4. Malha de Navegação (`map_7_navpoly.tres`)
- Decomposta em **10 polígonos convexos** contíguos cobrindo `[40..2008] × [445..675]` com recortes explícitos de exclusão ao redor do conjunto da mesa retangular (`[305..695] × [508..572]`), do conjunto da mesa redonda (`[935..1185] × [538..602]`) e do balcão do caixa (`[1520..1800] × [465..507]`).

---

## 54. INIMIGO `PIZZA_BRAWLER` — RECORTE MODULAR, ROTINAS DE CENA, GORDURA E PALETAS (`MAP_7`)
`STATUS: IMPLEMENTED`

### 54.1. Sprites Individuais Recortados e Animações (`pizza_brawler_frames.tres`)
- **Fonte Canônica**: `res://assets/sprites/characters/inimigos/pizza_brawler/spritesheet_gorducho_vf.png`, recortada por ilhas 2D em **41 quadros individuais** no formato uniforme `240×220` RGBA em `res://assets/sprites/characters/inimigos/pizza_brawler/frames/` com pés ancorados na linha de base (`y = 220`), somados a **5 quadros** `counter_eat_01..05.png` (visão de costas pegando comida no balcão).
- **Animações Registradas**: `sit_idle` (6), `counter_eat` (5), `getup` (6), `idle` (4), `walk` (6), `attack` / `heavy` / `punch` / `kick` (6), `guard` (2), `hurt` (4), `fall` (4), `downed` (1) e `death` (4), renderizadas em `AnimatedSprite2D` com `texture_filter = 1`, `position = Vector2(0, -110)` e escala nativa `1.0`.

### 54.2. Rotinas Iniciais (`SITTING` e `COUNTER_EATING`) e Despertar para `EnemyAI`
- `PizzaBrawler` (`scripts/actors/pizza_brawler.gd`) estende `EnemyAI` e suporta `IdleRoutine.SITTING` (sentado nas 6 cadeiras de `map_7.tscn`, `sit_idle` → `getup` → `COMBAT`) e `IdleRoutine.COUNTER_EATING` (`PizzaBrawler_Counter` em `(1245, 444)` de costas para a câmera no balcão de pizzas, `counter_eat` → alerta `"!"` → `COMBAT`).
- Durante as fases `SITTING`, `COUNTER_EATING` e `GETTING_UP`, a máscara de colisão contra Layer 2 é relaxada para evitar travamento com cadeiras ou parede superior; ao concluir o despertar (ou receber dano), aplica `step_out_offset`, reativa Layer 2 e entra no fluxo completo do `EnemyAI` e `CombatDirector`.

### 54.3. Efeito de Gordura / Pele Oleosa
- `shaders/palette_swap.gdshader` implementa brilho especular pixelado travado na grade (`oil_sheen_strength`, `skin_source_hue = 24.0`, `skin_hue_tolerance = 12.0`) exclusivamente sobre os tons de pele, sem alterar outros inimigos (`oil_sheen_strength = 0.0` por padrão).
- `GreaseParticles` (`CPUParticles2D` contínuo sob `Visual`) emite gotas pixel-art `3×3` âmbar/creme escorrendo pela pele enquanto vivo; `GreaseBurstParticles` dispara respingos adicionais ao levantar, atacar ou sofrer dano, cessando imediatamente em `DEAD`.

### 54.4. Diversidade de Arquétipos e Paletas no `Map 7`
- `EnemyAI` expõe `primary_palette_source_hue`, `primary_palette_hue_tolerance`, `palette_min_saturation` e `preserve_original_palette_colors` (padrões `220.0`, `85.0`, `0.06`, `false` preservando os inimigos existentes). Em `pizza_brawler.tscn`, a detecção mira exclusivamente a camisa vermelha do uniforme (`source_hue = 0.0`, `tolerance = 11.0`, `min_saturation = 0.65`, `preserve_original_palette_colors = true`), preservando pele, gola amarela, cabelo e calça.
- `map_7.gd` carrega perfil de encontro que habilita todos os 4 arquétipos (`GRUNT`, `AGGRESSOR`, `TANK`, `FLANKER`) entre os **7 inimigos** posicionados nas 6 cadeiras + balcão, com 6 variantes visuais de paleta.

### 54.5. Testes Automatizados
- `tests/test_pizza_brawler.gd`: valida 64 verificações cobrindo quadros individuais, alfa, todas as 14 animações, os 7 inimigos do `Map 7`, diversidade 4/4 de arquétipos e paletas, efeito de gordura (shader + partículas), despertar das cadeiras e do balcão, combate e notificação ao `CombatDirector`.





