extends Control

@onready var hand_btn: Hotspot = $obj_end_good_hand
@onready var anna_liza: TextureRect = $obj_end_good_anna_liza
@onready var prompt_label: Label = $PromptLabel
@onready var credits_panel: VBoxContainer = $CreditsPanel
@onready var btn_menu: Button = $CreditsPanel/BtnMenu

var _hand_moved: bool = false


func _ready() -> void:
	GameState.current_location_id = "End_Good"
	GlitchManager.set_horror_intensity(0.0)
	GlitchManager.set_left_hemifield(0.0)
	anna_liza.visible = false
	credits_panel.visible = false
	hand_btn.visible = true
	prompt_label.visible = true

	hand_btn.hotspot_activated.connect(_on_hand_clicked)
	btn_menu.pressed.connect(_on_menu)
	AudioManager.play_vo("vo_end_good_doc_01")


func _on_hand_clicked(_h: Hotspot, _u: String) -> void:
	if _hand_moved:
		return
	_hand_moved = true
	hand_btn.apply_state("move")
	prompt_label.visible = false
	AudioManager.play_sfx("sfx_sheets_rustle.wav")

	await get_tree().create_timer(1.4).timeout
	if not is_inside_tree():
		return

	var tw := create_tween()
	tw.tween_property(hand_btn, "modulate:a", 0.0, 0.7)
	await tw.finished
	if not is_inside_tree():
		return
	hand_btn.visible = false

	AudioManager.play_sfx("sfx_ward_door.wav")
	anna_liza.modulate.a = 0.0
	anna_liza.visible = true
	var appear := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	appear.tween_property(anna_liza, "modulate:a", 1.0, 0.85)
	AudioManager.play_vo("vo_end_good_liza_01")
	AudioManager.play_ambient("amb_ending_warm.ogg", 1.2)

	await get_tree().create_timer(3.2).timeout
	if is_inside_tree():
		credits_panel.modulate.a = 0.0
		credits_panel.visible = true
		var ctw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		ctw.tween_property(credits_panel, "modulate:a", 1.0, 0.6)


func _on_menu() -> void:
	GameState.reset_game()
	SceneFlow.transition_to("res://scenes/core/TitleScreen.tscn", Color.BLACK, 0.8)
