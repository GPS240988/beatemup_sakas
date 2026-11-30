extends SceneTree

const PlayerScene: PackedScene = preload("res://scenes/actors/player/player.tscn")
const PreacherScene: PackedScene = preload("res://scenes/actors/enemies/preacher_enemy.tscn")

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
	print("=== TESTE SISTEMA UNIVERSAL DE EMPUNHADURA ===")
	call_deferred("_run_tests")


func _run_tests() -> void:
	# 1. Estrutura e recursos
	var grip_profile: GripPoseProfile = load("res://resources/heroes/guilherme_grip_pose_profile.tres") as GripPoseProfile
	_assert(grip_profile != null, "1. guilherme_grip_pose_profile.tres carrega")

	var umbrella: HeldItemProfile = load("res://resources/items/held_item_profiles/metro_umbrella.tres") as HeldItemProfile
	var extinguisher: HeldItemProfile = load("res://resources/items/held_item_profiles/metro_fire_extinguisher.tres") as HeldItemProfile
	_assert(umbrella != null and umbrella.grip_mode == HeldItemProfile.GripMode.SINGLE_HAND and umbrella.has_primary_grip_point(), "1. Guarda-chuva declarado como SINGLE_HAND com primary_grip_point")
	_assert(extinguisher != null and extinguisher.grip_mode == HeldItemProfile.GripMode.TWO_HANDS and extinguisher.has_valid_two_hand_grip(), "1. Extintor declarado como TWO_HANDS com dois pontos de contato válidos")
	_assert(is_equal_approx(extinguisher.visual_scale.x, extinguisher.visual_scale.y), "1. Extintor preserva escala uniforme sem deformação")

	var session := root.get_node_or_null("GameSession")
	if session != null:
		session.set("selected_character_id", "guilherme")

	var arena := Node2D.new()
	arena.name = "UniversalGripArena"
	root.add_child(arena)

	var player := PlayerScene.instantiate() as PlayerController
	player.position = Vector2(300.0, 520.0)
	arena.add_child(player)
	await process_frame
	await process_frame

	var anim_sprite: AnimatedSprite2D = player.anim_sprite
	var sf: SpriteFrames = anim_sprite.sprite_frames
	var expected_anims: Dictionary = {
		&"hold_idle_1h": 3,
		&"hold_walk_1h": 4,
		&"hold_attack_1h": 6,
		&"hold_guard_1h": 2,
		&"hold_idle_2h": 3,
		&"hold_walk_2h": 4,
		&"hold_attack_2h": 6,
		&"hold_guard_2h": 2,
	}
	var all_dims_ok: bool = true
	var all_alpha_ok: bool = true
	for anim_name in expected_anims.keys():
		var count: int = int(expected_anims[anim_name])
		_assert(sf.has_animation(anim_name) and sf.get_frame_count(anim_name) == count, "1. Animação %s possui %d quadros" % [String(anim_name), count])
		for i in range(sf.get_frame_count(anim_name)):
			var tex: Texture2D = sf.get_frame_texture(anim_name, i)
			if tex == null or tex.get_size() != Vector2(220.0, 300.0):
				all_dims_ok = false
			elif tex.get_image() != null and tex.get_image().get_pixel(0, 0).a > 0.01:
				all_alpha_ok = false
	_assert(all_dims_ok, "1. Todos os 30 quadros de empunhadura têm dimensão 220x300 px")
	_assert(all_alpha_ok, "1. Todos os quadros preservam transparência RGBA")

	var held := HeldItemComponent.attach_to_player(player)
	var combat := HeldItemCombatComponent.attach_to_player(player)
	_assert(held != null and combat != null, "1. HeldItemComponent e HeldItemCombatComponent anexados")

	# 2. Empunhadura de uma mão (Guarda-chuva)
	_assert(held.equip_profile(umbrella), "2. Guarda-chuva equipado via equip_profile")
	player._update_animation(&"idle")
	await process_frame
	_assert(anim_sprite.animation == &"hold_idle_1h", "2. Parado com 1H seleciona hold_idle_1h")
	_assert(held.is_using_pose_driven_grip(), "2. Sistema utiliza GripPoseProfile por quadro")
	var p_overlay: Sprite2D = held.get_hand_overlay_sprite()
	var s_overlay: Sprite2D = held.get_secondary_hand_overlay_sprite()
	_assert(p_overlay != null and p_overlay.visible, "2. Overlay da mão dominante visível em 1H")
	_assert(s_overlay != null and not s_overlay.visible, "2. Overlay da segunda mão oculto em 1H")

	# Verifica alinhamento exato do primary_grip_point sobre a mão dominante
	var item_spr: Sprite2D = held.get_item_sprite()
	var item_tex_size: Vector2 = umbrella.texture.get_size()
	var p_grip_world_local: Vector2 = item_spr.position + ((umbrella.primary_grip_point - Vector2(0.5, 0.5)) * item_tex_size * umbrella.visual_scale).rotated(item_spr.rotation)
	var p_pose: GripPoseFrame = grip_profile.get_frame_pose(anim_sprite.animation, anim_sprite.frame)
	var p_anchor_local: Vector2 = anim_sprite.position + ((p_pose.primary_hand_anchor - Vector2(110.0, 150.0)) * anim_sprite.scale)
	_assert(p_grip_world_local.distance_to(p_anchor_local) < 1.5, "2. Ponto de contato 1H alinhado exatamente à âncora da mão")

	player._update_animation(&"walk")
	await process_frame
	_assert(anim_sprite.animation == &"hold_walk_1h", "2. Caminhada com 1H seleciona hold_walk_1h")
	player._update_animation(&"guard")
	await process_frame
	_assert(anim_sprite.animation == &"hold_guard_1h", "2. Guarda com 1H seleciona hold_guard_1h")

	# Ataque 1H e espelhamento
	player._update_facing_direction(-1.0)
	_assert(player.visual_root.scale.x == -1.0, "2. Espelhamento horizontal negativo aplicado ao Visual")
	player._update_facing_direction(1.0)
	player._execute_combo_attack(0)
	await physics_frame
	_assert(anim_sprite.animation == &"hold_attack_1h", "2. Ataque com 1H seleciona hold_attack_1h")
	while player.melee_attack.is_attacking:
		await create_timer(0.04).timeout
	await create_timer(0.15).timeout
	player._update_animation(&"idle")
	await process_frame
	_assert(anim_sprite.animation == &"hold_idle_1h", "2. Recuperação retorna para hold_idle_1h")

	# 3. Empunhadura de duas mãos (Extintor)
	_assert(held.equip_profile(extinguisher), "3. Troca de objeto equipa extintor (TWO_HANDS)")
	player._update_animation(&"idle")
	await process_frame
	_assert(anim_sprite.animation == &"hold_idle_2h", "3. Parado com 2H seleciona hold_idle_2h")
	_assert(p_overlay.visible and s_overlay.visible, "3. Ambos overlays de mão visíveis sobre o extintor em 2H")
	_assert(is_equal_approx(item_spr.scale.x, item_spr.scale.y), "3. Escala do extintor permanece uniforme após equipar")

	# Verifica alinhamento simultâneo das duas mãos em TWO_HANDS
	var ext_size: Vector2 = extinguisher.texture.get_size()
	var ext_p_local: Vector2 = item_spr.position + ((extinguisher.primary_grip_point - Vector2(0.5, 0.5)) * ext_size * extinguisher.visual_scale).rotated(item_spr.rotation)
	var ext_s_local: Vector2 = item_spr.position + ((extinguisher.secondary_grip_point - Vector2(0.5, 0.5)) * ext_size * extinguisher.visual_scale).rotated(item_spr.rotation)
	var p2_pose: GripPoseFrame = grip_profile.get_frame_pose(anim_sprite.animation, anim_sprite.frame)
	var p2_anc_local: Vector2 = anim_sprite.position + ((p2_pose.primary_hand_anchor - Vector2(110.0, 150.0)) * anim_sprite.scale)
	var s2_anc_local: Vector2 = anim_sprite.position + ((p2_pose.secondary_hand_anchor - Vector2(110.0, 150.0)) * anim_sprite.scale)
	var hand_dir: Vector2 = (s2_anc_local - p2_anc_local).normalized()
	var item_dir: Vector2 = (ext_s_local - ext_p_local).normalized()
	_assert(ext_p_local.distance_to(p2_anc_local) < 1.5, "3. Mão dominante 2H travada na alça superior do extintor")
	_assert(hand_dir.dot(item_dir) > 0.99, "3. Eixo do extintor alinhado colinearmente às duas mãos")

	player.set_physics_process(false)
	player._update_animation(&"walk")
	await process_frame
	_assert(anim_sprite.animation == &"hold_walk_2h", "3. Caminhada com 2H seleciona hold_walk_2h")
	player._update_animation(&"guard")
	await process_frame
	_assert(anim_sprite.animation == &"hold_guard_2h", "3. Guarda com 2H seleciona hold_guard_2h")
	player.set_physics_process(true)

	# Ataque pesado 2H e dano em inimigo em outra pista Y
	var enemy := PreacherScene.instantiate() as PreacherEnemy
	enemy.position = Vector2(375.0, 520.0)
	enemy.set_physics_process(false)
	arena.add_child(enemy)
	await process_frame
	var hp0: float = enemy.health_component.current_health
	player._execute_combo_attack(0)
	await physics_frame
	_assert(anim_sprite.animation == &"hold_attack_2h", "3. Ataque pesado 2H seleciona hold_attack_2h")
	while player.melee_attack.is_attacking:
		await create_timer(0.04).timeout
	_assert(is_equal_approx(hp0 - enemy.health_component.current_health, 24.0), "3. Ataque 2H causa 24 de dano e consome durabilidade")
	_assert(combat.current_durability == 5, "3. Durabilidade do extintor reduz de 6 para 5")

	# 4. Voadora oculta item/overlays e Fall derruba item no chão
	player.set_physics_process(false)
	anim_sprite.play(&"jump_atk")
	await process_frame
	await process_frame
	_assert(anim_sprite.animation == &"jump_atk" and not item_spr.visible and not p_overlay.visible and not s_overlay.visible, "4. Voadora (jump_atk) oculta item e overlays (anim=%s, item=%s, p=%s, s=%s)" % [anim_sprite.animation, item_spr.visible, p_overlay.visible, s_overlay.visible])
	player.set_physics_process(true)
	player._is_jumping = false
	player.combat_state = PlayerController.CombatState.NORMAL
	if player.melee_attack != null:
		player.melee_attack.cancel_attack()
	player._update_animation(&"idle")
	await process_frame

	player.state_changed.emit("Fall")
	await process_frame
	_assert(not held.is_holding_item(), "4. Fall derruba o item e limpa empunhadura")
	_assert(not item_spr.visible and not p_overlay.visible and not s_overlay.visible, "4. Nenhum item/overlay fica preso após queda")
	player._update_animation(&"idle")
	await process_frame
	_assert(anim_sprite.animation == &"idle", "4. Sem item equipado retorna exatamente para idle padrão")

	# 5. Demo scene carrega sem erros
	var demo_scene: PackedScene = load("res://scenes/tests/grip_demo.tscn") as PackedScene
	_assert(demo_scene != null, "5. Cena de demonstração visual grip_demo.tscn carrega")
	if demo_scene != null:
		var demo := demo_scene.instantiate()
		root.add_child(demo)
		await process_frame
		_assert(demo.get_child_count() >= 7, "5. Cena de demonstração contém todas as 7 poses comparativas")
		demo.queue_free()

	arena.queue_free()
	await process_frame

	print("RESULTADO TESTE EMPUNHADURA UNIVERSAL: %d passaram, %d falharam" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
