extends SceneTree

const Map10DepthScript: Script = preload("res://scripts/levels/map_10_train_depth.gd")
const Map10BaseScript: Script = preload("res://scripts/levels/map_10.gd")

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
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("=== TESTE MAP 10: PROFUNDIDADE DO TREM / VIDRO DA PLATAFORMA ===")
	_assert_true(Map10DepthScript != null, "Script de profundidade carrega")
	_assert_true(Map10DepthScript.get_base_script() == Map10BaseScript, "Script conserva map_10.gd como base")

	var packed_scene: PackedScene = load("res://scenes/levels/map_10.tscn") as PackedScene
	_assert_true(packed_scene != null, "Cena Map 10 carrega")
	if packed_scene == null:
		quit(1)
		return

	var scene_instance: Node = packed_scene.instantiate()
	_assert_true(scene_instance != null and scene_instance.get_script() == Map10DepthScript, "Map 10 usa o script derivado de profundidade")
	if scene_instance != null:
		scene_instance.free()

	var map: Node2D = Map10DepthScript.new() as Node2D
	var background := Node2D.new()
	background.name = "Background"
	background.z_index = -10
	map.add_child(background)

	var far := Sprite2D.new()
	far.name = "Far"
	far.texture = load("res://assets/backgrounds/maps/fase3/Fase3-2.webp") as Texture2D
	far.centered = false
	background.add_child(far)

	map.set("_train_carriage_texture", load("res://assets/sprites/props/metro/metro_train_carriage.png"))
	map.set("_train_open_door_texture", load("res://assets/sprites/props/metro/metro_train_open_door.png"))
	map.call("_create_boarding_train")

	var train: Sprite2D = map.get("_boarding_train") as Sprite2D
	_assert_true(train != null, "Carroceria oficial é criada")
	if train != null:
		_assert_true(is_equal_approx(train.position.y, 285.0), "Trem inicia alinhado à faixa dos vidros, não sobre o piso")
		_assert_true(train.get_parent() == background and train.z_index == 1, "Trem permanece no plano de fundo")

	var overlay: Node2D = map.get_node_or_null("BoardingPlatformDepthOverlay") as Node2D
	_assert_true(overlay != null, "Camada de vidro/pilastra é criada sobre o trem")
	if overlay != null:
		_assert_true(overlay.z_index == -7 and not overlay.z_as_relative, "Camada de estação fica sobre o trem e atrás dos atores")
		_assert_true(overlay.get_node_or_null("GlassLeft") != null, "Vidro esquerdo recomposto sobre o trem")
		_assert_true(overlay.get_node_or_null("GlassRightWithDoorCutout") != null, "Vidro direito mantém recorte transparente para o par móvel")
		_assert_true(overlay.get_node_or_null("ForegroundPillar") != null, "Pilastra central permanece à frente do trem")

		var glass_right: Sprite2D = overlay.get_node_or_null("GlassRightWithDoorCutout") as Sprite2D
		if glass_right != null and glass_right.texture != null:
			var glass_image: Image = glass_right.texture.get_image()
			var cutout_alpha: float = glass_image.get_pixel(187, 116).a if glass_image != null else 1.0
			_assert_true(is_zero_approx(cutout_alpha), "Recorte do par de portas fica transparente no vidro recomposto")

		var platform_left: Sprite2D = overlay.get_node_or_null("PlatformScreenDoorLeft") as Sprite2D
		var platform_right: Sprite2D = overlay.get_node_or_null("PlatformScreenDoorRight") as Sprite2D
		_assert_true(platform_left != null and platform_right != null, "Duas folhas móveis da plataforma são criadas")
		if platform_left != null and platform_right != null:
			_assert_true(is_equal_approx(platform_left.position.x, 1557.0), "Folha esquerda inicia fechada na posição original")
			_assert_true(is_equal_approx(platform_right.position.x, 1627.0), "Folha direita inicia fechada na posição original")
			_assert_true(is_equal_approx(platform_left.modulate.a, 0.42) and is_equal_approx(platform_right.modulate.a, 0.42), "Folhas preservam transparência e reflexo do vidro")

		var open_targets: Dictionary = map.call("_get_platform_screen_door_target_positions", true)
		var close_targets: Dictionary = map.call("_get_platform_screen_door_target_positions", false)
		_assert_true(is_equal_approx(float(open_targets.get("left", 0.0)), 1487.0), "Folha esquerda abre deslizando para fora do vão")
		_assert_true(is_equal_approx(float(open_targets.get("right", 0.0)), 1697.0), "Folha direita abre deslizando para fora do vão")
		_assert_true(is_equal_approx(float(close_targets.get("left", 0.0)), 1557.0) and is_equal_approx(float(close_targets.get("right", 0.0)), 1627.0), "Folhas retornam à posição fechada após o embarque")

	map.set("_boarding_train", train)
	map.call("_create_train_open_door_overlay")
	var open_door: Sprite2D = map.get("_boarding_open_door") as Sprite2D
	_assert_true(open_door != null, "Overlay oficial da porta é criado")
	if open_door != null:
		_assert_true(is_equal_approx(open_door.position.y, 383.375) and is_equal_approx(open_door.position.x, 1626.5), "Porta aberta alinha com um módulo de vidro à direita da pilastra")

	map.free()
	print("RESULTADO: %d passaram, %d falharam" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
