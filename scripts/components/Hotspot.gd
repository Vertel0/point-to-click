class_name Hotspot
extends TextureButton

signal hotspot_activated(hotspot: Hotspot, used_item: String)
signal hotspot_rejected(hotspot: Hotspot, selected_item: String)

@export var hotspot_id: String = ""
@export var state_textures: Dictionary = {}
@export var current_state: String = "default"
@export var required_item: String = ""
@export var required_flag: String = ""
@export var consume_item: bool = true
@export var is_box: bool = false
@export var is_fake_box: bool = false
@export var box_id: String = ""
@export var vo_on_click: String = ""
@export var sfx_on_click: String = ""
@export var hint_locked: String = ""

var _base_modulate: Color = Color.WHITE
var _base_position: Vector2 = Vector2.ZERO
var _base_scale: Vector2 = Vector2.ONE
var _base_captured: bool = false
var _hovered: bool = false
var _has_hover_sprite: bool = false
var _is_bg_integrated: bool = false
var _glow_alpha: float = 0.0
var _hover_tween: Tween


func _ready() -> void:
	ignore_texture_size = true
	stretch_mode = TextureButton.STRETCH_SCALE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_base_modulate = modulate
	if pivot_offset == Vector2.ZERO:
		pivot_offset = size * 0.5
	apply_state(current_state)
	pressed.connect(_on_pressed)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)


func _draw() -> void:
	# Мягкое органичное золотистое свечение для зон, врисованных прямо в фон (без прямоугольной рамки)
	if _is_bg_integrated and _glow_alpha > 0.01:
		var center := size * 0.5
		var radius := minf(size.x, size.y) * 0.42
		draw_circle(center, radius, Color(0.960784, 0.772549, 0.258824, 0.08 * _glow_alpha))
		draw_circle(center, radius * 0.65, Color(0.98, 0.85, 0.45, 0.13 * _glow_alpha))
		draw_circle(center, radius * 0.30, Color(1.0, 0.94, 0.70, 0.16 * _glow_alpha))


func apply_state(state_name: String) -> void:
	current_state = state_name
	_has_hover_sprite = false
	texture_hover = null

	if state_textures.has(state_name):
		var path := str(state_textures[state_name])
		if not path.is_empty() and ResourceLoader.exists(path):
			texture_normal = ResourceLoader.load(path)
			var hover_path := path.get_basename() + "_hover.png"
			if ResourceLoader.exists(hover_path):
				texture_hover = ResourceLoader.load(hover_path)
				_has_hover_sprite = true
		else:
			texture_normal = null
	else:
		texture_normal = null

	_is_bg_integrated = (
		texture_normal == null
		or (texture_normal.get_width() <= 20 and texture_normal.get_height() <= 20)
	)
	queue_redraw()


func _capture_base_transform() -> void:
	if not _base_captured:
		_base_position = position
		_base_scale = scale
		_base_captured = true


func _set_glow_alpha(v: float) -> void:
	_glow_alpha = v
	queue_redraw()


func _on_mouse_entered() -> void:
	_capture_base_transform()
	_hovered = true
	if _hover_tween and _hover_tween.is_valid():
		_hover_tween.kill()

	_hover_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if _is_bg_integrated:
		_hover_tween.tween_method(_set_glow_alpha, _glow_alpha, 1.0, 0.18)
	else:
		var lift := Vector2(0.0, -4.0)
		var target_scale := _base_scale * 1.035
		var boost := 1.06 if _has_hover_sprite else 1.14
		var target_col := Color(
			_base_modulate.r * boost,
			_base_modulate.g * boost,
			_base_modulate.b * boost,
			_base_modulate.a
		)
		_hover_tween.tween_property(self, "position", _base_position + lift, 0.14)
		_hover_tween.tween_property(self, "scale", target_scale, 0.14)
		_hover_tween.tween_property(self, "modulate", target_col, 0.14)


func _on_mouse_exited() -> void:
	_hovered = false
	if _hover_tween and _hover_tween.is_valid():
		_hover_tween.kill()

	_hover_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if _is_bg_integrated:
		_hover_tween.tween_method(_set_glow_alpha, _glow_alpha, 0.0, 0.16)
	elif _base_captured:
		_hover_tween.tween_property(self, "position", _base_position, 0.16)
		_hover_tween.tween_property(self, "scale", _base_scale, 0.16)
		_hover_tween.tween_property(self, "modulate", _base_modulate, 0.16)


func _on_pressed() -> void:
	var selected := InventoryManager.selected_item_id
	if not required_flag.is_empty() and not GameState.get_flag(required_flag):
		if not vo_on_click.is_empty():
			AudioManager.play_vo(vo_on_click)
		elif not hint_locked.is_empty():
			SubtitleManager.show_custom("Алексей", hint_locked, "#E6DFD3", 2.8)
		hotspot_rejected.emit(self, selected)
		return

	if not required_item.is_empty():
		if selected != required_item:
			if not vo_on_click.is_empty():
				AudioManager.play_vo(vo_on_click)
			elif not hint_locked.is_empty():
				SubtitleManager.show_custom("Алексей", hint_locked, "#E6DFD3", 2.8)
			hotspot_rejected.emit(self, selected)
			return
		if consume_item:
			InventoryManager.remove_item(required_item)
		InventoryManager.clear_selection()

	if not sfx_on_click.is_empty():
		AudioManager.play_sfx(sfx_on_click)
	if not vo_on_click.is_empty() and required_item.is_empty() and not is_box:
		AudioManager.play_vo(vo_on_click)

	hotspot_activated.emit(self, selected)
