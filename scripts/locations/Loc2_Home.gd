extends LocationBase

@onready var obj_clock: Hotspot = $Walls/Wall_N/obj_loc2_clock
@onready var obj_box2: Hotspot = $Walls/Wall_N/obj_box2_drawer
@onready var obj_toy_drum: Hotspot = $Walls/Wall_N/obj_toy_drum

@onready var obj_photo: Hotspot = $Walls/Wall_E/obj_loc2_photo
@onready var obj_note: Hotspot = $Walls/Wall_E/obj_loc2_note
@onready var obj_battery: Hotspot = $Walls/Wall_E/obj_loc2_battery
@onready var obj_faucet: Hotspot = $Walls/Wall_E/obj_loc2_faucet
@onready var obj_toy_clock: Hotspot = $Walls/Wall_E/obj_toy_clock
@onready var obj_toy_sticks: Hotspot = $Walls/Wall_E/obj_toy_sticks

@onready var obj_answering: Hotspot = $Walls/Wall_S/obj_loc2_answering
@onready var obj_backpack: Hotspot = $Walls/Wall_S/obj_loc2_backpack
@onready var obj_keybox: Hotspot = $Walls/Wall_S/obj_loc2_keybox
@onready var obj_exit_door: Hotspot = $Walls/Wall_S/obj_loc2_exit_door
@onready var obj_toy_butterfly: Hotspot = $Walls/Wall_S/obj_toy_butterfly
@onready var obj_toy_house: Hotspot = $Walls/Wall_S/obj_toy_house

@onready var obj_kidsroom_door: Hotspot = $Walls/Wall_W/obj_loc2_kidsroom_door
@onready var obj_card_butterfly: Hotspot = $Walls/Wall_W/obj_card_butterfly
@onready var obj_box3: Hotspot = $Walls/Wall_W/obj_box3_tin


func _on_location_ready() -> void:
	set_wall_background(0, "res://assets/backgrounds/bg_loc2_N.png")
	set_wall_background(1, "res://assets/backgrounds/bg_loc2_E.png")
	set_wall_background(2, "res://assets/backgrounds/bg_loc2_S_with_backpack.png")
	set_wall_background(3, "res://assets/backgrounds/bg_loc2_W_with_card.png" if (GameState.get_flag("loc2_read_note") and not GameState.get_flag("card_3_found")) else "res://assets/backgrounds/bg_loc2_W.png")

	obj_card_butterfly.visible = GameState.get_flag("loc2_read_note") and not GameState.get_flag("card_3_found")
	obj_battery.visible = not GameState.get_flag("loc2_battery_taken")
	if GameState.get_flag("loc2_backpack_looted"):
		obj_backpack.apply_state("open")
	if GameState.get_flag("loc2_heard_msg"):
		obj_answering.apply_state("ready")
	if GameState.get_flag("loc2_keybox_empty"):
		obj_keybox.apply_state("empty")
	elif GameState.get_flag("loc2_keybox_open"):
		obj_keybox.apply_state("open")

	_refresh_toy_spawns()

	obj_clock.hotspot_activated.connect(_on_clock)
	obj_box2.hotspot_activated.connect(func(_h, _u): open_box_hotspot(obj_box2))
	obj_toy_drum.hotspot_activated.connect(_on_toy_drum)

	obj_photo.hotspot_activated.connect(_on_photo)
	obj_note.hotspot_activated.connect(_on_note)
	obj_battery.hotspot_activated.connect(_on_battery)
	obj_faucet.hotspot_activated.connect(func(_h, _u): SubtitleManager.show_custom("Алексей", "Кран капает всё быстрее...", "#E6DFD3", 2.0))
	obj_toy_clock.hotspot_activated.connect(_on_toy_clock)
	obj_toy_sticks.hotspot_activated.connect(_on_toy_sticks)

	obj_answering.hotspot_activated.connect(_on_answering)
	obj_backpack.hotspot_activated.connect(_on_backpack)
	obj_keybox.hotspot_activated.connect(_on_keybox)
	obj_exit_door.hotspot_activated.connect(_on_exit_door)
	obj_toy_butterfly.hotspot_activated.connect(_on_toy_butterfly)
	obj_toy_house.hotspot_activated.connect(_on_toy_house)

	obj_kidsroom_door.hotspot_activated.connect(_on_kidsroom_door)
	obj_card_butterfly.hotspot_activated.connect(_on_card_butterfly)
	obj_box3.hotspot_activated.connect(func(_h, _u): open_box_hotspot(obj_box3))


func _refresh_toy_spawns() -> void:
	var note_read := GameState.get_flag("loc2_read_note")
	var t1 := GameState.get_flag("loc2_toy_1_taken")
	var t2 := GameState.get_flag("loc2_toy_2_taken")
	var t3 := GameState.get_flag("loc2_toy_3_taken")
	var t4 := GameState.get_flag("loc2_toy_4_taken")
	var t5 := GameState.get_flag("loc2_toy_5_taken")

	obj_toy_clock.visible = note_read and not t1
	obj_toy_butterfly.visible = t1 and not t2
	obj_toy_drum.visible = t2 and not t3
	obj_toy_house.visible = t3 and not t4
	obj_toy_sticks.visible = t4 and not t5


func _on_wall_entered(wall_index: int) -> void:
	if wall_index == 0 and GameState.get_flag("loc2_read_note") and not GameState.get_flag("box2_seen") and not GameState.get_flag("loc2_doc2_played"):
		GameState.set_flag("loc2_doc2_played", true)
		AudioManager.play_vo("vo_loc2_doc_02")
	elif wall_index == 3 and GameState.get_flag("loc2_read_note") and not GameState.get_flag("card_3_found"):
		obj_card_butterfly.visible = true
		set_wall_background(3, "res://assets/backgrounds/bg_loc2_W_with_card.png")
		if not GameState.get_flag("loc2_doc1_played"):
			GameState.set_flag("loc2_doc1_played", true)
			AudioManager.play_vo("vo_loc2_doc_01")


func _on_clock(_h: Hotspot, _u: String) -> void:
	show_image_popup(
		"res://assets/objects/obj_loc2_clock_2147.png",
		"Настенные часы",
		"Стрелки замерли ровно на 21:47."
	)


func _on_photo(_h: Hotspot, _u: String) -> void:
	show_image_popup(
		"res://assets/objects/obj_loc2_photo_zoom.png",
		"Семейное фото",
		"Лицо отца грубо зацарапано, а улыбающаяся Лиза видна совершенно чётко."
	)


func _on_note(_h: Hotspot, _u: String) -> void:
	if not GameState.get_flag("loc2_read_note"):
		GameState.set_flag("loc2_read_note", true)
		AudioManager.play_vo("vo_loc2_toy_01")
		_refresh_toy_spawns()
	show_image_popup(
		"res://assets/objects/obj_loc2_note.png",
		"Записка Анны",
		"«Не забудь забрать Лизу пораньше из садика «Солнышко», передают ливень»."
	)


func _on_toy_clock(_h: Hotspot, _u: String) -> void:
	if GameState.get_flag("loc2_toy_1_taken"):
		return
	GameState.set_flag("loc2_toy_1_taken", true)
	InventoryManager.add_item("item_toy_clock")
	_refresh_toy_spawns()
	AudioManager.play_vo("vo_loc2_toy_02")


func _on_toy_butterfly(_h: Hotspot, _u: String) -> void:
	if GameState.get_flag("loc2_toy_2_taken"):
		return
	GameState.set_flag("loc2_toy_2_taken", true)
	GameState.set_flag("card_3_found", true)
	obj_card_butterfly.visible = false
	set_wall_background(3, "res://assets/backgrounds/bg_loc2_W.png")
	InventoryManager.add_item("item_toy_butterfly")
	_refresh_toy_spawns()
	AudioManager.play_vo("vo_loc2_toy_03")


func _on_toy_drum(_h: Hotspot, _u: String) -> void:
	if GameState.get_flag("loc2_toy_3_taken"):
		return
	GameState.set_flag("loc2_toy_3_taken", true)
	InventoryManager.add_item("item_toy_drum")
	_refresh_toy_spawns()
	AudioManager.play_vo("vo_loc2_toy_04")


func _on_toy_house(_h: Hotspot, _u: String) -> void:
	if GameState.get_flag("loc2_toy_4_taken"):
		return
	GameState.set_flag("loc2_toy_4_taken", true)
	InventoryManager.add_item("item_toy_house")
	_refresh_toy_spawns()
	AudioManager.play_vo("vo_loc2_toy_05")


func _on_toy_sticks(_h: Hotspot, _u: String) -> void:
	if GameState.get_flag("loc2_toy_5_taken"):
		return
	GameState.set_flag("loc2_toy_5_taken", true)
	InventoryManager.add_item("item_toy_sticks")
	_refresh_toy_spawns()
	SubtitleManager.show_custom("Алексей", "Все пять игрушек собраны... Нужно отнести их в детскую комнату (стена W).", "#E6DFD3", 3.2)


func _on_kidsroom_door(_h: Hotspot, _u: String) -> void:
	SceneFlow.transition_to("Loc2_KidsRoom.tscn", Color.BLACK, 0.5)


func _on_battery(_h: Hotspot, _u: String) -> void:
	GameState.set_flag("loc2_battery_taken", true)
	InventoryManager.add_item("item_battery")
	obj_battery.visible = false
	SubtitleManager.show_custom("Алексей", "Взята батарейка AA.", "#E6DFD3", 2.0)


func _on_backpack(_h: Hotspot, _u: String) -> void:
	if GameState.get_flag("loc2_backpack_looted"):
		return
	GameState.set_flag("loc2_backpack_looted", true)
	obj_backpack.apply_state("open")
	InventoryManager.add_item("item_pencil")
	SubtitleManager.show_custom("Алексей", "В детском рюкзачке лежал простой карандаш.", "#E6DFD3", 2.4)


func _on_answering(_h: Hotspot, used_item: String) -> void:
	if GameState.get_flag("loc2_heard_msg"):
		AudioManager.play_vo("vo_loc2_teacher_msg")
		return

	if not GameState.get_flag("loc2_tape_rewound"):
		if used_item == "item_pencil":
			InventoryManager.remove_item("item_pencil")
			InventoryManager.clear_selection()
			GameState.set_flag("loc2_tape_rewound", true)
			AudioManager.play_sfx("sfx_tape_wind.wav")
			SubtitleManager.show_custom("Алексей", "Плёнку перемотал карандашом, но аппарат не включается — села батарейка.", "#E6DFD3", 3.0)
		else:
			SubtitleManager.show_custom("Алексей", "Плёнка на автоответчике зажёвана. Нужно чем-то перемотать кассету.", "#E6DFD3", 2.8)
		return

	if used_item == "item_battery":
		InventoryManager.remove_item("item_battery")
		InventoryManager.clear_selection()
		GameState.set_flag("loc2_heard_msg", true)
		obj_answering.apply_state("ready")
		AudioManager.play_sfx("sfx_tape_click.wav")
		AudioManager.play_vo("vo_loc2_teacher_msg")
	else:
		SubtitleManager.show_custom("Алексей", "Плёнка перемотана. Не хватает батарейки AA.", "#E6DFD3", 2.5)


func _on_keybox(_h: Hotspot, _u: String) -> void:
	if GameState.get_flag("loc2_keybox_empty"):
		return
	if GameState.get_flag("loc2_keybox_open"):
		GameState.set_flag("loc2_keybox_empty", true)
		obj_keybox.apply_state("empty")
		InventoryManager.add_item("item_car_keys")
		AudioManager.play_sfx("sfx_metal_clink.wav")
		SubtitleManager.show_custom("Алексей", "Взяты ключи от машины.", "#E6DFD3", 2.2)
		return

	show_keypad("2147", "Ключница (подсказка на часах)", func():
		GameState.set_flag("loc2_keybox_open", true)
		obj_keybox.apply_state("open")
		AudioManager.play_sfx("sfx_door_unlock.wav")
		SubtitleManager.show_custom("Алексей", "Ключница открылась! Внутри висят ключи от машины.", "#E6DFD3", 2.5)
	)


func _on_card_butterfly(_h: Hotspot, _u: String) -> void:
	GameState.set_flag("card_3_found", true)
	obj_card_butterfly.visible = false
	set_wall_background(3, "res://assets/backgrounds/bg_loc2_W.png")
	SubtitleManager.show_custom("Голос", "Бабочка. Принято.", "#DCE8F5", 2.0)


func _on_exit_door(_h: Hotspot, _u: String) -> void:
	if not InventoryManager.has_item("item_car_keys"):
		SubtitleManager.show_custom("Алексей", "Без ключей от машины выходить нельзя.", "#E6DFD3", 2.5)
		return
	if not GameState.get_flag("loc2_heard_msg"):
		SubtitleManager.show_custom("Алексей", "Нужно сначала прослушать сообщение на автоответчике.", "#E6DFD3", 2.6)
		return
	if not GameState.get_flag("box2_seen"):
		SubtitleManager.show_custom("Голос", "Не уходи. Сначала проверь верхний ящик стола.", "#DCE8F5", 2.8)
		return
	if not GameState.get_flag("loc2_kidsroom_solved") or not InventoryManager.has_item("item_apartment_latch_key"):
		SubtitleManager.show_custom("Алексей", "Верхний засов заперт — ключ нужно найти в детской комнате (стена W).", "#E6DFD3", 2.8)
		return
	InventoryManager.remove_item("item_apartment_latch_key")
	AudioManager.play_sfx("sfx_door_unlock.wav")
	SceneFlow.transition_to("Mini23_Yard.tscn", Color.BLACK, 0.7)
