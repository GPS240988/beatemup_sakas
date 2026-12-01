extends SceneTree

var _passed: int = 0
var _failed: int = 0


func _assert_true(condition: bool, label: String) -> void:
	if condition:
		_passed += 1
		print("  [OK] ", label)
	else:
		_failed += 1
		push_error("  [FAIL] " + label)


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("=== MAP 10: GABRIEL / FALAS / VOZ DAS GIRL POWER ===")

	var sequence: Resource = load("res://resources/story/story_phase3_2_platform.tres") as Resource
	_assert_true(sequence != null, "Resource de história da plataforma carrega")
	if sequence != null:
		var events_value: Variant = sequence.get("events")
		_assert_true(events_value is Array, "Sequência preserva uma lista de eventos")
		if events_value is Array:
			var events: Array = events_value as Array
			_assert_true(events.size() == 1, "Sequência preserva um único evento narrativo")
			if not events.is_empty():
				var event: Resource = events[0] as Resource
				var texts_value: Variant = event.get("texts")
				var speakers_value: Variant = event.get("speakers")
				var valid_arrays: bool = texts_value is Array and speakers_value is Array
				_assert_true(valid_arrays, "Texts e speakers continuam como arrays serializados")
				if valid_arrays:
					var texts: Array = texts_value as Array
					var speakers: Array = speakers_value as Array
					_assert_true(texts.size() == 6 and speakers.size() == 6, "As duas falas finais antigas viraram uma única fala")
					if texts.size() == 6 and speakers.size() == 6:
						_assert_true(str(speakers[5]) == "ANDRÉ", "A última fala pertence a ANDRÉ")
						_assert_true(str(texts[5]) == "Acho que vi essa mesma marca dentro do metrô que acabou de chegar.", "Texto final foi substituído exatamente como solicitado")

	var gabriel_menu: Texture2D = load("res://assets/sprites/characters/gabriel_menu.png") as Texture2D
	_assert_true(gabriel_menu != null, "gabriel_menu.png está disponível para o painel de diálogo")
	_assert_true(ResourceLoader.exists("res://assets/audio/sfx/preacher_amplified_call.wav"), "O SFX original dos pregadores do Map 9 está disponível")

	var girl_scene: PackedScene = load("res://scenes/actors/enemies/girl_power_enemy.tscn") as PackedScene
	_assert_true(girl_scene != null, "Cena Girl Power carrega")
	if girl_scene != null:
		var girl: Node = girl_scene.instantiate()
		_assert_true("hurt_sfx_path" in girl, "Girl Power expõe configuração de voz de dano por instância")
		if "hurt_sfx_path" in girl:
			_assert_true(str(girl.get("hurt_sfx_path")).ends_with("preacher_amplified_call.wav"), "Voz padrão reutiliza o chamado dos pregadores do Map 9")
		girl.free()

	var depth_source_file: FileAccess = FileAccess.open("res://scripts/levels/map_10_train_depth.gd", FileAccess.READ)
	_assert_true(depth_source_file != null, "Script derivado com a correção de profundidade permanece presente")
	if depth_source_file != null:
		var depth_source: String = depth_source_file.get_as_text()
		depth_source_file.close()
		_assert_true(depth_source.contains("GABRIEL_MENU_PORTRAIT_PATH"), "Cinemática apresenta gabriel_menu.png")
		_assert_true(depth_source.contains("speaker_label.text = \"GABRIEL\""), "As falas das Girl Power usam Gabriel como orador")
		_assert_true(depth_source.contains("continue_label.visible = false"), "O diálogo automático não exibe prompt de avanço manual")
		_assert_true(depth_source.contains("GIRL_POWER_INTRO_LINE_DURATION") and depth_source.contains("create_timer(GIRL_POWER_INTRO_LINE_DURATION"), "A duração automática da cinemática original foi preservada")
		_assert_true(depth_source.contains("MAP10_GIRL_POWER_HURT_SFX_PATH") and depth_source.contains("ai_pai.mp3"), "Map 10 aplica ai_pai.mp3 às Girl Power")
		_assert_true(depth_source.contains("_append_platform_screen_door_motion"), "Sincronização das portas permanece no script atualizado")

	if not ResourceLoader.exists("res://assets/audio/sfx/ai_pai.mp3"):
		push_warning("ai_pai.mp3 não está no snapshot remoto; será utilizado o fallback dos pregadores até o arquivo local estar disponível.")

	print("RESULTADO: %d passaram, %d falharam" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
