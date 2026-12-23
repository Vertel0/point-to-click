extends LocationBase

const CORRECT_ORDER: Array[String] = [
	"item_toy_clock",
	"item_toy_butterfly",
	"item_toy_drum",
	"item_toy_house",
	"item_toy_sticks",
]

const TOY_SPRITES: Dictionary = {
	"item_toy_clock": "res://assets/objects/obj_toy_clock.png",
	"item_toy_butterfly": "res://assets/objects/obj_toy_butterfly.png",
	"item_toy_drum": "res://assets/objects/obj_toy_drum.png",
	"item_toy_house": "res://assets/objects/obj_toy_house.png",
	"item_toy_sticks": "res://assets/objects/obj_toy_sticks.png",
}

@onready var slot_nodes: Array[Hotspot] = [
	$Walls/Wall_N/Slot_1,
	$Walls/Wall_N/Slot_2,
	$Walls/Wall_N/Slot_3,
	$Walls/Wall_N/Slot_4,
	$Walls/Wall_N/Slot_5,
]

@onready var shadow_nodes: Array[TextureRect] = [
	$Walls/Wall_N/Shadow_1,
	$Walls/Wall_N/Shadow_2,
	$Walls/Wall_N/Shadow_3,
	$Walls/Wall_N/Shadow_4,
	$Walls/Wall_N/Shadow_5,
]

@onready var obj_rhyme_note: Hotspot = $Walls/Wall_N/obj_loc2_rhyme_note
@onready var obj_latch_key: Hotspot = $Walls/Wall_N/obj_loc2_latch_key_floor
@onready var btn_back_home: Button = $Walls/Wall_N/BtnBackHome
@onready var input_blocker: ColorRect = $Walls/Wall_N/InputBlocker

var _placed: Array[String] = ["", "", "", "", ""]


func _on_location_ready() -> void:
	_restore_slots_from_flags()

	if GameState.get_flag("loc2_kidsroom_shattered"):
		set_wall_background(0, "res://assets/backgrounds/bg_loc2_kidsroom_solved.png")
		for i in range(5):
			slot_nodes[i].visible = false
			shadow_nodes[i].visible = false
		obj_latch_key.visible = not GameState.get_flag("loc2_latch_key_taken")
	else:
		set_wall_background(0, "res://assets/backgrounds/bg_loc2_kidsroom_floor.png")
		obj_latch_key.visible = false
		_refresh_all_slots()

	for i in range(5):
		var idx := i
		slot_nodes[i].hotspot_activated.connect(func(_h, _u): _on_slot_clicked(idx))

	obj_rhyme_note.hotspot_activated.connect(_on_rhyme_note)
	obj_latch_key.hotspot_activated.connect(_on_latch_key)
	btn_back_home.pressed.connect(_on_back_home)


func _restore_slots_from_flags() -> void:
	for i in range(5):
		_placed[i] = ""
		for toy_id in CORRECT_ORDER:
			if GameState.get_flag("kr_slot_%d_%s" % [i, toy_id]):
				_placed[i] = toy_id
				break


func _save_slot_flag(idx: int, toy_id: String) -> void:
	for tid in CORRECT_ORDER:
		GameState.set_flag("kr_slot_%d_%s" % [idx, tid], tid == toy_id)


func _refresh_all_slots() -> void:
	for i in range(5):
		_refresh_slot(i)


func _refresh_slot(idx: int) -> void:
	var slot := slot_nodes[idx]
	var shadow := shadow_nodes[idx]
	var toy_id := _placed[idx]
	if toy_id.is_empty():
		slot.state_textures = {}
		slot.apply_state("default")
		shadow.visible = false
		shadow.texture = null
	else:
		var tex_path := str(TOY_SPRITES.get(toy_id, ""))
		slot.state_textures = {"default": tex_path}
		slot.apply_state("default")
		if ResourceLoader.exists(tex_path):
			shadow.texture = ResourceLoader.load(tex_path)
			shadow.visible = true


func _on_slot_clicked(idx: int) -> void:
	if GameState.get_flag("loc2_kidsroom_shattered") or input_blocker.visible:
		return

	# Если слот занят — вернуть игрушку обратно в инвентарь
	if not _placed[idx].is_empty():
		var returned := _placed[idx]
		_placed[idx] = ""
		_save_slot_flag(idx, "")
		InventoryManager.add_item(returned)
		AudioManager.play_sfx("sfx_toy_pickup.wav")
		_refresh_slot(idx)
		return

	var selected := InventoryManager.selected_item_id
	if selected.is_empty() or not TOY_SPRITES.has(selected):
		SubtitleManager.show_custom("Алексей", "Сюда нужно поставить одну из игрушек Лизы. Выбери её в инвентаре.", "#E6DFD3", 2.6)
		return

	InventoryManager.remove_item(selected)
	InventoryManager.clear_selection()
	_placed[idx] = selected
	_save_slot_flag(idx, selected)
	AudioManager.play_sfx("sfx_toy_place.wav")
	_refresh_slot(idx)
	var slot_btn := slot_nodes[idx]
	slot_btn.scale = Vector2(0.76, 0.76)
	var pop := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop.tween_property(slot_btn, "scale", Vector2.ONE, 0.22)

	_check_order()


func _check_order() -> void:
	for item_id in _placed:
		if item_id.is_empty():
			return

	if _placed == CORRECT_ORDER:
		_trigger_shatter_reveal()
	else:
		AudioManager.play_sfx("sfx_electrode_beep.wav")
		GlitchManager.trigger_beep_glitch(0.20)
		AudioManager.play_vo("vo_loc2_toy_wrong")


func _trigger_shatter_reveal() -> void:
	input_blocker.visible = true
	GameState.set_flag("loc2_kidsroom_shattered", true)

	# Краткое мигание света и звук падения + разбивания керамического домика
	var flash := ColorRect.new()
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.color = Color(0.95, 0.92, 0.85, 0.0)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Walls/Wall_N.add_child(flash)

	AudioManager.play_sfx("sfx_toy_fall_shatter.wav")
	var wall_node := $Walls/Wall_N
	var shake := create_tween()
	shake.tween_property(wall_node, "position", Vector2(-12, 8), 0.05)
	shake.tween_property(wall_node, "position", Vector2(12, -6), 0.06)
	shake.tween_property(wall_node, "position", Vector2(-8, 4), 0.06)
	shake.tween_property(wall_node, "position", Vector2.ZERO, 0.08)
	var tw := create_tween()
	tw.tween_property(flash, "color:a", 0.55, 0.12)
	tw.tween_property(flash, "color:a", 0.0, 0.15)
	tw.tween_property(flash, "color:a", 0.35, 0.10)
	tw.tween_property(flash, "color:a", 0.0, 0.25)

	await get_tree().create_timer(0.45).timeout
	if not is_inside_tree():
		return

	for i in range(5):
		slot_nodes[i].visible = false
		shadow_nodes[i].visible = false
	set_wall_background(0, "res://assets/backgrounds/bg_loc2_kidsroom_solved.png")

	await get_tree().create_timer(1.8).timeout
	if not is_inside_tree():
		return

	flash.queue_free()
	obj_latch_key.visible = true
	obj_latch_key.scale = Vector2(0.7, 0.7)
	var key_pop := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	key_pop.tween_property(obj_latch_key, "scale", Vector2.ONE, 0.28)
	input_blocker.visible = false
	SubtitleManager.show_custom("Алексей", "Домик разбился... На полу красная краска и какой-то ключ...", "#E6DFD3", 3.0)


func _on_rhyme_note(_h: Hotspot, _u: String) -> void:
	show_image_popup(
		"res://assets/objects/obj_loc2_rhyme_note.png",
		"Считалочка Лизы",
		"«Раз — круглое время, Два — бабочка-руки, Три — барабан, Четыре — домик, Пять — две палочки. Сложи человечка — и тени заговорят!»"
	)


func _on_latch_key(_h: Hotspot, _u: String) -> void:
	if GameState.get_flag("loc2_latch_key_taken"):
		return
	GameState.set_flag("loc2_latch_key_taken", true)
	GameState.set_flag("loc2_kidsroom_solved", true)
	obj_latch_key.visible = false
	InventoryManager.add_item("item_apartment_latch_key")
	AudioManager.play_sfx("sfx_metal_clink.wav")
	AudioManager.play_sfx("sfx_distant_heartbeat.wav")
	AudioManager.play_vo("vo_loc2_alex_outline")


func _on_back_home() -> void:
	if input_blocker.visible:
		return
	AudioManager.play_sfx("sfx_turn_step.wav", -3.0)
	SceneFlow.transition_to("Loc2_Home.tscn", Color.BLACK, 0.5)
