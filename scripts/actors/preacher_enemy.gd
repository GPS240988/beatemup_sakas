class_name PreacherEnemy
extends EnemyAI

## Pregador da Plataforma (Estágio 3 / Map 9).
## Controla espaço usando o ataque especial "Chamado Amplificado" (preach)
## e empurrão de palma de curto alcance (punch) dentro da máquina de estados da EnemyAI.

const CALL_SFX_PATH: String = "res://assets/audio/sfx/preacher_amplified_call.wav"
const ARCADE_FONT: FontFile = preload("res://assets/fonts/arcade_bold.ttf")

const PREACH_COMBAT_LINES: Array[String] = [
	"Venha pro lado bom da Força! Tem café na saída!",
	"Arrepende-te antes do próximo combo, irmão!",
	"O lado luminoso da Força não cobra passagem!",
	"Larga esse guarda-chuva e aceita a bênção do metrô!",
	"Irmão, a luz te chama… e meu sermão tem 4 horas!",
	"Sinta a Força do bem! (E do meu microfone!)",
	"Quem bate no pregador ganha karma negativo na catraca!",
	"Convertei-vos! O trem da redenção passa na via 2!",
	"Não resista ao lado bom da Força — temos biscoito!",
	"Paz na plataforma! Mas se correr, eu prego correndo!"
]

const PREACH_HURT_LINES: Array[String] = [
	"Ai! Isso não estava no meu sermão!",
	"Ei! Microfone sem fio não é escudo!",
	"A Força está meio agressiva hoje, hein?!",
	"Ofereço a outra face… mas só depois desse golpe!"
]
const SONIC_WAVE_PATHS: Array[String] = [
	"res://assets/sprites/effects/metro/preacher_sonic_wave_00.png",
	"res://assets/sprites/effects/metro/preacher_sonic_wave_01.png",
	"res://assets/sprites/effects/metro/preacher_sonic_wave_02.png",
	"res://assets/sprites/effects/metro/preacher_sonic_wave_03.png"
]

@export_group("Chamado Amplificado")
@export var close_palm_range: float = 68.0
@export var close_palm_damage: float = 10.0
@export var close_palm_knockback: float = 54.0
@export var close_palm_hitstun: float = 0.16

@export var amplified_call_damage: float = 10.0
@export var amplified_call_range: float = 118.0
@export var amplified_call_depth_tolerance: float = 26.0
@export var amplified_call_knockback: float = 82.0
@export var amplified_call_hitstun: float = 0.18
@export var amplified_call_active_duration: float = 0.12

@export_group("Estilo e Arsenal")
@export_enum("balanced", "orator", "brawler", "guardian") var combat_style: String = "balanced"
@export var kick_range: float = 82.0
@export var kick_damage: float = 12.0
@export var kick_knockback: float = 72.0
@export var kick_hitstun: float = 0.20

@export var heavy_range: float = 90.0
@export var heavy_damage: float = 16.0
@export var heavy_knockback: float = 135.0
@export var heavy_hitstun: float = 0.26

var _baseline_melee: Dictionary = {}
var _active_sonic_vfx: AnimatedSprite2D = null
var _last_attack_mode: String = "none"
var _counter_attack_queued: bool = false
var _speech_bubble: PanelContainer = null
var _speech_cooldown: float = 0.0
var _last_speech_line: String = ""


func _ready() -> void:
	display_name = "PREGADOR DA PLATAFORMA"
	archetype = Archetype.GRUNT
	palette_variant = PaletteVariant.ORIGINAL
	preserve_original_palette_colors = true
	speed_x = 122.0
	speed_y = 85.0
	attack_horizontal_distance = amplified_call_range
	attack_depth_tolerance = amplified_call_depth_tolerance
	attack_windup_seconds = 0.55
	attack_cooldown = 1.8
	recovery_duration = 0.65

	super._ready()
	_speech_cooldown = randf_range(0.4, 2.2)

	if health_component != null:
		health_component.max_health = 100.0
		health_component.current_health = 100.0
		if health_bar != null:
			health_bar.max_value = 100.0
			health_bar.value = 100.0

	if melee_attack != null:
		melee_attack.damage = amplified_call_damage
		melee_attack.horizontal_range = amplified_call_range
		melee_attack.depth_tolerance = amplified_call_depth_tolerance
		melee_attack.active_duration = amplified_call_active_duration
		melee_attack.recovery_duration = recovery_duration
		melee_attack.attack_cooldown = attack_cooldown
		melee_attack.knockback_force = amplified_call_knockback
		melee_attack.hitstun_duration = amplified_call_hitstun
		melee_attack.can_knockdown = false
		melee_attack.can_hit_props = false
		melee_attack.check_obstacles = true
		melee_attack.obstacle_collision_mask = 2
		melee_attack.target_group = "player"
		_save_melee_baseline()


func _save_melee_baseline() -> void:
	if melee_attack == null:
		return
	_baseline_melee = {
		"damage": melee_attack.damage,
		"horizontal_range": melee_attack.horizontal_range,
		"depth_tolerance": melee_attack.depth_tolerance,
		"active_duration": melee_attack.active_duration,
		"recovery_duration": melee_attack.recovery_duration,
		"attack_cooldown": melee_attack.attack_cooldown,
		"knockback_force": melee_attack.knockback_force,
		"hitstun_duration": melee_attack.hitstun_duration,
		"can_knockdown": melee_attack.can_knockdown,
		"impact_profile": melee_attack.impact_profile,
		"preferred_regions": melee_attack.preferred_regions.duplicate(),
		"hitbox_offset_y": melee_attack.hitbox_offset_y,
		"can_hit_props": melee_attack.can_hit_props,
		"check_obstacles": melee_attack.check_obstacles,
		"obstacle_collision_mask": melee_attack.obstacle_collision_mask
	}


func _restore_melee_baseline() -> void:
	if melee_attack == null or _baseline_melee.is_empty():
		return
	melee_attack.damage = float(_baseline_melee.get("damage", amplified_call_damage))
	melee_attack.horizontal_range = float(_baseline_melee.get("horizontal_range", amplified_call_range))
	melee_attack.depth_tolerance = float(_baseline_melee.get("depth_tolerance", amplified_call_depth_tolerance))
	melee_attack.active_duration = float(_baseline_melee.get("active_duration", amplified_call_active_duration))
	melee_attack.recovery_duration = float(_baseline_melee.get("recovery_duration", recovery_duration))
	melee_attack.attack_cooldown = float(_baseline_melee.get("attack_cooldown", attack_cooldown))
	melee_attack.knockback_force = float(_baseline_melee.get("knockback_force", amplified_call_knockback))
	melee_attack.hitstun_duration = float(_baseline_melee.get("hitstun_duration", amplified_call_hitstun))
	melee_attack.can_knockdown = bool(_baseline_melee.get("can_knockdown", false))
	melee_attack.impact_profile = str(_baseline_melee.get("impact_profile", "punch"))
	var pr: Variant = _baseline_melee.get("preferred_regions", ["upper_torso", "head"])
	melee_attack.preferred_regions = pr.duplicate() if pr is Array else ["upper_torso", "head"]
	melee_attack.hitbox_offset_y = float(_baseline_melee.get("hitbox_offset_y", -115.0))
	melee_attack.can_hit_props = bool(_baseline_melee.get("can_hit_props", false))
	melee_attack.check_obstacles = bool(_baseline_melee.get("check_obstacles", true))
	melee_attack.obstacle_collision_mask = int(_baseline_melee.get("obstacle_collision_mask", 2))
	melee_attack._update_hitbox_transform()


func _should_use_close_palm() -> bool:
	if player_target == null or not is_instance_valid(player_target):
		return false
	return absf(player_target.global_position.x - global_position.x) <= close_palm_range


func _select_attack_mode(dist_x: float) -> String:
	if dist_x <= 50.0:
		return "close_palm"

	match combat_style:
		"orator":
			if dist_x > 75.0:
				return "amplified_call"
			elif dist_x > 55.0:
				return "thrust_kick"
			return "close_palm"
		"brawler":
			if dist_x > 95.0:
				return "amplified_call"
			elif dist_x > 72.0:
				return "bible_slam"
			elif dist_x > 50.0:
				return "thrust_kick"
			return "close_palm"
		"guardian":
			if _counter_attack_queued:
				_counter_attack_queued = false
				return "bible_slam" if dist_x > 65.0 else "thrust_kick"
			if dist_x > 95.0:
				return "amplified_call"
			elif dist_x > 70.0:
				return "thrust_kick"
			return "close_palm"
		_: # balanced (default)
			if dist_x > 90.0:
				return "amplified_call"
			elif dist_x > 68.0:
				return "thrust_kick"
			return "close_palm"


func _trigger_attack() -> void:
	if melee_attack == null:
		return
	if _baseline_melee.is_empty():
		_save_melee_baseline()

	current_state = State.ATTACKING
	melee_attack.target_group = "player"
	melee_attack.can_hit_props = false
	melee_attack.check_obstacles = true
	melee_attack.obstacle_collision_mask = 2
	melee_attack.can_knockdown = false

	var dist_x: float = absf(player_target.global_position.x - global_position.x) if (player_target != null and is_instance_valid(player_target)) else 100.0
	var selected_mode: String = _select_attack_mode(dist_x)
	_last_attack_mode = selected_mode

	match selected_mode:
		"close_palm":
			_play_anim("punch")
			melee_attack.damage = close_palm_damage
			melee_attack.horizontal_range = close_palm_range + 8.0
			melee_attack.depth_tolerance = 24.0
			melee_attack.active_duration = amplified_call_active_duration
			melee_attack.knockback_force = close_palm_knockback
			melee_attack.hitstun_duration = close_palm_hitstun
			melee_attack.can_knockdown = false
			melee_attack.impact_profile = "punch"
			melee_attack.preferred_regions = ["upper_torso"]
			melee_attack.hitbox_offset_y = -112.0

		"thrust_kick":
			_play_anim("kick")
			melee_attack.damage = kick_damage
			melee_attack.horizontal_range = kick_range
			melee_attack.depth_tolerance = 24.0
			melee_attack.active_duration = amplified_call_active_duration
			melee_attack.knockback_force = kick_knockback
			melee_attack.hitstun_duration = kick_hitstun
			melee_attack.can_knockdown = false
			melee_attack.impact_profile = "kick"
			melee_attack.preferred_regions = ["lower_torso", "legs"]
			melee_attack.hitbox_offset_y = -95.0

		"bible_slam":
			_play_anim("heavy")
			melee_attack.damage = heavy_damage
			melee_attack.horizontal_range = heavy_range
			melee_attack.depth_tolerance = 28.0
			melee_attack.active_duration = amplified_call_active_duration + 0.04
			melee_attack.knockback_force = heavy_knockback
			melee_attack.hitstun_duration = heavy_hitstun
			melee_attack.can_knockdown = true
			melee_attack.impact_profile = "heavy"
			melee_attack.preferred_regions = ["upper_torso", "head"]
			melee_attack.hitbox_offset_y = -118.0

		"amplified_call", _:
			_play_anim("preach")
			melee_attack.damage = amplified_call_damage
			melee_attack.horizontal_range = amplified_call_range
			melee_attack.depth_tolerance = amplified_call_depth_tolerance
			melee_attack.active_duration = amplified_call_active_duration
			melee_attack.knockback_force = amplified_call_knockback
			melee_attack.hitstun_duration = amplified_call_hitstun
			melee_attack.can_knockdown = false
			melee_attack.impact_profile = "punch"
			melee_attack.preferred_regions = ["upper_torso", "head"]
			melee_attack.hitbox_offset_y = -126.0
			_spawn_sonic_wave_vfx()
			CombatFeedback.play_sound(self, CALL_SFX_PATH, -4.0, 0.04)
			_try_speak_from_pool(PREACH_COMBAT_LINES, 0.85, 4.2)

	if selected_mode != "amplified_call":
		_try_speak_from_pool(PREACH_COMBAT_LINES, 0.45, 4.0)

	melee_attack.execute_attack(facing_direction)


func _spawn_sonic_wave_vfx() -> void:
	_clear_sonic_wave_vfx()
	if visual_root == null:
		return

	var sf := SpriteFrames.new()
	sf.add_animation(&"wave")
	sf.set_animation_loop(&"wave", false)
	sf.set_animation_speed(&"wave", 14.0)
	for path in SONIC_WAVE_PATHS:
		if ResourceLoader.exists(path):
			var tex := load(path) as Texture2D
			if tex != null:
				sf.add_frame(&"wave", tex)
	if sf.get_frame_count(&"wave") == 0:
		return

	var wave := AnimatedSprite2D.new()
	wave.name = "SonicWaveVFX"
	wave.sprite_frames = sf
	wave.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	wave.centered = false
	wave.position = Vector2(30.0, -172.0)
	wave.scale = Vector2(0.85, 0.85)
	wave.animation_finished.connect(func() -> void:
		if is_instance_valid(wave):
			wave.queue_free()
		if _active_sonic_vfx == wave:
			_active_sonic_vfx = null
	)
	visual_root.add_child(wave)
	_active_sonic_vfx = wave
	wave.play(&"wave")


func _process_flanking(delta: float) -> void:
	super._process_flanking(delta)
	if player_target != null and is_instance_valid(player_target):
		var held: Node = player_target.get_node_or_null("Visual/HeldItemComponent")
		if held != null and held.has_method("is_holding_item") and bool(held.call("is_holding_item")):
			var dy: float = absf(global_position.y - player_target.global_position.y)
			if dy < 28.0:
				velocity.y += (speed_y * 0.4) if global_position.y >= player_target.global_position.y else -(speed_y * 0.4)


func _physics_process(delta: float) -> void:
	if _speech_cooldown > 0.0:
		_speech_cooldown = maxf(0.0, _speech_cooldown - delta)
	super._physics_process(delta)


func _try_speak_from_pool(pool: Array[String], chance: float = 0.5, duration: float = 4.0) -> void:
	if pool.is_empty() or _speech_cooldown > 0.0 or not is_inside_tree():
		return
	if health_component != null and health_component.is_dead:
		return
	if randf() > chance:
		return
	var candidates: Array[String] = []
	for line in pool:
		if line != _last_speech_line:
			candidates.append(line)
	if candidates.is_empty():
		candidates = pool
	var chosen: String = candidates[randi() % candidates.size()]
	_last_speech_line = chosen
	_speech_cooldown = randf_range(5.0, 7.5)
	_show_speech_bubble(chosen, duration)


func _show_speech_bubble(dialogue_text: String, duration: float = 4.0) -> void:
	_clear_speech_bubble()
	if not is_inside_tree():
		return
	_speech_bubble = PanelContainer.new()
	_speech_bubble.name = "PreacherSpeechBubble"
	_speech_bubble.position = Vector2(-210.0, -345.0)
	_speech_bubble.custom_minimum_size = Vector2(420.0, 68.0)
	_speech_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speech_bubble.z_index = 120
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.97, 0.94, 0.84, 0.96)
	style.border_color = Color(0.14, 0.12, 0.18, 1.0)
	style.set_border_width_all(3)
	style.set_corner_radius_all(12)
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	_speech_bubble.add_theme_stylebox_override("panel", style)
	var speech := Label.new()
	speech.text = dialogue_text
	speech.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	speech.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if ARCADE_FONT != null:
		speech.add_theme_font_override("font", ARCADE_FONT)
	speech.add_theme_font_size_override("font_size", 20)
	speech.add_theme_color_override("font_color", Color(0.12, 0.08, 0.06, 1.0))
	speech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_speech_bubble.add_child(speech)
	add_child(_speech_bubble)
	var bubble_ref: WeakRef = weakref(_speech_bubble)
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.create_timer(duration).timeout.connect(func() -> void:
			var bubble: PanelContainer = bubble_ref.get_ref() as PanelContainer
			if bubble != null and is_instance_valid(bubble):
				bubble.queue_free()
		)


func _clear_speech_bubble() -> void:
	if _speech_bubble != null and is_instance_valid(_speech_bubble):
		_speech_bubble.queue_free()
	_speech_bubble = null


func _clear_sonic_wave_vfx() -> void:
	if _active_sonic_vfx != null and is_instance_valid(_active_sonic_vfx):
		_active_sonic_vfx.queue_free()
	_active_sonic_vfx = null


func _on_attack_ended() -> void:
	_restore_melee_baseline()
	super._on_attack_ended()


func _on_damaged(amount: float) -> void:
	_clear_sonic_wave_vfx()
	_restore_melee_baseline()
	_try_speak_from_pool(PREACH_HURT_LINES, 0.35, 2.2)
	super._on_damaged(amount)


func _on_damaged_info(info: RefCounted) -> void:
	_clear_sonic_wave_vfx()
	_restore_melee_baseline()
	_try_speak_from_pool(PREACH_HURT_LINES, 0.35, 2.2)
	super._on_damaged_info(info)


func _on_died() -> void:
	_clear_sonic_wave_vfx()
	_clear_speech_bubble()
	_restore_melee_baseline()
	super._on_died()


func get_last_attack_mode() -> String:
	return _last_attack_mode
