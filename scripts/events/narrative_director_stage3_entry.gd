extends "res://scripts/events/narrative_director_stage2_happen.gd"

## Diretor exclusivo da abertura do Map 9. Mantém o retrato de Alessandro e
## aplica a área segura desktop da Seção 16 do GAME_RULES (início em 67%).

const DESKTOP_DIALOGUE_TOP: float = 0.67
const MAP9_STANDARD_DIALOGUE_BOX = preload("res://scripts/ui/standard_dialogue_box.gd")


func _show_current_text_block(ev: Resource) -> void:
	super._show_current_text_block(ev)
	var is_mobile: bool = _is_mobile_runtime()
	if _speaker_label != null:
		var speaker_settings: LabelSettings = MAP9_STANDARD_DIALOGUE_BOX.create_speaker_settings(is_mobile)
		speaker_settings.font_size = 28 if is_mobile else 32
		_speaker_label.label_settings = speaker_settings
		_speaker_label.add_theme_font_size_override("font_size", speaker_settings.font_size)
	if is_mobile:
		if _speaker_portrait != null:
			_speaker_portrait.custom_minimum_size = Vector2(88.0, 88.0)
		if _speaker_badge != null:
			_speaker_badge.custom_minimum_size = Vector2(0.0, 88.0)
		if _speaker_label != null:
			_speaker_label.custom_minimum_size = Vector2(0.0, 88.0)
	if _dialogue_label != null:
		var dialogue_settings: LabelSettings = MAP9_STANDARD_DIALOGUE_BOX.create_dialogue_settings(is_mobile)
		dialogue_settings.font_size = 26 if is_mobile else 24
		dialogue_settings.line_spacing = 8
		_dialogue_label.label_settings = dialogue_settings
		_dialogue_label.add_theme_font_size_override("font_size", dialogue_settings.font_size)


func _apply_responsive_layout() -> void:
	super._apply_responsive_layout()
	if _is_mobile_runtime() or _dialogue_area == null or _root_control == null:
		return

	var viewport_size: Vector2 = _root_control.size
	if viewport_size.x < 760.0 or viewport_size.y < 520.0:
		return

	_dialogue_area.anchor_top = DESKTOP_DIALOGUE_TOP
	_dialogue_area.offset_top = 0.0
