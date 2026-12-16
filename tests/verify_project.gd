extends SceneTree

func _init() -> void:
	var errors: Array[String] = []
	print("=== VERIFY_PROJECT START ===")

	# 1. Verify all scenes load & instantiate cleanly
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
		if not ResourceLoader.exists(s_path):
			errors.append("Missing scene: " + s_path)
			continue
		var ps := ResourceLoader.load(s_path) as PackedScene
		if ps == null:
			errors.append("Failed to load PackedScene: " + s_path)
			continue
		var inst := ps.instantiate()
		if inst == null:
			errors.append("Failed to instantiate: " + s_path)
		else:
			inst.free()
			print("OK scene: ", s_path)

	# 2. Verify JSON data & referenced assets
	var subs: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/subtitles.json"))
	print("Subtitles count: ", subs.size())
	for vo_id in subs.keys():
		var f: String = str(subs[vo_id].get("file", ""))
		if not ResourceLoader.exists(f):
			errors.append("Missing VO file for %s: %s" % [vo_id, f])

	var items: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/items.json"))
	print("Items count: ", items.size())
	for item_id in items.keys():
		var icon_p: String = str(items[item_id].get("icon", ""))
		if not ResourceLoader.exists(icon_p):
			errors.append("Missing item icon for %s: %s" % [item_id, icon_p])

	var boxes: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/boxes.json"))
	print("Boxes count: ", boxes.size())
	var fake_count := 0
	var true_count := 0
	for box_id in boxes.keys():
		var b: Dictionary = boxes[box_id]
		var spr: String = str(b.get("popup_sprite", ""))
		if not ResourceLoader.exists(spr):
			errors.append("Missing box popup sprite for %s: %s" % [box_id, spr])
		if bool(b.get("is_fake", true)):
			fake_count += 1
		else:
			true_count += 1
	if fake_count != 7 or true_count != 1:
		errors.append("Expected 7 fake + 1 true box, got %d fake + %d true" % [fake_count, true_count])

	# 3. Verify shaders compile
	for sh in [
		"res://shaders/post_horror.gdshader",
		"res://shaders/glitch_beep.gdshader",
		"res://shaders/aphasia_blur.gdshader",
		"res://shaders/left_hemifield.gdshader",
	]:
		var s_res := ResourceLoader.load(sh)
		if s_res == null:
			errors.append("Failed to load shader: " + sh)

	if errors.is_empty():
		print("=== VERIFY_PROJECT ALL PASSED ===")
		quit(0)
	else:
		for e in errors:
			push_error(e)
		print("=== VERIFY_PROJECT FAILED (%d errors) ===" % errors.size())
		quit(1)
