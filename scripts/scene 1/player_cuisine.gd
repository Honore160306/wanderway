extends CharacterBody3D

const SPEED := 16.0
const JUMP_VELOCITY := 15.0
const GRAVITY := 30.0

var dialogue_manager: Node


func _ready() -> void:
	dialogue_manager = get_node_or_null("/root/DialogueManager")


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	if dialogue_manager != null and dialogue_manager.is_dialogue_active:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return

	if Input.is_action_just_pressed("space") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)
		velocity.z = move_toward(velocity.z, 0.0, SPEED)

	_try_existing_npc_interaction()
	move_and_slide()


func _try_existing_npc_interaction() -> void:
	if not Input.is_action_just_pressed("action"):
		return
	var ray_cast := get_node_or_null("RayCast3D") as RayCast3D
	var npc := get_node_or_null("../npc") as CharacterBody3D
	if ray_cast != null and npc != null and ray_cast.is_colliding():
		if ray_cast.get_collider() == npc:
			get_tree().change_scene_to_file("res://scenes/scene 3/scene3 (2).tscn")
