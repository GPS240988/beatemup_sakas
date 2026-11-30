extends BaseLevel

## Map 10 — Estação Vila Prudente: A Plataforma (Estágio 3, Fase 3-2).
## A abertura apresenta o diálogo oficial da manifestação temporal no piso.
## A marca visual é narrativa e não está gravada no background.

const PLATFORM_SEQUENCE_PATH: String = "res://resources/story/story_phase3_2_platform.tres"
const PLATFORM_DIRECTOR_PATH: String = "res://scenes/ui/narrative_director_stage3_platform.tscn"

var _opening_flow_pending: bool = false
var _opening_tree_was_paused: bool = false


func _ready() -> void:
	stage_number = 3
	section_number = 2
	map_index = 10
	map_group = "fase3"
	map_name = "Estágio 03 - A Plataforma"
	next_map_scene_path = ""
	victory_scene_path = "res://scenes/ui/map_menu.tscn"

	# A Plataforma é um trecho de investigação e revelação; não herda o combate
	# de entrada do Map 9. Remoção síncrona antes da inicialização do BaseLevel.
	var enemies: Node = get_node_or_null("World/Actors/Enemies")
	if enemies != null:
		for enemy in enemies.get_children():
			enemies.remove_child(enemy)
			enemy.free()

	super._ready()

	if hud != null and hud.label_level_name != null:
		hud.label_level_name.text = "FASE 3-2 · ESTAÇÃO VILA PRUDENTE — A PLATAFORMA"

	_start_platform_narrative()


func _start_platform_narrative() -> void:
	if Engine.is_editor_hint() or _opening_flow_pending:
		return
	if not ResourceLoader.exists(PLATFORM_SEQUENCE_PATH) or not ResourceLoader.exists(PLATFORM_DIRECTOR_PATH):
		push_error("Map10: sequência ou diretor narrativo da Plataforma não encontrado.")
		return

	var director_scene: PackedScene = load(PLATFORM_DIRECTOR_PATH) as PackedScene
	if director_scene == null:
		push_error("Map10: falha ao carregar o diretor narrativo da Plataforma.")
		return

	var director: NarrativeDirector = director_scene.instantiate() as NarrativeDirector
	if director == null:
		push_error("Map10: diretor narrativo incompatível.")
		return

	_opening_flow_pending = true
	var tree: SceneTree = get_tree()
	_opening_tree_was_paused = tree.paused
	tree.paused = true

	director.name = "Stage3PlatformNarrativeDirector"
	director.process_mode = Node.PROCESS_MODE_ALWAYS
	director.sequence_completed.connect(_on_platform_narrative_finished, CONNECT_ONE_SHOT)
	director.sequence_skipped.connect(_on_platform_narrative_finished, CONNECT_ONE_SHOT)
	add_child(director)
	director.play_sequence_from_path(PLATFORM_SEQUENCE_PATH)


func _on_platform_narrative_finished(_sequence_id: String = "") -> void:
	if not _opening_flow_pending:
		return
	_opening_flow_pending = false
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = _opening_tree_was_paused
	_setup_level_bgm()
