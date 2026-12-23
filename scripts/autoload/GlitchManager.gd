extends CanvasLayer

var aphasia_active: bool = false
var numb_cursor_active: bool = false
var paralysis_active: bool = false

var _horror_rect: ColorRect
var _aphasia_rect: ColorRect
var _glitch_rect: ColorRect
var _hemifield_rect: ColorRect
var _left_blocker: Control
var _paralysis_blocker: Control
var _numb_cursor_sprite: TextureRect
var _virtual_cursor_pos: Vector2 = Vector2(960, 540)

var _beep_timer: Timer
var _aphasia_timer: Timer
var _numb_timer: Timer
var _warm_timer: Timer


func _ready() -> void:
	layer = 92
	_build_layers()
	set_process(false)


func _build_layers() -> void:
	_horror_rect = _make_shader_rect("res://shaders/post_horror.gdshader")
	_horror_rect.name = "PostHorror"
	_set_shader_param(_horror_rect, "intensity", 1.0)
	_set_shader_param(_horror_rect, "warm_tint", 0.0)
	add_child(_horror_rect)

	_aphasia_rect = _make_shader_rect("res://shaders/aphasia_blur.gdshader")
	_aphasia_rect.name = "AphasiaBlur"
	_aphasia_rect.visible = false
	add_child(_aphasia_rect)

	_glitch_rect = _make_shader_rect("res://shaders/glitch_beep.gdshader")
	_glitch_rect.name = "GlitchBeep"
	_glitch_rect.visible = false
	add_child(_glitch_rect)

	_hemifield_rect = _make_shader_rect("res://shaders/left_hemifield.gdshader")
	_hemifield_rect.name = "LeftHemifield"
	_hemifield_rect.visible = false
	add_child(_hemifield_rect)

	_left_blocker = Control.new()
	_left_blocker.name = "LeftHemifieldBlocker"
	_left_blocker.position = Vector2.ZERO
	_left_blocker.size = Vector2(640, 1080)
	_left_blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	_left_blocker.visible = false
	add_child(_left_blocker)

	_paralysis_blocker = Control.new()
	_paralysis_blocker.name = "ParalysisBlocker"
	_paralysis_blocker.set_anchors_preset(Control.PRESET_FULL_RECT)
	_paralysis_blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	_paralysis_blocker.visible = false
	add_child(_paralysis_blocker)

	_numb_cursor_sprite = TextureRect.new()
	_numb_cursor_sprite.name = "VirtualNumbCursor"
	_numb_cursor_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_numb_cursor_sprite.visible = false
	var tex_path := "res://assets/ui/ui_cursor_interact.png"
	if ResourceLoader.exists(tex_path):
		_numb_cursor_sprite.texture = ResourceLoader.load(tex_path)
	add_child(_numb_cursor_sprite)

	_beep_timer = _make_timer(_on_beep_end)
	_aphasia_timer = _make_timer(_on_aphasia_end)
	_numb_timer = _make_timer(_on_numb_end)
	_warm_timer = _make_timer(_on_warm_end)


func _make_shader_rect(shader_path: String) -> ColorRect:
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(shader_path):
		var mat := ShaderMaterial.new()
		mat.shader = ResourceLoader.load(shader_path)
		rect.material = mat
	return rect


func _make_timer(cb: Callable) -> Timer:
	var t := Timer.new()
	t.one_shot = true
	t.timeout.connect(cb)
	add_child(t)
	return t


func _set_shader_param(rect: ColorRect, param: String, val: float) -> void:
	if rect and rect.material is ShaderMaterial:
		(rect.material as ShaderMaterial).set_shader_parameter(param, val)


func _process(delta: float) -> void:
	if not numb_cursor_active:
		set_process(false)
		return
	var target := get_viewport().get_mouse_position()
	_virtual_cursor_pos = _virtual_cursor_pos.lerp(target, clamp(delta * 3.5, 0.02, 0.25))
	var jitter := Vector2(randf_range(-12.0, 12.0), randf_range(-12.0, 12.0))
	_numb_cursor_sprite.position = (_virtual_cursor_pos + jitter) - Vector2(24, 24)


func set_horror_intensity(val: float) -> void:
	var clamped: float = clamp(val, 0.0, 1.0)
	_horror_rect.visible = clamped > 0.001 or _warm_timer.time_left > 0.0
	_set_shader_param(_horror_rect, "intensity", clamped)


func trigger_warm_moment(duration: float = 5.0) -> void:
	_horror_rect.visible = true
	_set_shader_param(_horror_rect, "warm_tint", 1.0)
	_warm_timer.start(max(0.1, duration))


func trigger_beep_glitch(duration: float = 0.25) -> void:
	AudioManager.play_sfx("sfx_electrode_beep.wav")
	_glitch_rect.visible = true
	_set_shader_param(_glitch_rect, "glitch_amount", 1.0)
	_beep_timer.start(max(0.05, duration))


func trigger_aphasia(duration: float = 3.5) -> void:
	aphasia_active = true
	_aphasia_rect.visible = true
	_set_shader_param(_aphasia_rect, "blur_amount", 0.72)
	SubtitleManager.refresh_aphasia_state()
	_aphasia_timer.start(max(0.2, duration))


func clear_aphasia() -> void:
	_aphasia_timer.stop()
	if aphasia_active or _aphasia_rect.visible:
		_on_aphasia_end()


func clear_beep_glitch() -> void:
	_beep_timer.stop()
	if _glitch_rect.visible:
		_on_beep_end()


func set_left_hemifield(intensity: float) -> void:
	var clamped: float = clamp(intensity, 0.0, 1.0)
	_hemifield_rect.visible = clamped > 0.01
	_set_shader_param(_hemifield_rect, "intensity", clamped)
	_left_blocker.visible = clamped >= 0.5


func set_numb_cursor(active: bool, duration: float = 0.0) -> void:
	numb_cursor_active = active
	_numb_cursor_sprite.visible = active
	if active:
		_virtual_cursor_pos = get_viewport().get_mouse_position()
		set_process(true)
		if duration > 0.0:
			_numb_timer.start(duration)
	else:
		_numb_timer.stop()
		set_process(false)


func set_paralysis(active: bool) -> void:
	paralysis_active = active
	_paralysis_blocker.visible = active


func reset_effects() -> void:
	_beep_timer.stop()
	_aphasia_timer.stop()
	_numb_timer.stop()
	_warm_timer.stop()
	aphasia_active = false
	numb_cursor_active = false
	paralysis_active = false
	_glitch_rect.visible = false
	_aphasia_rect.visible = false
	_hemifield_rect.visible = false
	_left_blocker.visible = false
	_paralysis_blocker.visible = false
	_numb_cursor_sprite.visible = false
	_set_shader_param(_horror_rect, "warm_tint", 0.0)
	set_horror_intensity(1.0)
	set_process(false)


func _on_beep_end() -> void:
	_set_shader_param(_glitch_rect, "glitch_amount", 0.0)
	_glitch_rect.visible = false


func _on_aphasia_end() -> void:
	aphasia_active = false
	_set_shader_param(_aphasia_rect, "blur_amount", 0.0)
	_aphasia_rect.visible = false
	SubtitleManager.refresh_aphasia_state()


func _on_numb_end() -> void:
	set_numb_cursor(false)


func _on_warm_end() -> void:
	_set_shader_param(_horror_rect, "warm_tint", 0.0)
