extends Area2D

# Variabel ini akan muncul di Inspector agar kamu bisa memilih file scene level berikutnya
@export var level_berikutnya: PackedScene

const POPUP_SELESAI: PackedScene = preload("res://scenes/popup_level_selesai.tscn")

var pemain_di_dalam = false
var timer_berhenti = 0.0
var sudah_selesai = false
const WAKTU_TUNGGU = 1.0

func _process(delta):
	if pemain_di_dalam and not sudah_selesai:
		# Hitung waktu selama pemain berada di dalam cahaya
		timer_berhenti += delta
		if timer_berhenti >= WAKTU_TUNGGU:
			pindah_level()

func _on_body_entered(body):
	if body.name == "pemain" and not sudah_selesai:
		pemain_di_dalam = true
		timer_berhenti = 0.0

func _on_body_exited(body):
	if body.name == "pemain":
		# Reset hitungan jika pemain keluar dari cahaya sebelum 1 detik
		pemain_di_dalam = false
		timer_berhenti = 0.0

func pindah_level():
	if sudah_selesai:
		return
	sudah_selesai = true
	pemain_di_dalam = false

	# Ambil jumlah koin yang didapat dan total koin level dari GameManager
	var koin_didapat := 0
	var total_koin := 0
	var game_manager = get_parent().get_node_or_null("GameManager")
	if game_manager != null:
		koin_didapat = game_manager.score
		total_koin = game_manager.total_koin

	# Simpan progres (level selesai, bintang, koin terbaik)
	var nomor_level := 0
	var path_level := ""
	if get_tree().current_scene != null:
		path_level = get_tree().current_scene.scene_file_path
	nomor_level = Progres.nomor_dari_scene(path_level)
	var hasil: Dictionary = {}
	if nomor_level > 0:
		hasil = Progres.catat_selesai(nomor_level, koin_didapat, total_koin)
	var bintang_didapat: int = int(hasil.get("bintang", Progres.hitung_bintang(koin_didapat, total_koin)))

	# Tombol jeda disembunyikan selama popup hasil tampil
	get_tree().call_group("menu_jeda", "kunci_untuk_hasil")

	# Tampilkan popup koin & bintang. Permainan dibekukan sampai pemain memilih.
	var induk = get_tree().current_scene
	if induk == null:
		induk = get_parent()
	var popup = POPUP_SELESAI.instantiate()
	induk.add_child(popup)
	popup.tampilkan(nomor_level, koin_didapat, total_koin, bintang_didapat, level_berikutnya)
	get_tree().paused = true
