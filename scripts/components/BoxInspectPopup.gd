extends Control

@onready var title_label: Label = $Panel/TitleLabel
@onready var item_btn: TextureButton = $Panel/ItemImageButton
@onready var caption_label: Label = $Panel/CaptionLabel
@onready var btn_close: Button = $Panel/BtnClose

var _extra_click_sfx: String = ""
var _extra_click_hint: String = ""
var _extra_clicked: bool = false


func _ready() -> void:
	visible = false
	btn_close.pressed.connect(func(): visible = false)
	item_btn.pressed.connect(_on_item_clicked)


func open_box_inspect(box_data: Dictionary) -> void:
	_extra_clicked = false
	_extra_click_sfx = str(box_data.get("extra_click_sfx", ""))
	_extra_click_hint = str(box_data.get("extra_click_hint", ""))
	title_label.text = str(box_data.get("item_title", box_data.get("title", "Коробка")))
	caption_label.text = str(box_data.get("popup_caption", ""))
	var sprite_path := str(box_data.get("popup_sprite", ""))
	if ResourceLoader.exists(sprite_path):
		item_btn.texture_normal = ResourceLoader.load(sprite_path)
	visible = true


func open_image_inspect(tex_path: String, title_text: String, caption_text: String) -> void:
	_extra_clicked = false
	_extra_click_sfx = ""
	_extra_click_hint = ""
	title_label.text = title_text
	caption_label.text = caption_text
	if ResourceLoader.exists(tex_path):
		item_btn.texture_normal = ResourceLoader.load(tex_path)
	visible = true


func _on_item_clicked() -> void:
	if not _extra_click_sfx.is_empty():
		AudioManager.play_sfx(_extra_click_sfx)
		if not _extra_clicked and not _extra_click_hint.is_empty():
			_extra_clicked = true
			caption_label.text += "\n" + _extra_click_hint
