extends CanvasLayer

var _fade_rect: ColorRect
var _transitioning: bool = false
var _fade_tween: Tween


func _ready() -> void:
	layer = 100
	_fade_rect = ColorRect.new()
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.color = Color(0, 0, 0, 0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade_rect)


func transition_to(scene_path: String, fade_color: Color = Color.BLACK, duration: float = 0.6) -> void:
	if _transitioning:
		return
	var resolved := _resolve_scene_path(scene_path)
	if not ResourceLoader.exists(resolved):
		push_error("SceneFlow: scene not found: " + resolved)
		return

	_transitioning = true
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var half: float = max(0.05, duration * 0.5)
	_fade_rect.color = Color(fade_color.r, fade_color.g, fade_color.b, _fade_rect.color.a)

	_fade_tween = create_tween()
	_fade_tween.tween_property(_fade_rect, "color:a", 1.0, half)
	await _fade_tween.finished

	if has_node("/root/InventoryManager"):
		InventoryManager.clear_selection()
	if has_node("/root/GlitchManager"):
		GlitchManager.set_numb_cursor(false)
		GlitchManager.set_paralysis(false)
		GlitchManager.clear_aphasia()
		GlitchManager.clear_beep_glitch()

	var err := get_tree().change_scene_to_file(resolved)
	if err != OK:
		push_error("SceneFlow: failed to change scene to " + resolved)

	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_transitioning = false
	_fade_tween = create_tween()
	_fade_tween.tween_property(_fade_rect, "color:a", 0.0, half)


func _resolve_scene_path(scene_path: String) -> String:
	if scene_path.begins_with("res://"):
		return scene_path
	var loc_path := "res://scenes/locations/" + scene_path
	if ResourceLoader.exists(loc_path):
		return loc_path
	var core_path := "res://scenes/core/" + scene_path
	if ResourceLoader.exists(core_path):
		return core_path
	return scene_path
