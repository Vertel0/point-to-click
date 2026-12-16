extends LocationBase

@onready var obj_car: Hotspot = $Walls/Wall_N/obj_mini45_car
@onready var obj_scrap: Hotspot = $Walls/Wall_S/obj_mini45_scrap

var _scream_triggered: bool = false


func _on_location_ready() -> void:
	set_wall_background(0, "res://assets/backgrounds/bg_mini45_N_wreck.png")
	set_wall_background(2, "res://assets/backgrounds/bg_mini45_S.png")

	AudioManager.play_sfx("sfx_hazard_blink.ogg")
	AudioManager.play_sfx("sfx_steam_hiss.ogg")

	obj_car.hotspot_activated.connect(_on_car_clicked)
	obj_scrap.hotspot_activated.connect(_on_scrap_clicked)


func _on_wall_entered(wall_index: int) -> void:
	if wall_index == 2:
		GameState.set_flag("mini45_looked_back", true)
		hud.set_arrows_modulate(Color.WHITE)
		AudioManager.play_ambient("amb_rain_soft.ogg", 0.4)
	elif wall_index == 0 and GameState.get_flag("mini45_looked_back"):
		set_wall_background(0, "res://assets/backgrounds/bg_mini45_N_clean.png")


func _on_car_clicked(_h: Hotspot, _u: String) -> void:
	if not GameState.get_flag("mini45_looked_back"):
		if not _scream_triggered:
			_scream_triggered = true
			AudioManager.play_vo("vo_mini45_alex_01")
			await get_tree().create_timer(2.5).timeout
			if is_inside_tree() and GameState.current_wall_index == 0 and not GameState.get_flag("mini45_looked_back"):
				AudioManager.play_sfx("sfx_distorted_scream.wav")
				hud.set_arrows_modulate(Color(1.0, 0.25, 0.25, 1.0))
				SubtitleManager.show_custom("Алексей", "Кто-то кричит позади! Нужно обернуться!", "#D96B6B", 2.5)
		else:
			AudioManager.play_vo("vo_mini45_alex_01")
		return

	AudioManager.play_sfx("sfx_car_door_close.wav")
	SceneFlow.transition_to("Loc5_Car2.tscn", Color.BLACK, 0.7)


func _on_scrap_clicked(_h: Hotspot, _u: String) -> void:
	SubtitleManager.show_custom("Алексей", "Мокрый жёлтый уголок бумаги на асфальте... Такой же, как от журавлика.", "#F5C542", 3.0)
