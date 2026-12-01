extends BaseLevel

## Map 11 — Interior do Metrô (Estágio 3, Fase 3-3).
## Interlúdio jogável de deslocamento: apenas o protagonista selecionado entra
## no vagão. O combate e a saída herdados do mapa-base são removidos até a
## definição autoral do próximo encontro da campanha.

const ARRIVAL_FADE_DURATION: float = 0.68

var _arrival_input_locked: bool = true
var _arrival_fade_layer: CanvasLayer = null
var _arrival_fade: ColorRect = null


func _ready() -> void:
	stage_number = 3
	section_number = 3
	map_index = 11
	map_group = "fase3"
	map_name = "Estágio 03 - Interior do Metrô"
	next_map_scene_path = ""
	victory_scene_path = "res://scenes/ui/map_menu.tscn"
	is_final_map = false
	reinforcement_waves_enabled = false

	_remove_inherited_enemies()
	_remove_inherited_props()
	_remove_inherited_combat_exit()
	_remove_inherited_spawn_helpers()

	super._ready()

	if hud != null and hud.has_method("set_level"):
		hud.set_level(map_index)
	if hud != null and hud.label_level_name != null:
		hud.label_level_name.text = "FASE 3-3 · ESTAÇÃO VILA PRUDENTE — INTERIOR DO VAGÃO"

	if player != null and is_instance_valid(player):
		player.enable_manual_bounds = true
		player.walkable_bounds = Rect2(Vector2(90.0, 515.0), Vector2(1868.0, 175.0))
		player.velocity = Vector2.ZERO
		player.set_qte_locked(true)
		if player.anim_sprite != null and player.anim_sprite.sprite_frames != null and player.anim_sprite.sprite_frames.has_animation("idle"):
			player.anim_sprite.play("idle")

	if siga_indicator != null:
		siga_indicator.deactivate()
		siga_indicator.visible = false

	_play_arrival_fade_in()


func _input(_event: InputEvent) -> void:
	if not _arrival_input_locked:
		return
	var viewport: Viewport = get_viewport()
	if viewport != null:
		viewport.set_input_as_handled()


func _remove_inherited_enemies() -> void:
	var enemies_root: Node = get_node_or_null("World/Actors/Enemies")
	if enemies_root == null:
		return

	for enemy: Node in enemies_root.get_children().duplicate():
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

	# Os itens de plataforma do Map9 (lixeira, guarda-chuva e extintor) não
	# pertencem ao interior do vagão; o cenário do Map11 já contém seus próprios
	# assentos, barras e portas como parte do background oficial do mapa.
	for prop_container: Node in props_root.get_children().duplicate():
		for prop: Node in prop_container.get_children().duplicate():
			prop.remove_from_group("interactables")
			prop.remove_from_group("damageable")
			prop.set_process(false)
			prop.set_physics_process(false)
			prop_container.remove_child(prop)
			prop.free()


func _remove_inherited_spawn_helpers() -> void:
	var spawn_director_node: Node = get_node_or_null("SpawnDirector")
	if spawn_director_node != null:
		spawn_director_node.set_process(false)
		spawn_director_node.set_physics_process(false)
		remove_child(spawn_director_node)
		spawn_director_node.free()
	spawn_director = null

	var spawn_points_node: Node = get_node_or_null("SpawnPoints")
	if spawn_points_node != null:
		remove_child(spawn_points_node)
		spawn_points_node.free()

	var navigation_region: Node = get_node_or_null("NavigationRegion2D")
	if navigation_region != null:
		remove_child(navigation_region)
		navigation_region.free()


func _remove_inherited_combat_exit() -> void:
	if exit_area != null and is_instance_valid(exit_area):
		exit_area.monitoring = false
		exit_area.monitorable = false
		var exit_parent: Node = exit_area.get_parent()
		if exit_parent != null:
			exit_parent.remove_child(exit_area)
		exit_area.free()
	exit_area = null

	# Este mapa é um trecho de deslocamento, sem encontro; não deixa um diretor
	# vazio habilitar saída ou estado de vitória de forma prematura.
	if combat_director != null and is_instance_valid(combat_director):
		combat_director.set_process(false)
		combat_director.set_physics_process(false)
		var director_parent: Node = combat_director.get_parent()
		if director_parent != null:
			director_parent.remove_child(combat_director)
		combat_director.free()
	combat_director = null


func _on_encounter_cleared() -> void:
	# Map11 não conclui encontro nem apresenta rota de saída: o vagão é uma
	# transição de campanha, não um mapa de combate independente.
	if siga_indicator != null:
		siga_indicator.deactivate()
		siga_indicator.visible = false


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
