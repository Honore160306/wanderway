extends Area3D

signal rattrape

@export var vitesse := 13.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	global_position.z -= vitesse * delta


func _on_body_entered(corps: Node3D) -> void:
	if corps.is_in_group("joueur"):
		rattrape.emit()
