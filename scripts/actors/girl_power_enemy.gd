extends EnemyAI

## Estilo tático Girl Power: bastão como arma principal e variação real por arquétipo.
## O vocal de dano padrão utiliza ai_pai.mp3 em canal exclusivo (tanto para
## inimigas iniciais quanto para as de respawn, sem sobreposição).

const DEFAULT_HURT_SFX_PATH: String = "res://assets/audio/sfx/ai_pai.mp3"
@export_file("*.wav", "*.mp3") var hurt_sfx_path: String = DEFAULT_HURT_SFX_PATH


func _apply_archetype_configuration() -> void:
	super._apply_archetype_configuration()

	match archetype:
		Archetype.AGGRESSOR:
			speed_x = 175.0
			speed_y = 118.0
			attack_horizontal_distance = 132.0
			attack_depth_tolerance = 30.0
			attack_windup_seconds = 0.20
			attack_cooldown = 1.12
			recovery_duration = 0.48
			recoil_distance = 38.0
		Archetype.TANK:
			speed_x = 100.0
			speed_y = 75.0
			attack_horizontal_distance = 118.0
			attack_depth_tolerance = 32.0
			attack_windup_seconds = 0.58
			attack_cooldown = 1.90
			recovery_duration = 0.72
			recoil_distance = 24.0
		Archetype.FLANKER:
			speed_x = 160.0
			speed_y = 115.0
			attack_horizontal_distance = 104.0
			attack_depth_tolerance = 24.0
			attack_windup_seconds = 0.26
			attack_cooldown = 0.86
			recovery_duration = 0.30
			recoil_distance = 22.0
		_:
			speed_x = 132.0
			speed_y = 90.0
			attack_horizontal_distance = 120.0
			attack_depth_tolerance = 28.0
			attack_windup_seconds = 0.38
			attack_cooldown = 1.35
			recovery_duration = 0.55
			recoil_distance = 34.0


func _trigger_attack() -> void:
	if melee_attack == null or not is_instance_valid(melee_attack):
		return

	current_state = State.ATTACKING
	melee_attack.target_group = "player"
	melee_attack.preferred_regions = ["head", "upper_torso"]
	melee_attack.hitbox_offset_y = -125.0
	melee_attack.can_knockdown = false
	melee_attack.impact_profile = "punch"
	melee_attack.is_projectile = false
	melee_attack.check_obstacles = true
	melee_attack.obstacle_collision_mask = 2
	melee_attack.recovery_duration = recovery_duration
	melee_attack.attack_cooldown = attack_cooldown

	match archetype:
		Archetype.AGGRESSOR:
			melee_attack.damage = 18.0
			melee_attack.horizontal_range = 132.0
			melee_attack.depth_tolerance = 30.0
			melee_attack.active_duration = 0.16
			melee_attack.knockback_force = 132.0
			melee_attack.hitstun_duration = 0.24
		Archetype.TANK:
			melee_attack.damage = 25.0
			melee_attack.horizontal_range = 118.0
			melee_attack.depth_tolerance = 32.0
			melee_attack.active_duration = 0.22
			melee_attack.knockback_force = 165.0
			melee_attack.hitstun_duration = 0.30
			melee_attack.impact_profile = "heavy"
			melee_attack.can_knockdown = true
			melee_attack.preferred_regions = ["head", "upper_torso"]
		Archetype.FLANKER:
			melee_attack.damage = 11.0
			melee_attack.horizontal_range = 104.0
			melee_attack.depth_tolerance = 24.0
			melee_attack.active_duration = 0.12
			melee_attack.knockback_force = 88.0
			melee_attack.hitstun_duration = 0.16
			melee_attack.preferred_regions = ["upper_torso", "head"]
		_:
			melee_attack.damage = 14.0
			melee_attack.horizontal_range = 120.0
			melee_attack.depth_tolerance = 28.0
			melee_attack.active_duration = 0.14
			melee_attack.knockback_force = 105.0
			melee_attack.hitstun_duration = 0.20

	# A animação punch contém os cinco quadros do golpe de bastão original.
	_play_anim("punch")
	melee_attack.execute_attack(facing_direction)


func _on_damaged(_amount: float) -> void:
	if current_state == State.DEAD:
		return

	var selected_sfx_path: String = hurt_sfx_path
	if selected_sfx_path.is_empty() or not ResourceLoader.exists(selected_sfx_path):
		selected_sfx_path = DEFAULT_HURT_SFX_PATH
	CombatFeedback.play_sound(self, selected_sfx_path, -0.5, 0.04)
	_release_combat_resources()

	if melee_attack != null:
		melee_attack.cancel_attack()
	if punch_visual != null:
		punch_visual.visible = false

	current_state = State.HURT
	_state_timer = hurt_duration
	if visual_root != null:
		visual_root.modulate = Color(2.0, 0.3, 0.3, 1.0)

	var knockback_dir: float = -facing_direction
	if player_target != null:
		knockback_dir = signf(global_position.x - player_target.global_position.x)
	velocity = Vector2(knockback_dir * 120.0, 0.0)


func _show_speech_bubble(dialogue_text: String) -> void:
	show_speech_bubble(dialogue_text)


func _clear_speech_bubble() -> void:
	clear_speech_bubble()


func _on_died() -> void:
	clear_speech_bubble()
	super._on_died()
