extends Node3D

const PLAYER_PATH: NodePath = ^"../player2"
const TRIAGE_MUSIC: AudioStream = preload("res://assets/music/triage_scene1.mp3")
const SORT_SOUND: AudioStream = preload("res://assets/music/Bonus ling.mp3")
const SCORE_CORRECT := 10
const PENALTY_WRONG := 5
const CHALLENGE_TIME_LIMIT := 60.0
const FINISH_DIALOGUE_ID := "cuisine-grandmere-fin"
const BABY_DIALOGUE_ID := "cuisine-bebe"
const NEXT_SCENE := "res://scenes/scene 2/scene2.tscn"
const TIMEOUT_SCENE := "res://scenes/scene 2/scene2_2.tscn"
const BASKET_PATHS := {
	"blanc": ^"../environnement/decort/Pannier1",
	"bleu": ^"../environnement/decort/Pannier2",
	"fonce": ^"../environnement/decort/Pannier3"
}
const CLOTHING_POSITIONS := [
	Vector3(-3.0, 2.0, -8.0), Vector3(-1.0, 2.0, -8.5), Vector3(1.0, 2.0, -8.0),
	Vector3(3.0, 2.0, -8.5), Vector3(5.0, 2.0, -8.0), Vector3(-3.0, 2.0, -11.0),
	Vector3(-1.0, 2.0, -11.5), Vector3(1.0, 2.0, -11.0), Vector3(3.0, 2.0, -11.5),
	Vector3(5.0, 2.0, -11.0), Vector3(-1.0, 2.0, -15.0), Vector3(3.0, 2.0, -15.0)
]
const ITEM_COLORS := {
	"blanc": Color(0.94, 0.94, 0.88),
	"bleu": Color(0.18, 0.48, 0.94),
	"fonce": Color(0.15, 0.17, 0.22)
}
const ITEM_CATEGORIES := ["blanc", "bleu", "fonce", "blanc", "bleu", "fonce", "blanc", "bleu", "fonce", "blanc", "bleu", "fonce"]

var player: CharacterBody3D
var _interaction_anchor: Node3D
var dialogue_manager: Node
var _music_player: AudioStreamPlayer
var held_item: Area3D
var score := 0
var remaining_clothes := 0
var _time_remaining := CHALLENGE_TIME_LIMIT
var challenge_completed := false
var _nearby_clothes: Array[Area3D] = []
var _nearby_baskets: Array[Area3D] = []
var _feedback_time := 0.0
var _score_label: Label
var _remaining_label: Label
var _timer_label: Label
var _displayed_time_seconds := -1
var _prompt_label: Label
var _feedback_label: Label
var _finish_panel: PanelContainer
var _finish_label: Label


func _ready() -> void:
	player = get_node_or_null(PLAYER_PATH) as CharacterBody3D
	dialogue_manager = get_node_or_null("/root/DialogueManager")
	if player == null:
		push_error("Tri du linge : joueur introuvable (%s)." % PLAYER_PATH)
		return
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusiqueTriage"
	_music_player.stream = TRIAGE_MUSIC
	add_child(_music_player)
	_music_player.play()
	_interaction_anchor = player.find_child("MeshInstance3D", true, false) as Node3D
	if _interaction_anchor == null:
		_interaction_anchor = player
	player.collision_layer |= 1 << 0
	player.collision_mask |= 1 << 0

	_build_hud()
	_connect_existing_baskets()
	_spawn_clothes()
	_update_hud()
	print("Défi linge prêt : %d vêtements, 3 paniers existants." % remaining_clothes)


func _process(delta: float) -> void:
	if player == null:
		return
	if not challenge_completed:
		_time_remaining = maxf(_time_remaining - delta, 0.0)
		_update_timer()
		if _time_remaining <= 0.0:
			_expire_challenge()
			return
	if _feedback_time > 0.0:
		_feedback_time = maxf(_feedback_time - delta, 0.0)
		if _feedback_time == 0.0 and not challenge_completed:
			_feedback_label.text = ""
	_refresh_proximity()
	_update_prompt()


func _refresh_proximity() -> void:
	if player == null or challenge_completed:
		return
	_nearby_baskets.clear()
	for basket in get_tree().get_nodes_in_group("laundry_baskets"):
		var basket_area := basket as Area3D
		if basket_area != null and _horizontal_distance_squared(_interaction_anchor.global_position, basket_area.global_position) <= 3.25 * 3.25:
			_nearby_baskets.append(basket_area)

	if held_item != null:
		return
	_nearby_clothes.clear()
	for clothing in get_tree().get_nodes_in_group("laundry_clothes"):
		var clothing_area := clothing as Area3D
		if (
			clothing_area != null
			and is_instance_valid(clothing_area)
			and not bool(clothing_area.get_meta("sorted", false))
			and _horizontal_distance_squared(_interaction_anchor.global_position, clothing_area.global_position) <= 2.0 * 2.0
		):
			_nearby_clothes.append(clothing_area)


func _unhandled_input(event: InputEvent) -> void:
	if challenge_completed:
		return
	if dialogue_manager != null and dialogue_manager.is_dialogue_active:
		return
	if event.is_action_pressed("action") and not event.is_echo():
		get_viewport().set_input_as_handled()
		_try_interact()


func _connect_existing_baskets() -> void:
	var categories: Array[String] = ["blanc", "bleu", "fonce"]
	for category in categories:
		var visual := get_node_or_null(BASKET_PATHS[category]) as Node3D
		if visual == null:
			push_error("Panier existant introuvable : %s" % BASKET_PATHS[category])
			continue
		var area := Area3D.new()
		area.name = "ZoneDepot_%s" % category.capitalize()
		area.add_to_group("laundry_baskets")
		area.set_meta("category", category)
		area.collision_layer = 1 << 2
		area.collision_mask = 1 << 0
		var shape_node := CollisionShape3D.new()
		var sphere := SphereShape3D.new()
		sphere.radius = 2.2
		shape_node.position.y = 0.7
		shape_node.shape = sphere
		area.add_child(shape_node)
		area.body_entered.connect(_on_area_body_entered.bind(area))
		area.body_exited.connect(_on_area_body_exited.bind(area))
		add_child(area)
		area.global_position = visual.global_position


func _spawn_clothes() -> void:
	remaining_clothes = ITEM_CATEGORIES.size()
	for index in range(ITEM_CATEGORIES.size()):
		var category: String = ITEM_CATEGORIES[index]
		var item := _make_clothing(category, index)
		add_child(item)
		item.global_position = CLOTHING_POSITIONS[index]


func _make_clothing(category: String, index: int) -> Area3D:
	var item := Area3D.new()
	item.name = "Vetement_%02d_%s" % [index + 1, category]
	item.add_to_group("laundry_clothes")
	item.set_meta("category", category)
	item.set_meta("sorted", false)
	item.collision_layer = 1 << 2
	item.collision_mask = 1 << 0
	item.body_entered.connect(_on_area_body_entered.bind(item))
	item.body_exited.connect(_on_area_body_exited.bind(item))

	var trigger := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 1.0
	trigger.shape = sphere
	item.add_child(trigger)

	var color: Color = ITEM_COLORS[category]
	var cloth_material := _material(color)
	_add_shirt_piece(item, "CorpsPlie", Vector3(0.62, 0.10, 0.58), Vector3.ZERO, cloth_material)
	_add_shirt_piece(item, "MancheGauche", Vector3(0.25, 0.08, 0.30), Vector3(-0.39, 0.01, 0.02), cloth_material)
	_add_shirt_piece(item, "MancheDroite", Vector3(0.25, 0.08, 0.30), Vector3(0.39, 0.01, 0.02), cloth_material)
	_add_shirt_piece(item, "Col", Vector3(0.15, 0.04, 0.13), Vector3(0.0, 0.07, -0.07), _material(color.lightened(0.17)))
	return item


func _on_area_body_entered(body: Node3D, area: Area3D) -> void:
	if body != player or not is_instance_valid(area):
		return
	if area.is_in_group("laundry_clothes") and not _nearby_clothes.has(area):
		_nearby_clothes.append(area)
	elif area.is_in_group("laundry_baskets") and not _nearby_baskets.has(area):
		_nearby_baskets.append(area)
	_update_prompt()


func _on_area_body_exited(body: Node3D, area: Area3D) -> void:
	if body != player:
		return
	_nearby_clothes.erase(area)
	_nearby_baskets.erase(area)
	_update_prompt()


func _try_interact() -> void:
	_prune_areas()
	var basket := _nearest_area(_nearby_baskets)
	if held_item != null:
		if basket != null:
			_sort_item(basket)
		return
	var clothing := _nearest_area(_nearby_clothes)
	if clothing != null:
		_pick_up_item(clothing)


func _pick_up_item(item: Area3D) -> void:
	if not is_instance_valid(item) or bool(item.get_meta("sorted", false)):
		return
	held_item = item
	_nearby_clothes.erase(item)
	item.monitoring = false
	item.collision_layer = 0
	item.collision_mask = 0
	item.reparent(_interaction_anchor, false)
	item.position = Vector3(0.0, 0.15, -0.75)
	item.rotation = Vector3.ZERO
	_feedback_label.text = "Vêtement récupéré ! Approche-toi d'un panier."
	_feedback_time = 2.0
	_update_prompt()


func _sort_item(basket: Area3D) -> void:
	if held_item == null or not is_instance_valid(held_item):
		return
	var expected := str(held_item.get_meta("category", ""))
	var selected := str(basket.get_meta("category", ""))
	if expected != selected:
		score -= PENALTY_WRONG
		_feedback_label.text = "Mauvais panier, réessaie !  −%d points" % PENALTY_WRONG
		_feedback_label.add_theme_color_override("font_color", Color(1.0, 0.38, 0.34))
		_feedback_time = 2.5
		_drop_item_for_retry(basket)
		_update_hud()
		_update_prompt()
		return

	var sorted_item := held_item
	held_item = null
	_play_sort_sound()
	score += SCORE_CORRECT
	remaining_clothes = maxi(remaining_clothes - 1, 0)
	sorted_item.set_meta("sorted", true)
	sorted_item.queue_free()
	_feedback_label.text = "Bravo ! Bon tri !  +%d points" % SCORE_CORRECT
	_feedback_label.add_theme_color_override("font_color", Color(0.37, 0.9, 0.59))
	_feedback_time = 2.5
	_update_hud()
	if remaining_clothes == 0:
		_finish_challenge()


func _play_sort_sound() -> void:
	var sound_player := AudioStreamPlayer.new()
	sound_player.stream = SORT_SOUND
	sound_player.finished.connect(sound_player.queue_free)
	add_child(sound_player)
	sound_player.play()


func _drop_item_for_retry(item: Area3D) -> void:
	if held_item == null or not is_instance_valid(held_item):
		return
	var dropped_item := held_item
	held_item = null
	dropped_item.reparent(self, false)
	dropped_item.global_position = item.global_position + Vector3(0.0, 0.0, 1.7)
	dropped_item.rotation = Vector3.ZERO
	dropped_item.monitoring = true
	dropped_item.collision_layer = 1 << 2
	dropped_item.collision_mask = 1 << 0


func _finish_challenge() -> void:
	challenge_completed = true
	player.set_physics_process(false)
	_finish_panel.show()
	_finish_label.text = "Félicitations Lucas ! Tu as terminé le tri du linge !\nScore final : %d points" % score
	_prompt_label.text = "Défi terminé"
	_feedback_label.text = "Mamie te remercie pour ton aide."
	_feedback_time = 0.0
	get_tree().create_timer(1.2).timeout.connect(_play_completion_dialogues)


func _expire_challenge() -> void:
	challenge_completed = true
	player.set_physics_process(false)
	if _music_player != null:
		_music_player.stop()
	GameState.minijeu_en_cours = "esquive"
	GameState.tentatives_esquive = 3
	Transition.aller_vers(TIMEOUT_SCENE)


func _play_completion_dialogues() -> void:
	var grandmother_finished: bool = await _play_dialogue_and_wait(FINISH_DIALOGUE_ID)
	if not grandmother_finished:
		player.set_physics_process(true)
		return

	var baby_finished: bool = await _play_dialogue_and_wait(BABY_DIALOGUE_ID)
	if not baby_finished:
		player.set_physics_process(true)
		return

	Transition.aller_vers(NEXT_SCENE)


func _play_dialogue_and_wait(dialogue_id: String) -> bool:
	if dialogue_manager == null:
		push_error("Dialogue indisponible pour la fin du tri : DialogueManager introuvable.")
		return false

	while dialogue_manager.is_dialogue_active:
		await get_tree().process_frame

	if not dialogue_manager.start_dialogue(dialogue_id):
		push_error("Impossible de lancer le dialogue de fin : %s." % dialogue_id)
		return false

	while dialogue_manager.is_dialogue_active:
		await get_tree().process_frame

	return true


func _nearest_area(areas: Array[Area3D]) -> Area3D:
	var nearest: Area3D
	var nearest_distance := INF
	for area in areas:
		if is_instance_valid(area):
			var distance := _horizontal_distance_squared(_interaction_anchor.global_position, area.global_position)
			if distance < nearest_distance:
				nearest = area
				nearest_distance = distance
	return nearest


func _horizontal_distance_squared(from_position: Vector3, to_position: Vector3) -> float:
	var difference := Vector2(from_position.x - to_position.x, from_position.z - to_position.z)
	return difference.length_squared()


func _prune_areas() -> void:
	for index in range(_nearby_clothes.size() - 1, -1, -1):
		if not is_instance_valid(_nearby_clothes[index]):
			_nearby_clothes.remove_at(index)
	for index in range(_nearby_baskets.size() - 1, -1, -1):
		if not is_instance_valid(_nearby_baskets[index]):
			_nearby_baskets.remove_at(index)


func _update_prompt() -> void:
	if _prompt_label == null or challenge_completed or player == null:
		return
	_prune_areas()
	if held_item != null:
		var basket := _nearest_area(_nearby_baskets)
		if basket != null:
			_prompt_label.text = "Appuie sur E pour déposer le vêtement dans le panier %s" % _display_category(str(basket.get_meta("category", "")))
		else:
			_prompt_label.text = "Approche-toi d'un panier pour déposer le vêtement"
		return
	var clothing := _nearest_area(_nearby_clothes)
	if clothing != null:
		_prompt_label.text = "Appuie sur E pour prendre le vêtement %s" % _display_category(str(clothing.get_meta("category", "")))
	else:
		_prompt_label.text = "Approche-toi d'un vêtement"


func _update_hud() -> void:
	if _score_label != null:
		_score_label.text = "SCORE  %d" % score
		_remaining_label.text = "LINGE RESTANT  %d" % remaining_clothes


func _update_timer() -> void:
	var seconds_remaining := ceili(_time_remaining)
	if seconds_remaining == _displayed_time_seconds:
		return
	_displayed_time_seconds = seconds_remaining
	_timer_label.text = "TEMPS RESTANT  %02d s" % seconds_remaining
	var color := Color(1.0, 0.42, 0.35) if seconds_remaining <= 10 else Color(0.95, 0.96, 1.0)
	_timer_label.add_theme_color_override("font_color", color)


func _display_category(category: String) -> String:
	match category:
		"blanc":
			return "blanc"
		"bleu":
			return "bleu"
		"fonce":
			return "foncé"
		_:
			return category


func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "InterfaceTriLinge"
	add_child(canvas)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(root)

	var score_panel := PanelContainer.new()
	score_panel.position = Vector2(26.0, 24.0)
	score_panel.custom_minimum_size = Vector2(340.0, 142.0)
	score_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	score_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.045, 0.075, 0.12, 0.92), Color(0.35, 0.68, 0.84)))
	root.add_child(score_panel)
	var score_layout := VBoxContainer.new()
	score_layout.add_theme_constant_override("separation", 6)
	score_panel.add_child(score_layout)
	var title := Label.new()
	title.text = "DÉFI BUANDERIE"
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(0.48, 0.81, 0.98))
	score_layout.add_child(title)
	_score_label = Label.new()
	_remaining_label = Label.new()
	_timer_label = Label.new()
	for label in [_score_label, _remaining_label, _timer_label]:
		label.add_theme_font_size_override("font_size", 16)
		label.add_theme_color_override("font_color", Color(0.95, 0.96, 1.0))
		score_layout.add_child(label)
	_update_timer()

	var prompt_panel := PanelContainer.new()
	prompt_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	prompt_panel.offset_left = -330.0
	prompt_panel.offset_top = -112.0
	prompt_panel.offset_right = 330.0
	prompt_panel.offset_bottom = -20.0
	prompt_panel.custom_minimum_size = Vector2(660.0, 62.0)
	prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.045, 0.075, 0.12, 0.92), Color(0.35, 0.68, 0.84)))
	root.add_child(prompt_panel)
	var prompt_layout := VBoxContainer.new()
	prompt_layout.add_theme_constant_override("separation", 3)
	prompt_panel.add_child(prompt_layout)
	_prompt_label = Label.new()
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_font_size_override("font_size", 17)
	_prompt_label.add_theme_color_override("font_color", Color(0.98, 0.98, 1.0))
	prompt_layout.add_child(_prompt_label)
	_feedback_label = Label.new()
	_feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_feedback_label.add_theme_font_size_override("font_size", 15)
	_feedback_label.add_theme_color_override("font_color", Color(0.75, 0.84, 0.92))
	prompt_layout.add_child(_feedback_label)

	_finish_panel = PanelContainer.new()
	_finish_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_finish_panel.offset_left = -300.0
	_finish_panel.offset_top = -90.0
	_finish_panel.offset_right = 300.0
	_finish_panel.offset_bottom = 90.0
	_finish_panel.custom_minimum_size = Vector2(600.0, 180.0)
	_finish_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_finish_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.09, 0.12, 0.97), Color(0.39, 0.88, 0.61)))
	root.add_child(_finish_panel)
	_finish_label = Label.new()
	_finish_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_finish_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_finish_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_finish_label.add_theme_font_size_override("font_size", 22)
	_finish_label.add_theme_color_override("font_color", Color(0.96, 0.99, 0.96))
	_finish_panel.add_child(_finish_label)
	_finish_panel.hide()


func _panel_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.content_margin_left = 18.0
	style.content_margin_right = 18.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 12.0
	return style


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	return material


func _add_shirt_piece(parent: Node3D, piece_name: String, dimensions: Vector3, position: Vector3, material: Material) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.name = piece_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh.material = material
	piece.mesh = mesh
	piece.position = position
	parent.add_child(piece)
	return piece
