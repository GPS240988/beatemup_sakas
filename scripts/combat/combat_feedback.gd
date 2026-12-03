class_name CombatFeedback
extends RefCounted

## Sistema Centralizado e Reutilizável de Feedback Audiovisual de Impacto (FASE COMBATE ARCADE)
## Responsável por Hitstop controlado, Screen Shake, Partículas de Impacto (CPUParticles2D),
## Flashes de impacto e Afterimages procedurais. Não aloca infinitamente nem trava a interface.

const ObjectPoolClass = preload("res://scripts/core/object_pool.gd")

const SPARK_LIFETIME: float = 0.22
const SFX_GIRL_POWER_DANO: String = "res://assets/audio/sfx/girl_power_hurt_funny.wav"
const SFX_GIRL_POWER_SHARED_DANO: String = "res://assets/audio/sfx/ai_pai.mp3"


## Aplica Hitstop controlado no atacante e na vítima sem travar o SceneTree nem o HUD
static func apply_hitstop(attacker: Node, victim: Node, duration: float) -> void:
	if duration <= 0.0:
		return

	_apply_single_actor_hitstop(attacker, duration)
	_apply_single_actor_hitstop(victim, duration)


static func _apply_single_actor_hitstop(actor: Node, duration: float) -> void:
	if actor == null or not is_instance_valid(actor):
		return
	if actor.has_method("apply_hitstop"):
		actor.apply_hitstop(duration)
	elif actor.get_parent() != null and is_instance_valid(actor.get_parent()) and actor.get_parent().has_method("apply_hitstop"):
		actor.get_parent().apply_hitstop(duration)


## Dispara tremor de câmera (Screen Shake) baseado em trauma amortecido e seguro contra concorrência
static func trigger_screen_shake(context_node: Node, intensity: float = 8.0, duration: float = 0.25) -> void:
	if context_node == null or not context_node.is_inside_tree() or intensity <= 0.0 or duration <= 0.0:
		return

	var viewport := context_node.get_viewport()
	if viewport == null:
		return

	var camera := viewport.get_camera_2d()
	if camera == null or not is_instance_valid(camera):
		return

	# 1. Garante que o offset de repouso canônico da câmera é preservado mesmo sob múltiplos tremores
	if not camera.has_meta(&"_base_camera_offset"):
		camera.set_meta(&"_base_camera_offset", camera.offset)
	var base_offset: Vector2 = camera.get_meta(&"_base_camera_offset")

	# 2. Interrompe tween concorrente anterior para impedir disputa sobre a propriedade offset
	if camera.has_meta(&"_shake_tween"):
		var prev_tween = camera.get_meta(&"_shake_tween")
		if prev_tween is Tween and prev_tween.is_valid():
			prev_tween.kill()

	var tween: Tween = camera.create_tween()
	if tween == null:
		camera.offset = base_offset
		return
	camera.set_meta(&"_shake_tween", tween)

	# 3. Interpolação amortecida dos passos de tremor
	var steps: int = 4
	var step_time: float = duration / float(steps)
	for i in range(steps):
		var damp: float = 1.0 - (float(i) / float(steps))
		var shake_offset: Vector2 = Vector2(
			randf_range(-intensity, intensity) * damp,
			randf_range(-intensity * 0.5, intensity * 0.5) * damp
		)
		tween.tween_property(camera, "offset", base_offset + shake_offset, step_time * 0.5)

	# 4. Retorno estrito e garantido ao offset original de repouso
	tween.tween_property(camera, "offset", base_offset, step_time * 0.5)
	tween.tween_callback(func():
		if is_instance_valid(camera):
			camera.offset = base_offset
			if camera.has_meta(&"_shake_tween") and camera.get_meta(&"_shake_tween") == tween:
				camera.remove_meta(&"_shake_tween")
	)


# =========================================================================
# REPRODUÇÃO E SINCRONIZAÇÃO DE EFEITOS SONOROS DE COMBATE (SFX)
# =========================================================================

const SFX_SOCO_1: String = "res://assets/audio/sfx/soco_1_guilherme.mp3"
const SFX_SOCO_2: String = "res://assets/audio/sfx/soco_2_guilherme.mp3"
const SFX_FINALIZADOR: String = "res://assets/audio/sfx/finalizador_3_guilherme.mp3"
const SFX_JUMPKICK: String = "res://assets/audio/sfx/jumpkick_guilherme.mp3"
const SFX_ESPECIAL: String = "res://assets/audio/sfx/especial_1.1_guilherme.mp3"
const SFX_INIMIGO_DANO_1: String = "res://assets/audio/sfx/inimigo_apanhando_1.mp3"
const SFX_INIMIGO_DANO_2: String = "res://assets/audio/sfx/inimigo_apanhando_2.mp3"
const SFX_INIMIGO_QUEDA: String = "res://assets/audio/sfx/inimigo_queda_1.mp3"

const SFX_COCA_PICKUP: String = "res://assets/audio/sfx/Coca-Cola.mp3"
const SFX_ABRIR_LATINHA: String = "res://assets/audio/sfx/abrir latinha.mp3"
const SFX_GARRAFA_QUEBRANDO: String = "res://assets/audio/sfx/garrafa_quebrando.mp3"
const SFX_BEBADO_ARROTO: String = "res://assets/audio/sfx/arroto.mp3"
const SFX_UMBRELLA_HIT: String = "res://assets/audio/sfx/sfx_umbrella_hit.wav"
const SFX_EXTINGUISHER_HIT: String = "res://assets/audio/sfx/sfx_extinguisher_hit.wav"
const SFX_HAVAIANAS_DE_PAU: String = "res://assets/audio/sfx/sfx_havaianas_de_pau.wav"
const SFX_REVISTA_PICKUP: String = "res://assets/audio/sfx/Revista.mp3"
const SFX_EMMANUELLE_PICKUP: String = "res://assets/audio/sfx/emmanuelle.mp3"
const SFX_PROP_BOX_HIT: String = "res://assets/audio/sfx/Pancada na Caixa.mp3"
const SFX_PROP_BOX_BREAK: String = "res://assets/audio/sfx/Quebra da Caixa.mp3"
const SFX_PROP_TRASH_HIT: String = "res://assets/audio/sfx/Lata de Lixo  Metal.mp3"
const SFX_MENU_MOVE: String = "res://assets/audio/sfx/Mover Cursor_sfx_move.mp3"
const SFX_MENU_CONFIRM: String = "res://assets/audio/sfx/Confirmar Seleção_sfx_confirm.mp3"
const SFX_MENU_DENIED: String = "res://assets/audio/sfx/Opção Bloqueada_sfx_denied.mp3"
const SFX_NARRATIVE_HUM: String = "res://assets/audio/sfx/deep_intro_hum.mp3"
const SFX_NARRATIVE_GLITCH: String = "res://assets/audio/sfx/glitch_static.mp3"

const SFX_GABRIEL_TIRO_1: String = "res://assets/audio/sfx/tiro1.mp3"
const SFX_GABRIEL_TIRO_2: String = "res://assets/audio/sfx/tiro2.mp3"
const SFX_GABRIEL_CORONHADA: String = "res://assets/audio/sfx/coronhaada.mp3"
const SFX_GABRIEL_DASH: String = "res://assets/audio/sfx/dash_gabriel.mp3"

const SFX_TRUCK_MOTOR_CHEGANDO: String = "res://assets/audio/sfx/acelerando.mp3"
const SFX_TRUCK_FRENAGEM_DERRAPAGEM: String = "res://assets/audio/sfx/frenagem_derrapagem.mp3"
const SFX_TRUCK_SAINDO: String = "res://assets/audio/sfx/motorchegando.mp3"
const SFX_STONE_THROW: String = "res://assets/audio/sfx/pedrada.mp3"

static var _sound_cache: Dictionary = {}
static var _punch_toggle: bool = false
static var _hurt_toggle: bool = false
static var _exclusive_audio_players: Dictionary = {}


static func _get_cached_stream(path: String) -> AudioStream:
	if not _sound_cache.has(path):
		if ResourceLoader.exists(path):
			_sound_cache[path] = load(path) as AudioStream
		else:
			_sound_cache[path] = null
	return _sound_cache[path]


## Toca um efeito sonoro de combate com pitch levemente variado e reciclagem segura no pool.
static func play_sound(context_node: Node, path: String, volume_db: float = 0.0, pitch_var: float = 0.05) -> AudioStreamPlayer:
	if context_node == null or not context_node.is_inside_tree():
		return null
	var scene_root: Node = null
	if context_node.get_tree() != null and context_node.get_tree().current_scene != null:
		scene_root = context_node.get_tree().current_scene
	else:
		scene_root = context_node
	if scene_root == null:
		return null

	# ai_pai.mp3 é um efeito exclusivo: não pode ser sobreposto nem reiniciado
	# por impactos simultâneos em várias Girl Power. Depois de terminar, o próximo
	# impacto volta a tocá-lo desde o início.
	var file_lower: String = path.get_file().to_lower()
	if file_lower == SFX_GIRL_POWER_SHARED_DANO.get_file().to_lower() or file_lower == "aipai.mp3":
		return _play_exclusive_sound(scene_root, SFX_GIRL_POWER_SHARED_DANO, volume_db, pitch_var)

	var stream := _get_cached_stream(path)
	if stream == null:
		return null

	var audio_pool := ObjectPoolClass.get_or_create(
		scene_root,
		"_Pool_CombatSFX",
		null,
		func():
			var p := AudioStreamPlayer.new()
			p.name = "CombatAudioPlayer"
			p.bus = &"Master"
			p.process_mode = Node.PROCESS_MODE_ALWAYS
			return p,
		8
	)

	var player: AudioStreamPlayer = null
	if audio_pool != null and audio_pool.has_method("acquire"):
		player = audio_pool.call("acquire") as AudioStreamPlayer

	if player == null:
		player = AudioStreamPlayer.new()
		player.name = "CombatAudioPlayer"
		player.bus = &"Master"
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		scene_root.add_child(player)

	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = 1.0 if pitch_var <= 0.0 else randf_range(1.0 - pitch_var, 1.0 + pitch_var)
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.play()

	var stream_len: float = stream.get_length() if stream.has_method("get_length") else 0.5
	var player_id: int = player.get_instance_id()
	var pool_id: int = audio_pool.get_instance_id() if audio_pool != null else 0
	var timer := context_node.get_tree().create_timer(maxf(0.1, stream_len + 0.05), false, false, true)
	timer.timeout.connect(func():
		var p_inst := instance_from_id(player_id) as AudioStreamPlayer
		var pool_inst := instance_from_id(pool_id)
		if is_instance_valid(p_inst) and is_instance_valid(pool_inst):
			if pool_inst.has_method("release"):
				pool_inst.call("release", p_inst)
	)
	return player


## Canal de instância única para efeitos que precisam tocar até o fim sem reinício.
static func _play_exclusive_sound(scene_root: Node, path: String, volume_db: float, pitch_var: float) -> AudioStreamPlayer:
	var stream: AudioStream = _get_cached_stream(path)
	if stream == null:
		return null

	var cache_key: String = path.to_lower()
	var player_ref: WeakRef = _exclusive_audio_players.get(cache_key) as WeakRef
	if player_ref != null:
		var existing_player: AudioStreamPlayer = player_ref.get_ref() as AudioStreamPlayer
		if existing_player != null and is_instance_valid(existing_player) and existing_player.is_inside_tree():
			if existing_player.playing:
				return existing_player
			existing_player.stream = stream
			existing_player.volume_db = volume_db
			existing_player.pitch_scale = 1.0 if pitch_var <= 0.0 else randf_range(1.0 - pitch_var, 1.0 + pitch_var)
			existing_player.play(0.0)
			return existing_player

	var player := AudioStreamPlayer.new()
	player.name = "ExclusiveCombatSFX_aipai"
	player.bus = &"Master"
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = 1.0 if pitch_var <= 0.0 else randf_range(1.0 - pitch_var, 1.0 + pitch_var)
	scene_root.add_child(player)
	_exclusive_audio_players[cache_key] = weakref(player)
	player.play(0.0)
	return player


## Reproduz o efeito de impacto com base no perfil do ataque (punch, kick, finisher, special)
static func play_impact_sound(context_node: Node, profile: String = "punch") -> void:
	match profile:
		"punch", "light":
			var path := SFX_SOCO_1 if _punch_toggle else SFX_SOCO_2
			_punch_toggle = not _punch_toggle
			play_sound(context_node, path, -0.5, 0.05)
		"kick", "medium":
			play_sound(context_node, SFX_JUMPKICK, 0.0, 0.04)
		"heavy", "finisher":
			play_sound(context_node, SFX_FINALIZADOR, 1.5, 0.03)
		"special":
			play_sound(context_node, SFX_ESPECIAL, 2.5, 0.02)
		"coronhada":
			play_sound(context_node, SFX_GABRIEL_CORONHADA, 0.5, 0.04)
		"glass_shatter", "garrafa_quebrando", "bottle":
			play_sound(context_node, SFX_GARRAFA_QUEBRANDO, 1.0, 0.03)
		"arroto", "bebado_arroto":
			play_sound(context_node, SFX_BEBADO_ARROTO, 1.0, 0.04)
		"umbrella":
			play_sound(context_node, SFX_UMBRELLA_HIT, 0.5, 0.05)
		"extinguisher":
			play_sound(context_node, SFX_EXTINGUISHER_HIT, 1.5, 0.04)
		"havaianas_de_pau":
			play_sound(context_node, SFX_HAVAIANAS_DE_PAU, 2.5, 0.04)
		_:
			play_sound(context_node, SFX_SOCO_2, -0.5, 0.05)


## Reproduz som de disparo de arma de fogo do Gabriel sincronizado por projétil
static func play_gabriel_gunshot(context_node: Node, shot_index: int = 0) -> AudioStreamPlayer:
	var path := SFX_GABRIEL_TIRO_1 if shot_index == 0 else SFX_GABRIEL_TIRO_2
	return play_sound(context_node, path, 0.5, 0.03)


## Reproduz som do Dash Evasivo do Gabriel
static func play_gabriel_dash(context_node: Node) -> AudioStreamPlayer:
	return play_sound(context_node, SFX_GABRIEL_DASH, 0.0, 0.04)


## Reproduz som de empunhadura / preparação / saque de arma do Gabriel
static func play_gabriel_handling(context_node: Node) -> AudioStreamPlayer:
	return play_sound(context_node, SFX_GABRIEL_CORONHADA, -1.0, 0.05)


## Reproduz o som de dor / reação a golpe dos inimigos de rua
static func play_enemy_hurt_sound(context_node: Node) -> void:
	if context_node != null:
		var enemy_script: Script = context_node.get_script() as Script
		if enemy_script != null and (
			enemy_script.resource_path.ends_with("/girl_power_enemy.gd")
			or enemy_script.resource_path.ends_with("/girl_power2_enemy.gd")
			or enemy_script.resource_path.ends_with("/boss_feminista.gd")
		):
			var active_scene: Node = context_node.get_tree().current_scene if context_node.get_tree() != null else null
			var scene_script: Script = active_scene.get_script() as Script if active_scene != null else null
			var is_stage3_metro: bool = scene_script != null and (
				scene_script.resource_path.ends_with("/map_10.gd")
				or scene_script.resource_path.ends_with("/map_10_train_depth.gd")
				or scene_script.resource_path.ends_with("/map_11.gd")
			)
			# A condição depende do mapa e do script da inimiga, não do nome/nó
			# original: Girl Power criadas pela onda de reforço usam esta mesma rota.
			var girl_power_sfx: String = SFX_GIRL_POWER_SHARED_DANO if is_stage3_metro else SFX_GIRL_POWER_DANO
			play_sound(context_node, girl_power_sfx, -0.5, 0.04)
			return
	var path := SFX_INIMIGO_DANO_1 if _hurt_toggle else SFX_INIMIGO_DANO_2
	_hurt_toggle = not _hurt_toggle
	play_sound(context_node, path, -1.5, 0.06)


## Reproduz o som de impacto no solo quando um inimigo sofre queda (Knockdown)
static func play_enemy_fall_sound(context_node: Node) -> void:
	play_sound(context_node, SFX_INIMIGO_QUEDA, 1.0, 0.04)


## Reproduz som de impacto em objeto destrutível (madeira ou metal)
static func play_prop_hit_sound(context_node: Node, is_metal: bool = false) -> void:
	var path := SFX_PROP_TRASH_HIT if is_metal else SFX_PROP_BOX_HIT
	play_sound(context_node, path, -0.5, 0.05)


## Reproduz som de quebra/destruição de objeto destrutível
static func play_prop_break_sound(context_node: Node, is_metal: bool = false) -> void:
	var path := SFX_PROP_TRASH_HIT if is_metal else SFX_PROP_BOX_BREAK
	play_sound(context_node, path, 1.0, 0.04)


## Reproduz som de coleta de item (Coca / Latinha, Revista de História ou Emmanuelle)
static func play_pickup_sound(context_node: Node, item_type: String = "coca") -> AudioStreamPlayer:
	match item_type:
		"coca", "health", "latinha", "guarana", "can":
			var sfx_path := SFX_ABRIR_LATINHA if ResourceLoader.exists(SFX_ABRIR_LATINHA) else SFX_COCA_PICKUP
			return play_sound(context_node, sfx_path, 0.5, 0.03)
		"magazine", "story", "revista":
			return play_sound(context_node, SFX_REVISTA_PICKUP, 0.5, 0.02)
		"emmanuelle", "emmanuele":
			return play_sound(context_node, SFX_EMMANUELLE_PICKUP, 1.0, 0.0)
		_:
			var fallback_path := SFX_ABRIR_LATINHA if ResourceLoader.exists(SFX_ABRIR_LATINHA) else SFX_COCA_PICKUP
			return play_sound(context_node, fallback_path, 0.5, 0.03)


## Reproduz som de quebra de garrafa no mapa ou em alvos
static func play_bottle_break(context_node: Node) -> AudioStreamPlayer:
	return play_sound(context_node, SFX_GARRAFA_QUEBRANDO, 1.0, 0.03)


## Reproduz som de abrir latinha ao consumir item de cura (map_2 e map_3)
static func play_can_open(context_node: Node) -> AudioStreamPlayer:
	var sfx_path := SFX_ABRIR_LATINHA if ResourceLoader.exists(SFX_ABRIR_LATINHA) else SFX_COCA_PICKUP
	return play_sound(context_node, sfx_path, 0.5, 0.03)


## Reproduz som de arroto do Bêbado ao receber garrafada
static func play_bebado_burp(context_node: Node) -> AudioStreamPlayer:
	return play_sound(context_node, SFX_BEBADO_ARROTO, 1.0, 0.04)


## Reproduz som de motor da caminhonete chegando na Fase 2-1 (acelerando.mp3)
static func play_truck_motor_chegando(context_node: Node) -> AudioStreamPlayer:
	return play_sound(context_node, SFX_TRUCK_MOTOR_CHEGANDO, 1.5, 0.02)


## Reproduz som de frenagem e derrapagem da caminhonete na Fase 2-1 (frenagem_derrapagem.mp3)
static func play_truck_frenagem_derrapagem(context_node: Node) -> AudioStreamPlayer:
	return play_sound(context_node, SFX_TRUCK_FRENAGEM_DERRAPAGEM, 1.5, 0.02)


## Reproduz som da caminhonete saindo acelerando na Fase 2-1 (motorchegando.mp3)
static func play_truck_saindo(context_node: Node) -> AudioStreamPlayer:
	return play_sound(context_node, SFX_TRUCK_SAINDO, 1.5, 0.02)


## Reproduz som de pedra arremessada pelos punks da caçamba (pedrada.mp3)
static func play_stone_throw(context_node: Node) -> AudioStreamPlayer:
	return play_sound(context_node, SFX_STONE_THROW, 1.0, 0.04)


## Cria texto flutuante animado estilo arcade (ex: "MISS", números, etc.) com fade e subida
static func spawn_floating_text(context_node: Node, pos: Vector2, text: String, color: Color = Color(1.0, 0.85, 0.2, 1.0), font_size: int = 20) -> Label:
	if context_node == null or not context_node.is_inside_tree():
		return null

	var scene_root: Node = context_node.get_tree().current_scene if context_node.get_tree() != null else context_node
	if scene_root == null:
		scene_root = context_node

	var label := Label.new()
	label.name = "FloatingText_" + text
	label.text = text
	label.top_level = true
	label.z_index = 100

	var settings := LabelSettings.new()
	var font_res := load("res://assets/fonts/arcade_bold.ttf") as Font
	if font_res != null:
		settings.font = font_res
	settings.font_size = font_size
	settings.font_color = color
	settings.outline_size = 4
	settings.outline_color = Color(0.05, 0.05, 0.08, 1.0)
	settings.shadow_size = 2
	settings.shadow_color = Color(0.0, 0.0, 0.0, 0.8)
	settings.shadow_offset = Vector2(1.0, 1.0)
	label.label_settings = settings

	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	var estimated_width: float = maxf(60.0, float(text.length() * font_size))
	label.custom_minimum_size = Vector2(estimated_width, float(font_size + 10))
	label.pivot_offset = Vector2(estimated_width * 0.5, float(font_size + 10) * 0.5)
	label.global_position = pos - label.pivot_offset

	scene_root.add_child(label)

	label.scale = Vector2(0.5, 0.5)
	var tween := label.create_tween()
	if tween != null:
		tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property(label, "scale", Vector2(1.25, 1.25), 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(label, "scale", Vector2(1.0, 1.0), 0.06)
		tween.parallel().tween_property(label, "position:y", label.position.y - 36.0, 0.55).set_ease(Tween.EASE_OUT)
		tween.tween_interval(0.20)
		tween.tween_property(label, "modulate:a", 0.0, 0.25)
		tween.tween_callback(label.queue_free)
	else:
		label.queue_free()

	return label


## Reproduz som de interface / navegação de menus
static func play_menu_sound(context_node: Node, action: String = "move") -> void:
	match action:
		"move":
			play_sound(context_node, SFX_MENU_MOVE, -1.0, 0.04)
		"confirm":
			play_sound(context_node, SFX_MENU_CONFIRM, 0.5, 0.02)
		"denied":
			play_sound(context_node, SFX_MENU_DENIED, 0.5, 0.02)
		_:
			play_sound(context_node, SFX_MENU_MOVE, -1.0, 0.04)


## Gera partículas de impacto direcionais (CPUParticles2D) e efeitos visuais animados (Pixel Art HD)
## Utiliza ObjectPool leve para eliminar picos de alocação/destruição durante combos intensos no mobile.
static func spawn_hit_spark(parent: Node, pos: Vector2, direction: Vector2, profile: String = "punch", region: String = "") -> AnimatedSprite2D:
	if parent == null or not parent.is_inside_tree():
		return null

	var scene_root: Node = parent.get_tree().current_scene if parent.get_tree() != null else parent
	if scene_root == null:
		scene_root = parent

	# 1. Faíscas animadas em Pixel Art HD dos Beat 'em Ups clássicos via ObjectPool
	var effect_sprite: AnimatedSprite2D = null
	var vfx_frames: SpriteFrames = load("res://scenes/vfx/hit_effects_frames.tres") as SpriteFrames
	if vfx_frames != null:
		var spark_pool := ObjectPoolClass.get_or_create(
			scene_root,
			"_Pool_HitSparks",
			null,
			func():
				var spr := AnimatedSprite2D.new()
				spr.name = "AnimatedHitSpark"
				spr.top_level = true
				spr.sprite_frames = vfx_frames
				spr.z_index = 50
				return spr,
			8
		)

		if spark_pool != null and spark_pool.has_method("acquire"):
			effect_sprite = spark_pool.call("acquire") as AnimatedSprite2D

		if effect_sprite == null:
			effect_sprite = AnimatedSprite2D.new()
			effect_sprite.name = "AnimatedHitSpark"
			effect_sprite.top_level = true
			effect_sprite.sprite_frames = vfx_frames
			effect_sprite.z_index = 50
			parent.add_child(effect_sprite)

		effect_sprite.global_position = pos
		effect_sprite.set_meta("impact_region", region)
		effect_sprite.set_meta("impact_position", pos)
		effect_sprite.set_meta("impact_profile", profile)

		var anim_name: StringName = &"impacto"
		var sprite_scale: float = 0.65
		# Calibração do centro visual: as texturas originais (195x196) possuem o miolo da explosão
		# no quadrante superior esquerdo (x ~ 50-75, y ~ 60-72) em vez do centro geométrico (97.5, 98.0).
		# O offset local compensa o pivô para que o centro visual da faísca fique exatamente no ponto de impacto 'pos'.
		var visual_offset := Vector2(43.0, 35.0)
		match profile:
			"punch":
				if vfx_frames.has_animation(&"blunt_hit"):
					anim_name = &"blunt_hit"
					sprite_scale = 1.05
					visual_offset = Vector2(0.0, -6.0)
				else:
					anim_name = &"impacto"
					sprite_scale = 0.65
					visual_offset = Vector2(43.0, 35.0)
			"light":
				anim_name = &"impacto"
				sprite_scale = 0.65
				visual_offset = Vector2(43.0, 35.0)
			"medium", "kick":
				if vfx_frames.has_animation(&"hit_spark"):
					anim_name = &"hit_spark"
					sprite_scale = 1.05
					visual_offset = Vector2.ZERO
				else:
					anim_name = &"impacto"
					sprite_scale = 0.80
					visual_offset = Vector2(43.0, 35.0)
			"heavy", "finisher":
				if vfx_frames.has_animation(&"crit_hit"):
					anim_name = &"crit_hit"
					sprite_scale = 0.95
					visual_offset = Vector2.ZERO
				else:
					anim_name = &"combinado"
					sprite_scale = 0.85
					visual_offset = Vector2(21.0, 26.0)
			"special":
				anim_name = &"impactoazul"
				sprite_scale = 0.95
				visual_offset = Vector2(46.0, 27.0)
			"projectile", "bullet", "bullet_impact":
				if vfx_frames.has_animation(&"bullet_impact"):
					anim_name = &"bullet_impact"
					sprite_scale = 0.85
					visual_offset = Vector2.ZERO
				else:
					anim_name = &"impacto"
					sprite_scale = 0.70
					visual_offset = Vector2(43.0, 35.0)
			"umbrella":
				if vfx_frames.has_animation(&"umbrella_slash"):
					anim_name = &"umbrella_slash"
					sprite_scale = 1.05
					visual_offset = Vector2(-24.0, -34.0)
				else:
					anim_name = &"blunt_hit"
					sprite_scale = 1.05
					visual_offset = Vector2(0.0, -6.0)
			"extinguisher":
				if vfx_frames.has_animation(&"extinguisher_smash"):
					anim_name = &"extinguisher_smash"
					sprite_scale = 1.15
					visual_offset = Vector2(0.0, -18.0)
				else:
					anim_name = &"crit_hit"
					sprite_scale = 1.0
					visual_offset = Vector2.ZERO
			"havaianas_de_pau":
				_spawn_comic_callout(scene_root, pos, "HAVAIANAS DE PAU!")
				if vfx_frames.has_animation(&"crit_hit"):
					anim_name = &"crit_hit"
					sprite_scale = 1.1
					visual_offset = Vector2.ZERO
				else:
					anim_name = &"combinado"
					sprite_scale = 0.95
					visual_offset = Vector2(21.0, 26.0)
			_:
				anim_name = &"impacto"
				sprite_scale = 0.70
				visual_offset = Vector2(43.0, 35.0)

		var facing_sign: float = -1.0 if direction.x < 0.0 else 1.0
		effect_sprite.offset = Vector2(visual_offset.x * facing_sign, visual_offset.y)
		effect_sprite.scale = Vector2(sprite_scale * facing_sign, sprite_scale)
		effect_sprite.rotation = 0.0 if anim_name in [&"blunt_hit", &"hit_spark", &"crit_hit", &"bullet_impact", &"muzzle_pistol", &"umbrella_slash", &"extinguisher_smash"] else randf_range(-0.25, 0.25)
		if not effect_sprite.is_inside_tree():
			parent.add_child(effect_sprite)

		effect_sprite.play(anim_name)

		var spr_ref: WeakRef = weakref(effect_sprite)
		var pool_ref: WeakRef = weakref(spark_pool)

		var on_spark_finished: Callable = func():
			var spr: AnimatedSprite2D = spr_ref.get_ref() as AnimatedSprite2D
			var pool: Node = pool_ref.get_ref() as Node
			if spr != null and is_instance_valid(spr):
				if pool != null and is_instance_valid(pool) and pool.has_method("release"):
					pool.call("release", spr)
				else:
					spr.queue_free()

		effect_sprite.animation_finished.connect(on_spark_finished, Object.CONNECT_ONE_SHOT)

		# Timer de segurança dinâmico calculado a partir da velocidade e duração real da animação
		var frame_count: int = vfx_frames.get_frame_count(anim_name)
		var anim_speed: float = vfx_frames.get_animation_speed(anim_name)
		var anim_duration: float = float(frame_count) / maxf(anim_speed, 1.0)
		var safety_duration: float = maxf(anim_duration + 0.15, 0.4)

		var tree: SceneTree = parent.get_tree() if parent.is_inside_tree() else Engine.get_main_loop() as SceneTree
		if tree != null:
			var safety_timer: SceneTreeTimer = tree.create_timer(safety_duration)
			safety_timer.timeout.connect(func():
				if spr_ref == null:
					return
				var spr: AnimatedSprite2D = spr_ref.get_ref() as AnimatedSprite2D
				var pool: Node = pool_ref.get_ref() as Node if pool_ref != null else null
				if spr != null and is_instance_valid(spr) and spr.is_playing():
					if pool != null and is_instance_valid(pool) and pool.has_method("release"):
						pool.call("release", spr)
					else:
						spr.queue_free()
			)

	# 2. Partículas direcionais de alta velocidade via ObjectPool
	var part_pool := ObjectPoolClass.get_or_create(
		scene_root,
		"_Pool_HitParticles",
		null,
		func():
			var p := CPUParticles2D.new()
			p.name = "ImpactSpark"
			p.top_level = true
			p.emitting = false
			p.one_shot = true
			p.lifetime = SPARK_LIFETIME
			p.explosiveness = 0.95
			return p,
		6
	)

	var particles: CPUParticles2D = null
	if part_pool != null and part_pool.has_method("acquire"):
		particles = part_pool.call("acquire") as CPUParticles2D

	if particles == null:
		particles = CPUParticles2D.new()
		particles.name = "ImpactSpark"
		particles.top_level = true
		particles.emitting = false
		particles.one_shot = true
		particles.lifetime = SPARK_LIFETIME
		particles.explosiveness = 0.95
		parent.add_child(particles)

	particles.global_position = pos
	particles.set_meta("impact_region", region)
	particles.set_meta("impact_position", pos)

	# Configurações de física e dispersão das partículas
	var dir_norm := direction.normalized()
	if dir_norm == Vector2.ZERO:
		dir_norm = Vector2.RIGHT
	particles.direction = dir_norm
	particles.spread = 45.0
	particles.gravity = Vector2(0, 180)

	match profile:
		"light", "punch":
			particles.amount = 8
			particles.initial_velocity_min = 120.0
			particles.initial_velocity_max = 220.0
			particles.color = Color(1.0, 0.92, 0.35, 1.0) # Faísca amarela dourada
			particles.scale_amount_min = 2.0
			particles.scale_amount_max = 3.5
		"medium", "kick":
			particles.amount = 12
			particles.initial_velocity_min = 160.0
			particles.initial_velocity_max = 280.0
			particles.color = Color(1.0, 0.55, 0.2, 1.0) # Laranja vibrante
			particles.scale_amount_min = 2.5
			particles.scale_amount_max = 4.5
		"heavy", "finisher":
			particles.amount = 18
			particles.initial_velocity_min = 200.0
			particles.initial_velocity_max = 360.0
			particles.color = Color(1.0, 0.25, 0.25, 1.0) # Vermelho rubi de alto impacto
			particles.scale_amount_min = 3.0
			particles.scale_amount_max = 5.5
		"special":
			particles.amount = 26
			particles.initial_velocity_min = 250.0
			particles.initial_velocity_max = 480.0
			particles.color = Color(0.3, 0.85, 1.0, 1.0) # Azul elétrico sobrenatural
			particles.scale_amount_min = 3.5
			particles.scale_amount_max = 6.5
		"umbrella":
			particles.amount = 10
			particles.initial_velocity_min = 140.0
			particles.initial_velocity_max = 260.0
			particles.color = Color(0.55, 0.88, 1.0, 1.0) # Brilho azul-claro do corte do guarda-chuva
			particles.scale_amount_min = 2.0
			particles.scale_amount_max = 3.8
		"extinguisher":
			particles.amount = 22
			particles.initial_velocity_min = 210.0
			particles.initial_velocity_max = 390.0
			particles.color = Color(0.94, 0.96, 1.0, 0.95) # Nuvem branca/prata pressurizada do extintor
			particles.scale_amount_min = 3.2
			particles.scale_amount_max = 6.0
		"havaianas_de_pau":
			particles.amount = 20
			particles.initial_velocity_min = 190.0
			particles.initial_velocity_max = 360.0
			particles.color = Color(1.0, 0.85, 0.25, 1.0) # Estalo dourado das Havaianas de Pau
			particles.scale_amount_min = 3.0
			particles.scale_amount_max = 5.5
		_:
			particles.amount = 10
			particles.initial_velocity_min = 140.0
			particles.initial_velocity_max = 240.0
			particles.color = Color(1.0, 0.8, 0.4, 1.0)
			particles.scale_amount_min = 2.0
			particles.scale_amount_max = 3.5

	if not particles.is_inside_tree():
		parent.add_child(particles)

	particles.restart()
	particles.emitting = true

	# Reciclagem limpa no pool após emissão
	var part_ref: WeakRef = weakref(particles)
	var part_pool_ref: WeakRef = weakref(part_pool)
	var part_tree: SceneTree = parent.get_tree() if parent.is_inside_tree() else Engine.get_main_loop() as SceneTree
	if part_tree != null:
		var cleanup_timer: SceneTreeTimer = part_tree.create_timer(SPARK_LIFETIME + 0.1)
		cleanup_timer.timeout.connect(func():
			if part_ref == null:
				return
			var p: CPUParticles2D = part_ref.get_ref() as CPUParticles2D
			var pp: Node = part_pool_ref.get_ref() as Node if part_pool_ref != null else null
			if p != null and is_instance_valid(p):
				p.emitting = false
				if pp != null and is_instance_valid(pp) and pp.has_method("release"):
					pp.call("release", p)
				else:
					p.queue_free()
			)

	return effect_sprite


## Gera nuvem de poeira de impacto no solo (Knockdown / Aterrissagem)
static func spawn_dust(parent: Node, pos: Vector2, scale_factor: float = 0.65) -> void:
	if parent == null or not parent.is_inside_tree():
		return

	var vfx_frames: SpriteFrames = load("res://scenes/vfx/hit_effects_frames.tres") as SpriteFrames
	if vfx_frames != null and vfx_frames.has_animation(&"poeira"):
		var dust := AnimatedSprite2D.new()
		dust.name = "LandingDust"
		dust.top_level = true
		dust.sprite_frames = vfx_frames
		dust.global_position = pos
		dust.scale = Vector2(scale_factor, scale_factor)
		dust.z_index = 10
		parent.add_child(dust)
		dust.play(&"poeira")
		dust.animation_finished.connect(dust.queue_free)

		var dust_id: int = dust.get_instance_id()
		var safety_timer: SceneTreeTimer = parent.get_tree().create_timer(0.4)
		safety_timer.timeout.connect(func():
			if not is_instance_id_valid(dust_id):
				return
			var dust_inst := instance_from_id(dust_id) as Node
			if dust_inst != null and is_instance_valid(dust_inst):
				dust_inst.queue_free()
		)


## Gera o efeito de muzzle flash (clarão/fumaça de disparo da pistola) em Pixel Art HD
static func spawn_muzzle_flash(parent: Node, pos: Vector2, direction: Vector2) -> AnimatedSprite2D:
	if parent == null or not parent.is_inside_tree():
		return null

	var scene_root: Node = parent.get_tree().current_scene if parent.get_tree() != null else parent
	if scene_root == null:
		scene_root = parent

	var vfx_frames: SpriteFrames = load("res://scenes/vfx/hit_effects_frames.tres") as SpriteFrames
	if vfx_frames == null or not vfx_frames.has_animation(&"muzzle_pistol"):
		return

	var muzzle_pool := ObjectPoolClass.get_or_create(
		scene_root,
		"_Pool_MuzzleFlashes",
		null,
		func():
			var spr := AnimatedSprite2D.new()
			spr.name = "AnimatedMuzzleFlash"
			spr.top_level = true
			spr.sprite_frames = vfx_frames
			spr.z_index = 55
			return spr,
		6
	)

	var effect_sprite: AnimatedSprite2D = null
	if muzzle_pool != null and muzzle_pool.has_method("acquire"):
		effect_sprite = muzzle_pool.call("acquire") as AnimatedSprite2D

	if effect_sprite == null:
		effect_sprite = AnimatedSprite2D.new()
		effect_sprite.name = "AnimatedMuzzleFlash"
		effect_sprite.top_level = true
		effect_sprite.sprite_frames = vfx_frames
		effect_sprite.z_index = 55
		parent.add_child(effect_sprite)

	var facing_sign: float = -1.0 if direction.x < 0.0 else 1.0
	effect_sprite.global_position = pos
	effect_sprite.scale = Vector2(0.85 * facing_sign, 0.85)
	effect_sprite.offset = Vector2(15.0 * facing_sign, 0.0)

	if not effect_sprite.is_inside_tree():
		parent.add_child(effect_sprite)

	effect_sprite.play(&"muzzle_pistol")

	var spr_ref: WeakRef = weakref(effect_sprite)
	var pool_ref: WeakRef = weakref(muzzle_pool)

	var on_muzzle_finished: Callable = func():
		var spr: AnimatedSprite2D = spr_ref.get_ref() as AnimatedSprite2D
		var pool: Node = pool_ref.get_ref() as Node
		if spr != null and is_instance_valid(spr):
			if pool != null and is_instance_valid(pool) and pool.has_method("release"):
				pool.call("release", spr)
			else:
				spr.queue_free()

	effect_sprite.animation_finished.connect(on_muzzle_finished, Object.CONNECT_ONE_SHOT)

	var frame_count: int = vfx_frames.get_frame_count(&"muzzle_pistol")
	var anim_speed: float = vfx_frames.get_animation_speed(&"muzzle_pistol")
	var anim_duration: float = float(frame_count) / maxf(anim_speed, 1.0)
	var safety_duration: float = maxf(anim_duration + 0.15, 0.4)

	var tree: SceneTree = parent.get_tree() if parent.is_inside_tree() else Engine.get_main_loop() as SceneTree
	if tree != null:
		var safety_timer: SceneTreeTimer = tree.create_timer(safety_duration)
		safety_timer.timeout.connect(func():
			if spr_ref == null:
				return
			var spr: AnimatedSprite2D = spr_ref.get_ref() as AnimatedSprite2D
			var pool: Node = pool_ref.get_ref() as Node if pool_ref != null else null
			if spr != null and is_instance_valid(spr) and spr.is_playing():
				if pool != null and is_instance_valid(pool) and pool.has_method("release"):
					pool.call("release", spr)
				else:
					spr.queue_free()
		)

	return effect_sprite


## Produz flash visual rápido na entidade (modulação clara momentânea)
static func flash_node(node: CanvasItem, flash_color: Color = Color(2.5, 2.5, 2.5, 1.0), duration: float = 0.08) -> void:
	if node == null or not is_instance_valid(node) or not node.is_inside_tree():
		return

	var orig_color: Color = node.modulate
	node.modulate = flash_color

	var node_id: int = node.get_instance_id()
	var timer: SceneTreeTimer = node.get_tree().create_timer(duration)
	timer.timeout.connect(func():
		if not is_instance_id_valid(node_id):
			return
		var node_inst := instance_from_id(node_id) as CanvasItem
		if node_inst != null and is_instance_valid(node_inst):
			node_inst.modulate = orig_color
	)


## Cria uma silhueta / afterimage procedural sem novos sprites
static func spawn_afterimage(actor: CharacterBody2D, tint: Color = Color(0.3, 0.8, 1.0, 0.6), fade_time: float = 0.25) -> void:
	if actor == null or not is_instance_valid(actor) or not actor.is_inside_tree():
		return

	var visual: Node2D = actor.get_node_or_null("Visual") as Node2D
	if visual == null:
		return

	var anim_sprite: AnimatedSprite2D = visual.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if anim_sprite == null or anim_sprite.sprite_frames == null:
		return

	var curr_anim: StringName = anim_sprite.animation
	var curr_frame: int = anim_sprite.frame
	var texture: Texture2D = anim_sprite.sprite_frames.get_frame_texture(curr_anim, curr_frame)
	if texture == null:
		return

	var ghost := Sprite2D.new()
	ghost.top_level = true
	ghost.texture = texture
	ghost.global_position = anim_sprite.global_position
	ghost.scale = anim_sprite.global_scale
	ghost.flip_h = anim_sprite.flip_h
	ghost.modulate = tint
	ghost.z_index = visual.z_index - 1

	actor.get_parent().add_child(ghost)

	var tween: Tween = ghost.create_tween()
	if tween != null:
		tween.tween_property(ghost, "modulate:a", 0.0, fade_time)
		tween.tween_callback(ghost.queue_free)
	else:
		ghost.queue_free()


## Exibe letreiro arcade cômico flutuante sobre o ponto de impacto (ex: "HAVAIANAS DE PAU!")
static func _spawn_comic_callout(scene_root: Node, world_pos: Vector2, text_msg: String) -> void:
	if scene_root == null or not is_instance_valid(scene_root) or not scene_root.is_inside_tree():
		return
	var lbl := Label.new()
	lbl.name = "ComicCalloutLabel"
	lbl.text = text_msg
	lbl.top_level = true
	lbl.global_position = world_pos + Vector2(-130.0, -76.0)
	lbl.custom_minimum_size = Vector2(260.0, 36.0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.z_index = 220
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var font_path: String = "res://assets/fonts/arcade_bold.ttf"
	if ResourceLoader.exists(font_path):
		var fnt: FontFile = load(font_path) as FontFile
		if fnt != null:
			lbl.add_theme_font_override("font", fnt)
	lbl.add_theme_font_size_override("font_size", 20)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.18, 1.0))
	lbl.add_theme_color_override("font_outline_color", Color(0.12, 0.05, 0.02, 1.0))
	lbl.add_theme_constant_override("outline_size", 6)
	scene_root.add_child(lbl)
	var tw: Tween = lbl.create_tween()
	if tw != null:
		tw.set_parallel(true)
		tw.tween_property(lbl, "global_position:y", lbl.global_position.y - 44.0, 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(lbl, "modulate:a", 0.0, 0.75).set_delay(0.25)
		tw.chain().tween_callback(lbl.queue_free)
