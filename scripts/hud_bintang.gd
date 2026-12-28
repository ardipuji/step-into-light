extends HBoxContainer

const BINTANG_ISI: Texture2D = preload("res://assets/ui/bintang_isi.png")
const BINTANG_KOSONG: Texture2D = preload("res://assets/ui/bintang_kosong.png")

@onready var bintang_nodes: Array[TextureRect] = [%BintangHUD1, %BintangHUD2, %BintangHUD3]

var _game_manager: Node = null
var _bintang_sekarang: int = -1

func _ready() -> void:
	for node in bintang_nodes:
		node.texture = BINTANG_KOSONG
		node.pivot_offset = node.size / 2.0
	_cari_game_manager()
	_perbarui(true)

func _cari_game_manager() -> void:
	if _game_manager != null and is_instance_valid(_game_manager):
		return
	_game_manager = null
	var akar: Node = owner
	if akar == null and get_parent() != null:
		akar = get_parent().get_parent()
	if akar != null:
		_game_manager = akar.get_node_or_null("GameManager")
	if _game_manager == null and is_inside_tree():
		var scene := get_tree().current_scene
		if scene != null:
			_game_manager = scene.get_node_or_null("GameManager")

func _process(_delta: float) -> void:
	_perbarui(false)

func _perbarui(paksa: bool) -> void:
	if _game_manager == null or not is_instance_valid(_game_manager):
		_cari_game_manager()
		if _game_manager == null:
			return
	var koin: int = int(_game_manager.get("score"))
	var total: int = int(_game_manager.get("total_koin"))
	var bintang := 0
	if total > 0:
		bintang = Progres.hitung_bintang(koin, total)
	bintang = clampi(bintang, 0, bintang_nodes.size())
	if bintang == _bintang_sekarang and not paksa:
		return
	var lama := _bintang_sekarang
	_bintang_sekarang = bintang
	for i in bintang_nodes.size():
		var node := bintang_nodes[i]
		var nyala := i < bintang
		node.texture = BINTANG_ISI if nyala else BINTANG_KOSONG
		if nyala and i >= lama and lama >= 0 and not paksa:
			_pop(node)

func _pop(node: TextureRect) -> void:
	node.pivot_offset = node.size / 2.0
	node.scale = Vector2(1.7, 1.7)
	var tween := node.create_tween()
	tween.tween_property(node, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
