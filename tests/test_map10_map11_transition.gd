extends SceneTree

## Verificações headless de estrutura e integridade do elo Map10 -> Map11.
## A cinemática completa exige runtime e fixtures de combate; este teste garante
## os recursos, a cena de destino e a presença de um único protagonista.

func _initialize() -> void:
	var map10_scene: PackedScene = load("res://scenes/levels/map_10.tscn") as PackedScene
	assert(map10_scene != null, "Map10 precisa continuar carregável")
	var map10_instance: Node = map10_scene.instantiate()
	assert(map10_instance != null, "Map10 precisa instanciar")
	assert(map10_instance.get_script() != null, "Map10 precisa manter script próprio")
	assert(str(map10_instance.get_script().resource_path).ends_with("/map_10.gd"), "Map10 deve usar map_10.gd")
	var map10_actors: Node = map10_instance.get_node("World/Actors")
	var map10_player_count: int = 0
	for actor: Node in map10_actors.get_children():
		if actor.is_in_group("player"):
			map10_player_count += 1
	assert(map10_player_count == 1, "Map10 deve manter apenas um protagonista")
	map10_instance.free()

	var map11_scene: PackedScene = load("res://scenes/levels/map_11.tscn") as PackedScene
	assert(map11_scene != null, "Map11 precisa continuar carregável")
	var map11_instance: Node = map11_scene.instantiate()
	assert(map11_instance != null, "Map11 precisa instanciar")
	assert(str(map11_instance.get_script().resource_path).ends_with("/map_11.gd"), "Map11 deve usar map_11.gd")

	var player: Node = map11_instance.get_node_or_null("World/Actors/Player")
	assert(player != null, "Map11 precisa conter o Player selecionado")
	var player_count: int = 0
	var actors_root: Node = map11_instance.get_node("World/Actors")
	for actor: Node in actors_root.get_children():
		if actor.is_in_group("player"):
			player_count += 1
	assert(player_count == 1, "Map11 deve conter exatamente um protagonista")

	var interior_texture: Texture2D = load("res://assets/backgrounds/maps/fase3/Fase3-3.webp") as Texture2D
	assert(interior_texture != null, "O background do vagão precisa carregar")
	assert(interior_texture.get_size() == Vector2(2048.0, 704.0), "O background do vagão deve respeitar 2048x704")
	assert(load("res://assets/sprites/props/metro/metro_train_carriage.png") is Texture2D, "O asset lateral do trem precisa carregar")
	assert(load("res://assets/sprites/props/metro/metro_train_open_door.png") is Texture2D, "O detalhe de porta aberta precisa carregar")

	var map10_source_file: FileAccess = FileAccess.open("res://scripts/levels/map_10.gd", FileAccess.READ)
	assert(map10_source_file != null, "Script do Map10 precisa estar acessível")
	var map10_source: String = map10_source_file.get_as_text()
	map10_source_file.close()
	assert(map10_source.contains("set_input_as_handled()"), "A cinemática do Map10 deve consumir input")
	assert(map10_source.contains("&\"ui_cancel\"") and map10_source.contains("&\"attack_aerial\""), "A cinemática deve liberar os controles de navegação e combate")
	assert(map10_source.contains("_boarding_cinematic_started"), "A entrada da cinemática deve ser protegida contra duplicidade")
	assert(map10_source.contains("set_cutscene_walk_override(true)"), "O embarque precisa usar o override de caminhada cinematográfica")
	assert(map10_source.contains("change_scene_to_packed(destination_scene)"), "A troca para Map11 precisa validar a PackedScene antes de sair do Map10")

	var map11_source_file: FileAccess = FileAccess.open("res://scripts/levels/map_11.gd", FileAccess.READ)
	assert(map11_source_file != null, "Script do Map11 precisa estar acessível")
	var map11_source: String = map11_source_file.get_as_text()
	map11_source_file.close()
	assert(map11_source.contains("set_input_as_handled()"), "A chegada ao Map11 deve bloquear input até o fade-in concluir")
	assert(map11_source.contains("_remove_inherited_enemies()") and map11_source.contains("_remove_inherited_props()"), "Map11 não deve herdar os inimigos e pickups da plataforma")
	assert(map11_source.contains("set_qte_locked(true)"), "O protagonista deve permanecer bloqueado durante o fade-in de chegada")

	map11_instance.free()
	print("PASS: Map10 -> Map11: recursos carregáveis, destino válido e um único Player.")
	quit(0)
