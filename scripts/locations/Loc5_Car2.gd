extends LocationBase

@onready var obj_headlights: TextureRect = $Walls/Wall_N/obj_loc5_headlights
@onready var obj_mirror: Hotspot = $Walls/Wall_N/obj_loc5_mirror
@onready var obj_wheel: Hotspot = $Walls/Wall_N/obj_loc5_wheel
@onready var steer_prompt: Label = $Walls/Wall_N/SteerPrompt

@onready var obj_liza: Hotspot = $Walls/Wall_E/obj_loc5_liza
@onready var obj_card_house: Hotspot = $Walls/Wall_E/obj_card_house
@onready var obj_box8: Hotspot = $Walls/Wall_E/obj_box8_giftbox

var _climax_started: bool = false
var _crash_triggered: bool = false


func _on_location_ready() -> void:
	set_wall_background(0, "res://assets/backgrounds/bg_loc5_N.png")
	set_wall_background(1, "res://assets/backgrounds/bg_loc5_E.png")
	set_wall_background(2, "res://assets/backgrounds/bg_loc5_S.png")
	set_wall_background(3, "res://assets/backgrounds/bg_loc5_W.png")

	obj_headlights.visible = false
	steer_prompt.visible = false
	obj_card_house.visible = GameState.get_flag("loc5_talked_liza") and not GameState.get_flag("card_6_found")

	obj_liza.hotspot_activated.connect(_on_liza)
	obj_card_house.hotspot_activated.connect(_on_card_house)
	obj_box8.hotspot_activated.connect(func(_h, _u): open_box_hotspot(obj_box8))
	obj_mirror.hotspot_activated.connect(_on_mirror)
	obj_wheel.hotspot_activated.connect(_on_wheel)


func _on_liza(_h: Hotspot, _u: String) -> void:
	AudioManager.play_vo("vo_loc5_liza_01")
	if not GameState.get_flag("loc5_talked_liza"):
		GameState.set_flag("loc5_talked_liza", true)
		await get_tree().create_timer(3.0).timeout
		if is_inside_tree() and not GameState.get_flag("card_6_found"):
			obj_card_house.visible = true
			AudioManager.play_vo("vo_loc5_doc_01")


func _on_card_house(_h: Hotspot, _u: String) -> void:
	GameState.set_flag("card_6_found", true)
	obj_card_house.visible = false
	SubtitleManager.show_custom("Голос", "Домик... Всё, больше карточек нет. Смотри на дорогу!", "#DCE8F5", 2.8)


func _on_mirror(_h: Hotspot, _u: String) -> void:
	if _climax_started:
		return
	if not GameState.get_flag("card_6_found"):
		SubtitleManager.show_custom("Алексей", "Зеркало сбилось... Сначала поговорю с Лизой в салоне.", "#E6DFD3", 2.5)
		return

	_climax_started = true
	obj_headlights.visible = true
	steer_prompt.visible = true
	AudioManager.play_sfx("sfx_brakes_screech.wav")
	await get_tree().create_timer(3.0).timeout
	if is_inside_tree() and not _crash_triggered:
		_trigger_crash()


func _on_wheel(_h: Hotspot, _u: String) -> void:
	if not _climax_started:
		SubtitleManager.show_custom("Алексей", "Едем домой сквозь ливень...", "#E6DFD3", 2.0)
		return
	if not _crash_triggered:
		_trigger_crash()


func _trigger_crash() -> void:
	if _crash_triggered:
		return
	_crash_triggered = true
	steer_prompt.visible = false
	var tw := create_tween()
	tw.tween_property(obj_wheel, "rotation_degrees", 45.0, 0.25)
	AudioManager.fade_out_ambient(0.3)
	AudioManager.play_sfx("sfx_car_crash.wav")
	await get_tree().create_timer(0.35).timeout
	if is_inside_tree():
		SceneFlow.transition_to("Loc6_OperatingRoom.tscn", Color.WHITE, 1.2)
