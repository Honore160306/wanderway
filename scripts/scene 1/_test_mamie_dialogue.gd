extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var manager: Node = root.get_node("DialogueManager")
	assert(manager.dialogue_data.has("cuisine-grandmere"), "Dialogue de Mamie non chargé")
	var packed := load("res://scenes/scene 1/scene2.tscn") as PackedScene
	assert(packed != null, "Scène cuisine introuvable")
	var scene := packed.instantiate()
	root.add_child(scene)
	current_scene = scene
	var player := scene.get_node("player") as CharacterBody3D
	var second_player := scene.get_node("player2") as CharacterBody3D
	var trigger := scene.get_node("Bebed/ZoneDialogue") as Area3D
	second_player.set_physics_process(false)
	second_player.global_position = Vector3(30.0, 20.0, 30.0)
	player.global_position = trigger.global_position
	print("scene=", current_scene.name, " player_script=", player.get_script(), " expected=", load("res://scripts/scene 1/player_cuisine.gd"))
	print("player_name=", player.name, " player_eq=", player.name == &"player", " player2_eq=", player.name == &"player2", " valid=", is_instance_valid(player), " char=", player is CharacterBody3D, " predicate=", trigger._is_lucas(player), " trigger_script=", trigger.get_script())
	print("player_pos=", player.global_position, " trigger_pos=", trigger.global_position, " distance=", player.global_position.distance_to(trigger.global_position))
	print("found_bodies=", current_scene.find_children("*", "CharacterBody3D", true, false).size(), " trigger_processing=", trigger.is_physics_processing())
	print("is_lucas=", trigger._is_lucas(player), " radius_distance=", player.global_position.distance_to(trigger.global_position))
	trigger._physics_process(0.016)
	await physics_frame
	await physics_frame
	assert(manager.is_dialogue_active, "Entrer dans la zone ne lance pas le dialogue")
	assert(manager._speaker_label.text == "Mamie", "Nom de Mamie absent")
	assert(manager._current_lines.size() == 3, "Répliques de Mamie absentes")
	var advance := InputEventAction.new()
	advance.action = "dialogue_advance"
	advance.pressed = true
	manager._unhandled_input(advance)
	assert(manager._dialogue_label.visible_characters == manager._dialogue_label.get_total_character_count(), "E ne révèle pas le texte")
	manager._unhandled_input(advance)
	assert(manager._current_line_index == 1, "E ne passe pas à la phrase suivante")
	for expected_index in [2]:
		manager._dialogue_label.visible_characters = manager._dialogue_label.get_total_character_count()
		manager._advance_dialogue()
		assert(manager._current_line_index == expected_index, "Phrase suivante absente")
	manager._dialogue_label.visible_characters = manager._dialogue_label.get_total_character_count()
	manager._advance_dialogue()
	assert(not manager.is_dialogue_active and not manager._dialogue_panel.visible, "La boîte ne se ferme pas à la fin")
	print("PASS: entrée de Lucas, dialogue Mamie, E révèle/avance, fermeture finale")
	quit()
