extends Area2D

@onready var game_manager = get_parent().get_node_or_null("GameManager")

func _on_body_entered(body):
	if body.name == "pemain":
		body.efek_terkena_damage()
		if game_manager:
			game_manager.game_over()
