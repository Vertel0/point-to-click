extends CanvasLayer

signal turn_left_pressed
signal turn_right_pressed
signal item_inspect_requested(item_id: String)

@onready var btn_turn_left: TextureButton = $BtnTurnLeft
@onready var btn_turn_right: TextureButton = $BtnTurnRight
@onready var wall_badge: PanelContainer = $WallBadge
@onready var wall_label: Label = $WallBadge/WallLabel
@onready var item_hint_label: Label = $ItemHintLabel
@onready var slots_container: HBoxContainer = $InventoryBar/SlotsContainer

var _slot_buttons: Array[TextureButton] = []
var _slot_icons: Array[TextureRect] = []
var _tex_slot: Texture2D
var _tex_slot_sel: Texture2D
var _prev_item_count: int = 0

const WALL_NAMES := ["СЕВЕР (N)", "ВОСТОК (E)", "ЮГ (S)", "ЗАПАД (W)"]


func _ready() -> void:
	_tex_slot = ResourceLoader.load("res://assets/ui/ui_inv_slot.png")
	_tex_slot_sel = ResourceLoader.load("res://assets/ui/ui_inv_slot_selected.png")

	btn_turn_left.pressed.connect(func(): turn_left_pressed.emit())
	btn_turn_right.pressed.connect(func(): turn_right_pressed.emit())
	_bind_arrow_hover(btn_turn_left, -4.0)
	_bind_arrow_hover(btn_turn_right, 4.0)

	_build_inventory_slots()
	InventoryManager.inventory_changed.connect(_refresh_inventory)
	InventoryManager.item_selected.connect(_on_item_selected)
	_prev_item_count = InventoryManager.items.size()
	_refresh_inventory()


func _bind_arrow_hover(btn: TextureButton, dx: float) -> void:
	var base_x := btn.position.x
	btn.mouse_entered.connect(func():
		var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(btn, "scale", Vector2(1.14, 1.14), 0.14)
		tw.tween_property(btn, "position:x", base_x + dx, 0.14)
	)
	btn.mouse_exited.connect(func():
		var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(btn, "scale", Vector2.ONE, 0.14)
		tw.tween_property(btn, "position:x", base_x, 0.14)
	)


func _build_inventory_slots() -> void:
	for child in slots_container.get_children():
		child.queue_free()
	_slot_buttons.clear()
	_slot_icons.clear()

	for i in range(8):
		var slot := TextureButton.new()
		slot.custom_minimum_size = Vector2(76, 76)
		slot.pivot_offset = Vector2(38, 38)
		slot.ignore_texture_size = true
		slot.stretch_mode = TextureButton.STRETCH_SCALE
		slot.texture_normal = _tex_slot
		slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		var icon := TextureRect.new()
		icon.set_anchors_preset(Control.PRESET_FULL_RECT)
		icon.offset_left = 8
		icon.offset_top = 8
		icon.offset_right = -8
		icon.offset_bottom = -8
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(icon)

		var idx := i
		slot.pressed.connect(func(): _on_slot_pressed(idx))
		slot.gui_input.connect(func(ev: InputEvent): _on_slot_gui_input(idx, ev))
		slot.mouse_entered.connect(func():
			if idx < InventoryManager.items.size():
				var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tw.tween_property(slot, "scale", Vector2(1.08, 1.08), 0.11)
		)
		slot.mouse_exited.connect(func():
			var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			tw.tween_property(slot, "scale", Vector2.ONE, 0.11)
		)
		slots_container.add_child(slot)
		_slot_buttons.append(slot)
		_slot_icons.append(icon)


func _refresh_inventory() -> void:
	var items := InventoryManager.items
	var added_new := items.size() > _prev_item_count
	_prev_item_count = items.size()
	for i in range(8):
		var btn := _slot_buttons[i]
		var icon := _slot_icons[i]
		if i < items.size():
			var item_id := items[i]
			var info := InventoryManager.get_item_info(item_id)
			var icon_path := str(info.get("icon", ""))
			icon.texture = ResourceLoader.load(icon_path) if ResourceLoader.exists(icon_path) else null
			btn.tooltip_text = "%s\n%s\n(ПКМ — осмотреть)" % [str(info.get("name", item_id)), str(info.get("description", ""))]
			btn.texture_normal = _tex_slot_sel if InventoryManager.selected_item_id == item_id else _tex_slot
			if added_new and i == items.size() - 1:
				btn.scale = Vector2(0.75, 0.75)
				var pop := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				pop.tween_property(btn, "scale", Vector2.ONE, 0.22)
		else:
			icon.texture = null
			btn.tooltip_text = ""
			btn.texture_normal = _tex_slot
	_update_hint_label()


func _on_item_selected(_id: String) -> void:
	_refresh_inventory()


func _on_slot_pressed(idx: int) -> void:
	if idx < InventoryManager.items.size():
		InventoryManager.select_item(InventoryManager.items[idx])
	else:
		InventoryManager.clear_selection()


func _on_slot_gui_input(idx: int, event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		if idx < InventoryManager.items.size():
			item_inspect_requested.emit(InventoryManager.items[idx])
			get_viewport().set_input_as_handled()


func _update_hint_label() -> void:
	var sel := InventoryManager.selected_item_id
	if sel.is_empty():
		item_hint_label.text = ""
	else:
		var info := InventoryManager.get_item_info(sel)
		item_hint_label.text = "%s — %s  [ПКМ — осмотреть]" % [str(info.get("name", sel)), str(info.get("description", ""))]


func update_wall_badge(wall_index: int, allow_turn: bool) -> void:
	if wall_index >= 0 and wall_index < WALL_NAMES.size():
		wall_label.text = WALL_NAMES[wall_index]
	# Hide wall badge on single-wall sub-rooms (e.g. Loc2_KidsRoom) so it never collides with Back buttons!
	wall_badge.visible = allow_turn
	btn_turn_left.visible = allow_turn
	btn_turn_right.visible = allow_turn


func set_arrows_modulate(col: Color) -> void:
	btn_turn_left.modulate = col
	btn_turn_right.modulate = col
