extends "res://scripts/levels/map_10_train_depth.gd"

const Map10PlatformIncidentClass = preload("res://scripts/levels/map_10_platform_incident.gd")
const PLATFORM_GLASS_SHATTERED_META: StringName = &"map10_platform_screen_door_shattered"


func _run_map10_boarding_cinematic() -> void:
	# O jogador fica travado antes da ocorrência; nenhum input do combate passa para o trem.
	var active_player: PlayerController = get_player()
	if active_player != null and is_instance_valid(active_player):
		active_player.set_qte_locked(true)
		active_player.set_cutscene_walk_override(true)
		active_player.velocity = Vector2.ZERO
		active_player.facing_direction = 1.0
		if active_player.visual_root != null:
			active_player.visual_root.scale.x = absf(active_player.visual_root.scale.x)
		if active_player.anim_sprite != null and active_player.anim_sprite.sprite_frames != null and active_player.anim_sprite.sprite_frames.has_animation("idle"):
			active_player.anim_sprite.play("idle")

	var train_door_center: Vector2 = DEPTH_TRAIN_STOP_POSITION + DEPTH_TRAIN_DOOR_LOCAL_CENTER
	await Map10PlatformIncidentClass.play(self, train_door_center)
	await super._run_map10_boarding_cinematic()


func _create_boarding_train() -> void:
	# O método-base cria o trem e o overlay de profundidade. Se o vidro foi
	# estilhaçado, remove somente a folha direita atingida pela garçonete.
	super._create_boarding_train()
	if not bool(get_meta(PLATFORM_GLASS_SHATTERED_META, false)):
		return

	var overlay: Node2D = get_node_or_null("BoardingPlatformDepthOverlay") as Node2D
	if overlay == null:
		return
	var broken_leaf: Node = overlay.get_node_or_null("PlatformScreenDoorRight")
	if broken_leaf != null:
		broken_leaf.queue_free()
