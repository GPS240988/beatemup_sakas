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


func _init() -> void:
	print("=== TESTE MAP 10: ESTAÇÃO VILA PRUDENTE — A PLATAFORMA ===")
	call_deferred("_run_tests")


func _run_tests() -> void:
	var sequence := load("res://resources/story/story_phase3_2_platform.tres")
	_assert_true(sequence != null, "StorySequence da Plataforma carrega")
	if sequence != null:
		_assert_true(str(sequence.get("sequence_id")) == "story_phase3_2_platform", "ID da sequência correto")
		var events: Array = sequence.get("events")
		_assert_true(events.size() == 1, "Sequência possui um evento de diálogo")
		if events.size() == 1:
			var event: Resource = events[0]
			var texts: Array = event.get("texts")
			var speakers: Array = event.get("speakers")
			_assert_true(texts.size() == 7 and speakers.size() == 7, "Diálogo possui sete falas")
			_assert_true(speakers == ["ALESSANDRO", "JULIANA", "GUILHERME", "ALESSANDRO", "GABRIEL", "ANDRÉ", "GUILHERME"], "Ordem dos locutores preservada")
			_assert_true(str(event.get("image_path")) == "res://assets/backgrounds/maps/fase3/Fase3-2.webp", "Diálogo usa o background oficial Fase3-2.webp")

	var girl_power_frames := load("res://scenes/actors/enemies/girl_power_enemy_frames.tres") as SpriteFrames
	_assert_true(girl_power_frames != null, "SpriteFrames de Girl Power carrega")
	if girl_power_frames != null:
		var expected_frames: Dictionary = {
			"idle": 2,
			"walk": 4,
			"guard": 1,
			"punch": 5,
			"hurt": 2,
			"fall": 1,
			"downed": 1,
			"getup": 4,
			"death": 1
		}
		for animation_name: String in expected_frames:
			var expected_count: int = int(expected_frames[animation_name])
			var valid_animation: bool = girl_power_frames.has_animation(animation_name)
			_assert_true(valid_animation, "Animação %s registrada" % animation_name)
			if valid_animation:
				_assert_true(girl_power_frames.get_frame_count(animation_name) == expected_count, "Animação %s possui %d quadro(s)" % [animation_name, expected_count])

	var girl_power_scene := load("res://scenes/actors/enemies/girl_power_enemy.tscn") as PackedScene
	_assert_true(girl_power_scene != null, "Cena girl_power_enemy.tscn carrega")
	if girl_power_scene != null:
		var preview_enemy := girl_power_scene.instantiate()
		var preview_sprite := preview_enemy.get_node_or_null("Visual/AnimatedSprite2D") as AnimatedSprite2D
		_assert_true(preview_sprite != null and preview_sprite.sprite_frames == girl_power_frames, "Cena usa o SpriteFrames dedicado")
		var enemy_script: Script = preview_enemy.get_script() as Script
		_assert_true(enemy_script != null and enemy_script.resource_path.ends_with("girl_power_enemy.gd"), "Cena usa o controlador tático Girl Power")
		var punch_available: bool = preview_sprite != null and preview_sprite.sprite_frames != null and preview_sprite.sprite_frames.has_animation("punch")
		_assert_true(punch_available, "Ataque de bastão está disponível para a EnemyAI")
		_assert_true(preview_sprite != null and preview_sprite.position == Vector2(0.0, -120.0) and preview_sprite.scale == Vector2(0.8, 0.8), "Sprite respeita escala e âncora dos pés")
		var impact_zones := preview_enemy.get_node_or_null("ImpactZones")
		_assert_true(impact_zones != null and int(impact_zones.get("profile")) == 2, "ImpactZones usa o perfil anatômico 220x300")
		preview_enemy.free()

	var scene := load("res://scenes/levels/map_10.tscn") as PackedScene
	_assert_true(scene != null, "map_10.tscn carrega")
	if scene != null:
		var map := scene.instantiate()
		root.add_child(map)
		await process_frame
		var far := map.get_node_or_null("Background/Far") as Sprite2D
		_assert_true(far != null and far.texture != null, "Background da plataforma possui textura")
		if far != null and far.texture != null:
			_assert_true(far.texture.get_size() == Vector2(2048.0, 704.0), "Background possui 2048x704")
		_assert_true(int(map.get("stage_number")) == 3 and int(map.get("section_number")) == 2, "Identificação FASE 3-2 aplicada")

		var enemies := map.get_node_or_null("World/Actors/Enemies")
		_assert_true(enemies != null and enemies.get_child_count() == 3, "Map 10 contém somente três inimigas Girl Power")
		if enemies != null:
			var expected_names: Array[String] = ["GirlPowerEnemy_01", "GirlPowerEnemy_02", "GirlPowerEnemy_03"]
			var expected_positions: Array[Vector2] = [Vector2(980, 560), Vector2(1211, 603), Vector2(1689, 575)]
			var expected_archetypes: Array[int] = [0, 1, 3]
			var palette_colors: Array = []
			var preacher_count: int = 0
			for child: Node in enemies.get_children():
				if str(child.name).begins_with("PreacherEnemy_"):
					preacher_count += 1
			_assert_true(preacher_count == 0, "Nenhum PreacherEnemy herdado do Map 9 permanece no Map 10")
			for i: int in range(expected_names.size()):
				var girl_power: CharacterBody2D = enemies.get_node_or_null(expected_names[i]) as CharacterBody2D
				_assert_true(girl_power != null, "%s foi instanciada" % expected_names[i])
				if girl_power == null:
					continue
				_assert_true(girl_power.position == expected_positions[i], "%s preserva a posição de entrada" % expected_names[i])
				_assert_true(girl_power.is_in_group("enemies"), "%s pertence ao grupo enemies" % expected_names[i])
				_assert_true(int(girl_power.get("archetype")) == expected_archetypes[i], "%s recebe arquétipo tático distinto" % expected_names[i])
				var sprite := girl_power.get_node_or_null("Visual/AnimatedSprite2D") as AnimatedSprite2D
				_assert_true(sprite != null and sprite.animation == &"idle", "%s inicia em idle" % expected_names[i])
				if sprite != null and sprite.material is ShaderMaterial:
					var material: ShaderMaterial = sprite.material as ShaderMaterial
					_assert_true(is_equal_approx(float(material.get_shader_parameter("source_hue")), 0.0), "%s detecta a camisa vermelha no shader" % expected_names[i])
					_assert_true(not bool(material.get_shader_parameter("preserve_original")), "%s permite aplicar a paleta do arquétipo" % expected_names[i])
					var palette_value: Variant = material.get_shader_parameter("palette_color")
					if palette_value is Vector3:
						palette_colors.append(palette_value)
				else:
					_assert_true(false, "%s possui ShaderMaterial próprio" % expected_names[i])
				_assert_true(girl_power.has_method("_show_speech_bubble"), "%s implementa balão de fala" % expected_names[i])
				_assert_true(girl_power.has_method("_clear_speech_bubble"), "%s limpa o balão de fala" % expected_names[i])
			if palette_colors.size() == 3:
				_assert_true(palette_colors[0] != palette_colors[1] and palette_colors[1] != palette_colors[2] and palette_colors[0] != palette_colors[2], "As três inimigas recebem paletas visivelmente diferentes")
		_assert_true(bool(map.get("reinforcement_waves_enabled")), "Map 10 habilita onda de reforços")
		_assert_true(int(map.get("reinforcement_count")) == 3, "Onda de reforço contém três Girl Power")
		_assert_true(int(map.get("reinforcement_trigger_enemy_count")) == 1, "Onda inicia quando restar uma inimiga inicial")
		_assert_true(map.get("reinforcement_enemy_scene") != null, "Respawn utiliza a cena Girl Power")
		var respawn_archetypes: Array = map.get("reinforcement_archetypes")
		_assert_true(respawn_archetypes == [2, 3, 1], "Reforços recebem Tank, Flanker e Aggressor")
		_assert_true(map.has_method("_run_girl_power_intro_cinematic"), "Map 10 executa a apresentação cinematográfica pós-diálogo")
		map.queue_free()
		await process_frame

	print("RESULTADO TESTE MAP 10: %d passaram, %d falharam" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
