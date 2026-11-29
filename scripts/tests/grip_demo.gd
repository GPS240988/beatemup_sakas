extends Node2D

## Demonstração visual das 7 poses de empunhadura universal (1H e 2H, ambos sentidos).
## Pode ser executada diretamente no Godot (F6) para inspeção visual frame a frame.

const PlayerScene: PackedScene = preload("res://scenes/actors/player/player.tscn")
const UmbrellaProfile: HeldItemProfile = preload("res://resources/items/held_item_profiles/metro_umbrella.tres")
const ExtinguisherProfile: HeldItemProfile = preload("res://resources/items/held_item_profiles/metro_fire_extinguisher.tres")


func _ready() -> void:
	var specs: Array[Dictionary] = [
		{"label": "1. 1H Idle (Guarda-chuva)", "pos": Vector2(160, 290), "profile": UmbrellaProfile, "anim": &"hold_idle_1h", "facing": 1.0},
		{"label": "2. 1H Walk", "pos": Vector2(360, 290), "profile": UmbrellaProfile, "anim": &"hold_walk_1h", "facing": 1.0},
		{"label": "3. 1H Attack", "pos": Vector2(560, 290), "profile": UmbrellaProfile, "anim": &"hold_attack_1h", "facing": 1.0},
		{"label": "4. 1H Espelhado (-X)", "pos": Vector2(760, 290), "profile": UmbrellaProfile, "anim": &"hold_idle_1h", "facing": -1.0},
		{"label": "5. 2H Idle (Extintor)", "pos": Vector2(200, 620), "profile": ExtinguisherProfile, "anim": &"hold_idle_2h", "facing": 1.0},
		{"label": "6. 2H Walk", "pos": Vector2(440, 620), "profile": ExtinguisherProfile, "anim": &"hold_walk_2h", "facing": 1.0},
		{"label": "7. 2H Attack", "pos": Vector2(680, 620), "profile": ExtinguisherProfile, "anim": &"hold_attack_2h", "facing": 1.0},
		{"label": "8. 2H Espelhado (-X)", "pos": Vector2(920, 620), "profile": ExtinguisherProfile, "anim": &"hold_idle_2h", "facing": -1.0},
	]
	for spec in specs:
		var p := PlayerScene.instantiate() as PlayerController
		p.position = spec["pos"]
		p.set_physics_process(false)
		add_child(p)
		p._update_facing_direction(float(spec["facing"]))
		var held := HeldItemComponent.attach_to_player(p)
		held.equip_profile(spec["profile"] as HeldItemProfile)
		p.anim_sprite.play(spec["anim"] as StringName)
		var lbl := Label.new()
		lbl.text = str(spec["label"])
		lbl.position = (spec["pos"] as Vector2) + Vector2(-75, 16)
		add_child(lbl)
