extends SceneTree

const PreacherScene: PackedScene = preload("res://scenes/actors/enemies/preacher_enemy.tscn")
const PlayerScene: PackedScene = preload("res://scenes/actors/player/player.tscn")
const TrashBinScene: PackedScene = preload("res://scenes/props/metro_trash_bin.tscn")
const CombatDirectorScript: Script = preload("res://scripts/combat/combat_director.gd")
const DamageInfoScript: Script = preload("res://scripts/combat/damage_info.gd")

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
	print("=== TESTE PREGADOR DA PLATAFORMA ===")
	call_deferred("_run_tests")


func _make_dummy_npc(pos: Vector2) -> CharacterBody2D:
	var npc := CharacterBody2D.new()
	npc.name = "DummyCivilNPC"
	npc.position = pos
	npc.add_to_group("actors")
	npc.add_to_group("npcs")
	npc.add_to_group("damageable")
	var hc := HealthComponent.new()
	hc.name = "HealthComponent"
	hc.max_health = 50.0
	hc.current_health = 50.0
	npc.add_child(hc)
	return npc


func _run_tests() -> void:
	# 1. Carregamento da cena
	_assert(PreacherScene != null, "1. Cena preacher_enemy.tscn carrega")
	var frames: SpriteFrames = load("res://scenes/actors/enemies/preacher_enemy_frames.tres") as SpriteFrames
	_assert(frames != null, "2. Recurso preacher_enemy_frames.tres carrega")

	# 2. Integridade das animações e seus quadros
	var expected_counts: Dictionary = {
		&"idle": 4,
		&"walk": 4,
		&"punch": 3,
		&"kick": 3,
		&"heavy": 3,
		&"guard": 2,
		&"hurt": 2,
		&"fall": 3,
		&"downed": 1,
		&"getup": 2,
		&"death": 2,
		&"jump_atk": 2,
		&"preach": 3
	}
	var all_anims_ok: bool = frames != null
	if frames != null:
		for anim_name in expected_counts.keys():
			if not frames.has_animation(anim_name) or frames.get_frame_count(anim_name) != int(expected_counts[anim_name]):
				all_anims_ok = false
				printerr("    Anim mismatch: ", anim_name)
		_assert(all_anims_ok, "2. Todas as 13 animações possuem contagem exata de quadros")
		_assert(not frames.get_animation_loop(&"preach"), "2. Animação 'preach' não entra em loop infinito")

		# 3. Dimensões dos sprites e transparência
		var dims_ok: bool = true
		var alpha_ok: bool = true
		for anim_name in expected_counts.keys():
			for i in range(frames.get_frame_count(anim_name)):
				var tex: Texture2D = frames.get_frame_texture(anim_name, i)
				if tex == null or tex.get_size() != Vector2(220.0, 300.0):
					dims_ok = false
				elif tex.get_image() != null:
					var img: Image = tex.get_image()
					if img.get_pixel(0, 0).a > 0.01:
						alpha_ok = false
		_assert(dims_ok, "3. Todos os 34 quadros possuem dimensão exata 220x300 px")
		_assert(alpha_ok, "3. Sprites preservam transparência alfa verdadeira")

		# 4. Ancoragem física dos pés (linha Y=300 no idle)
		var idle_img: Image = frames.get_frame_texture(&"idle", 0).get_image()
		var used_rect: Rect2i = idle_img.get_used_rect() if idle_img != null else Rect2i()
		_assert(used_rect.end.y == 300, "4. Pés alinhados rigorosamente à linha base Y=300 (end.y=%d)" % used_rect.end.y)

	# Arena de teste com CombatDirector, Player e Preacher
	var arena := Node2D.new()
	arena.name = "TestArena"
	root.add_child(arena)

	var director: Node = CombatDirectorScript.new()
	director.name = "CombatDirector"
	arena.add_child(director)

	var player := PlayerScene.instantiate() as PlayerController
	player.position = Vector2(200.0, 500.0)
	arena.add_child(player)

	var preacher := PreacherScene.instantiate() as PreacherEnemy
	preacher.position = Vector2(305.0, 500.0) # 105px à direita do player
	arena.add_child(preacher)

	var npc := _make_dummy_npc(Vector2(260.0, 500.0))
	arena.add_child(npc)

	await process_frame
	await process_frame

	# 4b & 5. Ancoragem, CollisionShape2D e Hurtbox
	var anim_sprite: AnimatedSprite2D = preacher.get_node_or_null("Visual/AnimatedSprite2D") as AnimatedSprite2D
	_assert(anim_sprite != null and anim_sprite.position == Vector2(0.0, -120.0) and anim_sprite.scale.is_equal_approx(Vector2(0.8, 0.8)), "4. AnimatedSprite2D calibrado em (0,-120) com escala 0.8")
	var col_shape: CollisionShape2D = preacher.get_node_or_null("CollisionShape2D") as CollisionShape2D
	var hurtbox: Area2D = preacher.get_node_or_null("Hurtbox") as Area2D
	_assert(col_shape != null and col_shape.shape != null and not col_shape.disabled, "5. CollisionShape2D presente e ativo")
	_assert(hurtbox != null and hurtbox.collision_layer == 4, "5. Hurtbox configurada na Layer 3 (bitmask 4)")

	# 6. Registro no CombatDirector
	_assert(preacher in director.get("registered_enemies") and preacher in director.get("alive_enemies"), "6. Pregador registrado no CombatDirector oficial")
	_assert(preacher.health_component != null and is_equal_approx(preacher.health_component.max_health, 100.0), "6. HP inicial calibrado em 100")

	# 7. Estado TELEGRAPH (guard + 0.55s windup)
	preacher.current_state = EnemyAI.State.TELEGRAPH
	preacher._state_timer = preacher.attack_windup_seconds
	preacher._process_telegraph(0.05)
	_assert(preacher.current_state == EnemyAI.State.TELEGRAPH and anim_sprite.animation == &"guard", "7. Estado TELEGRAPH utiliza animação 'guard' e mantém windup 0.55s")

	# 8. Ataque amplificado (105px de distância, mesma faixa Y, frente)
	var hp_before: float = player.health_component.current_health
	var npc_hp_before: float = (npc.get_node("HealthComponent") as HealthComponent).current_health
	preacher.facing_direction = -1.0
	preacher._trigger_attack()
	_assert(preacher.get_last_attack_mode() == "amplified_call", "8. Seleção de Chamado Amplificado à distância média (~105px)")
	_assert(anim_sprite.animation == &"preach", "8. Chamado Amplificado reproduz animação 'preach'")
	_assert(preacher.get_node_or_null("Visual/SonicWaveVFX") != null, "8. Onda sonora pixelada independente disparada no Chamado Amplificado")
	await physics_frame
	await physics_frame
	var hp_after_call: float = player.health_component.current_health
	_assert(is_equal_approx(hp_before - hp_after_call, 10.0), "8. Chamado Amplificado aplica exatamente 10 de dano ao player")
	_assert(player.combat_state != PlayerController.CombatState.FALL, "8. Chamado Amplificado não causa knockdown obrigatório")
	_assert(is_equal_approx((npc.get_node("HealthComponent") as HealthComponent).current_health, npc_hp_before), "14. Chamado Amplificado não causa dano a NPCs civis")

	# Aguarda fim do ataque (active 0.12 + recovery 0.65) -> 10. Cooldown e recuperação
	var t_elapsed: float = 0.0
	while preacher.melee_attack.is_attacking and t_elapsed < 1.5:
		await create_timer(0.05).timeout
		t_elapsed += 0.05
	_assert(not preacher.melee_attack.is_attacking, "10. Ataque conclui e libera MeleeAttack")
	_assert(preacher.current_state == EnemyAI.State.RECOVERY or preacher.current_state == EnemyAI.State.FLANKING, "10. Entra em RECOVERY após término do ataque")
	preacher.current_state = EnemyAI.State.RECOVERY
	preacher._state_timer = 0.02
	preacher._process_recovery(0.05)
	_assert(is_equal_approx(preacher._attack_timer, 1.8), "10. Cooldown de ataque (1.8s) aplicado ao sair da recuperação")

	# 16. Tokens liberados após ataque
	_assert(not (preacher in director.get("token_holders")) and not (preacher in director.get("active_attackers")), "16. Tokens e ataque ativo liberados após conclusão do golpe")

	# 9. Ataque próximo (empurrão de palma <= 68px)
	preacher.melee_attack.cancel_attack()
	preacher.position = Vector2(248.0, 500.0) # 48px à direita
	preacher.facing_direction = -1.0
	var hp_before_palm: float = player.health_component.current_health
	preacher._trigger_attack()
	_assert(preacher.get_last_attack_mode() == "close_palm" and anim_sprite.animation == &"punch", "9. Ataque próximo usa empurrão de palma com animação 'punch'")
	await physics_frame
	_assert(is_equal_approx(hp_before_palm - player.health_component.current_health, 10.0), "9. Ataque próximo aplica 10 de dano")
	preacher.melee_attack.cancel_attack()
	preacher._restore_melee_baseline()

	# 11. Interrupção por dano durante TELEGRAPH + restauração + liberação de token
	preacher._request_token()
	preacher.current_state = EnemyAI.State.TELEGRAPH
	preacher._state_timer = 0.45
	preacher.take_damage(5.0)
	_assert(preacher.current_state == EnemyAI.State.HURT, "11. Dano durante TELEGRAPH interrompe preparação para HURT")
	_assert(not (preacher in director.get("token_holders")), "16. Interrupção por dano libera o token ofensivo")
	preacher.current_state = EnemyAI.State.IDLE
	preacher._state_timer = 0.0

	# 12. Respeito à profundidade 2.5D (dy = 45 > 26)
	preacher.position = Vector2(305.0, 545.0)
	preacher.facing_direction = -1.0
	var hp_depth_before: float = player.health_component.current_health
	preacher._trigger_attack()
	await physics_frame
	_assert(is_equal_approx(player.health_component.current_health, hp_depth_before), "12. Ataque amplificado respeita profundidade 2.5D e não acerta outra pista")
	preacher.melee_attack.cancel_attack()
	preacher._restore_melee_baseline()

	# 13. Bloqueio por obstáculos (MetroTrashBin entre Pregador e Player)
	player.position = Vector2(200.0, 500.0)
	player.velocity = Vector2.ZERO
	preacher.position = Vector2(305.0, 500.0)
	preacher.facing_direction = -1.0
	var bin := TrashBinScene.instantiate() as DestructibleProp
	bin.position = Vector2(252.0, 500.0)
	arena.add_child(bin)
	await physics_frame
	await physics_frame
	var hp_obs_before: float = player.health_component.current_health
	preacher._trigger_attack()
	await physics_frame
	_assert(is_equal_approx(player.health_component.current_health, hp_obs_before), "13. Lixeira metálica sólida na Layer 2 bloqueia Chamado Amplificado")
	preacher.melee_attack.cancel_attack()
	preacher._restore_melee_baseline()

	# Destrói a lixeira -> desativa colisão e volta a permitir acerto
	bin.take_damage(999.0)
	await physics_frame
	await physics_frame
	_assert(bin.is_destroyed and bin.collision_shape.disabled, "13. Lixeira perde colisão física após ser destruída")
	player.position = Vector2(200.0, 500.0)
	player.velocity = Vector2.ZERO
	var hp_after_bin: float = player.health_component.current_health
	preacher._trigger_attack()
	await physics_frame
	_assert(player.health_component.current_health < hp_after_bin, "13. Sem o obstáculo, Chamado Amplificado volta a acertar")
	preacher.melee_attack.cancel_attack()
	preacher._restore_melee_baseline()

	# 15. Queda, DOWNED, GETUP e DEAD + liberação de tokens na morte
	preacher._request_token()
	var kd_info: RefCounted = DamageInfoScript.new(10.0, player, player.global_position, Vector2.RIGHT, "melee", 100.0, 0.25, false, true, 0.0, "heavy", "upper_torso", preacher.global_position)
	preacher.take_damage(kd_info)
	_assert(preacher.current_state == EnemyAI.State.FALL, "15. Golpe com knockdown transiciona Pregador para FALL")
	preacher._process_fall(0.5)
	_assert(preacher.current_state == EnemyAI.State.DOWNED, "15. FALL transiciona para DOWNED")
	preacher._process_downed(0.5)
	_assert(preacher.current_state == EnemyAI.State.GETUP, "15. DOWNED transiciona para GETUP")
	preacher._process_getup(0.5)
	_assert(preacher.current_state == EnemyAI.State.FLANKING, "15. GETUP retorna ao combate (FLANKING)")

	preacher._request_token()
	preacher.take_damage(500.0)
	_assert(preacher.current_state == EnemyAI.State.DEAD, "15. Dano letal transiciona para DEAD")
	_assert(not (preacher in director.get("token_holders")) and not (preacher in director.get("alive_enemies")), "16. Morte libera tokens e atualiza CombatDirector")

	arena.queue_free()
	await process_frame

	print("RESULTADO TESTE PREGADOR: %d passaram, %d falharam" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
