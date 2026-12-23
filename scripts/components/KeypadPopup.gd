extends Control

@onready var dimmer: ColorRect = $Dimmer
@onready var panel: Control = $Panel
@onready var title_label: Label = $Panel/TitleLabel
@onready var display_label: Label = $Panel/DisplayBg/DisplayLabel
@onready var grid: GridContainer = $Panel/KeypadGrid
@onready var btn_close: Button = $Panel/BtnClose

var _target_code: String = ""
var _entered: String = ""
var _on_success: Callable
var _anim_tween: Tween
var _panel_base_x: float = 740.0


func _ready() -> void:
	visible = false
	_panel_base_x = panel.position.x
	btn_close.pressed.connect(_close)
	dimmer.gui_input.connect(_on_dimmer_input)
	_build_buttons()


func _on_dimmer_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		_close()


func _build_buttons() -> void:
	for c in grid.get_children():
		c.queue_free()

	var sb_norm := StyleBoxFlat.new()
	sb_norm.bg_color = Color(0.14, 0.145, 0.17, 1.0)
	sb_norm.set_border_width_all(2)
	sb_norm.border_color = Color(0.86, 0.82, 0.72, 0.65)
	sb_norm.set_corner_radius_all(3)

	var sb_hover := sb_norm.duplicate() as StyleBoxFlat
	sb_hover.bg_color = Color(0.24, 0.21, 0.15, 1.0)
	sb_hover.border_color = Color(0.97, 0.80, 0.34, 1.0)

	var sb_press := sb_norm.duplicate() as StyleBoxFlat
	sb_press.bg_color = Color(0.32, 0.27, 0.16, 1.0)
	sb_press.border_color = Color(1.0, 0.88, 0.48, 1.0)

	var keys: Array[String] = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "C", "0", "OK"]
	for k: String in keys:
		var b := Button.new()
		b.text = k
		b.custom_minimum_size = Vector2(100, 70)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.add_theme_font_size_override("font_size", 26)
		b.add_theme_color_override("font_color", Color(0.95, 0.92, 0.84, 1.0))
		b.add_theme_color_override("font_hover_color", Color(0.98, 0.84, 0.42, 1.0))
		b.add_theme_stylebox_override("normal", sb_norm)
		b.add_theme_stylebox_override("hover", sb_hover)
		b.add_theme_stylebox_override("pressed", sb_press)
		var key_val: String = k
		b.pressed.connect(func(): _on_key(key_val))
		grid.add_child(b)


func open_keypad(target_code: String, title_text: String, on_success: Callable) -> void:
	_target_code = target_code
	_entered = ""
	_on_success = on_success
	title_label.text = title_text
	_update_display()
	visible = true
	if _anim_tween and _anim_tween.is_valid():
		_anim_tween.kill()
	panel.position.x = _panel_base_x
	panel.scale = Vector2(0.92, 0.92)
	panel.modulate.a = 0.0
	dimmer.modulate.a = 0.0
	_anim_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_anim_tween.tween_property(dimmer, "modulate:a", 1.0, 0.15)
	_anim_tween.tween_property(panel, "scale", Vector2.ONE, 0.18)
	_anim_tween.tween_property(panel, "modulate:a", 1.0, 0.15)


func _on_key(k: String) -> void:
	AudioManager.play_sfx("sfx_card_click.wav", -6.0)
	if k == "C":
		_entered = ""
	elif k == "OK":
		if _entered == _target_code:
			visible = false
			if _on_success.is_valid():
				_on_success.call()
			return
		else:
			display_label.text = "ОШИБКА"
			_entered = ""
			_shake_panel()
			return
	else:
		if _entered.length() < 6:
			_entered += k
	_update_display()


func _shake_panel() -> void:
	var tw := create_tween().set_trans(Tween.TRANS_SINE)
	tw.tween_property(panel, "position:x", _panel_base_x - 10.0, 0.04)
	tw.tween_property(panel, "position:x", _panel_base_x + 10.0, 0.05)
	tw.tween_property(panel, "position:x", _panel_base_x - 6.0, 0.05)
	tw.tween_property(panel, "position:x", _panel_base_x, 0.05)


func _update_display() -> void:
	display_label.text = _entered if not _entered.is_empty() else "----"


func _close() -> void:
	if _anim_tween and _anim_tween.is_valid():
		_anim_tween.kill()
	visible = false
