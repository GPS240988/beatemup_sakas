class_name GripPoseProfile
extends Resource

## Perfil declarativo reutilizável de poses anatômicas de empunhadura por quadro.
## Associado ao HeroData de cada protagonista para manter o HeldItemComponent agnóstico ao herói.

@export var profile_id: StringName = &""
@export var frames: Array[Resource] = []

var _lookup_cache: Dictionary = {}
var _cache_size: int = -1


func get_frame_pose(anim_name: StringName, frame_idx: int) -> GripPoseFrame:
	_ensure_cache()
	var key: String = "%s:%d" % [String(anim_name), frame_idx]
	if _lookup_cache.has(key):
		return _lookup_cache[key] as GripPoseFrame
	# Fallback para quadro 0 da mesma animação se o índice solicitado não estiver cadastrado
	if frame_idx != 0:
		var fallback_key: String = "%s:0" % String(anim_name)
		if _lookup_cache.has(fallback_key):
			return _lookup_cache[fallback_key] as GripPoseFrame
	return null


func has_animation_poses(anim_name: StringName) -> bool:
	_ensure_cache()
	return _lookup_cache.has("%s:0" % String(anim_name))


func invalidate_cache() -> void:
	_lookup_cache.clear()
	_cache_size = -1


func _ensure_cache() -> void:
	if _cache_size == frames.size() and not _lookup_cache.is_empty():
		return
	_lookup_cache.clear()
	for f in frames:
		if f != null and f.animation_name != &"":
			var key: String = "%s:%d" % [String(f.animation_name), f.frame_index]
			_lookup_cache[key] = f
	_cache_size = frames.size()
