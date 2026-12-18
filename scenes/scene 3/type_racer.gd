
extends Control

@onready var sentence: RichTextLabel = $VBoxContainer/Sentence
@onready var input_text: TextEdit = $VBoxContainer/InputText
@onready var timer_label: Label = $VBoxContainer/TimerLabel
@onready var restart_button: Button = $VBoxContainer/RestartButton

var phrases = [
	"Lucas is the main character of WanderWay.",
	"His grandmother gives him tasks.",
	"Late for the bus ? Race for it !",
	"There are computers in the classroom.",
	"Do TypeRace until you are fast enough.",
    "Thanks for playing the game ! (Joshua, Ny aina, Honore, Princy)"
]

var phrase = ""

var temps_debut = 0.0
var temps_ecoule = 0.0

var jeu_commence = false
var jeu_termine = false
var _fin_traitee := false


func _ready() -> void:
	Dialogue.jouer("typerace-jeu-debut")
	choisir_phrase()

	input_text.text = ""

	input_text.text_changed.connect(check_text)
	restart_button.pressed.connect(restart_game)


func _process(delta: float) -> void:
	if jeu_commence and not jeu_termine:
		temps_ecoule = Time.get_ticks_msec() / 1000.0 - temps_debut
		timer_label.text = "Temps : %.2f s" % temps_ecoule
	if jeu_termine and not _fin_traitee:
		_fin_traitee = true
		_finir()


func _finir() -> void:
	await Dialogue.jouer("typerace-fin")
	get_tree().change_scene_to_file("res://scenes/scene 3/fin.tscn")


func choisir_phrase() -> void:
	phrase = phrases.pick_random()
	update_sentence()


func check_text() -> void:
	if jeu_termine:
		return

	var saisie = input_text.text

	if saisie.length() > 0 and not jeu_commence:
		temps_debut = Time.get_ticks_msec() / 1000.0
		jeu_commence = true

	update_sentence()

	if saisie == phrase:
		jeu_termine = true
		timer_label.text = "Temps final : %.2f s" % temps_ecoule


func update_sentence() -> void:
	var saisie = input_text.text
	var resultat = ""

	for i in range(phrase.length()):
		var caractere = phrase[i]

		if i < saisie.length():
			if saisie[i] == caractere:
				resultat += "[color=green]" + caractere + "[/color]"
			else:
				resultat += "[color=red]" + caractere + "[/color]"
		else:
			resultat += "[color=gray]" + caractere + "[/color]"

	sentence.text = resultat


func restart_game() -> void:
	input_text.text = ""

	temps_debut = 0.0
	temps_ecoule = 0.0

	jeu_commence = false
	jeu_termine = false

	timer_label.text = "Temps : 0.00 s"

	choisir_phrase()

	input_text.grab_focus()
