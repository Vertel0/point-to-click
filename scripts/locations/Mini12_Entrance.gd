extends LocationBase

@onready var obj_mailbox: Hotspot = $Walls/Wall_N/obj_mini12_mailbox
@onready var obj_intercom: Hotspot = $Walls/Wall_N/obj_mini12_intercom
@onready var obj_lock: Hotspot = $Walls/Wall_E/obj_mini12_lock
@onready var btn_back: Button = $Walls/Wall_N/BtnBackToStreet

var _numb_triggered: bool = false


func _on_location_ready() -> void:
	set_wall_background(0, "res://assets/backgrounds/bg_mini12_N.png")
	set_wall_background(1, "res://assets/backgrounds/bg_mini12_E.png")

	obj_mailbox.hotspot_activated.connect(_on_mailbox)
	obj_intercom.hotspot_activated.connect(_on_intercom)
	obj_lock.hotspot_activated.connect(_on_lock)
	btn_back.pressed.connect(func(): SceneFlow.transition_to("Loc1_Street.tscn", Color.BLACK, 0.6))


func _process(_delta: float) -> void:
	if GameState.current_wall_index == 1 and not _numb_triggered:
		if InventoryManager.selected_item_id == "item_home_keys":
			var lock_center := obj_lock.global_position + obj_lock.size * 0.5
			if get_viewport().get_mouse_position().distance_to(lock_center) <= 250.0:
				_numb_triggered = true
				GlitchManager.set_numb_cursor(true, 4.0)
				AudioManager.play_vo("vo_mini12_doc_01")


func _on_mailbox(_h: Hotspot, _u: String) -> void:
	obj_mailbox.apply_state("open")
	AudioManager.play_vo("vo_mini12_alex_01")
	show_image_popup(
		"res://assets/objects/obj_mini12_postcard.png",
		"Почтовый ящик №14",
		"Квитанция на имя «Алексей Морозов, кв. 14» и приклеенный детский рисунок домика."
	)


func _on_intercom(_h: Hotspot, _u: String) -> void:
	if GameState.get_flag("mini12_intercom_open"):
		set_wall(1)
		return
	show_keypad("4815", "Домофон (код из квитанции)", func():
		GameState.set_flag("mini12_intercom_open", true)
		AudioManager.play_sfx("sfx_intercom_open.wav")
		allowed_walls = [0, 1]
		set_wall(1)
	)


func _on_lock(_h: Hotspot, _u: String) -> void:
	GlitchManager.set_numb_cursor(false)
	SceneFlow.transition_to("Loc2_Home.tscn", Color.BLACK, 0.7)
