extends Control

@onready var btn_start: Button = $CenterUI/BtnStart
@onready var btn_quit: Button = $CenterUI/BtnQuit


func _ready() -> void:
	GlitchManager.reset_effects()
	GlitchManager.set_horror_intensity(0.65)
	AudioManager.play_ambient("amb_street_fog.ogg", 1.0)
	btn_start.pressed.connect(_on_start)
	btn_quit.pressed.connect(func(): get_tree().quit())


func _on_start() -> void:
	AudioManager.play_sfx("sfx_card_click.wav")
	GameState.reset_game()
	SceneFlow.transition_to("res://scenes/locations/Loc1_Street.tscn", Color.BLACK, 0.8)
