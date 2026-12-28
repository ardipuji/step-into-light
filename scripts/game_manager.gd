extends Node

var score = 0
var nyawa = 3
var kebal = false
# Total koin yang ada di level ini (dihitung otomatis saat level dimulai)
var total_koin = 0

@onready var hud = $"../HUD"
@onready var bar_darah = $"../HUD/BarDarah"
@onready var label_score = $"../HUD/LabelScore"
@onready var label_game_over = $"../HUD/tulisan_game_over"

const FRAME_DARAH = {
	3: 0,
	2: 2,
	1: 4,
	0: 6
}

# Munculin hud kalau mata ditutup (scene nya)
func _ready():
	hud.show()
	if label_game_over:
		label_game_over.hide()
	total_koin = hitung_total_koin()

# Hitung jumlah koin di node "Koin" milik level (sebelum ada koin yang terambil)
func hitung_total_koin() -> int:
	var wadah_koin = get_parent().get_node_or_null("Koin")
	if wadah_koin == null:
		return 0
	return wadah_koin.get_child_count()
	
# Fungsi tambah score
func tambah_score():
	score += 1
	label_score.text = "Coins: " + str(score)
	
func kena_damage():
	if kebal or nyawa <= 0:
		return
		
	nyawa -= 1
	bar_darah.frame = FRAME_DARAH[nyawa]
	
	if nyawa <= 0:
		game_over()
	else:
		kebal = true
		await get_tree().create_timer(1.0).timeout
		kebal = false
		
func game_over():
	if label_game_over:
		label_game_over.show()
		
	Engine.time_scale = 0.5
	await get_tree().create_timer(2.0, true, false, true).timeout
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()
