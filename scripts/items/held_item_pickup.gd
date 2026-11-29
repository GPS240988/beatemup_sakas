class_name HeldItemPickup
extends Node2D

## Pickup genérico e reutilizável para objetos equipáveis baseados em HeldItemProfile.
## Reutiliza o contrato register_interactable/interact do PlayerController (PC, Gamepad e Touch)
## e o prompt visual canônico "Pegar".

const ARCADE_FONT: FontFile = preload("res://assets/fonts/arcade_bold.ttf")

@export var item_profile: HeldItemProfile = null
@export var item_profile_path: String = ""
@export var ground_scale: Vector2 = Vector2(0.32, 0.32)
@export var ground_rotation_degrees: float = 0.0
@export_range(24.0, 160.0, 1.0) var pickup_range_x: float = 92.0
@export_range(16.0, 100.0, 1.0) var pickup_depth_tolerance: float = 48.0

## Preserva durabilidade restante ao ser derrubado em knockdown (-1 usa max_durability do perfil).
var remaining_durability: int = -1

var _sprite: Sprite2D = null
var _pickup_area: Area2D = null
var _hint_button: Button = null
var _nearby_player: Node = null
var _registered_player: Node = null
var _collected: bool = false
var _glow_node: Node2D = null
var _glow_tween: Tween = null


func _ready() -> void:
	y_sort_enabled = true
	add_to_group("held_item_pickups")
	_resolve_profile()
	_setup_visual()
	_setup_pickup_area()
	_build_interaction_hint()


func _resolve_profile() -> HeldItemProfile:
	if item_profile == null and not item_profile_path.is_empty() and ResourceLoader.exists(item_profile_path):
		item_profile = load(item_profile_path) as HeldItemProfile
	return item_profile


func _setup_visual() -> void:
	var visual: Node2D = get_node_or_null("Visual") as Node2D
	if visual == null:
		visual = Node2D.new()
		visual.name = "Visual"
		add_child(visual)

	_sprite = visual.get_node_or_null("Sprite2D") as Sprite2D
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.name = "Sprite2D"
		visual.add_child(_sprite)

	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.scale = ground_scale
	_sprite.rotation_degrees = ground_rotation_degrees
	var profile := _resolve_profile()
	if profile != null and profile.texture != null:
		_sprite.texture = profile.texture
		var h: float = float(profile.texture.get_height()) * ground_scale.y
		if absf(ground_rotation_degrees) >= 45.0:
			var w: float = float(profile.texture.get_width()) * ground_scale.x
			_sprite.position = Vector2(0.0, -w * 0.5 - 4.0)
		else:
			_sprite.position = Vector2(0.0, -h * 0.5)

	_setup_ambient_glow(visual)


func _setup_ambient_glow(visual: Node2D) -> void:
	if visual == null or _sprite == null or _sprite.texture == null:
		return
	if _glow_node != null and is_instance_valid(_glow_node):
		_glow_node.queue_free()
	if _glow_tween != null and _glow_tween.is_valid():
		_glow_tween.kill()

	_glow_node = Node2D.new()
	_glow_node.name = "AmbientGlow"
	visual.add_child(_glow_node)
	visual.move_child(_glow_node, max(0, _sprite.get_index()))

	# Disco sutil de iluminação no chão
	var flare := Polygon2D.new()
	flare.name = "GroundGlowFlare"
	flare.color = Color(1.0, 0.86, 0.42, 0.28)
	flare.polygon = PackedVector2Array([
		Vector2(-26.0, 0.0),
		Vector2(-18.0, -6.0),
		Vector2(0.0, -8.0),
		Vector2(18.0, -6.0),
		Vector2(26.0, 0.0),
		Vector2(18.0, 6.0),
		Vector2(0.0, 8.0),
		Vector2(-18.0, 6.0)
	])
	_glow_node.add_child(flare)

	# Silhueta de contorno áureo suave (4 direções de pixel)
	var glow_offsets: Array[Vector2] = [
		Vector2(-1.5, 0.0),
		Vector2(1.5, 0.0),
		Vector2(0.0, -1.5),
		Vector2(0.0, 1.5)
	]
	for off in glow_offsets:
		var aura_spr := Sprite2D.new()
		aura_spr.name = "AuraSprite"
		aura_spr.texture = _sprite.texture
		aura_spr.scale = _sprite.scale
		aura_spr.rotation_degrees = _sprite.rotation_degrees
		aura_spr.position = _sprite.position + off
		aura_spr.modulate = Color(1.0, 0.88, 0.40, 0.55)
		aura_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_glow_node.add_child(aura_spr)

	# Pulsação suave (breathing glow)
	_glow_tween = create_tween().set_loops()
	if _glow_tween != null:
		_glow_tween.tween_property(_glow_node, "modulate:a", 0.40, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_glow_tween.tween_property(_glow_node, "modulate:a", 0.95, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _setup_pickup_area() -> void:
	_pickup_area = get_node_or_null("PickupArea") as Area2D
	if _pickup_area == null:
		_pickup_area = Area2D.new()
		_pickup_area.name = "PickupArea"
		var shape_node := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(88.0, 52.0)
		shape_node.shape = rect
		shape_node.position = Vector2(0.0, -16.0)
		_pickup_area.add_child(shape_node)
		add_child(_pickup_area)

	_pickup_area.collision_layer = 0
	_pickup_area.collision_mask = 1
	_pickup_area.monitoring = true
	_pickup_area.monitorable = false
	if not _pickup_area.body_entered.is_connected(_on_body_entered):
		_pickup_area.body_entered.connect(_on_body_entered)
	if not _pickup_area.body_exited.is_connected(_on_body_exited):
		_pickup_area.body_exited.connect(_on_body_exited)


func _build_interaction_hint() -> void:
	_hint_button = Button.new()
	_hint_button.name = "PickUpHint"
	_hint_button.text = "Pegar"
	_hint_button.custom_minimum_size = Vector2(96.0, 44.0)
	_hint_button.size = Vector2(96.0, 44.0)
	_hint_button.position = Vector2(-48.0, -124.0)
	_hint_button.z_index = 100
	_hint_button.z_as_relative = false
	_hint_button.focus_mode = Control.FOCUS_NONE
	_hint_button.mouse_filter = Control.MOUSE_FILTER_STOP
	_hint_button.add_theme_font_override("font", ARCADE_FONT)
	_hint_button.add_theme_font_size_override("font_size", 16)
	_hint_button.add_theme_color_override("font_color", Color(1.0, 0.91, 0.62, 1.0))
	_hint_button.add_theme_color_override("font_hover_color", Color.WHITE)
	_hint_button.add_theme_color_override("font_pressed_color", Color(0.72, 1.0, 0.84, 1.0))
	_hint_button.add_theme_color_override("font_outline_color", Color(0.02, 0.025, 0.04, 1.0))
	_hint_button.add_theme_constant_override("outline_size", 4)

	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = Color(0.025, 0.035, 0.055, 0.94)
	normal_style.set_border_width_all(2)
	normal_style.border_color = Color(0.96, 0.76, 0.25, 0.96)
	normal_style.set_corner_radius_all(6)
	normal_style.content_margin_left = 12.0
	normal_style.content_margin_right = 12.0
	_hint_button.add_theme_stylebox_override("normal", normal_style)

	var hover_style := normal_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = Color(0.06, 0.09, 0.12, 0.98)
	hover_style.border_color = Color(1.0, 0.88, 0.48, 1.0)
	_hint_button.add_theme_stylebox_override("hover", hover_style)

	var pressed_style := normal_style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color(0.08, 0.15, 0.13, 0.98)
	pressed_style.border_color = Color(0.58, 1.0, 0.78, 1.0)
	_hint_button.add_theme_stylebox_override("pressed", pressed_style)

	_hint_button.pressed.connect(_on_hint_button_pressed)
	_hint_button.visible = false
	add_child(_hint_button)


func _on_body_entered(body: Node2D) -> void:
	if _collected or body == null or not is_instance_valid(body) or not body.is_in_group("player"):
		return
	_nearby_player = body
	_set_registered_player(body)
	if _hint_button != null:
		_hint_button.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body != _nearby_player:
		return
	_nearby_player = null
	_set_registered_player(null)
	if _hint_button != null:
		_hint_button.visible = false


func _on_hint_button_pressed() -> void:
	if _nearby_player != null and is_instance_valid(_nearby_player):
		interact(_nearby_player)


func interact(player: Node) -> bool:
	if _collected or player == null or not is_instance_valid(player) or not player.is_in_group("player"):
		return false
	var player_node := player as Node2D
	if player_node != null:
		var offset: Vector2 = player_node.global_position - global_position
		if absf(offset.x) > pickup_range_x or absf(offset.y) > pickup_depth_tolerance:
			return false

	var profile := _resolve_profile()
	if profile == null or not profile.is_valid():
		return false

	var held := HeldItemComponent.attach_to_player(player)
	if held == null:
		return false

	# Se o herói já segurava outro item equipável no chão, devolve o item anterior antes de equipar o novo.
	if held.is_holding_item():
		var facing: float = float(player.get("facing_direction")) if "facing_direction" in player else 1.0
		held.drop_item(Vector2(-facing, 0.0))

	if not held.equip_profile(profile, remaining_durability):
		return false

	_collected = true
	_set_registered_player(null)
	if _glow_tween != null and _glow_tween.is_valid():
		_glow_tween.kill()
		_glow_tween = null
	if _hint_button != null:
		_hint_button.visible = false
	if _pickup_area != null:
		_pickup_area.set_deferred("monitoring", false)
	queue_free()
	return true


func get_hint_button() -> Button:
	return _hint_button


func _set_registered_player(player: Node) -> void:
	if _registered_player == player:
		return
	if _registered_player != null and is_instance_valid(_registered_player):
		if _registered_player.has_method("unregister_interactable"):
			_registered_player.call("unregister_interactable", self)
	_registered_player = null
	if player != null and is_instance_valid(player):
		_registered_player = player
		if _registered_player.has_method("register_interactable"):
			_registered_player.call("register_interactable", self)


func _exit_tree() -> void:
	_set_registered_player(null)
	if _glow_tween != null and _glow_tween.is_valid():
		_glow_tween.kill()
		_glow_tween = null
