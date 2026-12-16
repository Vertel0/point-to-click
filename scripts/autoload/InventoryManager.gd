extends Node

signal inventory_changed
signal item_selected(id: String)

var items: Array[String] = []
var selected_item_id: String = ""
var _items_data: Dictionary = {}


func _ready() -> void:
	_load_items_data()


func _load_items_data() -> void:
	var path := "res://data/items.json"
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			_items_data = parsed


func reset() -> void:
	items.clear()
	selected_item_id = ""
	inventory_changed.emit()
	item_selected.emit("")


func add_item(id: String) -> void:
	if id.is_empty() or items.has(id):
		return
	items.append(id)
	inventory_changed.emit()


func remove_item(id: String) -> void:
	if not items.has(id):
		return
	items.erase(id)
	if selected_item_id == id:
		selected_item_id = ""
		item_selected.emit("")
	inventory_changed.emit()


func has_item(id: String) -> bool:
	return items.has(id)


func select_item(id: String) -> void:
	if id.is_empty() or not items.has(id):
		clear_selection()
		return
	if selected_item_id == id:
		clear_selection()
		return
	selected_item_id = id
	item_selected.emit(selected_item_id)


func clear_selection() -> void:
	if selected_item_id != "":
		selected_item_id = ""
		item_selected.emit("")


func get_item_info(id: String) -> Dictionary:
	if _items_data.is_empty():
		_load_items_data()
	return _items_data.get(id, {})
