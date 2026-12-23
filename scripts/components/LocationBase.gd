class_name LocationBase
extends Control

@export var location_id: String = ""
@export var ambient_file: String = ""
@export var allowed_walls: Array[int] = [0, 1, 2, 3]
@export var horror_intensity: float = 1.0
@export var start_wall: int = 0

@onready var wall_n: Control = $Walls/Wall_N
@onready var wall_e: Control = $Walls/Wall_E
@onready var wall_s: Control = $Walls/Wall_S
@onready var wall_w: Control = $Walls/Wall_W
@onready var hud: CanvasLayer = $HUD
@onready var keypad_popup: Control = $Popups/KeypadPopup
@onready var box_popup: Control = $Popups/BoxInspectPopup

var _walls: Array[Control] = []
var _turn_tween: Tween
var _last_turn_dir: int = 1


func _ready() -> void:
	_walls = [wall_n, wall_e, wall_s, wall_w]
	GameState.current_location_id = location_id
	GlitchManager.set_horror_intensity(horror_intensity)

	if not ambient_file.is_empty():
		AudioManager.play_ambient(ambient_file, 0.7)

	hud.turn_left_pressed.connect(func(): step_wall(-1))
	hud.turn_right_pressed.connect(func(): step_wall(1))
	if hud.has_signal("item_inspect_requested"):
		hud.item_inspect_requested.connect(_on_hud_item_inspect)

	var initial_wall := start_wall
	if not allowed_walls.has(initial_wall) and not allowed_walls.is_empty():
		initial_wall = allowed_walls[0]
	set_wall(initial_wall, true)
	_on_location_ready()


func _on_hud_item_inspect(item_id: String) -> void:
	var info := InventoryManager.get_item_info(item_id)
	if info.is_empty():
		return
	var icon_path := str(info.get("icon", ""))
	var title_text := str(info.get("name", item_id))
	var desc_text := str(info.get("description", ""))
	show_image_popup(icon_path, title_text, desc_text)


func _unhandled_input(event: InputEvent) -> void:
	if keypad_popup.visible or box_popup.visible:
		return
	if event.is_action_pressed("turn_left"):
		step_wall(-1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("turn_right"):
		step_wall(1)
		get_viewport().set_input_as_handled()


func step_wall(delta_dir: int) -> void:
	if allowed_walls.size() <= 1:
		return
	var idx := allowed_walls.find(GameState.current_wall_index)
	if idx == -1:
		idx = 0
	var next_idx := posmod(idx + delta_dir, allowed_walls.size())
	_last_turn_dir = 1 if delta_dir >= 0 else -1
	AudioManager.play_sfx("sfx_turn_step.wav", -3.0)
	set_wall(allowed_walls[next_idx], false)


func set_wall(wall_index: int, silent: bool = false) -> void:
	GameState.current_wall_index = wall_index
	for i in range(_walls.size()):
		if _walls[i]:
			_walls[i].visible = (i == wall_index)
			_walls[i].position = Vector2.ZERO
			_walls[i].modulate = Color.WHITE

	hud.update_wall_badge(wall_index, allowed_walls.size() > 1)

	# Snappy Rusty Lake directional slide + crisp fade-in when turning between walls
	if not silent and wall_index >= 0 and wall_index < _walls.size() and _walls[wall_index]:
		var active_wall := _walls[wall_index]
		if _turn_tween and _turn_tween.is_valid():
			_turn_tween.kill()
		active_wall.position = Vector2(36.0 * _last_turn_dir, 0.0)
		active_wall.modulate = Color(0.82, 0.82, 0.85, 1.0)
		_turn_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_turn_tween.tween_property(active_wall, "position", Vector2.ZERO, 0.14)
		_turn_tween.tween_property(active_wall, "modulate", Color.WHITE, 0.14)

	_on_wall_entered(wall_index)


func animate_pickup(hotspot: Control) -> void:
	if not is_instance_valid(hotspot):
		return
	hotspot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_property(hotspot, "scale", hotspot.scale * 1.18, 0.16)
	tw.tween_property(hotspot, "position:y", hotspot.position.y - 26.0, 0.18)
	tw.tween_property(hotspot, "modulate:a", 0.0, 0.18)
	tw.chain().tween_callback(func():
		if is_instance_valid(hotspot):
			hotspot.visible = false
			hotspot.modulate.a = 1.0
	)


func open_box_hotspot(hotspot: Hotspot) -> void:
	var box_data := GameState.get_box_data(hotspot.box_id)
	if box_data.is_empty():
		return
	hotspot.apply_state("open")

	var sfx_open := str(box_data.get("sfx_open", "sfx_cardboard_open.wav"))
	var flag_name := str(box_data.get("flag", ""))
	if not flag_name.is_empty():
		GameState.set_flag(flag_name, true)

	if bool(box_data.get("is_fake", true)):
		AudioManager.play_sfx(sfx_open)
		GlitchManager.trigger_beep_glitch(0.20)
	else:
		# Коробка №7 (ИСТИНА): БЕЗ писка, БЕЗ глитча, тишина, восстановление зрения, тепло
		AudioManager.fade_out_ambient(0.6)
		AudioManager.play_sfx("sfx_paper_rustle.wav")
		GlitchManager.set_left_hemifield(0.0)
		GlitchManager.trigger_warm_moment(5.0)
		var extra_flag := str(box_data.get("extra_flag", ""))
		if not extra_flag.is_empty():
			GameState.set_flag(extra_flag, true)

	var vo_react := str(box_data.get("vo_reaction", ""))
	if not vo_react.is_empty():
		AudioManager.play_vo(vo_react)

	box_popup.open_box_inspect(box_data)


func show_image_popup(tex_path: String, title_text: String, caption_text: String) -> void:
	box_popup.open_image_inspect(tex_path, title_text, caption_text)


func show_keypad(code: String, title_text: String, on_success: Callable) -> void:
	keypad_popup.open_keypad(code, title_text, on_success)


func set_wall_background(wall_index: int, tex_path: String) -> void:
	if wall_index < 0 or wall_index >= _walls.size():
		return
	var bg := _walls[wall_index].get_node_or_null("Background") as TextureRect
	if bg and ResourceLoader.exists(tex_path):
		bg.texture = ResourceLoader.load(tex_path)


func _on_location_ready() -> void:
	pass


func _on_wall_entered(_wall_index: int) -> void:
	pass
