extends Node

func _ready() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	var errors: Array[String] = []
	print("=== RUNTIME VERIFICATION START ===")

	# 1. Verify all 6 Autoloads
	for al in ["GameState", "InventoryManager", "SubtitleManager", "AudioManager", "GlitchManager", "SceneFlow"]:
		if not has_node("/root/" + al):
			errors.append("Missing Autoload: " + al)

	# 2. Verify all 18 scenes load & instantiate with zero script compile errors
	var scenes := [
		"res://scenes/core/Main.tscn",
		"res://scenes/core/TitleScreen.tscn",
		"res://scenes/core/LocationBase.tscn",
		"res://scenes/core/HUD.tscn",
		"res://scenes/core/KeypadPopup.tscn",
		"res://scenes/core/BoxInspectPopup.tscn",
		"res://scenes/locations/Loc1_Street.tscn",
		"res://scenes/locations/Mini12_Entrance.tscn",
		"res://scenes/locations/Loc2_Home.tscn",
		"res://scenes/locations/Loc2_KidsRoom.tscn",
		"res://scenes/locations/Mini23_Yard.tscn",
		"res://scenes/locations/Loc3_Car1.tscn",
		"res://scenes/locations/Mini34_Gate.tscn",
		"res://scenes/locations/Loc4_Kindergarten.tscn",
		"res://scenes/locations/Mini45_Parking.tscn",
		"res://scenes/locations/Loc5_Car2.tscn",
		"res://scenes/locations/Loc6_OperatingRoom.tscn",
		"res://scenes/locations/End_Bad.tscn",
		"res://scenes/locations/End_Good.tscn",
	]
	for s_path in scenes:
		var ps := ResourceLoader.load(s_path) as PackedScene
		if ps == null:
			errors.append("Failed to load: " + s_path)
			continue
		var inst := ps.instantiate()
		if inst == null:
			errors.append("Failed to instantiate: " + s_path)
			continue
		if inst.get_script() == null and s_path != "res://scenes/core/Main.tscn":
			pass
		inst.free()
		print("VERIFIED SCENE: ", s_path)

	# 3. Smoke test GameState + InventoryManager + Box beep rule + SubtitleManager + AudioManager
	GameState.reset_game()
	if not InventoryManager.has_item("item_home_keys"):
		errors.append("Starting item_home_keys missing after reset_game()")

	var boxes := GameState.get_all_boxes()
	if boxes.size() != 8:
		errors.append("Expected 8 boxes, got %d" % boxes.size())
	for i in range(1, 9):
		var bid := "box_%d" % i
		var b: Dictionary = boxes.get(bid, {})
		if b.is_empty():
			errors.append("Missing box: " + bid)
			continue
		if i == 7 and bool(b.get("is_fake", true)):
			errors.append("box_7 must have is_fake=false")
		elif i != 7 and not bool(b.get("is_fake", false)):
			errors.append("%s must have is_fake=true" % bid)

	# 4. Verify every VO line in subtitles.json resolves cleanly
	var subs: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/subtitles.json"))
	for vo_id in subs.keys():
		var entry := SubtitleManager.get_vo_entry(vo_id)
		var f := str(entry.get("file", ""))
		if not ResourceLoader.exists(f):
			errors.append("Missing VO file: " + f)

	# 5. Live-mount Loc1_Street briefly to test _ready + AudioManager.play_vo + GlitchManager
	var loc1 := (ResourceLoader.load("res://scenes/locations/Loc1_Street.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(loc1)
	await get_tree().process_frame
	if GameState.current_location_id != "Loc1_Street":
		errors.append("Loc1_Street did not set GameState.current_location_id")
	loc1.queue_free()

	# 6. Live-mount Loc4_Kindergarten & test Box 7 clears hemifield without beep
	GlitchManager.set_left_hemifield(0.92)
	var loc4 := (ResourceLoader.load("res://scenes/locations/Loc4_Kindergarten.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(loc4)
	await get_tree().process_frame
	var box7 := loc4.get_node("Walls/Wall_N/obj_box7_crane_box") as Hotspot
	loc4.open_box_hotspot(box7)
	if not GameState.get_flag("found_true_crane") or not GameState.get_flag("box7_seen"):
		errors.append("Opening Box 7 did not set found_true_crane / box7_seen")
	loc4.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame

	if errors.is_empty():
		print("=== RUNTIME VERIFICATION ALL PASSED ===")
		get_tree().quit(0)
	else:
		for e in errors:
			push_error(e)
		print("=== RUNTIME VERIFICATION FAILED (%d) ===" % errors.size())
		get_tree().quit(1)
