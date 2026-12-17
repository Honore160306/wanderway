extends StaticBody3D

const IDLE_ANIMATION := "mixamo_com"

@onready var animation_player: AnimationPlayer = $BebeModele/AnimationPlayer


func _ready() -> void:
	if not animation_player.has_animation(IDLE_ANIMATION):
		push_warning("Animation d'attente '%s' introuvable pour Bebe." % IDLE_ANIMATION)
		return

	var idle_animation := animation_player.get_animation(IDLE_ANIMATION)
	idle_animation.loop_mode = Animation.LOOP_LINEAR
	animation_player.play(IDLE_ANIMATION)
