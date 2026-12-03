class_name PlayerController
extends CharacterBody2D

## Controlador Oficial do Jogador Arcade Beat 'em Up 2.5D (Projeto Sakas)
## Gerencia locomoção 2.5D, sistema de combo com um único botão, buffer de entrada,
## reações físicas de impacto (Hurt, Knockback, Fall, Downed, Getup), guarda e
## Golpe Especial global cinematográfico.

## Sinal emitido quando a posição ou movimento do jogador é atualizado (útil para HUD/depuração)
signal player_moved(current_position: Vector2, current_velocity: Vector2)

## Sinal emitido quando o estado visual/ação do jogador muda
signal state_changed(new_state: String)

## Sinal emitido quando a contagem de acertos em combo é atualizada
signal combo_changed(hits: int)

## Sinal emitido quando a barra de golpe especial é atualizada
signal special_changed(current: float, max_special: float)

## Sinal emitido quando o jogador gasta uma ficha e renasce (Drop-in Continue Arcade)
signal player_respawned(continues_left: int)

## Estados de combate do herói
enum CombatState {
	NORMAL,
	ATTACKING,
	HURT,
	FALL,
	DOWNED,
	GETUP,
	SPECIAL,
	DEAD
}

## Dados e atributos do herói configuráveis via Resource (.tres)
@export var hero_data: Resource = null

## Velocidade base de deslocamento horizontal (pixels por segundo)
@export var speed_x: float = 260.0

## Velocidade de deslocamento vertical (em profundidade)
@export var speed_y: float = 190.0

## Limites manuais opcionais da área caminhável
@export var enable_manual_bounds: bool = false
@export var walkable_bounds: Rect2 = Rect2(Vector2(60, 360), Vector2(1160, 260))

## Parâmetros físicos do salto 2.5D
@export var jump_force: float = 460.0
@export var jump_gravity: float = 1350.0

## Parâmetros do Dash Evasivo (Exclusivo do Gabriel)
@export var dash_distance: float = 270.0
@export var dash_duration: float = 0.34
@export var dash_invulnerable_duration: float = 0.12
@export var dash_cooldown: float = 0.80
@export var dash_recovery_duration: float = 0.08

const AttackDataClass = preload("res://scripts/combat/attack_data.gd")
const DamageInfoClass = preload("res://scripts/combat/damage_info.gd")
const CombatFeedbackClass = preload("res://scripts/combat/combat_feedback.gd")
const SpecialPresentationClass = preload("res://scripts/combat/special_presentation.gd")
const ImpactZonesClass = preload("res://scripts/combat/impact_zones.gd")
const PlayerBulletClass = preload("res://scripts/actors/projectiles/player_bullet.gd")

## Referências internas
@onready var visual_root: Node2D = $Visual
@onready var anim_sprite: AnimatedSprite2D = $Visual/AnimatedSprite2D
@onready var health_component: HealthComponent = $HealthComponent
@onready var melee_attack: MeleeAttack = $MeleeAttack
@onready var punch_visual: Node2D = $Visual/PunchVisual

var facing_direction: float = 1.0
var combat_state: CombatState = CombatState.NORMAL

var _hurt_timer: float = 0.0
var _state_timer: float = 0.0
var _hitstop_timer: float = 0.0
var _is_invulnerable: bool = false
var _input_buffered: bool = false
var _gabriel_step3_confirmed: bool = false
var _is_contextual_melee: bool = false

# Controle do sistema de combos com botão único (Combo 1 -> Combo 2 -> Combo 3 -> Finisher)
var _combo_step: int = 0
var _combo_window_timer: float = 0.0
var _current_attack_anim: StringName = &"punch"
var _combo_attacks: Array[Resource] = []

# Controle do salto vertical 2.5D (Visual se projeta para cima, mantendo os pés na colisão de solo)
var _is_jumping: bool = false
var _jump_v_velocity: float = 0.0

# Controle de guarda
var _is_guarding: bool = false

# Controle de bloqueio durante QTE
var _is_qte_locked: bool = false
var _cutscene_walk_override: bool = false

# Controle do Dash Evasivo (Gabriel)
var _is_dashing: bool = false
var _dash_count: int = 0
var _dash_timer: float = 0.0
var _dash_cooldown_timer: float = 0.0
var _dash_direction: Vector2 = Vector2.RIGHT
var _dash_afterimage_timer: float = 0.0
const DASH_AFTERIMAGE_INTERVAL: float = 0.068

# Interação contextual: J vira interação apenas quando há um objeto ao alcance.
var _nearby_interactable: Node = null

# Configuração oficial do golpe especial e balanceamento arcade
const SPECIAL_MAX_CHARGE: float = 100.0
const SPECIAL_INITIAL_CHARGE: float = 0.0
const SPECIAL_CHARGE_PER_HIT: float = 3.5

# Sistema de combos e medidor de golpe especial da HUD
var combo_hits: int = 0
var current_special: float = SPECIAL_INITIAL_CHARGE
var max_special: float = SPECIAL_MAX_CHARGE

# Sistema de Continues Arcade (padrão 1 ficha inicial)
var current_continues: int = 1
var is_respawning: bool = false
var _respawn_tween: Tween = null

# Modificadores de atributos
var _str_mult: float = 1.0
var _spd_mult: float = 1.0
var _tec_mult: float = 1.0
var _spawn_input_cooldown: float = 0.20


func _flush_action_inputs() -> void:
	for action in ["jump", "attack_aerial", "attack", "attack_punch", "attack_special", "special", "guard", "ui_accept", "ui_select"]:
		if InputMap.has_action(action) and Input.is_action_pressed(action):
			Input.action_release(action)


func _ready() -> void:
	_spawn_input_cooldown = 0.20
	_flush_action_inputs()
	add_to_group("actors")
	add_to_group("player")
	add_to_group("damageable")
	_ensure_fallback_inputs()

	var session = get_node_or_null("/root/GameSession")
	var char_id: String = ""
	if session != null and "selected_character_id" in session and session.selected_character_id != "":
		char_id = str(session.selected_character_id).to_lower()
	elif hero_data != null and "hero_id" in hero_data and hero_data.hero_id != "":
		char_id = str(hero_data.hero_id).to_lower()
	else:
		char_id = "guilherme"

	if hero_data == null or (session != null and "selected_character_id" in session and session.selected_character_id != "" and hero_data.hero_id.to_lower() != char_id):
		var hero_path := "res://resources/heroes/%s_data.tres" % char_id
		if ResourceLoader.exists(hero_path):
			hero_data = load(hero_path)
		elif ResourceLoader.exists("res://resources/heroes/guilherme_data.tres"):
			hero_data = load("res://resources/heroes/guilherme_data.tres")

	var frames_path := "res://resources/characters/%s_sprite_frames.tres" % char_id
	if ResourceLoader.exists(frames_path) and anim_sprite != null:
		anim_sprite.sprite_frames = load(frames_path)

	if hero_data != null:
		if "speed_x" in hero_data:
			speed_x = hero_data.speed_x
		if "speed_y" in hero_data:
			speed_y = hero_data.speed_y
		if "jump_force" in hero_data:
			jump_force = hero_data.jump_force
		if "jump_gravity" in hero_data:
			jump_gravity = hero_data.jump_gravity
		if "special_max_charge" in hero_data:
			max_special = hero_data.special_max_charge
		if "special_initial_charge" in hero_data:
			current_special = hero_data.special_initial_charge
		if "dash_distance" in hero_data:
			dash_distance = hero_data.dash_distance
		if "dash_duration" in hero_data:
			dash_duration = hero_data.dash_duration
		if "dash_invulnerable_duration" in hero_data:
			dash_invulnerable_duration = hero_data.dash_invulnerable_duration
		if "dash_cooldown" in hero_data:
			dash_cooldown = hero_data.dash_cooldown
		if "dash_recovery_duration" in hero_data:
			dash_recovery_duration = hero_data.dash_recovery_duration

	if session != null and "current_continues" in session:
		current_continues = int(session.current_continues)

	if health_component != null:
		health_component.damaged.connect(_on_damaged)
		health_component.died.connect(_on_died)

	if melee_attack != null:
		melee_attack.attack_started.connect(_on_attack_started)
		melee_attack.attack_ended.connect(_on_attack_ended)
		if not melee_attack.target_hit.is_connected(_on_melee_target_hit):
			melee_attack.target_hit.connect(_on_melee_target_hit)
		if not melee_attack.attack_phase_changed.is_connected(_on_attack_phase_changed):
			melee_attack.attack_phase_changed.connect(_on_attack_phase_changed)

	if visual_root != null and visual_root.get_node_or_null("MuzzleMarker") == null:
		var marker := Marker2D.new()
		marker.name = "MuzzleMarker"
		marker.position = Vector2(74.0, -172.0)
		visual_root.add_child(marker)

	if punch_visual != null:
		punch_visual.visible = false

	if anim_sprite != null:
		anim_sprite.play("idle")
		if not anim_sprite.animation_finished.is_connected(_on_anim_sprite_animation_finished):
			anim_sprite.animation_finished.connect(_on_anim_sprite_animation_finished)

	_apply_character_stat_modifiers()
	_build_combo_chain()

	if get_node_or_null("GrenadeHandler") == null:
		var gh_script: GDScript = load("res://scripts/actors/grenade_handler.gd") as GDScript
		if gh_script != null:
			var gh: Node = gh_script.new()
			gh.name = "GrenadeHandler"
			add_child(gh)


func is_gabriel() -> bool:
	if hero_data != null and hero_data.hero_id.to_lower() == "gabriel":
		return true
	var session = get_node_or_null("/root/GameSession")
	if session != null and "selected_character_id" in session:
		return str(session.selected_character_id).to_lower() == "gabriel"
	return false


## Aplica os modificadores de Força, Velocidade e Técnica da sessão
func _apply_character_stat_modifiers() -> void:
	var session = get_node_or_null("/root/GameSession")
	var char_id: String = "guilherme"
	if session != null and "selected_character_id" in session and session.selected_character_id != "":
		char_id = str(session.selected_character_id).to_lower()
	elif hero_data != null and hero_data.hero_id != "":
		char_id = hero_data.hero_id.to_lower()

	_str_mult = 1.0
	_spd_mult = 1.0
	_tec_mult = 1.0

	if session != null and session.has_method("get_strength_multiplier"):
		_str_mult = session.get_strength_multiplier(char_id)
		_spd_mult = session.get_speed_multiplier(char_id)
		_tec_mult = session.get_technique_multiplier(char_id)
	else:
		match char_id:
			"gabriel":
				_str_mult = 0.80
				_spd_mult = 1.30
				_tec_mult = 1.00
			"alessandro":
				_str_mult = 0.90
				_spd_mult = 1.10
				_tec_mult = 1.24
			"emmanuelle":
				_str_mult = 1.20
				_spd_mult = 0.90
				_tec_mult = 0.92
			_:
				_str_mult = 1.00
				_spd_mult = 1.00
				_tec_mult = 1.00

	# Aplica modificadores de velocidade de locomoção
	speed_x *= _spd_mult
	speed_y *= _spd_mult

	# Aplica modificadores de combate
	if melee_attack != null:
		melee_attack.depth_tolerance *= _tec_mult
		if _tec_mult > 0.0:
			melee_attack.attack_cooldown /= _tec_mult


## Monta a sequência contextual de 4 ataques do combo principal
func _build_combo_chain() -> void:
	_combo_attacks.clear()

	if is_gabriel():
		# 1. Gabriel Combo 1: Disparo Rápido (1 projétil)
		var g_atk1: Resource = AttackDataClass.new()
		g_atk1.set("attack_id", "gabriel_shot_1")
		g_atk1.set("animation", &"shot_1")
		g_atk1.set("startup", hero_data.punch1_startup if hero_data and "punch1_startup" in hero_data else 0.03)
		g_atk1.set("active", hero_data.punch1_active if hero_data and "punch1_active" in hero_data else 0.08)
		g_atk1.set("recovery", (hero_data.punch1_recovery if hero_data and "punch1_recovery" in hero_data else 0.12) / maxf(0.1, _tec_mult))
		g_atk1.set("damage", (hero_data.punch1_damage if hero_data and "punch1_damage" in hero_data else 17.5) * _str_mult)
		g_atk1.set("horizontal_range", hero_data.punch1_range if hero_data and "punch1_range" in hero_data else 350.0)
		g_atk1.set("depth_tolerance", (hero_data.punch1_depth_tolerance if hero_data and "punch1_depth_tolerance" in hero_data else 24.0) * _tec_mult)
		g_atk1.set("hitstun", hero_data.punch1_hitstun if hero_data and "punch1_hitstun" in hero_data else 0.20)
		g_atk1.set("knockback", hero_data.punch1_knockback if hero_data and "punch1_knockback" in hero_data else 30.0)
		g_atk1.set("hitstop_frames", hero_data.punch1_hitstop_frames if hero_data and "punch1_hitstop_frames" in hero_data else 2)
		g_atk1.set("combo_index", 0)
		g_atk1.set("combo_window", (hero_data.punch1_combo_window if hero_data and "punch1_combo_window" in hero_data else 0.45) * _tec_mult)
		g_atk1.set("can_knockdown", false)
		g_atk1.set("impact_profile", "punch")
		g_atk1.set("is_projectile", true)
		g_atk1.set("projectile_count", 1)
		g_atk1.set("projectile_interval", 0.0)
		g_atk1.preferred_regions.assign(["head", "upper_torso"])
		g_atk1.hitbox_offset_y = hero_data.punch1_hitbox_offset_y if hero_data and "punch1_hitbox_offset_y" in hero_data else -125.0
		_combo_attacks.append(g_atk1)

		# 2. Gabriel Combo 2: Rajada Dupla (2 projéteis semiautomáticos)
		var g_atk2: Resource = AttackDataClass.new()
		g_atk2.set("attack_id", "gabriel_shot_2")
		g_atk2.set("animation", &"shot_2")
		g_atk2.set("startup", hero_data.punch2_startup if hero_data and "punch2_startup" in hero_data else 0.04)
		g_atk2.set("active", hero_data.punch2_active if hero_data and "punch2_active" in hero_data else 0.10)
		g_atk2.set("recovery", (hero_data.punch2_recovery if hero_data and "punch2_recovery" in hero_data else 0.15) / maxf(0.1, _tec_mult))
		g_atk2.set("damage", (hero_data.punch2_damage if hero_data and "punch2_damage" in hero_data else 17.5) * _str_mult)
		g_atk2.set("horizontal_range", hero_data.punch2_range if hero_data and "punch2_range" in hero_data else 370.0)
		g_atk2.set("depth_tolerance", (hero_data.punch2_depth_tolerance if hero_data and "punch2_depth_tolerance" in hero_data else 26.0) * _tec_mult)
		g_atk2.set("hitstun", hero_data.punch2_hitstun if hero_data and "punch2_hitstun" in hero_data else 0.22)
		g_atk2.set("knockback", hero_data.punch2_knockback if hero_data and "punch2_knockback" in hero_data else 45.0)
		g_atk2.set("hitstop_frames", hero_data.punch2_hitstop_frames if hero_data and "punch2_hitstop_frames" in hero_data else 2)
		g_atk2.set("combo_index", 1)
		g_atk2.set("combo_window", (hero_data.punch2_combo_window if hero_data and "punch2_combo_window" in hero_data else 0.48) * _tec_mult)
		g_atk2.set("can_knockdown", false)
		g_atk2.set("impact_profile", "punch")
		g_atk2.set("is_projectile", true)
		g_atk2.set("projectile_count", 2)
		g_atk2.set("projectile_interval", 0.16)
		g_atk2.preferred_regions.assign(["upper_torso", "head"])
		g_atk2.hitbox_offset_y = hero_data.punch2_hitbox_offset_y if hero_data and "punch2_hitbox_offset_y" in hero_data else -110.0
		_combo_attacks.append(g_atk2)

		# 3. Gabriel Combo 3: Pistolada / Coronhada (Corpo a corpo físico)
		var g_atk3: Resource = AttackDataClass.new()
		g_atk3.set("attack_id", "gabriel_whip_3")
		g_atk3.set("animation", &"kick")
		g_atk3.set("startup", hero_data.kick3_startup if hero_data and "kick3_startup" in hero_data else 0.03)
		g_atk3.set("active", hero_data.kick3_active if hero_data and "kick3_active" in hero_data else 0.10)
		g_atk3.set("recovery", (hero_data.kick3_recovery if hero_data and "kick3_recovery" in hero_data else 0.16) / maxf(0.1, _tec_mult))
		g_atk3.set("damage", (hero_data.kick3_damage if hero_data and "kick3_damage" in hero_data else 15.0) * _str_mult)
		g_atk3.set("horizontal_range", hero_data.kick3_range if hero_data and "kick3_range" in hero_data else 75.0)
		g_atk3.set("depth_tolerance", (hero_data.kick3_depth_tolerance if hero_data and "kick3_depth_tolerance" in hero_data else 28.0) * _tec_mult)
		g_atk3.set("hitstun", hero_data.kick3_hitstun if hero_data and "kick3_hitstun" in hero_data else 0.25)
		g_atk3.set("knockback", hero_data.kick3_knockback if hero_data and "kick3_knockback" in hero_data else 60.0)
		g_atk3.set("hitstop_frames", hero_data.kick3_hitstop_frames if hero_data and "kick3_hitstop_frames" in hero_data else 3)
		g_atk3.set("combo_index", 2)
		g_atk3.set("combo_window", (hero_data.kick3_combo_window if hero_data and "kick3_combo_window" in hero_data else 0.50) * _tec_mult)
		g_atk3.set("can_knockdown", false)
		g_atk3.set("impact_profile", "punch")
		g_atk3.set("is_projectile", false)
		g_atk3.preferred_regions.assign(["upper_torso", "head"])
		g_atk3.hitbox_offset_y = hero_data.kick3_hitbox_offset_y if hero_data and "kick3_hitbox_offset_y" in hero_data else -90.0
		_combo_attacks.append(g_atk3)

		# 4. Gabriel Combo 4: Rajada Final (1 projétil com Knockdown)
		var g_atk4: Resource = AttackDataClass.new()
		g_atk4.set("attack_id", "gabriel_blast_4")
		g_atk4.set("animation", &"heavy")
		g_atk4.set("startup", hero_data.heavy4_startup if hero_data and "heavy4_startup" in hero_data else 0.05)
		g_atk4.set("active", hero_data.heavy4_active if hero_data and "heavy4_active" in hero_data else 0.12)
		g_atk4.set("recovery", (hero_data.heavy4_recovery if hero_data and "heavy4_recovery" in hero_data else 0.32) / maxf(0.1, _tec_mult))
		g_atk4.set("damage", (hero_data.heavy4_damage if hero_data and "heavy4_damage" in hero_data else 30.0) * _str_mult)
		g_atk4.set("horizontal_range", hero_data.heavy4_range if hero_data and "heavy4_range" in hero_data else 400.0)
		g_atk4.set("depth_tolerance", (hero_data.heavy4_depth_tolerance if hero_data and "heavy4_depth_tolerance" in hero_data else 30.0) * _tec_mult)
		g_atk4.set("hitstun", hero_data.heavy4_hitstun if hero_data and "heavy4_hitstun" in hero_data else 0.35)
		g_atk4.set("knockback", hero_data.heavy4_knockback if hero_data and "heavy4_knockback" in hero_data else 140.0)
		g_atk4.set("hitstop_frames", hero_data.heavy4_hitstop_frames if hero_data and "heavy4_hitstop_frames" in hero_data else 5)
		g_atk4.set("combo_index", 3)
		g_atk4.set("combo_window", 0.0)
		g_atk4.set("can_knockdown", true)
		g_atk4.set("impact_profile", "finisher")
		g_atk4.set("is_projectile", true)
		g_atk4.set("projectile_count", 1)
		g_atk4.set("projectile_interval", 0.0)
		g_atk4.preferred_regions.assign(["upper_torso", "head"])
		g_atk4.hitbox_offset_y = hero_data.heavy4_hitbox_offset_y if hero_data and "heavy4_hitbox_offset_y" in hero_data else -120.0
		_combo_attacks.append(g_atk4)
		return

	# 1. Combo 1: Jab Rápido (Soco)
	var atk1: Resource = AttackDataClass.new()
	atk1.set("attack_id", "punch_1")
	atk1.set("animation", &"punch")
	atk1.set("startup", hero_data.punch1_startup if hero_data and "punch1_startup" in hero_data else 0.04)
	atk1.set("active", hero_data.punch1_active if hero_data and "punch1_active" in hero_data else 0.12)
	atk1.set("recovery", (hero_data.punch1_recovery if hero_data and "punch1_recovery" in hero_data else 0.22) / maxf(0.1, _tec_mult))
	atk1.set("damage", (hero_data.punch1_damage if hero_data and "punch1_damage" in hero_data else 10.0) * _str_mult)
	atk1.set("horizontal_range", hero_data.punch1_range if hero_data and "punch1_range" in hero_data else 85.0)
	atk1.set("depth_tolerance", (hero_data.punch1_depth_tolerance if hero_data and "punch1_depth_tolerance" in hero_data else 26.0) * _tec_mult)
	atk1.set("hitstun", hero_data.punch1_hitstun if hero_data and "punch1_hitstun" in hero_data else 0.22)
	atk1.set("knockback", hero_data.punch1_knockback if hero_data and "punch1_knockback" in hero_data else 40.0)
	atk1.set("hitstop_frames", hero_data.punch1_hitstop_frames if hero_data and "punch1_hitstop_frames" in hero_data else 3)
	atk1.set("combo_index", 0)
	atk1.set("combo_window", (hero_data.punch1_combo_window if hero_data and "punch1_combo_window" in hero_data else 0.42) * _tec_mult)
	atk1.set("can_knockdown", false)
	atk1.set("impact_profile", "punch")
	atk1.preferred_regions.assign(["head", "upper_torso"])
	atk1.hitbox_offset_y = hero_data.punch1_hitbox_offset_y if hero_data and "punch1_hitbox_offset_y" in hero_data else -125.0
	_combo_attacks.append(atk1)

	# 2. Combo 2: Cruzado / Segundo Soco (Punch 2)
	var atk2: Resource = AttackDataClass.new()
	atk2.set("attack_id", "punch_2")
	atk2.set("animation", &"punch")
	atk2.set("startup", hero_data.punch2_startup if hero_data and "punch2_startup" in hero_data else 0.04)
	atk2.set("active", hero_data.punch2_active if hero_data and "punch2_active" in hero_data else 0.12)
	atk2.set("recovery", (hero_data.punch2_recovery if hero_data and "punch2_recovery" in hero_data else 0.22) / maxf(0.1, _tec_mult))
	atk2.set("damage", (hero_data.punch2_damage if hero_data and "punch2_damage" in hero_data else 15.0) * _str_mult)
	atk2.set("horizontal_range", hero_data.punch2_range if hero_data and "punch2_range" in hero_data else 90.0)
	atk2.set("depth_tolerance", (hero_data.punch2_depth_tolerance if hero_data and "punch2_depth_tolerance" in hero_data else 26.0) * _tec_mult)
	atk2.set("hitstun", hero_data.punch2_hitstun if hero_data and "punch2_hitstun" in hero_data else 0.25)
	atk2.set("knockback", hero_data.punch2_knockback if hero_data and "punch2_knockback" in hero_data else 55.0)
	atk2.set("hitstop_frames", hero_data.punch2_hitstop_frames if hero_data and "punch2_hitstop_frames" in hero_data else 3)
	atk2.set("combo_index", 1)
	atk2.set("combo_window", (hero_data.punch2_combo_window if hero_data and "punch2_combo_window" in hero_data else 0.45) * _tec_mult)
	atk2.set("can_knockdown", false)
	atk2.set("impact_profile", "punch")
	atk2.preferred_regions.assign(["upper_torso", "head"])
	atk2.hitbox_offset_y = hero_data.punch2_hitbox_offset_y if hero_data and "punch2_hitbox_offset_y" in hero_data else -110.0
	_combo_attacks.append(atk2)

	# 3. Combo 3: Chute no Tronco (Kick)
	var atk3: Resource = AttackDataClass.new()
	atk3.set("attack_id", "kick_3")
	atk3.set("animation", &"kick")
	atk3.set("startup", hero_data.kick3_startup if hero_data and "kick3_startup" in hero_data else 0.05)
	atk3.set("active", hero_data.kick3_active if hero_data and "kick3_active" in hero_data else 0.15)
	atk3.set("recovery", (hero_data.kick3_recovery if hero_data and "kick3_recovery" in hero_data else 0.25) / maxf(0.1, _tec_mult))
	atk3.set("damage", (hero_data.kick3_damage if hero_data and "kick3_damage" in hero_data else 20.0) * _str_mult)
	atk3.set("horizontal_range", hero_data.kick3_range if hero_data and "kick3_range" in hero_data else 105.0)
	atk3.set("depth_tolerance", (hero_data.kick3_depth_tolerance if hero_data and "kick3_depth_tolerance" in hero_data else 28.0) * _tec_mult)
	atk3.set("hitstun", hero_data.kick3_hitstun if hero_data and "kick3_hitstun" in hero_data else 0.30)
	atk3.set("knockback", hero_data.kick3_knockback if hero_data and "kick3_knockback" in hero_data else 85.0)
	atk3.set("hitstop_frames", hero_data.kick3_hitstop_frames if hero_data and "kick3_hitstop_frames" in hero_data else 4)
	atk3.set("combo_index", 2)
	atk3.set("combo_window", (hero_data.kick3_combo_window if hero_data and "kick3_combo_window" in hero_data else 0.48) * _tec_mult)
	atk3.set("can_knockdown", false)
	atk3.set("impact_profile", "kick")
	atk3.preferred_regions.assign(["lower_torso"])
	atk3.hitbox_offset_y = hero_data.kick3_hitbox_offset_y if hero_data and "kick3_hitbox_offset_y" in hero_data else -70.0
	_combo_attacks.append(atk3)

	# 4. Combo 4: Finisher / Gancho Pesado (Heavy - Causa Knockdown!)
	# Nota: O heavy só entra ~20% das vezes após o ciclo soco→cruzado→chute (ver _advance_combo_step)
	var atk4: Resource = AttackDataClass.new()
	atk4.set("attack_id", "finisher_4")
	atk4.set("animation", &"heavy")
	atk4.set("startup", hero_data.heavy4_startup if hero_data and "heavy4_startup" in hero_data else 0.06)
	atk4.set("active", hero_data.heavy4_active if hero_data and "heavy4_active" in hero_data else 0.20)
	atk4.set("recovery", (hero_data.heavy4_recovery if hero_data and "heavy4_recovery" in hero_data else 0.40) / maxf(0.1, _tec_mult))
	atk4.set("damage", (hero_data.heavy4_damage if hero_data and "heavy4_damage" in hero_data else 35.0) * _str_mult)
	atk4.set("horizontal_range", hero_data.heavy4_range if hero_data and "heavy4_range" in hero_data else 115.0)
	atk4.set("depth_tolerance", (hero_data.heavy4_depth_tolerance if hero_data and "heavy4_depth_tolerance" in hero_data else 30.0) * _tec_mult)
	atk4.set("hitstun", hero_data.heavy4_hitstun if hero_data and "heavy4_hitstun" in hero_data else 0.40)
	atk4.set("knockback", hero_data.heavy4_knockback if hero_data and "heavy4_knockback" in hero_data else 160.0)
	atk4.set("hitstop_frames", hero_data.heavy4_hitstop_frames if hero_data and "heavy4_hitstop_frames" in hero_data else 6)
	atk4.set("combo_index", 3)
	atk4.set("combo_window", 0.0)
	atk4.set("can_knockdown", true)
	atk4.set("impact_profile", "finisher")
	atk4.preferred_regions.assign(["upper_torso", "head"])
	atk4.hitbox_offset_y = hero_data.heavy4_hitbox_offset_y if hero_data and "heavy4_hitbox_offset_y" in hero_data else -120.0
	_combo_attacks.append(atk4)


var _saved_anim_speed_scale: float = 1.0


func is_in_hitstop() -> bool:
	return _hitstop_timer > 0.0


## Aplica hitstop local controlado no herói congelando física, animação e hitbox
func apply_hitstop(duration: float) -> void:
	if duration <= 0.0:
		return
	if _hitstop_timer <= 0.0 and anim_sprite != null:
		_saved_anim_speed_scale = anim_sprite.speed_scale if anim_sprite.speed_scale > 0.0 else 1.0
		anim_sprite.speed_scale = 0.0
	_hitstop_timer = maxf(_hitstop_timer, duration)
	if melee_attack != null and is_instance_valid(melee_attack):
		melee_attack.apply_hitstop(duration)


func register_interactable(interactable: Node) -> void:
	if interactable != null and interactable.has_method("interact"):
		_nearby_interactable = interactable


func unregister_interactable(interactable: Node) -> void:
	if _nearby_interactable == interactable:
		_nearby_interactable = null


func _try_interact_with_nearby() -> bool:
	if not is_instance_valid(_nearby_interactable):
		_nearby_interactable = null
		return false

	if _nearby_interactable.has_method("interact"):
		return bool(_nearby_interactable.call("interact", self))
	return false


func _physics_process(delta: float) -> void:
	if _spawn_input_cooldown > 0.0:
		_spawn_input_cooldown = maxf(0.0, _spawn_input_cooldown - delta)
		_flush_action_inputs()

	# Hitstop do herói: pausa temporária de física e animação sem pausar a árvore
	if _hitstop_timer > 0.0:
		_hitstop_timer -= delta
		if _hitstop_timer <= 0.0:
			_hitstop_timer = 0.0
			if anim_sprite != null:
				anim_sprite.speed_scale = _saved_anim_speed_scale
		return

	if _hurt_timer > 0.0:
		_hurt_timer -= delta
		if _hurt_timer <= 0.0 and combat_state == CombatState.NORMAL:
			_restore_visual_modulation()

	# Se estiver derrotado, não processa comandos nem se move
	if health_component != null and health_component.is_dead:
		velocity = Vector2.ZERO
		move_and_slide()
		player_moved.emit(global_position, velocity)
		return

	# Se estiver travado em janela de QTE, congela movimento e ataques normais
	if _is_qte_locked:
		velocity = Vector2.ZERO
		move_and_slide()
		if not _cutscene_walk_override and anim_sprite != null and anim_sprite.animation != &"idle":
			anim_sprite.play("idle")
		player_moved.emit(global_position, velocity)
		return

	# Decrementa o tempo de recarga do Dash do Gabriel
	if _dash_cooldown_timer > 0.0:
		_dash_cooldown_timer = maxf(0.0, _dash_cooldown_timer - delta)
		if _dash_cooldown_timer <= 0.0:
			_dash_count = 0

	# Decrementa a janela de encadeamento de combo
	if _combo_window_timer > 0.0:
		_combo_window_timer -= delta
		if _combo_window_timer <= 0.0 and (melee_attack == null or not melee_attack.is_attacking):
			_combo_step = 0
			_gabriel_step3_confirmed = false
			if combo_hits > 0:
				combo_hits = 0
				combo_changed.emit(0)

	# Processa reações físicas de impacto no jogador
	match combat_state:
		CombatState.FALL:
			velocity = velocity.move_toward(Vector2.ZERO, 380.0 * delta)
			_state_timer -= delta
			move_and_slide()
			if _state_timer <= 0.0:
				combat_state = CombatState.DOWNED
				_state_timer = 0.32
				velocity = Vector2.ZERO
			player_moved.emit(global_position, velocity)
			return

		CombatState.DOWNED:
			velocity = Vector2.ZERO
			_state_timer -= delta
			move_and_slide()
			if _state_timer <= 0.0:
				combat_state = CombatState.GETUP
				_state_timer = 0.28
				if anim_sprite != null and anim_sprite.sprite_frames.has_animation("getup"):
					anim_sprite.play("getup")
			player_moved.emit(global_position, velocity)
			return

		CombatState.GETUP:
			velocity = Vector2.ZERO
			_state_timer -= delta
			move_and_slide()
			if _state_timer <= 0.0:
				combat_state = CombatState.NORMAL
				_restore_visual_modulation()
				if anim_sprite != null:
					anim_sprite.play("idle")
			player_moved.emit(global_position, velocity)
			return

		CombatState.HURT:
			velocity = velocity.move_toward(Vector2.ZERO, 350.0 * delta)
			_state_timer -= delta
			move_and_slide()
			if _state_timer <= 0.0:
				combat_state = CombatState.NORMAL
				_restore_visual_modulation()
				if anim_sprite != null:
					anim_sprite.play("idle")
			player_moved.emit(global_position, velocity)
			return

		CombatState.SPECIAL:
			velocity = Vector2.ZERO
			move_and_slide()
			player_moved.emit(global_position, velocity)
			return

		_:
			pass

	# Processa deslocamento do Dash Evasivo do Gabriel
	if _is_dashing:
		_dash_timer += delta
		if _dash_timer <= dash_invulnerable_duration:
			_is_invulnerable = true
		else:
			_is_invulnerable = false

		if _dash_timer < dash_duration:
			var t_norm: float = clampf(_dash_timer / maxf(dash_duration, 0.001), 0.0, 1.0)
			# Curva de aceleração explosiva: impulso vigoroso inicial (1.40x) com transição fluida
			var accel_factor: float = 1.40 - 0.80 * t_norm
			var base_spd_x: float = dash_distance / maxf(dash_duration, 0.001)
			var dash_spd_x: float = base_spd_x * accel_factor
			var dash_spd_y: float = dash_spd_x * (speed_y / maxf(speed_x, 1.0))
			velocity = Vector2(_dash_direction.x * dash_spd_x, _dash_direction.y * dash_spd_y)

			# Gera silhuetas residuais de sombra (Afterimage) durante o deslocamento
			_dash_afterimage_timer += delta
			if _dash_afterimage_timer >= DASH_AFTERIMAGE_INTERVAL:
				_dash_afterimage_timer -= DASH_AFTERIMAGE_INTERVAL
				_spawn_dash_afterimage()

			# Deslocamento contínuo: atravessa adversários livremente; colide com mundo e obstáculos
			move_and_slide()
			if enable_manual_bounds:
				_clamp_to_bounds()
		elif _dash_timer < dash_duration + dash_recovery_duration:
			_is_invulnerable = false
			velocity = velocity.move_toward(Vector2.ZERO, 3800.0 * delta)
			move_and_slide()
			if enable_manual_bounds:
				_clamp_to_bounds()
		else:
			_is_dashing = false
			_is_invulnerable = false
			velocity = Vector2.ZERO
			_resolve_dash_finish_overlap()
			state_changed.emit("Normal")
			if anim_sprite != null and not (health_component != null and health_component.is_dead):
				var inp: Vector2 = _get_movement_input()
				if inp != Vector2.ZERO:
					_update_animation("walk")
				else:
					_update_animation("idle")

		player_moved.emit(global_position, velocity)
		return

	# Processa física de salto 2.5D no nó Visual
	if _is_jumping:
		_jump_v_velocity += jump_gravity * delta
		if visual_root != null:
			visual_root.position.y += _jump_v_velocity * delta
			if visual_root.position.y >= 0.0:
				visual_root.position.y = 0.0
				_is_jumping = false
				_jump_v_velocity = 0.0
				if combat_state == CombatState.ATTACKING and (melee_attack == null or not melee_attack.is_attacking):
					combat_state = CombatState.NORMAL
					state_changed.emit("Normal")
				if melee_attack != null and not melee_attack.is_attacking:
					_update_animation("idle")

	# Leitura de comando de Guarda (fora de ataque e fora de salto aéreo)
	if not _is_jumping and (melee_attack == null or not melee_attack.is_attacking):
		if Input.is_action_pressed("guard"):
			_is_guarding = true
			velocity = Vector2.ZERO
			_update_animation("guard")
			move_and_slide()
			if enable_manual_bounds:
				_clamp_to_bounds()
			player_moved.emit(global_position, velocity)
			return
		else:
			_is_guarding = false

	# Atualiza a orientação (facing direction) caso haja movimento simultâneo a comandos de combate
	var pre_input_vector: Vector2 = _get_movement_input()
	if pre_input_vector.x != 0.0:
		_update_facing_direction(pre_input_vector.x)

	# Leitura de comandos de ataque e habilidades
	if not _is_guarding and _spawn_input_cooldown <= 0.0:
		# Botão Especial Exclusivo (O / Gamepad Y ou B)
		if Input.is_action_just_pressed("attack_special") or Input.is_action_just_pressed("special"):
			execute_special()
			return

		# Voadora do Personagem / Salto com Ataque Aéreo (Space / Gamepad A)
		if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("attack_aerial"):
			execute_aerial()
			return

		# Botão Principal de Golpe Básico / Combo de Pancadaria (J / Gamepad X ou R1)
		if Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("attack_punch"):
			if _try_interact_with_nearby():
				velocity = Vector2.ZERO
				return
			_on_attack_button_pressed()
			return

	# Se estiver executando ataque no solo, verifica se é Gabriel disparando em movimento
	if melee_attack != null and melee_attack.is_attacking and not _is_jumping and not _is_dashing:
		# Gabriel pode se mover e atirar simultaneamente nos passos 0 e 1 (disparo simples e duplo)
		if is_gabriel() and _combo_step in [0, 1] and not _is_contextual_melee:
			var move_input: Vector2 = _get_movement_input()
			if move_input != Vector2.ZERO:
				velocity.x = move_input.x * speed_x
				velocity.y = move_input.y * speed_y
				_update_facing_direction(move_input.x)
			else:
				velocity = Vector2.ZERO
			move_and_slide()
			if enable_manual_bounds:
				_clamp_to_bounds()
			player_moved.emit(global_position, velocity)
			return
		else:
			# Guilherme e ataques com comprometimento físico (Passo 2 Coronhada e Passo 3 Recuo pesado)
			velocity = Vector2.ZERO
			move_and_slide()
			if enable_manual_bounds:
				_clamp_to_bounds()
			player_moved.emit(global_position, velocity)
			return

	# Leitura do movimento dos eixos
	var input_vector: Vector2 = _get_movement_input()

	if input_vector != Vector2.ZERO:
		velocity.x = input_vector.x * speed_x
		velocity.y = input_vector.y * speed_y
		_update_facing_direction(input_vector.x)
		if not _is_jumping and (melee_attack == null or not melee_attack.is_attacking) and _hurt_timer <= 0.0:
			_update_animation("walk")
	else:
		velocity = Vector2.ZERO
		if not _is_jumping and (melee_attack == null or not melee_attack.is_attacking) and _hurt_timer <= 0.0:
			_update_animation("idle")

	move_and_slide()

	if enable_manual_bounds:
		_clamp_to_bounds()

	player_moved.emit(global_position, velocity)


## Processa o pressionamento do botão principal de ataque com suporte a combo e buffer
func _on_attack_button_pressed() -> void:
	if combat_state in [CombatState.FALL, CombatState.DOWNED, CombatState.GETUP, CombatState.SPECIAL, CombatState.DEAD]:
		return

	# Ao pressionar J perto de um consumível, a coleta tem prioridade sobre o combo.
	if _try_consume_nearby_pickup():
		return

	if melee_attack != null and melee_attack.is_attacking:
		if is_gabriel():
			# Gabriel: não cancela a recuperação do ataque; bufferiza o input
			_input_buffered = true
			return
		else:
			# Guilherme: se em startup ou ativo, bufferiza; na recuperação cancela imediatamente
			if melee_attack.is_active_window or melee_attack.current_phase in [MeleeAttack.Phase.STARTUP, MeleeAttack.Phase.ACTIVE]:
				_input_buffered = true
				return
			else:
				melee_attack.cancel_attack()
				_input_buffered = false
				if _combo_attacks.size() > 0:
					_combo_step = _advance_combo_step()
				_execute_combo_attack(_combo_step)
				return

	# Ataque contextual melee para Gabriel quando fora de combo ativo
	if _combo_window_timer <= 0.0 and is_gabriel():
		var melee_range: float = 85.0
		var depth_tol: float = 24.0
		if _combo_attacks.size() > 2 and _combo_attacks[2] != null:
			melee_range = float(_combo_attacks[2].get("horizontal_range"))
			depth_tol = float(_combo_attacks[2].get("depth_tolerance"))
		var enemy = _find_contextual_melee_enemy(melee_range, depth_tol)
		if enemy != null:
			if _execute_contextual_melee_attack():
				return

	# Avança no combo se estiver dentro da janela
	if _combo_window_timer > 0.0 and _combo_attacks.size() > 0:
		_combo_step = _advance_combo_step()
	else:
		_combo_step = 0
		_gabriel_step3_confirmed = false

	_execute_combo_attack(_combo_step)


## Busca inimigo vivo, alinhado em profundidade e à frente para golpe melee contextual
func _find_contextual_melee_enemy(melee_range: float = 85.0, depth_tol: float = 24.0) -> Node:
	var closest_enemy: Node = null
	var closest_dist: float = INF
	var tree := get_tree()
	if tree == null:
		return null
	var enemies := tree.get_nodes_in_group("enemies")
	for enemy in enemies:
		if enemy == null or not is_instance_valid(enemy):
			continue
		var enemy_health := _find_health_component(enemy)
		if enemy_health != null and enemy_health.is_dead:
			continue
		var enemy_node2d := enemy as Node2D
		if enemy_node2d == null:
			continue
		var enemy_pos := enemy_node2d.global_position
		# Verificação de profundidade (eixo Y)
		var dy := absf(enemy_pos.y - global_position.y)
		if dy > depth_tol:
			continue
		# Verificação de orientação e alcance horizontal (eixo X)
		var dx := (enemy_pos.x - global_position.x) * facing_direction
		if dx < -15.0 or dx > melee_range:
			continue
		var dist := global_position.distance_to(enemy_pos)
		if dist < closest_dist:
			closest_dist = dist
			closest_enemy = enemy
	return closest_enemy


## Executa o golpe contextual melee defensivo de Gabriel (não avança combo nem libera finalizer)
func _execute_contextual_melee_attack() -> bool:
	if melee_attack == null or _combo_attacks.size() <= 2:
		return false
	var atk: Resource = _combo_attacks[2]
	if atk == null:
		return false

	_is_contextual_melee = true
	_gabriel_step3_confirmed = false
	_combo_step = 2
	_combo_window_timer = 0.0
	_current_attack_anim = atk.get("animation")
	melee_attack.apply_attack_data(atk)

	if melee_attack.execute_attack(facing_direction):
		combat_state = CombatState.ATTACKING
		state_changed.emit("Pistolada")
		return true
	_is_contextual_melee = false
	return false


## Tenta consumir um item próximo. Retorna true somente quando um item foi consumido.
func _try_consume_nearby_pickup() -> bool:
	for pickup: Node in get_tree().get_nodes_in_group("health_pickups"):
		if not is_instance_valid(pickup) or not pickup.has_method("try_consume"):
			continue
		if bool(pickup.call("try_consume", self)):
			return true
	return false


## Avança o combo_step respeitando a regra de 20% de chance para o Heavy Finisher.
## Após o ciclo soco(0) → cruzado(1) → chute(2), o heavy(3) só entra ~20% das vezes.
## Nos demais passos a progressão é linear normal.
const HEAVY_FINISHER_CHANCE: float = 0.20

func _advance_combo_step() -> int:
	if _combo_attacks.is_empty():
		return 0
	# Se já está no último passo, reinicia
	if _combo_step >= _combo_attacks.size() - 1:
		_gabriel_step3_confirmed = false
		return 0
	var next_step: int = _combo_step + 1
	# Quando o próximo passo é o heavy/finalizer (step 3):
	if next_step == 3:
		if is_gabriel():
			# Gabriel só avança para o finisher se confirmou acerto físico do step 3 (pistolada)
			if _gabriel_step3_confirmed:
				_gabriel_step3_confirmed = false
				return 3
			else:
				_gabriel_step3_confirmed = false
				return 0  # Reinicia no disparo rápido (step 0)
		if randf() <= HEAVY_FINISHER_CHANCE:
			return 3
		else:
			return 0  # Reinicia no soco em vez de soltar o heavy
	return next_step


## Executa o ataque indexado do combo
func _execute_combo_attack(step: int) -> bool:
	if melee_attack == null or _combo_attacks.is_empty():
		return false

	if step < 0 or step >= _combo_attacks.size():
		step = 0
	_combo_step = step

	var atk: Resource = _combo_attacks[_combo_step]
	_current_attack_anim = atk.get("animation")
	melee_attack.apply_attack_data(atk)

	var holding_weapon: bool = _is_holding_combat_item()
	if holding_weapon:
		var held_combat: Node = get_node_or_null("HeldItemCombatComponent")
		if held_combat != null:
			var resolved_anim: StringName = &""
			if held_combat.has_method("resolve_attack_animation_name"):
				resolved_anim = held_combat.call("resolve_attack_animation_name") as StringName
			if resolved_anim == &"":
				var weapon_profile: Resource = held_combat.get("current_profile") as Resource
				if weapon_profile != null and weapon_profile.get("attack_animation") != null:
					resolved_anim = weapon_profile.get("attack_animation") as StringName
			if resolved_anim != &"":
				_current_attack_anim = resolved_anim
			if held_combat.has_method("prepare_profile_attack"):
				held_combat.call("prepare_profile_attack")

	# Mantém a janela de combo aberta durante o golpe para encadeamentos suaves
	var win: float = float(atk.get("combo_window"))
	if win > 0.0:
		_combo_window_timer = win
	else:
		_combo_window_timer = 0.0

	if melee_attack.execute_attack(facing_direction):
		var was_attacking: bool = (combat_state == CombatState.ATTACKING)
		combat_state = CombatState.ATTACKING
		if is_gabriel() and not holding_weapon:
			if _combo_step == 0 and not was_attacking:
				# Som de empunhadura / saque da arma no início do combate
				CombatFeedbackClass.play_gabriel_handling(self)
			elif _combo_step == 2:
				# Som de preparação / golpe da coronhada
				CombatFeedbackClass.play_gabriel_handling(self)
		var titles: Array[String] = []
		if is_gabriel():
			titles.assign(["Disparo", "Rajada", "Pistolada", "Final"])
		else:
			titles.assign(["Soco", "Cruzado", "Chute", "Finisher"])
		state_changed.emit(titles[_combo_step] if _combo_step < titles.size() else "Ataque")
		return true
	return false


## Disparo do Golpe Especial de Área (Cinematográfico, Global, Consome 100% do medidor de Especial)
func execute_special() -> bool:
	if health_component == null or health_component.is_dead:
		return false
	if combat_state in [CombatState.FALL, CombatState.DOWNED, CombatState.GETUP, CombatState.SPECIAL, CombatState.DEAD]:
		return false

	# Validação estrita: O jogador só pode executar o especial quando o medidor estiver 100% carregado
	if current_special < max_special:
		return false

	# Consome a carga completa uma única vez (substitui o custo antigo de 15% de vida)
	current_special = 0.0
	special_changed.emit(current_special, max_special)

	combat_state = CombatState.SPECIAL
	_is_invulnerable = true
	velocity = Vector2.ZERO

	if melee_attack != null:
		melee_attack.cancel_attack()
	_input_buffered = false

	# Instanciação da apresentação cinematográfica oficial do Especial
	var presentation: SpecialPresentation
	if hero_data != null:
		presentation = SpecialPresentationClass.new(hero_data)
	else:
		# Fallback por ID e textura de sprite se hero_data não estiver carregado
		var session = get_node_or_null("/root/GameSession")
		var char_id: String = "guilherme"
		if session != null and "selected_character_id" in session:
			char_id = str(session.selected_character_id).to_lower()

		var hero_tex: Texture2D = null
		if anim_sprite != null and anim_sprite.sprite_frames != null:
			var sf: SpriteFrames = anim_sprite.sprite_frames
			if sf.has_animation("idle") and sf.get_frame_count("idle") > 0:
				hero_tex = sf.get_frame_texture("idle", 0)
			elif sf.has_animation("punch") and sf.get_frame_count("punch") > 0:
				hero_tex = sf.get_frame_texture("punch", 0)
			elif sf.has_animation("heavy") and sf.get_frame_count("heavy") > 0:
				hero_tex = sf.get_frame_texture("heavy", 0)

		presentation = SpecialPresentationClass.new(char_id, hero_tex)

	var scene_root := get_tree().root
	if scene_root != null:
		scene_root.add_child(presentation)

	presentation.impact_reached.connect(func():
		_apply_global_special_impact()
	)

	presentation.finished.connect(func():
		_is_invulnerable = false
		if combat_state == CombatState.SPECIAL:
			combat_state = CombatState.NORMAL
		if anim_sprite != null and not health_component.is_dead:
			anim_sprite.play("idle")
		state_changed.emit("Normal")
	)

	state_changed.emit("Golpe Especial")
	return true


## Aplica o dano global e queda em todos os inimigos válidos do encontro
func _apply_global_special_impact() -> void:
	CombatFeedbackClass.trigger_screen_shake(self, 14.0, 0.4)
	CombatFeedbackClass.play_impact_sound(self, "special")

	var tree := get_tree()
	if tree == null:
		return

	var all_enemies: Array[Node] = tree.get_nodes_in_group("enemies")
	for enemy_node in all_enemies:
		if enemy_node == null or not is_instance_valid(enemy_node):
			continue
		if enemy_node == self or enemy_node.is_in_group("npcs") or enemy_node.is_in_group("player"):
			continue

		var enemy_health := _find_health_component(enemy_node)
		if enemy_health != null and enemy_health.is_dead:
			continue

		var enemy_node2d := enemy_node as Node2D
		var enemy_pos := enemy_node2d.global_position if enemy_node2d != null else global_position
		var hit_dir_x: float = signf(enemy_pos.x - global_position.x)
		if hit_dir_x == 0.0:
			hit_dir_x = facing_direction

		var impact_res: Dictionary = ImpactZonesClass.resolve_impact_on_target(
			enemy_node,
			enemy_pos + Vector2(0.0, -110.0),
			Vector2(100.0, 100.0),
			["upper_torso", "head"],
			hit_dir_x,
			"special",
			global_position
		)
		var spark_pos: Vector2 = impact_res.get("position", enemy_pos + Vector2(0.0, -110.0))
		var impact_reg: String = impact_res.get("region", "upper_torso")

		var spec_dmg: float = (hero_data.special_damage if hero_data and "special_damage" in hero_data else 110.0) * _str_mult
		var spec_kb: float = hero_data.special_knockback if hero_data and "special_knockback" in hero_data else 220.0
		var spec_hs: float = hero_data.special_hitstun if hero_data and "special_hitstun" in hero_data else 0.50

		var spec_info := DamageInfoClass.new(
			spec_dmg,
			self,
			global_position,
			Vector2(hit_dir_x, 0.0),
			"special",
			spec_kb,
			spec_hs,
			true,
			true, # can_knockdown = true!
			0.08,
			"special",
			impact_reg,
			spark_pos
		)

		if enemy_node.has_method("take_damage"):
			enemy_node.take_damage(spec_info)
		elif enemy_health != null:
			enemy_health.take_damage(spec_info)

		CombatFeedbackClass.spawn_hit_spark(self, spark_pos, Vector2(hit_dir_x, 0), "special", impact_reg)

	# Props destrutíveis no cenário também sofrem o impacto do Especial
	var all_props: Array[Node] = tree.get_nodes_in_group("destructibles")
	var prop_dmg: float = (hero_data.special_prop_damage if hero_data and "special_prop_damage" in hero_data else 90.0) * _str_mult
	for prop in all_props:
		if prop != null and is_instance_valid(prop) and prop.has_method("take_damage"):
			var prop_info := DamageInfoClass.new(prop_dmg, self, global_position, Vector2(facing_direction, 0), "special", 50.0, 0.2, true)
			prop.take_damage(prop_info)


## Executa o pulo padrão do herói (Gabriel substitui permanentemente por Dash Evasivo)
func _try_jump() -> void:
	if is_gabriel():
		execute_dash()
		return
	if _is_jumping or (melee_attack != null and melee_attack.is_attacking):
		return
	_is_jumping = true
	_jump_v_velocity = -jump_force
	_update_animation("jump")


## Executa o Ataque Aéreo (voadora em salto frontal para Guilherme / Dash Evasivo para Gabriel)
func _try_aerial_attack() -> void:
	if is_gabriel():
		execute_dash()
		return

	if melee_attack == null:
		return
	# Bloqueio estrito: só permite nova voadora quando o personagem estiver no chão e sem ataque ativo
	if _is_jumping:
		return
	if melee_attack.is_attacking:
		return
	if combat_state in [CombatState.FALL, CombatState.DOWNED, CombatState.GETUP, CombatState.SPECIAL, CombatState.DEAD]:
		return

	_is_jumping = true
	_jump_v_velocity = hero_data.aerial_jump_v_velocity if hero_data and "aerial_jump_v_velocity" in hero_data else -340.0
	_current_attack_anim = &"jump_atk"
	melee_attack.damage = (hero_data.aerial_damage if hero_data and "aerial_damage" in hero_data else 35.0) * _str_mult
	melee_attack.horizontal_range = hero_data.aerial_range if hero_data and "aerial_range" in hero_data else 110.0
	melee_attack.startup_duration = hero_data.aerial_startup if hero_data and "aerial_startup" in hero_data else 0.04
	melee_attack.active_duration = hero_data.aerial_active if hero_data and "aerial_active" in hero_data else 0.22
	melee_attack.recovery_duration = (hero_data.aerial_recovery if hero_data and "aerial_recovery" in hero_data else 0.23) / maxf(0.1, _tec_mult)
	melee_attack.attack_cooldown = melee_attack.recovery_duration
	melee_attack.impact_profile = "kick"
	melee_attack.preferred_regions = ["head", "upper_torso"]
	melee_attack.hitbox_offset_y = hero_data.aerial_hitbox_offset_y if hero_data and "aerial_hitbox_offset_y" in hero_data else -130.0
	velocity.x = facing_direction * (hero_data.aerial_forward_velocity if hero_data and "aerial_forward_velocity" in hero_data else 240.0)
	if melee_attack.execute_attack(facing_direction):
		if anim_sprite != null:
			anim_sprite.play("jump_atk")
		CombatFeedbackClass.play_sound(self, CombatFeedbackClass.SFX_JUMPKICK, 0.5, 0.03)
		state_changed.emit("Ataque Aéreo")


## Desfere o golpe rápido de Soco
func _try_punch() -> void:
	_execute_combo_attack(0)


## Desfere o golpe de Chute
func _try_kick() -> void:
	_execute_combo_attack(2)


## Desfere o Golpe Especial / Pesado
func _try_special() -> void:
	_execute_combo_attack(3)


## Métodos públicos desacoplados para acionamento de ataques
func execute_punch() -> void:
	_try_punch()


func execute_kick() -> void:
	_try_kick()


func execute_heavy() -> void:
	_try_special()


func execute_aerial() -> void:
	if is_gabriel():
		execute_dash()
	else:
		_try_aerial_attack()


func is_dashing() -> bool:
	return _is_dashing


func execute_dash() -> bool:
	if not is_gabriel():
		return false
	if health_component != null and health_component.is_dead:
		return false
	if combat_state in [CombatState.FALL, CombatState.DOWNED, CombatState.GETUP, CombatState.SPECIAL, CombatState.DEAD]:
		return false
	if _is_guarding:
		return false
	# Permite dar dois dashes seguidos caso aperte espaço duas vezes antes de terminar o cooldown do primeiro
	if _dash_count >= 2:
		return false
	if _dash_count == 1:
		# Segundo dash consecutivo: debounce de 0.05s para evitar acionamento duplo no mesmo frame
		if _is_dashing and _dash_timer < 0.05:
			return false
	elif _dash_count == 0:
		if _dash_cooldown_timer > 0.0:
			return false

	# Cancela ataque em andamento se estiver em recuperação para fuga rápida
	if melee_attack != null and melee_attack.is_attacking:
		melee_attack.cancel_attack()
	_input_buffered = false

	_dash_count += 1
	_is_dashing = true
	_dash_timer = 0.0
	_dash_cooldown_timer = dash_cooldown
	_is_invulnerable = true
	_dash_afterimage_timer = 0.0

	var input_vector: Vector2 = _get_movement_input()
	if input_vector != Vector2.ZERO:
		_dash_direction = input_vector.normalized()
		if input_vector.x != 0.0:
			_update_facing_direction(input_vector.x)
	else:
		_dash_direction = Vector2(facing_direction, 0.0)

	if anim_sprite != null and anim_sprite.sprite_frames != null and anim_sprite.sprite_frames.has_animation("dash"):
		anim_sprite.play("dash")

	# Gera a silhueta residual inicial de partida
	_spawn_dash_afterimage()

	CombatFeedbackClass.play_gabriel_dash(self)
	state_changed.emit("Dash")
	return true


func get_dash_count() -> int:
	return _dash_count


## Instancia uma silhueta de sombra (Afterimage) de alta fidelidade
func _spawn_dash_afterimage() -> void:
	if anim_sprite == null or anim_sprite.sprite_frames == null:
		return
	var cur_anim: StringName = anim_sprite.animation
	var cur_frame: int = anim_sprite.frame
	if not anim_sprite.sprite_frames.has_animation(cur_anim):
		return
	var tex: Texture2D = anim_sprite.sprite_frames.get_frame_texture(cur_anim, cur_frame)
	if tex == null:
		return

	var ghost := Sprite2D.new()
	ghost.texture = tex
	ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ghost.global_position = anim_sprite.global_position
	ghost.scale = visual_root.scale if visual_root != null else Vector2(facing_direction, 1.0)
	ghost.z_index = z_index - 1
	ghost.z_as_relative = false
	ghost.modulate = Color(0.40, 1.15, 0.80, 0.58)

	var parent_node: Node = get_parent()
	if parent_node == null:
		parent_node = get_tree().current_scene
	if parent_node == null:
		ghost.queue_free()
		return
	parent_node.add_child(ghost)

	var tween: Tween = ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_callback(ghost.queue_free)


## Previne travamento ou sobreposição física permanente ao terminar dentro do raio de um adversário
func _resolve_dash_finish_overlap() -> void:
	var tree := get_tree()
	if tree == null:
		return
	var enemies: Array[Node] = tree.get_nodes_in_group("enemies")
	for enemy: Node in enemies:
		if enemy == null or not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var enemy_health: Node = enemy.get_node_or_null("HealthComponent")
		if enemy_health != null and "is_dead" in enemy_health and bool(enemy_health.get("is_dead")):
			continue
		if "is_dead" in enemy and bool(enemy.get("is_dead")):
			continue
		var enemy_pos: Vector2 = (enemy as Node2D).global_position
		# Verifica se terminou na mesma faixa de profundidade 2.5D
		if absf(enemy_pos.y - global_position.y) <= 18.0:
			var dx: float = global_position.x - enemy_pos.x
			if absf(dx) < 24.0:
				var push_dir: float = signf(_dash_direction.x) if _dash_direction.x != 0.0 else (1.0 if dx >= 0.0 else -1.0)
				global_position.x = enemy_pos.x + push_dir * 28.0
				if enable_manual_bounds:
					_clamp_to_bounds()
				break


func _try_attack() -> void:
	_on_attack_button_pressed()


## Lê e normaliza o vetor de entrada analógico ou digital dos eixos X e Y
func _get_movement_input() -> Vector2:
	var raw_x: float = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	var raw_y: float = Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	var raw_direction: Vector2 = Vector2(raw_x, raw_y)

	if raw_direction.length_squared() > 1.0:
		return raw_direction.normalized()
	return raw_direction


## Atualiza o lado para o qual o personagem está virado
func _update_facing_direction(horizontal_input: float) -> void:
	if horizontal_input > 0.05:
		facing_direction = 1.0
	elif horizontal_input < -0.05:
		facing_direction = -1.0

	if visual_root != null:
		visual_root.scale.x = facing_direction


## Alterna as animações de sprite conforme o estado de movimento e empunhadura
func _update_animation(anim_name: StringName) -> void:
	if anim_sprite == null:
		return
	var target_anim: StringName = _resolve_held_state_animation(anim_name)
	if anim_sprite.animation != target_anim:
		anim_sprite.play(target_anim)


func _resolve_held_state_animation(base_anim: StringName) -> StringName:
	if not (base_anim in [&"idle", &"walk", &"guard"]):
		return base_anim
	if anim_sprite == null or anim_sprite.sprite_frames == null:
		return base_anim
	var held_comp: Node = get_node_or_null("Visual/HeldItemComponent")
	if held_comp == null or not held_comp.has_method("is_holding_item") or not bool(held_comp.call("is_holding_item")):
		return base_anim
	var profile: Resource = held_comp.get("active_profile") as Resource
	if profile == null:
		return base_anim
	var grip_mode_val: int = int(profile.get("grip_mode")) if profile.get("grip_mode") != null else 0
	var suffix: String = "_2h" if grip_mode_val == HeldItemProfile.GripMode.TWO_HANDS else "_1h"
	var candidate: StringName = StringName("hold_" + String(base_anim) + suffix)
	if anim_sprite.sprite_frames.has_animation(candidate):
		return candidate
	return base_anim


## Garante que o jogador não ultrapasse a área delimitada manualmente
func _clamp_to_bounds() -> void:
	global_position.x = clampf(global_position.x, walkable_bounds.position.x, walkable_bounds.position.x + walkable_bounds.size.x)
	global_position.y = clampf(global_position.y, walkable_bounds.position.y, walkable_bounds.position.y + walkable_bounds.size.y)


## Feedback visual quando o ataque inicia
func _on_attack_started() -> void:
	if anim_sprite != null:
		anim_sprite.play(_current_attack_anim)
		anim_sprite.frame = 0
	if punch_visual != null:
		punch_visual.visible = false


## Feedback visual e encadeamento de buffer quando o ataque termina
func _on_attack_ended() -> void:
	if punch_visual != null:
		punch_visual.visible = false
	if health_component != null and health_component.is_dead:
		return

	if _is_contextual_melee:
		_is_contextual_melee = false
		_gabriel_step3_confirmed = false
		_combo_step = 0
		_combo_window_timer = 0.0
		if melee_attack != null:
			melee_attack.is_attacking = false
			melee_attack.current_phase = MeleeAttack.Phase.INACTIVE
		combat_state = CombatState.NORMAL
		state_changed.emit("Normal")
		if anim_sprite != null and (anim_sprite.animation in [&"punch", &"kick", &"heavy", &"shot_1", &"shot_2", &"jump_atk", &"hold_attack_1h", &"hold_attack_2h"]):
			if not _is_jumping and not _is_guarding:
				_update_animation(&"idle")
		if _input_buffered:
			_input_buffered = false
			_on_attack_button_pressed()
		return

	# Se houver input bufferizado na janela, encadeia o próximo golpe imediatamente
	if _input_buffered:
		_input_buffered = false
		if _combo_attacks.size() > 0:
			if melee_attack != null:
				melee_attack.cancel_attack()
			_combo_step = _advance_combo_step()
			_execute_combo_attack(_combo_step)
			return

	if melee_attack != null:
		melee_attack.is_attacking = false
		melee_attack.current_phase = MeleeAttack.Phase.INACTIVE

	combat_state = CombatState.NORMAL
	state_changed.emit("Normal")

	if _combo_step < _combo_attacks.size() - 1:
		_combo_window_timer = float(_combo_attacks[_combo_step].get("combo_window"))
	else:
		_combo_window_timer = 0.0
		_combo_step = 0
		_gabriel_step3_confirmed = false

	if anim_sprite != null and (anim_sprite.animation in [&"punch", &"kick", &"heavy", &"shot_1", &"shot_2", &"jump_atk", &"hold_attack_1h", &"hold_attack_2h"]):
		if not _is_jumping and not _is_guarding:
			_update_animation(&"idle")


## Garante que animações de golpe que terminem não fiquem presas no último quadro
func _on_anim_sprite_animation_finished() -> void:
	if anim_sprite == null or health_component == null or health_component.is_dead:
		return
	if anim_sprite.animation in [&"heavy", &"punch", &"kick", &"shot_1", &"shot_2", &"jump_atk", &"hold_attack_1h", &"hold_attack_2h"]:
		if not _is_jumping and not _is_guarding and (melee_attack == null or not melee_attack.is_attacking):
			_update_animation(&"idle")


## Processamento de disparo de projéteis e transições de fase de ataque (Gabriel)
func _on_attack_phase_changed(new_phase: MeleeAttack.Phase) -> void:
	if new_phase == MeleeAttack.Phase.ACTIVE:
		if _combo_step >= 0 and _combo_step < _combo_attacks.size():
			var atk: Resource = _combo_attacks[_combo_step]
			if atk != null and atk.get("is_projectile") == true:
				if _is_holding_combat_item():
					return
				_spawn_combo_projectiles(atk)


func _is_holding_combat_item() -> bool:
	var held_comp: Node = get_node_or_null("Visual/HeldItemComponent")
	if held_comp != null and held_comp.call("is_holding_item"):
		var combat_comp: Node = get_node_or_null("HeldItemCombatComponent")
		if combat_comp != null and combat_comp.call("is_item_combat_enabled"):
			return true
	return false


func _spawn_combo_projectiles(atk: Resource) -> void:
	var count: int = int(atk.get("projectile_count")) if atk.get("projectile_count") != null else 1
	var interval: float = float(atk.get("projectile_interval")) if atk.get("projectile_interval") != null else 0.0
	var bullet_dmg: float = float(atk.get("damage")) / float(maxi(1, count))
	
	# Disparo inicial sincronizado
	var first_shot_idx: int = 1 if _combo_step >= 3 else 0
	_spawn_single_bullet(atk, bullet_dmg, first_shot_idx)
	
	if count > 1:
		for i in range(1, count):
			var delay: float = interval * float(i)
			var shot_idx: int = i
			get_tree().create_timer(delay).timeout.connect(func():
				if is_instance_valid(self) and (health_component == null or not health_component.is_dead):
					_spawn_single_bullet(atk, bullet_dmg, shot_idx)
			)


func _spawn_single_bullet(atk: Resource, bullet_dmg: float = -1.0, shot_index: int = 0) -> Area2D:
	var bullet_scene: PackedScene = load("res://scenes/actors/projectiles/player_bullet.tscn")
	if bullet_scene == null:
		return null
	
	var bullet: Area2D = bullet_scene.instantiate() as Area2D
	if bullet == null:
		return null
	
	var actual_dmg: float = bullet_dmg if bullet_dmg > 0.0 else float(atk.get("damage"))
	var raw_range: float = float(atk.get("horizontal_range")) if atk.get("horizontal_range") != null else 280.0
	var muzzle_pos: Vector2 = _get_muzzle_global_position()
	var muzzle_offset_x: float = absf(muzzle_pos.x - global_position.x)
	var effective_bullet_range: float = maxf(20.0, raw_range - muzzle_offset_x)

	bullet.set("attacker", self)
	bullet.set("projectile_lane_y", global_position.y)
	bullet.set("direction", Vector2(facing_direction, 0.0))
	bullet.set("damage", actual_dmg)
	bullet.set("max_range", effective_bullet_range)
	bullet.set("depth_tolerance", float(atk.get("depth_tolerance")) if atk.get("depth_tolerance") != null else 24.0)
	bullet.set("can_knockdown", bool(atk.get("can_knockdown")))
	bullet.set("hitstop_duration", atk.call("get_hitstop_duration") if atk.has_method("get_hitstop_duration") else 0.033)
	bullet.set("hitstun_duration", float(atk.get("hitstun")) if atk.get("hitstun") != null else 0.20)
	bullet.set("knockback_force", float(atk.get("knockback")) if atk.get("knockback") != null else 30.0)
	bullet.set("impact_profile", str(atk.get("impact_profile")) if atk.get("impact_profile") != null else "projectile")
	
	bullet.global_position = muzzle_pos
	
	var target_parent: Node = get_parent()
	if target_parent == null:
		target_parent = get_tree().current_scene
	if target_parent != null:
		target_parent.add_child(bullet)
	
	CombatFeedbackClass.spawn_muzzle_flash(self, muzzle_pos, Vector2(facing_direction, 0.0))
	if is_gabriel():
		CombatFeedbackClass.play_gabriel_gunshot(self, shot_index)
	else:
		CombatFeedbackClass.play_sound(self, CombatFeedbackClass.SFX_SOCO_1, 0.45, 0.02)
	return bullet


func _spawn_aerial_bullet(dmg: float, rng: float, depth: float) -> Area2D:
	var bullet_scene: PackedScene = load("res://scenes/actors/projectiles/player_bullet.tscn")
	if bullet_scene == null:
		return null
	
	var bullet: Area2D = bullet_scene.instantiate() as Area2D
	if bullet == null:
		return null
	
	var muzzle_pos: Vector2 = _get_muzzle_global_position()
	var muzzle_offset_x: float = absf(muzzle_pos.x - global_position.x)
	var effective_bullet_range: float = maxf(20.0, rng - muzzle_offset_x)

	bullet.set("attacker", self)
	bullet.set("projectile_lane_y", global_position.y)
	bullet.set("direction", Vector2(facing_direction, 0.0))
	bullet.set("damage", dmg)
	bullet.set("max_range", effective_bullet_range)
	bullet.set("depth_tolerance", depth)
	bullet.set("can_knockdown", true)
	bullet.set("hitstop_duration", 0.05)
	bullet.set("hitstun_duration", 0.25)
	bullet.set("knockback_force", 60.0)
	bullet.set("impact_profile", "kick")
	
	bullet.global_position = muzzle_pos
	
	var target_parent: Node = get_parent()
	if target_parent == null:
		target_parent = get_tree().current_scene
	if target_parent != null:
		target_parent.add_child(bullet)
	
	CombatFeedbackClass.spawn_muzzle_flash(self, muzzle_pos, Vector2(facing_direction, 0.0))
	if is_gabriel():
		CombatFeedbackClass.play_gabriel_gunshot(self, 0)
	else:
		CombatFeedbackClass.play_sound(self, CombatFeedbackClass.SFX_JUMPKICK, 0.45, 0.02)
	return bullet


func _get_muzzle_global_position() -> Vector2:
	if visual_root != null:
		var marker: Node2D = visual_root.get_node_or_null("MuzzleMarker") as Node2D
		if marker != null:
			return marker.global_position
		return visual_root.to_global(Vector2(74.0, -172.0))
	return global_position + Vector2(facing_direction * 74.0, -172.0)


## Processa acertos de projéteis (disparos à distância)
func _on_projectile_hit(target: Node, _dmg: float) -> void:
	combo_hits += 1
	combo_changed.emit(combo_hits)
	_charge_special_on_hit(target)


## Processa acertos de golpe corpo a corpo (físicos)
func _on_melee_target_hit(target: Node, _dmg: float) -> void:
	combo_hits += 1
	combo_changed.emit(combo_hits)
	_charge_special_on_hit(target)

	# Confirmação de acerto físico do passo 3 do combo de Gabriel (Pistolada)
	# Regras estritas:
	# 1. Apenas Gabriel
	# 2. Apenas durante o passo 2 do combo principal (_combo_step == 2)
	# 3. NÃO confirma se for golpe contextual melee (_is_contextual_melee == false)
	# 4. Apenas inimigo válido e vivo (NÃO confirma em props/destrutíveis, npcs ou aliados)
	if is_gabriel() and not _is_contextual_melee and _combo_step == 2:
		if target != null and is_instance_valid(target) and target.is_in_group("enemies"):
			var enemy_health := _find_health_component(target)
			if enemy_health == null or not enemy_health.is_dead:
				_gabriel_step3_confirmed = true


## Carrega o medidor de especial respeitando proteções estritas
func _charge_special_on_hit(target: Node) -> void:
	# Proteções estritas do medidor de Golpe Especial:
	# 1. Não carrega durante o próprio Especial
	if combat_state == CombatState.SPECIAL:
		return

	# 2. Ignora alvos nulos ou inválidos
	if target == null or not is_instance_valid(target):
		return

	# 3. O próprio jogador não gera carga
	if target == self:
		return

	# 4. NPCs civis e aliados não geram carga
	if target.is_in_group("npcs") or target.is_in_group("civilians") or target.is_in_group("allies"):
		return

	# 5. Apenas inimigos vivos geram carga
	if not target.is_in_group("enemies"):
		return

	var health := _find_health_component(target)
	if health != null and health.is_dead:
		return

	current_special = clampf(current_special + SPECIAL_CHARGE_PER_HIT, 0.0, max_special)
	special_changed.emit(current_special, max_special)


## Feedback visual de dano sofrido
func _on_damaged(_amount: float) -> void:
	_hurt_timer = 0.22
	if visual_root != null:
		visual_root.modulate = Color(2.0, 0.4, 0.4, 1.0)
	if anim_sprite != null and not (health_component != null and health_component.is_dead):
		anim_sprite.play("hurt")
		anim_sprite.frame = 0
	state_changed.emit("Sofreu Dano")


## Restaura as cores normais após o efeito de dano
func _restore_visual_modulation() -> void:
	if visual_root != null and (health_component == null or not health_component.is_dead):
		visual_root.modulate = Color.WHITE
		state_changed.emit("Normal")
		if anim_sprite != null and anim_sprite.animation in [&"hurt", &"fall", &"getup"]:
			anim_sprite.play("idle")


## Reação ao estado de derrota ou ativação de Continue Arcade
func _on_died() -> void:
	if current_continues > 0:
		_trigger_arcade_respawn()
		return

	combat_state = CombatState.DEAD
	_hitstop_timer = 0.0
	if anim_sprite != null:
		anim_sprite.speed_scale = 1.0
	if melee_attack != null:
		melee_attack.cancel_attack()
	if punch_visual != null:
		punch_visual.visible = false
	if visual_root != null:
		visual_root.rotation_degrees = 0.0
		visual_root.position.y = 0.0
		visual_root.modulate = Color(0.85, 0.85, 0.9, 0.9)
	if anim_sprite != null:
		anim_sprite.play("death")
	state_changed.emit("Derrotado")


## Dispara o respawn arcade dos céus consumindo 1 ficha
func _trigger_arcade_respawn() -> void:
	is_respawning = true
	current_continues -= 1
	var session = get_node_or_null("/root/GameSession")
	if session != null and "current_continues" in session:
		session.current_continues = current_continues

	player_respawned.emit(current_continues)

	if melee_attack != null:
		melee_attack.cancel_attack()
	if punch_visual != null:
		punch_visual.visible = false

	# Pausa movimento do solo e projeta o herói nos céus
	combat_state = CombatState.NORMAL
	velocity = Vector2.ZERO
	_is_invulnerable = true
	_is_jumping = false
	_jump_v_velocity = 0.0

	if visual_root != null:
		visual_root.rotation_degrees = 0.0
		visual_root.modulate = Color.WHITE
		visual_root.position.y = -500.0

	if anim_sprite != null:
		if anim_sprite.sprite_frames != null and anim_sprite.sprite_frames.has_animation("fall"):
			anim_sprite.play("fall")
		elif anim_sprite.sprite_frames != null and anim_sprite.sprite_frames.has_animation("jump"):
			anim_sprite.play("jump")
		else:
			anim_sprite.play("idle")

	if _respawn_tween != null and _respawn_tween.is_valid():
		_respawn_tween.kill()

	_respawn_tween = create_tween()
	if visual_root != null:
		_respawn_tween.tween_property(visual_root, "position:y", 0.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_respawn_tween.tween_callback(_on_respawn_landing)


## Aterrissagem com tremor de terra, queda de todos os inimigos na tela e restauração de vida/especial
func _on_respawn_landing() -> void:
	is_respawning = false
	if visual_root != null:
		visual_root.position.y = 0.0
		visual_root.rotation_degrees = 0.0
		visual_root.modulate = Color.WHITE

	# 1. Restaura vida por completo (100%)
	if health_component != null:
		health_component.reset()

	# 2. Define a energia especial pela metade (50% = 4 segmentos)
	current_special = max_special * 0.5
	special_changed.emit(current_special, max_special)

	# 3. Tremor de tela de impacto arcade
	CombatFeedbackClass.trigger_screen_shake(self, 12.0, 0.40)

	# 4. Derruba todos os inimigos vivos na tela (cooldown tático para o jogador se reorganizar)
	var tree: SceneTree = get_tree()
	if tree != null:
		var enemies: Array[Node] = tree.get_nodes_in_group("enemies")
		for enemy in enemies:
			if enemy == null or not is_instance_valid(enemy):
				continue
			var e_health = _find_health_component(enemy)
			if e_health != null and e_health.is_dead:
				continue

			var shock_dir: float = signf(enemy.global_position.x - global_position.x)
			if shock_dir == 0.0:
				shock_dir = -facing_direction

			var shockwave_info = DamageInfoClass.new(
				0.0,
				self,
				global_position,
				Vector2(shock_dir, 0.0),
				"special",
				180.0,
				0.4,
				false,
				true,
				0.0,
				"special"
			)
			if enemy.has_method("_on_damaged_info"):
				enemy._on_damaged_info(shockwave_info)
			elif enemy.has_method("take_damage"):
				enemy.take_damage(shockwave_info)

	if anim_sprite != null:
		anim_sprite.play("idle")

	state_changed.emit("Normal")
	_apply_respawn_invulnerability(2.0)


## Concede 2 segundos de invulnerabilidade com piscar visual característico dos beat 'em ups
func _apply_respawn_invulnerability(duration: float) -> void:
	_is_invulnerable = true
	var blink_tween := create_tween()
	var steps: int = int(duration / 0.12)
	for i in range(steps):
		var alpha: float = 0.35 if (i % 2 == 0) else 1.0
		if visual_root != null:
			blink_tween.tween_property(visual_root, "modulate:a", alpha, 0.06)
	if visual_root != null:
		blink_tween.tween_property(visual_root, "modulate", Color.WHITE, 0.05)
	blink_tween.tween_callback(func(): _is_invulnerable = false)


## Ponto de entrada canônico para recebimento de dano (Damage Contract)
func take_damage(damage_input: Variant) -> bool:
	if health_component == null or health_component.is_dead:
		return false
	if _is_invulnerable or combat_state == CombatState.SPECIAL:
		return false

	# Proteção contra contato corporal/melee durante o atravessamento do Dash
	# Projéteis, hazards e especiais continuam afetando se o iframe inicial (0.12s) já tiver expirado
	if _is_dashing and _dash_timer < dash_duration:
		var is_contact_or_melee: bool = true
		if damage_input != null and not (damage_input is float or damage_input is int):
			var dtype = damage_input.get("damage_type")
			if dtype != null and str(dtype) in ["projectile", "hazard", "special"]:
				is_contact_or_melee = false
		if is_contact_or_melee:
			return false

	var amount: float = 0.0
	var can_kd: bool = false
	var knockback: float = 80.0
	var hit_dir: Vector2 = Vector2(-facing_direction, 0.0)

	if damage_input is float or damage_input is int:
		amount = float(damage_input)
	elif damage_input != null:
		var amt = damage_input.get("amount")
		if amt != null:
			amount = float(amt)
		var kd_val = damage_input.get("can_knockdown")
		can_kd = (kd_val == true)
		var kb_val = damage_input.get("knockback_force")
		if kb_val != null:
			knockback = float(kb_val)
		if damage_input.get("direction") != null:
			hit_dir = damage_input.get("direction")

	# Se estiver em guarda, reduz 70% do dano e anula knockback
	if _is_guarding:
		amount *= 0.30
		CombatFeedbackClass.spawn_hit_spark(self, global_position + Vector2(facing_direction * 20.0, -90.0), hit_dir, "light")
		return health_component.take_damage(amount)

	var applied: bool = health_component.take_damage(amount)
	if not applied:
		return false

	if health_component.is_dead:
		return true

	# Cancela ataque ativo e dash ao receber dano
	if melee_attack != null:
		melee_attack.cancel_attack()
	_input_buffered = false
	_is_dashing = false

	var knock_sign: float = hit_dir.x if hit_dir.x != 0.0 else -facing_direction

	if can_kd:
		combat_state = CombatState.FALL
		_state_timer = 0.35
		velocity = Vector2(knock_sign * maxf(180.0, knockback * 2.0), 0.0)
		if anim_sprite != null and anim_sprite.sprite_frames.has_animation("fall"):
			anim_sprite.play("fall")
		if visual_root != null:
			visual_root.modulate = Color(2.5, 0.4, 0.4, 1.0)
	else:
		combat_state = CombatState.HURT
		_state_timer = 0.22
		_hurt_timer = 0.22
		velocity = Vector2(knock_sign * maxf(90.0, knockback), 0.0)
		if anim_sprite != null and anim_sprite.sprite_frames.has_animation("hurt"):
			anim_sprite.play("hurt")
		if visual_root != null:
			visual_root.modulate = Color(2.0, 0.4, 0.4, 1.0)

	state_changed.emit("Sofreu Dano")
	return true


func set_qte_locked(locked: bool) -> void:
	_is_qte_locked = locked
	if not locked:
		_cutscene_walk_override = false
	if locked:
		velocity = Vector2.ZERO
		_input_buffered = false
		_is_guarding = false
		if melee_attack != null:
			melee_attack.cancel_attack()


func set_cutscene_walk_override(active: bool) -> void:
	_cutscene_walk_override = active


func is_qte_locked() -> bool:
	return _is_qte_locked


## Derruba o jogador no chão durante interferências ambientais do vagão (sem aplicar dano)
func trigger_environmental_knockdown(push_velocity: Vector2) -> void:
	if _is_qte_locked or combat_state in [CombatState.DEAD, CombatState.SPECIAL]:
		return
	if health_component != null and health_component.is_dead:
		return
	if melee_attack != null:
		melee_attack.cancel_attack()
	_input_buffered = false
	_is_dashing = false
	_is_guarding = false
	_is_jumping = false
	_jump_v_velocity = 0.0
	if visual_root != null:
		visual_root.position.y = 0.0
	combat_state = CombatState.FALL
	_state_timer = 0.44
	velocity = push_velocity
	if anim_sprite != null and anim_sprite.sprite_frames != null and anim_sprite.sprite_frames.has_animation("fall"):
		anim_sprite.play("fall")
	CombatFeedback.spawn_dust(self, global_position)


func perform_qte_dodge(attacker_x: float) -> void:
	set_qte_locked(false)
	_is_invulnerable = true
	var dodge_dir: float = 1.0 if global_position.x >= attacker_x else -1.0
	var target_pos: Vector2 = global_position + Vector2(dodge_dir * 68.0, 22.0)
	if walkable_bounds.size != Vector2.ZERO:
		target_pos.x = clampf(target_pos.x, walkable_bounds.position.x, walkable_bounds.position.x + walkable_bounds.size.x)
		target_pos.y = clampf(target_pos.y, walkable_bounds.position.y, walkable_bounds.position.y + walkable_bounds.size.y)

	CombatFeedbackClass.spawn_floating_text(self, global_position + Vector2(0.0, -145.0), "ESQUIVA!", Color(0.45, 0.95, 1.0, 1.0))

	var tw := create_tween()
	tw.tween_property(self, "global_position", target_pos, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if visual_root != null:
		visual_root.modulate = Color(0.55, 0.95, 1.4, 1.0)
		tw.parallel().tween_property(visual_root, "modulate", Color.WHITE, 0.35)
	tw.tween_interval(0.20)
	tw.tween_callback(func(): _is_invulnerable = false)
	state_changed.emit("Esquiva QTE")


func apply_qte_chair_hit(attacker_pos: Vector2, damage_amount: float = 28.0) -> bool:
	set_qte_locked(false)
	_is_invulnerable = false
	_is_guarding = false
	var hit_dir: Vector2 = Vector2(1.0 if global_position.x >= attacker_pos.x else -1.0, 0.0)
	return take_damage({
		"amount": damage_amount,
		"can_knockdown": true,
		"knockback_force": 240.0,
		"direction": hit_dir,
		"damage_type": "melee"
	})


func _find_health_component(actor: Node) -> HealthComponent:
	if actor == null:
		return null
	var comp: HealthComponent = actor.get_node_or_null("HealthComponent") as HealthComponent
	if comp != null:
		return comp
	for child in actor.get_children():
		if child is HealthComponent:
			return child as HealthComponent
	return null


## Fallback defensivo para mapeamento de teclado e gamepad
func _ensure_fallback_inputs() -> void:
	_register_key_if_missing("move_left", KEY_A, KEY_LEFT)
	_register_joy_button_if_missing("move_left", JOY_BUTTON_DPAD_LEFT)
	_register_joy_axis_if_missing("move_left", JOY_AXIS_LEFT_X, -1.0)

	_register_key_if_missing("move_right", KEY_D, KEY_RIGHT)
	_register_joy_button_if_missing("move_right", JOY_BUTTON_DPAD_RIGHT)
	_register_joy_axis_if_missing("move_right", JOY_AXIS_LEFT_X, 1.0)

	_register_key_if_missing("move_up", KEY_W, KEY_UP)
	_register_joy_button_if_missing("move_up", JOY_BUTTON_DPAD_UP)
	_register_joy_axis_if_missing("move_up", JOY_AXIS_LEFT_Y, -1.0)

	_register_key_if_missing("move_down", KEY_S, KEY_DOWN)
	_register_joy_button_if_missing("move_down", JOY_BUTTON_DPAD_DOWN)
	_register_joy_axis_if_missing("move_down", JOY_AXIS_LEFT_Y, 1.0)

	_register_key_if_missing("attack_punch", KEY_J, KEY_NONE)
	_register_joy_button_if_missing("attack_punch", JOY_BUTTON_X)
	_register_joy_button_if_missing("attack_punch", JOY_BUTTON_RIGHT_SHOULDER)

	_register_key_if_missing("attack", KEY_J, KEY_NONE)
	_register_joy_button_if_missing("attack", JOY_BUTTON_X)
	_register_joy_button_if_missing("attack", JOY_BUTTON_RIGHT_SHOULDER)

	_register_key_if_missing("attack_special", KEY_O, KEY_E)
	_register_joy_button_if_missing("attack_special", JOY_BUTTON_Y)
	_register_joy_button_if_missing("attack_special", JOY_BUTTON_B)

	_register_key_if_missing("special", KEY_O, KEY_E)
	_register_joy_button_if_missing("special", JOY_BUTTON_Y)
	_register_joy_button_if_missing("special", JOY_BUTTON_B)

	_register_key_if_missing("attack_aerial", KEY_SPACE, KEY_NONE)
	_register_joy_button_if_missing("attack_aerial", JOY_BUTTON_A)

	_register_key_if_missing("jump", KEY_SPACE, KEY_NONE)
	_register_joy_button_if_missing("jump", JOY_BUTTON_A)

	if is_gabriel():
		_register_key_if_missing("guard", KEY_K, KEY_NONE)
		_register_key_if_missing("throw_grenade", KEY_H, KEY_NONE)
	else:
		_register_key_if_missing("guard", KEY_K, KEY_H)
	_register_joy_button_if_missing("guard", JOY_BUTTON_LEFT_SHOULDER)
	_register_joy_button_if_missing("guard", JOY_BUTTON_LEFT_STICK)

	_register_key_if_missing("pause", KEY_ESCAPE, KEY_NONE)
	_register_joy_button_if_missing("pause", JOY_BUTTON_START)

	_register_key_if_missing("restart", KEY_R, KEY_NONE)
	_register_joy_button_if_missing("restart", JOY_BUTTON_BACK)


func _register_key_if_missing(action_name: StringName, primary_key: Key, secondary_key: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name, 0.25 if "move_" in str(action_name) else 0.5)

	var events: Array[InputEvent] = InputMap.action_get_events(action_name)

	if primary_key != KEY_NONE:
		var has_primary: bool = false
		for ev in events:
			if ev is InputEventKey and (ev.physical_keycode == primary_key or ev.keycode == primary_key):
				has_primary = true
				break
		if not has_primary:
			var event1 := InputEventKey.new()
			event1.physical_keycode = primary_key
			InputMap.action_add_event(action_name, event1)

	if secondary_key != KEY_NONE:
		var has_secondary: bool = false
		for ev in events:
			if ev is InputEventKey and (ev.physical_keycode == secondary_key or ev.keycode == secondary_key):
				has_secondary = true
				break
		if not has_secondary:
			var event2 := InputEventKey.new()
			event2.physical_keycode = secondary_key
			InputMap.action_add_event(action_name, event2)


func _register_joy_button_if_missing(action_name: StringName, btn: JoyButton) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name, 0.25 if "move_" in str(action_name) else 0.5)

	var events: Array[InputEvent] = InputMap.action_get_events(action_name)
	for ev in events:
		if ev is InputEventJoypadButton and ev.button_index == btn:
			return

	var joy_event := InputEventJoypadButton.new()
	joy_event.device = -1
	joy_event.button_index = btn
	InputMap.action_add_event(action_name, joy_event)


func _register_joy_axis_if_missing(action_name: StringName, axis: JoyAxis, val: float) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name, 0.25 if "move_" in str(action_name) else 0.5)

	var events: Array[InputEvent] = InputMap.action_get_events(action_name)
	for ev in events:
		if ev is InputEventJoypadMotion and ev.axis == axis and signf(ev.axis_value) == signf(val):
			return

	var motion_event := InputEventJoypadMotion.new()
	motion_event.device = -1
	motion_event.axis = axis
	motion_event.axis_value = val
	InputMap.action_add_event(action_name, motion_event)
