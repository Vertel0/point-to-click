extends LocationBase

@onready var obj_umbrella: Hotspot = $Walls/Wall_N/obj_mini23_umbrella
@onready var obj_juice: Hotspot = $Walls/Wall_N/obj_mini23_juice
@onready var obj_window: Hotspot = $Walls/Wall_E/obj_mini23_window
@onready var obj_door: Hotspot = $Walls/Wall_E/obj_mini23_door


func _on_location_ready() -> void:
	set_wall_background(0, "res://assets/backgrounds/bg_mini23_N.png")
	set_wall_background(1, "res://assets/backgrounds/bg_mini23_E.png")

	obj_umbrella.hotspot_activated.connect(_on_trigger_beep_rule)
	obj_juice.hotspot_activated.connect(_on_trigger_beep_rule)
	obj_window.hotspot_activated.connect(_on_window)
	obj_door.hotspot_activated.connect(_on_door)


func _on_trigger_beep_rule(_h: Hotspot, _u: String) -> void:
	if GameState.get_flag("learned_beep_rule"):
		return
	GameState.set_flag("learned_beep_rule", true)
	GlitchManager.trigger_beep_glitch(0.35)
	obj_umbrella.apply_state("scary")
	obj_juice.apply_state("scary")
	obj_window.apply_state("scary")
	AudioManager.play_vo("vo_mini23_alex_01")


func _on_window(_h: Hotspot, _u: String) -> void:
	if GameState.get_flag("mini23_window_wiped"):
		return
	GameState.set_flag("mini23_window_wiped", true)
	SubtitleManager.show_custom("Алексей", "Протёр запотевшее стекло. На нём видна наклейка «Ребёнок в машине».", "#E6DFD3", 3.0)


func _on_door(_h: Hotspot, _u: String) -> void:
	AudioManager.play_sfx("sfx_car_door_close.wav")
	SceneFlow.transition_to("Loc3_Car1.tscn", Color.BLACK, 0.7)
