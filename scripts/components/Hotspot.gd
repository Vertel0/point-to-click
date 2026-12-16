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
var _hovered: bool = false


func _ready() -> void:
	ignore_texture_size = true
	stretch_mode = TextureButton.STRETCH_SCALE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_base_modulate = modulate
	apply_state(current_state)
	pressed.connect(_on_pressed)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)


func _draw() -> void:
	if _hovered:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.960784, 0.772549, 0.258824, 0.45), false, 2.5)


func apply_state(state_name: String) -> void:
	current_state = state_name
	if state_textures.has(state_name):
		var path := str(state_textures[state_name])
		if ResourceLoader.exists(path):
			texture_normal = ResourceLoader.load(path)


func _on_mouse_entered() -> void:
	_hovered = true
	modulate = Color(_base_modulate.r * 1.15, _base_modulate.g * 1.15, _base_modulate.b * 1.15, _base_modulate.a)
	queue_redraw()


func _on_mouse_exited() -> void:
	_hovered = false
	modulate = _base_modulate
	queue_redraw()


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
