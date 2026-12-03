class_name Map11TrainAtmosphere
extends Node2D

## Ambientação dinâmica do vagão da Linha 2-Verde em movimento (Map 11).
## Responsável por:
## - Luzes externas do túnel correndo pelas janelas (clipped exatamente nos vidros de Fase3-3.webp).
## - Passagem por área escura do túnel + oscilação periódica das lâmpadas do vagão.
## - Aparição breve de reflexo nas janelas durante a oscilação e durante inspeção do painel.
## - Frenagem cinematográfica com desequilíbrio visual curto e interrupção de golpes.

const FERNANDO_ALIEN_TEXTURE_PATH: String = "res://assets/sprites/props/metro/fernando_alien.png"
const FLICKER_GLITCH_SFX: String = "res://assets/audio/sfx/sfx_narrative_glitch.mp3"
const BRAKE_SFX_PATH: String = "res://assets/audio/sfx/frenagem_derrapagem.mp3"
const GLASS_SHATTER_SFX_PATH: String = "res://assets/audio/sfx/garrafa_quebrando.mp3"
const ARCADE_FONT: FontFile = preload("res://assets/fonts/arcade_bold.ttf")

## Retângulos exatos das janelas de Fase3-3.webp (2048x704).
const WINDOW_RECTS: Array[Rect2] = [
	Rect2(0.0, 152.0, 126.0, 170.0),
	Rect2(255.0, 140.0, 96.0, 190.0),
	Rect2(408.0, 140.0, 97.0, 190.0),
	Rect2(671.0, 152.0, 132.0, 170.0),
	Rect2(861.0, 152.0, 334.0, 170.0),
	Rect2(1211.0, 152.0, 166.0, 170.0),
	Rect2(1542.0, 140.0, 97.0, 190.0),
	Rect2(1695.0, 140.0, 97.0, 190.0),
	Rect2(1922.0, 152.0, 126.0, 170.0),
]

const REFLECTION_WINDOW_INDEX: int = 3 # Janela central-esquerda (671..803, 152..322)

var _window_clip_nodes: Array[Control] = []
var _light_streaks: Array[Dictionary] = []
var _fernando_window_reflection: TextureRect = null
var _reencontro_window_label: Label = null
var _ambient_overlay: CanvasLayer = null
var _ambient_dim_rect: ColorRect = null

var _train_speed_mult: float = 1.0
var _train_stopped: bool = false
var _slowing_to_stop: bool = false
var _dark_tunnel_timer: float = 4.0
var _in_dark_tunnel: bool = false
var _flicker_timer: float = 7.5
var _brake_timer: float = 13.0
var _brakes_performed: int = 0
var _is_braking: bool = false
var _events_enabled: bool = true
var _host_level: Node = null
var _camera_ref: Camera2D = null
var _metronotrilho_player: AudioStreamPlayer = null
var _active_speed_tween: Tween = null


func _kill_active_speed_tween() -> void:
	if _active_speed_tween != null and is_instance_valid(_active_speed_tween):
		_active_speed_tween.kill()
	_active_speed_tween = null


func setup(host_level: Node, camera_ref: Camera2D, metronotrilho_player: AudioStreamPlayer = null) -> void:
	_host_level = host_level
	_camera_ref = camera_ref
	_metronotrilho_player = metronotrilho_player


func set_metronotrilho_player(player_node: AudioStreamPlayer) -> void:
	_metronotrilho_player = player_node


func set_events_enabled(enabled: bool) -> void:
	_events_enabled = enabled


## Inicia a desaceleração gradual do trem quando resta apenas o último inimigo vivo da leva.
func begin_slowing_to_stop() -> void:
	if _slowing_to_stop or _train_stopped:
		return
	_slowing_to_stop = true
	_is_braking = false
	_kill_active_speed_tween()
	if ResourceLoader.exists(BRAKE_SFX_PATH):
		CombatFeedback.play_sound(self, BRAKE_SFX_PATH, -4.0, 0.03)
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_active_speed_tween = tw
	tw.set_parallel(true)
	tw.tween_property(self, "_train_speed_mult", 0.22, 1.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if _metronotrilho_player != null and is_instance_valid(_metronotrilho_player):
		tw.tween_property(_metronotrilho_player, "pitch_scale", 0.68, 1.3)
		tw.tween_property(_metronotrilho_player, "volume_db", -12.0, 1.3)


## Para o trem completamente após a morte do último inimigo da leva.
func complete_stop() -> void:
	_train_stopped = true
	_slowing_to_stop = false
	_is_braking = false
	_kill_active_speed_tween()
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_active_speed_tween = tw
	tw.set_parallel(true)
	tw.tween_property(self, "_train_speed_mult", 0.0, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _metronotrilho_player != null and is_instance_valid(_metronotrilho_player):
		tw.tween_property(_metronotrilho_player, "volume_db", -40.0, 0.50)
	await tw.finished
	if _metronotrilho_player != null and is_instance_valid(_metronotrilho_player):
		_metronotrilho_player.stop()


## Retoma o movimento do trem na partida para a próxima estação.
func resume_departure() -> void:
	_train_stopped = false
	_slowing_to_stop = false
	_is_braking = false
	_kill_active_speed_tween()
	if _metronotrilho_player != null and is_instance_valid(_metronotrilho_player):
		_metronotrilho_player.pitch_scale = 0.78
		_metronotrilho_player.volume_db = -14.0
		if not _metronotrilho_player.playing:
			_metronotrilho_player.play()
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_active_speed_tween = tw
	tw.set_parallel(true)
	tw.tween_property(self, "_train_speed_mult", 1.0, 1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if _metronotrilho_player != null and is_instance_valid(_metronotrilho_player):
		tw.tween_property(_metronotrilho_player, "pitch_scale", 1.0, 1.1)
		tw.tween_property(_metronotrilho_player, "volume_db", -3.0, 1.1)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = -5
	z_as_relative = false
	_build_window_overlays()
	_build_ambient_layer()


func _process(delta: float) -> void:
	_update_tunnel_streaks(delta)

	if not _events_enabled or get_tree().paused or _train_stopped or _slowing_to_stop:
		return

	# Ciclo periódico de área escura do túnel.
	_dark_tunnel_timer -= delta
	if _dark_tunnel_timer <= 0.0:
		_in_dark_tunnel = not _in_dark_tunnel
		_dark_tunnel_timer = 5.5 if _in_dark_tunnel else 6.5
		if _ambient_dim_rect != null and not _is_braking:
			var target_alpha: float = 0.28 if _in_dark_tunnel else 0.0
			var tw: Tween = create_tween()
			tw.tween_property(_ambient_dim_rect, "color:a", target_alpha, 0.9)

	# Oscilação de iluminação com reflexo breve na janela.
	_flicker_timer -= delta
	if _flicker_timer <= 0.0:
		_flicker_timer = 14.5
		_trigger_lighting_oscillation_with_reflection()

	# Frenagem cinematográfica durante o combate (até 2 vezes para manter ritmo).
	if _brakes_performed < 2 and not _is_braking:
		_brake_timer -= delta
		if _brake_timer <= 0.0:
			_brakes_performed += 1
			_brake_timer = 19.0
			_trigger_cinematic_braking()


func _build_window_overlays() -> void:
	var alien_tex: Texture2D = load(FERNANDO_ALIEN_TEXTURE_PATH) as Texture2D if ResourceLoader.exists(FERNANDO_ALIEN_TEXTURE_PATH) else null

	for idx: int in range(WINDOW_RECTS.size()):
		var rect: Rect2 = WINDOW_RECTS[idx]
		var clip := Control.new()
		clip.name = "WindowClip_%d" % idx
		clip.position = rect.position
		clip.size = rect.size
		clip.clip_contents = true
		clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(clip)
		_window_clip_nodes.append(clip)

		# Escurecimento interno do vidro durante o túnel escuro.
		var glass_bg := ColorRect.new()
		glass_bg.name = "TunnelDarkGlass"
		glass_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		glass_bg.color = Color(0.01, 0.02, 0.05, 0.35)
		glass_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip.add_child(glass_bg)

		# Faixas luminosas externas que correm da direita para a esquerda pelas janelas.
		for s_i: int in range(2):
			var streak := ColorRect.new()
			streak.color = Color(0.68, 0.86, 1.0, 0.42) if s_i == 0 else Color(1.0, 0.82, 0.48, 0.34)
			streak.size = Vector2(56.0 if s_i == 0 else 38.0, rect.size.y)
			streak.position = Vector2(rect.size.x + float(s_i) * (rect.size.x * 0.6), 0.0)
			streak.mouse_filter = Control.MOUSE_FILTER_IGNORE
			clip.add_child(streak)
			_light_streaks.append({
				"node": streak,
				"win_width": rect.size.x,
				"speed": 980.0 if s_i == 0 else 1240.0,
				"cooldown": randf_range(0.15, 1.4),
			})

		if idx == REFLECTION_WINDOW_INDEX and alien_tex != null:
			_fernando_window_reflection = TextureRect.new()
			_fernando_window_reflection.name = "FernandoWindowReflection"
			_fernando_window_reflection.texture = alien_tex
			_fernando_window_reflection.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_fernando_window_reflection.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			_fernando_window_reflection.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_fernando_window_reflection.size = rect.size
			_fernando_window_reflection.position = Vector2.ZERO
			_fernando_window_reflection.modulate = Color(0.75, 0.96, 1.0, 0.0)
			_fernando_window_reflection.mouse_filter = Control.MOUSE_FILTER_IGNORE
			clip.add_child(_fernando_window_reflection)

			_reencontro_window_label = Label.new()
			_reencontro_window_label.name = "ReencontroWindowLabel"
			_reencontro_window_label.text = "REENCONTRO"
			_reencontro_window_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_reencontro_window_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			_reencontro_window_label.size = Vector2(rect.size.x, 38.0)
			_reencontro_window_label.position = Vector2(0.0, rect.size.y - 44.0)
			if ARCADE_FONT != null:
				_reencontro_window_label.add_theme_font_override("font", ARCADE_FONT)
			_reencontro_window_label.add_theme_font_size_override("font_size", 18)
			_reencontro_window_label.add_theme_color_override("font_color", Color(0.84, 0.98, 1.0, 1.0))
			_reencontro_window_label.add_theme_color_override("font_outline_color", Color(0.04, 0.14, 0.24, 0.95))
			_reencontro_window_label.add_theme_constant_override("outline_size", 4)
			_reencontro_window_label.modulate = Color(1.0, 1.0, 1.0, 0.0)
			_reencontro_window_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			clip.add_child(_reencontro_window_label)


func _build_ambient_layer() -> void:
	_ambient_overlay = CanvasLayer.new()
	_ambient_overlay.name = "Map11TunnelLightingOverlay"
	_ambient_overlay.layer = 65
	_ambient_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_ambient_overlay)

	_ambient_dim_rect = ColorRect.new()
	_ambient_dim_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ambient_dim_rect.color = Color(0.015, 0.025, 0.055, 0.0)
	_ambient_dim_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ambient_overlay.add_child(_ambient_dim_rect)


func _update_tunnel_streaks(delta: float) -> void:
	for item: Dictionary in _light_streaks:
		var streak: ColorRect = item["node"] as ColorRect
		if streak == null or not is_instance_valid(streak):
			continue
		var win_w: float = float(item["win_width"])
		var cd: float = float(item["cooldown"])
		if cd > 0.0:
			item["cooldown"] = cd - delta * maxf(0.25, _train_speed_mult)
			streak.visible = false
			continue
		streak.visible = true
		streak.position.x -= float(item["speed"]) * _train_speed_mult * delta
		if streak.position.x < -streak.size.x - 20.0:
			streak.position.x = win_w + randf_range(40.0, 220.0)
			item["cooldown"] = randf_range(0.35, 1.55)


func _trigger_lighting_oscillation_with_reflection() -> void:
	var tree: SceneTree = get_tree()
	if tree == null or _ambient_dim_rect == null:
		return

	var base_alpha: float = 0.28 if _in_dark_tunnel else 0.0
	if ResourceLoader.exists(FLICKER_GLITCH_SFX):
		CombatFeedback.play_sound(self, FLICKER_GLITCH_SFX, -12.0, 0.04)

	var pulses: Array[float] = [0.58, 0.14, 0.66, 0.18, 0.62]
	var times: Array[float] = [0.07, 0.06, 0.09, 0.06, 0.14]

	for i: int in range(pulses.size()):
		if not _events_enabled or not is_instance_valid(self):
			return
		_ambient_dim_rect.color.a = pulses[i]
		# No pulso escuro central, o reflexo de Fernando surge na janela e derruba os personagens para os cantos.
		if _fernando_window_reflection != null:
			_fernando_window_reflection.modulate.a = 0.62 if (i == 2 or i == 4) else (0.28 if i == 3 else 0.0)
		if i == 2 and not _train_stopped and not get_tree().paused:
			_knockdown_and_scatter_actors()
		await tree.create_timer(times[i]).timeout

	if _fernando_window_reflection != null:
		_fernando_window_reflection.modulate.a = 0.0
	if _ambient_dim_rect != null and is_instance_valid(_ambient_dim_rect):
		_ambient_dim_rect.color.a = base_alpha


## Derruba todos os personagens no chão no instante escuro, empurrando-os fora de sua linha Y rumo aos cantos do vagão.
func _knockdown_and_scatter_actors() -> void:
	if _host_level == null or not is_instance_valid(_host_level):
		return
	var targets: Array[Node] = []
	var player_node: Node = _host_level.get_node_or_null("World/Actors/Player")
	if player_node != null and is_instance_valid(player_node):
		targets.append(player_node)
	var enemies_root: Node = _host_level.get_node_or_null("World/Actors/Enemies")
	if enemies_root != null:
		for en: Node in enemies_root.get_children():
			if en != null and is_instance_valid(en):
				targets.append(en)

	const MID_Y: float = 601.5
	const MID_X: float = 1024.0
	for idx: int in range(targets.size()):
		var actor: Node = targets[idx]
		if not (actor is CharacterBody2D) or not actor.has_method("trigger_environmental_knockdown"):
			continue
		var body: CharacterBody2D = actor as CharacterBody2D
		var corner_x_sign: float = -1.0 if body.global_position.x < MID_X else 1.0
		if absf(body.global_position.x - MID_X) < 120.0:
			corner_x_sign = -1.0 if (idx % 2 == 0) else 1.0
		# Tira obrigatoriamente do eixo Y atual, jogando para a borda superior ou inferior oposta do corredor.
		var off_line_y_sign: float = 1.0 if body.global_position.y < MID_Y else -1.0
		var push_vel := Vector2(corner_x_sign * randf_range(310.0, 410.0), off_line_y_sign * randf_range(215.0, 290.0))
		body.call("trigger_environmental_knockdown", push_vel)

		var visual: Node2D = body.get_node_or_null("Visual") as Node2D
		if visual != null:
			var roll_tw: Tween = visual.create_tween()
			roll_tw.tween_property(visual, "rotation", corner_x_sign * 0.22, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			roll_tw.tween_property(visual, "rotation", 0.0, 0.36).set_delay(0.18)


## Exibe o reflexo de Fernando na janela para a inspeção interativa do Painel de Emergência.
func show_panel_window_reflection(duration_sec: float = 2.4, show_reencontro_word: bool = false) -> void:
	var tree: SceneTree = get_tree()
	if tree == null or _fernando_window_reflection == null:
		return

	_fernando_window_reflection.modulate = Color(0.76, 0.98, 1.0, 0.0)
	if _reencontro_window_label != null:
		_reencontro_window_label.modulate = Color(1.0, 1.0, 1.0, 0.0)
		_reencontro_window_label.visible = show_reencontro_word

	var tw_in: Tween = create_tween()
	tw_in.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw_in.set_parallel(true)
	tw_in.tween_property(_fernando_window_reflection, "modulate:a", 0.44 if show_reencontro_word else 0.42, 0.35).set_trans(Tween.TRANS_SINE)
	if show_reencontro_word and _reencontro_window_label != null:
		tw_in.tween_property(_reencontro_window_label, "modulate:a", 0.92, 0.55).set_delay(0.20).set_trans(Tween.TRANS_SINE)
	await tw_in.finished

	await tree.create_timer(duration_sec, true, false, true).timeout

	if is_instance_valid(_fernando_window_reflection):
		var tw_out: Tween = create_tween()
		tw_out.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw_out.set_parallel(true)
		tw_out.tween_property(_fernando_window_reflection, "modulate:a", 0.0, 0.45).set_trans(Tween.TRANS_SINE)
		if show_reencontro_word and _reencontro_window_label != null:
			tw_out.tween_property(_reencontro_window_label, "modulate:a", 0.0, 0.45).set_trans(Tween.TRANS_SINE)
		await tw_out.finished
	if _reencontro_window_label != null:
		_reencontro_window_label.visible = false


func get_reflection_window_center() -> Vector2:
	var rect: Rect2 = WINDOW_RECTS[REFLECTION_WINDOW_INDEX]
	return rect.position + rect.size * 0.5


func get_nearest_window_index(world_x: float) -> int:
	# Janelas centrais amplas do salão (índices 3, 4, 5) garantem leitura clara do impacto no vidro.
	var candidate_indices: Array[int] = [3, 4, 5]
	var best_idx: int = 4
	var best_dist: float = INF
	for idx: int in candidate_indices:
		var cx: float = WINDOW_RECTS[idx].position.x + WINDOW_RECTS[idx].size.x * 0.5
		var d: float = absf(world_x - cx)
		if d < best_dist:
			best_dist = d
			best_idx = idx
	return best_idx


func get_window_center(window_idx: int) -> Vector2:
	var safe_idx: int = clampi(window_idx, 0, WINDOW_RECTS.size() - 1)
	var rect: Rect2 = WINDOW_RECTS[safe_idx]
	return rect.position + rect.size * 0.5


func get_window_clip(window_idx: int) -> Control:
	if window_idx < 0 or window_idx >= _window_clip_nodes.size():
		return null
	return _window_clip_nodes[window_idx]


## Quebra o vidro da janela informada, abrindo vão escuro para o túnel e lançando estilhaços.
func shatter_window(window_idx: int) -> void:
	var safe_idx: int = clampi(window_idx, 0, _window_clip_nodes.size() - 1)
	if safe_idx < 0 or safe_idx >= _window_clip_nodes.size():
		return
	var clip: Control = _window_clip_nodes[safe_idx]
	if clip == null or not is_instance_valid(clip):
		return

	if ResourceLoader.exists(GLASS_SHATTER_SFX_PATH):
		CombatFeedback.play_sound(self, GLASS_SHATTER_SFX_PATH, 2.0, 0.04)

	var r: Rect2 = WINDOW_RECTS[safe_idx]
	var cx: float = r.size.x * 0.5
	var cy: float = r.size.y * 0.5

	if clip.get_node_or_null("ShatteredVoid") == null:
		var void_hole := Polygon2D.new()
		void_hole.name = "ShatteredVoid"
		void_hole.color = Color(0.01, 0.015, 0.03, 0.94)
		void_hole.polygon = PackedVector2Array([
			Vector2(14, 16),
			Vector2(r.size.x * 0.45, 10),
			Vector2(r.size.x - 16, 18),
			Vector2(r.size.x - 10, r.size.y * 0.55),
			Vector2(r.size.x - 20, r.size.y - 14),
			Vector2(r.size.x * 0.52, r.size.y - 10),
			Vector2(16, r.size.y - 16),
			Vector2(10, r.size.y * 0.48),
		])
		clip.add_child(void_hole)

		var crack_rim := Line2D.new()
		crack_rim.name = "ShatteredCrackRim"
		crack_rim.width = 2.5
		crack_rim.default_color = Color(0.80, 0.95, 1.0, 0.85)
		crack_rim.points = PackedVector2Array([
			Vector2(0, 0), Vector2(18, 22), Vector2(44, 12), Vector2(cx, 18),
			Vector2(r.size.x - 28, 20), Vector2(r.size.x, 4),
			Vector2(r.size.x - 14, cy), Vector2(r.size.x, r.size.y),
			Vector2(r.size.x - 24, r.size.y - 14), Vector2(cx, r.size.y - 10),
			Vector2(18, r.size.y - 16), Vector2(0, r.size.y),
			Vector2(12, cy), Vector2(0, 0),
		])
		clip.add_child(crack_rim)

	# Estilhaços angulares voando com o deslocamento do trem.
	var win_world_center: Vector2 = r.position + Vector2(cx, cy)
	for s_i: int in range(28):
		var shard := Polygon2D.new()
		var sz: float = randf_range(5.0, 14.0)
		shard.color = Color(0.75, 0.94, 1.0, 0.88) if (s_i % 2 == 0) else Color(0.95, 0.99, 1.0, 0.92)
		shard.polygon = PackedVector2Array([
			Vector2(-sz, -sz * 0.35),
			Vector2(sz * 0.85, -sz * 0.6),
			Vector2(sz * 0.35, sz * 0.8),
		])
		shard.global_position = win_world_center + Vector2(randf_range(-r.size.x * 0.35, r.size.x * 0.35), randf_range(-r.size.y * 0.35, r.size.y * 0.35))
		shard.z_index = 25
		var shard_parent: Node = _host_level if (_host_level != null and is_instance_valid(_host_level)) else self
		shard_parent.add_child(shard)
		var drift_x: float = randf_range(-340.0, -70.0) if s_i % 3 != 0 else randf_range(40.0, 160.0)
		var drift_y: float = randf_range(-110.0, 210.0)
		var dur: float = randf_range(0.45, 0.85)
		var stw: Tween = shard.create_tween()
		stw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		stw.set_parallel(true)
		stw.tween_property(shard, "global_position", shard.global_position + Vector2(drift_x, drift_y), dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		stw.tween_property(shard, "rotation", randf_range(-9.0, 9.0), dur)
		stw.tween_property(shard, "modulate:a", 0.0, dur).set_delay(0.15)
		stw.chain().tween_callback(shard.queue_free)


func _trigger_cinematic_braking() -> void:
	var tree: SceneTree = get_tree()
	if tree == null or not _events_enabled:
		return

	_is_braking = true
	if ResourceLoader.exists(BRAKE_SFX_PATH):
		CombatFeedback.play_sound(self, BRAKE_SFX_PATH, -4.5, 0.03)

	# Desacelera visualmente as luzes externas e o pitch do metrô no trilho.
	_kill_active_speed_tween()
	var speed_tw: Tween = create_tween()
	_active_speed_tween = speed_tw
	speed_tw.tween_property(self, "_train_speed_mult", 0.25, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _metronotrilho_player != null and is_instance_valid(_metronotrilho_player):
		speed_tw.parallel().tween_property(_metronotrilho_player, "pitch_scale", 0.78, 0.35)

	# Balanço curto de câmera.
	if _camera_ref != null and is_instance_valid(_camera_ref):
		var cam_tw: Tween = create_tween()
		cam_tw.tween_property(_camera_ref, "offset", Vector2(-14.0, 3.0), 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		cam_tw.tween_property(_camera_ref, "offset", Vector2(9.0, -2.0), 0.16)
		cam_tw.tween_property(_camera_ref, "offset", Vector2.ZERO, 0.22)

	# Desequilíbrio visual curto em todos os atores (sem perda longa de controle; ataques podem ser interrompidos).
	_apply_braking_stumble_to_actors()

	await tree.create_timer(0.85).timeout
	if not is_instance_valid(self):
		return
	if _slowing_to_stop or _train_stopped:
		_is_braking = false
		return

	_kill_active_speed_tween()
	var restore_tw: Tween = create_tween()
	_active_speed_tween = restore_tw
	restore_tw.tween_property(self, "_train_speed_mult", 1.0, 0.55).set_trans(Tween.TRANS_SINE)
	if _metronotrilho_player != null and is_instance_valid(_metronotrilho_player):
		restore_tw.parallel().tween_property(_metronotrilho_player, "pitch_scale", 1.0, 0.55)
	await restore_tw.finished
	_is_braking = false


func _apply_braking_stumble_to_actors() -> void:
	if _host_level == null or not is_instance_valid(_host_level):
		return

	var actors: Array[Node] = []
	var player_node: Node = _host_level.get_node_or_null("World/Actors/Player")
	if player_node != null:
		actors.append(player_node)
	var enemies_root: Node = _host_level.get_node_or_null("World/Actors/Enemies")
	if enemies_root != null:
		for en: Node in enemies_root.get_children():
			actors.append(en)

	for actor: Node in actors:
		if not (actor is CharacterBody2D) or not is_instance_valid(actor):
			continue
		var body: CharacterBody2D = actor as CharacterBody2D
		# Interrompe golpes em curso para dar peso físico real à freada, sem prender o controle.
		var melee: Node = body.get_node_or_null("MeleeAttack")
		if melee != null and melee.has_method("cancel_attack"):
			var is_attacking: bool = false
			if "current_state" in body:
				var st: int = int(body.get("current_state"))
				is_attacking = (st == 3 or st == 4) # TELEGRAPH / ATTACKING no EnemyAI
			if "is_attacking" in body:
				is_attacking = bool(body.get("is_attacking"))
			if is_attacking:
				melee.call("cancel_attack")
				if "is_attacking" in body:
					body.set("is_attacking", false)

		# Impulso curto para frente/esquerda no vagão + leve inclinação visual de desequilíbrio.
		var start_x: float = body.global_position.x
		var target_x: float = clampf(start_x - 26.0, 90.0, 1958.0)
		var pos_tw: Tween = body.create_tween()
		pos_tw.tween_property(body, "global_position:x", target_x, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

		var visual: Node2D = body.get_node_or_null("Visual") as Node2D
		if visual != null:
			var rot_tw: Tween = visual.create_tween()
			rot_tw.tween_property(visual, "rotation", -0.09, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			rot_tw.tween_property(visual, "rotation", 0.04, 0.14)
			rot_tw.tween_property(visual, "rotation", 0.0, 0.16)
