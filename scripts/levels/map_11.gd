extends BaseLevel

## Map 11 — Interior do Metrô (Estágio 3, Fase 3-3 — Último mapa do Estágio 3).
## Confronto dinâmico no vagão em movimento contra 2x GirlPower2 + 1x GirlPower,
## com onda de respawn idêntica (2x GirlPower2 + 1x GirlPower), áudio exclusivo ai_pai.mp3
## e diálogo final da pista "Reencontro" via StandardDialogueBox.

const ARRIVAL_FADE_DURATION: float = 0.68
const EXIT_FADE_DURATION: float = 0.75

const GIRL_POWER_ENEMY_SCENE: PackedScene = preload("res://scenes/actors/enemies/girl_power_enemy.tscn")
const GIRL_POWER2_ENEMY_SCENE: PackedScene = preload("res://scenes/actors/enemies/girl_power2_enemy.tscn")
const StandardDialogueBoxClass = preload("res://scripts/ui/standard_dialogue_box.gd")

const WAGON_WALKABLE_MIN_X: float = 90.0
const WAGON_WALKABLE_MAX_X: float = 1958.0
const WAGON_WALKABLE_MIN_Y: float = 515.0
const WAGON_WALKABLE_MAX_Y: float = 688.0

const SPEAKER_PORTRAIT_PATHS: Dictionary = {
	"ALESSANDRO": "res://assets/ui/hud/portraits/portrait_alessandro.png",
	"GUILHERME": "res://assets/ui/hud/portraits/portrait_guilherme.png",
	"GABRIEL": "res://assets/ui/hud/portraits/portrait_gabriel.png",
	"JULIANA": "res://assets/ui/hud/portraits/portrait_juliana.png",
	"ANDRÉ": "res://assets/ui/hud/portraits/portrait_andre.png",
	"ANDRE": "res://assets/ui/hud/portraits/portrait_andre.png",
}

const FINAL_REENCONTRO_DIALOGUE: Array[Dictionary] = [
	{"speaker": "ALESSANDRO", "text": "Reencontro..."},
	{"speaker": "GUILHERME", "text": "Foi essa a palavra que você usou quando contou o que aconteceu com Fernando."},
	{"speaker": "ALESSANDRO", "text": "Era o que eu e Fernando precisávamos resolver antes do Reencontro."},
	{"speaker": "GABRIEL", "text": "Então esse nome não apareceu por acaso."},
	{"speaker": "JULIANA", "text": "Ainda não sabemos o que significa. Mas agora temos uma pista."},
	{"speaker": "ANDRÉ", "text": "Pelo menos temos uma pergunta nova para responder."},
	{"speaker": "GUILHERME", "text": "Vamos descobrir o que era esse Reencontro, porque a princípio não foi o que marcamos dias atrás."},
]

var _arrival_input_locked: bool = true
var _arrival_fade_layer: CanvasLayer = null
var _arrival_fade: ColorRect = null
var _final_dialogue_started: bool = false
var _story_dialogue_active: bool = false
var _story_advance_requested: bool = false


func _ready() -> void:
	stage_number = 3
	section_number = 3
	map_index = 11
	map_group = "fase3"
	map_name = "Estágio 03 - Interior do Metrô"
	next_map_scene_path = ""
	victory_scene_path = "res://scenes/ui/map_menu.tscn"
	is_final_map = true

	# Respawn espelhado da formação inicial: 2 GirlPower2 + 1 GirlPower.
	reinforcement_waves_enabled = true
	reinforcement_enemy_scene = GIRL_POWER2_ENEMY_SCENE
	reinforcement_enemy_scenes = [
		GIRL_POWER2_ENEMY_SCENE,
		GIRL_POWER2_ENEMY_SCENE,
		GIRL_POWER_ENEMY_SCENE,
	]
	reinforcement_trigger_enemy_count = 1
	reinforcement_delay_seconds = 2.4
	reinforcement_count = 3
	reinforcement_archetypes = [1, 2, 3]

	_remove_inherited_preachers()
	_remove_inherited_props()
	_remove_inherited_exit_area()
	_configure_wagon_navigation()

	super._ready()

	if hud != null and hud.has_method("set_level"):
		hud.set_level(map_index)
	if hud != null and hud.label_level_name != null:
		hud.label_level_name.text = "FASE 3-3 · ESTAÇÃO VILA PRUDENTE — INTERIOR DO VAGÃO"

	if player != null and is_instance_valid(player):
		player.enable_manual_bounds = true
		player.walkable_bounds = Rect2(
			Vector2(WAGON_WALKABLE_MIN_X, WAGON_WALKABLE_MIN_Y),
			Vector2(WAGON_WALKABLE_MAX_X - WAGON_WALKABLE_MIN_X, WAGON_WALKABLE_MAX_Y - WAGON_WALKABLE_MIN_Y)
		)
		player.velocity = Vector2.ZERO
		player.set_qte_locked(true)
		if player.anim_sprite != null and player.anim_sprite.sprite_frames != null and player.anim_sprite.sprite_frames.has_animation("idle"):
			player.anim_sprite.play("idle")

	if siga_indicator != null:
		siga_indicator.deactivate()
		siga_indicator.visible = false

	_play_arrival_fade_in()


func _physics_process(_delta: float) -> void:
	# Mantém todas as inimigas (iniciais e respawn) dentro da faixa caminhável do vagão.
	var enemies_root: Node = get_node_or_null("World/Actors/Enemies")
	if enemies_root == null:
		return
	for enemy: Node in enemies_root.get_children():
		if enemy is CharacterBody2D and is_instance_valid(enemy):
			var body: CharacterBody2D = enemy as CharacterBody2D
			body.global_position.x = clampf(body.global_position.x, WAGON_WALKABLE_MIN_X, WAGON_WALKABLE_MAX_X)
			body.global_position.y = clampf(body.global_position.y, WAGON_WALKABLE_MIN_Y, WAGON_WALKABLE_MAX_Y)


func _input(_event: InputEvent) -> void:
	if not _arrival_input_locked and not _final_dialogue_started:
		return
	var viewport: Viewport = get_viewport()
	if viewport != null:
		viewport.set_input_as_handled()


func _remove_inherited_preachers() -> void:
	var enemies_root: Node = get_node_or_null("World/Actors/Enemies")
	if enemies_root == null:
		return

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


func _remove_inherited_props() -> void:
	var props_root: Node = get_node_or_null("World/Props")
	if props_root == null:
		return

	for prop_container: Node in props_root.get_children().duplicate():
		for prop: Node in prop_container.get_children().duplicate():
			prop.remove_from_group("interactables")
			prop.remove_from_group("damageable")
			prop.set_process(false)
			prop.set_physics_process(false)
			prop_container.remove_child(prop)
			prop.free()


func _remove_inherited_exit_area() -> void:
	if exit_area != null and is_instance_valid(exit_area):
		exit_area.monitoring = false
		exit_area.monitorable = false
		var exit_parent: Node = exit_area.get_parent()
		if exit_parent != null:
			exit_parent.remove_child(exit_area)
		exit_area.free()
	exit_area = null


func _configure_wagon_navigation() -> void:
	var navigation_region: NavigationRegion2D = get_node_or_null("NavigationRegion2D") as NavigationRegion2D
	if navigation_region == null:
		return
	var nav_poly := NavigationPolygon.new()
	nav_poly.vertices = PackedVector2Array([
		Vector2(WAGON_WALKABLE_MIN_X, WAGON_WALKABLE_MIN_Y),
		Vector2(WAGON_WALKABLE_MAX_X, WAGON_WALKABLE_MIN_Y),
		Vector2(WAGON_WALKABLE_MAX_X, WAGON_WALKABLE_MAX_Y),
		Vector2(WAGON_WALKABLE_MIN_X, WAGON_WALKABLE_MAX_Y),
	])
	nav_poly.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	navigation_region.navigation_polygon = nav_poly


func _on_encounter_cleared() -> void:
	if _final_dialogue_started or _transitioning:
		return
	if combat_director != null and combat_director.pending_spawns_count > 0:
		return
	if combat_director != null and not combat_director.alive_enemies.is_empty():
		return

	_final_dialogue_started = true
	_transitioning = true
	if siga_indicator != null:
		siga_indicator.deactivate()
		siga_indicator.visible = false

	_run_final_reencontro_sequence()


func _run_final_reencontro_sequence() -> void:
	var tree: SceneTree = get_tree()
	if tree == null:
		return

	if player != null and is_instance_valid(player):
		player.set_qte_locked(true)
		player.velocity = Vector2.ZERO
		if player.anim_sprite != null and player.anim_sprite.sprite_frames != null and player.anim_sprite.sprite_frames.has_animation("idle"):
			player.anim_sprite.play("idle")

	# Delay após derrota da última inimiga para leitura limpa antes do diálogo.
	await tree.create_timer(1.25).timeout
	if not is_instance_valid(self):
		return

	var was_paused: bool = tree.paused
	tree.paused = true

	var dialogue_layer := CanvasLayer.new()
	dialogue_layer.name = "Map11ReencontroDialogueLayer"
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
	for entry: Dictionary in FINAL_REENCONTRO_DIALOGUE:
		var speaker_name: String = str(entry.get("speaker", "GUILHERME"))
		var line_text: String = str(entry.get("text", ""))
		await _play_dialogue_line(tree, speaker_name, line_text, portrait_rect, speaker_label, dialogue_label, continue_label)

	_story_dialogue_active = false
	_story_advance_requested = false
	if is_instance_valid(dialogue_layer):
		dialogue_layer.queue_free()

	tree.paused = was_paused
	await _finish_stage3_and_return_to_map()


func _play_dialogue_line(tree: SceneTree, speaker_name: String, line_text: String, portrait_rect: TextureRect, speaker_label: Label, dialogue_label: Label, continue_label: Label) -> void:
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
	var prev_confirm_down: bool = _is_dialogue_confirm_pressed()

	while dialogue_label.visible_characters < total_chars:
		var confirm_down: bool = _is_dialogue_confirm_pressed()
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

	await tree.process_frame
	prev_confirm_down = _is_dialogue_confirm_pressed()
	_story_advance_requested = false

	while true:
		var confirm_down: bool = _is_dialogue_confirm_pressed()
		var just_confirmed: bool = confirm_down and not prev_confirm_down
		prev_confirm_down = confirm_down
		if _story_advance_requested or just_confirmed:
			break
		await tree.process_frame
	_story_advance_requested = false


func _is_dialogue_confirm_pressed() -> bool:
	return (
		Input.is_key_pressed(KEY_ENTER)
		or Input.is_key_pressed(KEY_KP_ENTER)
		or Input.is_key_pressed(KEY_SPACE)
		or Input.is_action_pressed(&"ui_accept")
		or Input.is_action_pressed(&"attack")
		or Input.is_action_pressed(&"attack_punch")
		or Input.is_action_pressed(&"jump")
	)


func _finish_stage3_and_return_to_map() -> void:
	var fade_layer := CanvasLayer.new()
	fade_layer.name = "Map11ExitFade"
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
	fade_tween.tween_property(fade_rect, "modulate:a", 1.0, EXIT_FADE_DURATION)
	await fade_tween.finished

	_release_cinematic_actions()
	_safe_change_scene(victory_scene_path)


func _play_arrival_fade_in() -> void:
	_arrival_fade_layer = CanvasLayer.new()
	_arrival_fade_layer.name = "Map11ArrivalFade"
	_arrival_fade_layer.layer = 100
	add_child(_arrival_fade_layer)

	_arrival_fade = ColorRect.new()
	_arrival_fade.name = "Fade"
	_arrival_fade.color = Color.BLACK
	_arrival_fade.modulate.a = 1.0
	_arrival_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	_arrival_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_arrival_fade_layer.add_child(_arrival_fade)

	var fade_tween: Tween = create_tween()
	fade_tween.set_trans(Tween.TRANS_QUAD)
	fade_tween.set_ease(Tween.EASE_OUT)
	fade_tween.tween_property(_arrival_fade, "modulate:a", 0.0, ARRIVAL_FADE_DURATION)
	await fade_tween.finished

	_release_cinematic_actions()
	_arrival_input_locked = false
	if player != null and is_instance_valid(player):
		player.set_qte_locked(false)
	if _arrival_fade_layer != null and is_instance_valid(_arrival_fade_layer):
		_arrival_fade_layer.queue_free()
	_arrival_fade_layer = null
	_arrival_fade = null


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
