extends RefCounted

## Cutscene curta executada antes da aproximação do trem no Map 10.
## Os atores são visuais temporários e os cacos usam uma camada física isolada.

const CombatFeedbackClass = preload("res://scripts/combat/combat_feedback.gd")

const ALESSANDRO_IDLE_PATH: String = "res://assets/sprites/characters/chefes/alessandro/sprite-frame-idle.webp"
const ALESSANDRO_KICK_FRAME_PATHS: Array[String] = [
	"res://assets/sprites/characters/chefes/alessandro/map10_kick/alessandro_kick_01.png",
	"res://assets/sprites/characters/chefes/alessandro/map10_kick/alessandro_kick_02.png",
	"res://assets/sprites/characters/chefes/alessandro/map10_kick/alessandro_kick_03.png",
	"res://assets/sprites/characters/chefes/alessandro/map10_kick/alessandro_kick_04.png",
	"res://assets/sprites/characters/chefes/alessandro/map10_kick/alessandro_kick_05.png",
	"res://assets/sprites/characters/chefes/alessandro/map10_kick/alessandro_kick_06.png",
	"res://assets/sprites/characters/chefes/alessandro/map10_kick/alessandro_kick_07.png",
	"res://assets/sprites/characters/chefes/alessandro/map10_kick/alessandro_kick_08.png"
]
const ALESSANDRO_KICK_SFX_PATH: String = "res://assets/audio/sfx/tomanobotao.mp3"

const WAITRESS_BEND_PATH: String = "res://assets/sprites/characters/npc/garconete/frames/bend_01.png"
const WAITRESS_REACTION_PATHS: Array[String] = [
	"res://assets/sprites/characters/npc/garconete/frames/react_03.png",
	"res://assets/sprites/characters/npc/garconete/frames/react_04.png"
]
const WAITRESS_FALL_SFX_PATH: String = "res://assets/audio/sfx/garconete_aiiin.wav"

# Área envidraçada da folha direita; as molduras e a folha vizinha permanecem intactas.
const PLATFORM_GLASS_PANE_REGION: Rect2i = Rect2i(1633, 266, 58, 216)
const PLATFORM_GLASS_SHATTERED_META: StringName = &"map10_platform_screen_door_shattered"
const GLASS_SHARD_COLLISION_LAYER: int = 1 << 5
const GLASS_SHARD_FLOOR_Y: float = 646.0
const GLASS_SHARD_FLOOR_LEFT_X: float = 1515.0
const GLASS_SHARD_FLOOR_RIGHT_X: float = 1740.0
const GLASS_HOLE_COLOR: Color = Color(0.025, 0.045, 0.065, 1.0)

const WAITRESS_FEET_Y: float = 530.0
const ALESSANDRO_X_OFFSET: float = -148.0
const ALESSANDRO_Y_DEPTH_OFFSET: float = 80.0
const WAITRESS_X_OFFSET: float = -18.0
const ALESSANDRO_IDLE_SCALE: Vector2 = Vector2(0.8, 0.8)
const ALESSANDRO_KICK_SCALE: Vector2 = Vector2(0.58, 0.58)
const WAITRESS_SCALE: Vector2 = Vector2(0.8, 0.8)
const ALESSANDRO_IDLE_CENTER_Y: float = -132.0
const ALESSANDRO_KICK_CENTER_Y: float = -130.0
const WAITRESS_SPRITE_CENTER_Y: float = -112.0
const KICK_CONTACT_FRAME: int = 4
const KICK_ANIMATION_SPEED: float = 12.0
const KICK_FRAME_DURATIONS: Array[float] = [0.85, 1.0, 1.0, 0.95, 1.45, 1.0, 1.0, 1.0]


static func play(map: Node2D, train_door_center: Vector2) -> void:
	if map == null or not map.is_inside_tree():
		return

	var tree: SceneTree = map.get_tree()
	var actors_root: Node2D = map.get_node_or_null("World/Actors/NPCs") as Node2D
	if tree == null or actors_root == null:
		push_error("Map10: não foi possível montar a cena de Alessandro e da garçonete; World/Actors/NPCs ausente.")
		return

	var alessandro_idle: Texture2D = _load_texture(ALESSANDRO_IDLE_PATH)
	var kick_textures: Array[Texture2D] = _load_kick_frames()
	var waitress_bend: Texture2D = _load_texture(WAITRESS_BEND_PATH)
	var waitress_reactions: Array[Texture2D] = []
	for reaction_path: String in WAITRESS_REACTION_PATHS:
		var reaction_texture: Texture2D = _load_texture(reaction_path)
		if reaction_texture != null:
			waitress_reactions.append(reaction_texture)

	if alessandro_idle == null or kick_textures.size() != ALESSANDRO_KICK_FRAME_PATHS.size() or waitress_bend == null or waitress_reactions.size() != WAITRESS_REACTION_PATHS.size():
		push_error("Map10: um ou mais sprites da cinemática de Alessandro/garçonete estão ausentes; embarque seguirá sem a ocorrência.")
		return

	await _focus_camera_on_incident(map, train_door_center)

	var alessandro_root := Node2D.new()
	alessandro_root.name = "Map10AlessandroKickActor"
	alessandro_root.position = Vector2(train_door_center.x + ALESSANDRO_X_OFFSET, WAITRESS_FEET_Y + ALESSANDRO_Y_DEPTH_OFFSET)
	actors_root.add_child(alessandro_root)

	var alessandro_idle_sprite := _make_actor_sprite(
		"AlessandroIdle",
		alessandro_idle,
		Vector2(0.0, ALESSANDRO_IDLE_CENTER_Y),
		ALESSANDRO_IDLE_SCALE
	)
	alessandro_root.add_child(alessandro_idle_sprite)

	var kick_sprite: AnimatedSprite2D = _make_kick_animation(kick_textures)
	kick_sprite.name = "AlessandroKickSequence"
	kick_sprite.position = Vector2(0.0, ALESSANDRO_KICK_CENTER_Y)
	kick_sprite.scale = ALESSANDRO_KICK_SCALE
	kick_sprite.visible = false
	alessandro_root.add_child(kick_sprite)

	var waitress_root := Node2D.new()
	waitress_root.name = "Map10GarconeteFlightActor"
	waitress_root.position = Vector2(train_door_center.x + WAITRESS_X_OFFSET, WAITRESS_FEET_Y)
	actors_root.add_child(waitress_root)

	var waitress_sprite := _make_actor_sprite(
		"GarconeteBend",
		waitress_bend,
		Vector2(0.0, WAITRESS_SPRITE_CENTER_Y),
		WAITRESS_SCALE
	)
	waitress_root.add_child(waitress_sprite)

	# A pausa estabelece a leitura espacial antes da preparação do chute.
	await tree.create_timer(0.28).timeout
	if not is_instance_valid(alessandro_root) or not is_instance_valid(waitress_root):
		return

	alessandro_idle_sprite.visible = false
	kick_sprite.visible = true
	kick_sprite.play(&"kick")
	await _wait_for_kick_contact_frame(kick_sprite)
	if not is_instance_valid(kick_sprite) or not is_instance_valid(waitress_root):
		return

	# O som coincide com o quadro de extensão máxima, quando a bota alcança a garçonete.
	var kick_sfx: AudioStreamPlayer = _play_sfx(map, ALESSANDRO_KICK_SFX_PATH)
	CombatFeedbackClass.trigger_screen_shake(map, 4.0, 0.16)
	var waitress_sfx: AudioStreamPlayer = _play_sfx(map, WAITRESS_FALL_SFX_PATH)
	await _run_waitress_flight(map, tree, waitress_root, waitress_sprite, waitress_reactions, train_door_center)

	if is_instance_valid(kick_sprite) and kick_sprite.is_playing():
		await kick_sprite.animation_finished
	if is_instance_valid(alessandro_root):
		alessandro_root.queue_free()
	if is_instance_valid(waitress_root):
		waitress_root.queue_free()

	# O som do impacto pode acabar durante o voo; aguarda apenas o restante do grito.
	if kick_sfx != null:
		await _wait_for_sfx(tree, kick_sfx)
	if waitress_sfx != null:
		await _wait_for_sfx(tree, waitress_sfx)


static func _run_waitress_flight(
	map: Node2D,
	tree: SceneTree,
	waitress_root: Node2D,
	waitress_sprite: Sprite2D,
	reactions: Array[Texture2D],
	train_door_center: Vector2
) -> void:
	if waitress_root == null or not is_instance_valid(waitress_root) or waitress_sprite == null or not is_instance_valid(waitress_sprite):
		return

	# Primeiro impulso: a garçonete é lançada para trás e para cima, em direção ao vidro.
	waitress_sprite.texture = reactions[0]
	var launch_tween: Tween = map.create_tween()
	launch_tween.set_trans(Tween.TRANS_CUBIC)
	launch_tween.set_ease(Tween.EASE_OUT)
	launch_tween.tween_property(
		waitress_root,
		"position",
		Vector2(train_door_center.x + 18.0, WAITRESS_FEET_Y - 78.0),
		0.20
	)
	launch_tween.parallel().tween_property(waitress_sprite, "rotation", 0.48, 0.20)
	await launch_tween.finished

	if not is_instance_valid(waitress_root) or not is_instance_valid(waitress_sprite):
		return

	# O segundo arco termina no plano do vidro, e o impacto dispara a quebra exatamente nesse ponto.
	# A colisão ocorre no centro do painel direito, não na emenda/moldura entre as portas.
	var impact_pane: Rect2i = PLATFORM_GLASS_PANE_REGION
	var glass_impact_position: Vector2 = Vector2(impact_pane.position) + Vector2(impact_pane.size) * 0.5
	glass_impact_position.y = 420.0
	var impact_tween: Tween = map.create_tween()
	impact_tween.set_trans(Tween.TRANS_CUBIC)
	impact_tween.set_ease(Tween.EASE_IN)
	impact_tween.tween_property(waitress_root, "position", glass_impact_position, 0.15)
	impact_tween.parallel().tween_property(waitress_sprite, "rotation", 1.18, 0.15)
	await impact_tween.finished

	if not is_instance_valid(waitress_root) or not is_instance_valid(waitress_sprite):
		return

	waitress_sprite.texture = reactions[1]
	_shatter_platform_screen_glass(map, glass_impact_position)
	CombatFeedbackClass.trigger_screen_shake(map, 6.0, 0.24)
	await tree.create_timer(0.045).timeout

	# Sem o vidro, o corpo atravessa a abertura e cai até a faixa dos trilhos.
	var track_fall_tween: Tween = map.create_tween()
	track_fall_tween.set_trans(Tween.TRANS_QUAD)
	track_fall_tween.set_ease(Tween.EASE_IN)
	track_fall_tween.tween_property(
		waitress_root,
		"position",
		Vector2(train_door_center.x + 24.0, 615.0),
		0.34
	)
	track_fall_tween.parallel().tween_property(waitress_sprite, "rotation", 2.05, 0.34)
	await track_fall_tween.finished

	if is_instance_valid(waitress_root):
		var disappear_tween: Tween = map.create_tween()
		disappear_tween.tween_property(waitress_root, "modulate:a", 0.0, 0.16)
		await disappear_tween.finished


static func _load_kick_frames() -> Array[Texture2D]:
	var textures: Array[Texture2D] = []
	for path: String in ALESSANDRO_KICK_FRAME_PATHS:
		var texture: Texture2D = _load_texture(path)
		if texture == null:
			return []
		textures.append(texture)
	return textures


static func _make_kick_animation(textures: Array[Texture2D]) -> AnimatedSprite2D:
	var sprite_frames := SpriteFrames.new()
	sprite_frames.add_animation(&"kick")
	sprite_frames.set_animation_speed(&"kick", KICK_ANIMATION_SPEED)
	sprite_frames.set_animation_loop(&"kick", false)
	for index: int in range(textures.size()):
		sprite_frames.add_frame(&"kick", textures[index], KICK_FRAME_DURATIONS[index])

	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = sprite_frames
	sprite.animation = &"kick"
	sprite.centered = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return sprite


static func _wait_for_kick_contact_frame(sprite: AnimatedSprite2D) -> void:
	while is_instance_valid(sprite) and sprite.is_playing() and sprite.frame < KICK_CONTACT_FRAME:
		await sprite.frame_changed


static func _load_texture(path: String) -> Texture2D:
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


static func _make_actor_sprite(
	sprite_name: String,
	texture: Texture2D,
	sprite_position: Vector2,
	sprite_scale: Vector2
) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = sprite_name
	sprite.texture = texture
	sprite.centered = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = sprite_position
	sprite.scale = sprite_scale
	return sprite


static func _play_sfx(map: Node, path: String) -> AudioStreamPlayer:
	if not ResourceLoader.exists(path):
		push_warning("Map10: efeito sonoro local não encontrado: %s" % path)
		return null
	return CombatFeedbackClass.play_sound(map, path, 0.0, 0.0)


static func _wait_for_sfx(tree: SceneTree, player: AudioStreamPlayer) -> void:
	if player == null or player.stream == null:
		return
	var remaining: float = maxf(0.0, player.stream.get_length() - player.get_playback_position())
	if remaining > 0.02:
		await tree.create_timer(remaining).timeout


static func _shatter_platform_screen_glass(map: Node2D, impact_position: Vector2) -> void:
	if map.has_meta(PLATFORM_GLASS_SHATTERED_META):
		return

	var far_background: Sprite2D = map.get_node_or_null("Background/Far") as Sprite2D
	if far_background == null or far_background.texture == null:
		push_warning("Map10: background da plataforma indisponível; fragmentos de vidro não foram criados.")
		return

	var source_image: Image = far_background.texture.get_image()
	if source_image == null or source_image.is_empty():
		push_warning("Map10: não foi possível ler a textura da plataforma para criar os cacos.")
		return
	source_image.convert(Image.FORMAT_RGBA8)
	var broken_image: Image = source_image.duplicate() as Image
	var debris_root := Node2D.new()
	debris_root.name = "Map10PlatformGlassDebris"
	debris_root.z_index = -6
	debris_root.z_as_relative = false
	debris_root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	map.add_child(debris_root)

	var shard_material := PhysicsMaterial.new()
	shard_material.friction = 0.48
	shard_material.bounce = 0.14
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261202

	var pane_region: Rect2i = PLATFORM_GLASS_PANE_REGION
	var pane_image: Image = source_image.get_region(pane_region)
	if pane_image != null and not pane_image.is_empty():
		var pane_texture: Texture2D = ImageTexture.create_from_image(pane_image)
		var local_impact: Vector2 = impact_position - Vector2(pane_region.position)
		local_impact.x = clampf(local_impact.x, 0.0, float(pane_region.size.x))
		local_impact.y = clampf(local_impact.y, 0.0, float(pane_region.size.y))
		_spawn_pane_shards(
			map,
			debris_root,
			far_background,
			pane_texture,
			pane_region,
			local_impact,
			shard_material,
			rng
		)
		broken_image.fill_rect(pane_region, GLASS_HOLE_COLOR)

	# O background recebe uma cópia modificada em runtime; o asset original do mapa permanece intacto.
	far_background.texture = ImageTexture.create_from_image(broken_image)
	map.set_meta(PLATFORM_GLASS_SHATTERED_META, true)
	_create_glass_shard_track_floor(debris_root)


static func _spawn_pane_shards(
	map: Node2D,
	debris_root: Node2D,
	far_background: Sprite2D,
	pane_texture: Texture2D,
	pane_region: Rect2i,
	impact: Vector2,
	shard_material: PhysicsMaterial,
	rng: RandomNumberGenerator
) -> void:
	var pane_width: float = float(pane_region.size.x)
	var pane_height: float = float(pane_region.size.y)
	var points := PackedVector2Array([
		Vector2(0.0, 0.0),
		Vector2(pane_width, 0.0),
		Vector2(pane_width, pane_height),
		Vector2(0.0, pane_height),
		Vector2(pane_width * 0.5, 0.0),
		Vector2(pane_width, pane_height * 0.5),
		Vector2(pane_width * 0.5, pane_height),
		Vector2(0.0, pane_height * 0.5),
		impact,
		Vector2(pane_width * 0.26, pane_height * 0.24),
		Vector2(pane_width * 0.74, pane_height * 0.26),
		Vector2(pane_width * 0.72, pane_height * 0.72),
		Vector2(pane_width * 0.27, pane_height * 0.76),
		Vector2(pane_width * 0.50, pane_height * 0.34)
	])
	var triangle_indices: PackedInt32Array = Geometry2D.triangulate_delaunay(points)
	if triangle_indices.is_empty():
		return

	for index: int in range(0, triangle_indices.size(), 3):
		var p0: Vector2 = points[triangle_indices[index]]
		var p1: Vector2 = points[triangle_indices[index + 1]]
		var p2: Vector2 = points[triangle_indices[index + 2]]
		var twice_area: float = absf((p1 - p0).cross(p2 - p0))
		if twice_area < 36.0:
			continue

		var centroid: Vector2 = (p0 + p1 + p2) / 3.0
		var local_polygon := PackedVector2Array([p0 - centroid, p1 - centroid, p2 - centroid])
		var shard_uv := PackedVector2Array([p0, p1, p2])
		var shard_body := RigidBody2D.new()
		shard_body.name = "GlassShard_%02d" % index
		shard_body.position = map.to_local(far_background.to_global(Vector2(pane_region.position) + centroid))
		shard_body.collision_layer = GLASS_SHARD_COLLISION_LAYER
		shard_body.collision_mask = GLASS_SHARD_COLLISION_LAYER
		shard_body.gravity_scale = 1.25
		shard_body.linear_damp = 0.30
		shard_body.angular_damp = 1.45
		shard_body.mass = clampf(twice_area / 1800.0, 0.55, 1.6)
		shard_body.physics_material_override = shard_material
		debris_root.add_child(shard_body)

		var shard_visual := Polygon2D.new()
		shard_visual.name = "ShardVisual"
		shard_visual.polygon = local_polygon
		shard_visual.uv = shard_uv
		shard_visual.texture = pane_texture
		shard_visual.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		shard_body.add_child(shard_visual)

		var shard_collision := CollisionPolygon2D.new()
		shard_collision.name = "ShardCollision"
		shard_collision.polygon = local_polygon
		shard_body.add_child(shard_collision)

		var radial: Vector2 = (centroid - impact).normalized()
		if radial.length_squared() < 0.01:
			radial = Vector2(rng.randf_range(-0.6, 0.6), -0.5)
		var impulse := Vector2(
			radial.x * rng.randf_range(34.0, 88.0) + rng.randf_range(-12.0, 12.0),
			rng.randf_range(80.0, 155.0)
		)
		shard_body.apply_central_impulse(impulse)
		shard_body.apply_torque_impulse(rng.randf_range(-13.0, 13.0))


static func _create_glass_shard_track_floor(debris_root: Node2D) -> void:
	var track_floor := StaticBody2D.new()
	track_floor.name = "GlassShardTrackFloor"
	track_floor.collision_layer = GLASS_SHARD_COLLISION_LAYER
	track_floor.collision_mask = 0
	debris_root.add_child(track_floor)

	var floor_shape := CollisionShape2D.new()
	floor_shape.name = "TrackCollision"
	var floor_rectangle := RectangleShape2D.new()
	floor_rectangle.size = Vector2(GLASS_SHARD_FLOOR_RIGHT_X - GLASS_SHARD_FLOOR_LEFT_X, 8.0)
	floor_shape.shape = floor_rectangle
	track_floor.position = Vector2(
		(GLASS_SHARD_FLOOR_LEFT_X + GLASS_SHARD_FLOOR_RIGHT_X) * 0.5,
		GLASS_SHARD_FLOOR_Y
	)
	track_floor.add_child(floor_shape)


static func _focus_camera_on_incident(map: Node2D, train_door_center: Vector2) -> void:
	var camera: Camera2D = map.get_node_or_null("Camera2D") as Camera2D
	if camera == null:
		return

	var map_width: float = 2048.0
	var far_background: Sprite2D = map.get_node_or_null("Background/Far") as Sprite2D
	if far_background != null and far_background.texture != null:
		map_width = far_background.texture.get_width() * absf(far_background.scale.x)

	var half_view_width: float = map.get_viewport_rect().size.x * 0.5 / camera.zoom.x
	var min_camera_x: float = half_view_width
	var max_camera_x: float = maxf(min_camera_x, map_width - half_view_width)
	var preferred_focus_x: float = train_door_center.x - 118.0
	var focus_x: float = clampf(preferred_focus_x, min_camera_x, max_camera_x)

	var focus_tween: Tween = map.create_tween()
	focus_tween.set_trans(Tween.TRANS_QUAD)
	focus_tween.set_ease(Tween.EASE_IN_OUT)
	focus_tween.tween_property(camera, "global_position", Vector2(focus_x, camera.global_position.y), 0.38)
	await focus_tween.finished
