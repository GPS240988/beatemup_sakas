extends BaseLevel

## Map 9 — Estação Vila Prudente: A Entrada (Estágio 3, Fase 3-1).
## Átrio amplo contemporâneo da Linha 2-Verde com piso contínuo para combate 2.5D
## e saída pela escadaria pública rumo ao mezanino do Map 10.

const STAGE3_ENTRY_SEQUENCE_PATH: String = "res://resources/story/story_phase3_1_entry.tres"
const STAGE3_NARRATIVE_DIRECTOR_PATH: String = "res://scenes/ui/narrative_director_stage3_entry.tscn"
const PREACHER_INTRO_AUDIO_PATH: String = "res://assets/audio/sfx/pastorculto.mp3"
const PREACHER_ENEMY_SCENE: PackedScene = preload("res://scenes/actors/enemies/preacher_enemy.tscn")
const ARCADE_FONT: FontFile = preload("res://assets/fonts/arcade_bold.ttf")

const PREACHER_INTRO_ZOOM: Vector2 = Vector2(1.34, 1.34)
const PREACHER_INTRO_PAN_DURATION: float = 0.68
const PREACHER_INTRO_RETURN_DURATION: float = 0.78
const PREACHER_INTRO_LINE_DURATION: float = 4.75
const PREACHER_INTRO_FOCUS_Y_OFFSET: float = 150.0
const PREACHER_INTRO_LINE_INDEXES: Array[int] = [0, 4, 6]

var _opening_flow_pending: bool = false
var _opening_tree_was_paused: bool = false
var _opening_camera_smoothing_was_enabled: bool = true
var _preacher_intro_audio_player: AudioStreamPlayer = null


func _ready() -> void:
	stage_number = 3
	section_number = 1
	map_index = 9
	map_group = "fase3"
	map_name = "Estágio 03 - A Entrada"
	next_map_scene_path = "res://scenes/levels/map_10.tscn"
	victory_scene_path = "res://scenes/ui/map_menu.tscn"

	reinforcement_waves_enabled = true
	reinforcement_trigger_enemy_count = 1
	reinforcement_count = 1
	reinforcement_delay_seconds = 1.4
	reinforcement_enemy_scene = PREACHER_ENEMY_SCENE

	_configure_station_from_texture()
	_setup_station_signage()
	super._ready()
	_orient_initial_preachers_toward_player()

	if hud != null and hud.label_level_name != null:
		hud.label_level_name.text = "FASE 3-1 · ESTAÇÃO VILA PRUDENTE — A ENTRADA"


## Os três pregadores começam voltados para o jogador, que entra pelo lado esquerdo.
func _orient_initial_preachers_toward_player() -> void:
	var player: Node2D = get_node_or_null("World/Actors/Player") as Node2D
	var enemies_root: Node = get_node_or_null("World/Actors/Enemies")
	if player == null or enemies_root == null:
		return

	for enemy_node in enemies_root.get_children():
		if enemy_node is PreacherEnemy:
			var preacher: PreacherEnemy = enemy_node as PreacherEnemy
			preacher.call("_update_facing", player.global_position.x)


func _suppress_map9_exit_guidance_hud() -> void:
	# Mantido apenas por compatibilidade: o Map 9 exibe o SIGA ao derrotar todos os inimigos.
	pass


func _check_and_trigger_opening_narrative() -> bool:
	if Engine.is_editor_hint() or _opening_flow_pending:
		return false

	var session: Node = get_node_or_null("/root/GameSession")
	if session != null and bool(session.get("has_seen_phase3_1_intro")):
		return false

	if not ResourceLoader.exists(STAGE3_ENTRY_SEQUENCE_PATH) or not ResourceLoader.exists(STAGE3_NARRATIVE_DIRECTOR_PATH):
		return false

	var director_scene: PackedScene = load(STAGE3_NARRATIVE_DIRECTOR_PATH) as PackedScene
	if director_scene == null:
		return false

	var director: NarrativeDirector = director_scene.instantiate() as NarrativeDirector
	if director == null:
		return false

	if session != null:
		session.set("has_seen_phase3_1_intro", true)

	_opening_flow_pending = true
	var tree: SceneTree = get_tree()
	if tree != null:
		_opening_tree_was_paused = tree.paused
		tree.paused = true

	director.name = "Stage3EntryNarrativeDirector"
	director.process_mode = Node.PROCESS_MODE_ALWAYS
	director.sequence_completed.connect(_on_stage3_entry_narrative_finished, CONNECT_ONE_SHOT)
	director.sequence_skipped.connect(_on_stage3_entry_narrative_finished, CONNECT_ONE_SHOT)
	add_child(director)
	director.play_sequence_from_path(STAGE3_ENTRY_SEQUENCE_PATH)
	return true


func _on_stage3_entry_narrative_finished(_sequence_id: String = "") -> void:
	if not _opening_flow_pending:
		return
	_opening_flow_pending = false
	if camera != null:
		_opening_camera_smoothing_was_enabled = camera.position_smoothing_enabled
	_run_preacher_intro_cinematic()


func _run_preacher_intro_cinematic() -> void:
	var tree: SceneTree = get_tree()
	var enemies_root: Node = get_node_or_null("World/Actors/Enemies")
	if tree == null or camera == null or enemies_root == null:
		_finish_preacher_intro_cinematic()
		return

	var preachers: Array[PreacherEnemy] = []
	for enemy_node in enemies_root.get_children():
		if enemy_node is PreacherEnemy:
			preachers.append(enemy_node as PreacherEnemy)

	if preachers.is_empty():
		_finish_preacher_intro_cinematic()
		return

	var original_camera_position: Vector2 = camera.global_position
	var original_camera_zoom: Vector2 = camera.zoom
	camera.position_smoothing_enabled = false

	_start_preacher_intro_audio()

	var intro_count: int = mini(preachers.size(), PREACHER_INTRO_LINE_INDEXES.size())
	for index in range(intro_count):
		var preacher: PreacherEnemy = preachers[index]
		if not is_instance_valid(preacher):
			continue

		var focus_position: Vector2 = _get_preacher_camera_focus(preacher)
		await _tween_preacher_camera(focus_position, PREACHER_INTRO_ZOOM, PREACHER_INTRO_PAN_DURATION)
		if not is_instance_valid(preacher):
			continue

		var dialogue_line: String = _get_preacher_intro_line(PREACHER_INTRO_LINE_INDEXES[index])
		if dialogue_line.is_empty():
			continue

		preacher.call("_show_speech_bubble", dialogue_line, PREACHER_INTRO_LINE_DURATION)
		await tree.create_timer(PREACHER_INTRO_LINE_DURATION, true, false, true).timeout
		if is_instance_valid(preacher):
			preacher.call("_clear_speech_bubble")

	if camera != null and is_instance_valid(camera):
		await _tween_preacher_camera(original_camera_position, original_camera_zoom, PREACHER_INTRO_RETURN_DURATION)

	_finish_preacher_intro_cinematic()


func _get_preacher_intro_line(line_index: int) -> String:
	var dialogue_lines: Array[String] = PreacherEnemy.PREACH_COMBAT_LINES
	if dialogue_lines.is_empty():
		return ""
	return dialogue_lines[wrapi(line_index, 0, dialogue_lines.size())]


func _get_preacher_camera_focus(preacher: PreacherEnemy) -> Vector2:
	var map_size: Vector2 = Vector2(2048.0, 704.0)
	var far_background: Sprite2D = get_node_or_null("Background/Far") as Sprite2D
	if far_background != null and far_background.texture != null:
		map_size = far_background.texture.get_size()

	var viewport_half_size: Vector2 = get_viewport_rect().size * 0.5 / PREACHER_INTRO_ZOOM
	var min_x: float = viewport_half_size.x
	var max_x: float = maxf(min_x, map_size.x - viewport_half_size.x)
	var min_y: float = viewport_half_size.y
	var max_y: float = maxf(min_y, map_size.y - viewport_half_size.y)
	var focus_x: float = clampf(preacher.global_position.x, min_x, max_x)
	var focus_y: float = clampf(preacher.global_position.y - PREACHER_INTRO_FOCUS_Y_OFFSET, min_y, max_y)
	return Vector2(focus_x, focus_y)


func _tween_preacher_camera(target_position: Vector2, target_zoom: Vector2, duration: float) -> void:
	if camera == null:
		return
	var camera_tween: Tween = create_tween()
	camera_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	camera_tween.set_trans(Tween.TRANS_QUAD)
	camera_tween.set_ease(Tween.EASE_IN_OUT)
	camera_tween.tween_property(camera, "global_position", target_position, duration)
	camera_tween.parallel().tween_property(camera, "zoom", target_zoom, duration)
	await camera_tween.finished


func _finish_preacher_intro_cinematic() -> void:
	_stop_preacher_intro_audio()
	if camera != null:
		camera.position_smoothing_enabled = _opening_camera_smoothing_was_enabled
	_flush_stage3_intro_inputs()
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = _opening_tree_was_paused
	_setup_level_bgm()


func _start_preacher_intro_audio() -> void:
	_stop_preacher_intro_audio()
	if not ResourceLoader.exists(PREACHER_INTRO_AUDIO_PATH):
		return
	var stream: AudioStream = load(PREACHER_INTRO_AUDIO_PATH) as AudioStream
	if stream == null:
		return
	_preacher_intro_audio_player = AudioStreamPlayer.new()
	_preacher_intro_audio_player.name = "PreacherIntroAudioPlayer"
	_preacher_intro_audio_player.stream = stream
	_preacher_intro_audio_player.bus = "SFX" if AudioServer.get_bus_index("SFX") != -1 else "Master"
	_preacher_intro_audio_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_preacher_intro_audio_player)
	_preacher_intro_audio_player.play()


func _stop_preacher_intro_audio() -> void:
	if _preacher_intro_audio_player != null and is_instance_valid(_preacher_intro_audio_player):
		_preacher_intro_audio_player.stop()
		_preacher_intro_audio_player.queue_free()
	_preacher_intro_audio_player = null


func _flush_stage3_intro_inputs() -> void:
	_flush_combat_inputs()
	var actions_to_release: Array[StringName] = [
		&"ui_accept", &"ui_cancel", &"ui_select", &"restart", &"pause"
	]
	for action: StringName in actions_to_release:
		if InputMap.has_action(action) and Input.is_action_pressed(action):
			Input.action_release(action)


func _configure_station_from_texture() -> void:
	var far_background: Sprite2D = get_node_or_null("Background/Far") as Sprite2D
	if far_background == null or far_background.texture == null:
		push_error("Map9: background fase3-1.webp não encontrado.")
		return

	var map_size: Vector2 = far_background.texture.get_size()
	if map_size.x <= 0.0 or map_size.y <= 0.0:
		push_error("Map9: dimensão inválida na textura panorâmica.")
		return

	var half_view_width: float = get_viewport_rect().size.x * 0.5
	camera_min_x = minf(half_view_width, map_size.x * 0.5)
	camera_max_x = maxf(camera_min_x, map_size.x - half_view_width)
	camera_fixed_y = map_size.y * 0.5

	var lane_top: float = 492.0
	var lane_bottom: float = 688.0
	var lane_center: float = (lane_top + lane_bottom) * 0.5
	var lane_height: float = lane_bottom - lane_top

	var depth_scaler: Node = get_node_or_null("YDepthScaler")
	if depth_scaler != null:
		depth_scaler.set("far_lane_y", lane_top)
		depth_scaler.set("near_lane_y", lane_bottom)

	_set_rectangle_shape("StaticWorld/WorldBoundaries/TopWall", Vector2(map_size.x, 36.0), Vector2(map_size.x * 0.5, lane_top - 18.0))
	_set_rectangle_shape("StaticWorld/WorldBoundaries/BottomWall", Vector2(map_size.x, 36.0), Vector2(map_size.x * 0.5, lane_bottom + 18.0))
	_set_rectangle_shape("StaticWorld/WorldBoundaries/LeftWall", Vector2(36.0, lane_height + 72.0), Vector2(18.0, lane_center))
	_set_rectangle_shape("StaticWorld/WorldBoundaries/RightWall", Vector2(36.0, lane_height + 72.0), Vector2(map_size.x - 18.0, lane_center))
	_set_rectangle_shape("ExitArea/CollisionShape2D", Vector2(88.0, lane_height), Vector2(map_size.x - 108.0, lane_center), true)


func _set_rectangle_shape(
	node_path: NodePath,
	shape_size: Vector2,
	shape_position: Vector2,
	is_area_shape: bool = false
) -> void:
	var collision_node: CollisionShape2D = get_node_or_null(node_path) as CollisionShape2D
	if collision_node == null:
		return

	var rectangle: RectangleShape2D = collision_node.shape.duplicate(true) as RectangleShape2D
	if rectangle == null:
		rectangle = RectangleShape2D.new()
	rectangle.size = shape_size
	collision_node.shape = rectangle
	if is_area_shape:
		var parent_node: Node2D = collision_node.get_parent() as Node2D
		if parent_node != null:
			parent_node.position = shape_position
	else:
		collision_node.position = shape_position


func _setup_station_signage() -> void:
	var mid_layer: Node2D = get_node_or_null("Background/Mid") as Node2D
	if mid_layer == null or mid_layer.get_node_or_null("StationSignage") != null:
		return

	var signage_root := Node2D.new()
	signage_root.name = "StationSignage"
	mid_layer.add_child(signage_root)

	# Placa de identificação da estação na faixa verde do pilar esquerdo
	signage_root.add_child(_create_metro_sign(
		"StationIdentitySign",
		Vector2(146.0, 206.0),
		Vector2(174.0, 56.0),
		"ESTAÇÃO VILA PRUDENTE",
		"LINHA 2 - VERDE",
		Color(0.0, 0.45, 0.33, 0.96),
		Color(0.84, 0.96, 0.90, 1.0)
	))

	# Painel informativo institucional na faixa verde do pilar direito (sem dados operacionais fictícios)
	signage_root.add_child(_create_metro_sign(
		"PublicInfoPanel",
		Vector2(1608.0, 206.0),
		Vector2(138.0, 56.0),
		"METRÔ SP",
		"CIRCULAÇÃO PÚBLICA",
		Color(0.06, 0.14, 0.22, 0.94),
		Color(0.75, 0.88, 0.95, 1.0)
	))


func _create_metro_sign(
	sign_name: String,
	pos: Vector2,
	box_size: Vector2,
	title_text: String,
	subtitle_text: String,
	bg_color: Color,
	border_color: Color
) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = sign_name
	panel.position = pos
	panel.custom_minimum_size = box_size
	panel.size = box_size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(2)
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	panel.add_theme_stylebox_override("panel", style)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 2)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(vbox)

	var title := Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_override("font", ARCADE_FONT)
	title.add_theme_font_size_override("font_size", 11)
	title.add_theme_color_override("font_color", Color(0.97, 0.99, 0.98, 1.0))
	title.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.06, 1.0))
	title.add_theme_constant_override("outline_size", 2)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(title)

	if not subtitle_text.is_empty():
		var sub := Label.new()
		sub.text = subtitle_text
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sub.add_theme_font_override("font", ARCADE_FONT)
		sub.add_theme_font_size_override("font_size", 9)
		sub.add_theme_color_override("font_color", Color(0.80, 0.95, 0.88, 1.0))
		sub.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.06, 1.0))
		sub.add_theme_constant_override("outline_size", 2)
		sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(sub)

	return panel


func _advance_to_next_map() -> void:
	if siga_indicator != null:
		siga_indicator.deactivate()

	_clear_pending_reinforcements()
	_stop_preacher_intro_audio()

	if player != null and is_instance_valid(player):
		player.set_qte_locked(true)
		player.velocity = Vector2.ZERO

	var session = _get_game_session()
	if session != null and player != null:
		if "current_continues" in session and "current_continues" in player:
			session.current_continues = player.current_continues
		var cur_hp: float = player.health_component.current_health if player.health_component != null else 100.0
		var cur_sp: float = player.current_special if "current_special" in player else 0.0
		if session.has_method("save_player_progression"):
			session.save_player_progression(map_group, cur_hp, cur_sp)

	var fade_layer := CanvasLayer.new()
	fade_layer.name = "Map9ExitFade"
	fade_layer.layer = 100
	fade_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(fade_layer)

	var fade_rect := ColorRect.new()
	fade_rect.color = Color.BLACK
	fade_rect.modulate.a = 0.0
	fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade_layer.add_child(fade_rect)

	var fade_tween: Tween = create_tween()
	fade_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade_tween.tween_property(fade_rect, "modulate:a", 1.0, 0.48)
	await fade_tween.finished
	if not is_instance_valid(self):
		return

	_flush_stage3_intro_inputs()
	if is_inside_tree() and get_tree() != null:
		get_tree().paused = false
	var target_scene: String = next_map_scene_path if not next_map_scene_path.is_empty() else "res://scenes/levels/map_10.tscn"
	_safe_change_scene(target_scene)


func _exit_tree() -> void:
	_stop_preacher_intro_audio()
	if is_inside_tree() and get_tree() != null and _opening_flow_pending:
		get_tree().paused = false
	super._exit_tree()
