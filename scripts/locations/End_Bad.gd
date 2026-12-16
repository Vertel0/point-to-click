extends Control

@onready var bg_rect: TextureRect = $WardBackground
@onready var credits_panel: VBoxContainer = $CreditsPanel
@onready var btn_retry: Button = $CreditsPanel/BtnRetry


func _ready() -> void:
	GameState.current_location_id = "End_Bad"
	GlitchManager.set_horror_intensity(0.45)
	GlitchManager.set_paralysis(true)
	credits_panel.visible = false
	btn_retry.pressed.connect(_on_retry)
	_run_bad_ending()


func _set_bg(path: String) -> void:
	if ResourceLoader.exists(path):
		bg_rect.texture = ResourceLoader.load(path)


func _run_bad_ending() -> void:
	AudioManager.play_sfx("sfx_ecg_alarm.wav")
	AudioManager.play_vo("vo_end_bad_doc_01")
	_set_bg("res://assets/backgrounds/bg_end_bad_ward_rain.png")
	await get_tree().create_timer(4.2).timeout
	if not is_inside_tree():
		return

	AudioManager.play_vo("vo_end_bad_doc_02")
	for bg_path in [
		"res://assets/backgrounds/bg_end_bad_ward_snow.png",
		"res://assets/backgrounds/bg_end_bad_ward_spring.png",
		"res://assets/backgrounds/bg_end_bad_ward_autumn.png",
	]:
		await get_tree().create_timer(3.5).timeout
		if not is_inside_tree():
			return
		_set_bg(bg_path)

	await get_tree().create_timer(3.5).timeout
	if not is_inside_tree():
		return

	_set_bg("res://assets/backgrounds/bg_end_bad_ward_liza.png")
	AudioManager.play_sfx("sfx_paper_rustle.wav")
	AudioManager.play_vo("vo_end_bad_liza_01")
	await get_tree().create_timer(4.2).timeout
	if not is_inside_tree():
		return

	GlitchManager.set_paralysis(false)
	credits_panel.visible = true


func _on_retry() -> void:
	GameState.reset_game()
	SceneFlow.transition_to("res://scenes/core/TitleScreen.tscn", Color.BLACK, 0.8)
