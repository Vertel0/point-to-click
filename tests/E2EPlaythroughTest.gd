extends Node

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_detach_and_run")


func _detach_and_run() -> void:
	# Переносим тест в /root, чтобы change_scene_to_file не удалял сам тест
	var root := get_tree().root
	get_parent().remove_child(self)
	root.add_child(self)
	_run_e2e()


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append("ASSERT FAILED: " + msg)
		push_error("E2E ASSERT FAILED: " + msg)
	else:
		print("  [PASS] ", msg)


func _wait_for_scene(target_name: String, max_sec: float = 8.0) -> Node:
	var elapsed := 0.0
	while elapsed < max_sec:
		var cur := get_tree().current_scene
		if cur != null and cur.name == target_name:
			await get_tree().process_frame
			return cur
		await get_tree().create_timer(0.1).timeout
		elapsed += 0.1
	_assert(false, "Timed out waiting for scene: " + target_name)
	return null


func _enter_keypad(loc: Node, code: String) -> void:
	var kp: Control = loc.get_node("Popups/KeypadPopup")
	_assert(kp.visible, "KeypadPopup is visible")
	var grid: GridContainer = kp.get_node("Panel/KeypadGrid")
	for i in range(code.length()):
		var ch := code.substr(i, 1)
		for b in grid.get_children():
			if b is Button and b.text == ch:
				b.pressed.emit()
				break
	for b in grid.get_children():
		if b is Button and b.text == "OK":
			b.pressed.emit()
			break
	await get_tree().process_frame


func _close_box_popup(loc: Node) -> void:
	var bp: Control = loc.get_node("Popups/BoxInspectPopup")
	_assert(bp.visible, "BoxInspectPopup is visible")
	bp.get_node("Panel/BtnClose").pressed.emit()
	await get_tree().process_frame


func _run_e2e() -> void:
	print("=== E2E FULL PLAYTHROUGH TEST START ===")

	# 0. Start at TitleScreen
	get_tree().change_scene_to_file("res://scenes/core/TitleScreen.tscn")
	var title := await _wait_for_scene("TitleScreen")
	if title == null:
		_finish()
		return
	var title_bg: TextureRect = title.get_node("Background")
	_assert(title_bg.texture != null and title_bg.texture.get_width() == 1920, "TitleScreen real BG 1920x1080 loaded")
	title.get_node("CenterUI/BtnStart").pressed.emit()

	# 1. Loc1_Street
	var loc1 := await _wait_for_scene("Loc1_Street")
	if loc1 == null:
		_finish()
		return
	_assert(InventoryManager.has_item("item_home_keys"), "Starting item_home_keys present")
	loc1.get_node("Walls/Wall_N/obj_loc1_road").pressed.emit()
	_assert(get_tree().current_scene.name == "Loc1_Street", "Loop road blocks exit before fixing signpost")

	loc1.step_wall(1)  # E
	loc1.get_node("Walls/Wall_E/obj_card_table").pressed.emit()
	_assert(GameState.get_flag("card_1_found"), "Card 1 (Table) found")
	loc1.get_node("Walls/Wall_E/obj_loc1_wire").pressed.emit()
	_assert(InventoryManager.has_item("item_wire"), "Picked up item_wire")

	loc1.step_wall(1)  # S
	loc1.get_node("Walls/Wall_S/obj_card_ball").pressed.emit()
	_assert(GameState.get_flag("card_2_found"), "Card 2 (Ball) found")
	loc1.get_node("Walls/Wall_S/obj_loc1_board").pressed.emit()
	await _close_box_popup(loc1)

	loc1.step_wall(1)  # W
	loc1.get_node("Walls/Wall_W/obj_box1_street").pressed.emit()
	_assert(GameState.get_flag("box1_seen"), "Box 1 opened (fake)")
	await _close_box_popup(loc1)
	loc1.get_node("Walls/Wall_W/obj_loc1_sign_arrow").pressed.emit()
	_assert(InventoryManager.has_item("item_sign_arrow"), "Picked up item_sign_arrow")
	InventoryManager.select_item("item_wire")
	loc1.get_node("Walls/Wall_W/obj_loc1_drain").pressed.emit()
	_assert(InventoryManager.has_item("item_coin"), "Fished item_coin from drain")

	loc1.step_wall(-1)  # S
	InventoryManager.select_item("item_coin")
	loc1.get_node("Walls/Wall_S/obj_loc1_payphone").pressed.emit()
	_assert(InventoryManager.has_item("item_receipt"), "Got item_receipt from payphone")

	loc1.set_wall(0)  # N
	InventoryManager.select_item("item_sign_arrow")
	loc1.get_node("Walls/Wall_N/obj_loc1_signpost").pressed.emit()
	_assert(GameState.get_flag("loc1_sign_fixed"), "Loc1 signpost fixed")
	loc1.get_node("Walls/Wall_N/obj_loc1_road").pressed.emit()

	# 2. Mini12_Entrance
	var m12 := await _wait_for_scene("Mini12_Entrance")
	if m12 == null:
		_finish()
		return
	m12.get_node("Walls/Wall_N/obj_mini12_mailbox").pressed.emit()
	await _close_box_popup(m12)
	m12.get_node("Walls/Wall_N/obj_mini12_intercom").pressed.emit()
	await _enter_keypad(m12, "4815")
	_assert(GameState.get_flag("mini12_intercom_open"), "Intercom 4815 unlocked")
	InventoryManager.select_item("item_home_keys")
	m12.get_node("Walls/Wall_E/obj_mini12_lock").pressed.emit()

	# 3. Loc2_Home
	var loc2 := await _wait_for_scene("Loc2_Home")
	if loc2 == null:
		_finish()
		return
	loc2.get_node("Walls/Wall_N/obj_loc2_clock").pressed.emit()
	await _close_box_popup(loc2)
	loc2.set_wall(1)  # E
	loc2.get_node("Walls/Wall_E/obj_loc2_photo").pressed.emit()
	await _close_box_popup(loc2)
	loc2.get_node("Walls/Wall_E/obj_loc2_note").pressed.emit()
	_assert(GameState.get_flag("loc2_read_note"), "Read Anna's note")
	await _close_box_popup(loc2)
	loc2.get_node("Walls/Wall_E/obj_loc2_battery").pressed.emit()
	_assert(InventoryManager.has_item("item_battery"), "Picked up item_battery")

	loc2.set_wall(0)  # N
	loc2.get_node("Walls/Wall_N/obj_box2_drawer").pressed.emit()
	_assert(GameState.get_flag("box2_seen"), "Box 2 opened (fake trap)")
	loc2.get_node("Popups/BoxInspectPopup/Panel/ItemImageButton").pressed.emit()  # paper rustle clue
	await _close_box_popup(loc2)

	# Sequential 5-toy hunt in Loc2_Home
	loc2.set_wall(1)  # E -> Toy 1 (clock)
	loc2.get_node("Walls/Wall_E/obj_toy_clock").pressed.emit()
	_assert(InventoryManager.has_item("item_toy_clock"), "Picked up item_toy_clock (Toy 1)")

	loc2.set_wall(2)  # S -> Toy 2 (butterfly)
	loc2.get_node("Walls/Wall_S/obj_toy_butterfly").pressed.emit()
	_assert(InventoryManager.has_item("item_toy_butterfly") and GameState.get_flag("card_3_found"), "Picked up item_toy_butterfly (Toy 2 / Card 3)")

	loc2.set_wall(0)  # N -> Toy 3 (drum)
	loc2.get_node("Walls/Wall_N/obj_toy_drum").pressed.emit()
	_assert(InventoryManager.has_item("item_toy_drum"), "Picked up item_toy_drum (Toy 3)")

	loc2.set_wall(2)  # S -> Toy 4 (house) + backpack + answering + keybox
	loc2.get_node("Walls/Wall_S/obj_toy_house").pressed.emit()
	_assert(InventoryManager.has_item("item_toy_house"), "Picked up item_toy_house (Toy 4)")
	loc2.get_node("Walls/Wall_S/obj_loc2_backpack").pressed.emit()
	_assert(InventoryManager.has_item("item_pencil"), "Picked up item_pencil")
	InventoryManager.select_item("item_pencil")
	loc2.get_node("Walls/Wall_S/obj_loc2_answering").pressed.emit()
	_assert(GameState.get_flag("loc2_tape_rewound"), "Answering tape rewound with pencil")
	InventoryManager.select_item("item_battery")
	loc2.get_node("Walls/Wall_S/obj_loc2_answering").pressed.emit()
	_assert(GameState.get_flag("loc2_heard_msg"), "Answering message played")
	loc2.get_node("Walls/Wall_S/obj_loc2_keybox").pressed.emit()
	await _enter_keypad(loc2, "2147")
	loc2.get_node("Walls/Wall_S/obj_loc2_keybox").pressed.emit()
	_assert(InventoryManager.has_item("item_car_keys"), "Picked up item_car_keys")

	loc2.set_wall(1)  # E -> Toy 5 (sticks)
	loc2.get_node("Walls/Wall_E/obj_toy_sticks").pressed.emit()
	_assert(InventoryManager.has_item("item_toy_sticks"), "Picked up item_toy_sticks (Toy 5)")

	loc2.set_wall(3)  # W -> Box 3 + enter Loc2_KidsRoom
	loc2.get_node("Walls/Wall_W/obj_box3_tin").pressed.emit()
	_assert(GameState.get_flag("box3_seen"), "Box 3 opened (fake)")
	await _close_box_popup(loc2)
	loc2.get_node("Walls/Wall_W/obj_loc2_kidsroom_door").pressed.emit()

	# 3b. Loc2_KidsRoom shadow-outline puzzle
	var kr := await _wait_for_scene("Loc2_KidsRoom")
	if kr == null:
		_finish()
		return
	kr.get_node("Walls/Wall_N/obj_loc2_rhyme_note").pressed.emit()
	await _close_box_popup(kr)
	var correct_toys := ["item_toy_clock", "item_toy_butterfly", "item_toy_drum", "item_toy_house", "item_toy_sticks"]
	for ti in range(5):
		InventoryManager.select_item(correct_toys[ti])
		kr.get_node("Walls/Wall_N/Slot_%d" % (ti + 1)).pressed.emit()
	var w_kr := 0.0
	while not kr.get_node("Walls/Wall_N/obj_loc2_latch_key_floor").visible and w_kr < 4.5:
		await get_tree().create_timer(0.2).timeout
		w_kr += 0.2
	_assert(kr.get_node("Walls/Wall_N/obj_loc2_latch_key_floor").visible, "KidsRoom shatter revealed floor latch key")
	kr.get_node("Walls/Wall_N/obj_loc2_latch_key_floor").pressed.emit()
	_assert(GameState.get_flag("loc2_kidsroom_solved") and InventoryManager.has_item("item_apartment_latch_key"), "Picked up item_apartment_latch_key")
	kr.get_node("Walls/Wall_N/BtnBackHome").pressed.emit()

	loc2 = await _wait_for_scene("Loc2_Home")
	if loc2 == null:
		_finish()
		return
	loc2.set_wall(2)  # S -> Exit door now opens with latch key
	loc2.get_node("Walls/Wall_S/obj_loc2_exit_door").pressed.emit()

	# 4. Mini23_Yard
	var m23 := await _wait_for_scene("Mini23_Yard")
	if m23 == null:
		_finish()
		return
	m23.get_node("Walls/Wall_N/obj_mini23_umbrella").pressed.emit()
	_assert(GameState.get_flag("learned_beep_rule"), "Learned beep rule on umbrella/juice")
	m23.set_wall(1)  # E
	m23.get_node("Walls/Wall_E/obj_mini23_window").pressed.emit()
	InventoryManager.select_item("item_car_keys")
	m23.get_node("Walls/Wall_E/obj_mini23_door").pressed.emit()

	# 5. Loc3_Car1
	var loc3 := await _wait_for_scene("Loc3_Car1")
	if loc3 == null:
		_finish()
		return
	loc3.get_node("Walls/Wall_N/obj_card_drum").pressed.emit()
	_assert(GameState.get_flag("card_4_found"), "Card 4 (Drum) found")
	loc3.get_node("Walls/Wall_N/obj_loc3_visor").pressed.emit()
	for _r in range(3):
		loc3.get_node("Walls/Wall_N/obj_loc3_radio").pressed.emit()
	_assert(GameState.get_flag("loc3_radio_tuned"), "Radio tuned to 104.7 FM")

	loc3.set_wall(2)  # S
	loc3.get_node("Walls/Wall_S/obj_loc3_screwdriver").pressed.emit()
	_assert(InventoryManager.has_item("item_screwdriver"), "Picked up item_screwdriver")
	loc3.get_node("Walls/Wall_S/obj_box5_backseat").pressed.emit()
	_assert(GameState.get_flag("box5_seen"), "Box 5 opened (fake)")
	await _close_box_popup(loc3)

	loc3.set_wall(1)  # E
	loc3.get_node("Walls/Wall_E/obj_loc3_fuse").pressed.emit()
	_assert(InventoryManager.has_item("item_fuse"), "Picked up item_fuse")
	InventoryManager.select_item("item_screwdriver")
	loc3.get_node("Walls/Wall_E/obj_loc3_glovebox").pressed.emit()
	_assert(GameState.get_flag("loc3_glovebox_open"), "Glovebox opened")
	_assert(InventoryManager.has_item("item_screwdriver"), "Screwdriver preserved for Mini34")
	loc3.get_node("Walls/Wall_E/obj_box4_glovebox").pressed.emit()
	_assert(GameState.get_flag("box4_seen") and GameState.get_flag("loc3_fuse_burnt"), "Box 4 opened + fuse burnt")
	await _close_box_popup(loc3)

	loc3.set_wall(3)  # W
	InventoryManager.select_item("item_fuse")
	loc3.get_node("Walls/Wall_W/obj_loc3_fusebox").pressed.emit()
	_assert(GameState.get_flag("loc3_fuse_fixed"), "Fuse replaced, wipers restored")
	loc3.get_node("Walls/Wall_W/obj_loc3_handle").pressed.emit()

	# 6. Mini34_Gate
	var m34 := await _wait_for_scene("Mini34_Gate")
	if m34 == null:
		_finish()
		return
	InventoryManager.select_item("item_screwdriver")
	m34.get_node("Walls/Wall_N/obj_mini34_latch").pressed.emit()
	_assert(GameState.get_flag("mini34_latch_open"), "Gate latch opened")
	m34.get_node("Walls/Wall_E/obj_mini34_sign").pressed.emit()
	_assert(GlitchManager.aphasia_active and GameState.get_flag("mini34_aphasia_done"), "Aphasia triggered for 3.5s")
	m34.get_node("Walls/Wall_E/obj_mini34_list").pressed.emit()
	await _close_box_popup(m34)
	m34.get_node("Walls/Wall_E/obj_mini34_door").pressed.emit()

	# 7. Loc4_Kindergarten
	var loc4 := await _wait_for_scene("Loc4_Kindergarten")
	if loc4 == null:
		_finish()
		return
	loc4.set_wall(1)  # E (triggers hemifield 0.92)
	_assert(GlitchManager.get_node("LeftHemifieldBlocker").visible, "Left hemifield blocker active in Loc4")
	loc4.get_node("Walls/Wall_E/obj_card_clock").pressed.emit()
	_assert(GameState.get_flag("card_5_found"), "Card 5 (Clock) found")
	loc4.get_node("Walls/Wall_E/obj_box6_craft").pressed.emit()
	_assert(GameState.get_flag("box6_seen"), "Box 6 opened (fake)")
	await _close_box_popup(loc4)

	loc4.set_wall(2)  # S
	loc4.get_node("Walls/Wall_S/obj_loc4_bed_liza").pressed.emit()
	_assert(InventoryManager.has_item("item_locker_key"), "Picked up item_locker_key")
	loc4.get_node("Walls/Wall_S/obj_loc4_nightstand").pressed.emit()
	_assert(InventoryManager.has_item("item_panel_key"), "Picked up item_panel_key")
	loc4.get_node("Walls/Wall_S/obj_loc4_calendar").pressed.emit()
	await _close_box_popup(loc4)

	loc4.set_wall(0)  # N
	InventoryManager.select_item("item_locker_key")
	loc4.get_node("Walls/Wall_N/obj_loc4_liza_locker").pressed.emit()
	_assert(GameState.get_flag("loc4_locker_open"), "Liza's locker opened")
	loc4.get_node("Walls/Wall_N/obj_box7_crane_box").pressed.emit()
	_assert(GameState.get_flag("box7_seen") and GameState.get_flag("found_true_crane"), "True Box 7 opened")
	_assert(not GlitchManager.get_node("LeftHemifieldBlocker").visible, "Box 7 cleared left hemifield without beep")
	await _close_box_popup(loc4)

	loc4.set_wall(3)  # W
	InventoryManager.select_item("item_panel_key")
	loc4.get_node("Walls/Wall_W/obj_loc4_panel").pressed.emit()
	for b_name in ["B1", "B2", "B3"]:
		loc4.get_node("Walls/Wall_W/BreakerButtons/" + b_name).pressed.emit()
	_assert(GameState.get_flag("loc4_power_on"), "Loc4 breaker power restored")
	loc4.get_node("Walls/Wall_W/obj_loc4_exit_lock").pressed.emit()
	await _enter_keypad(loc4, "0604")
	_assert(GameState.get_flag("loc4_door_unlocked"), "Loc4 exit door unlocked (0604)")
	loc4.get_node("Walls/Wall_W/obj_loc4_exit_door").pressed.emit()

	# 8. Mini45_Parking
	var m45 := await _wait_for_scene("Mini45_Parking")
	if m45 == null:
		_finish()
		return
	m45.get_node("Walls/Wall_N/obj_mini45_car").pressed.emit()
	_assert(get_tree().current_scene.name == "Mini45_Parking", "Wrecked car blocks entry")
	m45.set_wall(2)  # S
	_assert(GameState.get_flag("mini45_looked_back"), "Looked back on parking")
	m45.get_node("Walls/Wall_S/obj_mini45_scrap").pressed.emit()
	m45.set_wall(0)  # N (now clean car)
	m45.get_node("Walls/Wall_N/obj_mini45_car").pressed.emit()

	# 9. Loc5_Car2
	var loc5 := await _wait_for_scene("Loc5_Car2")
	if loc5 == null:
		_finish()
		return
	loc5.set_wall(1)  # E
	loc5.get_node("Walls/Wall_E/obj_box8_giftbox").pressed.emit()
	_assert(GameState.get_flag("box8_seen"), "Box 8 opened (fake)")
	await _close_box_popup(loc5)
	loc5.get_node("Walls/Wall_E/obj_loc5_liza").pressed.emit()
	_assert(GameState.get_flag("loc5_talked_liza"), "Talked to Liza")
	await get_tree().create_timer(3.2).timeout
	loc5.get_node("Walls/Wall_E/obj_card_house").pressed.emit()
	_assert(GameState.get_flag("card_6_found"), "Card 6 (House) found")

	loc5.set_wall(0)  # N
	loc5.get_node("Walls/Wall_N/obj_loc5_mirror").pressed.emit()
	_assert(loc5.get_node("Walls/Wall_N/obj_loc5_headlights").visible, "Blinding headlights active")
	loc5.get_node("Walls/Wall_N/obj_loc5_wheel").pressed.emit()

	# 10. Loc6_OperatingRoom -> Good Ending
	var loc6 := await _wait_for_scene("Loc6_OperatingRoom", 30.0)
	if loc6 == null:
		_finish()
		return
	var choice_grid: GridContainer = loc6.get_node("ChoicePanel/VBox/ChoiceGrid")
	_assert(choice_grid.get_child_count() == 8, "Loc6 2x4 choice grid has all 8 options")
	# Wait for stop-motion sequence to display ChoicePanel (~27s)
	var waited := 0.0
	while not loc6.get_node("ChoicePanel").visible and waited < 45.0:
		await get_tree().create_timer(0.5).timeout
		waited += 0.5
	_assert(loc6.get_node("ChoicePanel").visible, "Loc6 ChoicePanel appeared after stop-motion sequence")
	# Pick option 7 (Yellow paper crane) -> End_Good
	(choice_grid.get_child(6) as Button).pressed.emit()

	var end_good := await _wait_for_scene("End_Good", 6.0)
	if end_good == null:
		_finish()
		return
	end_good.get_node("obj_end_good_hand").pressed.emit()
	var w_good := 0.0
	while not end_good.get_node("CreditsPanel").visible and w_good < 8.0:
		await get_tree().create_timer(0.25).timeout
		w_good += 0.25
	_assert(end_good.get_node("CreditsPanel").visible, "End_Good credits reached")
	_assert(end_good.get_node("obj_end_good_anna_liza").visible, "Anna & Liza appeared in End_Good")

	# 11. Also test Bad Ending branch from Loc6 (pick fake box 1)
	SceneFlow.transition_to("Loc6_OperatingRoom.tscn", Color.WHITE, 0.2)
	var loc6_b := await _wait_for_scene("Loc6_OperatingRoom", 5.0)
	if loc6_b != null:
		loc6_b._on_choice_selected("box_1")
		var end_bad := await _wait_for_scene("End_Bad", 5.0)
		if end_bad != null:
			_assert(GlitchManager.paralysis_active, "End_Bad paralysis active at start")
			var w_bad := 0.0
			while not end_bad.get_node("CreditsPanel").visible and w_bad < 40.0:
				await get_tree().create_timer(0.5).timeout
				w_bad += 0.5
			_assert(end_bad.get_node("CreditsPanel").visible, "End_Bad credits reached after 4 seasons + Liza")
			_assert(not GlitchManager.paralysis_active, "End_Bad paralysis lifted for retry button")
			end_bad.get_node("CreditsPanel/BtnRetry").pressed.emit()
			var title_back := await _wait_for_scene("TitleScreen", 4.0)
			_assert(title_back != null, "BtnRetry returns cleanly to TitleScreen")

	_finish()


func _finish() -> void:
	if _failures.is_empty():
		print("=== E2E FULL PLAYTHROUGH TEST: ALL PASSED ===")
		get_tree().quit(0)
	else:
		print("=== E2E FULL PLAYTHROUGH TEST: FAILED (%d) ===" % _failures.size())
		for f in _failures:
			print("  ", f)
		get_tree().quit(1)
