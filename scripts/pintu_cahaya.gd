extends Area2D

# Variabel ini akan muncul di Inspector agar kamu bisa memilih file scene level berikutnya
@export var level_berikutnya: PackedScene

var pemain_di_dalam = false
var timer_berhenti = 0.0
const WAKTU_TUNGGU = 1.0

func _process(delta):
	if pemain_di_dalam:
		# Hitung waktu selama pemain berada di dalam cahaya
		timer_berhenti += delta
		if timer_berhenti >= WAKTU_TUNGGU:
			pindah_level()

func _on_body_entered(body):
	if body.name == "pemain":
		pemain_di_dalam = true
		timer_berhenti = 0.0

func _on_body_exited(body):
	if body.name == "pemain":
		# Reset hitungan jika pemain keluar dari cahaya sebelum 1 detik
		pemain_di_dalam = false
		timer_berhenti = 0.0

func pindah_level():
	if level_berikutnya != null:
		get_tree().change_scene_to_packed(level_berikutnya)
	else:
		print("Level berikutnya belum diisi di Inspector!")
