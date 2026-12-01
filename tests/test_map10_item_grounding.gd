extends SceneTree

const Map10Scene: PackedScene = preload("res://scenes/levels/map_10.tscn")
const UmbrellaScene: PackedScene = preload("res://scenes/items/pickup_metro_umbrella.tscn")
const ExtinguisherScene: PackedScene = preload("res://scenes/items/pickup_metro_fire_extinguisher.tscn")
const TrashBinScene: PackedScene = preload("res://scenes/props/metro_trash_bin.tscn")

const ESCALATOR_RIGHT_EDGE: float = 380.0
const TRASH_ROOT_X: float = 417.0
const PLATFORM_FLOOR_Y: float = 545.0
const WALL_EXTINGUISHER_Y: float = 478.0
const PLAYER_REAR_LANE_Y: float = 545.0

var _passed: int = 0
var _failed: int = 0


func _init() -> void:
	print("=== TESTE MAP 10: LIXEIRA, GUARDA-CHUVA E EXTINTOR NA PILASTRA ===")
	call_deferred("_run_tests")


func _assert(condition: bool, label: String) -> void:
	if condition:
		_passed += 1
		print("  [OK] ", label)
	else:
		_failed += 1
		printerr("  [FAIL] ", label)


func _opaque_world_bounds(root_node: Node2D, sprite: Sprite2D) -> Dictionary:
	if root_node == null or sprite == null or sprite.texture == null:
		return {}
	var image: Image = sprite.texture.get_image()
	if image == null or image.is_empty():
		return {}
	var used: Rect2i = image.get_used_rect()
	if used.size == Vector2i.ZERO:
		return {}

	var texture_center: Vector2 = Vector2.ZERO
	if sprite.centered:
		texture_center = Vector2(float(image.get_width()), float(image.get_height())) * 0.5
	var min_x: float = INF
	var max_x: float = -INF
	var max_y: float = -INF
	var end_x: int = used.position.x + used.size.x
	var end_y: int = used.position.y + used.size.y
	for y in range(used.position.y, end_y):
		for x in range(used.position.x, end_x):
			if image.get_pixel(x, y).a <= 0.01:
				continue
			var corners: Array[Vector2] = [
				Vector2(float(x), float(y)),
				Vector2(float(x + 1), float(y)),
				Vector2(float(x), float(y + 1)),
				Vector2(float(x + 1), float(y + 1))
			]
			for source_point: Vector2 in corners:
				var point: Vector2 = source_point - texture_center + sprite.offset
				if sprite.flip_h:
					point.x = -point.x
				if sprite.flip_v:
					point.y = -point.y
				var world_point: Vector2 = sprite.to_global(point)
				min_x = minf(min_x, world_point.x)
				max_x = maxf(max_x, world_point.x)
				max_y = maxf(max_y, world_point.y)
	return {"left": min_x, "right": max_x, "bottom": max_y}


func _test_floor_pickup_anchor(scene: PackedScene, label: String, root_rotation: float = 0.0) -> void:
	var pickup: Node2D = scene.instantiate() as Node2D
	_assert(pickup != null, "%s: cena instancia como Node2D" % label)
	if pickup == null:
		return
	pickup.position = Vector2(448.0, PLATFORM_FLOOR_Y)
	pickup.rotation = root_rotation
	root.add_child(pickup)
	await process_frame

	var sprite: Sprite2D = pickup.get_node_or_null("Visual/Sprite2D") as Sprite2D
	var bounds: Dictionary = _opaque_world_bounds(pickup, sprite)
	var bottom_y: float = float(bounds.get("bottom", INF))
	_assert(not bounds.is_empty() and absf(bottom_y - pickup.global_position.y) <= 0.5, "%s: pixel opaco inferior encosta no piso mesmo com rotação (%.3f / %.3f)" % [label, bottom_y, pickup.global_position.y])
	_assert(pickup.y_sort_enabled, "%s: Y-Sort permanece habilitado" % label)
	_assert(pickup.get_node_or_null("PickupArea/CollisionShape2D") != null, "%s: área de coleta preservada" % label)

	pickup.queue_free()
	await process_frame


func _test_wall_extinguisher_pickup() -> void:
	var pickup: Node2D = ExtinguisherScene.instantiate() as Node2D
	_assert(pickup != null, "Extintor: cena instancia")
	if pickup == null:
		return
	pickup.position = Vector2(1363.0, WALL_EXTINGUISHER_Y)
	pickup.set("wall_mounted", true)
	pickup.set("pickup_depth_tolerance", 80.0)
	root.add_child(pickup)
	await process_frame

	var sprite: Sprite2D = pickup.get_node_or_null("Visual/Sprite2D") as Sprite2D
	var bounds: Dictionary = _opaque_world_bounds(pickup, sprite)
	var bottom_y: float = float(bounds.get("bottom", INF))
	_assert(not bounds.is_empty() and absf(bottom_y - pickup.global_position.y) <= 0.5, "Extintor: base visual alinhada ao ponto inferior do suporte")
	_assert(pickup.get("wall_mounted") == true, "Extintor: modo de montagem na pilastra ativo")
	var hint: Button = pickup.get_hint_button()
	_assert(hint != null and hint.position.y <= -170.0, "Extintor: prompt fica acima do extintor montado")
	var area_shape_node: CollisionShape2D = pickup.get_node_or_null("PickupArea/CollisionShape2D") as CollisionShape2D
	var area_shape: RectangleShape2D = area_shape_node.shape as RectangleShape2D if area_shape_node != null else null
	_assert(area_shape != null and is_equal_approx(area_shape.size.y, 112.0), "Extintor: área de coleta vertical ampliada")
	if area_shape_node != null and area_shape != null:
		var area_center_y: float = pickup.global_position.y + area_shape_node.position.y
		var area_half_height: float = area_shape.size.y * 0.5
		_assert(absf(PLAYER_REAR_LANE_Y - pickup.global_position.y) <= 80.0, "Extintor: profundidade permite alcançar a partir da faixa caminhável")
		_assert(absf(PLAYER_REAR_LANE_Y - area_center_y) <= area_half_height, "Extintor: área cobre a posição do jogador")

	pickup.queue_free()
	await process_frame


func _test_trash_grounding() -> void:
	var trash: Node2D = TrashBinScene.instantiate() as Node2D
	_assert(trash != null, "Lixeira: cena instancia")
	if trash == null:
		return
	trash.set("visual_left_edge_target_x", ESCALATOR_RIGHT_EDGE)
	trash.position = Vector2(TRASH_ROOT_X, PLATFORM_FLOOR_Y)
	root.add_child(trash)
	await process_frame

	var intact: Sprite2D = trash.get_node_or_null("Visual/Intact/Sprite2D") as Sprite2D
	var broken: Sprite2D = trash.get_node_or_null("Visual/Broken/Sprite2D") as Sprite2D
	var intact_bounds: Dictionary = _opaque_world_bounds(trash, intact)
	var broken_bounds: Dictionary = _opaque_world_bounds(trash, broken)
	_assert(not intact_bounds.is_empty() and absf(float(intact_bounds.get("bottom", INF)) - trash.global_position.y) <= 0.5, "Lixeira íntegra: base opaca apoiada no piso")
	_assert(not broken_bounds.is_empty() and absf(float(broken_bounds.get("bottom", INF)) - trash.global_position.y) <= 0.5, "Lixeira quebrada: destroços apoiados no piso")
	_assert(not intact_bounds.is_empty() and absf(float(intact_bounds.get("left", INF)) - ESCALATOR_RIGHT_EDGE) <= 0.5, "Lixeira íntegra: borda esquerda visual encontra a escada")
	_assert(not broken_bounds.is_empty() and absf(float(broken_bounds.get("left", INF)) - ESCALATOR_RIGHT_EDGE) <= 0.5, "Lixeira quebrada: borda esquerda mantém a linha de contato")
	_assert(is_equal_approx(trash.global_position.x, TRASH_ROOT_X), "Lixeira: raiz permanece em X=417; somente o sprite é compensado")
	var shape_node: CollisionShape2D = trash.get_node_or_null("CollisionShape2D") as CollisionShape2D
	var solid_shape: RectangleShape2D = shape_node.shape as RectangleShape2D if shape_node != null else null
	var collider_left: float = trash.global_position.x + shape_node.position.x - solid_shape.size.x * 0.5 if shape_node != null and solid_shape != null else INF
	_assert(is_equal_approx(collider_left, ESCALATOR_RIGHT_EDGE), "Lixeira: colisor tangencia X=380 sem sobrepor a escada")
	_assert(trash.y_sort_enabled, "Lixeira: Y-Sort preservado")
	_assert(trash.get_node_or_null("Hurtbox") != null, "Lixeira: Hurtbox preservada")
	_assert(trash.get("drops_item") == true and trash.get("drop_item_scene") != null, "Lixeira: drop ao destruir preservado")

	trash.queue_free()
	await process_frame


func _test_map10_layout() -> void:
	var map: Node2D = Map10Scene.instantiate() as Node2D
	_assert(map != null, "Map 10: cena instancia")
	if map == null:
		return

	var escalator: CollisionShape2D = map.get_node("StaticWorld/PlatformCollision/EscalatorBlocker") as CollisionShape2D
	var escalator_shape: RectangleShape2D = escalator.shape as RectangleShape2D
	var escalator_right: float = escalator.position.x + escalator_shape.size.x * 0.5
	var trash: Node2D = map.get_node("World/Props/Destructibles/MetroTrashBin") as Node2D
	var trash_shape_node: CollisionShape2D = trash.get_node("CollisionShape2D") as CollisionShape2D
	var trash_shape: RectangleShape2D = trash_shape_node.shape as RectangleShape2D
	var trash_left: float = trash.position.x + trash_shape_node.position.x - trash_shape.size.x * 0.5
	_assert(is_equal_approx(escalator_right, ESCALATOR_RIGHT_EDGE), "Escada: limite físico direito confirmado em X=380")
	_assert(is_equal_approx(trash_left, escalator_right), "Lixeira: colisor começa exatamente após a escada")
	_assert(is_equal_approx(trash.position.x, TRASH_ROOT_X) and is_equal_approx(trash.position.y, PLATFORM_FLOOR_Y), "Lixeira: raiz posicionada ao lado da escada na faixa do piso")

	var first_umbrella: Node2D = map.get_node("World/Props/StaticProps/MetroUmbrellaPickup") as Node2D
	var second_umbrella: Node2D = map.get_node("World/Props/StaticProps/MetroUmbrellaPickupSecond") as Node2D
	_assert(is_equal_approx(first_umbrella.position.y, PLATFORM_FLOOR_Y), "Primeiro guarda-chuva: âncora na linha real do piso")
	_assert(is_equal_approx(second_umbrella.position.y, PLATFORM_FLOOR_Y), "Segundo guarda-chuva: âncora na mesma linha de piso")

	var extinguisher: Node2D = map.get_node("World/Props/StaticProps/MetroFireExtinguisherPickup") as Node2D
	var pillar: CollisionShape2D = map.get_node("StaticWorld/PlatformCollision/RightPillarBlocker") as CollisionShape2D
	var pillar_shape: RectangleShape2D = pillar.shape as RectangleShape2D
	var pillar_rect := Rect2(pillar.position - pillar_shape.size * 0.5, pillar_shape.size)
	_assert(extinguisher.get("wall_mounted") == true, "Extintor: instância do Map 10 está montada na pilastra")
	_assert(pillar_rect.has_point(extinguisher.position), "Extintor: âncora dentro da área da pilastra direita")
	_assert(is_equal_approx(extinguisher.position.y, WALL_EXTINGUISHER_Y), "Extintor: posição vertical própria de suporte na pilastra")
	_assert(is_equal_approx(float(extinguisher.get("pickup_depth_tolerance")), 80.0), "Extintor: tolerância de profundidade permite coleta a partir do piso")
	_assert(map.get_node_or_null("World/Props/StaticProps/MetroWallFireExtinguisherMount") != null, "Extintor: suporte fixo da pilastra permanece independente do pickup")
	map.free()


func _run_tests() -> void:
	await _test_floor_pickup_anchor(UmbrellaScene, "Primeiro guarda-chuva", 0.15707964)
	await _test_floor_pickup_anchor(UmbrellaScene, "Segundo guarda-chuva", -0.15707964)
	await _test_wall_extinguisher_pickup()
	await _test_trash_grounding()
	_test_map10_layout()
	print("RESULTADO MAP 10: %d passaram, %d falharam" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
