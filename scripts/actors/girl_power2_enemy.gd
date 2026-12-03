extends EnemyAI

## Girl Power 2 — Lutadora ágil e evasiva do confronto final no vagão (Map 11).
## Estilo dinâmico que foge do padrão "vai pra frente e apanha":
## - Alterna entre Soco Rápido, Chute Alto, Rasteira Deslizante e Voadora Aérea.
## - Realiza esquiva diagonal/recuo após receber pressão consecutiva para trocar de ângulo.
## - Compartilha o mesmo canal exclusivo ai_pai.mp3 da GirlPowerEnemy ao sofrer dano.

const DEFAULT_HURT_SFX_PATH: String = "res://assets/audio/sfx/ai_pai.mp3"
@export_file("*.wav", "*.mp3") var hurt_sfx_path: String = DEFAULT_HURT_SFX_PATH

const POLEMIC_COMBAT_LINES: Array[String] = [
	"Empoderamento aqui se resolve na voadora!",
	"Menos discurso pronto e mais respeito no vagão!",
	"Quer dar palpite? Toma essa rasteira de resposta!",
	"Homem tentando ensinar como luta? Já ouvi essa!",
	"Ninguém solta o bastão de ninguém nessa estação!",
	"Vai tentar dar palestra agora ou só desviar?!",
	"Hoje a aula de defesa pessoal é prática e sem aviso!",
	"Corre não, que a pauta do dia é nocaute!",
]

const POLEMIC_HURT_LINES: Array[String] = [
	"Agressor! Ainda vai se arrepender de levantar a mão!",
	"Covarde! Só sabe bater porque não aguenta o debate!",
	"Ai! Espera eu levantar pra ver quem manda!",
	"Isso foi baixo até pro nível dessa estação!",
]

enum MoveType {
	PUNCH,
	KICK,
	SWEEP,
	JUMP_KICK
}

var _last_move: int = MoveType.PUNCH
var _consecutive_hits: int = 0
var _evade_cooldown: float = 0.0
var _special_motion_timer: float = 0.0
var _special_motion_velocity: Vector2 = Vector2.ZERO
var _is_air_lunge: bool = false
var _air_lunge_elapsed: float = 0.0
var _air_lunge_duration: float = 0.36
var _saved_sprite_y: float = -120.0
var _speech_cooldown: float = 0.0
var _last_speech_line: String = ""


func _ready() -> void:
	super._ready()
	_speech_cooldown = randf_range(0.8, 2.6)
	if anim_sprite != null:
		_saved_sprite_y = anim_sprite.position.y


func _physics_process(delta: float) -> void:
	if _speech_cooldown > 0.0:
		_speech_cooldown = maxf(0.0, _speech_cooldown - delta)
	if _evade_cooldown > 0.0:
		_evade_cooldown = maxf(0.0, _evade_cooldown - delta)

	# Movimento cinético especial durante rasteira, voadora ou esquiva tática.
	if _special_motion_timer > 0.0 and current_state != State.DEAD and current_state != State.HURT and current_state != State.FALL:
		_special_motion_timer = maxf(0.0, _special_motion_timer - delta)
		velocity = _special_motion_velocity
		move_and_slide()
		if _is_air_lunge and anim_sprite != null:
			_air_lunge_elapsed += delta
			var t: float = clampf(_air_lunge_elapsed / _air_lunge_duration, 0.0, 1.0)
			anim_sprite.position.y = _saved_sprite_y - sin(t * PI) * 62.0
			if _special_motion_timer <= 0.0:
				_is_air_lunge = false
				anim_sprite.position.y = _saved_sprite_y
		return

	if _is_air_lunge and anim_sprite != null:
		_is_air_lunge = false
		anim_sprite.position.y = _saved_sprite_y

	super._physics_process(delta)

	# Durante perseguição de média/longa distância, alterna visualmente para corrida dinâmica (dash).
	if current_state == State.APPROACHING and player_target != null and is_instance_valid(player_target):
		var dist_x: float = absf(player_target.global_position.x - global_position.x)
		if dist_x > 165.0 and anim_sprite != null and anim_sprite.sprite_frames != null and anim_sprite.sprite_frames.has_animation(&"dash"):
			_play_anim("dash")


func _apply_archetype_configuration() -> void:
	super._apply_archetype_configuration()

	match archetype:
		Archetype.AGGRESSOR:
			speed_x = 195.0
			speed_y = 135.0
			attack_horizontal_distance = 148.0
			attack_depth_tolerance = 32.0
			attack_windup_seconds = 0.22
			attack_cooldown = 0.95
			recovery_duration = 0.38
			recoil_distance = 44.0
		Archetype.TANK:
			speed_x = 145.0
			speed_y = 105.0
			attack_horizontal_distance = 136.0
			attack_depth_tolerance = 34.0
			attack_windup_seconds = 0.36
			attack_cooldown = 1.30
			recovery_duration = 0.50
			recoil_distance = 30.0
		Archetype.FLANKER:
			speed_x = 210.0
			speed_y = 145.0
			attack_horizontal_distance = 160.0
			attack_depth_tolerance = 30.0
			attack_windup_seconds = 0.24
			attack_cooldown = 0.85
			recovery_duration = 0.30
			recoil_distance = 40.0
		_:
			speed_x = 175.0
			speed_y = 122.0
			attack_horizontal_distance = 142.0
			attack_depth_tolerance = 30.0
			attack_windup_seconds = 0.26
			attack_cooldown = 1.05
			recovery_duration = 0.40
			recoil_distance = 36.0


func _trigger_attack() -> void:
	if melee_attack == null or not is_instance_valid(melee_attack):
		return

	_consecutive_hits = 0
	current_state = State.ATTACKING
	melee_attack.target_group = "player"
	melee_attack.is_projectile = false
	melee_attack.check_obstacles = true
	melee_attack.obstacle_collision_mask = 2
	melee_attack.recovery_duration = recovery_duration
	melee_attack.attack_cooldown = attack_cooldown

	var dist_x: float = 100.0
	if player_target != null and is_instance_valid(player_target):
		dist_x = absf(player_target.global_position.x - global_position.x)

	var chosen_move: int = _choose_dynamic_move(dist_x)
	_last_move = chosen_move

	match chosen_move:
		MoveType.SWEEP:
			melee_attack.damage = 14.0
			melee_attack.horizontal_range = 148.0
			melee_attack.depth_tolerance = 30.0
			melee_attack.active_duration = 0.24
			melee_attack.knockback_force = 120.0
			melee_attack.hitstun_duration = 0.26
			melee_attack.can_knockdown = true
			melee_attack.impact_profile = "kick"
			melee_attack.hitbox_offset_y = -40.0
			melee_attack.preferred_regions = ["legs", "lower_torso"]
			_special_motion_timer = 0.26
			_special_motion_velocity = Vector2(facing_direction * 310.0, 0.0)
			_play_anim("sweep")
		MoveType.JUMP_KICK:
			melee_attack.damage = 18.0
			melee_attack.horizontal_range = 152.0
			melee_attack.depth_tolerance = 32.0
			melee_attack.active_duration = 0.28
			melee_attack.knockback_force = 155.0
			melee_attack.hitstun_duration = 0.28
			melee_attack.can_knockdown = true
			melee_attack.impact_profile = "heavy"
			melee_attack.hitbox_offset_y = -115.0
			melee_attack.preferred_regions = ["head", "upper_torso"]
			_special_motion_timer = _air_lunge_duration
			_special_motion_velocity = Vector2(facing_direction * 290.0, 0.0)
			_is_air_lunge = true
			_air_lunge_elapsed = 0.0
			_play_anim("jump_kick")
		MoveType.KICK:
			melee_attack.damage = 16.0
			melee_attack.horizontal_range = 136.0
			melee_attack.depth_tolerance = 30.0
			melee_attack.active_duration = 0.18
			melee_attack.knockback_force = 140.0
			melee_attack.hitstun_duration = 0.24
			melee_attack.can_knockdown = (archetype == Archetype.TANK or archetype == Archetype.AGGRESSOR)
			melee_attack.impact_profile = "kick"
			melee_attack.hitbox_offset_y = -132.0
			melee_attack.preferred_regions = ["head", "upper_torso"]
			_play_anim("kick")
		_:
			melee_attack.damage = 12.0
			melee_attack.horizontal_range = 124.0
			melee_attack.depth_tolerance = 28.0
			melee_attack.active_duration = 0.14
			melee_attack.knockback_force = 95.0
			melee_attack.hitstun_duration = 0.18
			melee_attack.can_knockdown = false
			melee_attack.impact_profile = "punch"
			melee_attack.hitbox_offset_y = -125.0
			melee_attack.preferred_regions = ["head", "upper_torso"]
			_special_motion_timer = 0.12
			_special_motion_velocity = Vector2(facing_direction * 140.0, 0.0)
			_play_anim("punch")

	_try_speak_from_pool(POLEMIC_COMBAT_LINES, 0.55, 3.6)
	melee_attack.execute_attack(facing_direction)


func _choose_dynamic_move(dist_x: float) -> int:
	var pool: Array[int] = []
	if dist_x > 120.0:
		pool = [MoveType.SWEEP, MoveType.JUMP_KICK, MoveType.KICK]
	else:
		pool = [MoveType.PUNCH, MoveType.KICK, MoveType.SWEEP]
	if pool.size() > 1 and pool.has(_last_move):
		pool.erase(_last_move)
	return pool[randi() % pool.size()]


func _on_damaged(_amount: float) -> void:
	if current_state == State.DEAD:
		return

	var selected_sfx_path: String = hurt_sfx_path
	if selected_sfx_path.is_empty() or not ResourceLoader.exists(selected_sfx_path):
		selected_sfx_path = DEFAULT_HURT_SFX_PATH
	CombatFeedback.play_sound(self, selected_sfx_path, -0.5, 0.04)
	_try_speak_from_pool(POLEMIC_HURT_LINES, 0.30, 2.5)

	_special_motion_timer = 0.0
	_is_air_lunge = false
	if anim_sprite != null:
		anim_sprite.position.y = _saved_sprite_y

	_consecutive_hits += 1
	_release_combat_resources()

	if melee_attack != null:
		melee_attack.cancel_attack()
	if punch_visual != null:
		punch_visual.visible = false

	var evade_hit_threshold: int = 4 if _is_easy_difficulty() else 2
	var evade_cd_seconds: float = 5.5 if _is_easy_difficulty() else 2.6

	# Ao receber golpes seguidos, faz uma esquiva lateral + recuo rápido para fugir do stunlock.
	if _consecutive_hits >= evade_hit_threshold and _evade_cooldown <= 0.0:
		_consecutive_hits = 0
		_evade_cooldown = evade_cd_seconds
		current_state = State.FLANKING
		_state_timer = 0.34
		var away_x: float = -facing_direction
		if player_target != null and is_instance_valid(player_target):
			away_x = signf(global_position.x - player_target.global_position.x)
			if away_x == 0.0:
				away_x = -facing_direction
		var dodge_y: float = 1.0 if (randi() % 2 == 0) else -1.0
		_special_motion_timer = 0.24
		_special_motion_velocity = Vector2(away_x * 260.0, dodge_y * 175.0)
		if visual_root != null:
			visual_root.modulate = Color(1.3, 1.3, 1.8, 1.0)
			get_tree().create_timer(0.18).timeout.connect(func() -> void:
				if is_instance_valid(self) and visual_root != null:
					visual_root.modulate = Color.WHITE
			)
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
		velocity = Vector2(knockback_dir * recoil_distance * 2.5, 0)
	_play_anim("hurt")


func _try_speak_from_pool(pool: Array[String], chance: float = 0.5, duration: float = 3.6) -> void:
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
	_speech_cooldown = randf_range(5.5, 8.5)
	show_speech_bubble(chosen, duration)


func _on_died() -> void:
	clear_speech_bubble()
	super._on_died()


func trigger_environmental_knockdown(push_velocity: Vector2) -> void:
	_special_motion_timer = 0.0
	_is_air_lunge = false
	if anim_sprite != null:
		anim_sprite.position.y = _saved_sprite_y
	super.trigger_environmental_knockdown(push_velocity)


func _is_easy_difficulty() -> bool:
	var session: Node = get_node_or_null("/root/GameSession")
	if session != null and "difficulty_id" in session:
		return str(session.get("difficulty_id")).to_lower() == "facil"
	return false
