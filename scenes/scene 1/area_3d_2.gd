
extends Area3D

const LUCAS_MOVEMENT_SCRIPT = preload("res://scripts/scene 3/player.gd")

var dialogue_deja_lance := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if not body is CharacterBody3D or body.get_script() != LUCAS_MOVEMENT_SCRIPT:
		return
	if dialogue_deja_lance:
		return

	if DialogueManager.start_dialogue("cuisine-grandmere"):
		dialogue_deja_lance = true
