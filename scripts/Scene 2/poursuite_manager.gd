extends Minijeu3D

@export_file("*.tscn") var scene_suivante := ""
@export var musique: AudioStream
@export var vitesse_course := 16.0
@export var vitesse_cote := 10.0
@export var limite_x := 9.5
@export var z_fin := -650.0

@onready var lucas: CharacterBody3D = $player
@onready var bus = $BusJauneBlanc

var _son := AudioStreamPlayer.new()
var _temps := 0.0
var _fin := false


func _ready() -> void:
	nom_minijeu = "esquive"
	GameState.minijeu_en_cours = "esquive"
	var couche := CanvasLayer.new()
	couche.layer = 10
	add_child(couche)
	var tentative := Label.new()
	tentative.position = Vector2(40, 40)
	tentative.add_theme_font_size_override("font_size", 32)
	tentative.text = "Tentatives : %d" % GameState.tentatives_esquive
	couche.add_child(tentative)
	lucas.add_to_group("joueur")
	bus.rattrape.connect(_victoire)
	_son.stream = musique if musique else load("res://assets/music/poursuit.mp3")
	add_child(_son)
	_son.play()


func _physics_process(delta: float) -> void:
	if _fin:
		return
	_temps += delta
	var cote := Input.get_axis("gauche", "droite")
	lucas.velocity = Vector3(cote * vitesse_cote, lucas.velocity.y - 30.0 * delta, -vitesse_course)
	lucas.move_and_slide()
	lucas.global_position.x = clampf(lucas.global_position.x, -limite_x, limite_x)
	if lucas.global_position.z <= z_fin:
		_fin = true
		get_tree().reload_current_scene.call_deferred()


func _victoire() -> void:
	if _fin:
		return
	_fin = true
	_son.stop()
	await Dialogue.jouer("rue_receveur_fin")
	terminer(true, maxi(100, 1000 - int(_temps * 20.0)))
	get_tree().change_scene_to_file("res://scenes/scene 3/scene3.tscn")


func retour() -> void:
	GameState.minijeu_en_cours = ""
	Transition.aller_vers(scene_suivante)
