class_name MetroEmergencyPanel
extends Node2D

## Painel de Emergência interativo dentro do vagão (Map 11).
## Quando o jogador interage, foca a câmera na janela próxima e manifesta
## o reflexo fantasmagórico de fernando_alien.png no vidro.

signal panel_interacted(actor: Node)

const PANEL_TEXTURE_PATH: String = "res://assets/sprites/Itens/painel_metro.png"
const ARCADE_FONT: FontFile = preload("res://assets/fonts/arcade_bold.ttf")

@export var interaction_cooldown: float = 4.0

var _sprite: Sprite2D = null
var _prompt_button: Button = null
var _registered_player: Node = null
var _cooldown_timer: float = 0.0
var _busy: bool = false
var _used: bool = false
var _glow_time: float = 0.0


func _ready() -> void:
	z_index = -3
	_build_visual()
	_build_prompt()
	_build_interaction_area()


func _process(delta: float) -> void:
	if _cooldown_timer > 0.0:
		_cooldown_timer = maxf(0.0, _cooldown_timer - delta)

	if _sprite != null and not _used and not _busy and _cooldown_timer <= 0.0:
		_glow_time += delta * 3.0
		var pulse: float = 0.94 + 0.08 * sin(_glow_time)
		_sprite.modulate = Color(pulse, pulse, 1.0, 1.0)
	elif _sprite != null:
		_sprite.modulate = Color(0.85, 0.85, 0.88, 1.0) if _used else Color.WHITE

	if _prompt_button != null:
		_prompt_button.visible = (not _used and _registered_player != null and not _busy and _cooldown_timer <= 0.0)


func set_busy(busy: bool) -> void:
	_busy = busy


## Reabilita o painel após a derrota da chefe para o evento final do Reencontro.
func re_enable_for_reencontro() -> void:
	_used = false
	_busy = false
	_cooldown_timer = 0.0
	var area: Area2D = get_node_or_null("InteractionArea") as Area2D
	if area != null:
		area.monitoring = true
		for body: Node in area.get_overlapping_bodies():
			if body != null and body.is_in_group("player"):
				_registered_player = body
				if body.has_method("register_interactable"):
					body.call("register_interactable", self)
				break


func interact(actor: Node) -> bool:
	if _used or _busy or _cooldown_timer > 0.0:
		return false
	_used = true
	_busy = true
	_cooldown_timer = interaction_cooldown
	if _prompt_button != null:
		_prompt_button.visible = false
	if _registered_player != null and _registered_player.has_method("unregister_interactable"):
		_registered_player.call("unregister_interactable", self)
	_registered_player = null
	var area: Area2D = get_node_or_null("InteractionArea") as Area2D
	if area != null:
		area.set_deferred("monitoring", false)
	panel_interacted.emit(actor)
	return true


func _build_visual() -> void:
	_sprite = Sprite2D.new()
	_sprite.name = "PanelSprite"
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ResourceLoader.exists(PANEL_TEXTURE_PATH):
		_sprite.texture = load(PANEL_TEXTURE_PATH) as Texture2D
	_sprite.scale = Vector2(0.54, 0.54)
	add_child(_sprite)


func _build_prompt() -> void:
	_prompt_button = Button.new()
	_prompt_button.name = "InteractPrompt"
	_prompt_button.text = "Painel"
	_prompt_button.position = Vector2(-48.0, -96.0)
	_prompt_button.custom_minimum_size = Vector2(96.0, 28.0)
	_prompt_button.z_index = 90
	_prompt_button.visible = false
	_prompt_button.focus_mode = Control.FOCUS_NONE
	if ARCADE_FONT != null:
		_prompt_button.add_theme_font_override("font", ARCADE_FONT)
	_prompt_button.add_theme_font_size_override("font_size", 15)
	_prompt_button.add_theme_color_override("font_color", Color(1.0, 0.90, 0.35, 1.0))
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.10, 0.16, 0.92)
	style.border_color = Color(0.94, 0.75, 0.39, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	_prompt_button.add_theme_stylebox_override("normal", style)
	_prompt_button.add_theme_stylebox_override("hover", style)
	_prompt_button.add_theme_stylebox_override("pressed", style)
	_prompt_button.pressed.connect(func() -> void:
		if _registered_player != null:
			interact(_registered_player)
	)
	add_child(_prompt_button)


func _build_interaction_area() -> void:
	var area := Area2D.new()
	area.name = "InteractionArea"
	area.collision_layer = 0
	area.collision_mask = 1
	area.monitorable = false
	area.position = Vector2(0.0, 145.0) # Alcançável na faixa caminhável superior do vagão (Y ~515..565)

	var shape_node := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(120.0, 125.0)
	shape_node.shape = rect
	area.add_child(shape_node)
	add_child(area)

	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node) -> void:
	if body == null or not body.is_in_group("player"):
		return
	_registered_player = body
	if body.has_method("register_interactable"):
		body.call("register_interactable", self)


func _on_body_exited(body: Node) -> void:
	if body == null or body != _registered_player:
		return
	if body.has_method("unregister_interactable"):
		body.call("unregister_interactable", self)
	_registered_player = null
