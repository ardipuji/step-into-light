extends Node

const SUARA_KLIK: AudioStream = preload("res://assets/sounds/tap.wav")
const SUARA_BINTANG: AudioStream = preload("res://assets/sounds/coin.wav")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func main() -> void:
	_putar(SUARA_KLIK, -4.0)

func bintang() -> void:
	_putar(SUARA_BINTANG, -8.0)

func _putar(stream: AudioStream, volume_db: float) -> void:
	if stream == null:
		return
	var pemutar := AudioStreamPlayer.new()
	pemutar.stream = stream
	pemutar.volume_db = volume_db
	pemutar.bus = &"SFX"
	pemutar.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(pemutar)
	pemutar.finished.connect(pemutar.queue_free)
	pemutar.play()
