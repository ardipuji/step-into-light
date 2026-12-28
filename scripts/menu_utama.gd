extends Control

const SCENE_PILIH_LEVEL := "res://scenes/pilih_level.tscn"

@onready var tombol_mulai: Button = %TombolMulai
@onready var pemain: Node2D = %PemainMenu
@onready var koin_menu: Sprite2D = %KoinMenu

func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false

	tombol_mulai.pressed.connect(_on_tombol_mulai)
	tombol_mulai.grab_focus()

	if pemain != null:
		pemain.set_physics_process(false)
		pemain.set_process(false)
		var sprite = pemain.get_node_or_null("AnimatedSprite2D")
		if sprite != null:
			sprite.play("idle")

	if koin_menu != null:
		var posisi_awal := koin_menu.position
		var tween := create_tween().set_loops()
		tween.tween_property(koin_menu, "position:y", posisi_awal.y - 12.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(koin_menu, "position:y", posisi_awal.y, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _on_tombol_mulai() -> void:
	AudioUI.main()
	get_tree().change_scene_to_file(SCENE_PILIH_LEVEL)
