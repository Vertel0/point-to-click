extends CanvasLayer

var _lines: Dictionary = {}
var _panel: PanelContainer
var _label: RichTextLabel
var _hide_timer: Timer
var _current_speaker: String = ""
var _current_text: String = ""
var _current_color: String = "#DCE8F5"
var _aphasia_tick: float = 0.0

const GLYPHS := "#%@*?!~+=§&№"


func _ready() -> void:
	layer = 96
	_load_subtitles()
	_build_ui()


func _load_subtitles() -> void:
	var path := "res://data/subtitles.json"
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			_lines = parsed


func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.name = "SubtitlePanel"
	_panel.position = Vector2(180, 850)
	_panel.size = Vector2(1560, 80)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.visible = false

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(10.0 / 255.0, 10.0 / 255.0, 14.0 / 255.0, 0.84)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	_panel.add_theme_stylebox_override("panel", sb)

	_label = RichTextLabel.new()
	_label.bbcode_enabled = true
	_label.fit_content = true
	_label.scroll_active = false
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.add_theme_font_size_override("normal_font_size", 26)
	_label.add_theme_font_size_override("bold_font_size", 26)
	_panel.add_child(_label)
	add_child(_panel)

	_hide_timer = Timer.new()
	_hide_timer.one_shot = true
	_hide_timer.timeout.connect(_on_hide_timeout)
	add_child(_hide_timer)


func _process(delta: float) -> void:
	if not _panel.visible:
		return
	if has_node("/root/GlitchManager") and GlitchManager.aphasia_active:
		_aphasia_tick += delta
		if _aphasia_tick >= 0.09:
			_aphasia_tick = 0.0
			_render_text(true)


func get_vo_entry(vo_id: String) -> Dictionary:
	if _lines.is_empty():
		_load_subtitles()
	return _lines.get(vo_id, {})


func show_line(vo_id: String) -> void:
	var entry := get_vo_entry(vo_id)
	if entry.is_empty():
		push_warning("SubtitleManager: missing vo_id " + vo_id)
		return
	show_custom(
		str(entry.get("speaker", "")),
		str(entry.get("text", "")),
		str(entry.get("color", "#DCE8F5")),
		float(entry.get("duration", 3.0))
	)


func show_custom(speaker: String, text: String, color_hex: String = "#DCE8F5", duration: float = 3.0) -> void:
	_current_speaker = speaker
	_current_text = text
	_current_color = color_hex
	var scrambled := has_node("/root/GlitchManager") and GlitchManager.aphasia_active
	_render_text(scrambled)
	_panel.visible = true
	_hide_timer.start(max(1.2, duration))


func refresh_aphasia_state() -> void:
	if _panel.visible:
		var scrambled := has_node("/root/GlitchManager") and GlitchManager.aphasia_active
		_render_text(scrambled)


func hide_immediately() -> void:
	_hide_timer.stop()
	_panel.visible = false


func _render_text(scrambled: bool) -> void:
	var shown_speaker := _scramble(_current_speaker) if scrambled else _current_speaker
	var shown_text := _scramble(_current_text) if scrambled else _current_text
	if shown_speaker.is_empty():
		_label.text = "[center][color=%s]%s[/color][/center]" % [_current_color, shown_text]
	else:
		_label.text = "[center][b][color=%s]%s:[/color][/b] %s[/center]" % [_current_color, shown_speaker, shown_text]


func _scramble(src: String) -> String:
	var out := ""
	for i in range(src.length()):
		var ch := src.substr(i, 1)
		if ch == " " or ch == "…" or ch == "." or ch == ",":
			out += ch
		else:
			out += GLYPHS.substr(randi() % GLYPHS.length(), 1)
	return out


func _on_hide_timeout() -> void:
	_panel.visible = false
