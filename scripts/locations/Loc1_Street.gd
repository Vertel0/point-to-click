extends LocationBase

@onready var obj_signpost: Hotspot = $Walls/Wall_N/obj_loc1_signpost
@onready var obj_far_headlights: TextureRect = $Walls/Wall_N/obj_loc1_far_headlights
@onready var obj_road: Hotspot = $Walls/Wall_N/obj_loc1_road

@onready var obj_card_table: Hotspot = $Walls/Wall_E/obj_card_table
@onready var obj_wire: Hotspot = $Walls/Wall_E/obj_loc1_wire

@onready var obj_card_ball: Hotspot = $Walls/Wall_S/obj_card_ball
@onready var obj_payphone: Hotspot = $Walls/Wall_S/obj_loc1_payphone
@onready var obj_board: Hotspot = $Walls/Wall_S/obj_loc1_board

@onready var obj_drain: Hotspot = $Walls/Wall_W/obj_loc1_drain
@onready var obj_sign_arrow: Hotspot = $Walls/Wall_W/obj_loc1_sign_arrow
@onready var obj_box1: Hotspot = $Walls/Wall_W/obj_box1_street


func _on_location_ready() -> void:
	set_wall_background(0, "res://assets/backgrounds/bg_loc1_N_fixed.png" if GameState.get_flag("loc1_sign_fixed") else "res://assets/backgrounds/bg_loc1_N.png")
	set_wall_background(1, "res://assets/backgrounds/bg_loc1_E.png" if GameState.get_flag("card_1_found") else "res://assets/backgrounds/bg_loc1_E_with_card.png")
	set_wall_background(2, "res://assets/backgrounds/bg_loc1_S_with_card.png" if (GameState.get_flag("card_1_found") and not GameState.get_flag("card_2_found")) else "res://assets/backgrounds/bg_loc1_S.png")
	set_wall_background(3, "res://assets/backgrounds/bg_loc1_W.png")

	obj_far_headlights.visible = GameState.get_flag("loc1_sign_fixed")
	obj_card_table.visible = not GameState.get_flag("card_1_found")
	obj_card_ball.visible = GameState.get_flag("card_1_found") and not GameState.get_flag("card_2_found")

	obj_signpost.hotspot_activated.connect(_on_signpost)
	obj_road.hotspot_activated.connect(_on_road)
	obj_card_table.hotspot_activated.connect(_on_card_table)
	obj_wire.hotspot_activated.connect(_on_wire)
	obj_card_ball.hotspot_activated.connect(_on_card_ball)
	obj_payphone.hotspot_activated.connect(_on_payphone)
	obj_board.hotspot_activated.connect(_on_board)
	obj_drain.hotspot_activated.connect(_on_drain)
	obj_sign_arrow.hotspot_activated.connect(_on_sign_arrow)
	obj_box1.hotspot_activated.connect(func(_h, _u): open_box_hotspot(obj_box1))

	if not GameState.get_flag("loc1_intro_played"):
		GameState.set_flag("loc1_intro_played", true)
		_play_intro_flash()


func _play_intro_flash() -> void:
	var flash := ColorRect.new()
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.color = Color(1, 1, 1, 0.75)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flash)
	AudioManager.play_sfx("sfx_ear_ring.wav")
	AudioManager.play_vo("vo_loc1_doc_01")
	var tw := create_tween()
	tw.tween_property(flash, "color:a", 0.0, 0.9)
	tw.tween_callback(flash.queue_free)


func _on_card_table(_h: Hotspot, _u: String) -> void:
	GameState.set_flag("card_1_found", true)
	obj_card_table.visible = false
	set_wall_background(1, "res://assets/backgrounds/bg_loc1_E.png")
	obj_card_ball.visible = not GameState.get_flag("card_2_found")
	if obj_card_ball.visible:
		set_wall_background(2, "res://assets/backgrounds/bg_loc1_S_with_card.png")
	AudioManager.play_vo("vo_loc1_doc_02")
	await get_tree().create_timer(2.3).timeout
	if is_inside_tree() and not GameState.get_flag("card_2_found"):
		AudioManager.play_vo("vo_loc1_doc_03")


func _on_card_ball(_h: Hotspot, _u: String) -> void:
	GameState.set_flag("card_2_found", true)
	obj_card_ball.visible = false
	set_wall_background(2, "res://assets/backgrounds/bg_loc1_S.png")
	AudioManager.play_vo("vo_loc1_doc_04")


func _on_wire(_h: Hotspot, _u: String) -> void:
	InventoryManager.add_item("item_wire")
	animate_pickup(obj_wire)
	SubtitleManager.show_custom("Алексей", "Подобрана стальная проволока с магнитом.", "#E6DFD3", 2.2)


func _on_drain(_h: Hotspot, _u: String) -> void:
	if GameState.get_flag("loc1_coin_taken"):
		return
	GameState.set_flag("loc1_coin_taken", true)
	obj_drain.apply_state("empty")
	obj_drain.required_item = ""
	InventoryManager.add_item("item_coin")
	SubtitleManager.show_custom("Алексей", "Достал монету из канализационного люка.", "#E6DFD3", 2.5)


func _on_payphone(_h: Hotspot, _u: String) -> void:
	if GameState.get_flag("loc1_phone_used"):
		return
	GameState.set_flag("loc1_phone_used", true)
	obj_payphone.apply_state("used")
	obj_payphone.required_item = ""
	InventoryManager.add_item("item_receipt")
	AudioManager.play_vo("vo_loc1_anna_phone")


func _on_board(_h: Hotspot, _u: String) -> void:
	show_image_popup(
		"res://assets/objects/obj_loc1_board.png",
		"Доска объявлений",
		"На поблёкшей схеме района написано: «ул. Садовая — на Север»."
	)


func _on_sign_arrow(_h: Hotspot, _u: String) -> void:
	InventoryManager.add_item("item_sign_arrow")
	animate_pickup(obj_sign_arrow)
	SubtitleManager.show_custom("Алексей", "Подобрана табличка-стрелка «Садовая, 14».", "#E6DFD3", 2.4)


func _on_signpost(_h: Hotspot, _u: String) -> void:
	if GameState.get_flag("loc1_sign_fixed"):
		return
	GameState.set_flag("loc1_sign_fixed", true)
	set_wall_background(0, "res://assets/backgrounds/bg_loc1_N_fixed.png")
	obj_signpost.required_item = ""
	obj_far_headlights.visible = true
	AudioManager.play_sfx("sfx_distant_heartbeat.wav")
	SubtitleManager.show_custom("Алексей", "Указатель закреплён на Север. Вдалеке мелькнули фары...", "#E6DFD3", 2.8)


func _on_road(_h: Hotspot, _u: String) -> void:
	if not GameState.get_flag("loc1_sign_fixed"):
		AudioManager.play_sfx("sfx_loop_whoosh.wav")
		AudioManager.play_vo("vo_loc1_alex_loop")
		var flash := ColorRect.new()
		flash.set_anchors_preset(Control.PRESET_FULL_RECT)
		flash.color = Color(0.85, 0.9, 1.0, 0.55)
		flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(flash)
		var tw := create_tween()
		tw.tween_property(flash, "color:a", 0.0, 0.45)
		tw.tween_callback(flash.queue_free)
		return
	if not GameState.get_flag("card_1_found") or not GameState.get_flag("card_2_found"):
		SubtitleManager.show_custom("Голос", "Сначала закончи карточки — найди стол и мячик.", "#DCE8F5", 2.6)
		return
	if not GameState.get_flag("loc1_phone_used"):
		SubtitleManager.show_custom("Алексей", "Нужно сначала позвонить по таксофону — я не помню адрес и код подъезда.", "#E6DFD3", 2.8)
		return
	SceneFlow.transition_to("Mini12_Entrance.tscn", Color.BLACK, 0.7)
