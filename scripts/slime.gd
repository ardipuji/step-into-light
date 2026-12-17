extends Node2D

const KECEPATAN = 60

var arah = 1
@onready var ray_cast_kanan: RayCast2D = $RayCastKanan
@onready var ray_cast_kiri: RayCast2D = $RayCastKiri
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

func _process(delta: float) -> void:
	if ray_cast_kanan.is_colliding():
		arah = -1
		animated_sprite.flip_h = true
	if ray_cast_kiri.is_colliding():
		arah = 1
		animated_sprite.flip_h = false
	
	position.x += arah * KECEPATAN * delta
