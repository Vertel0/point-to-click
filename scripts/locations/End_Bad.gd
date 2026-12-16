extends Control

@onready var bg_rect: TextureRect = $WardBackground
@onready var credits_panel: VBoxContainer = $CreditsPanel
@onready var btn_retry: Button = $CreditsPanel/BtnRetry

var _front_frame: TextureRect

const BAD_END_SEQUENCE: Array[Dictionary] = [
	{"path": "res://assets/cutscenes/03_bad_ending/cs3_bad_01.jpg", "dur": 2.0, "sfx": "sfx_ecg_alarm.wav", "vo": "vo_end_bad_doc_01"},
	{"path": "res://assets/cutscenes/03_bad_ending/cs3_bad_02.jpg", "dur": 2.0},
	{"path": "res://assets/cutscenes/03_bad_ending/cs3_bad_03.jpg", "dur": 1.8},
	{"path": "res://assets/cutscenes/03_bad_ending/cs3_bad_04.jpg", "dur": 2.0, "vo": "vo_end_bad_doc_02"},
	{"path": "res://assets/cutscenes/03_bad_ending/cs3_bad_05.jpg", "dur": 1.8},
	{"path": "res://assets/cutscenes/03_bad_ending/cs3_bad_06.jpg", "dur": 1.8},
	{"path": "res://assets/cutscenes/03_bad_ending/cs3_bad_07.jpg", "dur": 1.8},
	{"path": "res://assets/cutscenes/03_bad_ending/cs3_bad_08.jpg", "dur": 1.8},
	{"path": "res://assets/cutscenes/03_bad_ending/cs3_bad_09.jpg", "dur": 1.8},
	{"path": "res://assets/cutscenes/03_bad_ending/cs3_bad_10.jpg", "dur": 1.8},
	{"path": "res://assets/cutscenes/03_bad_ending/cs3_bad_11.jpg", "dur": 1.8},
	{"path": "res://assets/cutscenes/03_bad_ending/cs3_bad_12.jpg", "dur": 2.0, "sfx": "sfx_paper_rustle.wav"},
	{"path": "res://assets/cutscenes/03_bad_ending/cs3_bad_13.jpg", "dur": 2.2, "vo": "vo_end_bad_liza_01"},
	{"path": "res://assets/cutscenes/03_bad_ending/cs3_bad_14.jpg", "dur": 2.2},
	{"path": "res://assets/cutscenes/03_bad_ending/cs3_bad_15.jpg", "dur": 2.6},
]


func _ready() -> void:
	GameState.current_location_id = "End_Bad"
	GlitchManager.set_horror_intensity(0.45)
	GlitchManager.set_paralysis(true)
	credits_panel.visible = false
	btn_retry.pressed.connect(_on_retry)

	_front_frame = TextureRect.new()
	_front_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	_front_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_front_frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_front_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_front_frame)
	move_child(_front_frame, bg_rect.get_index() + 1)

	_run_bad_ending()


func _show_frame(path: String) -> void:
	if not ResourceLoader.exists(path):
		return
	var tex := ResourceLoader.load(path) as Texture2D
	if _front_frame.texture != null:
		bg_rect.texture = _front_frame.texture
	_front_frame.texture = tex
	_front_frame.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_front_frame, "modulate:a", 1.0, 0.55)


func _run_bad_ending() -> void:
	for step in BAD_END_SEQUENCE:
		if not is_inside_tree():
			return
		var path := str(step.get("path", ""))
		var dur := float(step.get("dur", 1.8))
		_show_frame(path)

		var sfx := str(step.get("sfx", ""))
		if not sfx.is_empty():
			AudioManager.play_sfx(sfx)
		var vo := str(step.get("vo", ""))
		if not vo.is_empty():
			AudioManager.play_vo(vo)

		await get_tree().create_timer(dur).timeout

	if is_inside_tree():
		GlitchManager.set_paralysis(false)
		credits_panel.visible = true


func _on_retry() -> void:
	GameState.reset_game()
	SceneFlow.transition_to("res://scenes/core/TitleScreen.tscn", Color.BLACK, 0.8)
