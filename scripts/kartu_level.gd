extends Button

signal level_dipilih(nomor: int)

const BINTANG_ISI: Texture2D = preload("res://assets/ui/bintang_isi.png")
const BINTANG_KOSONG: Texture2D = preload("res://assets/ui/bintang_kosong.png")

const WARNA_TERANG := Color("#fff6dc")
const WARNA_GOLD := Color("#ffe27a")
const WARNA_REDUP := Color("#c3d0e6")
const WARNA_KUNCI := Color("#8c9bb5")
const WARNA_INFO_TERANG := Color("#ffe9b0")
const WARNA_INFO_REDUP := Color("#9fb0cc")
const WARNA_INFO_KUNCI := Color("#78879f")

@export var nomor_level: int = 1
@export var gambar_pratinjau: Texture2D

@onready var gambar: TextureRect = %Gambar
@onready var ikon_kunci: Control = %IkonKunci
@onready var label_level: Label = %LabelLevel
@onready var label_info: Label = %LabelInfo
@onready var bintang_nodes: Array[TextureRect] = [%Bintang1, %Bintang2, %Bintang3]

var _terbuka: bool = true

func _ready() -> void:
	if gambar_pratinjau != null:
		gambar.texture = gambar_pratinjau
	pressed.connect(_on_pressed)
	segarkan()

func segarkan() -> void:
	var selesai: bool = Progres.level_selesai(nomor_level)
	var bintang: int = Progres.bintang_level(nomor_level)
	_terbuka = Progres.level_terbuka(nomor_level)

	disabled = not _terbuka
	focus_mode = Control.FOCUS_ALL if _terbuka else Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if _terbuka else Control.CURSOR_ARROW
	label_level.text = Progres.nama_level(nomor_level).to_upper()

	if selesai:
		theme_type_variation = &"KartuTerang"
		gambar.modulate = Color.WHITE
		label_level.add_theme_color_override("font_color", WARNA_TERANG)
		label_info.add_theme_color_override("font_color", WARNA_INFO_TERANG)
		ikon_kunci.visible = false
		var total: int = Progres.total_koin_level(nomor_level)
		if total > 0:
			label_info.text = "Coins %d/%d" % [Progres.koin_terbaik(nomor_level), total]
		else:
			label_info.text = "Completed"
	elif _terbuka:
		theme_type_variation = &"KartuRedup"
		gambar.modulate = Color(0.62, 0.67, 0.8, 1.0)
		label_level.add_theme_color_override("font_color", WARNA_REDUP)
		label_info.add_theme_color_override("font_color", WARNA_INFO_REDUP)
		ikon_kunci.visible = false
		label_info.text = "Not completed"
	else:
		theme_type_variation = &"KartuKunci"
		gambar.modulate = Color(0.34, 0.38, 0.5, 1.0)
		label_level.add_theme_color_override("font_color", WARNA_KUNCI)
		label_info.add_theme_color_override("font_color", WARNA_INFO_KUNCI)
		ikon_kunci.visible = true
		label_info.text = "Locked"

	for i in bintang_nodes.size():
		var dapat_bintang := selesai and i < bintang
		bintang_nodes[i].texture = BINTANG_ISI if dapat_bintang else BINTANG_KOSONG

func _on_pressed() -> void:
	if not _terbuka:
		return
	level_dipilih.emit(nomor_level)
