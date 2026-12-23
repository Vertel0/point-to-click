extends Control

@onready var dimmer: ColorRect = $Dimmer
@onready var panel: Panel = $Panel
@onready var title_label: Label = $Panel/TitleLabel
@onready var item_btn: TextureButton = $Panel/ItemImageButton
@onready var caption_label: Label = $Panel/CaptionLabel
@onready var btn_close: Button = $Panel/BtnClose

var _extra_click_sfx: String = ""
var _extra_click_hint: String = ""
var _extra_clicked: bool = false
var _anim_tween: Tween


func _ready() -> void:
	visible = false
	btn_close.pressed.connect(_close)
	item_btn.pressed.connect(_on_item_clicked)
	dimmer.gui_input.connect(_on_dimmer_input)


func _on_dimmer_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		_close()


func _animate_open() -> void:
	visible = true
	if _anim_tween and _anim_tween.is_valid():
		_anim_tween.kill()
	dimmer.modulate.a = 0.0
	panel.scale = Vector2(0.92, 0.92)
	panel.modulate.a = 0.0
	_anim_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_anim_tween.tween_property(dimmer, "modulate:a", 1.0, 0.16)
	_anim_tween.tween_property(panel, "scale", Vector2.ONE, 0.20)
	_anim_tween.tween_property(panel, "modulate:a", 1.0, 0.16)


func _close() -> void:
	if _anim_tween and _anim_tween.is_valid():
		_anim_tween.kill()
	visible = false


func open_box_inspect(box_data: Dictionary) -> void:
	_extra_clicked = false
	_extra_click_sfx = str(box_data.get("extra_click_sfx", ""))
	_extra_click_hint = str(box_data.get("extra_click_hint", ""))
	title_label.text = str(box_data.get("item_title", box_data.get("title", "Коробка")))
	caption_label.text = str(box_data.get("popup_caption", ""))
	var sprite_path := str(box_data.get("popup_sprite", ""))
	if ResourceLoader.exists(sprite_path):
		item_btn.texture_normal = ResourceLoader.load(sprite_path)
	_animate_open()


func open_image_inspect(tex_path: String, title_text: String, caption_text: String) -> void:
	_extra_clicked = false
	_extra_click_sfx = ""
	_extra_click_hint = ""
	title_label.text = title_text
	caption_label.text = caption_text
	if ResourceLoader.exists(tex_path):
		item_btn.texture_normal = ResourceLoader.load(tex_path)
	_animate_open()


func _on_item_clicked() -> void:
	if not _extra_click_sfx.is_empty():
		AudioManager.play_sfx(_extra_click_sfx)
		if not _extra_clicked and not _extra_click_hint.is_empty():
			_extra_clicked = true
			caption_label.text += "\n" + _extra_click_hint
