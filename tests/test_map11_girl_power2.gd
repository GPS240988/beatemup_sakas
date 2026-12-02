extends SceneTree

var _passed: int = 0
var _failed: int = 0


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
		print("  [OK] " + msg)
	else:
		_failed += 1
		print("  [FAIL] " + msg)


func _init() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("=== TESTE MAP 11 & GIRL POWER 2 ===")

	var gp2_scene: PackedScene = load("res://scenes/actors/enemies/girl_power2_enemy.tscn") as PackedScene
	_assert(gp2_scene != null, "1. Cena girl_power2_enemy.tscn carrega")

	var gp2_inst: Node = gp2_scene.instantiate() if gp2_scene != null else null
	_assert(gp2_inst != null and gp2_inst is EnemyAI, "1. GirlPower2Enemy herda de EnemyAI")
	if gp2_inst != null:
		var frames: SpriteFrames = (gp2_inst.get_node_or_null("Visual/AnimatedSprite2D") as AnimatedSprite2D).sprite_frames
		_assert(frames != null and frames.has_animation(&"sweep") and frames.has_animation(&"jump_kick") and frames.has_animation(&"kick") and frames.has_animation(&"dash"), "2. SpriteFrames possui sweep, jump_kick, kick e dash")
		_assert(str(gp2_inst.get("hurt_sfx_path")) == "res://assets/audio/sfx/ai_pai.mp3", "3. GirlPower2 usa ai_pai.mp3 por padrão")
		gp2_inst.free()

	var gp1_scene: PackedScene = load("res://scenes/actors/enemies/girl_power_enemy.tscn") as PackedScene
	var gp1_inst: Node = gp1_scene.instantiate() if gp1_scene != null else null
	if gp1_inst != null:
		_assert(str(gp1_inst.get("hurt_sfx_path")) == "res://assets/audio/sfx/ai_pai.mp3", "3. GirlPower original usa ai_pai.mp3 por padrão")
		gp1_inst.free()

	var map11_scene: PackedScene = load("res://scenes/levels/map_11.tscn") as PackedScene
	_assert(map11_scene != null, "4. Cena map_11.tscn carrega")
	var map11: Node = map11_scene.instantiate() if map11_scene != null else null
	_assert(map11 != null, "4. Map11 instancia com sucesso")
	if map11 != null:
		root.add_child(map11)
		await process_frame
		var enemies_root: Node = map11.get_node_or_null("World/Actors/Enemies")
		var gp1_count: int = 0
		var gp2_count: int = 0
		var preacher_count: int = 0
		if enemies_root != null:
			for ch: Node in enemies_root.get_children():
				var scr: Script = ch.get_script() as Script
				var p: String = scr.resource_path if scr != null else ""
				if p.ends_with("/girl_power2_enemy.gd"):
					gp2_count += 1
				elif p.ends_with("/girl_power_enemy.gd"):
					gp1_count += 1
				elif p.ends_with("/preacher_enemy.gd"):
					preacher_count += 1
		_assert(gp2_count == 2 and gp1_count == 1 and preacher_count == 0, "5. Map11 inicia com 2 GirlPower2, 1 GirlPower e 0 Pregadores")

		var resp_scenes: Array = map11.get("reinforcement_enemy_scenes")
		var resp_gp2: int = 0
		var resp_gp1: int = 0
		for sc: PackedScene in resp_scenes:
			if sc != null:
				if sc.resource_path.ends_with("girl_power2_enemy.tscn"):
					resp_gp2 += 1
				elif sc.resource_path.ends_with("girl_power_enemy.tscn"):
					resp_gp1 += 1
		_assert(bool(map11.get("reinforcement_waves_enabled")) and resp_gp2 == 2 and resp_gp1 == 1, "6. Respawn configurado com 2 GirlPower2 e 1 GirlPower")

		var dialogue: Array = map11.get("FINAL_REENCONTRO_DIALOGUE")
		_assert(dialogue.size() == 7 and str(dialogue[0].get("text", "")) == "Reencontro...", "7. Diálogo final do Reencontro completo (7 falas)")

		map11.queue_free()
		await process_frame

	print("RESULTADO TESTE MAP 11: %d passaram, %d falharam" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
