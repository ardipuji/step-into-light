extends Area2D

@onready var game_manager = %GameManager
@onready var animation_player = $AnimationPlayer

func _on_body_entered(body):
	if body.name == "pemain":
		game_manager.tambah_score()
		animation_player.play("pickup")
