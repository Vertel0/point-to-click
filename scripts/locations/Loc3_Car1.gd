extends LocationBase

@onready var wipers_rect: TextureRect = $Walls/Wall_N/obj_loc3_wipers
@onready var obj_card_drum: Hotspot = $Walls/Wall_N/obj_card_drum
@onready var obj_visor: Hotspot = $Walls/Wall_N/obj_loc3_visor
@onready var obj_radio: Hotspot = $Walls/Wall_N/obj_loc3_radio

@onready var obj_glovebox: Hotspot = $Walls/Wall_E/obj_loc3_glovebox
@onready var obj_box4: Hotspot = $Walls/Wall_E/obj_box4_glovebox
@onready var obj_fuse: Hotspot = $Walls/Wall_E/obj_loc3_fuse

@onready var obj_screwdriver: Hotspot = $Walls/Wall_S/obj_loc3_screwdriver
@onready var obj_box5: Hotspot = $Walls/Wall_S/obj_box5_backseat

@onready var obj_fusebox: Hotspot = $Walls/Wall_W/obj_loc3_fusebox
@onready var obj_handle: Hotspot = $Walls/Wall_W/obj_loc3_handle

var _tex_wiper_l: Texture2D
var _tex_wiper_r: Texture2D
var _wiper_side: bool = false
var _wiper_timer: Timer
var _radio_step: int = 0


func _on_location_ready() -> void:
	set_wall_background(0, "res://assets/backgrounds/bg_loc3_N.png" if GameState.get_flag("card_4_found") else "res://assets/backgrounds/bg_loc3_N_with_card.png")
	set_wall_background(1, "res://assets/backgrounds/bg_loc3_E.png")
	set_wall_background(2, "res://assets/backgrounds/bg_loc3_S.png")
	set_wall_background(3, "res://assets/backgrounds/bg_loc3_W.png")

	_tex_wiper_l = ResourceLoader.load("res://assets/objects/obj_loc3_wipers_L.png")
	_tex_wiper_r = ResourceLoader.load("res://assets/objects/obj_loc3_wipers_R.png")
	wipers_rect.texture = _tex_wiper_l

	_wiper_timer = Timer.new()
	_wiper_timer.wait_time = 0.83
	_wiper_timer.timeout.connect(_on_wiper_tick)
	add_child(_wiper_timer)
	_wiper_timer.start()

	obj_card_drum.visible = not GameState.get_flag("card_4_found")
	obj_box4.visible = GameState.get_flag("loc3_glovebox_open")

	obj_card_drum.hotspot_activated.connect(_on_card_drum)
	obj_visor.hotspot_activated.connect(_on_visor)
	obj_radio.hotspot_activated.connect(_on_radio)
	obj_glovebox.hotspot_activated.connect(_on_glovebox)
	obj_box4.hotspot_activated.connect(_on_box4)
	obj_fuse.hotspot_activated.connect(_on_fuse)
	obj_screwdriver.hotspot_activated.connect(_on_screwdriver)
	obj_box5.hotspot_activated.connect(func(_h, _u): open_box_hotspot(obj_box5))
	obj_fusebox.hotspot_activated.connect(_on_fusebox)
	obj_handle.hotspot_activated.connect(_on_handle)

	if not GameState.get_flag("loc3_intro_played"):
		GameState.set_flag("loc3_intro_played", true)
		AudioManager.play_vo("vo_loc3_doc_01")


func _on_wiper_tick() -> void:
	if GameState.get_flag("loc3_fuse_burnt") and not GameState.get_flag("loc3_fuse_fixed"):
		return
	_wiper_side = not _wiper_side
	wipers_rect.texture = _tex_wiper_r if _wiper_side else _tex_wiper_l


func _on_card_drum(_h: Hotspot, _u: String) -> void:
	GameState.set_flag("card_4_found", true)
	obj_card_drum.visible = false
	set_wall_background(0, "res://assets/backgrounds/bg_loc3_N.png")
	SubtitleManager.show_custom("Голос", "Барабан. Зафиксировано.", "#DCE8F5", 2.0)


func _on_visor(_h: Hotspot, _u: String) -> void:
	if obj_visor.current_state == "down":
		obj_visor.apply_state("default")
	else:
		obj_visor.apply_state("down")
		SubtitleManager.show_custom("Алексей", "На солнцезащитном козырьке наклеен стикер: «104.7 FM».", "#E6DFD3", 2.8)


func _on_radio(_h: Hotspot, _u: String) -> void:
	_radio_step = (_radio_step + 1) % 3
	if _radio_step == 1:
		SubtitleManager.show_custom("Радио", "91.4 FM — только белый шум дождя...", "#B8C7D9", 2.0)
	elif _radio_step == 2:
		SubtitleManager.show_custom("Радио", "98.2 FM — слабые помехи...", "#B8C7D9", 2.0)
	else:
		obj_radio.apply_state("1047")
		GameState.set_flag("loc3_radio_tuned", true)
		AudioManager.play_vo("vo_loc3_radio_01")


func _on_glovebox(_h: Hotspot, _u: String) -> void:
	if GameState.get_flag("loc3_glovebox_open"):
		return
	GameState.set_flag("loc3_glovebox_open", true)
	obj_glovebox.apply_state("open")
	obj_glovebox.required_item = ""
	obj_box4.visible = true
	SubtitleManager.show_custom("Алексей", "Бардачок поддался отвёртке. Внутри лежит дорожная коробочка.", "#E6DFD3", 2.5)


func _on_box4(_h: Hotspot, _u: String) -> void:
	open_box_hotspot(obj_box4)
	if not GameState.get_flag("loc3_fuse_burnt"):
		GameState.set_flag("loc3_fuse_burnt", true)
		AudioManager.play_sfx("sfx_fuse_pop.wav")
		obj_fusebox.apply_state("burnt")
		await get_tree().create_timer(4.3).timeout
		if is_inside_tree():
			AudioManager.play_vo("vo_loc3_alex_burn")


func _on_fuse(_h: Hotspot, _u: String) -> void:
	InventoryManager.add_item("item_fuse")
	obj_fuse.visible = false
	SubtitleManager.show_custom("Алексей", "Найден запасной автомобильный предохранитель.", "#E6DFD3", 2.2)


func _on_screwdriver(_h: Hotspot, _u: String) -> void:
	InventoryManager.add_item("item_screwdriver")
	obj_screwdriver.visible = false
	SubtitleManager.show_custom("Алексей", "Под детским автокреслом лежала плоская отвёртка.", "#E6DFD3", 2.4)


func _on_fusebox(_h: Hotspot, used_item: String) -> void:
	if GameState.get_flag("loc3_fuse_fixed"):
		return
	if not GameState.get_flag("loc3_fuse_burnt"):
		SubtitleManager.show_custom("Алексей", "Блок предохранителей. Пока всё работает.", "#E6DFD3", 2.2)
		return
	if used_item == "item_fuse":
		InventoryManager.remove_item("item_fuse")
		InventoryManager.clear_selection()
		GameState.set_flag("loc3_fuse_fixed", true)
		obj_fusebox.apply_state("fixed")
		AudioManager.play_sfx("sfx_card_click.wav")
		AudioManager.play_ambient("amb_car_wipers_fast.ogg", 0.5)
		_wiper_timer.wait_time = 0.52
		SubtitleManager.show_custom("Алексей", "Предохранитель заменён! Дворники ускорились, мы подъезжаем к садику.", "#E6DFD3", 3.0)
	else:
		SubtitleManager.show_custom("Алексей", "Предохранитель сгорел. Нужно вставить запасной из подстаканника.", "#E6DFD3", 2.8)


func _on_handle(_h: Hotspot, _u: String) -> void:
	if not GameState.get_flag("loc3_fuse_fixed"):
		SubtitleManager.show_custom("Алексей", "Сначала нужно разобраться со сгоревшим предохранителем и дворниками.", "#E6DFD3", 2.6)
		return
	if not GameState.get_flag("card_4_found"):
		SubtitleManager.show_custom("Голос", "Сначала назови предмет на приборной панели.", "#DCE8F5", 2.5)
		return
	if not InventoryManager.has_item("item_screwdriver"):
		SubtitleManager.show_custom("Алексей", "Лучше захватить отвёртку из кармана двери — вдруг калитка садика заклинила.", "#E6DFD3", 2.8)
		return
	SceneFlow.transition_to("Mini34_Gate.tscn", Color.BLACK, 0.7)
