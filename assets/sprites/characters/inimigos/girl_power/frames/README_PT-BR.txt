GIRL POWER — SPRITES INDIVIDUAIS E ANIMAÇÕES
============================================

Projeto: Beat 'em Up — Sakas
Caminho dos frames:
assets/sprites/characters/inimigos/girl_power/frames/

ORIGEM E EXTRAÇÃO
- Fonte: GirlPower.webp (1024 x 1536 px, RGBA).
- Foram isoladas 16 poses em ordem de leitura da folha.
- A separação foi feita por componentes conectados do canal alfa, não por recortes cegos de grade.
- Na pose girl_power_attack_01.png, o bastão atravessava a divisão entre duas células; o fragmento foi mantido com a pose correta e removido da pose seguinte.
- Fundo transparente RGBA preservado; resíduos de alfa muito baixo foram descartados.
- Redimensionamento com filtro nearest-neighbor, sem blur, sem suavização e sem redesenho da personagem.

CONVENÇÃO DE NOMES
Todos os nomes usam snake_case minúsculo e prefixo girl_power_, alinhados aos padrões de frames de inimigos existentes no repositório.

MAPA DOS 16 FRAMES
- girl_power_idle_00.png e girl_power_idle_01.png: variações de idle.
- girl_power_guard_00.png: guarda.
- girl_power_walk_00.png a girl_power_walk_03.png: caminhada.
- girl_power_attack_00.png a girl_power_attack_04.png: sequência de poses ofensivas; inclui golpes com bastão e extensão de punho.
- girl_power_hurt_00.png e girl_power_hurt_01.png: reação a dano.
- girl_power_fall_03.png: pose de queda.
- girl_power_death_00.png: pose final deitada no chão.

ANIMAÇÕES GODOT
O recurso scenes/actors/enemies/girl_power_enemy_frames.tres registra:
- idle: 2 quadros, loop, 5.5 FPS.
- walk: 4 quadros, loop, 8 FPS.
- guard: 1 quadro, pose sustentada.
- punch: 5 poses ofensivas, 9 FPS, sem loop; utilizada pela EnemyAI padrão para o ataque com bastão.
- hurt: 2 quadros, 9 FPS, sem loop.
- fall: 1 pose final, sem loop.
- downed: pose de chão sustentada.
- getup: recuperação em 4 passos a 15 FPS, concluída dentro da janela de 0,28 s da EnemyAI; reutiliza frames existentes de chão/queda e idle, sem criar quadros novos.
- death: pose final deitada, sem loop.

A folha fornece poses-chave, não uma animação desenhada quadro a quadro. As animações organizam e temporizam os frames disponíveis; a validação visual em runtime deve ocorrer no Godot após importar o pacote.

CONTRATO DE CANVAS E ÂNCORA
- Poses em pé, caminhada, guarda, ataque e dano: 220 x 300 px.
- Poses de queda/de chão: 260 x 300 px, usando a exceção de largura estendida prevista no GAME_RULES.md.
- O último pixel visível toca a base do canvas (Y = 300), sem margem transparente inferior.
- O canvas mantém canal alfa; o fundo não foi substituído por preto ou outra cor.
- Na cena de inimigo, o AnimatedSprite2D usa escala 0.80 e centro em Y = -120 para alinhar a base do canvas à âncora dos pés em (0, 0).

ARQUIVOS INCLUÍDOS
- 16 PNGs individuais listados acima.
- Este README_PT-BR.txt.
- O recurso SpriteFrames e a cena de inimigo são mantidos separadamente em scenes/actors/enemies/.
