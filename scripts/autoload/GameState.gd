extends Node

signal flag_changed(key: String, value: bool)

var flags: Dictionary = {}
var current_location_id: String = ""
var current_wall_index: int = 0  # 0=N, 1=E, 2=S, 3=W

var _boxes_cache: Dictionary = {}
var _items_cache: Dictionary = {}


func _ready() -> void:
	_load_json_caches()


func _load_json_caches() -> void:
	_boxes_cache = _read_json("res://data/boxes.json")
	_items_cache = _read_json("res://data/items.json")


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("GameState: missing JSON file " + path)
		return {}
	var text := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		return parsed
	return {}


func set_flag(key: String, val: bool = true) -> void:
	flags[key] = val
	flag_changed.emit(key, val)


func get_flag(key: String) -> bool:
	return bool(flags.get(key, false))


func get_box_data(box_id: String) -> Dictionary:
	if _boxes_cache.is_empty():
		_load_json_caches()
	return _boxes_cache.get(box_id, {})


func get_all_boxes() -> Dictionary:
	if _boxes_cache.is_empty():
		_load_json_caches()
	return _boxes_cache


func get_item_data(item_id: String) -> Dictionary:
	if _items_cache.is_empty():
		_load_json_caches()
	return _items_cache.get(item_id, {})


func reset_game() -> void:
	flags.clear()
	current_location_id = ""
	current_wall_index = 0
	if has_node("/root/InventoryManager"):
		InventoryManager.reset()
		# Стартовый предмет: ключи от квартиры с детским брелоком
		InventoryManager.add_item("item_home_keys")
	if has_node("/root/GlitchManager"):
		GlitchManager.reset_effects()
