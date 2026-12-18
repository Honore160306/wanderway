extends Control

@onready var replay_button: Button = %ReplayButton


func _ready() -> void:
	replay_button.pressed.connect(_replay)


func _replay() -> void:
	get_tree().change_scene_to_file("res://scenes/scene 3/scene3 (2).tscn")
