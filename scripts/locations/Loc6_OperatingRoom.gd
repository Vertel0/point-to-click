extends Control

@onready var back_frame: TextureRect = $BackFrame
@onready var front_frame: TextureRect = $FrontFrame
@onready var choice_panel: PanelContainer = $ChoicePanel
@onready var choice_grid: GridContainer = $ChoicePanel/VBox/ChoiceGrid

var _zoom_tween: Tween

const OR_SEQUENCE: Array[Dictionary] = [
	# Фаза 1: Пробуждение под операционной лампой (01–03)
	{"path": "res://assets/cutscenes/02_operating_room/cs2_or_01.jpg", "dur": 2.2},
	{"path": "res://assets/cutscenes/02_operating_room/cs2_or_02.jpg", "dur": 2.0},
	{"path": "res://assets/cutscenes/02_operating_room/cs2_or_03.jpg", "dur": 2.0},
	# Фаза 2: 6 карточек Бостонского теста (04–06)
	{"path": "res://assets/cutscenes/02_operating_room/cs2_or_04.jpg", "dur": 2.4, "sfx": "sfx_cards_stack.wav", "vo": "vo_loc6_assist_01"},
	{"path": "res://assets/cutscenes/02_operating_room/cs2_or_05.jpg", "dur": 2.2},
	{"path": "res://assets/cutscenes/02_operating_room/cs2_or_06.jpg", "dur": 2.2},
	# Фаза 3: Мониторы, ИВЛ и коагулятор (07–09)
	{"path": "res://assets/cutscenes/02_operating_room/cs2_or_07.jpg", "dur": 2.4, "sfx": "sfx_coagulator_buzz.wav", "vo": "vo_loc6_assist_02"},
	{"path": "res://assets/cutscenes/02_operating_room/cs2_or_08.jpg", "dur": 2.2},
	{"path": "res://assets/cutscenes/02_operating_room/cs2_or_09.jpg", "dur": 2.0},
	# Фаза 4: Кортикальный электрод, писк и выпадение левого поля зрения (10–12)
	{"path": "res://assets/cutscenes/02_operating_room/cs2_or_10.jpg", "dur": 2.2, "beep": true, "hemi": 0.95, "vo": "vo_loc6_doc_01"},
	{"path": "res://assets/cutscenes/02_operating_room/cs2_or_11.jpg", "dur": 2.0, "hemi": 0.0},
	{"path": "res://assets/cutscenes/02_operating_room/cs2_or_12.jpg", "dur": 2.0},
	# Фаза 5: Медсестра приносит новости о Лизе (13–14)
	{"path": "res://assets/cutscenes/02_operating_room/cs2_or_13.jpg", "dur": 2.6, "sfx": "sfx_or_door.wav", "vo": "vo_loc6_nurse_01"},
	{"path": "res://assets/cutscenes/02_operating_room/cs2_or_14.jpg", "dur": 2.4},
	# Фаза 6: Доктор Орлов и финальный тест памяти (15–16)
	{"path": "res://assets/cutscenes/02_operating_room/cs2_or_15.jpg", "dur": 2.4, "vo": "vo_loc6_doc_02"},
	{"path": "res://assets/cutscenes/02_operating_room/cs2_or_16.jpg", "dur": 2.5},
]


func _ready() -> void:
	GameState.current_location_id = "Loc6_OperatingRoom"
	GlitchManager.set_horror_intensity(0.0)
	GlitchManager.set_left_hemifield(0.0)
	choice_panel.visible = false
	AudioManager.play_ambient("amb_or_ventilator_ecg.ogg", 1.0)
	_build_choice_grid()
	_run_stop_motion_sequence()


func _show_frame(tex_path: String, duration_sec: float) -> void:
	if not ResourceLoader.exists(tex_path):
		return
	var tex := ResourceLoader.load(tex_path) as Texture2D
	if front_frame.texture != null:
		back_frame.texture = front_frame.texture
		back_frame.scale = front_frame.scale
		back_frame.modulate.a = 1.0
	front_frame.texture = tex
	front_frame.scale = Vector2(1.0, 1.0)
	front_frame.modulate.a = 0.0

	var fade_tw := create_tween()
	fade_tw.tween_property(front_frame, "modulate:a", 1.0, 0.45)

	if _zoom_tween and _zoom_tween.is_valid():
		_zoom_tween.kill()
	_zoom_tween = create_tween()
	_zoom_tween.tween_property(front_frame, "scale", Vector2(1.025, 1.025), max(1.0, duration_sec))


func _run_stop_motion_sequence() -> void:
	for step in OR_SEQUENCE:
		if not is_inside_tree():
			return
		var path := str(step.get("path", ""))
		var dur := float(step.get("dur", 2.2))
		_show_frame(path, dur)

		if bool(step.get("beep", false)):
			GlitchManager.trigger_beep_glitch(0.25)
		if step.has("hemi"):
			GlitchManager.set_left_hemifield(float(step.get("hemi", 0.0)))
		var sfx := str(step.get("sfx", ""))
		if not sfx.is_empty():
			AudioManager.play_sfx(sfx)
		var vo := str(step.get("vo", ""))
		if not vo.is_empty():
			AudioManager.play_vo(vo)

		await get_tree().create_timer(dur).timeout

	if is_inside_tree():
		GlitchManager.set_left_hemifield(0.0)
		choice_panel.modulate.a = 0.0
		choice_panel.visible = true
		var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(choice_panel, "modulate:a", 1.0, 0.35)


func _build_choice_grid() -> void:
	for c in choice_grid.get_children():
		c.queue_free()

	var all_boxes := GameState.get_all_boxes()
	for i in range(1, 9):
		var box_id := "box_%d" % i
		var data: Dictionary = all_boxes.get(box_id, {})
		var label_text := str(data.get("grid_label", box_id))
		var icon_path := str(data.get("popup_sprite", ""))

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(310, 140)
		btn.text = "%d. %s" % [i, label_text]
		btn.add_theme_font_size_override("font_size", 19)
		btn.add_theme_constant_override("icon_max_width", 96)
		btn.add_theme_color_override("font_color", Color(0.92, 0.95, 0.98, 1.0))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.11, 0.125, 0.155, 0.96)
		sb.set_corner_radius_all(3)
		sb.set_border_width_all(2)
		sb.border_color = Color(0.88, 0.84, 0.74, 0.72)
		btn.add_theme_stylebox_override("normal", sb)
		var sb_hover := sb.duplicate() as StyleBoxFlat
		sb_hover.bg_color = Color(0.24, 0.21, 0.14, 1.0)
		sb_hover.border_color = Color(0.98, 0.82, 0.36, 1.0)
		btn.add_theme_stylebox_override("hover", sb_hover)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if ResourceLoader.exists(icon_path):
			btn.icon = ResourceLoader.load(icon_path)
			btn.expand_icon = true

		var chosen_id := box_id
		btn.pressed.connect(func(): _on_choice_selected(chosen_id))
		choice_grid.add_child(btn)


func _on_choice_selected(box_id: String) -> void:
	choice_panel.visible = false
	if box_id == "box_7":
		AudioManager.play_sfx("sfx_paper_rustle.wav")
		SceneFlow.transition_to("End_Good.tscn", Color.WHITE, 1.0)
	else:
		GlitchManager.trigger_beep_glitch(0.25)
		SceneFlow.transition_to("End_Bad.tscn", Color.BLACK, 1.0)
