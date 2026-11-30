extends SceneTree

const PlayerScene: PackedScene = preload("res://scenes/actors/player/player.tscn")
const PreacherScene: PackedScene = preload("res://scenes/actors/enemies/preacher_enemy.tscn")
const Map9Scene: PackedScene = preload("res://scenes/levels/map_9.tscn")

var _passed: int = 0
var _failed: int = 0


func _assert(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("  [OK] ", label)
	else:
		_failed += 1
		printerr("  [FAIL] ", label)


func _init() -> void:
	print("=== TESTE MAP 9: ITENS DO METRÔ E INTEGRIDADE ===")
	call_deferred("_run_tests")


func _test_hero_with_items(hero_id: String) -> void:
	var session := root.get_node_or_null("GameSession")
	if session != null:
		session.set("selected_character_id", hero_id)

	var arena := Node2D.new()
	arena.name = "HeroArena_%s" % hero_id
	root.add_child(arena)

	var player := PlayerScene.instantiate() as PlayerController
	player.position = Vector2(300.0, 500.0)
	arena.add_child(player)

	var enemy := PreacherScene.instantiate() as PreacherEnemy
	enemy.position = Vector2(375.0, 500.0) # 75px à frente (dentro do alcance de ambos itens)
	enemy.set_physics_process(false)
	arena.add_child(enemy)

	var umbrella_scene: PackedScene = load("res://scenes/items/pickup_metro_umbrella.tscn") as PackedScene
	var ext_scene: PackedScene = load("res://scenes/items/pickup_metro_fire_extinguisher.tscn") as PackedScene
	var umbrella := umbrella_scene.instantiate() as HeldItemPickup
	umbrella.position = Vector2(300.0, 500.0)
	arena.add_child(umbrella)

	await process_frame
	await process_frame

	# 3. Pickup pelo teclado/interação e botão Mobile ("Pegar")
	var hint: Button = umbrella.get_hint_button()
	_assert(hint != null and hint.text == "Pegar", "%s: Prompt canônico 'Pegar' presente no pickup" % hero_id)
	umbrella._on_body_entered(player)
	_assert(hint != null and hint.visible, "%s: Prompt fica visível ao aproximar do pickup" % hero_id)

	# Simula coleta via PlayerController._try_interact_with_nearby (teclado J / botão touch ataque)
	_assert(player._try_interact_with_nearby(), "%s: Coleta do guarda-chuva via contrato register_interactable/interact" % hero_id)
	await process_frame

	var held := player.get_node_or_null("Visual/HeldItemComponent") as HeldItemComponent
	var combat := player.get_node_or_null("HeldItemCombatComponent") as HeldItemCombatComponent
	_assert(held != null and held.is_holding_item(&"metro_umbrella"), "%s: Guarda-chuva equipado no HeldItemComponent" % hero_id)
	_assert(combat != null and combat.current_durability == 9, "%s: Durabilidade inicial do guarda-chuva = 9" % hero_id)

	# 4. Offsets relativos ao socket sem alterar socket anatômico do herói
	var expected_socket: Vector2 = player.hero_data.hand_socket_offset
	_assert(held.get_hand_anchor_offset() == expected_socket, "%s: Socket anatômico do herói preservado" % hero_id)

	# 6. Golpe no vazio NÃO consome durabilidade
	player.facing_direction = -1.0 # vira para longe do inimigo
	if player.visual_root != null:
		player.visual_root.scale.x = -1.0
	player._execute_combo_attack(0)
	await physics_frame
	while player.melee_attack.is_attacking:
		await create_timer(0.04).timeout
	await create_timer(0.15).timeout
	await physics_frame
	_assert(combat.current_durability == 9, "%s: Golpe no vazio não consome durabilidade" % hero_id)

	# 5 & 6. Ataque com guarda-chuva acerta inimigo (15 de dano) e reduz durabilidade
	player.facing_direction = 1.0
	if player.visual_root != null:
		player.visual_root.scale.x = 1.0
	await physics_frame
	var e_hp0: float = enemy.health_component.current_health
	player._execute_combo_attack(0)
	while player.melee_attack.is_attacking:
		await create_timer(0.04).timeout
	_assert(is_equal_approx(e_hp0 - enemy.health_component.current_health, 15.0), "%s: Guarda-chuva causa 15 de dano via HeldItemCombatComponent" % hero_id)
	_assert(combat.current_durability == 8, "%s: Durabilidade decrementa somente no acerto confirmado (9->8)" % hero_id)

	# 8. Drop no knockdown + 9. Recoleta preservando durabilidade
	player.state_changed.emit("Fall")
	await process_frame
	_assert(not held.is_holding_item(&"metro_umbrella"), "%s: Guarda-chuva cai no chão durante knockdown (Fall)" % hero_id)
	var dropped_umbrella: HeldItemPickup = null
	for n in arena.get_children():
		if n is HeldItemPickup and n.item_profile_path.ends_with("metro_umbrella.tres"):
			dropped_umbrella = n as HeldItemPickup
			break
	_assert(dropped_umbrella != null, "%s: Pickup do guarda-chuva instanciado no chão após knockdown" % hero_id)
	if dropped_umbrella != null:
		# Simula clique direto no botão Mobile "Pegar"
		dropped_umbrella.global_position = player.global_position
		dropped_umbrella._on_body_entered(player)
		dropped_umbrella.get_hint_button().pressed.emit()
		await process_frame
		_assert(held.is_holding_item(&"metro_umbrella") and combat.current_durability == 8, "%s: Recoleta via botão Mobile preserva durabilidade restante (8)" % hero_id)

	# 7. Quebra ao atingir 0 de durabilidade (8 acertos restantes -> quebra no 9º acerto total)
	for hit_i in range(8):
		enemy.position = Vector2(375.0, 500.0)
		enemy.health_component.current_health = enemy.health_component.max_health
		enemy.current_state = EnemyAI.State.IDLE
		player._execute_combo_attack(0)
		while player.melee_attack.is_attacking:
			await create_timer(0.04).timeout
	_assert(not held.is_holding_item(&"metro_umbrella"), "%s: Guarda-chuva quebra e é removido após 9 acertos confirmados" % hero_id)

	# Testa Extintor portátil (24 de dano, 6 acertos, quebra)
	var ext := ext_scene.instantiate() as HeldItemPickup
	ext.position = player.global_position
	arena.add_child(ext)
	await process_frame
	ext._on_body_entered(player)
	_assert(player._try_interact_with_nearby() and held.is_holding_item(&"metro_fire_extinguisher"), "%s: Extintor portátil coletado e equipado" % hero_id)
	_assert(combat.current_durability == 6, "%s: Durabilidade inicial do extintor = 6" % hero_id)

	enemy.position = Vector2(370.0, 500.0)
	enemy.health_component.current_health = enemy.health_component.max_health
	enemy.current_state = EnemyAI.State.IDLE
	var e_hp1: float = enemy.health_component.current_health
	player._execute_combo_attack(0)
	while player.melee_attack.is_attacking:
		await create_timer(0.04).timeout
	_assert(is_equal_approx(e_hp1 - enemy.health_component.current_health, 24.0), "%s: Extintor causa 24 de dano via HeldItemCombatComponent" % hero_id)
	_assert(combat.current_durability == 5, "%s: Durabilidade do extintor reduz para 5" % hero_id)

	for hit_i in range(5):
		enemy.position = Vector2(370.0, 500.0)
		enemy.health_component.current_health = enemy.health_component.max_health
		enemy.current_state = EnemyAI.State.IDLE
		player._execute_combo_attack(0)
		while player.melee_attack.is_attacking:
			await create_timer(0.04).timeout
	_assert(not held.is_holding_item(&"metro_fire_extinguisher"), "%s: Extintor quebra e é removido após 6 acertos confirmados" % hero_id)

	arena.queue_free()
	await process_frame


func _run_tests() -> void:
	# 1. Existência dos dois perfis
	var p_umbrella: HeldItemProfile = load("res://resources/items/held_item_profiles/metro_umbrella.tres") as HeldItemProfile
	var p_ext: HeldItemProfile = load("res://resources/items/held_item_profiles/metro_fire_extinguisher.tres") as HeldItemProfile
	_assert(p_umbrella != null and p_umbrella.is_valid(), "1. Perfil metro_umbrella.tres existe e é válido")
	_assert(p_ext != null and p_ext.is_valid(), "1. Perfil metro_fire_extinguisher.tres existe e é válido")
	if p_umbrella != null and p_ext != null:
		_assert(is_equal_approx(p_umbrella.attack_damage, 15.0) and is_equal_approx(p_umbrella.attack_range, 136.0) and p_umbrella.max_durability == 9, "1. Parâmetros do guarda-chuva conferem (15 dmg, 136 range, dur 9)")
		_assert(is_equal_approx(p_ext.attack_damage, 24.0) and is_equal_approx(p_ext.attack_range, 154.0) and p_ext.max_durability == 6 and p_ext.attack_knockback > p_umbrella.attack_knockback, "1. Parâmetros do extintor conferem (24 dmg, 154 range, dur 6, knockback superior)")

	# 2. Carregamento dos assets
	_assert(load("res://assets/sprites/Itens/metro_umbrella.png") != null, "2. Asset metro_umbrella.png carrega")
	_assert(load("res://assets/sprites/Itens/metro_fire_extinguisher.png") != null, "2. Asset metro_fire_extinguisher.png carrega")
	_assert(load("res://assets/sprites/props/metro/metro_trash_bin.png") != null, "2. Asset metro_trash_bin.png carrega")
	_assert(load("res://assets/sprites/props/metro/metro_trash_bin_broken.png") != null, "2. Asset metro_trash_bin_broken.png carrega")

	# 3-9. Fluxo completo para Guilherme e Gabriel
	await _test_hero_with_items("guilherme")
	await _test_hero_with_items("gabriel")

	# 10. Integridade do Map 9 atualizado
	var session := root.get_node_or_null("GameSession")
	if session != null:
		session.set("has_seen_phase3_1_intro", true)
	var map9 := Map9Scene.instantiate()
	root.add_child(map9)
	await process_frame
	await process_frame

	var far_bg := map9.get_node_or_null("Background/Far") as Sprite2D
	_assert(far_bg != null and far_bg.texture != null and far_bg.texture.resource_path == "res://assets/backgrounds/maps/fase3/Fase3-1.webp", "10. Map 9 preserva background Fase3-1.webp")
	var signage := map9.get_node_or_null("Background/Mid/StationSignage")
	_assert(signage != null and signage.get_child_count() == 3, "10. Map 9 preserva sinalização independente")
	_assert(map9.get_node_or_null("World/Props/StaticProps/MetroUmbrellaPickup") != null, "10. Guarda-chuva posicionado no Map 9")
	_assert(map9.get_node_or_null("World/Props/StaticProps/MetroFireExtinguisherPickup") != null, "10. Extintor posicionado no Map 9")
	_assert(map9.get_node_or_null("World/Props/Destructibles/MetroTrashBin") != null, "10. Lixeira metálica destrutível posicionada no Map 9")
	var enemies_node := map9.get_node_or_null("World/Actors/Enemies")
	var preacher_count: int = 0
	if enemies_node != null:
		for ch in enemies_node.get_children():
			if ch is PreacherEnemy:
				preacher_count += 1
	_assert(preacher_count == 3 and enemies_node.get_child_count() == 3, "10. Map 9 contém apenas Pregadores da Plataforma como inimigos (zero jogadores de magic)")
	var exit_area := map9.get_node_or_null("ExitArea") as Area2D
	_assert(exit_area != null and not exit_area.monitoring, "10. ExitArea do Map 9 preserva bloqueio até fim do combate")

	# 11. Lixeira dropa Chinelo (Havaianas de Pau) ao ser destruída e tira metade da vida do inimigo
	var p_chinelo := load("res://resources/items/held_item_profiles/chinelo.tres") as HeldItemProfile
	_assert(p_chinelo != null and p_chinelo.is_valid() and is_equal_approx(p_chinelo.attack_damage_percent_max_hp, 0.5), "11. Perfil chinelo.tres válido com dano de 50% da vida máxima")
	var trash := map9.get_node_or_null("World/Props/Destructibles/MetroTrashBin") as DestructibleProp
	_assert(trash != null and trash.drops_item and trash.drop_item_scene != null, "11. Lixeira configurada para dropar item ao quebrar")
	if trash != null:
		trash.take_damage(999.0)
		await process_frame
		var dropped_chinelo: HeldItemPickup = null
		for ch in trash.get_parent().get_children():
			if ch is HeldItemPickup and ch.item_profile_path.ends_with("chinelo.tres"):
				dropped_chinelo = ch as HeldItemPickup
				break
		_assert(dropped_chinelo != null, "11. Chinelo dropado na cena ao destruir o lixo")
		var map9_player := map9.get_node_or_null("World/Actors/Player") as PlayerController
		var map9_enemy := map9.get_node_or_null("World/Actors/Enemies/PreacherEnemy_01") as PreacherEnemy
		_assert(map9_player != null and map9_enemy != null, "11. Player e PreacherEnemy_01 presentes no Map 9")
		if map9_player != null and map9_enemy != null and dropped_chinelo != null:
			dropped_chinelo.global_position = map9_player.global_position
			dropped_chinelo._on_body_entered(map9_player)
			_assert(map9_player._try_interact_with_nearby(), "11. Coleta do Chinelo dropado via interação")
			await process_frame
			var held_m9 := map9_player.get_node_or_null("Visual/HeldItemComponent") as HeldItemComponent
			var combat_m9 := map9_player.get_node_or_null("HeldItemCombatComponent") as HeldItemCombatComponent
			_assert(held_m9 != null and held_m9.is_holding_item(&"chinelo") and combat_m9 != null, "11. Chinelo equipado via HeldItemComponent e HeldItemCombatComponent")
			if held_m9 != null and combat_m9 != null:
				map9_enemy.global_position = map9_player.global_position + Vector2(60.0, 0.0)
				map9_enemy.set_physics_process(false)
				var max_hp: float = map9_enemy.health_component.max_health
				var hp_before: float = map9_enemy.health_component.current_health
				map9_player.facing_direction = 1.0
				if map9_player.visual_root != null:
					map9_player.visual_root.scale.x = 1.0
				map9_player._execute_combo_attack(0)
				while map9_player.melee_attack.is_attacking:
					await create_timer(0.04).timeout
				_assert(is_equal_approx(hp_before - map9_enemy.health_component.current_health, max_hp * 0.5), "11. Chinelo tira exatamente metade da vida do inimigo (%.1f)" % (max_hp * 0.5))
				_assert(not held_m9.is_holding_item(&"chinelo"), "11. Chinelo sai voando da mão ao atacar com J")
				await create_timer(0.28).timeout
				var chinelo_on_floor: HeldItemPickup = null
				for ch in map9.get_node_or_null("World/Actors").get_children():
					if ch is HeldItemPickup and ch.item_profile_path.ends_with("chinelo.tres"):
						chinelo_on_floor = ch as HeldItemPickup
						break
				if chinelo_on_floor == null:
					for ch in map9.get_node_or_null("World").get_children():
						if ch is HeldItemPickup and ch.item_profile_path.ends_with("chinelo.tres"):
							chinelo_on_floor = ch as HeldItemPickup
							break
				if chinelo_on_floor == null:
					for ch in map9.get_children():
						if ch is HeldItemPickup and ch.item_profile_path.ends_with("chinelo.tres"):
							chinelo_on_floor = ch as HeldItemPickup
							break
				_assert(chinelo_on_floor != null, "11. Chinelo após atingir o inimigo permanece no chão como pickup")

	map9.queue_free()
	await process_frame

	print("RESULTADO TESTE ITENS MAP 9: %d passaram, %d falharam" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
