extends BaseLevel

## Map 10 — Estação Vila Prudente: A Plataforma (Estágio 3, Fase 3-2).
## Substitui somente os pregadores herdados do Map 9 e apresenta as Girl Power
## após a sequência narrativa, antes de liberar o controle do jogador.

const PLATFORM_SEQUENCE_PATH: String = "res://resources/story/story_phase3_2_platform.tres"
const PLATFORM_DIRECTOR_PATH: String = "res://scenes/ui/narrative_director_stage3_platform.tscn"
const PLATFORM_NAV_POLYGON: NavigationPolygon = preload("res://scenes/levels/map_10_navpoly.tres")
const GIRL_POWER_ENEMY_SCENE: PackedScene = preload("res://scenes/actors/enemies/girl_power_enemy.tscn")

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


func _ready() -> void:
	stage_number = 3
	section_number = 2
	map_index = 10
	map_group = "fase3"
	map_name = "Estágio 03 - A Plataforma"
	next_map_scene_path = ""
	victory_scene_path = "res://scenes/ui/map_menu.tscn"

	# Uma única onda de três reforços, acionada quando restar uma inimiga inicial.
	reinforcement_waves_enabled = true
	reinforcement_enemy_scene = GIRL_POWER_ENEMY_SCENE
	reinforcement_enemy_scenes.clear()
	reinforcement_trigger_enemy_count = 1
	reinforcement_delay_seconds = 2.8
	reinforcement_count = 3
	reinforcement_archetypes = [2, 3, 1] # Tank, Flanker e Aggressor.

	_remove_inherited_stage3_enemies()

	var navigation_region: NavigationRegion2D = get_node_or_null("NavigationRegion2D") as NavigationRegion2D
	if navigation_region != null:
		navigation_region.navigation_polygon = PLATFORM_NAV_POLYGON

	super._ready()

	if hud != null and hud.label_level_name != null:
		hud.label_level_name.text = "FASE 3-2 · ESTAÇÃO VILA PRUDENTE — A PLATAFORMA"

	_start_platform_narrative()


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


func _start_platform_narrative() -> void:
	if Engine.is_editor_hint() or _opening_flow_pending:
		return
	if not ResourceLoader.exists(PLATFORM_SEQUENCE_PATH) or not ResourceLoader.exists(PLATFORM_DIRECTOR_PATH):
		push_error("Map10: sequência ou diretor narrativo da Plataforma não encontrado.")
		return

	var director_scene: PackedScene = load(PLATFORM_DIRECTOR_PATH) as PackedScene
	if director_scene == null:
		push_error("Map10: falha ao carregar o diretor narrativo da Plataforma.")
		return

	var director: NarrativeDirector = director_scene.instantiate() as NarrativeDirector
	if director == null:
		push_error("Map10: diretor narrativo incompatível.")
		return

	_opening_flow_pending = true
	var tree: SceneTree = get_tree()
	_opening_tree_was_paused = tree.paused
	tree.paused = true

	director.name = "Stage3PlatformNarrativeDirector"
	director.process_mode = Node.PROCESS_MODE_ALWAYS
	director.sequence_completed.connect(_on_platform_narrative_finished, CONNECT_ONE_SHOT)
	director.sequence_skipped.connect(_on_platform_narrative_finished, CONNECT_ONE_SHOT)
	add_child(director)
	director.play_sequence_from_path(PLATFORM_SEQUENCE_PATH)


func _on_platform_narrative_finished(_sequence_id: String = "") -> void:
	if not _opening_flow_pending:
		return
	_opening_flow_pending = false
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
	var actions_to_release: Array[StringName] = [
		&"ui_accept", &"ui_cancel", &"ui_select", &"restart", &"pause"
	]
	for action: StringName in actions_to_release:
		if InputMap.has_action(action) and Input.is_action_pressed(action):
			Input.action_release(action)
