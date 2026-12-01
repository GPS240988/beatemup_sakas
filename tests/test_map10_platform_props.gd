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
	print("=== TESTE MAP 10: PROPS E COLISOES DA PLATAFORMA ===")
	call_deferred("_run_tests")


func _run_tests() -> void:
	var scene := load("res://scenes/levels/map_10.tscn") as PackedScene
	_assert_true(scene != null, "Cena Map 10 carrega")
	if scene == null:
		quit(1)
		return

	var map := scene.instantiate()
	root.add_child(map)
	await process_frame

	var enemies: Node = map.get_node_or_null("World/Actors/Enemies")
	_assert_true(enemies == null or enemies.get_child_count() == 0, "Pregadores/inimigos removidos do Map 10")

	var trash: Node2D = map.get_node_or_null("World/Props/Destructibles/MetroTrashBin") as Node2D
	_assert_true(trash != null, "Lixeira do metrô presente")
	if trash != null:
		_assert_true(is_equal_approx(trash.position.y, 552.0), "Lixeira alinhada à linha de chão")
		var drop_scene: PackedScene = trash.get("drop_item_scene") as PackedScene
		_assert_true(drop_scene != null and drop_scene.resource_path == "res://scenes/items/coca_pickup.tscn", "Lixeira derruba Coca-Cola, não Havaianas")

	var static_props: Node = map.get_node_or_null("World/Props/StaticProps")
	_assert_true(static_props != null and static_props.get_node_or_null("MetroFireExtinguisherPickup") == null, "Extintor não fica mais como pickup no chão")
	_assert_true(static_props != null and static_props.get_node_or_null("MetroUmbrellaPickup") == null, "Pickup antigo de guarda-chuva removido")
	_assert_true(static_props != null and static_props.get_node_or_null("MetroUmbrellaLeaningLeft") != null, "Primeiro guarda-chuva encostado junto à lixeira")
	_assert_true(static_props != null and static_props.get_node_or_null("MetroUmbrellaLeaningRight") != null, "Segundo guarda-chuva encostado junto à lixeira")
	_assert_true(map.get_node_or_null("Background/BackProps/MetroWallFireExtinguisher") != null, "Extintor pendurado no plano de fundo antes das portas")

	var nav_region: NavigationRegion2D = map.get_node_or_null("NavigationRegion2D") as NavigationRegion2D
	_assert_true(nav_region != null and nav_region.navigation_polygon != null, "NavigationRegion2D com polígono próprio do Map 10")

	var blockers: Node = map.get_node_or_null("StaticWorld/PlatformCollision")
	_assert_true(blockers != null and blockers.get_child_count() == 4, "Bloqueios físicos para escada, duas pilastras e portas")
	map.queue_free()
	await process_frame

	print("RESULTADO: %d passaram, %d falharam" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
