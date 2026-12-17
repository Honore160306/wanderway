extends Area3D

const PLAYER_PATH: NodePath = ^"../../player2"
const DIALOGUE_ID := "cuisine-grandmere"
const CHALLENGE_SCENE := "res://scenes/scene 1/scene3.tscn"
const INTERACTION_DISTANCE := 3.5

var player: CharacterBody3D
var grandmother: Node3D
var dialogue_manager: Node
var _player_is_nearby := false
var _dialogue_started := false
var _scene_change_started := false
var _prompt_label: Label


func _ready() -> void:
	player = get_node_or_null(PLAYER_PATH) as CharacterBody3D
	if player == null:
		push_error("Dialogue de Mamie : Lucas est introuvable (%s)." % PLAYER_PATH)
		return
	grandmother = get_parent() as Node3D
	if grandmother == null:
		push_error("Dialogue de Mamie : nœud de Mamie introuvable.")
		return

	dialogue_manager = get_node_or_null("/root/DialogueManager")
	if dialogue_manager == null:
		push_error("Dialogue de Mamie : DialogueManager introuvable.")
		return

	_build_prompt()


func _process(_delta: float) -> void:
	if player == null or dialogue_manager == null:
		return

	if _dialogue_started:
		_prompt_label.hide()
		if not dialogue_manager.is_dialogue_active and not _scene_change_started:
			_scene_change_started = true
			var change_error := get_tree().change_scene_to_file(CHALLENGE_SCENE)
			if change_error != OK:
				push_error("Impossible de charger le défi du linge : %s" % CHALLENGE_SCENE)
		return

	_player_is_nearby = _horizontal_distance_squared(
		player.global_position,
		grandmother.global_position
	) <= INTERACTION_DISTANCE * INTERACTION_DISTANCE
	_prompt_label.visible = _player_is_nearby and not dialogue_manager.is_dialogue_active


func _unhandled_input(event: InputEvent) -> void:
	if (
		not _player_is_nearby
		or _dialogue_started
		or dialogue_manager == null
		or dialogue_manager.is_dialogue_active
	):
		return

	if event.is_action_pressed("action") and not event.is_echo():
		get_viewport().set_input_as_handled()
		_dialogue_started = dialogue_manager.start_dialogue(DIALOGUE_ID)


func _build_prompt() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "InviteDialogueMamie"
	add_child(canvas)

	_prompt_label = Label.new()
	_prompt_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_prompt_label.offset_top = -76.0
	_prompt_label.offset_bottom = -28.0
	_prompt_label.text = "Appuie sur E pour parler à Mamie"
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_font_size_override("font_size", 20)
	_prompt_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	_prompt_label.add_theme_color_override("font_outline_color", Color(0.04, 0.06, 0.09, 1.0))
	_prompt_label.add_theme_constant_override("outline_size", 5)
	_prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_label.hide()
	canvas.add_child(_prompt_label)


func _horizontal_distance_squared(from_position: Vector3, to_position: Vector3) -> float:
	var difference := Vector2(from_position.x - to_position.x, from_position.z - to_position.z)
	return difference.length_squared()
