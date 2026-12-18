extends Node3D

@export var lieu := ""

const POSITIONS := {
	"scene1": [Vector3(-10, 9, 12), Vector3(10, 9, 12), Vector3(0, 9, 4)],
	"scene2": [Vector3(-7, 3, 0), Vector3(5, 3, 8), Vector3(0, 3, -10)],
	"scene3": [Vector3(12, 3, 10), Vector3(5, 3, 0), Vector3(20, 3, 0)],
}
const OBJETS := {
	"scene1": ["Livre", "Clé", "Casque"],
	"scene2": ["Panneau", "Bouteille", "Sac"],
	"scene3": ["Clé USB", "Stylo", "Livre"],
}

var _joueur: Node3D
var _objets: Array[MeshInstance3D] = []
var _label: Label

func _ready() -> void:
	initialiser_scene()

func initialiser_scene() -> void:
	_joueur = get_node_or_null("player")
	if _joueur:
		_joueur.add_to_group("joueur")
	var couche := CanvasLayer.new()
	couche.layer = 10
	add_child(couche)
	_label = Label.new()
	_label.position = Vector2(40, 40)
	_label.add_theme_font_size_override("font_size", 28)
	couche.add_child(_label)
	_maj_hud()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1, 0.72, 0.15)
	mat.emission_enabled = true
	mat.emission = Color(1, 0.45, 0.05)
	for i in POSITIONS[lieu].size():
		var objet := MeshInstance3D.new()
		objet.name = OBJETS[lieu][i]
		objet.position = POSITIONS[lieu][i]
		objet.scale = Vector3.ONE * 0.35
		objet.mesh = SphereMesh.new()
		objet.material_override = mat
		objet.visible = false
		add_child(objet)
		_objets.append(objet)
		if GameState.objet_cache_trouve(lieu, str(i)):
			objet.queue_free()
	if lieu == "scene1":
		_creer_lampe()
	if lieu != "scene2" and not GameState.objets_cache_fini(lieu):
		Dialogue.jouer("objets_cache_" + lieu)

func _process(_delta: float) -> void:
	if not _joueur:
		return
	for i in _objets.size():
		var objet := _objets[i]
		if objet.is_queued_for_deletion():
			continue
		if GameState.objet_cache_trouve(lieu, str(i)):
			objet.queue_free()
			continue
		var distance := _joueur.global_position.distance_to(objet.global_position)
		objet.visible = distance < 5.0
		if distance < 2.0 and Input.is_action_just_pressed("interagir"):
			GameState.trouver_objet_cache(lieu, str(i))
			objet.queue_free()
			_maj_hud()
			var texte: String = "Objet trouvé : " + OBJETS[lieu][i]
			if GameState.objets_cache_fini(lieu):
				texte = "Tu as trouvé les trois objets cachés !"
			Dialogue.dire("Narrateur", texte)

func _maj_hud() -> void:
	_label.text = "Objets cachés : %d/3" % GameState.nombre_objets_cache(lieu)

func _creer_lampe() -> void:
	var lampe := SpotLight3D.new()
	lampe.light_energy = 4.0
	lampe.spot_range = 14.0
	lampe.spot_angle = 35.0
	lampe.shadow_enabled = true
	lampe.position = Vector3(0, 1.2, 0)
	_joueur.add_child(lampe)
	var soleil := get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if soleil:
		soleil.light_energy = 0.08
	var monde := get_node_or_null("WorldEnvironment") as WorldEnvironment
	if monde and monde.environment:
		monde.environment.ambient_light_energy = 0.08
	var omni := get_node_or_null("environnement/OmniLight3D") as OmniLight3D
	if omni:
		omni.light_energy = 0.1
