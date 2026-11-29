extends BaseLevel

## Map 9 — Estação Vila Prudente: A Entrada (Estágio 3, Fase 3-1).
## Átrio amplo contemporâneo da Linha 2-Verde com piso contínuo para combate 2.5D
## e saída pela escadaria pública rumo ao mezanino do Map 10.

const STAGE3_ENTRY_SEQUENCE_PATH: String = "res://resources/story/story_phase3_1_entry.tres"
const STAGE3_NARRATIVE_DIRECTOR_PATH: String = "res://scenes/ui/narrative_director_stage2_happen.tscn"
const PREACHER_ENEMY_SCENE: PackedScene = preload("res://scenes/actors/enemies/preacher_enemy.tscn")
const ARCADE_FONT: FontFile = preload("res://assets/fonts/arcade_bold.ttf")

var _opening_flow_pending: bool = false
var _opening_tree_was_paused: bool = false


func _ready() -> void:
	stage_number = 3
	section_number = 1
	map_index = 9
	map_group = "fase3"
	map_name = "Estágio 03 - A Entrada"
	next_map_scene_path = ""
	victory_scene_path = "res://scenes/ui/map_menu.tscn"

	reinforcement_waves_enabled = true
	reinforcement_trigger_enemy_count = 1
	reinforcement_count = 1
	reinforcement_delay_seconds = 1.4
	reinforcement_enemy_scene = PREACHER_ENEMY_SCENE

	_configure_station_from_texture()
	_setup_station_signage()
	super._ready()

	if hud != null and hud.label_level_name != null:
		hud.label_level_name.text = "FASE 3-1 · ESTAÇÃO VILA PRUDENTE — A ENTRADA"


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
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = _opening_tree_was_paused
	_setup_level_bgm()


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

	# Sinalização de circulação pública indicando o acesso ao mezanino (escadaria à direita)
	signage_root.add_child(_create_metro_sign(
		"MezzanineDirectionSign",
		Vector2(1802.0, 260.0),
		Vector2(188.0, 44.0),
		"MEZANINO · ACESSO ↗",
		"",
		Color(0.0, 0.40, 0.30, 0.95),
		Color(0.95, 0.98, 0.96, 1.0)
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

	var session = _get_game_session()
	if session != null and session.has_method("clear_player_progression"):
		session.clear_player_progression()

	if hud != null and hud.banner_panel != null and hud.banner_label != null:
		hud.banner_panel.visible = true
		hud.banner_label.text = "ACESSO AO MEZANINO LIBERADO!\n(MAP 10 EM DESENVOLVIMENTO)"
		hud.banner_label.modulate = Color(0.35, 0.95, 0.78)

	await get_tree().create_timer(1.8).timeout
	_safe_change_scene("res://scenes/ui/map_menu.tscn")
