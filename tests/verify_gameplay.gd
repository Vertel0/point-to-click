extends Node

# Запускается при проверке или в виде дочерней ноды, тестирует контракты Autoload и переходы.
func run_smoke_check() -> Dictionary:
	var issues: Array[String] = []
	GameState.reset_game()
	if not InventoryManager.has_item("item_home_keys"):
		issues.append("Starting item_home_keys missing after reset_game()")

	# Проверка правила писка в boxes.json
	var boxes := GameState.get_all_boxes()
	for i in range(1, 9):
		var bid := "box_%d" % i
		if not boxes.has(bid):
			issues.append("Missing box: " + bid)
			continue
		var is_fake := bool(boxes[bid].get("is_fake", true))
		if i == 7 and is_fake:
			issues.append("box_7 must have is_fake = false!")
		elif i != 7 and not is_fake:
			issues.append("%s must have is_fake = true!" % bid)

	# Проверка субтитров и путей аудио
	for vo_id in [
		"vo_loc1_doc_01", "vo_loc2_doc_02", "vo_loc3_radio_02",
		"vo_mini34_alex_01", "vo_loc5_liza_01", "vo_loc6_doc_02",
		"vo_end_bad_liza_01", "vo_end_good_liza_01"
	]:
		var entry := SubtitleManager.get_vo_entry(vo_id)
		if entry.is_empty():
			issues.append("Missing subtitle entry: " + vo_id)

	return {"ok": issues.is_empty(), "issues": issues}
