extends "res://scripts/items/held_item_pickup.gd"

## Metro pickups align their real opaque silhouette to an authored world anchor.
## The root remains the Y-Sort / interaction anchor; only visual children move.

@export var wall_mounted: bool = false


func _ready() -> void:
	super._ready()
	_align_visible_pixels_to_anchor()
	if wall_mounted:
		_apply_wall_mount_presentation()


func _align_visible_pixels_to_anchor() -> void:
	var sprite: Sprite2D = get_node_or_null("Visual/Sprite2D") as Sprite2D
	if sprite == null or sprite.texture == null:
		push_warning("MetroGroundedPickup: Sprite2D ou textura ausente; alinhamento ignorado.")
		return

	var image: Image = sprite.texture.get_image()
	if image == null or image.is_empty():
		push_warning("MetroGroundedPickup: não foi possível ler a textura para ancoragem.")
		return

	var visual_parent: Node2D = sprite.get_parent() as Node2D
	if visual_parent == null:
		push_warning("MetroGroundedPickup: pai visual inválido; alinhamento ignorado.")
		return

	# Moving Sprite2D.position.y translates along the parent's Y axis, not the
	# Sprite2D's rotated/scaled local Y axis. Measure that world-space direction.
	var original_y: float = sprite.position.y
	sprite.position.y = 0.0
	var parent_origin: Vector2 = visual_parent.to_global(Vector2.ZERO)
	var parent_y_axis: Vector2 = visual_parent.to_global(Vector2(0.0, 1.0)) - parent_origin
	if absf(parent_y_axis.y) < 0.0001:
		sprite.position.y = original_y
		push_warning("MetroGroundedPickup: eixo Y visual quase horizontal; alinhamento ignorado.")
		return

	var used: Rect2i = image.get_used_rect()
	if used.size == Vector2i.ZERO:
		sprite.position.y = original_y
		push_warning("MetroGroundedPickup: textura sem pixels visíveis.")
		return

	var texture_center: Vector2 = Vector2.ZERO
	if sprite.centered:
		texture_center = Vector2(float(image.get_width()), float(image.get_height())) * 0.5

	var max_visible_world_y: float = -INF
	var end_x: int = used.position.x + used.size.x
	var end_y: int = used.position.y + used.size.y
	for y in range(used.position.y, end_y):
		for x in range(used.position.x, end_x):
			if image.get_pixel(x, y).a <= 0.01:
				continue
			var corners: Array[Vector2] = [
				Vector2(float(x), float(y)),
				Vector2(float(x + 1), float(y)),
				Vector2(float(x), float(y + 1)),
				Vector2(float(x + 1), float(y + 1))
			]
			for source_point: Vector2 in corners:
				var point: Vector2 = source_point - texture_center + sprite.offset
				if sprite.flip_h:
					point.x = -point.x
				if sprite.flip_v:
					point.y = -point.y
				max_visible_world_y = maxf(max_visible_world_y, sprite.to_global(point).y)

	if not is_finite(max_visible_world_y):
		sprite.position.y = original_y
		push_warning("MetroGroundedPickup: nenhum pixel opaco foi localizado.")
		return

	# Align the lowest opaque pixel edge to the root's horizontal world-Y anchor.
	var correction_y: float = (global_position.y - max_visible_world_y) / parent_y_axis.y
	sprite.position.y = correction_y
	_sync_aura_sprite_positions(correction_y - original_y)


func _sync_aura_sprite_positions(delta_y: float) -> void:
	if is_zero_approx(delta_y):
		return
	var ambient_glow: Node2D = get_node_or_null("Visual/AmbientGlow") as Node2D
	if ambient_glow == null:
		return
	for child: Node in ambient_glow.get_children():
		if child is Sprite2D:
			var aura_sprite: Sprite2D = child as Sprite2D
			aura_sprite.position.y += delta_y


func _apply_wall_mount_presentation() -> void:
	# The extinguisher is attached to the pillar, not resting on the floor.
	# Keep its root at the wall anchor and move the interaction area toward the lane.
	var shadow: Polygon2D = get_node_or_null("Visual/Shadow") as Polygon2D
	if shadow != null:
		shadow.position = Vector2(3.0, -60.0)
		shadow.color = Color(0.025, 0.03, 0.04, 0.36)
		shadow.polygon = PackedVector2Array([
			Vector2(-9.0, -61.0), Vector2(-5.0, -64.0),
			Vector2(5.0, -64.0), Vector2(9.0, -61.0),
			Vector2(9.0, 61.0), Vector2(5.0, 64.0),
			Vector2(-5.0, 64.0), Vector2(-9.0, 61.0)
		])

	if _glow_node != null:
		_glow_node.visible = false
	if _glow_tween != null and _glow_tween.is_valid():
		_glow_tween.kill()
	_glow_tween = null
	if _sprite != null:
		_sprite.modulate = Color.WHITE

	# A larger pickup region reaches the player lane while the visual stays mounted.
	var area_shape_node: CollisionShape2D = get_node_or_null("PickupArea/CollisionShape2D") as CollisionShape2D
	if area_shape_node != null:
		var rectangle: RectangleShape2D = area_shape_node.shape as RectangleShape2D
		if rectangle != null:
			var wall_pickup_shape: RectangleShape2D = rectangle.duplicate() as RectangleShape2D
			wall_pickup_shape.size = Vector2(92.0, 112.0)
			area_shape_node.shape = wall_pickup_shape
		area_shape_node.position = Vector2(0.0, 48.0)

	if _hint_button != null:
		_hint_button.position = Vector2(-48.0, -174.0)
