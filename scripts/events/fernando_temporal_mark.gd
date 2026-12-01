class_name FernandoTemporalMark
extends Node2D

## Manifestação temporal da Marca de Fernando no piso da plataforma (Map 10).
## Segue estritamente o cânone visual do Estágio 3:
## - Contorno humano anatômico projetado em perspectiva 2.5D no piso, sem corpo físico, sangue ou gore.
## - Duplicação temporal em ciano/magenta com pequenas falhas de contorno.
## - Escurece o cenário durante a manifestação e permanece visível até o fim do diálogo.

signal manifestation_finished

const CYAN_GHOST_COLOR: Color = Color(0.22, 0.92, 1.0, 0.80)
const MAGENTA_GHOST_COLOR: Color = Color(1.0, 0.24, 0.72, 0.70)
const CORE_LINE_COLOR: Color = Color(0.95, 0.99, 1.0, 0.95)
const FLOOR_AURA_COLOR: Color = Color(0.18, 0.78, 0.95, 0.14)

var _cyan_group: Node2D = null
var _magenta_group: Node2D = null
var _core_group: Node2D = null
var _aura_poly: Polygon2D = null
var _light_layer: CanvasLayer = null
var _dim_rect: ColorRect = null
var _flash_rect: ColorRect = null
var _elapsed: float = 0.0
var _active: bool = false


func _ready() -> void:
	z_index = 20
	y_sort_enabled = false
	_build_temporal_silhouette()
	modulate.a = 0.0


func _process(delta: float) -> void:
	if not _active:
		return
	_elapsed += delta
	# Deslocamento temporal entre duas posições sobrepostas, sem blur.
	var jitter_x: float = sin(_elapsed * 22.0) * 2.8
	var jitter_y: float = cos(_elapsed * 17.0) * 1.1
	if _cyan_group != null:
		_cyan_group.position = Vector2(-3.2 + jitter_x, -1.2 + jitter_y)
	if _magenta_group != null:
		_magenta_group.position = Vector2(3.4 - jitter_x * 0.8, 1.4 - jitter_y)
	if _core_group != null:
		_core_group.position = Vector2(jitter_x * 0.25, 0.0)
	if _aura_poly != null:
		_aura_poly.color.a = 0.11 + 0.05 * sin(_elapsed * 5.0)


func play_manifestation(parent_host: Node, camera_ref: Camera2D = null) -> void:
	var tree: SceneTree = get_tree()
	if tree == null:
		manifestation_finished.emit()
		return

	# Camada de escurecimento/clarão abaixo da caixa de diálogo (layer 90 < 125).
	_light_layer = CanvasLayer.new()
	_light_layer.layer = 90
	_light_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	parent_host.add_child(_light_layer)

	_dim_rect = ColorRect.new()
	_dim_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dim_rect.color = Color(0.015, 0.025, 0.055, 0.0)
	_light_layer.add_child(_dim_rect)

	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_rect.color = Color(0.95, 0.98, 1.0, 0.0)
	_light_layer.add_child(_flash_rect)

	# 1. Oscilação curta das luzes da plataforma (pulsos assimétricos).
	var flicker_alphas: Array[float] = [0.46, 0.14, 0.62, 0.18, 0.68]
	var flicker_times: Array[float] = [0.09, 0.07, 0.11, 0.06, 0.12]
	for i: int in range(flicker_alphas.size()):
		_dim_rect.color.a = flicker_alphas[i]
		await tree.create_timer(flicker_times[i], true, false, true).timeout
		if not is_instance_valid(parent_host):
			return

	# 2. Clarão branco e seco (sem explosão física).
	_active = true
	modulate.a = 1.0
	_flash_rect.color.a = 0.82
	_dim_rect.color.a = 0.48

	var flash_tween: Tween = create_tween()
	flash_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	flash_tween.tween_property(_flash_rect, "color:a", 0.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await flash_tween.finished

	if camera_ref != null and is_instance_valid(camera_ref):
		var cam_origin: Vector2 = camera_ref.offset
		camera_ref.offset = cam_origin + Vector2(2.0, -1.0)
		await tree.create_timer(0.05, true, false, true).timeout
		if is_instance_valid(camera_ref):
			camera_ref.offset = cam_origin

	# Pausa dramática breve contemplando a marca antes do diálogo retomar.
	await tree.create_timer(1.15, true, false, true).timeout
	manifestation_finished.emit()


func fade_out_and_cleanup() -> void:
	if not is_inside_tree():
		return
	var fade_tween: Tween = create_tween()
	fade_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade_tween.tween_property(self, "modulate:a", 0.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if _dim_rect != null and is_instance_valid(_dim_rect):
		fade_tween.parallel().tween_property(_dim_rect, "color:a", 0.0, 0.55)
	await fade_tween.finished

	_active = false
	if _light_layer != null and is_instance_valid(_light_layer):
		_light_layer.queue_free()
	_light_layer = null
	_dim_rect = null
	_flash_rect = null


func _build_temporal_silhouette() -> void:
	# Halo sutil projetado no piso para leitura clara sem gore.
	_aura_poly = Polygon2D.new()
	_aura_poly.name = "TemporalFloorAura"
	_aura_poly.color = FLOOR_AURA_COLOR
	_aura_poly.polygon = PackedVector2Array([
		Vector2(-105, -8), Vector2(-78, -32), Vector2(-15, -36),
		Vector2(56, -24), Vector2(110, -8), Vector2(102, 20),
		Vector2(45, 32), Vector2(-38, 28), Vector2(-95, 14)
	])
	add_child(_aura_poly)

	# Contorno anatômico humano caído em perspectiva 2.5D (com pequenas falhas intencionais).
	var segments: Array[PackedVector2Array] = [
		# Cabeça (perfil/cranio inclinado) com abertura na nuca
		PackedVector2Array([
			Vector2(-84, -4), Vector2(-82, -13), Vector2(-72, -19),
			Vector2(-60, -18), Vector2(-53, -11)
		]),
		PackedVector2Array([
			Vector2(-55, -2), Vector2(-64, 4), Vector2(-76, 3), Vector2(-82, -1)
		]),
		# Pescoço e ombro esquerdo + braço esquerdo dobrado no cotovelo com mão
		PackedVector2Array([
			Vector2(-54, -10), Vector2(-45, -13), Vector2(-34, -22),
			Vector2(-48, -31), Vector2(-64, -30), Vector2(-71, -34)
		]),
		PackedVector2Array([
			Vector2(-65, -27), Vector2(-73, -25) # dedos sugeridos
		]),
		# Contorno interno do braço esquerdo -> tronco superior (costas/peito)
		PackedVector2Array([
			Vector2(-36, -15), Vector2(-46, -22), Vector2(-58, -23)
		]),
		PackedVector2Array([
			Vector2(-34, -22), Vector2(-10, -21), Vector2(16, -15), Vector2(30, -11)
		]),
		# Ombro direito e braço direito estendido para frente com mão espalmada
		PackedVector2Array([
			Vector2(-44, 1), Vector2(-33, 8), Vector2(-22, 18),
			Vector2(-4, 24), Vector2(10, 26), Vector2(16, 23)
		]),
		PackedVector2Array([
			Vector2(10, 26), Vector2(15, 29), Vector2(4, 28) # dedos sugeridos
		]),
		PackedVector2Array([
			Vector2(-24, 9), Vector2(-12, 16), Vector2(4, 19)
		]),
		# Lateral inferior do tronco até o quadril
		PackedVector2Array([
			Vector2(-24, 9), Vector2(2, 11), Vector2(26, 9), Vector2(36, 4)
		]),
		# Perna esquerda flexionada no joelho com pé
		PackedVector2Array([
			Vector2(30, -11), Vector2(54, -18), Vector2(76, -20),
			Vector2(92, -9), Vector2(104, -11), Vector2(107, -16)
		]),
		PackedVector2Array([
			Vector2(40, -3), Vector2(60, -9), Vector2(74, -11), Vector2(86, -4), Vector2(98, -5)
		]),
		# Perna direita estendida com leve falha no tornozelo e pé
		PackedVector2Array([
			Vector2(36, 4), Vector2(62, 11), Vector2(86, 15)
		]),
		PackedVector2Array([
			Vector2(93, 16), Vector2(105, 15), Vector2(108, 9), Vector2(101, 7)
		]),
		PackedVector2Array([
			Vector2(42, -1), Vector2(64, 5), Vector2(88, 9)
		]),
	]

	_cyan_group = _create_layer_group("CyanGhost", segments, CYAN_GHOST_COLOR, 2.4)
	_magenta_group = _create_layer_group("MagentaGhost", segments, MAGENTA_GHOST_COLOR, 2.2)
	_core_group = _create_layer_group("CoreContour", segments, CORE_LINE_COLOR, 1.8)
	add_child(_cyan_group)
	add_child(_magenta_group)
	add_child(_core_group)


func _create_layer_group(group_name: String, segments: Array[PackedVector2Array], line_color: Color, line_width: float) -> Node2D:
	var group := Node2D.new()
	group.name = group_name
	for seg: PackedVector2Array in segments:
		var line := Line2D.new()
		line.points = seg
		line.width = line_width
		line.default_color = line_color
		line.joint_mode = Line2D.LINE_JOINT_ROUND
		line.begin_cap_mode = Line2D.LINE_CAP_ROUND
		line.end_cap_mode = Line2D.LINE_CAP_ROUND
		line.antialiased = false
		group.add_child(line)
	return group
