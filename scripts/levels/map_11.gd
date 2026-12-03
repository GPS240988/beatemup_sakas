extends BaseLevel

## Map 11 — Interior do Metrô (Estágio 3, Fase 3-3 — Último mapa do Estágio 3).
## Orquestra as 3 etapas ferroviárias do vagão em movimento:
## 1) Leva 1 (2x GirlPower2 + 1x GirlPower + respawn 2x GirlPower2 + 1x GirlPower) -> trem desacelera no último e para.
## 2) Partida (papapa_metro -> proximaestacao) + Leva 2 (1 Bêbado rastejando 10s + 2 Pregadores + respawn 3 feministas aleatórias) -> trem para.
## 3) Partida (papapa_metro -> proximaestacao) + Boss Feminista -> diálogo final "Reencontro".

const ARRIVAL_FADE_DURATION: float = 0.68
const EXIT_FADE_DURATION: float = 0.75

const GIRL_POWER_ENEMY_SCENE: PackedScene = preload("res://scenes/actors/enemies/girl_power_enemy.tscn")
const GIRL_POWER2_ENEMY_SCENE: PackedScene = preload("res://scenes/actors/enemies/girl_power2_enemy.tscn")
const BEBADO_ENEMY_SCENE: PackedScene = preload("res://scenes/actors/enemies/bebado_enemy.tscn")
const PREACHER_ENEMY_SCENE: PackedScene = preload("res://scenes/actors/enemies/preacher_enemy.tscn")
const BOSS_FEMINISTA_SCENE: PackedScene = preload("res://scenes/actors/enemies/boss_feminista.tscn")

const StandardDialogueBoxClass = preload("res://scripts/ui/standard_dialogue_box.gd")
const Map11TrainAtmosphereClass = preload("res://scripts/events/map11_train_atmosphere.gd")
const MetroEmergencyPanelClass = preload("res://scripts/props/metro_emergency_panel.gd")
const BRASILEIRO_22_FRAMES_PATH: String = "res://scenes/actors/npc/brasileiro_22_frames.tres"

const PAPAPA_METRO_SFX_PATH: String = "res://assets/audio/sfx/papapa_metro.mp3"
const PROXIMA_ESTACAO_SFX_PATH: String = "res://assets/audio/sfx/proximaestacao.mp3"
const ESTACAO_DEVIR_VOICE_PATH: String = "res://assets/audio/sfx/estacao_devir.wav"
const TACKLE_IMPACT_SFX_PATH: String = "res://assets/audio/sfx/finalizador_3_guilherme.mp3"
const EMERGENCY_PANEL_POSITION: Vector2 = Vector2(560.0, 395.0)

const WAVE_INTRO_ZOOM: Vector2 = Vector2(1.28, 1.28)
const WAVE_INTRO_PAN_DURATION: float = 0.42
const WAVE_INTRO_RETURN_DURATION: float = 0.50
const WAVE_INTRO_LINE_DURATION: float = 1.65
const BOSS_INTRO_LINE: String = "Cade o Gabriel? Trouxe o cintaralho para conversarmos a sós."
const BOSS_INTRO_LINE_DURATION: float = 2.80
const WAVE_INTRO_FOCUS_Y_OFFSET: float = 135.0
const BEBADO_INTRO_LINES: Array[String] = [
	"*Hic!* Sai da frente que hoje eu tô atravessando o vagão!",
]

const WAGON_WALKABLE_MIN_X: float = 90.0
const WAGON_WALKABLE_MAX_X: float = 1958.0
const WAGON_WALKABLE_MIN_Y: float = 515.0
const WAGON_WALKABLE_MAX_Y: float = 688.0

enum Map11Wave {
	WAVE_1_FEMINISTAS,
	WAVE_2_STATION,
	WAVE_3_BOSS,
	COMPLETED
}

const SPEAKER_PORTRAIT_PATHS: Dictionary = {
	"ALESSANDRO": "res://assets/ui/hud/portraits/portrait_alessandro.png",
	"GUILHERME": "res://assets/ui/hud/portraits/portrait_guilherme.png",
	"GABRIEL": "res://assets/ui/hud/portraits/portrait_gabriel.png",
	"JULIANA": "res://assets/ui/hud/portraits/portrait_juliana.png",
	"ANDRÉ": "res://assets/ui/hud/portraits/portrait_andre.png",
	"ANDRE": "res://assets/ui/hud/portraits/portrait_andre.png",
}

const FINAL_REENCONTRO_DIALOGUE: Array[Dictionary] = [
	{"speaker": "ALESSANDRO", "text": "Reencontro..."},
	{"speaker": "GUILHERME", "text": "Foi essa a palavra que você usou quando contou o que aconteceu com Fernando."},
	{"speaker": "ALESSANDRO", "text": "Era o que eu e Fernando precisávamos resolver antes do Reencontro."},
	{"speaker": "GABRIEL", "text": "Então esse nome não apareceu por acaso."},
	{"speaker": "JULIANA", "text": "Ainda não sabemos o que significa. Mas agora temos uma pista."},
	{"speaker": "ANDRÉ", "text": "Pelo menos temos uma pergunta nova para responder."},
	{"speaker": "GUILHERME", "text": "Vamos descobrir o que era esse Reencontro, porque a princípio não foi o que marcamos dias atrás."},
]

var _arrival_input_locked: bool = true
var _arrival_fade_layer: CanvasLayer = null
var _arrival_fade: ColorRect = null
var _final_dialogue_started: bool = false
var _story_dialogue_active: bool = false
var _story_advance_requested: bool = false

var _station_audio_player: AudioStreamPlayer = null
var _metronotrilho_player: AudioStreamPlayer = null
var _atmosphere: Map11TrainAtmosphereClass = null
var _emergency_panel: MetroEmergencyPanelClass = null
var _panel_focus_active: bool = false

var _current_wave: int = Map11Wave.WAVE_1_FEMINISTAS
var _wave_transition_in_progress: bool = false
var _slowing_triggered_for_wave: bool = false
var _wave_speech_active: bool = false
var _boss_feminista_ref: CharacterBody2D = null
var _boss_defeat_cinematic_active: bool = false
var _awaiting_reencontro_panel: bool = false
var _panel_guidance_label: Label = null


func _ready() -> void:
	stage_number = 3
	section_number = 3
	map_index = 11
	map_group = "fase3"
	map_name = "Estágio 03 - Interior do Metrô"
	next_map_scene_path = ""
	victory_scene_path = "res://scenes/ui/map_menu.tscn"
	is_final_map = true

	# Leva 1 — Respawn espelhado da formação inicial: 2 GirlPower2 + 1 GirlPower.
	reinforcement_waves_enabled = true
	reinforcement_enemy_scene = GIRL_POWER2_ENEMY_SCENE
	reinforcement_enemy_scenes = [
		GIRL_POWER2_ENEMY_SCENE,
		GIRL_POWER2_ENEMY_SCENE,
		GIRL_POWER_ENEMY_SCENE,
	]
	reinforcement_trigger_enemy_count = 1
	reinforcement_delay_seconds = 2.4
	reinforcement_count = 3
	reinforcement_archetypes = [1, 2, 3]

	_remove_inherited_preachers()
	_remove_inherited_props()
	_remove_inherited_exit_area()
	_configure_wagon_navigation()

	_stop_inherited_menu_bgm()
	super._ready()

	if hud != null and hud.has_method("set_level"):
		hud.set_level(map_index)
	if hud != null and hud.label_level_name != null:
		hud.label_level_name.text = "FASE 3-3 · ESTAÇÃO VILA PRUDENTE — INTERIOR DO VAGÃO"

	if player != null and is_instance_valid(player):
		player.enable_manual_bounds = true
		player.walkable_bounds = Rect2(
			Vector2(WAGON_WALKABLE_MIN_X, WAGON_WALKABLE_MIN_Y),
			Vector2(WAGON_WALKABLE_MAX_X - WAGON_WALKABLE_MIN_X, WAGON_WALKABLE_MAX_Y - WAGON_WALKABLE_MIN_Y)
		)
		player.velocity = Vector2.ZERO
		player.set_qte_locked(true)
		if player.anim_sprite != null and player.anim_sprite.sprite_frames != null and player.anim_sprite.sprite_frames.has_animation("idle"):
			player.anim_sprite.play("idle")

	if siga_indicator != null:
		siga_indicator.deactivate()
		siga_indicator.visible = false

	_setup_train_atmosphere_and_panel()
	_start_initial_station_audio()
	_play_arrival_fade_in()


func _physics_process(delta: float) -> void:
	if not _boss_defeat_cinematic_active:
		super._physics_process(delta)
	if player != null and is_instance_valid(player) and player.enable_manual_bounds and not _boss_defeat_cinematic_active:
		player.global_position.x = clampf(player.global_position.x, WAGON_WALKABLE_MIN_X, WAGON_WALKABLE_MAX_X)
		player.global_position.y = clampf(player.global_position.y, WAGON_WALKABLE_MIN_Y, WAGON_WALKABLE_MAX_Y)
	var enemies_root: Node = get_node_or_null("World/Actors/Enemies")
	if enemies_root == null:
		return
	for enemy: Node in enemies_root.get_children():
		if enemy is CharacterBody2D and is_instance_valid(enemy) and enemy != _boss_feminista_ref:
			var body: CharacterBody2D = enemy as CharacterBody2D
			body.global_position.x = clampf(body.global_position.x, WAGON_WALKABLE_MIN_X, WAGON_WALKABLE_MAX_X)
			body.global_position.y = clampf(body.global_position.y, WAGON_WALKABLE_MIN_Y, WAGON_WALKABLE_MAX_Y)
		elif enemy is CharacterBody2D and is_instance_valid(enemy) and not _boss_defeat_cinematic_active:
			var boss_body: CharacterBody2D = enemy as CharacterBody2D
			boss_body.global_position.x = clampf(boss_body.global_position.x, WAGON_WALKABLE_MIN_X, WAGON_WALKABLE_MAX_X)
			boss_body.global_position.y = clampf(boss_body.global_position.y, WAGON_WALKABLE_MIN_Y, WAGON_WALKABLE_MAX_Y)


func _exit_tree() -> void:
	if is_inside_tree() and get_tree() != null:
		if _wave_speech_active or _boss_defeat_cinematic_active or _panel_focus_active or _story_dialogue_active:
			get_tree().paused = false
	super._exit_tree()


func _input(_event: InputEvent) -> void:
	if not _arrival_input_locked and not _final_dialogue_started and not _wave_speech_active and not _boss_defeat_cinematic_active:
		return
	var viewport: Viewport = get_viewport()
	if viewport != null:
		viewport.set_input_as_handled()


func _remove_inherited_preachers() -> void:
	var enemies_root: Node = get_node_or_null("World/Actors/Enemies")
	if enemies_root == null:
		return

	for enemy: Node in enemies_root.get_children().duplicate():
		var enemy_script: Script = enemy.get_script() as Script
		var script_path: String = enemy_script.resource_path if enemy_script != null else ""
		var is_inherited_preacher: bool = (
			str(enemy.name).begins_with("PreacherEnemy_")
			or script_path.ends_with("/preacher_enemy.gd")
		)
		if not is_inherited_preacher:
			continue
		enemy.remove_from_group("enemies")
		enemy.remove_from_group("damageable")
		enemy.remove_from_group("actors")
		enemy.set_process(false)
		enemy.set_physics_process(false)
		enemies_root.remove_child(enemy)
		enemy.free()


func _remove_inherited_props() -> void:
	var props_root: Node = get_node_or_null("World/Props")
	if props_root == null:
		return

	for prop_container: Node in props_root.get_children().duplicate():
		for prop: Node in prop_container.get_children().duplicate():
			if prop.name == "DadoContinuePickup" or prop is DadoContinuePickup:
				continue
			prop.remove_from_group("interactables")
			prop.remove_from_group("damageable")
			prop.set_process(false)
			prop.set_physics_process(false)
			prop_container.remove_child(prop)
			prop.free()


func _remove_inherited_exit_area() -> void:
	if exit_area != null and is_instance_valid(exit_area):
		exit_area.monitoring = false
		exit_area.monitorable = false
		var exit_parent: Node = exit_area.get_parent()
		if exit_parent != null:
			exit_parent.remove_child(exit_area)
		exit_area.free()
	exit_area = null


func _configure_wagon_navigation() -> void:
	var navigation_region: NavigationRegion2D = get_node_or_null("NavigationRegion2D") as NavigationRegion2D
	if navigation_region == null:
		return
	var nav_poly := NavigationPolygon.new()
	nav_poly.vertices = PackedVector2Array([
		Vector2(WAGON_WALKABLE_MIN_X, WAGON_WALKABLE_MIN_Y),
		Vector2(WAGON_WALKABLE_MAX_X, WAGON_WALKABLE_MIN_Y),
		Vector2(WAGON_WALKABLE_MAX_X, WAGON_WALKABLE_MAX_Y),
		Vector2(WAGON_WALKABLE_MIN_X, WAGON_WALKABLE_MAX_Y),
	])
	nav_poly.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	navigation_region.navigation_polygon = nav_poly


func _on_enemy_defeated(enemy: CharacterBody2D) -> void:
	super._on_enemy_defeated(enemy)
	_check_last_enemy_slowdown()


func _count_living_enemies() -> int:
	if combat_director == null:
		return 0
	var count: int = 0
	for candidate: CharacterBody2D in combat_director.alive_enemies:
		if candidate == null or not is_instance_valid(candidate):
			continue
		if "health_component" in candidate and candidate.health_component != null and candidate.health_component.is_dead:
			continue
		if "current_state" in candidate and int(candidate.get("current_state")) == 12: # EnemyAI.State.DEAD
			continue
		count += 1
	return count


func _check_last_enemy_slowdown() -> void:
	if _slowing_triggered_for_wave or _wave_transition_in_progress:
		return
	if _current_wave != Map11Wave.WAVE_1_FEMINISTAS and _current_wave != Map11Wave.WAVE_2_STATION:
		return
	if combat_director == null:
		return
	# Somente quando já não há mais spawns/respawn pendentes e resta exatamente 1 vivo.
	if combat_director.pending_spawns_count <= 0 and _pending_reinforcements_to_spawn <= 0 and _count_living_enemies() == 1:
		_slowing_triggered_for_wave = true
		if _atmosphere != null and is_instance_valid(_atmosphere):
			_atmosphere.begin_slowing_to_stop()


func _on_encounter_cleared() -> void:
	if _wave_transition_in_progress or _final_dialogue_started or _transitioning:
		return
	if combat_director != null and (combat_director.pending_spawns_count > 0 or not combat_director.alive_enemies.is_empty()):
		return
	if _pending_reinforcements_to_spawn > 0:
		return

	match _current_wave:
		Map11Wave.WAVE_1_FEMINISTAS:
			_transition_to_wave_2()
		Map11Wave.WAVE_2_STATION:
			_transition_to_wave_3_boss()
		Map11Wave.WAVE_3_BOSS:
			_current_wave = Map11Wave.COMPLETED
			_wave_transition_in_progress = true
			if _atmosphere != null and is_instance_valid(_atmosphere):
				# Mantém o metrô correndo e faixa sonora ativa, bloqueando apenas eventos de piscar durante a cinemática.
				_atmosphere.set_events_enabled(false)
			if siga_indicator != null:
				siga_indicator.deactivate()
				siga_indicator.visible = false
			_run_boss_defeat_window_crash_cinematic()


func _transition_to_wave_2() -> void:
	_wave_transition_in_progress = true
	_slowing_triggered_for_wave = false
	var tree: SceneTree = get_tree()
	if tree == null:
		return

	# Trem termina de parar após a morte da última inimiga da Leva 1.
	if _atmosphere != null and is_instance_valid(_atmosphere):
		await _atmosphere.complete_stop()

	await tree.create_timer(0.65).timeout
	if not is_instance_valid(self):
		return

	# Toca papapa_metro -> proximaestacao e o trem volta a andar.
	await _play_station_chime_and_announcement()
	if not is_instance_valid(self):
		return

	if _atmosphere != null and is_instance_valid(_atmosphere):
		_atmosphere.resume_departure()

	# Configura respawn da Leva 2: 3 feministas aleatórias (GirlPower ou GirlPower2).
	_current_wave = Map11Wave.WAVE_2_STATION
	_reinforcement_wave_triggered = false
	reinforcement_waves_enabled = true
	reinforcement_trigger_enemy_count = 1
	reinforcement_delay_seconds = 2.6
	reinforcement_count = 3
	reinforcement_enemy_scenes = _build_random_feminist_scenes(3)
	reinforcement_archetypes = [1, 2, 3]
	if combat_director != null and combat_director.has_method("reset_for_next_wave"):
		combat_director.reset_for_next_wave()

	var wave2_actors: Array[Node2D] = _spawn_wave_2_actors()
	if not wave2_actors.is_empty():
		await _present_actors_polemic_speeches(wave2_actors, WAVE_INTRO_LINE_DURATION)
	if not is_instance_valid(self):
		return
	_wave_transition_in_progress = false


func _transition_to_wave_3_boss() -> void:
	_wave_transition_in_progress = true
	_slowing_triggered_for_wave = false
	var tree: SceneTree = get_tree()
	if tree == null:
		return

	# Trem termina de parar após a morte do último inimigo da Leva 2.
	if _atmosphere != null and is_instance_valid(_atmosphere):
		await _atmosphere.complete_stop()

	await tree.create_timer(0.70).timeout
	if not is_instance_valid(self):
		return

	# Toca papapa_metro -> proximaestacao e o trem começa a andar novamente.
	await _play_station_chime_and_announcement()
	if not is_instance_valid(self):
		return

	if _atmosphere != null and is_instance_valid(_atmosphere):
		_atmosphere.resume_departure()

	_current_wave = Map11Wave.WAVE_3_BOSS
	reinforcement_waves_enabled = false
	if combat_director != null and combat_director.has_method("reset_for_next_wave"):
		combat_director.reset_for_next_wave()
	await _spawn_boss_feminista()
	if not is_instance_valid(self):
		return
	_wave_transition_in_progress = false


func _on_reinforcement_timer_timeout() -> void:
	var enemies_root: Node = get_node_or_null("World/Actors/Enemies")
	var before_ids: Dictionary = {}
	if enemies_root != null:
		for ch: Node in enemies_root.get_children():
			before_ids[ch.get_instance_id()] = true

	super._on_reinforcement_timer_timeout()
	if not is_instance_valid(self) or _transitioning or _boss_defeat_cinematic_active:
		return

	var newly_spawned: Array[Node2D] = []
	if enemies_root != null:
		for ch: Node in enemies_root.get_children():
			if not before_ids.has(ch.get_instance_id()) and ch is CharacterBody2D:
				var body: CharacterBody2D = ch as CharacterBody2D
				body.global_position.x = clampf(body.global_position.x, WAGON_WALKABLE_MIN_X, WAGON_WALKABLE_MAX_X)
				body.global_position.y = clampf(body.global_position.y, WAGON_WALKABLE_MIN_Y, WAGON_WALKABLE_MAX_Y)
				newly_spawned.append(body)

	if not newly_spawned.is_empty():
		_present_actors_polemic_speeches(newly_spawned, WAVE_INTRO_LINE_DURATION)


func _build_random_feminist_scenes(count: int) -> Array[PackedScene]:
	var list: Array[PackedScene] = []
	for _i: int in range(count):
		var pick: PackedScene = GIRL_POWER2_ENEMY_SCENE if (randi() % 2 == 0) else GIRL_POWER_ENEMY_SCENE
		list.append(pick)
	return list


func _spawn_wave_2_actors() -> Array[Node2D]:
	var spawned_actors: Array[Node2D] = []
	var actors_container: Node2D = get_actors_container()
	if actors_container == null:
		return spawned_actors

	var base_x: float = player.global_position.x if (player != null and is_instance_valid(player)) else 900.0
	var right_spawn_x: float = clampf(base_x + 420.0, 420.0, 1840.0)
	var left_spawn_x: float = clampf(base_x - 380.0, 160.0, 1750.0)

	# 1) Bêbado que fica se arrastando pela cena por ~10 segundos.
	if BEBADO_ENEMY_SCENE != null:
		var bebado: CharacterBody2D = BEBADO_ENEMY_SCENE.instantiate() as CharacterBody2D
		if bebado != null:
			bebado.name = "StationBebadoCrawler"
			bebado.global_position = Vector2(right_spawn_x, 635.0)
			if "crawl_duration" in bebado:
				bebado.set("crawl_duration", 10.0)
			actors_container.add_child(bebado)
			if combat_director != null:
				combat_director.register_enemy(bebado)
			_force_bebado_crawl(bebado, 10.0)
			spawned_actors.append(bebado)

	# 2) Dois Pregadores do Metrô.
	var preacher_positions: Array[Vector2] = [
		Vector2(right_spawn_x - 70.0, 565.0),
		Vector2(left_spawn_x, 600.0),
	]
	for idx: int in range(2):
		if PREACHER_ENEMY_SCENE != null:
			var preacher: CharacterBody2D = PREACHER_ENEMY_SCENE.instantiate() as CharacterBody2D
			if preacher != null:
				preacher.name = "StationPreacher_%02d" % (idx + 1)
				preacher.global_position = preacher_positions[idx]
				actors_container.add_child(preacher)
				if combat_director != null:
					combat_director.register_enemy(preacher)
				spawned_actors.append(preacher)

	return spawned_actors


func _force_bebado_crawl(bebado: CharacterBody2D, duration_sec: float) -> void:
	if bebado == null or not is_instance_valid(bebado):
		return
	bebado.set("crawl_duration", duration_sec)
	bebado.set("bebado_state", 2) # BebadoState.CRAWLING
	bebado.set("_crawl_timer", duration_sec)
	bebado.set("_crawl_enter_timer", 0.0)
	bebado.set("_crawl_cooldown", duration_sec + 4.0)
	if bebado.has_method("_set_crawling_hurtbox"):
		bebado.call("_set_crawling_hurtbox", true)
	if bebado.has_method("_activate_crawl_contact_damage"):
		bebado.call("_activate_crawl_contact_damage", true)
	if bebado.has_method("_play_anim"):
		bebado.call("_play_anim", "crawl")


func _spawn_boss_feminista() -> void:
	var actors_container: Node2D = get_actors_container()
	if actors_container == null or BOSS_FEMINISTA_SCENE == null:
		return

	var boss: CharacterBody2D = BOSS_FEMINISTA_SCENE.instantiate() as CharacterBody2D
	if boss == null:
		return

	var base_x: float = player.global_position.x if (player != null and is_instance_valid(player)) else 850.0
	var spawn_x: float = clampf(base_x + 420.0, 480.0, 1820.0)
	boss.name = "BossFeminista"
	boss.global_position = Vector2(spawn_x, 600.0)
	actors_container.add_child(boss)
	_boss_feminista_ref = boss

	if combat_director != null:
		combat_director.register_enemy(boss)

	# Sem HUD da Chefe: remove qualquer barra/banner e apresenta sua frase inicial.
	if hud != null and hud.enemy_hud != null and hud.enemy_hud.get("_current_target") == boss:
		hud.enemy_hud.unbind_target()
		hud.enemy_hud.fade_out()

	var entries: Array[Dictionary] = [{
		"actor": boss,
		"text": BOSS_INTRO_LINE,
		"duration": BOSS_INTRO_LINE_DURATION,
	}]
	await _run_wave_polemic_speeches(entries)


func _get_actor_polemic_pool(actor: Node) -> Array[String]:
	var out: Array[String] = []
	if actor == null or not is_instance_valid(actor):
		return out
	var scr: Script = actor.get_script() as Script
	var script_path: String = scr.resource_path if scr != null else ""
	var raw_pool: Variant = actor.get("POLEMIC_COMBAT_LINES")
	if raw_pool is Array and not (raw_pool as Array).is_empty():
		for item: Variant in raw_pool:
			out.append(str(item))
		return out
	var preach_pool: Variant = actor.get("PREACH_COMBAT_LINES")
	if preach_pool is Array and not (preach_pool as Array).is_empty():
		for item: Variant in preach_pool:
			out.append(str(item))
		return out
	if script_path.ends_with("/bebado_enemy.gd") or actor.is_in_group("bebado"):
		return BEBADO_INTRO_LINES.duplicate()
	return out


func _pick_random_unique_lines(pool: Array[String], count: int) -> Array[String]:
	if pool.is_empty() or count <= 0:
		return []
	var bag: Array[String] = pool.duplicate()
	bag.shuffle()
	var result: Array[String] = []
	for i: int in range(mini(count, bag.size())):
		result.append(bag[i])
	return result


func _present_actors_polemic_speeches(actors: Array[Node2D], duration_sec: float = WAVE_INTRO_LINE_DURATION) -> void:
	var entries: Array[Dictionary] = []
	var used_lines: Dictionary = {}
	for actor: Node2D in actors:
		if actor == null or not is_instance_valid(actor):
			continue
		var pool: Array[String] = _get_actor_polemic_pool(actor)
		if pool.is_empty():
			continue
		var candidates: Array[String] = []
		for line_text: String in pool:
			if not used_lines.has(line_text):
				candidates.append(line_text)
		if candidates.is_empty():
			candidates = pool
		var chosen: String = candidates[randi() % candidates.size()]
		used_lines[chosen] = true
		entries.append({
			"actor": actor,
			"text": chosen,
			"duration": duration_sec,
		})
	if not entries.is_empty():
		await _run_wave_polemic_speeches(entries)


func _run_wave_polemic_speeches(entries: Array[Dictionary]) -> void:
	var tree: SceneTree = get_tree()
	if tree == null or camera == null or entries.is_empty():
		return
	if _wave_speech_active:
		return

	_wave_speech_active = true
	var was_paused: bool = tree.paused
	tree.paused = true
	var cam_orig_pos: Vector2 = camera.global_position
	var cam_orig_zoom: Vector2 = camera.zoom
	var cam_smoothing: bool = camera.position_smoothing_enabled
	camera.position_smoothing_enabled = false

	for entry: Dictionary in entries:
		if not is_instance_valid(self) or not is_inside_tree():
			break
		var actor: Node2D = entry.get("actor") as Node2D
		var line_text: String = str(entry.get("text", ""))
		var dur: float = float(entry.get("duration", WAVE_INTRO_LINE_DURATION))
		if actor == null or not is_instance_valid(actor) or line_text.is_empty():
			continue

		if player != null and is_instance_valid(player) and actor.has_method("_update_facing"):
			actor.call("_update_facing", player.global_position.x)

		var focus_pos: Vector2 = _get_wagon_camera_focus(actor.global_position + Vector2(0.0, -WAVE_INTRO_FOCUS_Y_OFFSET), WAVE_INTRO_ZOOM)
		await _tween_camera_pause_safe(focus_pos, WAVE_INTRO_ZOOM, WAVE_INTRO_PAN_DURATION)
		if not is_instance_valid(self) or not is_instance_valid(actor):
			break

		if actor.has_method("show_speech_bubble"):
			actor.call("show_speech_bubble", line_text, dur)
		elif actor.has_method("_show_speech_bubble"):
			actor.call("_show_speech_bubble", line_text, dur)

		await tree.create_timer(dur, true, false, true).timeout
		if is_instance_valid(actor):
			if actor.has_method("clear_speech_bubble"):
				actor.call("clear_speech_bubble")
			elif actor.has_method("_clear_speech_bubble"):
				actor.call("_clear_speech_bubble")

	if is_instance_valid(self) and camera != null and is_instance_valid(camera):
		await _tween_camera_pause_safe(cam_orig_pos, cam_orig_zoom, WAVE_INTRO_RETURN_DURATION)
		if is_instance_valid(camera):
			camera.position_smoothing_enabled = cam_smoothing

	_release_cinematic_actions()
	if is_inside_tree() and get_tree() != null:
		get_tree().paused = was_paused
	_wave_speech_active = false


func _get_wagon_camera_focus(target_point: Vector2, target_zoom: Vector2) -> Vector2:
	var vp_half: Vector2 = get_viewport_rect().size * 0.5 / target_zoom
	var fx: float = clampf(target_point.x, vp_half.x, maxf(vp_half.x, 2048.0 - vp_half.x))
	var fy: float = clampf(target_point.y, vp_half.y, maxf(vp_half.y, 704.0 - vp_half.y))
	return Vector2(fx, fy)


func _tween_camera_pause_safe(target_pos: Vector2, target_zoom: Vector2, duration: float) -> void:
	if camera == null or not is_instance_valid(camera):
		return
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(camera, "global_position", target_pos, duration)
	tw.parallel().tween_property(camera, "zoom", target_zoom, duration)
	await tw.finished


func _setup_train_atmosphere_and_panel() -> void:
	_atmosphere = Map11TrainAtmosphereClass.new()
	_atmosphere.name = "Map11TrainAtmosphere"
	_atmosphere.setup(self, camera, _metronotrilho_player)
	add_child(_atmosphere)

	_emergency_panel = MetroEmergencyPanelClass.new()
	_emergency_panel.name = "MetroEmergencyPanel"
	_emergency_panel.position = EMERGENCY_PANEL_POSITION
	_emergency_panel.panel_interacted.connect(_on_emergency_panel_interacted)
	var props_root: Node = get_node_or_null("World/Props")
	if props_root != null:
		props_root.add_child(_emergency_panel)
	else:
		add_child(_emergency_panel)


func _stop_inherited_menu_bgm() -> void:
	var session: Node = get_node_or_null("/root/GameSession")
	if session != null and session.has_method("stop_bgm"):
		var current_bgm: String = str(session.call("get_current_bgm_path")) if session.has_method("get_current_bgm_path") else ""
		if current_bgm != BGM_STAGE_3:
			session.call("stop_bgm")


func _start_initial_station_audio() -> void:
	if Engine.is_editor_hint():
		return
	await _play_station_chime_and_announcement()


func _play_station_chime_and_announcement() -> void:
	await _play_one_shot_station_audio(PAPAPA_METRO_SFX_PATH)
	if not is_instance_valid(self):
		return
	await _play_one_shot_station_audio(PROXIMA_ESTACAO_SFX_PATH)


func _play_one_shot_station_audio(path: String) -> void:
	if Engine.is_editor_hint() or not is_inside_tree() or not ResourceLoader.exists(path):
		return
	var stream: AudioStream = load(path) as AudioStream
	if stream == null:
		return
	var sfx_bus: StringName = &"SFX" if AudioServer.get_bus_index("SFX") != -1 else &"Master"
	if _station_audio_player != null and is_instance_valid(_station_audio_player):
		_station_audio_player.stop()
		_station_audio_player.queue_free()
	_station_audio_player = AudioStreamPlayer.new()
	_station_audio_player.name = "Map11StationAudioPlayer"
	_station_audio_player.stream = stream
	_station_audio_player.bus = sfx_bus
	_station_audio_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_station_audio_player)
	_station_audio_player.play()
	await _station_audio_player.finished
	if is_instance_valid(_station_audio_player):
		_station_audio_player.queue_free()
	_station_audio_player = null


func _start_metronotrilho_loop() -> void:
	# Som de fundo metronotrilho.mp3 desativado no Map 3-3 em favor da BGM oficial do Estágio 3.
	_metronotrilho_player = null


func _stop_map11_train_audio() -> void:
	if _station_audio_player != null and is_instance_valid(_station_audio_player):
		_station_audio_player.stop()
		_station_audio_player.queue_free()
	_station_audio_player = null
	if _metronotrilho_player != null and is_instance_valid(_metronotrilho_player):
		_metronotrilho_player.stop()
		_metronotrilho_player.queue_free()
	_metronotrilho_player = null


func _on_emergency_panel_interacted(_actor: Node) -> void:
	if _panel_focus_active or _final_dialogue_started or _atmosphere == null or _boss_defeat_cinematic_active:
		if _emergency_panel != null:
			_emergency_panel.set_busy(false)
		return

	var is_reencontro_activation: bool = _awaiting_reencontro_panel
	if is_reencontro_activation:
		_awaiting_reencontro_panel = false
		_final_dialogue_started = true
		_transitioning = true
		_hide_panel_reencontro_hint()

	_panel_focus_active = true
	var tree: SceneTree = get_tree()
	if tree == null or camera == null:
		_panel_focus_active = false
		if _emergency_panel != null:
			_emergency_panel.set_busy(false)
		return

	var was_paused: bool = tree.paused
	tree.paused = true
	var cam_orig_pos: Vector2 = camera.global_position
	var cam_orig_zoom: Vector2 = camera.zoom
	var cam_smoothing: bool = camera.position_smoothing_enabled
	camera.position_smoothing_enabled = false

	var win_center: Vector2 = _atmosphere.get_reflection_window_center()
	var target_zoom := Vector2(1.42, 1.42)
	var vp_half: Vector2 = get_viewport_rect().size * 0.5 / target_zoom
	var focus_pos := Vector2(clampf(win_center.x, vp_half.x, 2048.0 - vp_half.x), clampf(win_center.y + 40.0, vp_half.y, 704.0 - vp_half.y))

	await _tween_camera_pause_safe(focus_pos, target_zoom, 0.55)

	await _atmosphere.show_panel_window_reflection(2.8 if is_reencontro_activation else 2.4, is_reencontro_activation)

	if is_instance_valid(camera):
		await _tween_camera_pause_safe(cam_orig_pos, cam_orig_zoom, 0.55)
		if is_instance_valid(camera):
			camera.position_smoothing_enabled = cam_smoothing

	tree.paused = was_paused
	_panel_focus_active = false
	if _emergency_panel != null and is_instance_valid(_emergency_panel):
		_emergency_panel.set_busy(false)

	if is_reencontro_activation:
		await _play_one_shot_station_audio(ESTACAO_DEVIR_VOICE_PATH)
		if not is_instance_valid(self):
			return
		await _run_final_reencontro_sequence()


## Derrota do Boss Feminista: brasileiro #22 corre, pula sobre a chefe e ambos atravessam o vidro do metrô em movimento.
func _run_boss_defeat_window_crash_cinematic() -> void:
	var tree: SceneTree = get_tree()
	if tree == null:
		return

	_boss_defeat_cinematic_active = true
	if player != null and is_instance_valid(player):
		player.set_qte_locked(true)
		player.velocity = Vector2.ZERO
		if player.anim_sprite != null and player.anim_sprite.sprite_frames != null and player.anim_sprite.sprite_frames.has_animation("idle"):
			player.anim_sprite.play("idle")

	await tree.create_timer(0.45, true, false, true).timeout
	if not is_instance_valid(self):
		return

	var was_paused: bool = tree.paused
	tree.paused = true

	var boss: CharacterBody2D = _boss_feminista_ref
	if boss == null or not is_instance_valid(boss):
		boss = get_node_or_null("World/Actors/Enemies/BossFeminista") as CharacterBody2D

	var boss_pos: Vector2 = boss.global_position if (boss != null and is_instance_valid(boss)) else Vector2(1120.0, 580.0)
	var window_idx: int = _atmosphere.get_nearest_window_index(boss_pos.x) if _atmosphere != null else 4
	var win_center: Vector2 = _atmosphere.get_window_center(window_idx) if _atmosphere != null else Vector2(1028.0, 237.0)

	var approach_dir: float = 1.0 if boss_pos.x >= 760.0 else -1.0
	var runner_start := Vector2(clampf(boss_pos.x - approach_dir * 490.0, 120.0, 1920.0), boss_pos.y + 8.0)
	var impact_point := Vector2(boss_pos.x - approach_dir * 70.0, boss_pos.y)

	var brasileiro := AnimatedSprite2D.new()
	brasileiro.name = "Brasileiro22Tackler"
	brasileiro.sprite_frames = ResourceLoader.load(BRASILEIRO_22_FRAMES_PATH) as SpriteFrames if ResourceLoader.exists(BRASILEIRO_22_FRAMES_PATH) else null
	brasileiro.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	brasileiro.position = runner_start
	brasileiro.offset = Vector2(0.0, -150.0)
	brasileiro.scale = Vector2(0.84 * approach_dir, 0.84)
	brasileiro.z_index = 18
	brasileiro.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(brasileiro)
	brasileiro.play(&"run")

	var cam_orig_pos: Vector2 = camera.global_position if camera != null else Vector2(1024.0, 352.0)
	var cam_orig_zoom: Vector2 = camera.zoom if camera != null else Vector2.ONE
	var cam_smoothing: bool = camera.position_smoothing_enabled if camera != null else true
	if camera != null:
		camera.position_smoothing_enabled = false
		var frame_center: Vector2 = _get_wagon_camera_focus(Vector2((boss_pos.x + win_center.x) * 0.5, 420.0), Vector2(1.16, 1.16))
		await _tween_camera_pause_safe(frame_center, Vector2(1.16, 1.16), 0.42)

	# 1) Corrida veloz em direção à Chefe Feminista.
	var sprint_tw: Tween = create_tween()
	sprint_tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	sprint_tw.tween_property(brasileiro, "position", impact_point, 0.68).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await sprint_tw.finished

	if not is_instance_valid(self):
		return

	# 2) Agacha e salta mergulhando sobre ela.
	brasileiro.play(&"crouch")
	await tree.create_timer(0.10, true, false, true).timeout
	if not is_instance_valid(self):
		return

	brasileiro.play(&"dive")
	var lunge_tw: Tween = create_tween()
	lunge_tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	lunge_tw.tween_property(brasileiro, "position", boss_pos + Vector2(-approach_dir * 18.0, -12.0), 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await lunge_tw.finished

	if ResourceLoader.exists(TACKLE_IMPACT_SFX_PATH):
		CombatFeedback.play_sound(self, TACKLE_IMPACT_SFX_PATH, 1.0, 0.04)

	# Prepara a Chefe visualmente presa ao mergulho do #22 até a janela.
	var boss_fly_visual: AnimatedSprite2D = null
	if boss != null and is_instance_valid(boss):
		var orig_bs: AnimatedSprite2D = boss.get_node_or_null("Visual/AnimatedSprite2D") as AnimatedSprite2D
		if orig_bs != null and orig_bs.sprite_frames != null:
			boss_fly_visual = AnimatedSprite2D.new()
			boss_fly_visual.name = "BossCrashSilhouette"
			boss_fly_visual.sprite_frames = orig_bs.sprite_frames
			boss_fly_visual.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			boss_fly_visual.position = boss_pos
			boss_fly_visual.offset = Vector2(0.0, -150.0)
			boss_fly_visual.scale = Vector2(orig_bs.scale.x * approach_dir, orig_bs.scale.y)
			boss_fly_visual.z_index = 17
			boss_fly_visual.process_mode = Node.PROCESS_MODE_ALWAYS
			add_child(boss_fly_visual)
			if boss_fly_visual.sprite_frames.has_animation(&"fall"):
				boss_fly_visual.play(&"fall")
		boss.queue_free()
	_boss_feminista_ref = null

	# 3) Ambos voam juntos na direção da janela do trem em alta velocidade.
	var win_focus: Vector2 = _get_wagon_camera_focus(win_center + Vector2(0.0, 90.0), Vector2(1.25, 1.25))
	if camera != null:
		var ctw: Tween = create_tween()
		ctw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		ctw.set_parallel(true)
		ctw.tween_property(camera, "global_position", win_focus, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		ctw.tween_property(camera, "zoom", Vector2(1.25, 1.25), 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	var launch_tw: Tween = create_tween()
	launch_tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	launch_tw.set_parallel(true)
	launch_tw.tween_property(brasileiro, "position", win_center + Vector2(-12.0 * approach_dir, 46.0), 0.40).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	launch_tw.tween_property(brasileiro, "rotation", approach_dir * 0.28, 0.40)
	if boss_fly_visual != null:
		launch_tw.tween_property(boss_fly_visual, "position", win_center + Vector2(14.0 * approach_dir, 42.0), 0.40).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		launch_tw.tween_property(boss_fly_visual, "rotation", -approach_dir * 0.55, 0.40)
	await launch_tw.finished

	if not is_instance_valid(self):
		return

	# 4) Quebram o vidro e caem para fora do metrô em movimento (arrastados para trás pelo vento).
	if _atmosphere != null:
		_atmosphere.shatter_window(window_idx)

	if camera != null and is_instance_valid(camera):
		var shake_tw: Tween = create_tween()
		shake_tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		shake_tw.tween_property(camera, "offset", Vector2(-12.0, -7.0), 0.06)
		shake_tw.tween_property(camera, "offset", Vector2(10.0, 5.0), 0.06)
		shake_tw.tween_property(camera, "offset", Vector2.ZERO, 0.14)

	var fall_tw: Tween = create_tween()
	fall_tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fall_tw.set_parallel(true)
	brasileiro.z_index = -4
	fall_tw.tween_property(brasileiro, "position", win_center + Vector2(-210.0, 185.0), 0.52).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall_tw.tween_property(brasileiro, "scale", Vector2(0.28 * approach_dir, 0.28), 0.52)
	fall_tw.tween_property(brasileiro, "rotation", approach_dir * 1.15, 0.52)
	fall_tw.tween_property(brasileiro, "modulate:a", 0.0, 0.48).set_delay(0.08)
	if boss_fly_visual != null:
		boss_fly_visual.z_index = -4
		fall_tw.tween_property(boss_fly_visual, "position", win_center + Vector2(-180.0, 175.0), 0.52).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		fall_tw.tween_property(boss_fly_visual, "scale", Vector2(0.32 * approach_dir, 0.32), 0.52)
		fall_tw.tween_property(boss_fly_visual, "rotation", -approach_dir * 1.65, 0.52)
		fall_tw.tween_property(boss_fly_visual, "modulate:a", 0.0, 0.48).set_delay(0.08)
	await fall_tw.finished

	if is_instance_valid(brasileiro):
		brasileiro.queue_free()
	if boss_fly_visual != null and is_instance_valid(boss_fly_visual):
		boss_fly_visual.queue_free()

	await tree.create_timer(0.55, true, false, true).timeout
	if not is_instance_valid(self):
		return

	# 5) Após a queda dos dois, o metrô freia e para; reabilita o Painel de Emergência.
	if _atmosphere != null and is_instance_valid(_atmosphere):
		if ResourceLoader.exists("res://assets/audio/sfx/frenagem_derrapagem.mp3"):
			CombatFeedback.play_sound(self, "res://assets/audio/sfx/frenagem_derrapagem.mp3", -4.0, 0.03)
		await _atmosphere.complete_stop()

	if camera != null and is_instance_valid(camera):
		await _tween_camera_pause_safe(cam_orig_pos, cam_orig_zoom, 0.55)
		if is_instance_valid(camera):
			camera.position_smoothing_enabled = cam_smoothing

	tree.paused = was_paused
	_boss_defeat_cinematic_active = false
	_wave_transition_in_progress = false
	_awaiting_reencontro_panel = true
	if _emergency_panel != null and is_instance_valid(_emergency_panel):
		_emergency_panel.re_enable_for_reencontro()
	_show_panel_reencontro_hint()
	_release_cinematic_actions()
	if player != null and is_instance_valid(player):
		player.set_qte_locked(false)


func _show_panel_reencontro_hint() -> void:
	if _panel_guidance_label != null and is_instance_valid(_panel_guidance_label):
		_panel_guidance_label.visible = true
		return
	var hint_layer: Node = hud if hud != null else self
	var lbl := Label.new()
	lbl.name = "EmergencyPanelReencontroHint"
	lbl.text = "ACIONE O PAINEL DE EMERGÊNCIA"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.set_anchors_preset(Control.PRESET_TOP_WIDE)
	lbl.offset_top = 98.0
	lbl.offset_bottom = 136.0
	var font_res: FontFile = load("res://assets/fonts/arcade_bold.ttf") as FontFile
	if font_res != null:
		lbl.add_theme_font_override("font", font_res)
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.add_theme_color_override("font_color", Color(0.75, 0.96, 1.0, 1.0))
	lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.08, 0.14, 1.0))
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_layer.add_child(lbl)
	_panel_guidance_label = lbl


func _hide_panel_reencontro_hint() -> void:
	if _panel_guidance_label != null and is_instance_valid(_panel_guidance_label):
		_panel_guidance_label.queue_free()
	_panel_guidance_label = null


func _run_final_reencontro_sequence() -> void:
	var tree: SceneTree = get_tree()
	if tree == null:
		return

	if player != null and is_instance_valid(player):
		player.set_qte_locked(true)
		player.velocity = Vector2.ZERO
		if player.anim_sprite != null and player.anim_sprite.sprite_frames != null and player.anim_sprite.sprite_frames.has_animation("idle"):
			player.anim_sprite.play("idle")

	await tree.create_timer(1.25).timeout
	if not is_instance_valid(self):
		return

	var was_paused: bool = tree.paused
	tree.paused = true

	var dialogue_layer := CanvasLayer.new()
	dialogue_layer.name = "Map11ReencontroDialogueLayer"
	dialogue_layer.layer = 125
	dialogue_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(dialogue_layer)

	var root_control := Control.new()
	root_control.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_control.mouse_filter = Control.MOUSE_FILTER_STOP
	root_control.gui_input.connect(func(event: InputEvent) -> void:
		if not _story_dialogue_active:
			return
		if (event is InputEventMouseButton and (event as InputEventMouseButton).pressed) or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed):
			_story_advance_requested = true
			root_control.accept_event()
	)
	dialogue_layer.add_child(root_control)

	var is_mobile: bool = OS.has_feature("mobile")
	var ui_refs: Dictionary = StandardDialogueBoxClass.build_dialogue_ui(root_control, is_mobile)
	var portrait_rect: TextureRect = ui_refs.get("portrait") as TextureRect
	var speaker_label: Label = ui_refs.get("speaker_label") as Label
	var dialogue_label: Label = ui_refs.get("dialogue_label") as Label
	var continue_label: Label = ui_refs.get("continue_label") as Label

	_story_dialogue_active = true
	for entry: Dictionary in FINAL_REENCONTRO_DIALOGUE:
		var speaker_name: String = str(entry.get("speaker", "GUILHERME"))
		var line_text: String = str(entry.get("text", ""))
		await _play_dialogue_line(tree, speaker_name, line_text, portrait_rect, speaker_label, dialogue_label, continue_label)

	_story_dialogue_active = false
	_story_advance_requested = false
	if is_instance_valid(dialogue_layer):
		dialogue_layer.queue_free()

	tree.paused = was_paused
	await _finish_stage3_and_return_to_map()


func _play_dialogue_line(tree: SceneTree, speaker_name: String, line_text: String, portrait_rect: TextureRect, speaker_label: Label, dialogue_label: Label, continue_label: Label) -> void:
	if speaker_label != null:
		speaker_label.text = speaker_name
	if portrait_rect != null:
		var portrait_key: String = speaker_name.strip_edges().to_upper()
		var portrait_path: String = str(SPEAKER_PORTRAIT_PATHS.get(portrait_key, "res://assets/ui/hud/portraits/portrait_guilherme.png"))
		if ResourceLoader.exists(portrait_path):
			portrait_rect.texture = load(portrait_path) as Texture2D

	if dialogue_label == null:
		return

	if continue_label != null:
		continue_label.visible = false
	dialogue_label.text = line_text
	dialogue_label.visible_characters = 0
	_story_advance_requested = false

	var total_chars: int = line_text.length()
	var cps: float = StandardDialogueBoxClass.TYPEWRITER_SPEED_CPS
	var start_ms: int = Time.get_ticks_msec()
	var prev_confirm_down: bool = _is_dialogue_confirm_pressed()

	while dialogue_label.visible_characters < total_chars:
		var confirm_down: bool = _is_dialogue_confirm_pressed()
		var just_confirmed: bool = confirm_down and not prev_confirm_down
		prev_confirm_down = confirm_down
		if _story_advance_requested or just_confirmed:
			_story_advance_requested = false
			dialogue_label.visible_characters = -1
			break
		await tree.process_frame
		var elapsed_sec: float = float(Time.get_ticks_msec() - start_ms) / 1000.0
		dialogue_label.visible_characters = mini(total_chars, int(elapsed_sec * cps))

	dialogue_label.visible_characters = -1
	_story_advance_requested = false
	if continue_label != null:
		continue_label.visible = true

	await tree.process_frame
	prev_confirm_down = _is_dialogue_confirm_pressed()
	_story_advance_requested = false

	while true:
		var confirm_down: bool = _is_dialogue_confirm_pressed()
		var just_confirmed: bool = confirm_down and not prev_confirm_down
		prev_confirm_down = confirm_down
		if _story_advance_requested or just_confirmed:
			break
		await tree.process_frame
	_story_advance_requested = false


func _is_dialogue_confirm_pressed() -> bool:
	return (
		Input.is_key_pressed(KEY_ENTER)
		or Input.is_key_pressed(KEY_KP_ENTER)
		or Input.is_key_pressed(KEY_SPACE)
		or Input.is_action_pressed(&"ui_accept")
		or Input.is_action_pressed(&"attack")
		or Input.is_action_pressed(&"attack_punch")
		or Input.is_action_pressed(&"jump")
	)


func _finish_stage3_and_return_to_map() -> void:
	var fade_layer := CanvasLayer.new()
	fade_layer.name = "Map11ExitFade"
	fade_layer.layer = 100
	fade_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(fade_layer)

	var fade_rect := ColorRect.new()
	fade_rect.color = Color.BLACK
	fade_rect.modulate.a = 0.0
	fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade_layer.add_child(fade_rect)

	var fade_tween: Tween = create_tween()
	fade_tween.tween_property(fade_rect, "modulate:a", 1.0, EXIT_FADE_DURATION)
	await fade_tween.finished

	_release_cinematic_actions()
	_stop_map11_train_audio()
	_safe_change_scene(victory_scene_path)


func _play_arrival_fade_in() -> void:
	_arrival_fade_layer = CanvasLayer.new()
	_arrival_fade_layer.name = "Map11ArrivalFade"
	_arrival_fade_layer.layer = 100
	add_child(_arrival_fade_layer)

	_arrival_fade = ColorRect.new()
	_arrival_fade.name = "Fade"
	_arrival_fade.color = Color.BLACK
	_arrival_fade.modulate.a = 1.0
	_arrival_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	_arrival_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_arrival_fade_layer.add_child(_arrival_fade)

	var fade_tween: Tween = create_tween()
	fade_tween.set_trans(Tween.TRANS_QUAD)
	fade_tween.set_ease(Tween.EASE_OUT)
	fade_tween.tween_property(_arrival_fade, "modulate:a", 0.0, ARRIVAL_FADE_DURATION)
	await fade_tween.finished

	if not is_instance_valid(self):
		return

	if _arrival_fade_layer != null and is_instance_valid(_arrival_fade_layer):
		_arrival_fade_layer.queue_free()
	_arrival_fade_layer = null
	_arrival_fade = null

	# Apresenta a Leva 1 com 1 frase polêmica de cada feminista antes de liberar o combate.
	var wave1_actors: Array[Node2D] = []
	var enemies_root: Node = get_node_or_null("World/Actors/Enemies")
	if enemies_root != null:
		for ch: Node in enemies_root.get_children():
			if ch is Node2D and is_instance_valid(ch):
				wave1_actors.append(ch as Node2D)
	if not wave1_actors.is_empty():
		await _present_actors_polemic_speeches(wave1_actors, WAVE_INTRO_LINE_DURATION)
		if not is_instance_valid(self):
			return

	_release_cinematic_actions()
	_arrival_input_locked = false
	if player != null and is_instance_valid(player):
		player.set_qte_locked(false)


func _release_cinematic_actions() -> void:
	var actions_to_release: Array[StringName] = [
		&"move_left", &"move_right", &"move_up", &"move_down",
		&"ui_left", &"ui_right", &"ui_up", &"ui_down",
		&"attack", &"attack_punch", &"attack_special", &"special",
		&"attack_aerial", &"jump", &"guard", &"restart", &"pause",
		&"ui_accept", &"ui_cancel", &"ui_select"
	]
	for action: StringName in actions_to_release:
		if InputMap.has_action(action):
			Input.action_release(action)
