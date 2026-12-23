extends Control

@onready var bg: TextureRect = $Background
@onready var btn_start: Button = $CenterUI/BtnStart
@onready var btn_quit: Button = $CenterUI/BtnQuit


func _ready() -> void:
	GlitchManager.reset_effects()
	GlitchManager.set_horror_intensity(0.55)
	AudioManager.play_ambient("amb_street_fog.ogg", 1.0)
	btn_start.pressed.connect(_on_start)
	btn_quit.pressed.connect(func(): get_tree().quit())

	# Gentle atmospheric breathing zoom on the title illustration
	var tw := create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(bg, "scale", Vector2(1.022, 1.022), 7.5)
	tw.tween_property(bg, "scale", Vector2.ONE, 7.5)


func _on_start() -> void:
	AudioManager.play_sfx("sfx_card_click.wav")
	GameState.reset_game()
	SceneFlow.transition_to("res://scenes/locations/Loc1_Street.tscn", Color.BLACK, 0.7)
