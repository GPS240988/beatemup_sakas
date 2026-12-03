extends SceneTree

var _passed: int = 0
var _failed: int = 0


func _assert_true(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("  [OK] ", label)
	else:
		_failed += 1
		push_error("  [FAIL] " + label)


func _init() -> void:
	print("=== TESTE MAP 9: ESTAÇÃO VILA PRUDENTE — A ENTRADA ===")
	call_deferred("_run_tests")


func _run_tests() -> void:
	var session := root.get_node_or_null("GameSession")
	_assert_true(session != null, "GameSession autoload disponível")
	if session != null:
		session.set("has_seen_phase3_1_intro", true)

	# 1. StorySequence do Map 9
	var seq_res := load("res://resources/story/story_phase3_1_entry.tres")
	_assert_true(seq_res != null, "story_phase3_1_entry.tres carrega")
	if seq_res != null:
		var events: Array = seq_res.get("events")
		_assert_true(events.size() == 1, "Sequência possui 1 evento de diálogo")
		if events.size() > 0:
			var ev: Resource = events[0]
			var texts: Array = ev.get("texts")
			var speakers: Array = ev.get("speakers")
			_assert_true(texts.size() == 6 and speakers.size() == 6, "Diálogo possui 6 falas e 6 locutores")
			_assert_true(speakers == ["ALESSANDRO", "GUILHERME", "GABRIEL", "ALESSANDRO", "JULIANA", "ANDRÉ"], "Ordem dos locutores preservada")
			_assert_true(str(ev.get("image_path")) == "res://assets/backgrounds/maps/fase3/Fase3-1.webp", "Imagem do diálogo usa Fase3-1.webp")

	# 2. Instanciar Map 9
	var map9_scene := load("res://scenes/levels/map_9.tscn") as PackedScene
	_assert_true(map9_scene != null, "map_9.tscn carrega")
	var map9 := map9_scene.instantiate()
	root.add_child(map9)
	await process_frame
	await process_frame

	var far_bg := map9.get_node_or_null("Background/Far") as Sprite2D
	_assert_true(far_bg != null and far_bg.texture != null, "Background/Far possui textura")
	if far_bg != null and far_bg.texture != null:
		_assert_true(far_bg.texture.resource_path == "res://assets/backgrounds/maps/fase3/Fase3-1.webp", "Background usa Fase3-1.webp")
		_assert_true(far_bg.texture.get_size() == Vector2(2048.0, 704.0), "Dimensão do background é 2048x704")

	var hud: Variant = map9.get("hud")
	_assert_true(hud != null and hud.label_level_name != null, "HUD instanciada no Map 9")
	if hud != null and hud.label_level_name != null:
		_assert_true(hud.label_level_name.text == "FASE 3-1 · ESTAÇÃO VILA PRUDENTE — A ENTRADA", "Nome de HUD canônico aplicado")
	if hud != null and hud.banner_panel != null:
		_assert_true(not hud.banner_panel.visible, "Banner de sinalização de saída não aparece na entrada")

	var signage := map9.get_node_or_null("Background/Mid/StationSignage")
	_assert_true(signage != null, "StationSignage independente criado")
	if signage != null:
		_assert_true(signage.get_node_or_null("StationIdentitySign") != null, "Placa de identificação da estação presente")
		_assert_true(signage.get_node_or_null("PublicInfoPanel") != null, "Painel informativo público presente")
		_assert_true(signage.get_node_or_null("MezzanineDirectionSign") == null, "Sinalização de direção ao mezanino removida")

	_assert_true(map9.get_node_or_null("SigaIndicator") != null, "Indicador SIGA presente na árvore do Map 9")
	_assert_true(map9.get("siga_indicator") != null, "Indicador SIGA presente no Map 9")
	_assert_true(str(map9.get("next_map_scene_path")) == "res://scenes/levels/map_10.tscn", "Map 9 aponta next_map_scene_path para map_10.tscn")

	var npcs := map9.get_node_or_null("World/Actors/NPCs")
	_assert_true(npcs != null and npcs.get_child_count() == 0, "Sem NPCs inseridos no cenário")

	var enemies := map9.get_node_or_null("World/Actors/Enemies")
	_assert_true(enemies != null and enemies.get_child_count() == 3, "3 inimigos iniciais posicionados no átrio")
	if enemies != null:
		for enemy_node in enemies.get_children():
			if enemy_node is PreacherEnemy:
				_assert_true(
					is_equal_approx(float(enemy_node.get("facing_direction")), -1.0),
					"Pregador inicia virado para a esquerda, encarando o jogador"
				)
				var visual_root: Node2D = enemy_node.get("visual_root") as Node2D
				_assert_true(
					visual_root != null and visual_root.scale.x < 0.0,
					"Silhueta visual do pregador também está espelhada para a esquerda"
				)

	# 3. Diretor narrativo exclusivo do Map 9 e contenção do retrato de Gabriel.
	var director_scene := load("res://scenes/ui/narrative_director_stage3_entry.tscn") as PackedScene
	_assert_true(director_scene != null, "Diretor narrativo exclusivo do Map 9 carrega")
	if director_scene != null and seq_res != null:
		var director := director_scene.instantiate()
		root.add_child(director)
		await process_frame
		var root_control: Control = director.get("_root_control") as Control
		if root_control != null:
			root_control.size = Vector2(1280.0, 720.0)
		director.call("_apply_responsive_layout")
		var dialogue_area: Control = director.get("_dialogue_area") as Control
		_assert_true(
			dialogue_area != null and is_equal_approx(dialogue_area.anchor_top, 0.67),
			"Diálogo desktop do Map 9 respeita área segura de 67% da Seção 16"
		)

		var story_event: Resource = seq_res.get("events")[0] as Resource
		director.set("current_sequence", seq_res)
		director.set("current_event_index", 0)
		director.set("current_text_index", 2)
		director.set("is_playing", true)
		director.set("_is_transitioning", false)
		director.call("_show_current_text_block", story_event)
		await process_frame
		await process_frame
		var dialogue_frame: Control = director.get("_dialogue_frame") as Control
		var portrait: TextureRect = director.get("_speaker_portrait") as TextureRect
		var dialogue_label: Label = director.get("_dialogue_label") as Label
		_assert_true(portrait != null and portrait.visible, "Retrato do Gabriel aparece na fala inicial")
		_assert_true(
			dialogue_label != null and dialogue_label.label_settings != null
			and dialogue_label.label_settings.font_size == 30,
			"Fala cinematográfica desktop usa tipografia canônica de 30px do StandardDialogueBox"
		)
		if dialogue_frame != null and portrait != null and dialogue_label != null:
			_assert_true(
				dialogue_frame.get_global_rect().encloses(portrait.get_global_rect()),
				"Retrato do Gabriel permanece integralmente dentro da moldura"
			)
			_assert_true(
				not portrait.get_global_rect().intersects(dialogue_label.get_global_rect()),
				"Retrato do Gabriel não sobrepõe a área de texto"
			)
		director.queue_free()
		await process_frame

	_assert_true(map9.has_method("_run_preacher_intro_cinematic"), "Map 9 possui sequência cinematográfica pós-diálogo dos pregadores")
	_assert_true(map9.has_method("_get_preacher_intro_line"), "Map 9 reutiliza as falas existentes dos pregadores")
	_assert_true(
		str(map9.call("_get_preacher_intro_line", 0)) == "Venha pro lado bom da Força! Tem café na saída!"
		and str(map9.call("_get_preacher_intro_line", 4)) == "Irmão, a luz te chama… e meu sermão tem 4 horas!"
		and str(map9.call("_get_preacher_intro_line", 6)) == "Quem bate no pregador ganha karma negativo na catraca!",
		"Cinemática seleciona três falas cômicas já programadas nos pregadores"
	)
	if enemies != null and enemies.get_child_count() > 0:
		var first_preacher: Node = enemies.get_child(0)
		var camera_focus: Vector2 = map9.call("_get_preacher_camera_focus", first_preacher)
		_assert_true(
			camera_focus.x >= 0.0 and camera_focus.x <= 2048.0
			and camera_focus.y >= 0.0 and camera_focus.y <= 704.0,
			"Enquadramento cinematográfico permanece dentro dos limites do cenário"
		)

	var exit_area := map9.get_node_or_null("ExitArea") as Area2D
	_assert_true(exit_area != null and not exit_area.monitoring, "ExitArea inicia desativada até derrotar inimigos")

	# 3b. Limpa todos os inimigos do Map 9 + reforço -> SIGA ativa, ExitArea habilita e transiciona para Map 10
	var director_cd: CombatDirector = map9.get_node_or_null("CombatDirector") as CombatDirector
	var siga: Node = map9.get("siga_indicator") as Node
	if director_cd != null and enemies != null:
		var init_enemies: Array = director_cd.alive_enemies.duplicate()
		for i: int in range(init_enemies.size() - 1):
			var en: CharacterBody2D = init_enemies[i] as CharacterBody2D
			if en != null and is_instance_valid(en):
				(en.get_node("HealthComponent") as HealthComponent).take_damage(9999.0)
		map9.call("_on_reinforcement_timer_timeout")
		await process_frame
		for rem: CharacterBody2D in director_cd.alive_enemies.duplicate():
			if rem != null and is_instance_valid(rem):
				(rem.get_node("HealthComponent") as HealthComponent).take_damage(9999.0)
		await process_frame
		_assert_true(director_cd.is_cleared and exit_area != null and exit_area.monitoring, "Após derrotar todos inimigos do Map 9, ExitArea é habilitada")
		_assert_true(siga != null and bool(siga.call("is_active")), "Após derrotar todos inimigos do Map 9, indicador SIGA fica ativo")

		# Testa carregamento efetivo do map_10.tscn após Map 9 sem erros
		var player_node: Node2D = map9.get_node_or_null("World/Actors/Player") as Node2D
		map9.call("_on_exit_body_entered", player_node)
		var wait_i: int = 0
		while current_scene == null and wait_i < 60:
			await create_timer(0.05, true, false, true).timeout
			wait_i += 1
		var map10_loaded: bool = (current_scene != null and is_instance_valid(current_scene) and str(current_scene.scene_file_path).ends_with("map_10.tscn"))
		_assert_true(map10_loaded, "Saída do Map 9 carrega map_10.tscn com sucesso")
		paused = false
		if current_scene != null and is_instance_valid(current_scene):
			current_scene.queue_free()
			await process_frame

	# 4. MapMenu: Estágio 03 no continue (debug/local) vs deploy
	if session != null:
		session.set_meta("map_entry_context", "continue")
	var menu_scene := load("res://scenes/ui/map_menu.tscn") as PackedScene
	_assert_true(menu_scene != null, "map_menu.tscn carrega")
	var menu := menu_scene.instantiate()
	root.add_child(menu)
	await process_frame
	await process_frame

	_assert_true(bool(menu.call("is_stage_unlocked", 6)), "Estágio 03 liberado no continue (local e deploy)")
	_assert_true(bool(menu.call("is_stage3_map_playable", 0)), "Mapa 3-1 jogável no continue (local e deploy)")
	menu.call("_enter_stage_03", 0)
	await process_frame
	_assert_true(bool(menu.call("is_stage3_navigation_active")), "Navegação interna do Estágio 03 ativada no continue")

	menu.queue_free()
	map9.queue_free()
	await process_frame

	print("RESULTADO TESTE MAP 9: %d passaram, %d falharam" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
