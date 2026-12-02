extends SceneTree

const MAP10_SCENE_PATH: String = "res://scenes/levels/map_10.tscn"
const MAP10_HOOK_PATH: String = "res://scripts/levels/map_10_platform_incident_hook.gd"
const INCIDENT_SCRIPT_PATH: String = "res://scripts/levels/map_10_platform_incident.gd"
const ALESSANDRO_IDLE_PATH: String = "res://assets/sprites/characters/chefes/alessandro/sprite-frame-idle.webp"
const ALESSANDRO_KICK_SFX_PATH: String = "res://assets/audio/sfx/tomanobotao.mp3"
const WAITRESS_BEND_PATH: String = "res://assets/sprites/characters/npc/garconete/frames/bend_01.png"
const WAITRESS_FALL_SFX_PATH: String = "res://assets/audio/sfx/garconete_aiiin.wav"
const KICK_FRAME_DIR: String = "res://assets/sprites/characters/chefes/alessandro/map10_kick/"


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var scene_source: String = FileAccess.get_file_as_string(MAP10_SCENE_PATH)
	var hook_source: String = FileAccess.get_file_as_string(MAP10_HOOK_PATH)
	var incident_source: String = FileAccess.get_file_as_string(INCIDENT_SCRIPT_PATH)
	assert(not scene_source.is_empty(), "Não foi possível ler scenes/levels/map_10.tscn")
	assert(not hook_source.is_empty(), "Não foi possível ler o hook cinematográfico do Map 10")
	assert(not incident_source.is_empty(), "Não foi possível ler a ocorrência cinematográfica")

	assert(scene_source.contains("map_10_platform_incident_hook.gd"), "Map 10 não está conectado ao hook da ocorrência")
	assert(hook_source.contains("await Map10PlatformIncidentClass.play(self, train_door_center)"), "A ocorrência não é executada antes do embarque")
	assert(hook_source.find("await Map10PlatformIncidentClass.play") < hook_source.find("await super._run_map10_boarding_cinematic()"), "O trem não pode iniciar antes da ocorrência")
	assert(hook_source.contains("set_qte_locked(true)"), "O jogador precisa ficar travado durante a ocorrência")
	assert(hook_source.contains("set_cutscene_walk_override(true)"), "O deslocamento do jogador precisa ficar sob controle da cinemática")
	assert(hook_source.contains("PlatformScreenDoorRight"), "A folha direita atingida não é removida após o estilhaçamento")
	assert(not hook_source.contains("PlatformScreenDoorLeft"), "A folha esquerda não atingida deve permanecer intacta")

	assert(ResourceLoader.exists(ALESSANDRO_IDLE_PATH), "O sprite idle oficial do Alessandro está ausente")
	assert(ResourceLoader.exists(WAITRESS_BEND_PATH), "bend_01.png da garçonete está ausente")
	assert(ResourceLoader.exists(WAITRESS_FALL_SFX_PATH), "garconete_aiiin.wav está ausente")
	assert(ResourceLoader.exists(ALESSANDRO_KICK_SFX_PATH), "O projeto local precisa conter assets/audio/sfx/tomanobotao.mp3")

	for frame_index: int in range(1, 9):
		var frame_path: String = KICK_FRAME_DIR + "alessandro_kick_%02d.png" % frame_index
		assert(ResourceLoader.exists(frame_path), "Frame recortado ausente: %s" % frame_path)

	assert(incident_source.contains("AnimatedSprite2D.new()"), "O chute precisa usar a animação nativa de sprites do Godot")
	assert(incident_source.contains("KICK_CONTACT_FRAME: int = 4"), "O contato deve acontecer no frame de extensão máxima")
	assert(incident_source.contains("ALESSANDRO_Y_DEPTH_OFFSET: float = 80.0"), "O Alessandro deve estar na faixa frontal 2.5D para alinhar o pé à altura do quadril da garçonete")
	assert(incident_source.contains("WAITRESS_FEET_Y + ALESSANDRO_Y_DEPTH_OFFSET"), "O Y-Sort do chute precisa preservar o plano frontal de contato")
	assert(incident_source.contains("Vector2(train_door_center.x + 18.0, WAITRESS_FEET_Y - 78.0)"), "O arco precisa carregar a garçonete para a folha de vidro atingida")
	assert(incident_source.contains("var impact_pane: Rect2i = PLATFORM_GLASS_PANE_REGION"), "A garçonete precisa atingir o painel, não a moldura central")
	assert(incident_source.contains("const PLATFORM_GLASS_PANE_REGION: Rect2i = Rect2i(1633, 266, 58, 216)"), "A fratura deve ficar limitada ao vidro direito atingido")
	assert(incident_source.contains("await _wait_for_kick_contact_frame(kick_sprite)"), "O áudio do chute não está sincronizado com o frame de contato")
	assert(incident_source.contains(ALESSANDRO_KICK_SFX_PATH), "O chute não usa o áudio solicitado")
	assert(incident_source.contains(WAITRESS_FALL_SFX_PATH), "A queda não usa o grito solicitado")
	assert(incident_source.find("_shatter_platform_screen_glass(map, glass_impact_position)") < incident_source.find("track_fall_tween.tween_property"), "A garçonete precisa quebrar o vidro no contato antes de atravessar a abertura")
	assert(incident_source.contains("Geometry2D.triangulate_delaunay(points)"), "Os fragmentos não estão sendo triangulados a partir da superfície real do vidro")
	assert(incident_source.contains("RigidBody2D.new()"), "Os cacos não usam corpos rígidos com gravidade")
	assert(incident_source.contains("CollisionPolygon2D.new()"), "Os cacos não possuem colisão física individual")
	assert(incident_source.contains("RectangleShape2D.new()"), "Os cacos não têm uma superfície física para aterrissar na faixa dos trilhos")
	assert(incident_source.contains("GLASS_SHARD_COLLISION_LAYER: int = 1 << 5"), "Os cacos não estão isolados das camadas de gameplay")
	assert(incident_source.contains("far_background.texture = ImageTexture.create_from_image(broken_image)"), "O vidro original não é removido visualmente no background")
	assert(incident_source.contains("shard_body.apply_central_impulse(impulse)"), "Os cacos não recebem impulso radial do impacto")
	assert(incident_source.contains("glass_impact_position.y = 420.0"), "O ponto de fratura precisa coincidir com a trajetória da garçonete")
	assert(not incident_source.contains("CharacterBody2D.new()"), "A garçonete temporária não deve gerar um ator físico")
	assert(not incident_source.contains("collision_layer = 1"), "A cinemática não deve usar a camada física dos atores")

	var map_scene: PackedScene = load(MAP10_SCENE_PATH) as PackedScene
	assert(map_scene != null, "A cena Map 10 precisa continuar sendo carregável")
	map_scene = null

	print("PASS: oito frames recortados do spritesheet alimentam a animação do chute.")
	print("PASS: o áudio do chute sincroniza com a extensão máxima da bota.")
	print("PASS: a garçonete atravessa o vidro no ponto de impacto e dispara a fratura física.")
	print("PASS: os cacos têm gravidade, impulso, colisão entre si e piso exclusivo dos trilhos.")
	print("PASS: o embarque e a abertura do trem permanecem conectados ao fluxo original do Map 10.")
	quit(0)
