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

const CUTSCENE_CAR_FRAMES: Array[Dictionary] = [
	{"path": "res://assets/cutscenes/01_car_with_liza/cs1_car_01.jpg", "dur": 1.6, "sfx": ""},
	{"path": "res://assets/cutscenes/01_car_with_liza/cs1_car_02.jpg", "dur": 1.6, "sfx": ""},
	{"path": "res://assets/cutscenes/01_car_with_liza/cs1_car_03.jpg", "dur": 1.6, "sfx": ""},
	{"path": "res://assets/cutscenes/01_car_with_liza/cs1_car_04.jpg", "dur": 1.6, "sfx": ""},
	{"path": "res://assets/cutscenes/01_car_with_liza/cs1_car_05.jpg", "dur": 1.5, "sfx": ""},
	{"path": "res://assets/cutscenes/01_car_with_liza/cs1_car_06.jpg", "dur": 1.5, "sfx": ""},
	{"path": "res://assets/cutscenes/01_car_with_liza/cs1_car_07.jpg", "dur": 1.4, "sfx": ""},
	{"path": "res://assets/cutscenes/01_car_with_liza/cs1_car_08.jpg", "dur": 1.4, "sfx": ""},
	{"path": "res://assets/cutscenes/01_car_with_liza/cs1_car_09.jpg", "dur": 1.3, "sfx": ""},
	{"path": "res://assets/cutscenes/01_car_with_liza/cs1_car_10.jpg", "dur": 1.2, "sfx": "sfx_brakes_screech.wav"},
	{"path": "res://assets/cutscenes/01_car_with_liza/cs1_car_11.jpg", "dur": 1.0, "sfx": ""},
	{"path": "res://assets/cutscenes/01_car_with_liza/cs1_car_12.jpg", "dur": 0.9, "sfx": ""},
	{"path": "res://assets/cutscenes/01_car_with_liza/cs1_car_13.jpg", "dur": 0.8, "sfx": "sfx_car_crash.wav"},
	{"path": "res://assets/cutscenes/01_car_with_liza/cs1_car_14.jpg", "dur": 1.1, "sfx": ""},
	{"path": "res://assets/cutscenes/01_car_with_liza/cs1_car_15.jpg", "dur": 1.5, "sfx": ""},
]


func _on_location_ready() -> void:
	set_wall_background(0, "res://assets/backgrounds/bg_loc5_N.png")
	set_wall_background(2, "res://assets/backgrounds/bg_loc5_S.png")
	set_wall_background(3, "res://assets/backgrounds/bg_loc5_W.png")
	_update_wall_e_background()

	obj_headlights.visible = false
	steer_prompt.visible = false

	obj_liza.hotspot_activated.connect(_on_liza)
	obj_card_house.hotspot_activated.connect(_on_card_house)
	obj_box8.hotspot_activated.connect(func(_h, _u): open_box_hotspot(obj_box8))
	obj_mirror.hotspot_activated.connect(_on_mirror)
	obj_wheel.hotspot_activated.connect(_on_wheel)

	# Gentle Rusty Lake breathing animation for Liza
	var breathe := create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	breathe.tween_property(obj_liza, "scale", Vector2(1.0, 1.014), 2.4)
	breathe.tween_property(obj_liza, "scale", Vector2.ONE, 2.4)


func _update_wall_e_background() -> void:
	var show_card := GameState.get_flag("loc5_talked_liza") and not GameState.get_flag("card_6_found")
	if show_card and ResourceLoader.exists("res://assets/backgrounds/bg_loc5_E_with_card.png"):
		set_wall_background(1, "res://assets/backgrounds/bg_loc5_E_with_card.png")
	else:
		set_wall_background(1, "res://assets/backgrounds/bg_loc5_E.png")
	obj_card_house.visible = show_card


func _on_liza(_h: Hotspot, _u: String) -> void:
	AudioManager.play_vo("vo_loc5_liza_01")
	if not GameState.get_flag("loc5_talked_liza"):
		GameState.set_flag("loc5_talked_liza", true)
		await get_tree().create_timer(3.0).timeout
		if is_inside_tree() and not GameState.get_flag("card_6_found"):
			_update_wall_e_background()
			AudioManager.play_vo("vo_loc5_doc_01")


func _on_card_house(_h: Hotspot, _u: String) -> void:
	GameState.set_flag("card_6_found", true)
	_update_wall_e_background()
	SubtitleManager.show_custom("Голос", "Домик... Всё, больше карточек нет. Смотри на дорогу!", "#DCE8F5", 2.8)


func _on_mirror(_h: Hotspot, _u: String) -> void:
	if _climax_started:
		return
	if not GameState.get_flag("card_6_found"):
		SubtitleManager.show_custom("Алексей", "Зеркало сбилось... Сначала поговорю с Лизой в салоне.", "#E6DFD3", 2.5)
		return

	_climax_started = true
	obj_headlights.visible = true
	obj_headlights.modulate.a = 0.0
	var hl_tw := create_tween()
	hl_tw.tween_property(obj_headlights, "modulate:a", 0.88, 0.35)
	steer_prompt.visible = true
	var pulse := create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pulse.tween_property(steer_prompt, "scale", Vector2(1.06, 1.06), 0.28)
	pulse.tween_property(steer_prompt, "scale", Vector2.ONE, 0.28)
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
	await get_tree().create_timer(0.30).timeout
	if not is_inside_tree():
		return
	await _play_car_cutscene()
	if is_inside_tree():
		SceneFlow.transition_to("Loc6_OperatingRoom.tscn", Color.WHITE, 1.2)


func _play_car_cutscene() -> void:
	hud.visible = false
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)

	var bg_black := ColorRect.new()
	bg_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_black.color = Color.BLACK
	layer.add_child(bg_black)

	var back_frame := TextureRect.new()
	back_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	back_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back_frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	back_frame.pivot_offset = Vector2(960, 540)
	layer.add_child(back_frame)

	var front_frame := TextureRect.new()
	front_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	front_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	front_frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	front_frame.pivot_offset = Vector2(960, 540)
	layer.add_child(front_frame)

	for i in range(CUTSCENE_CAR_FRAMES.size()):
		if not is_inside_tree():
			return
		var entry: Dictionary = CUTSCENE_CAR_FRAMES[i]
		var path := str(entry.get("path", ""))
		var dur := float(entry.get("dur", 1.4))
		var sfx := str(entry.get("sfx", ""))

		if i == 12:
			AudioManager.fade_out_ambient(0.3)
		if not sfx.is_empty():
			AudioManager.play_sfx(sfx)

		if ResourceLoader.exists(path):
			var tex := ResourceLoader.load(path) as Texture2D
			if front_frame.texture != null:
				back_frame.texture = front_frame.texture
				back_frame.scale = front_frame.scale
				back_frame.modulate.a = 1.0
			front_frame.texture = tex
			front_frame.scale = Vector2.ONE
			front_frame.modulate.a = 0.0
			var fade_tw := create_tween().set_parallel(true)
			fade_tw.tween_property(front_frame, "modulate:a", 1.0, minf(0.35, dur * 0.4))
			fade_tw.tween_property(front_frame, "scale", Vector2(1.025, 1.025), dur)

		await get_tree().create_timer(dur).timeout
