class_name HeldItemCombatComponent
extends Node

## Aplica o perfil da arma ao MeleeAttack canônico do jogador.
## Não cria hitbox, busca de alvos, DamageInfo ou dano paralelo.

const CombatFeedbackClass = preload("res://scripts/combat/combat_feedback.gd")

var current_profile: HeldItemProfile = null
var current_durability: int = -1
var _pending_profile: HeldItemProfile = null
var _pending_durability: int = -1
var _has_pending_profile_change: bool = false
var _owner_player: Node2D = null
var _melee_attack: MeleeAttack = null
var _anim_sprite: AnimatedSprite2D = null
var _saved_attack_values: Dictionary = {}
var _has_saved_values: bool = false
var _swing_tween: Tween = null
var _thrown_in_current_attack: bool = false


static func attach_to_player(player: Node) -> HeldItemCombatComponent:
	if player == null or not is_instance_valid(player):
		return null
	var existing := player.get_node_or_null("HeldItemCombatComponent") as HeldItemCombatComponent
	if existing != null:
		return existing
	var component := HeldItemCombatComponent.new()
	component.name = "HeldItemCombatComponent"
	player.add_child(component)
	return component


func _ready() -> void:
	_owner_player = get_parent() as Node2D
	if _owner_player == null:
		return
	_melee_attack = _owner_player.get_node_or_null("MeleeAttack") as MeleeAttack
	_anim_sprite = _owner_player.get_node_or_null("Visual/AnimatedSprite2D") as AnimatedSprite2D
	if _melee_attack == null:
		return
	if not _melee_attack.attack_started.is_connected(_on_attack_started):
		_melee_attack.attack_started.connect(_on_attack_started)
	if not _melee_attack.attack_phase_changed.is_connected(_on_attack_phase_changed):
		_melee_attack.attack_phase_changed.connect(_on_attack_phase_changed)
	if not _melee_attack.attack_ended.is_connected(_on_attack_ended):
		_melee_attack.attack_ended.connect(_on_attack_ended)
	if not _melee_attack.target_hit.is_connected(_on_target_hit):
		_melee_attack.target_hit.connect(_on_target_hit)


func set_profile(profile: HeldItemProfile, initial_durability: int = -1) -> void:
	var resolved_durability: int = -1
	if profile != null and profile.attack_enabled:
		resolved_durability = initial_durability if initial_durability > 0 else profile.max_durability
	if _melee_attack != null and _melee_attack.is_attacking:
		_pending_profile = profile if profile != null and profile.attack_enabled else null
		_pending_durability = resolved_durability
		_has_pending_profile_change = true
		return
	current_profile = profile if profile != null and profile.attack_enabled else null
	current_durability = resolved_durability if current_profile != null else -1
	_pending_profile = null
	_pending_durability = -1
	_has_pending_profile_change = false


func clear_profile(expected_item_id: StringName = &"") -> void:
	var candidate: HeldItemProfile = current_profile
	if candidate == null and _has_pending_profile_change:
		candidate = _pending_profile
	if candidate == null:
		return
	if expected_item_id != &"" and candidate.item_id != expected_item_id:
		return
	if _melee_attack != null and _melee_attack.is_attacking:
		_pending_profile = null
		_has_pending_profile_change = true
		return
	current_profile = null
	_pending_profile = null
	_has_pending_profile_change = false
	_restore_attack_values()


func is_item_combat_enabled() -> bool:
	return current_profile != null and current_profile.attack_enabled


func _on_attack_phase_changed(new_phase: int) -> void:
	if new_phase == MeleeAttack.Phase.INACTIVE:
		_reset_swing_arc()
		_restore_attack_values()
		_apply_pending_profile()
		return
	if not _can_apply_item_profile_to_current_attack():
		return
	_save_attack_values()
	_apply_profile_attack()
	_apply_phase_timing(new_phase)
	if new_phase == MeleeAttack.Phase.STARTUP:
		_start_swing_startup()
	elif new_phase == MeleeAttack.Phase.ACTIVE:
		_start_swing_active()
	elif new_phase == MeleeAttack.Phase.RECOVERY:
		_start_swing_recovery()


func _on_attack_started() -> void:
	_thrown_in_current_attack = false
	if not _can_apply_item_profile_to_current_attack():
		return
	_save_attack_values()
	_apply_profile_attack()
	_apply_phase_timing(_melee_attack.current_phase)
	var target_anim: StringName = resolve_attack_animation_name()
	if _anim_sprite != null and target_anim != &"":
		if _anim_sprite.sprite_frames != null and _anim_sprite.sprite_frames.has_animation(target_anim):
			_anim_sprite.play(target_anim)
	if _melee_attack.current_phase == MeleeAttack.Phase.STARTUP:
		_start_swing_startup()


func resolve_attack_animation_name() -> StringName:
	if current_profile == null:
		return &""
	if _anim_sprite != null and _anim_sprite.sprite_frames != null:
		if current_profile.attack_animation != &"" and _anim_sprite.sprite_frames.has_animation(current_profile.attack_animation):
			return current_profile.attack_animation
		var grip_anim: StringName = &"hold_attack_2h" if current_profile.grip_mode == HeldItemProfile.GripMode.TWO_HANDS else &"hold_attack_1h"
		if _anim_sprite.sprite_frames.has_animation(grip_anim):
			return grip_anim
		var fallback_anim: StringName = &"heavy" if current_profile.grip_mode == HeldItemProfile.GripMode.TWO_HANDS else &"punch"
		if _anim_sprite.sprite_frames.has_animation(fallback_anim):
			return fallback_anim
	return current_profile.attack_animation


func _on_attack_ended() -> void:
	if current_profile != null and current_profile.throws_on_attack and not _thrown_in_current_attack:
		_execute_throw_on_attack(null)
	_reset_swing_arc()
	_restore_attack_values()
	_apply_pending_profile()


func _can_apply_item_profile_to_current_attack() -> bool:
	if not is_item_combat_enabled() or _melee_attack == null:
		return false
	# A voadora tem dados e hitbox próprios no PlayerController. O perfil da arma
	# não pode sobrescrever dano, alcance ou temporização do ataque aéreo.
	if _owner_player != null and "_current_attack_anim" in _owner_player:
		if StringName(str(_owner_player.get("_current_attack_anim"))) == &"jump_atk":
			return false
	return true


func _apply_pending_profile() -> void:
	if not _has_pending_profile_change:
		return
	current_profile = _pending_profile
	if current_profile != null:
		current_durability = _pending_durability if _pending_durability > 0 else current_profile.max_durability
	else:
		current_durability = -1
	_pending_profile = null
	_pending_durability = -1
	_has_pending_profile_change = false


func _on_target_hit(target: Node, _damage: float) -> void:
	if current_profile == null or not current_profile.attack_enabled:
		return
	_apply_hit_impact_recoil()
	if current_profile.throws_on_attack and not _thrown_in_current_attack:
		_execute_throw_on_attack(target)
		return
	if current_profile.breaks_on_hit:
		_break_item()
		return
	if current_durability > 0:
		current_durability -= 1
		if current_durability <= 0:
			_break_item()


## Executa o arremesso balístico do item ao atacar (ex: Havaianas de Pau saindo voando da mão)
func _execute_throw_on_attack(hit_target: Node = null) -> void:
	if _thrown_in_current_attack or current_profile == null:
		return
	_thrown_in_current_attack = true
	var profile: HeldItemProfile = current_profile
	var item_id: StringName = profile.item_id
	var remaining_dur: int = current_durability
	if remaining_dur > 0:
		remaining_dur -= 1

	var facing: float = _melee_attack.facing_direction if _melee_attack != null else 1.0
	var player_pos: Vector2 = _owner_player.global_position if _owner_player != null and is_instance_valid(_owner_player) else Vector2.ZERO
	var start_pos: Vector2 = player_pos + Vector2(facing * 20.0, -80.0)

	var target_land_pos: Vector2 = player_pos + Vector2(facing * 420.0, 0.0)
	if hit_target != null and is_instance_valid(hit_target) and hit_target is Node2D:
		var target_pos: Vector2 = (hit_target as Node2D).global_position
		target_land_pos = Vector2(target_pos.x + facing * 24.0, target_pos.y)

	# Desequipa das mãos do jogador imediatamente
	if _owner_player != null:
		var held: HeldItemComponent = _owner_player.get_node_or_null("Visual/HeldItemComponent") as HeldItemComponent
		if held != null:
			held.unequip_item(item_id)
	clear_profile(item_id)

	# O chinelo nunca se destrói completamente ao ser arremessado: sempre cai no chão
	if profile.ground_pickup_scene != null:
		var host: Node = _owner_player.get_parent() if _owner_player != null and _owner_player.get_parent() != null else (get_tree().current_scene if get_tree() != null else null)
		if host != null:
			var pickup_node: Node2D = profile.ground_pickup_scene.instantiate() as Node2D
			if pickup_node != null:
				if "remaining_durability" in pickup_node:
					pickup_node.set("remaining_durability", remaining_dur)
				host.add_child(pickup_node)
				if pickup_node.has_method("launch_thrown_trajectory"):
					pickup_node.call("launch_thrown_trajectory",
						start_pos, target_land_pos, 0.45,
						_owner_player,
						profile.attack_damage,
						profile.attack_damage_percent_max_hp,
						profile.attack_knockback,
						profile.attack_can_knockdown,
						profile.attack_impact_profile,
						profile.attack_depth_tolerance
					)
				else:
					pickup_node.global_position = target_land_pos


func _apply_hit_impact_recoil() -> void:
	if _owner_player == null or current_profile == null:
		return
	var held: HeldItemComponent = _owner_player.get_node_or_null("Visual/HeldItemComponent") as HeldItemComponent
	if held == null:
		return
	var shudder_dir: float = -1.0 if _melee_attack == null or _melee_attack.facing_direction >= 0.0 else 1.0
	var shudder_angle: float = 6.0 if current_profile.grip_mode == HeldItemProfile.GripMode.TWO_HANDS else 3.5
	if held.is_using_pose_driven_grip():
		held.set_swing_additive_angle(shudder_dir * shudder_angle)
		return
	var spr: Sprite2D = held.get_item_sprite()
	if spr != null:
		spr.rotation_degrees += shudder_dir * shudder_angle


func _break_item() -> void:
	if current_profile == null:
		return
	var item_id: StringName = current_profile.item_id
	var sfx: String = current_profile.break_sfx_profile
	if sfx != "":
		CombatFeedbackClass.play_impact_sound(_owner_player if _owner_player != null else self, sfx)
	if _owner_player != null:
		var held: HeldItemComponent = _owner_player.get_node_or_null("Visual/HeldItemComponent") as HeldItemComponent
		if held != null:
			held.unequip_item(item_id)
	clear_profile(item_id)


func _kill_swing_tween() -> void:
	if _swing_tween != null and _swing_tween.is_valid():
		_swing_tween.kill()
	_swing_tween = null


func _start_swing_startup() -> void:
	if current_profile == null or not current_profile.swing_arc_enabled or _owner_player == null:
		return
	var held: HeldItemComponent = _owner_player.get_node_or_null("Visual/HeldItemComponent") as HeldItemComponent
	if held == null or held.is_using_pose_driven_grip():
		return
	var spr: Sprite2D = held.get_item_sprite()
	if spr == null:
		return
	_kill_swing_tween()
	var start_rot: float = current_profile.rotation_degrees + current_profile.swing_start_angle
	var dur: float = current_profile.attack_startup if current_profile.override_attack_timing else (_melee_attack.startup_duration if _melee_attack != null else 0.08)
	_swing_tween = create_tween()
	if _swing_tween != null:
		_swing_tween.tween_property(spr, "rotation_degrees", start_rot, maxf(0.01, dur)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _start_swing_active() -> void:
	if current_profile == null or not current_profile.swing_arc_enabled or _owner_player == null:
		return
	if current_profile.grip_mode == HeldItemProfile.GripMode.TWO_HANDS and "velocity" in _owner_player:
		var lunge_dir: float = _melee_attack.facing_direction if _melee_attack != null else 1.0
		_owner_player.velocity.x = lunge_dir * 165.0
	var held: HeldItemComponent = _owner_player.get_node_or_null("Visual/HeldItemComponent") as HeldItemComponent
	if held == null:
		return
	var dur: float = current_profile.attack_active if current_profile.override_attack_timing else (_melee_attack.active_duration if _melee_attack != null else 0.12)
	if held.is_using_pose_driven_grip():
		_kill_swing_tween()
		var add_start: float = current_profile.swing_start_angle * 0.30
		var add_end: float = current_profile.swing_end_angle * 0.40
		held.set_swing_additive_angle(add_start)
		_swing_tween = create_tween()
		if _swing_tween != null:
			_swing_tween.tween_method(held.set_swing_additive_angle, add_start, add_end, maxf(0.01, dur)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		return
	var spr: Sprite2D = held.get_item_sprite()
	if spr == null:
		return
	_kill_swing_tween()
	var start_rot: float = current_profile.rotation_degrees + current_profile.swing_start_angle
	var end_rot: float = current_profile.rotation_degrees + current_profile.swing_end_angle
	spr.rotation_degrees = start_rot
	_swing_tween = create_tween()
	if _swing_tween != null:
		_swing_tween.tween_property(spr, "rotation_degrees", end_rot, maxf(0.01, dur)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _start_swing_recovery() -> void:
	if current_profile == null or not current_profile.swing_arc_enabled or _owner_player == null:
		return
	var held: HeldItemComponent = _owner_player.get_node_or_null("Visual/HeldItemComponent") as HeldItemComponent
	if held == null:
		return
	if held.is_using_pose_driven_grip():
		held.set_swing_additive_angle(0.0)
		return
	var spr: Sprite2D = held.get_item_sprite()
	if spr == null:
		return
	_kill_swing_tween()
	var rest_rot: float = current_profile.rotation_degrees
	var dur: float = current_profile.attack_recovery if current_profile.override_attack_timing else (_melee_attack.recovery_duration if _melee_attack != null else 0.20)
	_swing_tween = create_tween()
	if _swing_tween != null:
		_swing_tween.tween_property(spr, "rotation_degrees", rest_rot, maxf(0.01, dur)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _start_swing_arc() -> void:
	_start_swing_active()


func _reset_swing_arc() -> void:
	_kill_swing_tween()
	if _owner_player == null:
		return
	var held: HeldItemComponent = _owner_player.get_node_or_null("Visual/HeldItemComponent") as HeldItemComponent
	if held == null:
		return
	held.set_swing_additive_angle(0.0)
	if held.is_using_pose_driven_grip():
		return
	var spr: Sprite2D = held.get_item_sprite()
	if spr != null and current_profile != null:
		spr.rotation_degrees = current_profile.rotation_degrees


func _save_attack_values() -> void:
	if _has_saved_values or _melee_attack == null:
		return
	var hitbox_size: Vector2 = Vector2.ZERO
	if _melee_attack.hitbox_shape != null and _melee_attack.hitbox_shape.shape is RectangleShape2D:
		hitbox_size = (_melee_attack.hitbox_shape.shape as RectangleShape2D).size
	_saved_attack_values = {
		"damage": _melee_attack.damage,
		"damage_percent_max_hp": _melee_attack.damage_percent_max_hp,
		"horizontal_range": _melee_attack.horizontal_range,
		"depth_tolerance": _melee_attack.depth_tolerance,
		"startup_duration": _melee_attack.startup_duration,
		"active_duration": _melee_attack.active_duration,
		"recovery_duration": _melee_attack.recovery_duration,
		"attack_cooldown": _melee_attack.attack_cooldown,
		"knockback_force": _melee_attack.knockback_force,
		"hitstun_duration": _melee_attack.hitstun_duration,
		"hitstop_duration": _melee_attack.hitstop_duration,
		"can_knockdown": _melee_attack.can_knockdown,
		"impact_profile": _melee_attack.impact_profile,
		"preferred_regions": _melee_attack.preferred_regions.duplicate(),
		"hitbox_offset_y": _melee_attack.hitbox_offset_y,
		"can_hit_props": _melee_attack.can_hit_props,
		"is_projectile": _melee_attack.is_projectile,
		"check_obstacles": _melee_attack.check_obstacles,
		"obstacle_collision_mask": _melee_attack.obstacle_collision_mask,
		"hitbox_size": hitbox_size
	}
	_has_saved_values = true


func prepare_profile_attack() -> void:
	if not _can_apply_item_profile_to_current_attack():
		return
	_save_attack_values()
	_apply_profile_attack()
	if current_profile != null and current_profile.override_attack_timing and _melee_attack != null:
		_melee_attack.startup_duration = current_profile.attack_startup
		_melee_attack.active_duration = current_profile.attack_active
		_melee_attack.recovery_duration = current_profile.attack_recovery
		_melee_attack.attack_cooldown = current_profile.attack_startup + current_profile.attack_active + current_profile.attack_recovery


func _apply_profile_attack() -> void:
	if _melee_attack == null or current_profile == null:
		return
	_melee_attack.is_projectile = false
	_melee_attack.damage = current_profile.attack_damage
	_melee_attack.damage_percent_max_hp = current_profile.attack_damage_percent_max_hp
	_melee_attack.horizontal_range = current_profile.attack_range
	_melee_attack.depth_tolerance = current_profile.attack_depth_tolerance
	_melee_attack.knockback_force = current_profile.attack_knockback
	_melee_attack.hitstun_duration = current_profile.attack_hitstun
	_melee_attack.hitstop_duration = current_profile.attack_hitstop
	_melee_attack.can_knockdown = current_profile.attack_can_knockdown
	_melee_attack.impact_profile = current_profile.attack_impact_profile
	_melee_attack.preferred_regions = current_profile.attack_preferred_regions.duplicate()
	_melee_attack.hitbox_offset_y = current_profile.attack_hitbox_offset_y
	_melee_attack.can_hit_props = current_profile.attack_can_hit_props
	_melee_attack.check_obstacles = current_profile.attack_check_obstacles
	_melee_attack.obstacle_collision_mask = current_profile.attack_obstacle_collision_mask
	if _melee_attack.hitbox_shape != null and _melee_attack.hitbox_shape.shape is RectangleShape2D:
		(_melee_attack.hitbox_shape.shape as RectangleShape2D).size = Vector2(
			current_profile.attack_range,
			current_profile.attack_hitbox_height
		)
	_melee_attack._update_hitbox_transform()


func _apply_phase_timing(new_phase: int) -> void:
	if current_profile == null or not current_profile.override_attack_timing or _melee_attack == null:
		return
	_melee_attack.startup_duration = current_profile.attack_startup
	_melee_attack.active_duration = current_profile.attack_active
	_melee_attack.recovery_duration = current_profile.attack_recovery
	_melee_attack.attack_cooldown = current_profile.attack_startup + current_profile.attack_active + current_profile.attack_recovery
	match new_phase:
		MeleeAttack.Phase.STARTUP:
			_melee_attack._phase_timer = current_profile.attack_startup
		MeleeAttack.Phase.ACTIVE:
			_melee_attack._phase_timer = current_profile.attack_active
		MeleeAttack.Phase.RECOVERY:
			_melee_attack._phase_timer = current_profile.attack_recovery


func _restore_attack_values() -> void:
	if not _has_saved_values or _melee_attack == null:
		_saved_attack_values.clear()
		_has_saved_values = false
		return
	_melee_attack.damage = float(_saved_attack_values.get("damage", _melee_attack.damage))
	_melee_attack.damage_percent_max_hp = float(_saved_attack_values.get("damage_percent_max_hp", 0.0))
	_melee_attack.horizontal_range = float(_saved_attack_values.get("horizontal_range", _melee_attack.horizontal_range))
	_melee_attack.depth_tolerance = float(_saved_attack_values.get("depth_tolerance", _melee_attack.depth_tolerance))
	_melee_attack.startup_duration = float(_saved_attack_values.get("startup_duration", _melee_attack.startup_duration))
	_melee_attack.active_duration = float(_saved_attack_values.get("active_duration", _melee_attack.active_duration))
	_melee_attack.recovery_duration = float(_saved_attack_values.get("recovery_duration", _melee_attack.recovery_duration))
	_melee_attack.attack_cooldown = float(_saved_attack_values.get("attack_cooldown", _melee_attack.attack_cooldown))
	_melee_attack.knockback_force = float(_saved_attack_values.get("knockback_force", _melee_attack.knockback_force))
	_melee_attack.hitstun_duration = float(_saved_attack_values.get("hitstun_duration", _melee_attack.hitstun_duration))
	_melee_attack.hitstop_duration = float(_saved_attack_values.get("hitstop_duration", _melee_attack.hitstop_duration))
	_melee_attack.can_knockdown = bool(_saved_attack_values.get("can_knockdown", _melee_attack.can_knockdown))
	_melee_attack.impact_profile = str(_saved_attack_values.get("impact_profile", _melee_attack.impact_profile))
	var regions: Variant = _saved_attack_values.get("preferred_regions", [])
	_melee_attack.preferred_regions = regions.duplicate() if regions is Array else []
	_melee_attack.hitbox_offset_y = float(_saved_attack_values.get("hitbox_offset_y", _melee_attack.hitbox_offset_y))
	_melee_attack.can_hit_props = bool(_saved_attack_values.get("can_hit_props", _melee_attack.can_hit_props))
	_melee_attack.is_projectile = bool(_saved_attack_values.get("is_projectile", _melee_attack.is_projectile))
	_melee_attack.check_obstacles = bool(_saved_attack_values.get("check_obstacles", _melee_attack.check_obstacles))
	_melee_attack.obstacle_collision_mask = int(_saved_attack_values.get("obstacle_collision_mask", _melee_attack.obstacle_collision_mask))
	var old_size: Variant = _saved_attack_values.get("hitbox_size", Vector2.ZERO)
	if _melee_attack.hitbox_shape != null and _melee_attack.hitbox_shape.shape is RectangleShape2D and old_size is Vector2 and old_size != Vector2.ZERO:
		(_melee_attack.hitbox_shape.shape as RectangleShape2D).size = old_size
	_melee_attack._update_hitbox_transform()
	_saved_attack_values.clear()
	_has_saved_values = false
