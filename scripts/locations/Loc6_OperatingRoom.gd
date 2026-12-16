extends Control

@onready var back_frame: TextureRect = $BackFrame
@onready var front_frame: TextureRect = $FrontFrame
@onready var choice_panel: PanelContainer = $ChoicePanel
@onready var choice_grid: GridContainer = $ChoicePanel/VBox/ChoiceGrid

var _zoom_tween: Tween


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
	fade_tw.tween_property(front_frame, "modulate:a", 1.0, 0.5)

	if _zoom_tween and _zoom_tween.is_valid():
		_zoom_tween.kill()
	_zoom_tween = create_tween()
	_zoom_tween.tween_property(front_frame, "scale", Vector2(1.03, 1.03), max(1.0, duration_sec))


func _run_stop_motion_sequence() -> void:
	# Кадр 1 (0-4с)
	_show_frame("res://assets/backgrounds/bg_loc6_frame1_lamp.png", 4.0)
	await get_tree().create_timer(4.0).timeout
	if not is_inside_tree():
		return

	# Кадр 2 (4-9с) - 6 карточек
	_show_frame("res://assets/backgrounds/bg_loc6_frame2_cards.png", 5.0)
	AudioManager.play_sfx("sfx_cards_stack.wav")
	AudioManager.play_vo("vo_loc6_assist_01")
	await get_tree().create_timer(5.0).timeout
	if not is_inside_tree():
		return

	# Кадр 3 (9-14с) - мониторы, ИВЛ, коагулятор
	_show_frame("res://assets/backgrounds/bg_loc6_frame3_monitors.png", 5.0)
	AudioManager.play_sfx("sfx_coagulator_buzz.wav")
	AudioManager.play_vo("vo_loc6_assist_02")
	await get_tree().create_timer(5.0).timeout
	if not is_inside_tree():
		return

	# Кадр 4 (14-19с) - электрод, писк, выпадение левого поля на 1.8с
	_show_frame("res://assets/backgrounds/bg_loc6_frame4_electrode.png", 5.0)
	GlitchManager.trigger_beep_glitch(0.25)
	GlitchManager.set_left_hemifield(0.95)
	AudioManager.play_vo("vo_loc6_doc_01")
	await get_tree().create_timer(1.8).timeout
	if not is_inside_tree():
		return
	GlitchManager.set_left_hemifield(0.0)
	await get_tree().create_timer(3.2).timeout
	if not is_inside_tree():
		return

	# Кадр 5 (19-24с) - медсестра сообщает о Лизе
	_show_frame("res://assets/backgrounds/bg_loc6_frame5_nurse.png", 5.0)
	AudioManager.play_sfx("sfx_or_door.wav")
	AudioManager.play_vo("vo_loc6_nurse_01")
	await get_tree().create_timer(5.0).timeout
	if not is_inside_tree():
		return

	# Кадр 6 (24-30с) - доктор Орлов + сетка 2x4 выбора памяти
	_show_frame("res://assets/backgrounds/bg_loc6_frame6_orlov.png", 6.0)
	AudioManager.play_vo("vo_loc6_doc_02")
	await get_tree().create_timer(2.5).timeout
	if is_inside_tree():
		choice_panel.visible = true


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
		sb.bg_color = Color(0.14, 0.18, 0.24, 0.96)
		sb.set_corner_radius_all(8)
		sb.set_border_width_all(2)
		sb.border_color = Color(0.32, 0.44, 0.56, 0.9)
		btn.add_theme_stylebox_override("normal", sb)
		var sb_hover := sb.duplicate() as StyleBoxFlat
		sb_hover.bg_color = Color(0.20, 0.27, 0.36, 1.0)
		sb_hover.border_color = Color(0.96, 0.77, 0.26, 1.0)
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
