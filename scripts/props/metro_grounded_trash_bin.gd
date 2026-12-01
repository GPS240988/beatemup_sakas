extends "res://scripts/props/destructible_prop.gd"

## Metro trash bin: align opaque sprite pixels to its floor anchor and escalator edge.
## The StaticBody2D root and its collision footprint are never moved by visual alignment.
@export var visual_left_edge_target_x: float = -1.0


func _ready() -> void:
	super._ready()

	var intact_sprite: Sprite2D = get_node_or_null("Visual/Intact/Sprite2D") as Sprite2D
	var broken_sprite: Sprite2D = get_node_or_null("Visual/Broken/Sprite2D") as Sprite2D
	_align_sprite_base(intact_sprite)
	_align_sprite_base(broken_sprite)

	if visual_left_edge_target_x >= 0.0:
		_align_sprite_left_edge(intact_sprite, visual_left_edge_target_x)
		_align_sprite_left_edge(broken_sprite, visual_left_edge_target_x)


func _align_sprite_base(sprite: Sprite2D) -> void:
	if sprite == null or sprite.texture == null:
		return
	var image: Image = sprite.texture.get_image()
	if image == null or image.is_empty():
		return
	var used: Rect2i = image.get_used_rect()
	if used.size == Vector2i.ZERO:
		return
	var visual_parent: Node2D = sprite.get_parent() as Node2D
	if visual_parent == null:
		return

	var original_y: float = sprite.position.y
	sprite.position.y = 0.0
	var parent_origin: Vector2 = visual_parent.to_global(Vector2.ZERO)
	var parent_y_axis: Vector2 = visual_parent.to_global(Vector2(0.0, 1.0)) - parent_origin
	if absf(parent_y_axis.y) < 0.0001:
		sprite.position.y = original_y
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

	if is_finite(max_visible_world_y):
		var correction_y: float = (global_position.y - max_visible_world_y) / parent_y_axis.y
		sprite.position.y = correction_y


func _align_sprite_left_edge(sprite: Sprite2D, target_world_x: float) -> void:
	if sprite == null or sprite.texture == null:
		return
	var image: Image = sprite.texture.get_image()
	if image == null or image.is_empty():
		return
	var used: Rect2i = image.get_used_rect()
	if used.size == Vector2i.ZERO:
		return
	var visual_parent: Node2D = sprite.get_parent() as Node2D
	if visual_parent == null:
		return

	var parent_origin: Vector2 = visual_parent.to_global(Vector2.ZERO)
	var parent_x_axis: Vector2 = visual_parent.to_global(Vector2(1.0, 0.0)) - parent_origin
	if absf(parent_x_axis.x) < 0.0001:
		return

	var texture_center: Vector2 = Vector2.ZERO
	if sprite.centered:
		texture_center = Vector2(float(image.get_width()), float(image.get_height())) * 0.5
	var min_visible_world_x: float = INF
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
				min_visible_world_x = minf(min_visible_world_x, sprite.to_global(point).x)

	if is_finite(min_visible_world_x):
		var correction_x: float = (target_world_x - min_visible_world_x) / parent_x_axis.x
		sprite.position.x += correction_x
