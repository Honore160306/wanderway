extends CharacterBody3D

const SPEED = 16.0
const JUMP_VELOCITY = 15.0
const GRAVITE = 30.0

@onready var ray_cast_3d: RayCast3D = $RayCast3D
@onready var npc: CharacterBody3D = $"../npc"

func _physics_process(delta: float) -> void:

	if not is_on_floor():
		velocity.y -= GRAVITE * delta

	if Input.is_action_just_pressed("space") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	if Input.is_action_just_pressed("action") and ray_cast_3d.is_colliding():
		if ray_cast_3d.get_collider() == npc:
			get_tree().change_scene_to_file("res://scenes/scene 3/scene3 (2).tscn")

	move_and_slide()
