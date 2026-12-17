
extends CharacterBody3D

const SPEED = 20.0
const JUMP_VELOCITY = 15.0
const GRAVITE = 30.0

func _physics_process(delta: float) -> void:
	# Gravité : fait descendre le personnage
	if not is_on_floor():
		velocity.y -= GRAVITE * delta

	# Le gestionnaire de dialogue bloque temporairement les commandes du joueur.
	if DialogueManager.is_dialogue_active:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return

	# Saut
	if Input.is_action_just_pressed("space") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Déplacement
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
