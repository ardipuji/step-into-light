extends CharacterBody2D

const SPEED = 130.0
const JUMP_VELOCITY = -300.0
const DOUBLE_JUMP_VELOCITY = -280.0
# kekuatan dorongan
@export var push_force := 40.0

# Aktifkan double jump di inspector
@export var bisa_double_jump := false

@onready var label_game_over: Label = get_parent().get_node_or_null("HUD/tulisan_game_over")
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var kamera: Camera2D = $Camera2D
@onready var efek_damage: ColorRect = get_parent().get_node_or_null("HUD/efek_damage")

var sudah_game_over: bool = false
var kekuatan_getar: float = 0.0
var durasi_merah: float = 0.0
var lompatan_udara: int = 0

func _physics_process(delta):
	# Gravity
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Reset lompatan udara saat mendarat
	if is_on_floor():
		lompatan_udara = 0

	# Handle jump / double jump
	if Input.is_action_just_pressed("lompat"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
		elif bisa_double_jump and lompatan_udara < 1:
			velocity.y = DOUBLE_JUMP_VELOCITY
			lompatan_udara += 1

	# Get the input direction (-1,0,1)
	var direction := Input.get_axis("gerak_kiri", "gerak_kanan")

	# membalikkan sprite
	if direction > 0:
		animated_sprite.flip_h = false
	elif direction < 0:
		animated_sprite.flip_h = true

	# Putar animasi
	if is_on_floor():
		if direction == 0:
			animated_sprite.play("idle")
		else:
			animated_sprite.play("lari")
	else:
		animated_sprite.play("lompat")

	# Menerapkan gerakan
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()

	# dorong blok jika di sentuh
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var collider := collision.get_collider()
		if collider is RigidBody2D:
			collider.apply_central_impulse(-collision.get_normal() * push_force)

func _process(delta: float) -> void:
	# Efek layar bergetar
	if kekuatan_getar > 0:
		kekuatan_getar = lerp(kekuatan_getar, 0.0, 10.0 * delta)
		if kamera:
			kamera.offset = Vector2(
				randf_range(-kekuatan_getar, kekuatan_getar),
				randf_range(-kekuatan_getar, kekuatan_getar)
			)
	elif kamera:
		kamera.offset = Vector2.ZERO

	# Efek layar merah memudar
	if durasi_merah > 0:
		durasi_merah = max(durasi_merah - delta, 0.0)
		if efek_damage:
			efek_damage.color.a = (durasi_merah / 0.3) * 0.35
	elif efek_damage:
		efek_damage.color.a = 0.0

# Panggil fungsi ini setiap kali pemain terkena damage
func efek_terkena_damage() -> void:
	kekuatan_getar = 6.0
	durasi_merah = 0.3
	if efek_damage:
		efek_damage.color = Color(1, 0, 0, 0.35)

func game_over() -> void:
	if sudah_game_over:
		return
	sudah_game_over = true

	# Munculkan tulisan GAME OVER
	if label_game_over:
		label_game_over.visible = true

	# Putar efek getar & layar merah
	efek_terkena_damage()

	# Gerak melambat sebentar lalu ulang level
	Engine.time_scale = 0.5
	await get_tree().create_timer(0.6, true, false, true).timeout
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()   
