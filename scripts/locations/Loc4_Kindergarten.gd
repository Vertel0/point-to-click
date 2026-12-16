extends LocationBase

@onready var obj_liza_locker: Hotspot = $Walls/Wall_N/obj_loc4_liza_locker
@onready var obj_box7: Hotspot = $Walls/Wall_N/obj_box7_crane_box

@onready var obj_card_clock: Hotspot = $Walls/Wall_E/obj_card_clock
@onready var obj_blocks: Hotspot = $Walls/Wall_E/obj_loc4_blocks
@onready var obj_box6: Hotspot = $Walls/Wall_E/obj_box6_craft

@onready var obj_bed_liza: Hotspot = $Walls/Wall_S/obj_loc4_bed_liza
@onready var obj_nightstand: Hotspot = $Walls/Wall_S/obj_loc4_nightstand
@onready var obj_calendar: Hotspot = $Walls/Wall_S/obj_loc4_calendar

@onready var obj_panel: Hotspot = $Walls/Wall_W/obj_loc4_panel
@onready var breaker_box: HBoxContainer = $Walls/Wall_W/BreakerButtons
@onready var obj_exit_lock: Hotspot = $Walls/Wall_W/obj_loc4_exit_lock
@onready var obj_exit_door: Hotspot = $Walls/Wall_W/obj_loc4_exit_door

var _hemifield_triggered: bool = false
var _breakers: Array[bool] = [false, false, false]


func _on_location_ready() -> void:
	set_wall_background(0, "res://assets/backgrounds/bg_loc4_N.png")
	set_wall_background(1, "res://assets/backgrounds/bg_loc4_E.png" if GameState.get_flag("card_5_found") else "res://assets/backgrounds/bg_loc4_E_with_card.png")
	set_wall_background(2, "res://assets/backgrounds/bg_loc4_S.png")
	set_wall_background(3, "res://assets/backgrounds/bg_loc4_W.png")

	obj_box7.visible = GameState.get_flag("loc4_locker_open")
	obj_card_clock.visible = not GameState.get_flag("card_5_found")
	breaker_box.visible = false

	obj_liza_locker.hotspot_activated.connect(_on_liza_locker)
	obj_box7.hotspot_activated.connect(_on_box7)
	obj_card_clock.hotspot_activated.connect(_on_card_clock)
	obj_blocks.hotspot_activated.connect(_on_blocks)
	obj_box6.hotspot_activated.connect(_on_box6)
	obj_bed_liza.hotspot_activated.connect(_on_bed_liza)
	obj_nightstand.hotspot_activated.connect(_on_nightstand)
	obj_calendar.hotspot_activated.connect(_on_calendar)
	obj_panel.hotspot_activated.connect(_on_panel)
	obj_exit_lock.hotspot_activated.connect(_on_exit_lock)
	obj_exit_door.hotspot_activated.connect(_on_exit_door)

	for i in range(3):
		var btn := breaker_box.get_child(i) as Button
		var idx := i
		btn.pressed.connect(func(): _on_breaker_toggle(idx, btn))


func _ensure_hemifield() -> void:
	if not _hemifield_triggered:
		_hemifield_triggered = true
		GlitchManager.set_left_hemifield(0.92)


func _on_wall_entered(wall_index: int) -> void:
	if wall_index != 0:
		_ensure_hemifield()
	if wall_index == 1 and not GameState.get_flag("card_5_found") and not GameState.get_flag("loc4_doc1_played"):
		GameState.set_flag("loc4_doc1_played", true)
		AudioManager.play_vo("vo_loc4_doc_01")


func _on_liza_locker(_h: Hotspot, _u: String) -> void:
	_ensure_hemifield()
	if GameState.get_flag("loc4_locker_open"):
		return
	GameState.set_flag("loc4_locker_open", true)
	obj_liza_locker.apply_state("open")
	obj_liza_locker.required_item = ""
	obj_box7.visible = true
	SubtitleManager.show_custom("Алексей", "Шкафчик Лизы открылся. Внутри лежит жёлтая коробочка с солнышком.", "#F5C542", 2.8)


func _on_box7(_h: Hotspot, _u: String) -> void:
	# Истинная коробка №7 — БЕЗ ПИСКА, тишина, исчезновение левого выпадения на 5 сек
	open_box_hotspot(obj_box7)
	await get_tree().create_timer(5.2).timeout
	if is_inside_tree() and GameState.current_location_id == "Loc4_Kindergarten":
		AudioManager.play_ambient("amb_kindergarten_eerie.ogg", 1.2)
		GlitchManager.set_left_hemifield(0.92)


func _on_card_clock(_h: Hotspot, _u: String) -> void:
	_ensure_hemifield()
	GameState.set_flag("card_5_found", true)
	obj_card_clock.visible = false
	set_wall_background(1, "res://assets/backgrounds/bg_loc4_E.png")
	SubtitleManager.show_custom("Голос", "Часы. Хорошо, держись!", "#DCE8F5", 2.2)


func _on_blocks(_h: Hotspot, _u: String) -> void:
	_ensure_hemifield()
	SubtitleManager.show_custom("Алексей", "На кубиках выложен символ — Солнышко.", "#E6DFD3", 2.5)


func _on_box6(_h: Hotspot, _u: String) -> void:
	_ensure_hemifield()
	open_box_hotspot(obj_box6)


func _on_bed_liza(_h: Hotspot, _u: String) -> void:
	_ensure_hemifield()
	if GameState.get_flag("loc4_bed_looted"):
		return
	GameState.set_flag("loc4_bed_looted", true)
	obj_bed_liza.apply_state("empty")
	InventoryManager.add_item("item_locker_key")
	SubtitleManager.show_custom("Алексей", "На кроватке «Лиза М.» найден мешочек с маленьким ключиком-солнышком.", "#E6DFD3", 2.8)


func _on_nightstand(_h: Hotspot, _u: String) -> void:
	_ensure_hemifield()
	if GameState.get_flag("loc4_nightstand_open"):
		return
	GameState.set_flag("loc4_nightstand_open", true)
	obj_nightstand.apply_state("open")
	InventoryManager.add_item("item_panel_key")
	SubtitleManager.show_custom("Алексей", "В тумбочке воспитателя лежал треугольный ключ от электрощитка.", "#E6DFD3", 2.8)


func _on_calendar(_h: Hotspot, _u: String) -> void:
	_ensure_hemifield()
	show_image_popup(
		"res://assets/objects/obj_loc4_calendar_0604.png",
		"Календарь дежурств",
		"Красным маркером обведена дата: 06.04."
	)


func _on_panel(_h: Hotspot, _u: String) -> void:
	_ensure_hemifield()
	if GameState.get_flag("loc4_power_on"):
		return
	if not GameState.get_flag("loc4_panel_unlocked"):
		GameState.set_flag("loc4_panel_unlocked", true)
		obj_panel.apply_state("off")
		obj_panel.required_item = ""
		breaker_box.visible = true
		SubtitleManager.show_custom("Алексей", "Щиток открыт. Нужно переключить все 3 тумблера.", "#E6DFD3", 2.5)


func _on_breaker_toggle(idx: int, btn: Button) -> void:
	AudioManager.play_sfx("sfx_breaker_clack.wav")
	_breakers[idx] = not _breakers[idx]
	btn.text = "ON" if _breakers[idx] else "OFF"
	if _breakers[0] and _breakers[1] and _breakers[2]:
		GameState.set_flag("loc4_power_on", true)
		obj_panel.apply_state("on")
		obj_exit_lock.apply_state("on")
		breaker_box.visible = false
		SubtitleManager.show_custom("Алексей", "Питание подано — табло кодового замка загорелось.", "#E6DFD3", 2.5)


func _on_exit_lock(_h: Hotspot, _u: String) -> void:
	_ensure_hemifield()
	if GameState.get_flag("loc4_door_unlocked"):
		return
	if not GameState.get_flag("loc4_power_on"):
		SubtitleManager.show_custom("Алексей", "Замок обесточен. Нужно подать питание через электрощиток.", "#E6DFD3", 2.6)
		return
	show_keypad("0604", "Кодовый замок (дата в календаре)", func():
		GameState.set_flag("loc4_door_unlocked", true)
		obj_exit_lock.apply_state("open")
		obj_exit_door.apply_state("open")
		AudioManager.play_sfx("sfx_elec_unlock.wav")
		SubtitleManager.show_custom("Алексей", "Запасной выход открыт!", "#E6DFD3", 2.2)
	)


func _on_exit_door(_h: Hotspot, _u: String) -> void:
	_ensure_hemifield()
	if not GameState.get_flag("loc4_door_unlocked"):
		SubtitleManager.show_custom("Алексей", "Металлическая дверь заперта на электронный кодовый замок.", "#E6DFD3", 2.5)
		return
	if not GameState.get_flag("card_5_found"):
		SubtitleManager.show_custom("Голос", "Подожди! Назови часы в игровой комнате.", "#DCE8F5", 2.6)
		return
	GlitchManager.set_left_hemifield(0.0)
	SceneFlow.transition_to("Mini45_Parking.tscn", Color.BLACK, 0.7)
