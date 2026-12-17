extends Area2D

@onready var game_manager = get_node("/root/Game/GameManager")

func _on_body_entered(body):
	if body.name == "pemain":
		game_manager.kena_damage()
		body.efek_terkena_damage()
