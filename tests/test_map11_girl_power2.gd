extends SceneTree

var _passed: int = 0
var _failed: int = 0


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
		print("  [OK] " + msg)
	else:
		_failed += 1
		print("  [FAIL] " + msg)


func _init() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("=== TESTE MAP 11 & GIRL POWER 2 ===")

	var gp2_scene: PackedScene = load("res://scenes/actors/enemies/girl_power2_enemy.tscn") as PackedScene
	_assert(gp2_scene != null, "1. Cena girl_power2_enemy.tscn carrega")

	var gp2_inst: Node = gp2_scene.instantiate() if gp2_scene != null else null
	_assert(gp2_inst != null and gp2_inst is EnemyAI, "1. GirlPower2Enemy herda de EnemyAI")
	if gp2_inst != null:
		var frames: SpriteFrames = (gp2_inst.get_node_or_null("Visual/AnimatedSprite2D") as AnimatedSprite2D).sprite_frames
		_assert(frames != null and frames.has_animation(&"sweep") and frames.has_animation(&"jump_kick") and frames.has_animation(&"kick") and frames.has_animation(&"dash"), "2. SpriteFrames possui sweep, jump_kick, kick e dash")
		_assert(str(gp2_inst.get("hurt_sfx_path")) == "res://assets/audio/sfx/ai_pai.mp3", "3. GirlPower2 usa ai_pai.mp3 por padrão")
		gp2_inst.free()

	var gp1_scene: PackedScene = load("res://scenes/actors/enemies/girl_power_enemy.tscn") as PackedScene
	var gp1_inst: Node = gp1_scene.instantiate() if gp1_scene != null else null
	if gp1_inst != null:
		_assert(str(gp1_inst.get("hurt_sfx_path")) == "res://assets/audio/sfx/ai_pai.mp3", "3. GirlPower original usa ai_pai.mp3 por padrão")
		gp1_inst.free()

	var map11_scene: PackedScene = load("res://scenes/levels/map_11.tscn") as PackedScene
	_assert(map11_scene != null, "4. Cena map_11.tscn carrega")
	var map11: Node = map11_scene.instantiate() if map11_scene != null else null
	_assert(map11 != null, "4. Map11 instancia com sucesso")
	if map11 != null:
		root.add_child(map11)
		await process_frame
		var enemies_root: Node = map11.get_node_or_null("World/Actors/Enemies")
		var gp1_count: int = 0
		var gp2_count: int = 0
		var preacher_count: int = 0
		if enemies_root != null:
			for ch: Node in enemies_root.get_children():
				var scr: Script = ch.get_script() as Script
				var p: String = scr.resource_path if scr != null else ""
				if p.ends_with("/girl_power2_enemy.gd"):
					gp2_count += 1
				elif p.ends_with("/girl_power_enemy.gd"):
					gp1_count += 1
				elif p.ends_with("/preacher_enemy.gd"):
					preacher_count += 1
		_assert(gp2_count == 2 and gp1_count == 1 and preacher_count == 0, "5. Map11 inicia com 2 GirlPower2, 1 GirlPower e 0 Pregadores")

		var resp_scenes: Array = map11.get("reinforcement_enemy_scenes")
		var resp_gp2: int = 0
		var resp_gp1: int = 0
		for sc: PackedScene in resp_scenes:
			if sc != null:
				if sc.resource_path.ends_with("girl_power2_enemy.tscn"):
					resp_gp2 += 1
				elif sc.resource_path.ends_with("girl_power_enemy.tscn"):
					resp_gp1 += 1
		_assert(bool(map11.get("reinforcement_waves_enabled")) and resp_gp2 == 2 and resp_gp1 == 1, "6. Respawn configurado com 2 GirlPower2 e 1 GirlPower")

		var dialogue: Array = map11.get("FINAL_REENCONTRO_DIALOGUE")
		_assert(dialogue.size() == 7 and str(dialogue[0].get("text", "")) == "Reencontro...", "7. Diálogo final do Reencontro completo (7 falas)")

		var atmosphere: Node = map11.get_node_or_null("Map11TrainAtmosphere")
		var panel: Node = map11.get_node_or_null("World/Props/MetroEmergencyPanel")
		_assert(atmosphere != null, "8. Atmosfera do túnel (luzes, oscilação, frenagem e parada/partida) presente no Map11")
		_assert(panel != null and panel.has_method("interact"), "9. Painel de Emergência interativo presente no Map11")
		_assert(
			ResourceLoader.exists("res://assets/audio/sfx/papapa_metro.mp3")
			and ResourceLoader.exists("res://assets/audio/sfx/proximaestacao.mp3")
			and ResourceLoader.exists("res://assets/audio/bgm/Metro Combat 1994 - usesuno.com.mp3"),
			"10. Áudios papapa_metro.mp3, proximaestacao.mp3 e BGM do Estágio 3 presentes"
		)
		_assert(map11.get("_metronotrilho_player") == null, "10b. Map 3-3 não reproduz metronotrilho.mp3 ao fundo")
		_assert(str(map11.get("BGM_STAGE_3")) == "res://assets/audio/bgm/Metro Combat 1994 - usesuno.com.mp3", "10c. BaseLevel aponta BGM do Estágio 3 para Metro Combat 1994")
		_assert(ResourceLoader.exists("res://assets/sprites/props/metro/fernando_alien.png"), "11. Textura fernando_alien.png carregável para reflexo no vidro")
		_assert(map11.get("BEBADO_ENEMY_SCENE") != null and map11.get("PREACHER_ENEMY_SCENE") != null and map11.get("BOSS_FEMINISTA_SCENE") != null, "12. Map11 referencia Bêbado, Pregadores e Boss Feminista")

		var boss_scene: PackedScene = load("res://scenes/actors/enemies/boss_feminista.tscn") as PackedScene
		var boss_inst: Node = boss_scene.instantiate() if boss_scene != null else null
		_assert(boss_inst != null and boss_inst is EnemyAI, "13. Cena boss_feminista.tscn instancia como EnemyAI")
		if boss_inst != null:
			var b_sprite: AnimatedSprite2D = boss_inst.get_node_or_null("Visual/AnimatedSprite2D") as AnimatedSprite2D
			_assert(b_sprite != null and b_sprite.scale.y > 1.0 and b_sprite.sprite_frames.has_animation(&"baton_slam") and b_sprite.sprite_frames.has_animation(&"energy_blast"), "14. Boss Feminista maior que inimigos comuns com baton_slam e energy_blast")
			_assert(str(boss_inst.get("hurt_sfx_path")) == "res://assets/audio/sfx/ai_pai.mp3", "15. Boss Feminista usa ai_pai.mp3 exclusivo")
			var boss_combat_lines: Array = boss_inst.get("POLEMIC_COMBAT_LINES")
			_assert(boss_combat_lines.size() >= 4 and bool(boss_inst.get("is_boss")), "16. Boss Feminista possui falas polêmicas e flag is_boss = true")
			boss_inst.free()

		var gp1_speech_check: Node = gp1_scene.instantiate()
		var gp2_speech_check: Node = gp2_scene.instantiate()
		_assert(gp1_speech_check.get("POLEMIC_COMBAT_LINES").size() >= 5 and gp2_speech_check.get("POLEMIC_COMBAT_LINES").size() >= 5, "17. GirlPower e GirlPower2 possuem pool de frases polêmicas de combate")
		enemies_root.add_child(gp2_speech_check)
		gp2_speech_check.call("show_speech_bubble", "Teste de balão polêmico!", 0.0)
		_assert(gp2_speech_check.get_node_or_null("EnemySpeechBubble") != null, "18. Balão polêmico usa EnemySpeechBubble padronizado de EnemyAI")
		enemies_root.remove_child(gp2_speech_check)
		gp2_speech_check.free()
		gp1_speech_check.free()

		# 19. Simulação Leva 1 -> Leva 2 -> Desaceleração no último vivo da Leva 2 -> Leva 3 (Boss Feminista)
		var director: CombatDirector = map11.get_node_or_null("CombatDirector") as CombatDirector
		_assert(director != null, "19. CombatDirector presente no Map11")
		if director != null:
			# Simula conclusão da Leva 1 (is_cleared = true como ocorre ao término da Leva 1)
			director.is_cleared = true
			director.encounter_state = "COMPLETED"
			director.reset_for_next_wave()
			_assert(not director.is_cleared and director.encounter_state == "COMBAT", "20. CombatDirector reseta is_cleared para a Leva 2")

			# Entra na Leva 2 com 1 Bêbado + 2 Pregadores + respawn pendente (3 feministas)
			map11.set("_current_wave", 1) # WAVE_2_STATION
			map11.set("_slowing_triggered_for_wave", false)
			map11.set("_wave_transition_in_progress", false)
			map11.set("_reinforcement_wave_triggered", false)
			map11.set("reinforcement_waves_enabled", true)
			map11.set("reinforcement_count", 3)
			map11.set("reinforcement_enemy_scenes", map11.call("_build_random_feminist_scenes", 3))
			map11.call("_spawn_wave_2_actors")
			await process_frame

			var w2_bebado: Node = enemies_root.get_node_or_null("StationBebadoCrawler")
			var w2_preacher1: Node = enemies_root.get_node_or_null("StationPreacher_01")
			var w2_preacher2: Node = enemies_root.get_node_or_null("StationPreacher_02")
			_assert(w2_bebado != null and w2_preacher1 != null and w2_preacher2 != null, "21. Leva 2 instancia 1 Bêbado rastejando e 2 Pregadores")

			# Remove inimigos remanescentes da Leva 1 para isolar contagem da Leva 2
			for en: CharacterBody2D in director.alive_enemies.duplicate():
				if en != w2_bebado and en != w2_preacher1 and en != w2_preacher2:
					director.unregister_enemy(en)
					en.free()
			director.is_cleared = false

			# Derrota os 2 primeiros da Leva 2 -> dispara respawn de 3 feministas
			(w2_preacher1.get_node("HealthComponent") as HealthComponent).take_damage(9999.0)
			(w2_preacher2.get_node("HealthComponent") as HealthComponent).take_damage(9999.0)
			_assert(int(director.pending_spawns_count) == 3, "22. Leva 2 agenda respawn de 3 feministas aleatórias")
			_assert(not bool(atmosphere.get("_slowing_to_stop")), "23. Trem NÃO desacelera antes do respawn da Leva 2")

			# Executa respawn imediatamente no teste (sem aguardar delay real de 2.6s)
			map11.call("_on_reinforcement_timer_timeout")
			await process_frame
			_assert(int(director.pending_spawns_count) == 0 and director.alive_enemies.size() == 4, "24. Respawn da Leva 2 concluído (4 inimigos vivos)")

			# Mata até restar exatamente 1 inimigo vivo na Leva 2 -> trem deve desacelerar
			var wave2_alive: Array = director.alive_enemies.duplicate()
			for idx: int in range(wave2_alive.size() - 1):
				var target_en: CharacterBody2D = wave2_alive[idx] as CharacterBody2D
				(target_en.get_node("HealthComponent") as HealthComponent).take_damage(9999.0)
			_assert(director.alive_enemies.size() == 1 and bool(atmosphere.get("_slowing_to_stop")), "25. Último inimigo vivo da Leva 2 aciona desaceleração do trem")

			# Mata o último inimigo da Leva 2 -> encounter_cleared DEVE disparar (não ficar preso em is_cleared)
			var wave2_cleared_emitted := [false]
			director.encounter_cleared.connect(func() -> void:
				wave2_cleared_emitted[0] = true
			, CONNECT_ONE_SHOT)
			# Evita esperar áudio MP3 real em headless ao validar transição para Leva 3
			map11.set("_wave_transition_in_progress", true)
			var final_w2_en: CharacterBody2D = director.alive_enemies[0]
			(final_w2_en.get_node("HealthComponent") as HealthComponent).take_damage(9999.0)
			_assert(wave2_cleared_emitted[0], "26. Morte do último inimigo da Leva 2 dispara encounter_cleared para Etapa 3")

			# Verifica spawn do Boss Feminista na Etapa 3 com HUD e CombatDirector ativos
			director.reset_for_next_wave()
			map11.set("_current_wave", 2) # WAVE_3_BOSS
			map11.call("_spawn_boss_feminista")
			await process_frame
			var spawned_boss: Node = enemies_root.get_node_or_null("BossFeminista")
			_assert(spawned_boss != null and director.alive_enemies.has(spawned_boss) and not director.is_cleared, "27. Etapa 3 instancia Boss Feminista (SUPREMA) registrada em combate ativo")
			_assert(str(map11.get("BOSS_INTRO_LINE")) == "Cade o Gabriel? Trouxe o cintaralho para conversarmos a sós.", "27b. Fala inicial da Boss Feminista atualizada conforme solicitado")
			if spawned_boss != null:
				_assert(bool(spawned_boss.get("hide_enemy_hud")), "28. Chefe Feminista possui hide_enemy_hud = true")
				var enemy_hud: Node = map11.get_node_or_null("PrototypeHud/HUDRoot/EnemyHUD")
				if enemy_hud == null:
					enemy_hud = map11.find_child("EnemyHUD", true, false)
				if enemy_hud != null and enemy_hud.has_method("target_enemy"):
					enemy_hud.call("target_enemy", spawned_boss, true)
					_assert(enemy_hud.get("_current_target") != spawned_boss, "29. EnemyHUD ignora a Chefe (HUD da Chefe removida)")

		# 30. Brasileiro #22 spritesheet cortado + voz Estação Devir + reabilitação do painel + shatter/knockdown
		var br_frames: SpriteFrames = load("res://scenes/actors/npc/brasileiro_22_frames.tres") as SpriteFrames
		_assert(br_frames != null and br_frames.has_animation(&"run") and br_frames.has_animation(&"dive") and br_frames.has_animation(&"crouch"), "30. SpriteFrames brasileiro_22_frames.tres possui run, crouch e dive")
		_assert(ResourceLoader.exists("res://assets/audio/sfx/estacao_devir.wav"), "31. Áudio de voz 'Estação Devir' presente em estacao_devir.wav")

		if panel != null:
			var actor_player: Node = map11.get_node_or_null("World/Actors/Player")
			_assert(bool(panel.call("interact", actor_player)), "32. Painel de Emergência permite 1ª ativação")
			panel.call("re_enable_for_reencontro")
			_assert(not bool(panel.get("_used")), "33. Painel de Emergência reabilita com re_enable_for_reencontro() para 2ª ativação")

		if atmosphere != null:
			var w_label: Node = atmosphere.get("_reencontro_window_label") as Node
			_assert(w_label != null and str(w_label.get("text")) == "REENCONTRO", "34. Reflexo da janela possui texto REENCONTRO para a 2ª ativação")
			var test_player: Node = map11.get_node_or_null("World/Actors/Player")
			if test_player != null and test_player.has_method("trigger_environmental_knockdown"):
				test_player.set("_is_qte_locked", false)
				test_player.call("trigger_environmental_knockdown", Vector2(-320.0, 220.0))
				_assert(int(test_player.get("combat_state")) == 3, "35. Oscilação escura derruba personagem (CombatState.FALL)")
			atmosphere.call("shatter_window", 4)
			var clip4: Control = atmosphere.call("get_window_clip", 4) as Control
			_assert(clip4 != null and clip4.get_node_or_null("ShatteredVoid") != null, "36. shatter_window abre vão estilhaçado no vidro da janela")

			# 37. Simula execução real completa da cinemática pós-boss (sem travar no await complete_stop com tree.paused)
			map11.set("_wave_speech_active", false)
			paused = false
			map11.call("_run_boss_defeat_window_crash_cinematic")
			var wait_frames: int = 0
			while bool(map11.get("_boss_defeat_cinematic_active")) and wait_frames < 360:
				await create_timer(0.05, true, false, true).timeout
				wait_frames += 1
			_assert(not bool(map11.get("_boss_defeat_cinematic_active")), "37. Cinemática do #22 derrubando a Boss conclui sem travar")
			_assert(bool(map11.get("_awaiting_reencontro_panel")), "38. Após queda pelo vidro, etapa 5 habilita _awaiting_reencontro_panel")
			_assert(bool(atmosphere.get("_train_stopped")), "39. Metrô para completamente após a cinemática da janela")
			if panel != null:
				_assert(not bool(panel.get("_used")), "40. Painel de Emergência reabilitado após a parada para o Reencontro")

		# 41. Item Dado (+1 continue) presente no interior do metrô e funcional
		var dado_pickup: Node2D = map11.get_node_or_null("World/Props/StaticProps/DadoContinuePickup") as Node2D
		_assert(dado_pickup != null, "41. Item DadoContinuePickup presente em World/Props/StaticProps no Map 11")
		if dado_pickup != null:
			var dado_pos: Vector2 = dado_pickup.global_position
			_assert(
				dado_pos.x >= 90.0 and dado_pos.x <= 1958.0 and dado_pos.y >= 515.0 and dado_pos.y <= 688.0,
				"42. Item Dado está posicionado na área caminhável dentro do vagão"
			)
			var dado_sprite: Sprite2D = dado_pickup.get_node_or_null("Visual/Sprite") as Sprite2D
			_assert(dado_sprite != null and dado_sprite.texture != null, "43. Item Dado carrega textura dado_continue.png")
			var test_player_dado: Node2D = map11.get_node_or_null("World/Actors/Player") as Node2D
			if test_player_dado != null:
				var before_continues: int = int(test_player_dado.get("current_continues"))
				var session_node: Node = root.get_node_or_null("GameSession")
				var before_session_cont: int = int(session_node.get("current_continues")) if (session_node != null and "current_continues" in session_node) else 0
				test_player_dado.global_position = dado_pos
				await process_frame
				var picked_up: bool = bool(dado_pickup.call("interact", test_player_dado))
				await process_frame
				var after_continues: int = int(test_player_dado.get("current_continues"))
				_assert(picked_up and after_continues == before_continues + 1, "44. Coletar o Dado no Map 11 concede +1 continue ao jogador")
				if session_node != null and "current_continues" in session_node:
					_assert(int(session_node.get("current_continues")) == before_session_cont + 1, "45. Coletar o Dado no Map 11 sincroniza +1 continue em GameSession")
				var hud_node: Node = map11.get_node_or_null("PrototypeHud/%PlayerHUD")
				if hud_node == null:
					var proto_hud: Node = map11.get_node_or_null("PrototypeHud")
					if proto_hud != null:
						hud_node = proto_hud.get_node_or_null("%PlayerHUD")
				if hud_node != null:
					_assert(int(hud_node.get("current_continues")) == after_continues, "46. PlayerHUD exibe novo total de continues após coletar o Dado")
				_assert(not bool(dado_pickup.call("interact", test_player_dado)), "47. Dado consumido não pode ser coletado novamente")

		map11.queue_free()
		await process_frame

	print("RESULTADO TESTE MAP 11: %d passaram, %d falharam" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
