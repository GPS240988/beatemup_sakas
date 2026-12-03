extends EnemyAI

## Boss Feminista — Chefe Final do Estágio 3 (Map 11, Interior do Metrô).
## Combina golpes corpo-a-corpo acrobáticos (soco overhead, chute alto, joelhada,
## rasteira, investida ombro) com ataques de bastão energizado e rajada violeta à distância.
## Compartilha o mecanismo exclusivo ai_pai.mp3 das GirlPower ao sofrer dano.

const DEFAULT_HURT_SFX_PATH: String = "res://assets/audio/sfx/ai_pai.mp3"
const BOSS_BASE_MAX_HEALTH: float = 320.0
const SUPREMA_INTRO_LINE: String = "Ninguém passa dessa estação! Aqui quem dita a regra sou EU!"

const POLEMIC_COMBAT_LINES: Array[String] = [
	"Abaixo o machismo! Sinta o peso do meu bastão!",
	"Eu sou a SUPREMA dessa linha — ajoelhe-se!",
	"Sem mansplaining no meu vagão! Toma!",
	"Vocês são tudo farinha do mesmo saco! Caiam logo!",
	"Querem igualdade? Então aguentem a força máxima!",
	"Nenhuma linha do tempo vai calar o meu grito!",
]

const POLEMIC_HURT_LINES: Array[String] = [
	"Inaceitável! Um mero passageiro ousa me acertar?!",
	"Isso é violência contra a liderança do movimento!",
	"Ai! Ainda não viram nada da minha fúria!",
]

@export_file("*.wav", "*.mp3") var hurt_sfx_path: String = DEFAULT_HURT_SFX_PATH

enum BossMove {
	PUNCH,
	KICK,
	KNEE,
	BATON_SLAM,
	BATON_THRUST,
	SWEEP,
	TACKLE,
	ENERGY_BLAST
}

var is_boss: bool = true
var hide_enemy_hud: bool = true
var skip_death_fade: bool = true

var _last_move: int = BossMove.PUNCH
var _consecutive_hits: int = 0
var _evade_cooldown: float = 0.0
var _special_motion_timer: float = 0.0
var _special_motion_velocity: Vector2 = Vector2.ZERO
var _speech_cooldown: float = 0.0
var _last_speech_line: String = ""


func _ready() -> void:
	display_name = "SUPREMA"
	preserve_original_palette_colors = true
	add_to_group("boss")
	super._ready()
	_speech_cooldown = 3.5


func _physics_process(delta: float) -> void:
	if _speech_cooldown > 0.0:
		_speech_cooldown = maxf(0.0, _speech_cooldown - delta)
	if _evade_cooldown > 0.0:
		_evade_cooldown = maxf(0.0, _evade_cooldown - delta)

	if _special_motion_timer > 0.0 and current_state != State.DEAD and current_state != State.HURT and current_state != State.FALL:
		_special_motion_timer = maxf(0.0, _special_motion_timer - delta)
		velocity = _special_motion_velocity
		move_and_slide()
		return

	super._physics_process(delta)

	if current_state == State.APPROACHING and player_target != null and is_instance_valid(player_target):
		var dist_x: float = absf(player_target.global_position.x - global_position.x)
		if dist_x > 180.0 and anim_sprite != null and anim_sprite.sprite_frames != null and anim_sprite.sprite_frames.has_animation(&"dash"):
			_play_anim("dash")


func _apply_archetype_configuration() -> void:
	super._apply_archetype_configuration()
	if health_component != null:
		health_component.max_health = BOSS_BASE_MAX_HEALTH
		health_component.current_health = BOSS_BASE_MAX_HEALTH
		if health_bar != null:
			health_bar.max_value = BOSS_BASE_MAX_HEALTH
			health_bar.value = BOSS_BASE_MAX_HEALTH
	speed_x = 178.0
	speed_y = 124.0
	attack_horizontal_distance = 175.0
	attack_depth_tolerance = 36.0
	attack_windup_seconds = 0.28
	attack_cooldown = 1.05
	recovery_duration = 0.42
	recoil_distance = 28.0


func _trigger_attack() -> void:
	if melee_attack == null or not is_instance_valid(melee_attack):
		return

	_consecutive_hits = 0
	current_state = State.ATTACKING
	melee_attack.target_group = "player"
	melee_attack.check_obstacles = true
	melee_attack.obstacle_collision_mask = 2
	melee_attack.recovery_duration = recovery_duration
	melee_attack.attack_cooldown = attack_cooldown

	var dist_x: float = 120.0
	if player_target != null and is_instance_valid(player_target):
		dist_x = absf(player_target.global_position.x - global_position.x)

	var move: int = _choose_boss_move(dist_x)
	_last_move = move

	match move:
		BossMove.ENERGY_BLAST:
			melee_attack.damage = 18.0
			melee_attack.horizontal_range = 360.0
			melee_attack.depth_tolerance = 38.0
			melee_attack.active_duration = 0.28
			melee_attack.knockback_force = 155.0
			melee_attack.hitstun_duration = 0.26
			melee_attack.can_knockdown = true
			melee_attack.is_projectile = true
			melee_attack.impact_profile = "special"
			melee_attack.hitbox_offset_y = -125.0
			melee_attack.preferred_regions = ["upper_torso", "head"]
			_play_anim("energy_blast" if randi() % 2 == 0 else "energy_wave")
			_spawn_violet_energy_projectile()
		BossMove.BATON_SLAM:
			melee_attack.damage = 22.0
			melee_attack.horizontal_range = 185.0
			melee_attack.depth_tolerance = 38.0
			melee_attack.active_duration = 0.26
			melee_attack.knockback_force = 175.0
			melee_attack.hitstun_duration = 0.28
			melee_attack.can_knockdown = true
			melee_attack.is_projectile = false
			melee_attack.impact_profile = "heavy"
			melee_attack.hitbox_offset_y = -120.0
			melee_attack.preferred_regions = ["head", "upper_torso"]
			_play_anim("baton_slam")
		BossMove.BATON_THRUST:
			melee_attack.damage = 17.0
			melee_attack.horizontal_range = 195.0
			melee_attack.depth_tolerance = 34.0
			melee_attack.active_duration = 0.20
			melee_attack.knockback_force = 140.0
			melee_attack.hitstun_duration = 0.22
			melee_attack.can_knockdown = false
			melee_attack.is_projectile = false
			melee_attack.impact_profile = "heavy"
			melee_attack.hitbox_offset_y = -115.0
			melee_attack.preferred_regions = ["upper_torso", "head"]
			_special_motion_timer = 0.20
			_special_motion_velocity = Vector2(facing_direction * 280.0, 0.0)
			_play_anim("baton_thrust")
		BossMove.TACKLE:
			melee_attack.damage = 16.0
			melee_attack.horizontal_range = 165.0
			melee_attack.depth_tolerance = 34.0
			melee_attack.active_duration = 0.26
			melee_attack.knockback_force = 165.0
			melee_attack.hitstun_duration = 0.24
			melee_attack.can_knockdown = true
			melee_attack.is_projectile = false
			melee_attack.impact_profile = "heavy"
			melee_attack.hitbox_offset_y = -120.0
			melee_attack.preferred_regions = ["upper_torso", "lower_torso"]
			_special_motion_timer = 0.28
			_special_motion_velocity = Vector2(facing_direction * 340.0, 0.0)
			_play_anim("tackle")
		BossMove.SWEEP:
			melee_attack.damage = 14.0
			melee_attack.horizontal_range = 158.0
			melee_attack.depth_tolerance = 32.0
			melee_attack.active_duration = 0.22
			melee_attack.knockback_force = 125.0
			melee_attack.hitstun_duration = 0.24
			melee_attack.can_knockdown = true
			melee_attack.is_projectile = false
			melee_attack.impact_profile = "kick"
			melee_attack.hitbox_offset_y = -40.0
			melee_attack.preferred_regions = ["legs", "lower_torso"]
			_special_motion_timer = 0.22
			_special_motion_velocity = Vector2(facing_direction * 270.0, 0.0)
			_play_anim("sweep")
		BossMove.KICK:
			melee_attack.damage = 16.0
			melee_attack.horizontal_range = 150.0
			melee_attack.depth_tolerance = 32.0
			melee_attack.active_duration = 0.18
			melee_attack.knockback_force = 150.0
			melee_attack.hitstun_duration = 0.24
			melee_attack.can_knockdown = true
			melee_attack.is_projectile = false
			melee_attack.impact_profile = "kick"
			melee_attack.hitbox_offset_y = -138.0
			melee_attack.preferred_regions = ["head", "upper_torso"]
			_play_anim("kick")
		BossMove.KNEE:
			melee_attack.damage = 14.0
			melee_attack.horizontal_range = 132.0
			melee_attack.depth_tolerance = 30.0
			melee_attack.active_duration = 0.16
			melee_attack.knockback_force = 115.0
			melee_attack.hitstun_duration = 0.20
			melee_attack.can_knockdown = false
			melee_attack.is_projectile = false
			melee_attack.impact_profile = "kick"
			melee_attack.hitbox_offset_y = -105.0
			melee_attack.preferred_regions = ["lower_torso", "upper_torso"]
			_special_motion_timer = 0.15
			_special_motion_velocity = Vector2(facing_direction * 210.0, 0.0)
			_play_anim("knee")
		_:
			melee_attack.damage = 15.0
			melee_attack.horizontal_range = 145.0
			melee_attack.depth_tolerance = 32.0
			melee_attack.active_duration = 0.18
			melee_attack.knockback_force = 115.0
			melee_attack.hitstun_duration = 0.20
			melee_attack.can_knockdown = false
			melee_attack.is_projectile = false
			melee_attack.impact_profile = "punch"
			melee_attack.hitbox_offset_y = -132.0
			melee_attack.preferred_regions = ["head", "upper_torso"]
			_play_anim("punch")

	_try_speak_from_pool(POLEMIC_COMBAT_LINES, 0.65, 3.6)
	melee_attack.execute_attack(facing_direction)


func _choose_boss_move(dist_x: float) -> int:
	var pool: Array[int] = []
	if dist_x > 160.0:
		pool = [BossMove.ENERGY_BLAST, BossMove.TACKLE, BossMove.BATON_THRUST]
	elif dist_x > 110.0:
		pool = [BossMove.BATON_SLAM, BossMove.BATON_THRUST, BossMove.SWEEP, BossMove.KICK, BossMove.ENERGY_BLAST]
	else:
		pool = [BossMove.PUNCH, BossMove.KNEE, BossMove.KICK, BossMove.BATON_SLAM, BossMove.SWEEP]
	if pool.size() > 1 and pool.has(_last_move):
		pool.erase(_last_move)
	return pool[randi() % pool.size()]


func _spawn_violet_energy_projectile() -> void:
	if not is_inside_tree() or get_parent() == null:
		return
	var wave := Node2D.new()
	wave.name = "BossFeministaVioletWave"
	wave.global_position = global_position + Vector2(facing_direction * 76.0, -118.0)
	wave.z_index = 25

	var outer := Polygon2D.new()
	outer.color = Color(0.78, 0.16, 1.0, 0.85)
	outer.polygon = PackedVector2Array([
		Vector2(-12 * facing_direction, -48),
		Vector2(28 * facing_direction, -26),
		Vector2(44 * facing_direction, 0),
		Vector2(28 * facing_direction, 26),
		Vector2(-12 * facing_direction, 48),
		Vector2(8 * facing_direction, 0)
	])
	wave.add_child(outer)

	var core := Polygon2D.new()
	core.color = Color(0.98, 0.85, 1.0, 0.95)
	core.polygon = PackedVector2Array([
		Vector2(0, -30),
		Vector2(24 * facing_direction, 0),
		Vector2(0, 30),
		Vector2(10 * facing_direction, 0)
	])
	wave.add_child(core)

	get_parent().add_child(wave)
	var tw: Tween = wave.create_tween()
	tw.set_parallel(true)
	tw.tween_property(wave, "global_position:x", wave.global_position.x + facing_direction * 310.0, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(wave, "modulate:a", 0.0, 0.34).set_delay(0.08)
	tw.chain().tween_callback(wave.queue_free)


func _on_damaged(_amount: float) -> void:
	if current_state == State.DEAD:
		return

	var selected_sfx_path: String = hurt_sfx_path
	if selected_sfx_path.is_empty() or not ResourceLoader.exists(selected_sfx_path):
		selected_sfx_path = DEFAULT_HURT_SFX_PATH
	CombatFeedback.play_sound(self, selected_sfx_path, -0.5, 0.04)
	_try_speak_from_pool(POLEMIC_HURT_LINES, 0.35, 2.6)

	_special_motion_timer = 0.0
	_consecutive_hits += 1
	_release_combat_resources()

	if melee_attack != null:
		melee_attack.cancel_attack()
	if punch_visual != null:
		punch_visual.visible = false

	var evade_threshold: int = 5 if _is_easy_difficulty() else 3
	if _consecutive_hits >= evade_threshold and _evade_cooldown <= 0.0:
		_consecutive_hits = 0
		_evade_cooldown = 4.8 if _is_easy_difficulty() else 2.8
		current_state = State.FLANKING
		_state_timer = 0.36
		var away_x: float = -facing_direction
		if player_target != null and is_instance_valid(player_target):
			away_x = signf(global_position.x - player_target.global_position.x)
			if away_x == 0.0:
				away_x = -facing_direction
		var dodge_y: float = 1.0 if (randi() % 2 == 0) else -1.0
		_special_motion_timer = 0.24
		_special_motion_velocity = Vector2(away_x * 270.0, dodge_y * 170.0)
		_play_anim("crouch")
		return

	current_state = State.HURT
	_state_timer = hurt_duration
	if visual_root != null:
		visual_root.modulate = Color(2.0, 0.3, 0.3, 1.0)

	var knockback_dir: float = -facing_direction
	if player_target != null and is_instance_valid(player_target):
		knockback_dir = signf(global_position.x - player_target.global_position.x)
		if knockback_dir == 0.0:
			knockback_dir = -facing_direction

	if not (current_state == State.FALL or current_state == State.DOWNED):
		velocity = Vector2(knockback_dir * recoil_distance * 2.0, 0)
	_play_anim("hurt")


func _try_speak_from_pool(pool: Array[String], chance: float = 0.6, duration: float = 3.6) -> void:
	if pool.is_empty() or _speech_cooldown > 0.0 or not is_inside_tree():
		return
	if health_component != null and health_component.is_dead:
		return
	if randf() > chance:
		return
	var candidates: Array[String] = []
	for line: String in pool:
		if line != _last_speech_line:
			candidates.append(line)
	if candidates.is_empty():
		candidates = pool
	var chosen: String = candidates[randi() % candidates.size()]
	_last_speech_line = chosen
	_speech_cooldown = randf_range(4.5, 6.8)
	show_speech_bubble(chosen, duration)


func trigger_environmental_knockdown(push_velocity: Vector2) -> void:
	_special_motion_timer = 0.0
	super.trigger_environmental_knockdown(push_velocity)


func _start_death_fade_sequence() -> void:
	if skip_death_fade:
		if visual_root != null:
			visual_root.modulate = Color.WHITE
			visual_root.rotation_degrees = 0.0
		_play_anim("hurt")
		return
	super._start_death_fade_sequence()


func _on_died() -> void:
	clear_speech_bubble()
	super._on_died()


func _is_easy_difficulty() -> bool:
	var session: Node = get_node_or_null("/root/GameSession")
	if session != null and "difficulty_id" in session:
		return str(session.get("difficulty_id")).to_lower() == "facil"
	return false
