extends CanvasLayer

const SCENE_MENU_UTAMA := "res://scenes/menu_utama.tscn"
const SCENE_PILIH_LEVEL := "res://scenes/pilih_level.tscn"
const BINTANG_ISI: Texture2D = preload("res://assets/ui/bintang_isi.png")
const BINTANG_KOSONG: Texture2D = preload("res://assets/ui/bintang_kosong.png")

@onready var panel: PanelContainer = %Panel
@onready var label_sub_judul: Label = %LabelSubJudul
@onready var label_koin: Label = %LabelKoin
@onready var label_persen: Label = %LabelPersen
@onready var label_pesan: Label = %LabelPesan
@onready var bintang_nodes: Array[TextureRect] = [%Bintang1, %Bintang2, %Bintang3]
@onready var tombol_lanjut: Button = %TombolLanjut
@onready var tombol_ulangi: Button = %TombolUlangi
@onready var tombol_menu_utama: Button = %TombolMenuUtama

var _scene_berikutnya: PackedScene = null
var _aksi_terkunci: bool = false

func _ready() -> void:
	add_to_group("popup_hasil")
	process_mode = Node.PROCESS_MODE_ALWAYS
	_siapkan_tombol(tombol_lanjut, _on_lanjut)
	_siapkan_tombol(tombol_ulangi, _on_ulangi)
	_siapkan_tombol(tombol_menu_utama, _on_menu_utama)

func _siapkan_tombol(tombol: Button, aksi: Callable) -> void:
	if tombol == null:
		return
	tombol.process_mode = Node.PROCESS_MODE_ALWAYS
	tombol.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	if not tombol.pressed.is_connected(aksi):
		tombol.pressed.connect(aksi)

func tampilkan(nomor: int, koin: int, total_koin: int, bintang: int, scene_berikutnya: PackedScene) -> void:
	_scene_berikutnya = scene_berikutnya
	bintang = clampi(bintang, 0, 3)

	label_sub_judul.text = (Progres.nama_level(nomor) if nomor > 0 else "Level").to_upper()
	label_koin.text = "Coins: %d / %d" % [koin, maxi(total_koin, 0)]
	var persen := 100
	if total_koin > 0:
		persen = int(round(float(koin) / float(total_koin) * 100.0))
	label_persen.text = "%d%% coins collected" % persen

	if scene_berikutnya == null:
		label_pesan.text = "All levels complete! Amazing!"
		label_pesan.add_theme_color_override("font_color", Color("#ffe27a"))
	elif bintang >= 3:
		label_pesan.text = "Perfect! All coins collected!"
		label_pesan.add_theme_color_override("font_color", Color("#ffe27a"))
	elif koin > 0:
		label_pesan.text = "Collect all coins for 3 stars!"
		label_pesan.add_theme_color_override("font_color", Color("#cfe0ff"))
	else:
		label_pesan.text = "Collect coins to earn stars!"
		label_pesan.add_theme_color_override("font_color", Color("#cfe0ff"))

	for node in bintang_nodes:
		node.texture = BINTANG_KOSONG
		node.modulate.a = 1.0
		node.scale = Vector2.ONE

	panel.modulate.a = 0.0
	panel.scale = Vector2.ONE
	tombol_lanjut.grab_focus()

	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(panel, "modulate:a", 1.0, 0.16)

	var tween_bintang := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween_bintang.tween_interval(0.25)
	for i in range(bintang):
		tween_bintang.tween_callback(_nyalakan_bintang.bind(i))
		tween_bintang.tween_interval(0.28)

func _input(event: InputEvent) -> void:
	if _aksi_terkunci:
		return
	var pos := Vector2.ZERO
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT or not mb.pressed:
			return
		pos = mb.position
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if not st.pressed:
			return
		pos = st.position
	else:
		return

	if _kena_tombol(tombol_lanjut, pos):
		get_viewport().set_input_as_handled()
		_on_lanjut()
	elif _kena_tombol(tombol_ulangi, pos):
		get_viewport().set_input_as_handled()
		_on_ulangi()
	elif _kena_tombol(tombol_menu_utama, pos):
		get_viewport().set_input_as_handled()
		_on_menu_utama()

func _kena_tombol(tombol: Button, pos_viewport: Vector2) -> bool:
	if tombol == null or not is_instance_valid(tombol):
		return false
	if not tombol.is_visible_in_tree() or tombol.disabled:
		return false
	var lokal := tombol.get_global_transform_with_canvas().affine_inverse() * pos_viewport
	return Rect2(Vector2.ZERO, tombol.size).has_point(lokal)

func _nyalakan_bintang(indeks: int) -> void:
	if indeks < 0 or indeks >= bintang_nodes.size():
		return
	var node := bintang_nodes[indeks]
	node.texture = BINTANG_ISI
	node.pivot_offset = node.size / 2.0
	node.scale = Vector2(0.3, 0.3)
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(node, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	AudioUI.bintang()

func _on_lanjut() -> void:
	if _aksi_terkunci:
		return
	_aksi_terkunci = true
	AudioUI.main()
	get_tree().paused = false
	var err := OK
	if _scene_berikutnya != null:
		err = get_tree().change_scene_to_packed(_scene_berikutnya)
	else:
		# Last level finished: go back to the level-select screen.
		err = get_tree().change_scene_to_file(SCENE_PILIH_LEVEL)
	if err != OK:
		_aksi_terkunci = false

func _on_ulangi() -> void:
	if _aksi_terkunci:
		return
	_aksi_terkunci = true
	AudioUI.main()
	get_tree().paused = false
	Engine.time_scale = 1.0
	var err := get_tree().reload_current_scene()
	if err != OK:
		_aksi_terkunci = false

func _on_menu_utama() -> void:
	if _aksi_terkunci:
		return
	_aksi_terkunci = true
	AudioUI.main()
	get_tree().paused = false
	Engine.time_scale = 1.0
	var err := get_tree().change_scene_to_file(SCENE_MENU_UTAMA)
	if err != OK:
		_aksi_terkunci = false
