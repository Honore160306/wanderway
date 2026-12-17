extends CanvasLayer

const DIALOGUES_PATH := "res://assets/dialogues/dialogues.json"

var dialogue_data: Dictionary = {}
var is_dialogue_active := false
var _current_lines: Array[String] = []
var _current_line_index := 0
var _typewriter_tween: Tween

var _dialogue_panel: PanelContainer
var _speaker_label: Label
var _dialogue_label: RichTextLabel
var _continue_label: Label


func _ready() -> void:
	_build_interface()
	_load_dialogues()


func _unhandled_input(event: InputEvent) -> void:
	if is_dialogue_active and event.is_action_pressed("dialogue_advance"):
		get_viewport().set_input_as_handled()
		_advance_dialogue()


func start_dialogue(dialogue_id: String) -> bool:
	if is_dialogue_active:
		return false

	if not dialogue_data.has(dialogue_id):
		push_warning("Dialogue introuvable : %s" % dialogue_id)
		return false

	var entry: Dictionary = dialogue_data[dialogue_id]
	var raw_lines: Variant = entry.get("lignes", [])
	if not raw_lines is Array:
		push_warning("Les lignes du dialogue '%s' ne sont pas un tableau." % dialogue_id)
		return false

	_current_lines.clear()
	for line in raw_lines:
		if line is String:
			_current_lines.append(line)

	if _current_lines.is_empty():
		push_warning("Le dialogue '%s' ne contient aucune phrase." % dialogue_id)
		return false

	_speaker_label.text = str(entry.get("nom", ""))
	_current_line_index = 0
	is_dialogue_active = true
	_dialogue_panel.show()
	_show_current_line()
	return true


func _load_dialogues() -> void:
	if not FileAccess.file_exists(DIALOGUES_PATH):
		push_error("Fichier de dialogues introuvable : %s" % DIALOGUES_PATH)
		return

	var file := FileAccess.open(DIALOGUES_PATH, FileAccess.READ)
	if file == null:
		push_error("Impossible d'ouvrir le fichier de dialogues : %s" % DIALOGUES_PATH)
		return

	var parser := JSON.new()
	var parse_result := parser.parse(file.get_as_text())
	if parse_result != OK:
		push_error(
			"JSON des dialogues invalide à la ligne %d : %s"
			% [parser.get_error_line(), parser.get_error_message()]
		)
		return

	if not parser.data is Dictionary:
		push_error("La racine du JSON des dialogues doit être un objet.")
		return

	dialogue_data = parser.data


func _build_interface() -> void:
	_dialogue_panel = PanelContainer.new()
	_dialogue_panel.name = "BoiteDialogue"
	_dialogue_panel.anchor_left = 0.04
	_dialogue_panel.anchor_top = 0.72
	_dialogue_panel.anchor_right = 0.96
	_dialogue_panel.anchor_bottom = 0.97
	_dialogue_panel.offset_left = 0.0
	_dialogue_panel.offset_top = 0.0
	_dialogue_panel.offset_right = 0.0
	_dialogue_panel.offset_bottom = 0.0
	_dialogue_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dialogue_panel.hide()

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.055, 0.075, 0.12, 0.96)
	panel_style.border_color = Color(0.78, 0.84, 0.96, 1.0)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(12)
	panel_style.content_margin_left = 22.0
	panel_style.content_margin_top = 14.0
	panel_style.content_margin_right = 22.0
	panel_style.content_margin_bottom = 12.0
	_dialogue_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(_dialogue_panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 4)
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dialogue_panel.add_child(layout)

	_speaker_label = Label.new()
	_speaker_label.add_theme_font_size_override("font_size", 19)
	_speaker_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.42))
	_speaker_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(_speaker_label)

	_dialogue_label = RichTextLabel.new()
	_dialogue_label.custom_minimum_size = Vector2(0, 76)
	_dialogue_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_label.scroll_active = false
	_dialogue_label.add_theme_font_size_override("normal_font_size", 22)
	_dialogue_label.add_theme_color_override("default_color", Color(0.96, 0.97, 1.0))
	_dialogue_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(_dialogue_label)

	_continue_label = Label.new()
	_continue_label.text = "Appuie sur E pour continuer  ▼"
	_continue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_continue_label.add_theme_font_size_override("font_size", 14)
	_continue_label.add_theme_color_override("font_color", Color(0.72, 0.79, 0.91))
	_continue_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(_continue_label)


func _show_current_line() -> void:
	if _typewriter_tween != null and _typewriter_tween.is_running():
		_typewriter_tween.kill()

	var line := _current_lines[_current_line_index]
	_dialogue_label.text = line
	_dialogue_label.visible_characters = 0
	_typewriter_tween = create_tween()
	_typewriter_tween.tween_property(
		_dialogue_label,
		"visible_characters",
		line.length(),
		maxf(float(line.length()) * 0.028, 0.12)
	)


func _advance_dialogue() -> void:
	var total_characters := _dialogue_label.get_total_character_count()
	if _dialogue_label.visible_characters < total_characters:
		if _typewriter_tween != null and _typewriter_tween.is_running():
			_typewriter_tween.kill()
		_dialogue_label.visible_characters = total_characters
		return

	_current_line_index += 1
	if _current_line_index >= _current_lines.size():
		_finish_dialogue()
		return

	_show_current_line()


func _finish_dialogue() -> void:
	if _typewriter_tween != null and _typewriter_tween.is_running():
		_typewriter_tween.kill()
	is_dialogue_active = false
	_dialogue_panel.hide()
	_current_lines.clear()
	_current_line_index = 0
