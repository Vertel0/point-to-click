extends Node

const SHOTS_DIR := "C:/Users/Professional/.gemini/antigravity/brain/bcae90eb-1c7b-450e-850a-8028b09926e6/scratch/shots"
var _shot_idx: int = 0


func _ready() -> void:
	call_deferred("_detach_and_run")


func _detach_and_run() -> void:
	var root := get_tree().root
	get_parent().remove_child(self)
	root.add_child(self)
	_run()


func _shot(label: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img != null:
		img.resize(960, 540, Image.INTERPOLATE_BILINEAR)
		_shot_idx += 1
		var path := "%s/%03d_%s.png" % [SHOTS_DIR, _shot_idx, label]
		img.save_png(path)
		print("SHOT: ", path)


func _move_to_node(ctrl: Control) -> Vector2:
	var rect := ctrl.get_global_rect()
	var center := rect.position + rect.size * 0.5
	var xform := get_viewport().get_screen_transform()
	var win_pos := xform * center
	var ev := InputEventMouseMotion.new()
	ev.position = win_pos
	ev.global_position = win_pos
	Input.parse_input_event(ev)
	get_viewport().warp_mouse(center)
	await get_tree().process_frame
	await get_tree().process_frame
	return win_pos


func _click_node(ctrl: Control, label_for_shot: String = "") -> void:
	var win_pos := await _move_to_node(ctrl)
	if not label_for_shot.is_empty():
		await _shot(label_for_shot)
	for pressed_state in [true, false]:
		var btn := InputEventMouseButton.new()
		btn.button_index = MOUSE_BUTTON_LEFT
		btn.pressed = pressed_state
		btn.position = win_pos
		btn.global_position = win_pos
		Input.parse_input_event(btn)
		await get_tree().process_frame
	await get_tree().create_timer(0.12).timeout


func _wait_scene(scene_name: String, max_sec: float = 8.0) -> Node:
	var t := 0.0
	while t < max_sec:
		var cur := get_tree().current_scene
		if cur != null and cur.name == scene_name:
			await get_tree().create_timer(0.45).timeout
			return cur
		await get_tree().create_timer(0.1).timeout
		t += 0.1
	print("ERR_TIMEOUT_SCENE: ", scene_name)
	return null


func _enter_keypad_real(loc: Node, code: String) -> void:
	var grid: GridContainer = loc.get_node("Popups/KeypadPopup/Panel/KeypadGrid")
	for i in range(code.length()):
		var ch := code.substr(i, 1)
		for b in grid.get_children():
			if b is Button and b.text == ch:
				await _click_node(b)
				break
	for b in grid.get_children():
		if b is Button and b.text == "OK":
			await _click_node(b)
			break


func _close_popup_real(loc: Node) -> void:
	var btn: Button = loc.get_node("Popups/BoxInspectPopup/Panel/BtnClose")
	if loc.get_node("Popups/BoxInspectPopup").visible:
		await _click_node(btn)


func _select_inv_slot(loc: Node, item_id: String) -> void:
	var idx := InventoryManager.items.find(item_id)
	if idx >= 0:
		var slots := loc.get_node("HUD/InventoryBar/SlotsContainer")
		await _click_node(slots.get_child(idx))


func _run() -> void:
	get_tree().change_scene_to_file("res://scenes/core/TitleScreen.tscn")
	var title := await _wait_scene("TitleScreen")
	await _shot("title")
	await _click_node(title.get_node("CenterUI/BtnStart"))

	# Loc1_Street
	var loc1 := await _wait_scene("Loc1_Street")
	await _shot("loc1_N_idle")
	await _click_node(loc1.get_node("Walls/Wall_N/obj_loc1_signpost"), "loc1_N_hover_signpost")
	loc1.set_wall(1)
	await _shot("loc1_E_idle")
	await _click_node(loc1.get_node("Walls/Wall_E/obj_card_table"), "loc1_E_hover_card_table")
	await _click_node(loc1.get_node("Walls/Wall_E/obj_loc1_wire"), "loc1_E_hover_wire")
	loc1.set_wall(2)
	await _shot("loc1_S_idle")
	await _click_node(loc1.get_node("Walls/Wall_S/obj_card_ball"), "loc1_S_hover_card_ball")
	await _click_node(loc1.get_node("Walls/Wall_S/obj_loc1_board"), "loc1_S_hover_board")
	await _shot("loc1_S_board_popup")
	await _close_popup_real(loc1)
	loc1.set_wall(3)
	await _shot("loc1_W_idle")
	await _click_node(loc1.get_node("Walls/Wall_W/obj_box1_street"), "loc1_W_hover_box1")
	await _shot("loc1_W_box1_popup")
	await _close_popup_real(loc1)
	await _click_node(loc1.get_node("Walls/Wall_W/obj_loc1_sign_arrow"), "loc1_W_hover_arrow")
	await _select_inv_slot(loc1, "item_wire")
	await _click_node(loc1.get_node("Walls/Wall_W/obj_loc1_drain"), "loc1_W_hover_drain")
	loc1.set_wall(2)
	await _select_inv_slot(loc1, "item_coin")
	await _click_node(loc1.get_node("Walls/Wall_S/obj_loc1_payphone"), "loc1_S_hover_payphone")
	loc1.set_wall(0)
	await _select_inv_slot(loc1, "item_sign_arrow")
	await _click_node(loc1.get_node("Walls/Wall_N/obj_loc1_signpost"))
	await _shot("loc1_N_fixed")
	await _click_node(loc1.get_node("Walls/Wall_N/obj_loc1_road"))

	# Mini12_Entrance
	var m12 := await _wait_scene("Mini12_Entrance")
	await _shot("mini12_N_idle")
	await _click_node(m12.get_node("Walls/Wall_N/obj_mini12_mailbox"), "mini12_N_hover_mailbox")
	await _shot("mini12_N_postcard")
	await _close_popup_real(m12)
	await _click_node(m12.get_node("Walls/Wall_N/obj_mini12_intercom"), "mini12_N_hover_intercom")
	await _shot("mini12_N_keypad")
	await _enter_keypad_real(m12, "4815")
	await _shot("mini12_E_idle")
	await _select_inv_slot(m12, "item_home_keys")
	await _click_node(m12.get_node("Walls/Wall_E/obj_mini12_lock"), "mini12_E_hover_lock")

	# Loc2_Home
	var loc2 := await _wait_scene("Loc2_Home")
	await _shot("loc2_N_idle")
	await _click_node(loc2.get_node("Walls/Wall_N/obj_loc2_clock"), "loc2_N_hover_clock")
	await _close_popup_real(loc2)
	loc2.set_wall(1)
	await _shot("loc2_E_idle")
	await _click_node(loc2.get_node("Walls/Wall_E/obj_loc2_photo"), "loc2_E_hover_photo")
	await _close_popup_real(loc2)
	await _click_node(loc2.get_node("Walls/Wall_E/obj_loc2_note"), "loc2_E_hover_note")
	await _close_popup_real(loc2)
	await _click_node(loc2.get_node("Walls/Wall_E/obj_loc2_battery"), "loc2_E_hover_battery")
	loc2.set_wall(0)
	await _click_node(loc2.get_node("Walls/Wall_N/obj_box2_drawer"), "loc2_N_hover_drawer")
	await _close_popup_real(loc2)
	loc2.set_wall(1)
	await _click_node(loc2.get_node("Walls/Wall_E/obj_toy_clock"), "loc2_E_hover_toy_clock")
	loc2.set_wall(2)
	await _shot("loc2_S_idle")
	await _click_node(loc2.get_node("Walls/Wall_S/obj_toy_butterfly"), "loc2_S_hover_toy_butterfly")
	loc2.set_wall(0)
	await _click_node(loc2.get_node("Walls/Wall_N/obj_toy_drum"), "loc2_N_hover_toy_drum")
	loc2.set_wall(2)
	await _click_node(loc2.get_node("Walls/Wall_S/obj_toy_house"), "loc2_S_hover_toy_house")
	await _click_node(loc2.get_node("Walls/Wall_S/obj_loc2_backpack"), "loc2_S_hover_backpack")
	await _select_inv_slot(loc2, "item_pencil")
	await _click_node(loc2.get_node("Walls/Wall_S/obj_loc2_answering"), "loc2_S_hover_answering")
	await _select_inv_slot(loc2, "item_battery")
	await _click_node(loc2.get_node("Walls/Wall_S/obj_loc2_answering"))
	await _click_node(loc2.get_node("Walls/Wall_S/obj_loc2_keybox"), "loc2_S_hover_keybox")
	await _enter_keypad_real(loc2, "2147")
	await _click_node(loc2.get_node("Walls/Wall_S/obj_loc2_keybox"))
	loc2.set_wall(1)
	await _click_node(loc2.get_node("Walls/Wall_E/obj_toy_sticks"), "loc2_E_hover_toy_sticks")
	loc2.set_wall(3)
	await _shot("loc2_W_idle")
	await _click_node(loc2.get_node("Walls/Wall_W/obj_box3_tin"), "loc2_W_hover_box3")
	await _close_popup_real(loc2)
	await _click_node(loc2.get_node("Walls/Wall_W/obj_loc2_kidsroom_door"), "loc2_W_hover_kidsroom")
	var kr := await _wait_scene("Loc2_KidsRoom")
	await _shot("loc2_kidsroom_idle")
	await _click_node(kr.get_node("Walls/Wall_N/obj_loc2_rhyme_note"), "loc2_kr_hover_note")
	await _close_popup_real(kr)
	for ti in range(5):
		var t_ids := ["item_toy_clock", "item_toy_butterfly", "item_toy_drum", "item_toy_house", "item_toy_sticks"]
		await _select_inv_slot(kr, t_ids[ti])
		await _click_node(kr.get_node("Walls/Wall_N/Slot_%d" % (ti + 1)))
	await get_tree().create_timer(2.6).timeout
	await _shot("loc2_kidsroom_solved")
	await _click_node(kr.get_node("Walls/Wall_N/obj_loc2_latch_key_floor"), "loc2_kr_hover_key")
	kr.get_node("Walls/Wall_N/BtnBackHome").pressed.emit()
	loc2 = await _wait_scene("Loc2_Home")
	loc2.set_wall(2)
	await _click_node(loc2.get_node("Walls/Wall_S/obj_loc2_exit_door"), "loc2_S_hover_door")

	# Mini23_Yard
	var m23 := await _wait_scene("Mini23_Yard")
	await _shot("mini23_N_idle")
	await _click_node(m23.get_node("Walls/Wall_N/obj_mini23_umbrella"), "mini23_N_hover_umbrella")
	await _shot("mini23_N_scary")
	m23.set_wall(1)
	await _shot("mini23_E_idle")
	await _click_node(m23.get_node("Walls/Wall_E/obj_mini23_window"), "mini23_E_hover_window")
	await _select_inv_slot(m23, "item_car_keys")
	await _click_node(m23.get_node("Walls/Wall_E/obj_mini23_door"), "mini23_E_hover_door")

	# Loc3_Car1
	var loc3 := await _wait_scene("Loc3_Car1")
	await _shot("loc3_N_idle")
	await _click_node(loc3.get_node("Walls/Wall_N/obj_card_drum"), "loc3_N_hover_drum")
	await _click_node(loc3.get_node("Walls/Wall_N/obj_loc3_visor"), "loc3_N_hover_visor")
	for _i in range(3):
		await _click_node(loc3.get_node("Walls/Wall_N/obj_loc3_radio"))
	loc3.set_wall(2)
	await _shot("loc3_S_idle")
	await _click_node(loc3.get_node("Walls/Wall_S/obj_loc3_screwdriver"), "loc3_S_hover_screwdriver")
	await _click_node(loc3.get_node("Walls/Wall_S/obj_box5_backseat"), "loc3_S_hover_box5")
	await _close_popup_real(loc3)
	loc3.set_wall(1)
	await _shot("loc3_E_idle")
	await _click_node(loc3.get_node("Walls/Wall_E/obj_loc3_fuse"), "loc3_E_hover_fuse")
	await _select_inv_slot(loc3, "item_screwdriver")
	await _click_node(loc3.get_node("Walls/Wall_E/obj_loc3_glovebox"), "loc3_E_hover_glovebox")
	await _click_node(loc3.get_node("Walls/Wall_E/obj_box4_glovebox"), "loc3_E_hover_box4")
	await _close_popup_real(loc3)
	loc3.set_wall(3)
	await _shot("loc3_W_idle")
	await _select_inv_slot(loc3, "item_fuse")
	await _click_node(loc3.get_node("Walls/Wall_W/obj_loc3_fusebox"), "loc3_W_hover_fusebox")
	await _click_node(loc3.get_node("Walls/Wall_W/obj_loc3_handle"), "loc3_W_hover_handle")

	# Mini34_Gate
	var m34 := await _wait_scene("Mini34_Gate")
	await _shot("mini34_N_idle")
	await _select_inv_slot(m34, "item_screwdriver")
	await _click_node(m34.get_node("Walls/Wall_N/obj_mini34_latch"), "mini34_N_hover_latch")
	await _shot("mini34_E_idle")
	await _click_node(m34.get_node("Walls/Wall_E/obj_mini34_sign"), "mini34_E_hover_sign")
	await _shot("mini34_E_aphasia")
	await _click_node(m34.get_node("Walls/Wall_E/obj_mini34_list"), "mini34_E_hover_list")
	await _close_popup_real(m34)
	await _click_node(m34.get_node("Walls/Wall_E/obj_mini34_door"), "mini34_E_hover_door")

	# Loc4_Kindergarten
	var loc4 := await _wait_scene("Loc4_Kindergarten")
	await _shot("loc4_N_idle")
	loc4.set_wall(1)
	await _shot("loc4_E_hemifield")
	await _click_node(loc4.get_node("Walls/Wall_E/obj_card_clock"), "loc4_E_hover_clock")
	await _click_node(loc4.get_node("Walls/Wall_E/obj_loc4_blocks"), "loc4_E_hover_blocks")
	await _click_node(loc4.get_node("Walls/Wall_E/obj_box6_craft"), "loc4_E_hover_box6")
	await _close_popup_real(loc4)
	loc4.set_wall(2)
	await _shot("loc4_S_idle")
	await _click_node(loc4.get_node("Walls/Wall_S/obj_loc4_bed_liza"), "loc4_S_hover_bed")
	await _click_node(loc4.get_node("Walls/Wall_S/obj_loc4_nightstand"), "loc4_S_hover_nightstand")
	await _click_node(loc4.get_node("Walls/Wall_S/obj_loc4_calendar"), "loc4_S_hover_calendar")
	await _close_popup_real(loc4)
	loc4.set_wall(0)
	await _select_inv_slot(loc4, "item_locker_key")
	await _click_node(loc4.get_node("Walls/Wall_N/obj_loc4_liza_locker"), "loc4_N_hover_locker")
	await _shot("loc4_N_locker_open")
	await _click_node(loc4.get_node("Walls/Wall_N/obj_box7_crane_box"), "loc4_N_hover_box7")
	await _shot("loc4_N_box7_warm")
	await _close_popup_real(loc4)
	loc4.set_wall(3)
	await _shot("loc4_W_idle")
	await _select_inv_slot(loc4, "item_panel_key")
	await _click_node(loc4.get_node("Walls/Wall_W/obj_loc4_panel"), "loc4_W_hover_panel")
	for b_name in ["B1", "B2", "B3"]:
		await _click_node(loc4.get_node("Walls/Wall_W/BreakerButtons/" + b_name))
	await _click_node(loc4.get_node("Walls/Wall_W/obj_loc4_exit_lock"), "loc4_W_hover_lock")
	await _enter_keypad_real(loc4, "0604")
	await _click_node(loc4.get_node("Walls/Wall_W/obj_loc4_exit_door"), "loc4_W_hover_door")

	# Mini45_Parking
	var m45 := await _wait_scene("Mini45_Parking")
	await _shot("mini45_N_wreck")
	await _click_node(m45.get_node("Walls/Wall_N/obj_mini45_car"))
	m45.set_wall(2)
	await _shot("mini45_S_idle")
	await _click_node(m45.get_node("Walls/Wall_S/obj_mini45_scrap"), "mini45_S_hover_scrap")
	m45.set_wall(0)
	await _shot("mini45_N_clean")
	await _click_node(m45.get_node("Walls/Wall_N/obj_mini45_car"))

	# Loc5_Car2
	var loc5 := await _wait_scene("Loc5_Car2")
	await _shot("loc5_N_idle")
	loc5.set_wall(1)
	await _shot("loc5_E_liza")
	await _click_node(loc5.get_node("Walls/Wall_E/obj_box8_giftbox"), "loc5_E_hover_box8")
	await _close_popup_real(loc5)
	await _click_node(loc5.get_node("Walls/Wall_E/obj_loc5_liza"), "loc5_E_hover_liza")
	await get_tree().create_timer(3.2).timeout
	await _shot("loc5_E_card_house")
	await _click_node(loc5.get_node("Walls/Wall_E/obj_card_house"))
	loc5.set_wall(0)
	await _click_node(loc5.get_node("Walls/Wall_N/obj_loc5_mirror"), "loc5_N_hover_mirror")
	await _shot("loc5_N_headlights")
	await _click_node(loc5.get_node("Walls/Wall_N/obj_loc5_wheel"))

	# Loc6_OperatingRoom (after Loc5 15-frame car crash cutscene)
	var loc6 := await _wait_scene("Loc6_OperatingRoom", 25.0)
	await _shot("loc6_frame1")
	while not loc6.get_node("ChoicePanel").visible:
		await get_tree().create_timer(0.5).timeout
	await _shot("loc6_choice_grid")
	await _click_node(loc6.get_node("ChoicePanel/VBox/ChoiceGrid").get_child(6))

	# End_Good
	var eg := await _wait_scene("End_Good", 6.0)
	await _shot("end_good_hand")
	await _click_node(eg.get_node("obj_end_good_hand"))
	while not eg.get_node("CreditsPanel").visible:
		await get_tree().create_timer(0.3).timeout
	await _shot("end_good_reunion")

	print("VISUAL_PLAYTHROUGH_DONE_SHOTS:", _shot_idx)
	get_tree().quit(0)
