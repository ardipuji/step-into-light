extends Control

const SCENE_MENU_UTAMA := "res://scenes/menu_utama.tscn"
const SCENE_KARTU: PackedScene = preload("res://scenes/kartu_level.tscn")
const FORMAT_THUMBNAIL := "res://assets/ui/mini_level_%d.png"
const UKURAN_THUMBNAIL := Vector2i(412, 192)
const KOLOM_NORMAL := 3
const KOLOM_MAKSIMUM := 4
const BATAS_KOLOM_NORMAL := 5
const SEPARASI_BARIS := 18
const SEPARASI_KARTU_NORMAL := 24
const SEPARASI_KARTU_RAPAT := 18

@onready var tombol_kembali: Button = %TombolKembali
@onready var label_total_bintang: Label = %LabelTotalBintang
@onready var daftar: VBoxContainer = %Daftar

var daftar_kartu: Array = []

func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false

	Progres.pindai_ulang_level()

	tombol_kembali.pressed.connect(_kembali)
	_bangun_kartu()

	label_total_bintang.text = "%d / %d" % [Progres.total_bintang(), Progres.jumlah_level() * Progres.BINTANG_MAKSIMAL]

	for kartu in daftar_kartu:
		if kartu != null and not kartu.disabled:
			kartu.grab_focus()
			break

func _bangun_kartu() -> void:
	for anak in daftar.get_children():
		daftar.remove_child(anak)
		anak.queue_free()
	daftar_kartu.clear()

	var semua_level: Array[Dictionary] = Progres.daftar_level()
	if semua_level.is_empty():
		var kosong := Label.new()
		kosong.text = "No levels found."
		kosong.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		daftar.add_child(kosong)
		return

	var jumlah := semua_level.size()
	var kolom := KOLOM_NORMAL if jumlah <= BATAS_KOLOM_NORMAL else KOLOM_MAKSIMUM
	var separasi_kartu := SEPARASI_KARTU_NORMAL if kolom <= KOLOM_NORMAL else SEPARASI_KARTU_RAPAT

	var indeks := 0
	while indeks < jumlah:
		var baris := HBoxContainer.new()
		baris.name = "Baris%d" % (daftar.get_child_count() + 1)
		baris.mouse_filter = Control.MOUSE_FILTER_IGNORE
		baris.alignment = BoxContainer.ALIGNMENT_CENTER
		baris.add_theme_constant_override("separation", separasi_kartu)
		daftar.add_child(baris)

		for _k in range(kolom):
			if indeks >= jumlah:
				break
			var info: Dictionary = semua_level[indeks]
			var nomor := int(info["nomor"])
			var kartu: Control = SCENE_KARTU.instantiate()
			kartu.name = "Kartu%d" % nomor
			kartu.set("nomor_level", nomor)
			kartu.set("gambar_pratinjau", _muat_thumbnail(nomor))
			kartu.connect("level_dipilih", _pilih_level)
			baris.add_child(kartu)
			kartu.call("segarkan")
			daftar_kartu.append(kartu)
			indeks += 1

func _muat_thumbnail(nomor: int) -> Texture2D:
	var path := FORMAT_THUMBNAIL % nomor
	if ResourceLoader.exists(path):
		var tex := load(path)
		if tex is Texture2D:
			return tex
	return _buat_thumbnail_pengganti(nomor)

func _buat_thumbnail_pengganti(nomor: int) -> Texture2D:
	var lebar := UKURAN_THUMBNAIL.x
	var tinggi := UKURAN_THUMBNAIL.y
	var gambar := Image.create_empty(lebar, tinggi, false, Image.FORMAT_RGB8)
	var rona := fmod(0.56 + 0.13 * float(nomor), 1.0)
	var atas := Color.from_hsv(rona, 0.45, 0.32)
	var bawah := Color.from_hsv(fmod(rona + 0.08, 1.0), 0.55, 0.14)
	var warna_tanah := Color.from_hsv(fmod(rona + 0.42, 1.0), 0.4, 0.32)
	var warna_aksen := Color.from_hsv(fmod(rona + 0.1, 1.0), 0.25, 0.75)
	var tinggi_tanah := int(tinggi * 0.68)
	for y in range(tinggi):
		var baris_warna: Color
		if y >= tinggi_tanah:
			baris_warna = warna_tanah
		else:
			var t := float(y) / float(tinggi_tanah)
			baris_warna = atas.lerp(bawah, t)
		for x in range(lebar):
			var warna := baris_warna
			if y < tinggi_tanah and ((x + nomor * 7) % 37 == 0 or (y + nomor * 5) % 29 == 0):
				warna = warna.lerp(warna_aksen, 0.35)
			gambar.set_pixel(x, y, warna)
	for y in range(tinggi_tanah, mini(tinggi_tanah + 6, tinggi)):
		for x in range(lebar):
			gambar.set_pixel(x, y, warna_aksen)
	return ImageTexture.create_from_image(gambar)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_kembali()

func _pilih_level(nomor: int) -> void:
	if not Progres.level_terbuka(nomor):
		return
	AudioUI.main()
	get_tree().change_scene_to_file(Progres.scene_level(nomor))

func _kembali() -> void:
	AudioUI.main()
	get_tree().change_scene_to_file(SCENE_MENU_UTAMA)
	
	
