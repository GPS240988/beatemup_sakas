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
	print("=== TESTE MAP 10: ANCORAGEM E ARMAS COLETÁVEIS ===")
	call_deferred("_run_tests")


func _run_tests() -> void:
	var scene := load("res://scenes/levels/map_10.tscn") as PackedScene
	_assert_true(scene != null, "Cena Map 10 carrega")
	if scene == null:
		quit(1)
		return

	var map := scene.instantiate()
	# Executa apenas a limpeza dos nós herdados, sem iniciar gameplay/cutscene.
	map.call("_remove_inherited_stage3_enemies")
	map.call("_remove_inherited_ground_pickups")

	var trash: Node2D = map.get_node_or_null("World/Props/Destructibles/MetroTrashBin") as Node2D
	_assert_true(trash != null, "Lixeira do metrô presente")
	if trash != null:
		_assert_true(is_equal_approx(trash.position.y, 598.0), "Origem da lixeira compensada para apoiar a arte no piso")
		var drop_scene: PackedScene = trash.get("drop_item_scene") as PackedScene
		_assert_true(drop_scene != null and drop_scene.resource_path == "res://scenes/items/coca_pickup.tscn", "Lixeira mantém drop de Coca-Cola")

	var static_props: Node = map.get_node_or_null("World/Props/StaticProps")
	_assert_true(static_props != null, "Container StaticProps presente")
	if static_props != null:
		var umbrella_left: Node = static_props.get_node_or_null("MetroUmbrellaLeaningLeft")
		var umbrella_right: Node = static_props.get_node_or_null("MetroUmbrellaLeaningRight")
		var extinguisher: Node = static_props.get_node_or_null("MetroWallFireExtinguisherPickup")
		_assert_true(umbrella_left != null and umbrella_right != null, "Dois guarda-chuvas permanecem posicionados junto à lixeira")
		_assert_true(extinguisher != null, "Extintor de parede permanece presente e coletável")
		_assert_true(static_props.get_node_or_null("MetroUmbrellaPickup") == null, "Pickup herdado do Map 9 removido")
		_assert_true(static_props.get_node_or_null("MetroFireExtinguisherPickup") == null, "Pickup herdado do Map 9 removido")

		if umbrella_left != null:
			_assert_true(umbrella_left.has_method("interact"), "Guarda-chuva esquerdo usa HeldItemPickup")
			_assert_true(str(umbrella_left.get("item_profile_path")) == "res://resources/items/held_item_profiles/metro_umbrella.tres", "Guarda-chuva usa perfil oficial")
			var left_profile := load("res://resources/items/held_item_profiles/metro_umbrella.tres")
			_assert_true(bool(left_profile.get("attack_enabled")), "Perfil do guarda-chuva permite ataque")
			var left_visual := umbrella_left.get_node_or_null("Visual") as Node2D
			_assert_true(left_visual != null and is_equal_approx(left_visual.position.y, 32.0), "Sprite do guarda-chuva compensado até a linha do piso")

		if umbrella_right != null:
			_assert_true(umbrella_right.has_method("interact"), "Guarda-chuva direito usa HeldItemPickup")
			_assert_true(str(umbrella_right.get("item_profile_path")) == "res://resources/items/held_item_profiles/metro_umbrella.tres", "Segundo guarda-chuva usa perfil oficial")

		if extinguisher != null:
			_assert_true(extinguisher.has_method("interact"), "Extintor usa HeldItemPickup e pode ser recolhido")
			_assert_true(str(extinguisher.get("item_profile_path")) == "res://resources/items/held_item_profiles/metro_fire_extinguisher.tres", "Extintor usa perfil oficial")
			var extinguisher_profile := load("res://resources/items/held_item_profiles/metro_fire_extinguisher.tres")
			_assert_true(bool(extinguisher_profile.get("attack_enabled")), "Perfil do extintor permite ataque")
			var extinguisher_visual := extinguisher.get_node_or_null("Visual") as Node2D
			_assert_true(extinguisher_visual != null and is_equal_approx(extinguisher_visual.position.y, -128.0), "Extintor continua montado visualmente na parede")

	var enemies: Node = map.get_node_or_null("World/Actors/Enemies")
	_assert_true(enemies == null or enemies.get_child_count() == 0, "Map 10 não mantém inimigos pregadores herdados")

	var nav_region: NavigationRegion2D = map.get_node_or_null("NavigationRegion2D") as NavigationRegion2D
	_assert_true(nav_region != null and nav_region.navigation_polygon != null, "NavigationRegion2D mantém polígono próprio")

	var blockers: Node = map.get_node_or_null("StaticWorld/PlatformCollision")
	_assert_true(blockers != null and blockers.get_child_count() == 4, "Bloqueadores físicos de escada, pilastras e portas preservados")

	map.free()
	print("RESULTADO: %d passaram, %d falharam" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
