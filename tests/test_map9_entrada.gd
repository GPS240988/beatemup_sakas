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

	var signage := map9.get_node_or_null("Background/Mid/StationSignage")
	_assert_true(signage != null, "StationSignage independente criado")
	if signage != null:
		_assert_true(signage.get_node_or_null("StationIdentitySign") != null, "Placa de identificação da estação presente")
		_assert_true(signage.get_node_or_null("PublicInfoPanel") != null, "Painel informativo público presente")
		_assert_true(signage.get_node_or_null("MezzanineDirectionSign") != null, "Sinalização de circulação pública ao mezanino presente")

	var npcs := map9.get_node_or_null("World/Actors/NPCs")
	_assert_true(npcs != null and npcs.get_child_count() == 0, "Sem NPCs inseridos no cenário")

	var enemies := map9.get_node_or_null("World/Actors/Enemies")
	_assert_true(enemies != null and enemies.get_child_count() == 3, "3 inimigos iniciais posicionados no átrio")

	var exit_area := map9.get_node_or_null("ExitArea") as Area2D
	_assert_true(exit_area != null and not exit_area.monitoring, "ExitArea inicia desativada até derrotar inimigos")

	# 3. MapMenu: Estágio 03 no continue (debug/local) vs deploy
	if session != null:
		session.set_meta("map_entry_context", "continue")
	var menu_scene := load("res://scenes/ui/map_menu.tscn") as PackedScene
	_assert_true(menu_scene != null, "map_menu.tscn carrega")
	var menu := menu_scene.instantiate()
	root.add_child(menu)
	await process_frame
	await process_frame

	_assert_true(menu.call("is_stage_unlocked", 6) == OS.is_debug_build(), "Estágio 03 liberado no continue local/Godot e bloqueado no deploy")
	_assert_true(menu.call("is_stage3_map_playable", 0) == OS.is_debug_build(), "Mapa 3-1 jogável no continue local/Godot")
	menu.call("_enter_stage_03", 0)
	await process_frame
	_assert_true(bool(menu.call("is_stage3_navigation_active")) == OS.is_debug_build(), "Navegação interna do Estágio 03 ativada no continue local")

	menu.queue_free()
	map9.queue_free()
	await process_frame

	print("RESULTADO TESTE MAP 9: %d passaram, %d falharam" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
