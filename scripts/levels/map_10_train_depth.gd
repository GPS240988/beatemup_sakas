extends "res://scripts/levels/map_10.gd"

## Corrige a profundidade visual do trem no Map 10 sem alterar o fluxo narrativo
## atualizado em map_10.gd. O carro permanece atrás do vidro da plataforma; os
## recortes do próprio background recompõem o vidro e a pilastra em primeiro plano.

const DEPTH_TRAIN_START_POSITION: Vector2 = Vector2(2260.0, 285.0)
const DEPTH_TRAIN_STOP_POSITION: Vector2 = Vector2(1150.0, 285.0)
const DEPTH_BOARDING_TARGET_X: float = 1626.5
const DEPTH_TRAIN_DOOR_LOCAL_CENTER: Vector2 = Vector2(476.5, 98.375)

const PLATFORM_GLASS_LEFT_REGION: Rect2 = Rect2(1040.0, 258.0, 240.0, 232.0)
const PLATFORM_PILLAR_REGION: Rect2 = Rect2(1280.0, 0.0, 160.0, 535.0)
const PLATFORM_GLASS_RIGHT_REGION: Rect2 = Rect2(1440.0, 258.0, 608.0, 232.0)
const PLATFORM_GLASS_ALPHA: float = 0.42
const PLATFORM_SCREEN_DOOR_LEFT_REGION: Rect2i = Rect2i(1557, 258, 70, 232)
const PLATFORM_SCREEN_DOOR_RIGHT_REGION: Rect2i = Rect2i(1627, 258, 70, 232)
const PLATFORM_SCREEN_DOOR_OPEN_OFFSET: float = 70.0
const PLATFORM_SCREEN_DOOR_OPEN_DURATION: float = 0.38
const PLATFORM_SCREEN_DOOR_CLOSE_DURATION: float = 0.28

const MAP10_GIRL_POWER_HURT_SFX_PATH: String = "res://assets/audio/sfx/ai_pai.mp3"

var _platform_screen_door_left: Sprite2D = null
var _platform_screen_door_right: Sprite2D = null
var _platform_screen_door_left_closed_x: float = 0.0
var _platform_screen_door_right_closed_x: float = 0.0


func _ready() -> void:
	_apply_map10_girl_power_voice_profile()
	super._ready()


func _apply_map10_girl_power_voice_profile() -> void:
	var enemies_root: Node = get_node_or_null("World/Actors/Enemies")
	if enemies_root == null:
		return

	# O arquivo ai_pai.mp3 pertence à cópia local informada pelo usuário e não
	# está versionado no snapshot remoto consultado. Sem ele, mantém o áudio dos
	# pregadores, que é o fallback canônico de GirlPowerEnemy.
	if not ResourceLoader.exists(MAP10_GIRL_POWER_HURT_SFX_PATH):
		push_warning("Map10: ai_pai.mp3 não encontrado; Girl Power usará o áudio dos pregadores.")
		return

	for enemy: Node in enemies_root.get_children():
		if enemy == null or not is_instance_valid(enemy):
			continue
		var enemy_script: Script = enemy.get_script() as Script
		if enemy_script == null or not enemy_script.resource_path.ends_with("/girl_power_enemy.gd"):
			continue
		if "hurt_sfx_path" in enemy:
			enemy.set("hurt_sfx_path", MAP10_GIRL_POWER_HURT_SFX_PATH)


func _create_boarding_train() -> void:
	# Reutiliza o carregamento e a criação oficiais do Map 10; só corrige a
	# posição inicial para que a chegada ocorra na faixa dos trilhos.
	super._create_boarding_train()
	if _boarding_train == null or not is_instance_valid(_boarding_train):
		return

	_boarding_train.position = DEPTH_TRAIN_START_POSITION
	_create_platform_screen_depth_overlay()


func _create_train_open_door_overlay() -> void:
	# O método-base cria o overlay usando o centro da porta do asset oficial.
	# Reposicionamos a porta para acompanhar o carro agora alinhado ao vidro.
	super._create_train_open_door_overlay()
	if _boarding_open_door == null or not is_instance_valid(_boarding_open_door):
		return

	_boarding_open_door.position = DEPTH_TRAIN_STOP_POSITION + DEPTH_TRAIN_DOOR_LOCAL_CENTER


func _run_map10_boarding_cinematic() -> void:
	# Mesma sequência obrigatória do Map 10 original, mas com o trem chegando e
	# partindo no mesmo Y. Isso evita o deslocamento diagonal para o piso do jogador.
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
		arrival_tween.tween_property(_boarding_train, "position", DEPTH_TRAIN_STOP_POSITION, BOARDING_ARRIVAL_DURATION)
		await arrival_tween.finished

	_create_train_open_door_overlay()
	if _boarding_open_door != null and is_instance_valid(_boarding_open_door):
		var door_open_tween: Tween = create_tween()
		door_open_tween.tween_property(_boarding_open_door, "scale:x", 1.0, 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		door_open_tween.parallel().tween_property(_boarding_open_door, "modulate:a", 1.0, 0.20)
		_append_platform_screen_door_motion(door_open_tween, true, PLATFORM_SCREEN_DOOR_OPEN_DURATION)
		await door_open_tween.finished

	await _run_andre_train_arrival_dialogue()

	if active_player != null and is_instance_valid(active_player):
		await _board_selected_player(active_player)

	await tree.create_timer(0.22).timeout
	if _boarding_open_door != null and is_instance_valid(_boarding_open_door):
		var door_close_tween: Tween = create_tween()
		door_close_tween.tween_property(_boarding_open_door, "scale:x", 0.05, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		door_close_tween.parallel().tween_property(_boarding_open_door, "modulate:a", 0.0, 0.28)
		_append_platform_screen_door_motion(door_close_tween, false, PLATFORM_SCREEN_DOOR_CLOSE_DURATION)
		await door_close_tween.finished

	await _depart_and_load_map11()


func _depart_and_load_map11() -> void:
	if _boarding_fade == null or not is_instance_valid(_boarding_fade):
		_create_boarding_fade_layer()

	var departure_tween: Tween = null
	if _boarding_train != null and is_instance_valid(_boarding_train):
		departure_tween = create_tween()
		departure_tween.set_trans(Tween.TRANS_CUBIC)
		departure_tween.set_ease(Tween.EASE_IN)
		departure_tween.tween_property(
			_boarding_train,
			"position",
			Vector2(-1550.0, DEPTH_TRAIN_STOP_POSITION.y),
			1.75
		)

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


func _board_selected_player(active_player: PlayerController) -> void:
	if active_player == null or not is_instance_valid(active_player):
		return

	# A porta escolhida fica no módulo envidraçado à direita da pilastra central.
	var current_position: Vector2 = active_player.global_position
	var target_position: Vector2 = Vector2(DEPTH_BOARDING_TARGET_X, current_position.y)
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


func _create_platform_screen_depth_overlay() -> void:
	if get_node_or_null("BoardingPlatformDepthOverlay") != null:
		return

	var far_background: Sprite2D = get_node_or_null("Background/Far") as Sprite2D
	if far_background == null or far_background.texture == null:
		push_warning("Map10: background indisponível para recompor o vidro da plataforma sobre o trem.")
		return

	var overlay_root := Node2D.new()
	overlay_root.name = "BoardingPlatformDepthOverlay"
	overlay_root.z_index = -7
	overlay_root.z_as_relative = false
	overlay_root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(overlay_root)

	# Recompõe o vidro fixo por cima do trem. No módulo alinhado ao embarque,
	# a imagem do par móvel é retirada deste recorte e reapresentada em dois
	# sprites independentes, para que o vidro deslize sem deixar uma cópia fechada.
	_add_background_region(overlay_root, far_background.texture, PLATFORM_GLASS_LEFT_REGION, PLATFORM_GLASS_ALPHA, "GlassLeft")
	var cutout_regions: Array[Rect2i] = [
		PLATFORM_SCREEN_DOOR_LEFT_REGION,
		PLATFORM_SCREEN_DOOR_RIGHT_REGION
	]
	var glass_right_added: bool = _add_background_region_with_cutouts(
		overlay_root,
		far_background.texture,
		PLATFORM_GLASS_RIGHT_REGION,
		PLATFORM_GLASS_ALPHA,
		"GlassRightWithDoorCutout",
		cutout_regions
	)
	if glass_right_added:
		_create_platform_screen_door_leaves(overlay_root, far_background.texture)
	else:
		# Fallback visual: mantém a camada anterior intacta caso o driver não
		# disponibilize ImageTexture.get_image() para recortar os painéis.
		_add_background_region(overlay_root, far_background.texture, PLATFORM_GLASS_RIGHT_REGION, PLATFORM_GLASS_ALPHA, "GlassRight")

	# A pilastra central continua opaca e sobre o trem, como no cenário original.
	_add_background_region(overlay_root, far_background.texture, PLATFORM_PILLAR_REGION, 1.0, "ForegroundPillar")


func _add_background_region_with_cutouts(
	parent: Node2D,
	texture: Texture2D,
	region: Rect2,
	alpha: float,
	node_name: StringName,
	cutouts: Array[Rect2i]
) -> bool:
	var source_image: Image = texture.get_image()
	if source_image == null or source_image.is_empty():
		return false
	source_image.convert(Image.FORMAT_RGBA8)

	var region_position := Vector2i(int(region.position.x), int(region.position.y))
	var region_size := Vector2i(int(region.size.x), int(region.size.y))
	var region_image: Image = source_image.get_region(Rect2i(region_position, region_size))
	if region_image == null or region_image.is_empty():
		return false

	for cutout: Rect2i in cutouts:
		var local_position := Vector2i(cutout.position.x - region_position.x, cutout.position.y - region_position.y)
		var left: int = maxi(0, local_position.x)
		var top: int = maxi(0, local_position.y)
		var right: int = mini(region_size.x, local_position.x + cutout.size.x)
		var bottom: int = mini(region_size.y, local_position.y + cutout.size.y)
		for y: int in range(top, bottom):
			for x: int in range(left, right):
				var pixel: Color = region_image.get_pixel(x, y)
				pixel.a = 0.0
				region_image.set_pixel(x, y, pixel)

	var region_sprite := Sprite2D.new()
	region_sprite.name = node_name
	region_sprite.texture = ImageTexture.create_from_image(region_image)
	region_sprite.centered = false
	region_sprite.position = region.position
	region_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	region_sprite.modulate = Color(1.0, 1.0, 1.0, clampf(alpha, 0.0, 1.0))
	parent.add_child(region_sprite)
	return true


func _create_platform_screen_door_leaves(parent: Node2D, texture: Texture2D) -> void:
	_platform_screen_door_left = _create_platform_screen_door_leaf(
		parent,
		texture,
		PLATFORM_SCREEN_DOOR_LEFT_REGION,
		"PlatformScreenDoorLeft"
	)
	_platform_screen_door_right = _create_platform_screen_door_leaf(
		parent,
		texture,
		PLATFORM_SCREEN_DOOR_RIGHT_REGION,
		"PlatformScreenDoorRight"
	)
	if _platform_screen_door_left != null:
		_platform_screen_door_left_closed_x = _platform_screen_door_left.position.x
	if _platform_screen_door_right != null:
		_platform_screen_door_right_closed_x = _platform_screen_door_right.position.x


func _create_platform_screen_door_leaf(
	parent: Node2D,
	texture: Texture2D,
	region: Rect2i,
	node_name: StringName
) -> Sprite2D:
	var leaf := Sprite2D.new()
	leaf.name = node_name
	leaf.texture = texture
	leaf.region_enabled = true
	leaf.region_rect = Rect2(region.position, region.size)
	leaf.centered = false
	leaf.position = region.position
	leaf.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	leaf.modulate = Color(1.0, 1.0, 1.0, PLATFORM_GLASS_ALPHA)
	leaf.z_index = 1
	parent.add_child(leaf)
	return leaf


func _get_platform_screen_door_target_positions(opening: bool) -> Dictionary:
	var offset: float = PLATFORM_SCREEN_DOOR_OPEN_OFFSET if opening else 0.0
	return {
		"left": _platform_screen_door_left_closed_x - offset,
		"right": _platform_screen_door_right_closed_x + offset
	}


func _append_platform_screen_door_motion(tween: Tween, opening: bool, duration: float) -> void:
	if (
		tween == null
		or _platform_screen_door_left == null
		or not is_instance_valid(_platform_screen_door_left)
		or _platform_screen_door_right == null
		or not is_instance_valid(_platform_screen_door_right)
	):
		return

	var targets: Dictionary = _get_platform_screen_door_target_positions(opening)
	var ease_type: Tween.EaseType = Tween.EASE_OUT if opening else Tween.EASE_IN
	tween.parallel().tween_property(
		_platform_screen_door_left,
		"position:x",
		float(targets["left"]),
		duration
	).set_trans(Tween.TRANS_CUBIC).set_ease(ease_type)
	tween.parallel().tween_property(
		_platform_screen_door_right,
		"position:x",
		float(targets["right"]),
		duration
	).set_trans(Tween.TRANS_CUBIC).set_ease(ease_type)


func _add_background_region(
	parent: Node2D,
	texture: Texture2D,
	region: Rect2,
	alpha: float,
	node_name: StringName
) -> void:
	var region_sprite := Sprite2D.new()
	region_sprite.name = node_name
	region_sprite.texture = texture
	region_sprite.region_enabled = true
	region_sprite.region_rect = region
	region_sprite.centered = false
	region_sprite.position = region.position
	region_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	region_sprite.modulate = Color(1.0, 1.0, 1.0, clampf(alpha, 0.0, 1.0))
	parent.add_child(region_sprite)
