extends BaseLevel

## Map 10 — Estação Vila Prudente: A Plataforma (Estágio 3, Fase 3-2).
## Após a última onda, executa o embarque cinematográfico obrigatório e carrega
## o interior do vagão. O único ator transferido é o Player oficial da sessão.

const PLATFORM_SEQUENCE_PATH: String = "res://resources/story/story_phase3_2_platform.tres"
const PLATFORM_NAV_POLYGON: NavigationPolygon = preload("res://scenes/levels/map_10_navpoly.tres")
const GIRL_POWER_ENEMY_SCENE: PackedScene = preload("res://scenes/actors/enemies/girl_power_enemy.tscn")
const StandardDialogueBoxClass = preload("res://scripts/ui/standard_dialogue_box.gd")
const FernandoTemporalMarkClass = preload("res://scripts/events/fernando_temporal_mark.gd")

const FERNANDO_MARK_WORLD_POSITION: Vector2 = Vector2(1060.0, 550.0)
const FERNANDO_MARK_CAMERA_ZOOM: Vector2 = Vector2(1.25, 1.25)
const SPEAKER_PORTRAIT_PATHS: Dictionary = {
	"ALESSANDRO": "res://assets/ui/hud/portraits/portrait_alessandro.png",
	"JULIANA": "res://assets/ui/hud/portraits/portrait_juliana.png",
	"GUILHERME": "res://assets/ui/hud/portraits/portrait_guilherme.png",
	"GABRIEL": "res://assets/ui/hud/portraits/portrait_gabriel.png",
	"ANDRÉ": "res://assets/ui/hud/portraits/portrait_andre.png",
	"ANDRE": "res://assets/ui/hud/portraits/portrait_andre.png",
}

const MAP11_SCENE_PATH: String = "res://scenes/levels/map_11.tscn"
const TRAIN_CARRIAGE_TEXTURE_PATH: String = "res://assets/sprites/props/metro/metro_train_carriage.png"
const TRAIN_OPEN_DOOR_TEXTURE_PATH: String = "res://assets/sprites/props/metro/metro_train_open_door.png"

const TRAIN_START_POSITION: Vector2 = Vector2(2260.0, 390.0)
const TRAIN_STOP_POSITION: Vector2 = Vector2(850.0, 390.0)
const TRAIN_DOOR_LOCAL_CENTER: Vector2 = Vector2(476.5, 98.375)
const BOARDING_TARGET_X: float = 1325.0
const BOARDING_ARRIVAL_DURATION: float = 2.35
const BOARDING_WALK_MIN_DURATION: float = 0.55
const BOARDING_WALK_MAX_DURATION: float = 4.3
const BOARDING_FADE_DURATION: float = 0.72

const GIRL_POWER_INTRO_LINES: Array[String] = [
	"Teu pai saiu de casa por sua causa.",
	"Mulher devia ficar em casa — não bancar a valentona.",
	"Vai chamar um homem pra resolver isso por você?"
]
const GIRL_POWER_INTRO_ZOOM: Vector2 = Vector2(1.34, 1.34)
const GIRL_POWER_INTRO_PAN_DURATION: float = 0.68
const GIRL_POWER_INTRO_RETURN_DURATION: float = 0.78
const GIRL_POWER_INTRO_LINE_DURATION: float = 4.75
const GIRL_POWER_INTRO_FOCUS_Y_OFFSET: float = 150.0
const GIRL_POWER_NAMES: Array[StringName] = [
	&"GirlPowerEnemy_01",
	&"GirlPowerEnemy_02",
	&"GirlPowerEnemy_03"
]

var _opening_flow_pending: bool = false
var _opening_tree_was_paused: bool = false
var _opening_camera_smoothing_was_enabled: bool = true
var _boarding_cinematic_started: bool = false
var _boarding_input_locked: bool = false
var _boarding_train: Sprite2D = null
var _boarding_open_door: Sprite2D = null
var _boarding_fade_layer: CanvasLayer = null
var _boarding_fade: ColorRect = null
var _train_carriage_texture: Texture2D = null
var _train_open_door_texture: Texture2D = null
var _story_dialogue_active: bool = false
var _story_advance_requested: bool = false


func _ready() -> void:
	stage_number = 3
	section_number = 2
	map_index = 10
	map_group = "fase3"
	map_name = "Estágio 03 - A Plataforma"
	next_map_scene_path = MAP11_SCENE_PATH
	victory_scene_path = "res://scenes/ui/map_menu.tscn"
	is_final_map = false

	# Uma única onda de três reforços, acionada quando restar uma inimiga inicial.
	reinforcement_waves_enabled = true
	reinforcement_enemy_scene = GIRL_POWER_ENEMY_SCENE
	reinforcement_enemy_scenes.clear()
	reinforcement_trigger_enemy_count = 1
	reinforcement_delay_seconds = 2.8
	reinforcement_count = 3
	reinforcement_archetypes = [2, 3, 1] # Tank, Flanker e Aggressor.

	_remove_inherited_stage3_enemies()
	_load_boarding_visual_assets()

	var navigation_region: NavigationRegion2D = get_node_or_null("NavigationRegion2D") as NavigationRegion2D
	if navigation_region != null:
		navigation_region.navigation_polygon = PLATFORM_NAV_POLYGON

	super._ready()

	if hud != null and hud.label_level_name != null:
		hud.label_level_name.text = "FASE 3-2 · ESTAÇÃO VILA PRUDENTE — A PLATAFORMA"

	_start_girl_power_opening_cinematic()


func _input(event: InputEvent) -> void:
	if _story_dialogue_active:
		var is_confirm: bool = (
			event.is_action_pressed(&"ui_accept")
			or event.is_action_pressed(&"attack")
			or event.is_action_pressed(&"attack_punch")
			or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed)
			or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed)
		)
		if is_confirm:
			_story_advance_requested = true
		var viewport: Viewport = get_viewport()
		if viewport != null:
			viewport.set_input_as_handled()
		return

	if not _boarding_input_locked:
		return
	var viewport: Viewport = get_viewport()
	if viewport != null:
		viewport.set_input_as_handled()


func _remove_inherited_stage3_enemies() -> void:
	var enemies_root: Node = get_node_or_null("World/Actors/Enemies")
	if enemies_root == null:
		return

	# Os nomes vêm diretamente dos três nós herdados de map_9.tscn.
	# O fallback pelo script cobre cópias renomeadas sem depender só de resource_path.
	for enemy: Node in enemies_root.get_children().duplicate():
		var enemy_script: Script = enemy.get_script() as Script
		var script_path: String = enemy_script.resource_path if enemy_script != null else ""
		var is_inherited_preacher: bool = (
			str(enemy.name).begins_with("PreacherEnemy_")
			or script_path.ends_with("/preacher_enemy.gd")
		)
		if not is_inherited_preacher:
			continue

		enemy.remove_from_group("enemies")
		enemy.remove_from_group("damageable")
		enemy.remove_from_group("actors")
		enemy.set_process(false)
		enemy.set_physics_process(false)
		enemies_root.remove_child(enemy)
		enemy.free()


func _start_girl_power_opening_cinematic() -> void:
	if Engine.is_editor_hint() or _opening_flow_pending:
		return
	_opening_flow_pending = true
	var tree: SceneTree = get_tree()
	if tree != null:
		_opening_tree_was_paused = tree.paused
		tree.paused = true
	if camera != null:
		_opening_camera_smoothing_was_enabled = camera.position_smoothing_enabled
	_run_girl_power_intro_cinematic()


func _run_girl_power_intro_cinematic() -> void:
	var tree: SceneTree = get_tree()
	var enemies_root: Node = get_node_or_null("World/Actors/Enemies")
	if tree == null or camera == null or enemies_root == null:
		_finish_girl_power_intro_cinematic()
		return

	var girls: Array[Node2D] = []
	for girl_name: StringName in GIRL_POWER_NAMES:
		var girl: Node2D = enemies_root.get_node_or_null(NodePath(String(girl_name))) as Node2D
		if girl != null and is_instance_valid(girl):
			girls.append(girl)

	if girls.is_empty():
		_finish_girl_power_intro_cinematic()
		return

	for girl: Node2D in girls:
		if girl is EnemyAI:
			var enemy_ai: EnemyAI = girl as EnemyAI
			enemy_ai.facing_direction = -1.0
			if enemy_ai.visual_root != null:
				enemy_ai.visual_root.scale.x = -absf(enemy_ai.visual_root.scale.y)

	var original_camera_position: Vector2 = camera.global_position
	var original_camera_zoom: Vector2 = camera.zoom
	camera.position_smoothing_enabled = false

	var intro_count: int = mini(girls.size(), GIRL_POWER_INTRO_LINES.size())
	for index: int in range(intro_count):
		var girl: Node2D = girls[index]
		if not is_instance_valid(girl):
			continue

		var focus_position: Vector2 = _get_girl_power_camera_focus(girl)
		await _tween_girl_power_camera(focus_position, GIRL_POWER_INTRO_ZOOM, GIRL_POWER_INTRO_PAN_DURATION)
		if not is_instance_valid(girl):
			continue

		if girl.has_method("_show_speech_bubble"):
			girl.call("_show_speech_bubble", GIRL_POWER_INTRO_LINES[index])
		await tree.create_timer(GIRL_POWER_INTRO_LINE_DURATION, true, false, true).timeout
		if is_instance_valid(girl) and girl.has_method("_clear_speech_bubble"):
			girl.call("_clear_speech_bubble")

	if camera != null and is_instance_valid(camera):
		await _tween_girl_power_camera(original_camera_position, original_camera_zoom, GIRL_POWER_INTRO_RETURN_DURATION)

	_finish_girl_power_intro_cinematic()


func _get_girl_power_camera_focus(girl: Node2D) -> Vector2:
	var map_size: Vector2 = Vector2(2048.0, 704.0)
	var far_background: Sprite2D = get_node_or_null("Background/Far") as Sprite2D
	if far_background != null and far_background.texture != null:
		map_size = far_background.texture.get_size()

	var viewport_half_size: Vector2 = get_viewport_rect().size * 0.5 / GIRL_POWER_INTRO_ZOOM
	var min_x: float = viewport_half_size.x
	var max_x: float = maxf(min_x, map_size.x - viewport_half_size.x)
	var min_y: float = viewport_half_size.y
	var max_y: float = maxf(min_y, map_size.y - viewport_half_size.y)
	var focus_x: float = clampf(girl.global_position.x, min_x, max_x)
	var focus_y: float = clampf(girl.global_position.y - GIRL_POWER_INTRO_FOCUS_Y_OFFSET, min_y, max_y)
	return Vector2(focus_x, focus_y)


func _tween_girl_power_camera(target_position: Vector2, target_zoom: Vector2, duration: float) -> void:
	if camera == null:
		return
	var camera_tween: Tween = create_tween()
	camera_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	camera_tween.set_trans(Tween.TRANS_QUAD)
	camera_tween.set_ease(Tween.EASE_IN_OUT)
	camera_tween.tween_property(camera, "global_position", target_position, duration)
	camera_tween.parallel().tween_property(camera, "zoom", target_zoom, duration)
	await camera_tween.finished


func _finish_girl_power_intro_cinematic() -> void:
	if camera != null:
		camera.position_smoothing_enabled = _opening_camera_smoothing_was_enabled
	_flush_stage3_intro_inputs()
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = _opening_tree_was_paused
	_setup_level_bgm()


func _flush_stage3_intro_inputs() -> void:
	_flush_combat_inputs()
	_release_cinematic_actions()


## O mapa não usa a área de saída convencional: a última derrota inicia o embarque.
func _on_encounter_cleared() -> void:
	if _boarding_cinematic_started or _transitioning:
		return
	if boss_scene != null and not _boss_spawned:
		return
	if combat_director != null and combat_director.pending_spawns_count > 0:
		return
	if combat_director != null and not combat_director.alive_enemies.is_empty():
		return

	_boarding_cinematic_started = true
	_boarding_input_locked = true
	_transitioning = true
	if exit_area != null:
		exit_area.set_deferred("monitoring", false)
	if siga_indicator != null:
		siga_indicator.deactivate()

	_save_player_progression_for_map11()
	_run_post_combat_story_and_boarding()


func _run_post_combat_story_and_boarding() -> void:
	await _run_fernando_mark_story_sequence()
	_run_map10_boarding_cinematic()


func _run_fernando_mark_story_sequence() -> void:
	var tree: SceneTree = get_tree()
	if tree == null or not ResourceLoader.exists(PLATFORM_SEQUENCE_PATH):
		return

	var sequence_res: Resource = load(PLATFORM_SEQUENCE_PATH)
	if sequence_res == null:
		return
	var events: Variant = sequence_res.get("events")
	if not (events is Array) or (events as Array).is_empty():
		return
	var ev: Resource = (events as Array)[0] as Resource
	if ev == null:
		return
	var texts_v: Variant = ev.get("texts")
	var speakers_v: Variant = ev.get("speakers")
	if not (texts_v is Array) or not (speakers_v is Array):
		return
	var texts: Array = texts_v as Array
	var speakers: Array = speakers_v as Array
	if texts.is_empty():
		return

	var active_player: PlayerController = get_player()
	if active_player != null and is_instance_valid(active_player):
		active_player.set_qte_locked(true)
		active_player.velocity = Vector2.ZERO
		if active_player.anim_sprite != null and active_player.anim_sprite.sprite_frames != null and active_player.anim_sprite.sprite_frames.has_animation("idle"):
			active_player.anim_sprite.play("idle")

	# Delay após a queda e sumiço dos últimos inimigos antes de iniciar o diálogo.
	await tree.create_timer(1.35).timeout
	if not is_instance_valid(self):
		return

	var was_paused: bool = tree.paused
	tree.paused = true

	var dialogue_layer := CanvasLayer.new()
	dialogue_layer.name = "Map10PlatformStoryLayer"
	dialogue_layer.layer = 125
	dialogue_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(dialogue_layer)

	var root_control := Control.new()
	root_control.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_control.mouse_filter = Control.MOUSE_FILTER_STOP
	root_control.gui_input.connect(func(event: InputEvent) -> void:
		if not _story_dialogue_active:
			return
		if (event is InputEventMouseButton and (event as InputEventMouseButton).pressed) or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed):
			_story_advance_requested = true
			root_control.accept_event()
	)
	dialogue_layer.add_child(root_control)

	var is_mobile: bool = OS.has_feature("mobile")
	var ui_refs: Dictionary = StandardDialogueBoxClass.build_dialogue_ui(root_control, is_mobile)
	var portrait_rect: TextureRect = ui_refs.get("portrait") as TextureRect
	var speaker_label: Label = ui_refs.get("speaker_label") as Label
	var dialogue_label: Label = ui_refs.get("dialogue_label") as Label
	var continue_label: Label = ui_refs.get("continue_label") as Label

	_story_dialogue_active = true

	# Fala 1: ALESSANDRO ("Foi aqui. Exatamente aqui.")
	await _play_story_dialogue_line(tree, str(speakers[0]) if speakers.size() > 0 else "ALESSANDRO", str(texts[0]), portrait_rect, speaker_label, dialogue_label, continue_label)

	# Recolhe a caixa de diálogo e manifesta a Marca de Fernando no piso da plataforma.
	dialogue_layer.visible = false
	_story_dialogue_active = false

	var cam_orig_pos: Vector2 = camera.global_position if camera != null else Vector2.ZERO
	var cam_orig_zoom: Vector2 = camera.zoom if camera != null else Vector2.ONE
	var cam_smoothing: bool = camera.position_smoothing_enabled if camera != null else false
	if camera != null:
		camera.position_smoothing_enabled = false
		var focus_pos: Vector2 = _get_platform_mark_camera_focus(FERNANDO_MARK_WORLD_POSITION, FERNANDO_MARK_CAMERA_ZOOM)
		await _tween_girl_power_camera(focus_pos, FERNANDO_MARK_CAMERA_ZOOM, 0.55)

	var mark: FernandoTemporalMark = FernandoTemporalMarkClass.new()
	mark.name = "FernandoTemporalMark"
	mark.global_position = FERNANDO_MARK_WORLD_POSITION
	add_child(mark)
	await mark.play_manifestation(self, camera)

	# Retoma o diálogo mantendo a Marca de Fernando e o cenário escurecido até o fim.
	dialogue_layer.visible = true
	_story_dialogue_active = true
	for index: int in range(1, texts.size()):
		var speaker_name: String = str(speakers[index]) if index < speakers.size() else "GUILHERME"
		await _play_story_dialogue_line(tree, speaker_name, str(texts[index]), portrait_rect, speaker_label, dialogue_label, continue_label)

	_story_dialogue_active = false
	if is_instance_valid(dialogue_layer):
		dialogue_layer.queue_free()

	# Ao fim do diálogo, estabiliza a iluminação e desaparece a marca.
	if is_instance_valid(mark):
		await mark.fade_out_and_cleanup()
		mark.queue_free()

	if camera != null:
		await _tween_girl_power_camera(cam_orig_pos, cam_orig_zoom, 0.50)
		camera.position_smoothing_enabled = cam_smoothing

	tree.paused = was_paused


func _play_story_dialogue_line(tree: SceneTree, speaker_name: String, line_text: String, portrait_rect: TextureRect, speaker_label: Label, dialogue_label: Label, continue_label: Label) -> void:
	if speaker_label != null:
		speaker_label.text = speaker_name
	if portrait_rect != null:
		var portrait_key: String = speaker_name.strip_edges().to_upper()
		var portrait_path: String = str(SPEAKER_PORTRAIT_PATHS.get(portrait_key, "res://assets/ui/hud/portraits/portrait_guilherme.png"))
		if ResourceLoader.exists(portrait_path):
			portrait_rect.texture = load(portrait_path) as Texture2D

	if dialogue_label == null:
		return

	if continue_label != null:
		continue_label.visible = false
	dialogue_label.text = line_text
	dialogue_label.visible_characters = 0
	_story_advance_requested = false

	var total_chars: int = line_text.length()
	var cps: float = StandardDialogueBoxClass.TYPEWRITER_SPEED_CPS
	var start_ms: int = Time.get_ticks_msec()
	var prev_confirm_down: bool = _is_story_confirm_pressed()

	while dialogue_label.visible_characters < total_chars:
		var confirm_down: bool = _is_story_confirm_pressed()
		var just_confirmed: bool = confirm_down and not prev_confirm_down
		prev_confirm_down = confirm_down
		if _story_advance_requested or just_confirmed:
			_story_advance_requested = false
			dialogue_label.visible_characters = -1
			break
		await tree.process_frame
		var elapsed_sec: float = float(Time.get_ticks_msec() - start_ms) / 1000.0
		dialogue_label.visible_characters = mini(total_chars, int(elapsed_sec * cps))

	dialogue_label.visible_characters = -1
	_story_advance_requested = false
	if continue_label != null:
		continue_label.visible = true

	# Aguarda 1 frame e solta qualquer tecla residual antes de esperar a confirmação do próximo quadro.
	await tree.process_frame
	prev_confirm_down = _is_story_confirm_pressed()
	_story_advance_requested = false

	# Aguarda o jogador confirmar para passar o quadro (padrão StandardDialogueBox).
	while true:
		var confirm_down: bool = _is_story_confirm_pressed()
		var just_confirmed: bool = confirm_down and not prev_confirm_down
		prev_confirm_down = confirm_down
		if _story_advance_requested or just_confirmed:
			break
		await tree.process_frame
	_story_advance_requested = false


func _is_story_confirm_pressed() -> bool:
	return (
		Input.is_key_pressed(KEY_ENTER)
		or Input.is_key_pressed(KEY_KP_ENTER)
		or Input.is_key_pressed(KEY_SPACE)
		or Input.is_action_pressed(&"ui_accept")
		or Input.is_action_pressed(&"attack")
		or Input.is_action_pressed(&"attack_punch")
		or Input.is_action_pressed(&"jump")
	)


func _get_platform_mark_camera_focus(world_point: Vector2, target_zoom: Vector2) -> Vector2:
	var map_size: Vector2 = Vector2(2048.0, 704.0)
	var far_background: Sprite2D = get_node_or_null("Background/Far") as Sprite2D
	if far_background != null and far_background.texture != null:
		map_size = far_background.texture.get_size()
	var viewport_half_size: Vector2 = get_viewport_rect().size * 0.5 / target_zoom
	var min_x: float = viewport_half_size.x
	var max_x: float = maxf(min_x, map_size.x - viewport_half_size.x)
	# Desloca o foco verticalmente para baixo para que a marca no piso fique acima da caixa de diálogo.
	var focus_y: float = world_point.y + 15.0
	return Vector2(clampf(world_point.x, min_x, max_x), focus_y)


func _save_player_progression_for_map11() -> void:
	var session: Node = _get_game_session()
	var active_player: PlayerController = get_player()
	if session == null or active_player == null:
		return
	if "current_continues" in session and "current_continues" in active_player:
		session.current_continues = active_player.current_continues
	var current_health: float = active_player.health_component.current_health if active_player.health_component != null else 100.0
	var current_special: float = active_player.current_special if "current_special" in active_player else 0.0
	if session.has_method("save_player_progression"):
		session.save_player_progression(map_group, current_health, current_special)


func _run_map10_boarding_cinematic() -> void:
	var tree: SceneTree = get_tree()
	if tree == null:
		return

	var active_player: PlayerController = get_player()
	if active_player != null and is_instance_valid(active_player):
		active_player.set_qte_locked(true)
		active_player.set_cutscene_walk_override(true)
		active_player.velocity = Vector2.ZERO
		active_player.facing_direction = 1.0
		if active_player.visual_root != null:
			active_player.visual_root.scale.x = absf(active_player.visual_root.scale.x)
		if active_player.anim_sprite != null and active_player.anim_sprite.sprite_frames != null and active_player.anim_sprite.sprite_frames.has_animation("idle"):
			active_player.anim_sprite.play("idle")

	_create_boarding_fade_layer()
	_create_boarding_train()
	await tree.create_timer(0.45).timeout

	if _boarding_train != null and is_instance_valid(_boarding_train):
		var arrival_tween: Tween = create_tween()
		arrival_tween.set_trans(Tween.TRANS_CUBIC)
		arrival_tween.set_ease(Tween.EASE_OUT)
		arrival_tween.tween_property(_boarding_train, "position", TRAIN_STOP_POSITION, BOARDING_ARRIVAL_DURATION)
		await arrival_tween.finished

	_create_train_open_door_overlay()
	if _boarding_open_door != null and is_instance_valid(_boarding_open_door):
		var door_open_tween: Tween = create_tween()
		door_open_tween.tween_property(_boarding_open_door, "scale:x", 1.0, 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		door_open_tween.parallel().tween_property(_boarding_open_door, "modulate:a", 1.0, 0.20)
		await door_open_tween.finished

	if active_player != null and is_instance_valid(active_player):
		await _board_selected_player(active_player)

	await tree.create_timer(0.22).timeout
	if _boarding_open_door != null and is_instance_valid(_boarding_open_door):
		var door_close_tween: Tween = create_tween()
		door_close_tween.tween_property(_boarding_open_door, "scale:x", 0.05, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		door_close_tween.parallel().tween_property(_boarding_open_door, "modulate:a", 0.0, 0.28)
		await door_close_tween.finished

	await _depart_and_load_map11()


func _load_boarding_visual_assets() -> void:
	_train_carriage_texture = null
	_train_open_door_texture = null
	if ResourceLoader.exists(TRAIN_CARRIAGE_TEXTURE_PATH):
		_train_carriage_texture = load(TRAIN_CARRIAGE_TEXTURE_PATH) as Texture2D
	if ResourceLoader.exists(TRAIN_OPEN_DOOR_TEXTURE_PATH):
		_train_open_door_texture = load(TRAIN_OPEN_DOOR_TEXTURE_PATH) as Texture2D
	if _train_carriage_texture == null:
		push_warning("Map10: asset da carroceria ausente; transição seguirá em fade sem trem animado.")
	if _train_open_door_texture == null:
		push_warning("Map10: asset da porta aberta ausente; embarque seguirá sem detalhe visual de abertura.")


func _create_boarding_train() -> void:
	var background: Node2D = get_node_or_null("Background") as Node2D
	if background == null:
		push_error("Map10: nó Background ausente; embarque seguirá pelo fallback de fade.")
		return
	if _train_carriage_texture == null:
		return

	_boarding_train = Sprite2D.new()
	_boarding_train.name = "BoardingTrainCarriage"
	_boarding_train.texture = _train_carriage_texture
	_boarding_train.centered = false
	_boarding_train.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_boarding_train.position = TRAIN_START_POSITION
	_boarding_train.z_index = 1
	_boarding_train.modulate = Color.WHITE
	background.add_child(_boarding_train)


func _create_train_open_door_overlay() -> void:
	if _boarding_train == null or not is_instance_valid(_boarding_train) or _train_open_door_texture == null:
		return
	var background: Node2D = get_node_or_null("Background") as Node2D
	if background == null:
		return

	_boarding_open_door = Sprite2D.new()
	_boarding_open_door.name = "BoardingTrainOpenDoor"
	_boarding_open_door.texture = _train_open_door_texture
	_boarding_open_door.centered = true
	_boarding_open_door.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_boarding_open_door.position = TRAIN_STOP_POSITION + TRAIN_DOOR_LOCAL_CENTER
	_boarding_open_door.scale = Vector2(0.05, 1.45)
	_boarding_open_door.z_index = 2
	_boarding_open_door.modulate = Color(1.0, 1.0, 1.0, 0.0)
	background.add_child(_boarding_open_door)


func _board_selected_player(active_player: PlayerController) -> void:
	if active_player == null or not is_instance_valid(active_player):
		return

	var current_position: Vector2 = active_player.global_position
	var target_position: Vector2 = Vector2(BOARDING_TARGET_X, current_position.y)
	var walk_distance: float = absf(target_position.x - current_position.x)
	var walk_speed: float = maxf(active_player.speed_x, 1.0)
	var walk_duration: float = clampf(walk_distance / walk_speed, BOARDING_WALK_MIN_DURATION, BOARDING_WALK_MAX_DURATION)

	active_player.facing_direction = 1.0 if target_position.x >= current_position.x else -1.0
	if active_player.visual_root != null:
		active_player.visual_root.scale.x = absf(active_player.visual_root.scale.x) * active_player.facing_direction
	if active_player.anim_sprite != null and active_player.anim_sprite.sprite_frames != null and active_player.anim_sprite.sprite_frames.has_animation("walk"):
		active_player.anim_sprite.play("walk")

	var boarding_tween: Tween = create_tween()
	boarding_tween.set_trans(Tween.TRANS_QUAD)
	boarding_tween.set_ease(Tween.EASE_IN_OUT)
	boarding_tween.tween_property(active_player, "global_position", target_position, walk_duration)
	await boarding_tween.finished

	if active_player.anim_sprite != null and active_player.anim_sprite.sprite_frames != null and active_player.anim_sprite.sprite_frames.has_animation("idle"):
		active_player.anim_sprite.play("idle")
	if active_player.visual_root != null:
		var enter_tween: Tween = create_tween()
		enter_tween.tween_property(active_player.visual_root, "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.32)
		await enter_tween.finished
	active_player.set_cutscene_walk_override(false)
	active_player.visible = false


func _create_boarding_fade_layer() -> void:
	_boarding_fade_layer = CanvasLayer.new()
	_boarding_fade_layer.name = "Map10BoardingFade"
	_boarding_fade_layer.layer = 100
	add_child(_boarding_fade_layer)

	_boarding_fade = ColorRect.new()
	_boarding_fade.name = "Fade"
	_boarding_fade.color = Color.BLACK
	_boarding_fade.modulate.a = 0.0
	_boarding_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	_boarding_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_boarding_fade_layer.add_child(_boarding_fade)


func _depart_and_load_map11() -> void:
	if _boarding_fade == null or not is_instance_valid(_boarding_fade):
		_create_boarding_fade_layer()

	var departure_tween: Tween = null
	if _boarding_train != null and is_instance_valid(_boarding_train):
		departure_tween = create_tween()
		departure_tween.set_trans(Tween.TRANS_CUBIC)
		departure_tween.set_ease(Tween.EASE_IN)
		departure_tween.tween_property(_boarding_train, "position", Vector2(-1550.0, TRAIN_STOP_POSITION.y), 1.75)

	var fade_tween: Tween = create_tween()
	fade_tween.tween_property(_boarding_fade, "modulate:a", 1.0, BOARDING_FADE_DURATION)
	await fade_tween.finished
	if departure_tween != null:
		await departure_tween.finished

	_release_cinematic_actions()
	_boarding_input_locked = false

	var destination_scene: PackedScene = load(MAP11_SCENE_PATH) as PackedScene
	if destination_scene == null:
		push_error("Map10: não foi possível carregar Map11; retorno seguro ao menu de mapas.")
		_safe_change_scene("res://scenes/ui/map_menu.tscn")
		return

	var change_error: Error = get_tree().change_scene_to_packed(destination_scene)
	if change_error != OK:
		printerr("Map10: falha ao abrir Map11 (%d); retorno ao menu de mapas." % change_error)
		_safe_change_scene("res://scenes/ui/map_menu.tscn")


func _release_cinematic_actions() -> void:
	var actions_to_release: Array[StringName] = [
		&"move_left", &"move_right", &"move_up", &"move_down",
		&"ui_left", &"ui_right", &"ui_up", &"ui_down",
		&"attack", &"attack_punch", &"attack_special", &"special",
		&"attack_aerial", &"jump", &"guard", &"restart", &"pause",
		&"ui_accept", &"ui_cancel", &"ui_select"
	]
	for action: StringName in actions_to_release:
		if InputMap.has_action(action):
			Input.action_release(action)
