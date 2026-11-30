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
		_assert_true(enemies == null or enemies.get_child_count() == 0, "Map 10 não herda inimigos do Map 9")
		map.queue_free()
		await process_frame

	print("RESULTADO TESTE MAP 10: %d passaram, %d falharam" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
