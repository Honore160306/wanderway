extends Area3D

signal rattrape

@export var vitesse := 14.0
#@onready var ray_cast_3d: RayCast3D = $RayCast3D
#var gauche = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	global_position.z -= vitesse * delta
	
	#if ray_cast_3d.is_colliding():
		#if gauche:
			#global_position.x += 20
		#else:
			#global_position.x -= 20

func _on_body_entered(corps: Node3D) -> void:
	if corps.is_in_group("joueur"):
		rattrape.emit()
