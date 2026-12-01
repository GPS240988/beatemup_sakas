extends SceneTree

const MAP10_SCRIPT_PATH: String = "res://scripts/levels/map_10.gd"
const COMBAT_FEEDBACK_PATH: String = "res://scripts/combat/combat_feedback.gd"
const AIPAI_SFX_PATH: String = "res://assets/audio/sfx/aipai.mp3"
const GABRIEL_SPRITE_PATH: String = "res://assets/sprites/characters/gabriel_menu.png"
const FONT_PATH: String = "res://assets/fonts/arcade_bold.ttf"
const CombatFeedbackClass = preload("res://scripts/combat/combat_feedback.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var map10_source: String = FileAccess.get_file_as_string(MAP10_SCRIPT_PATH)
	var feedback_source: String = FileAccess.get_file_as_string(COMBAT_FEEDBACK_PATH)
	assert(not map10_source.is_empty(), "Não foi possível ler map_10.gd")
	assert(not feedback_source.is_empty(), "Não foi possível ler combat_feedback.gd")

	assert(ResourceLoader.exists(AIPAI_SFX_PATH), "O projeto local precisa conter assets/audio/sfx/aipai.mp3")
	assert(ResourceLoader.exists(GABRIEL_SPRITE_PATH), "gabriel_menu.png não foi encontrado no caminho oficial")
	assert(ResourceLoader.exists(FONT_PATH), "arcade_bold.ttf não foi encontrado")

	assert(map10_source.contains("GABRIEL_MENU_SPRITE_PATH"), "Map10 não aponta para gabriel_menu.png")
	assert(map10_source.contains("_show_gabriel_speech_bubble"), "Balão de fala do Gabriel não foi implementado")
	assert(not map10_source.contains("_play_gabriel_story_bubble_line"), "O balão do Gabriel não pode ser acionado nos diálogos finais")
	var intro_start: int = map10_source.find("func _run_girl_power_intro_cinematic()")
	var intro_end: int = map10_source.find("func _get_girl_power_camera_focus(", intro_start)
	var intro_source: String = map10_source.substr(intro_start, intro_end - intro_start)
	assert(intro_source.contains("_create_gabriel_presentation_actor"), "O sprite do Gabriel precisa aparecer na abertura")
	assert(intro_source.contains("_show_gabriel_speech_bubble"), "O Gabriel precisa usar os balões da abertura")
	var dialogue_dispatch_start: int = map10_source.find("func _play_story_dialogue_line(")
	var dialogue_dispatch_end: int = map10_source.find("func _play_standard_story_dialogue_line(", dialogue_dispatch_start)
	var dialogue_dispatch_source: String = map10_source.substr(dialogue_dispatch_start, dialogue_dispatch_end - dialogue_dispatch_start)
	assert(dialogue_dispatch_source.contains("_play_standard_story_dialogue_line"), "O diálogo final deve usar a caixa oficial")
	assert(not dialogue_dispatch_source.contains("GABRIEL_MENU_SPRITE_PATH"), "O sprite do Gabriel não deve aparecer no diálogo final")
	assert(map10_source.contains("await _focus_camera_on_train_arrival()"), "A câmera não é reenquadrada antes da chegada do trem")
	assert(map10_source.contains("camera_follow_speed = 0.0"), "O follow do jogador não é bloqueado durante o enquadramento final")
	assert(map10_source.contains("var arrival_zoom: Vector2 = Vector2.ONE"), "O enquadramento deve manter a altura completa da plataforma")
	assert(map10_source.contains("reinforcement_enemy_scene = GIRL_POWER_ENEMY_SCENE"), "Os reforços deixaram de usar a cena oficial Girl Power")
	assert(map10_source.contains("reinforcement_count = 3"), "A onda de reforço precisa continuar configurada")

	assert(feedback_source.contains('const SFX_GIRL_POWER_SHARED_DANO: String = "res://assets/audio/sfx/aipai.mp3"'), "O áudio precisa usar o nome exato aipai.mp3")
	assert(feedback_source.contains('enemy_script.resource_path.ends_with("/girl_power_enemy.gd")'), "O roteamento precisa aceitar qualquer instância Girl Power")
	assert(feedback_source.contains('scene_script.resource_path.ends_with("/map_10.gd")'), "Girl Power no Map_10 não recebe roteamento dedicado para aipai.mp3")
	assert(feedback_source.contains('path.get_file().to_lower() == "aipai.mp3"'), "aipai.mp3 não passa pelo canal exclusivo")
	assert(feedback_source.contains("if existing_player.playing:"), "O player não bloqueia sobreposição durante a reprodução")
	assert(feedback_source.contains("existing_player.play(0.0)"), "O próximo impacto não reinicia o arquivo do início após o término")

	# Uma Girl Power inicial e uma instância recém-criada para a onda de reforço
	# usam o mesmo canal global, sem precisar de nomes específicos dos nós.
	var initial_girl_context := Node.new()
	var respawn_girl_context := Node.new()
	root.add_child(initial_girl_context)
	root.add_child(respawn_girl_context)
	var first_player: AudioStreamPlayer = CombatFeedbackClass.play_sound(initial_girl_context, AIPAI_SFX_PATH, -0.5, 0.0)
	var simultaneous_player: AudioStreamPlayer = CombatFeedbackClass.play_sound(respawn_girl_context, AIPAI_SFX_PATH, -0.5, 0.0)
	assert(first_player != null and first_player.playing, "A primeira colisão não iniciou aipai.mp3")
	assert(first_player == simultaneous_player, "Hits simultâneos criaram players independentes")

	# Simula o fim do áudio; o impacto seguinte precisa reutilizar o canal desde 0.0.
	first_player.stop()
	var next_hit_player: AudioStreamPlayer = CombatFeedbackClass.play_sound(respawn_girl_context, AIPAI_SFX_PATH, -0.5, 0.0)
	assert(next_hit_player == first_player and next_hit_player.playing, "O próximo impacto não reiniciou o áudio após a conclusão")

	first_player.stop()
	initial_girl_context.queue_free()
	respawn_girl_context.queue_free()
	print("[Map10] testes de áudio exclusivo (iniciais/reforços), Gabriel somente na abertura e foco da câmera concluídos.")
	quit(0)
