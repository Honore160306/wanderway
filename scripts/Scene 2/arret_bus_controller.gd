extends Node3D

@export_file("*.tscn") var scene_poursuite := "res://scenes/scene 2/scene2_2.tscn"

@onready var lucas: Node3D = get_node("../player")
@onready var receveur: Node3D = get_node("../npc")


func _ready() -> void:
	await get_tree().create_timer(1.0).timeout 
	await Dialogue.jouer("arret-bus-arrivee")
	await Dialogue.jouer("rue_arret_bus")
	var arrivee := receveur.global_position + Vector3(-2.2, 0, 0)
	arrivee.y = lucas.global_position.y
	var marche := create_tween()
	marche.tween_property(lucas, "global_position", arrivee, 2.5)
	await marche.finished
	await Dialogue.jouer("arret-bus-lucas")
	GameState.minijeu_en_cours = "esquive"
	GameState.tentatives_esquive = 3
	Transition.aller_vers(scene_poursuite)
