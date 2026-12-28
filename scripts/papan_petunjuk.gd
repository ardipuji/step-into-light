extends Node2D

@export_multiline var teks: String = "Tip"
@export var lebar_teks: float = 88.0
@export var radius_deteksi: float = 56.0

const JARAK_GELEMBUNG := 20.0

@onready var area: Area2D = $Area2D
@onready var bentuk: CollisionShape2D = $Area2D/Bentuk
@onready var panel: PanelContainer = $Gelembung
@onready var label: Label = $Gelembung/Label
@onready var ekor: Polygon2D = $Ekor

var _sedang_tampil: bool = false
var _sudah_disiapkan: bool = false
var _sedang_atur: bool = false

func _ready() -> void:
	_terapkan_radius()
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)
	panel.minimum_size_changed.connect(_atur_ulang)
	panel.visible = false
	ekor.visible = false

func _terapkan_radius() -> void:
	if bentuk == null or not (bentuk.shape is CircleShape2D):
		return
	var lingkaran := bentuk.shape.duplicate() as CircleShape2D
	if lingkaran == null:
		return
	lingkaran.radius = maxf(radius_deteksi, 8.0)
	bentuk.shape = lingkaran

func _on_body_entered(body: Node) -> void:
	if body.name == "pemain":
		tampilkan()

func _on_body_exited(body: Node) -> void:
	if body.name == "pemain":
		sembunyikan()

func tampilkan() -> void:
	_sedang_tampil = true
	if not _sudah_disiapkan:
		_siapkan_gelembung()
	panel.visible = true
	ekor.visible = true
	_atur_ulang()

func sembunyikan() -> void:
	_sedang_tampil = false
	panel.visible = false
	ekor.visible = false

func _siapkan_gelembung() -> void:
	_sudah_disiapkan = true
	label.text = teks
	var lebar := maxf(lebar_teks, 24.0)
	panel.custom_minimum_size = Vector2(lebar, 0.0)
	panel.size = Vector2(lebar, 8.0)
	_atur_ulang()

func _atur_ulang() -> void:
	if _sedang_atur or not _sudah_disiapkan:
		return
	if panel == null or not is_instance_valid(panel):
		return
	_sedang_atur = true
	var lebar := maxf(lebar_teks, 24.0)
	var tinggi := maxf(panel.get_combined_minimum_size().y, 8.0)
	panel.size = Vector2(lebar, tinggi)
	panel.position = Vector2(-lebar * 0.5, -tinggi - JARAK_GELEMBUNG)
	if ekor != null:
		ekor.position = Vector2(0.0, panel.position.y + tinggi - 1.0)
	_sedang_atur = false
