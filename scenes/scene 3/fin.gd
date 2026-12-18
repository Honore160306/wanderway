extends Control

@onready var replay_button: Button = %ReplayButton


func _ready() -> void:
	replay_button.pressed.connect(_replay)


func _replay() -> void:
	GameState.reinitialiser()
	get_tree().change_scene_to_file("res://scenes/scene 1/scene1.tscn")
