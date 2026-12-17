
extends Area3D

var dialogue_deja_lance := false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body is CharacterBody3D and not dialogue_deja_lance:
		dialogue_deja_lance = true
		print("Bébé : Bonjour ! Tu peux venir m'aider ?")
