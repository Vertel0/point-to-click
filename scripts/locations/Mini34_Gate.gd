extends LocationBase

@onready var obj_latch: Hotspot = $Walls/Wall_N/obj_mini34_latch
@onready var obj_sign: Hotspot = $Walls/Wall_E/obj_mini34_sign
@onready var obj_list: Hotspot = $Walls/Wall_E/obj_mini34_list
@onready var obj_door: Hotspot = $Walls/Wall_E/obj_mini34_door


func _on_location_ready() -> void:
	set_wall_background(0, "res://assets/backgrounds/bg_mini34_N.png")
	set_wall_background(1, "res://assets/backgrounds/bg_mini34_E.png")

	obj_latch.hotspot_activated.connect(_on_latch)
	obj_sign.hotspot_activated.connect(_on_sign)
	obj_list.hotspot_activated.connect(_on_list)
	obj_door.hotspot_activated.connect(_on_door)


func _on_latch(_h: Hotspot, _u: String) -> void:
	if GameState.get_flag("mini34_latch_open"):
		set_wall(1)
		return
	GameState.set_flag("mini34_latch_open", true)
	obj_latch.apply_state("open")
	obj_latch.required_item = ""
	allowed_walls = [0, 1]
	set_wall(1)


func _on_sign(_h: Hotspot, _u: String) -> void:
	if GameState.get_flag("mini34_aphasia_done"):
		SubtitleManager.show_custom("Алексей", "На табличке написано: «ЗАКРЫТО».", "#E6DFD3", 2.5)
		return
	GameState.set_flag("mini34_aphasia_done", true)
	AudioManager.play_sfx("sfx_aphasia_click.wav")
	GlitchManager.trigger_aphasia(3.5)
	GlitchManager.set_left_hemifield(0.35)
	AudioManager.play_vo("vo_mini34_alex_01")
	await get_tree().create_timer(3.5).timeout
	if is_inside_tree():
		obj_sign.apply_state("closed")


func _on_list(_h: Hotspot, _u: String) -> void:
	show_image_popup(
		"res://assets/objects/obj_mini34_list_zoom.png",
		"Журнал посещений",
		"Запись за сегодня: «Морозова Лиза — забрал папа (19:15)»."
	)


func _on_door(_h: Hotspot, _u: String) -> void:
	GlitchManager.set_left_hemifield(0.0)
	SceneFlow.transition_to("Loc4_Kindergarten.tscn", Color.BLACK, 0.7)
