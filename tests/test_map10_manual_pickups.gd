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
	print("=== TESTE MAP 10: PICKUPS MANUAIS ===")
	call_deferred("_run_tests")


func _run_tests() -> void:
	var packed := load("res://scenes/levels/map_10.tscn") as PackedScene
	_assert_true(packed != null, "map_10.tscn carrega")
	if packed == null:
		quit(1)
		return

	var map := packed.instantiate()
	var props := map.get_node_or_null("World/Props/StaticProps")
	_assert_true(props != null, "StaticProps existe")
	if props != null:
		var umbrella_right := props.get_node_or_null("MetroUmbrellaLeaningRight")
		var umbrella_left := props.get_node_or_null("MetroUmbrellaLeaningLeft")
		var extinguisher := props.get_node_or_null("MetroWallFireExtinguisherPickup")

		_assert_true(umbrella_right != null, "Guarda-chuva direito está instanciado")
		_assert_true(umbrella_left != null, "Segundo guarda-chuva possui instância independente")
		_assert_true(extinguisher != null, "Extintor possui instância independente")

		if umbrella_right != null:
			_assert_true(
				str(umbrella_right.get("item_profile_path")) == "res://resources/items/held_item_profiles/metro_umbrella.tres",
				"Guarda-chuva direito usa o perfil equipável oficial"
			)
		if umbrella_left != null:
			_assert_true(
				str(umbrella_left.get("item_profile_path")) == "res://resources/items/held_item_profiles/metro_umbrella.tres",
				"Guarda-chuva esquerdo usa o perfil equipável oficial"
			)
			_assert_true(
				umbrella_left.has_method("interact"),
				"Segundo guarda-chuva implementa interação de coleta"
			)
			_assert_true(
				umbrella_left.get("position") == Vector2(907, 533),
				"Segundo guarda-chuva mantém posição manual"
			)
		if extinguisher != null:
			_assert_true(
				str(extinguisher.get("item_profile_path")) == "res://resources/items/held_item_profiles/metro_fire_extinguisher.tres",
				"Extintor usa o perfil equipável oficial"
			)
			_assert_true(
				extinguisher.has_method("interact"),
				"Extintor implementa interação de coleta"
			)
			var visual := extinguisher.get_node_or_null("Visual") as Node2D
			_assert_true(
				visual != null and visual.position == Vector2(0, -128),
				"Visual do extintor permanece montado na parede"
			)
			_assert_true(
				extinguisher.get("position") == Vector2(1060, 640),
				"Área de interação do extintor fica na faixa alcançável pelo jogador"
			)

	map.free()
	print("RESULTADO: %d passaram, %d falharam" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
