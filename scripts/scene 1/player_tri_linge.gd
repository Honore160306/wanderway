
extends CharacterBody3D

const SPEED = 16.0
const JUMP_VELOCITY = 15.0
const GRAVITE = 30.0
@onready var character: Node3D = get_node_or_null("character") as Node3D

@onready var ray_cast_3d: RayCast3D = get_node_or_null("RayCast3D") as RayCast3D
@onready var npc: CharacterBody3D = get_node_or_null("../npc") as CharacterBody3D

@onready var animation_tree: AnimationTree = get_node_or_null("character/AnimationTree") as AnimationTree

var playback: AnimationNodeStateMachinePlayback

func _ready():
	if animation_tree != null:
		animation_tree.active = true
		playback = animation_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	Dialogue.jouer("cuisine_arrivee")

func _physics_process(delta: float) -> void:

	# Gravité
	if not is_on_floor():
		velocity.y -= GRAVITE * delta

	# Saut
	if Input.is_action_just_pressed("space") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Déplacement
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED

		if character != null:
			character.rotation.y = atan2(direction.x, direction.z)
	
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	# Animations
	if is_on_floor() and playback != null:
		if Vector2(velocity.x, velocity.z).length() > 0.1:
			if playback.get_current_node() != "mixamo_com_001":
				playback.travel("mixamo_com_001")
		else:
			if playback.get_current_node() != "mixamo_com":
				playback.travel("mixamo_com")

	if (
		Input.is_action_just_pressed("action")
		and ray_cast_3d != null
		and npc != null
		and ray_cast_3d.is_colliding()
	):
		if ray_cast_3d.get_collider() == npc:
			Dialogue.jouer("typerace-prof")
			get_tree().change_scene_to_file("res://scenes/scene 3/scene3 (2).tscn")

	move_and_slide()
