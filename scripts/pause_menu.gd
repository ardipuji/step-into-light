extends CanvasLayer

const SCENE_MENU_UTAMA := "res://scenes/menu_utama.tscn"

@onready var tombol_jeda: Button = %TombolJeda
@onready var overlay: Control = %Overlay
@onready var sub_judul: Label = %SubJudul
@onready var tombol_lanjutkan: Button = %TombolLanjutkan
@onready var tombol_ulangi: Button = %TombolUlangi
@onready var tombol_menu_utama: Button = %TombolMenuUtama

var sedang_jeda: bool = false
var terkunci: bool = false

func _ready() -> void:
	add_to_group("menu_jeda")
	process_mode = Node.PROCESS_MODE_ALWAYS
	_siapkan_tombol(tombol_jeda)
	_siapkan_tombol(tombol_lanjutkan)
	_siapkan_tombol(tombol_ulangi)
	_siapkan_tombol(tombol_menu_utama)
	tombol_jeda.pressed.connect(jeda)
	tombol_lanjutkan.pressed.connect(lanjutkan)
	tombol_ulangi.pressed.connect(ulangi)
	tombol_menu_utama.pressed.connect(ke_menu_utama)
	overlay.visible = false
	tombol_jeda.visible = true
	_perbarui_sub_judul()

func _siapkan_tombol(tombol: Button) -> void:
	if tombol == null:
		return
	tombol.process_mode = Node.PROCESS_MODE_ALWAYS
	tombol.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS

func _perbarui_sub_judul() -> void:
	var nomor := 0
	var scene := get_tree().current_scene
	if scene != null:
		nomor = Progres.nomor_dari_scene(scene.scene_file_path)
	if nomor > 0:
		sub_judul.text = "%s  •  Game paused" % Progres.nama_level(nomor)
	else:
		sub_judul.text = "Game paused"

func _unhandled_input(event: InputEvent) -> void:
	if terkunci:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if sedang_jeda:
			lanjutkan()
		else:
			jeda()

func _input(event: InputEvent) -> void:
	if terkunci:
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

	if _kena_tombol(tombol_jeda, pos):
		get_viewport().set_input_as_handled()
		jeda()
		return
	if not overlay.visible:
		return
	if _kena_tombol(tombol_lanjutkan, pos):
		get_viewport().set_input_as_handled()
		lanjutkan()
	elif _kena_tombol(tombol_ulangi, pos):
		get_viewport().set_input_as_handled()
		ulangi()
	elif _kena_tombol(tombol_menu_utama, pos):
		get_viewport().set_input_as_handled()
		ke_menu_utama()

func _kena_tombol(tombol: Button, pos_viewport: Vector2) -> bool:
	if tombol == null or not is_instance_valid(tombol):
		return false
	if not tombol.is_visible_in_tree() or tombol.disabled:
		return false
	var lokal := tombol.get_global_transform_with_canvas().affine_inverse() * pos_viewport
	return Rect2(Vector2.ZERO, tombol.size).has_point(lokal)

func jeda() -> void:
	if terkunci or sedang_jeda:
		return
	sedang_jeda = true
	get_tree().paused = true
	overlay.visible = true
	tombol_jeda.visible = false
	AudioUI.main()
	tombol_lanjutkan.grab_focus()

func lanjutkan() -> void:
	if not sedang_jeda:
		return
	sedang_jeda = false
	get_tree().paused = false
	overlay.visible = false
	tombol_jeda.visible = not terkunci
	AudioUI.main()

func ulangi() -> void:
	if terkunci:
		return
	AudioUI.main()
	terkunci = true
	sedang_jeda = false
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()

func ke_menu_utama() -> void:
	if terkunci:
		return
	AudioUI.main()
	terkunci = true
	sedang_jeda = false
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file(SCENE_MENU_UTAMA)

func kunci_untuk_hasil() -> void:
	terkunci = true
	sedang_jeda = false
	overlay.visible = false
	tombol_jeda.visible = false
