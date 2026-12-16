extends Control

@onready var title_label: Label = $Panel/TitleLabel
@onready var display_label: Label = $Panel/DisplayBg/DisplayLabel
@onready var grid: GridContainer = $Panel/KeypadGrid
@onready var btn_close: Button = $Panel/BtnClose

var _target_code: String = ""
var _entered: String = ""
var _on_success: Callable


func _ready() -> void:
	visible = false
	btn_close.pressed.connect(_close)
	_build_buttons()


func _build_buttons() -> void:
	for c in grid.get_children():
		c.queue_free()
	var keys := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "C", "0", "OK"]
	for k in keys:
		var b := Button.new()
		b.text = k
		b.custom_minimum_size = Vector2(96, 68)
		b.add_theme_font_size_override("font_size", 26)
		b.pressed.connect(func(): _on_key(k))
		grid.add_child(b)


func open_keypad(target_code: String, title_text: String, on_success: Callable) -> void:
	_target_code = target_code
	_entered = ""
	_on_success = on_success
	title_label.text = title_text
	_update_display()
	visible = true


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
			return
	else:
		if _entered.length() < 6:
			_entered += k
	_update_display()


func _update_display() -> void:
	display_label.text = _entered if not _entered.is_empty() else "----"


func _close() -> void:
	visible = false
