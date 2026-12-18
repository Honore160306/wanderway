extends Area3D

@export var vitesse := 10.0
@export var direction := Vector3.BACK
@export var distance_activation := 90.0
@export var distance_securite := 8.0

var _roule := false

func _ready() -> void:
	add_to_group("vehicules")
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	var lucas := get_tree().get_first_node_in_group("joueur")
	if lucas and absf(global_position.z - lucas.global_position.z) < distance_activation:
		_roule = true
	if _roule and not _vehicule_devant():
		global_position += direction * vitesse * delta

func _vehicule_devant() -> bool:
	for autre in get_tree().get_nodes_in_group("vehicules"):
		if autre != self and autre is Node3D and autre.get("direction") == direction and absf(autre.global_position.x - global_position.x) < 4.0:
			var autre_3d := autre as Node3D
			var ecart: float = (autre_3d.global_position.z - global_position.z) * direction.z
			if ecart > 0.0 and ecart < distance_securite:
				return true
	return false

func _on_body_entered(corps: Node3D) -> void:
	if corps.is_in_group("joueur"):
		GameState.tentatives_esquive -= 1
		if GameState.tentatives_esquive > 0:
			get_tree().reload_current_scene.call_deferred()
		else:
			get_tree().change_scene_to_file.call_deferred("res://scenes/scene 2/scene2.tscn")
