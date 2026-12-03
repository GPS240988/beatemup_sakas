class_name StoryIntroScene
extends Control

## Cena dedicada para apresentação da Abertura Narrativa de Saka's: A Última Ficha.
## Transiciona automaticamente para a Fase 1 (scenes/levels/map_1.tscn) ao concluir ou pular.
## Possui proteção explícita contra sangramento de input (Space/Enter) para o gameplay.
## Em estrita conformidade com Direcao_de_Arte.md e GAME_RULES.md.

const TARGET_LEVEL_SCENE: String = "res://scenes/levels/map_1.tscn"
const STORY_SEQUENCE_PATH: String = "res://resources/story/story_intro_map1.tres"


@onready var narrative_director: NarrativeDirector = %NarrativeDirector

var _is_transitioning: bool = false


func _ready() -> void:
	var pack_mgr = get_node_or_null("/root/PackManager")
	if pack_mgr != null and pack_mgr.has_method("ensure_pack_loaded_async"):
		await pack_mgr.ensure_pack_loaded_async("story_cinematics")
		await pack_mgr.ensure_pack_loaded_async("audio_bgm")
		if not is_inside_tree():
			return

	if narrative_director != null:
		narrative_director.sequence_completed.connect(_on_intro_completed)
		narrative_director.sequence_skipped.connect(_on_intro_skipped)
		narrative_director.play_sequence_from_path(STORY_SEQUENCE_PATH)


func _on_intro_completed(_seq_id: String) -> void:
	_advance_to_game()


func _on_intro_skipped(_seq_id: String) -> void:
	_advance_to_game()


func _advance_to_game() -> void:
	if _is_transitioning:
		return
	_is_transitioning = true

	var session = get_node_or_null("/root/GameSession")
	if session != null and "has_played_intro" in session:
		session.has_played_intro = true

	if get_viewport() != null:
		get_viewport().set_input_as_handled()

	# Proteção canônica contra avanço acidental para ações de gameplay:
	# Libera quaisquer ações que possam estar mapeadas para a Barra de Espaço ou Enter
	Input.action_release("jump")
	Input.action_release("attack")
	Input.action_release("attack_punch")
	Input.action_release("attack_aerial")
	Input.action_release("ui_accept")

	# Aguarda breve período de estabilização de inputs antes de instanciar a fase
	await get_tree().create_timer(0.08).timeout

	var pack_mgr = get_node_or_null("/root/PackManager")
	if pack_mgr != null and pack_mgr.has_method("ensure_packs_for_scene_async"):
		await pack_mgr.ensure_packs_for_scene_async(TARGET_LEVEL_SCENE)
		if not is_inside_tree():
			return

	var err := get_tree().change_scene_to_file(TARGET_LEVEL_SCENE)
	if err != OK:
		_is_transitioning = false
		printerr("Erro ao carregar a Fase 1 a partir da introdução: ", err)
