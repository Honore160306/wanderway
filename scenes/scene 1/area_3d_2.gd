
extends Area3D

var dialogue_deja_lance := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(_delta: float) -> void:
	if dialogue_deja_lance or DialogueManager.is_dialogue_active:
		return

	var current_scene := get_tree().current_scene
	if current_scene == null:
		return

	for node in current_scene.find_children("*", "CharacterBody3D", true, false):
		var body := node as CharacterBody3D
		if _is_lucas(body) and body.global_position.distance_to(global_position) <= 3.5:
			_start_grandma_dialogue()
			return


func _on_body_entered(body: Node3D) -> void:
	if not body is CharacterBody3D or not _is_lucas(body):
		return
	_start_grandma_dialogue()


func _is_lucas(body: CharacterBody3D) -> bool:
	return is_instance_valid(body) and (body.name == &"player" or body.name == &"player2")


func _start_grandma_dialogue() -> void:
	if dialogue_deja_lance or DialogueManager.is_dialogue_active:
		return
	if DialogueManager.start_dialogue("cuisine-grandmere"):
		dialogue_deja_lance = true
