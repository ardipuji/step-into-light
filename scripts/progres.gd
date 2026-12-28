extends Node

const FILE_SIMPAN := "user://progres.cfg"
const VERSI_DATA := 1
const BATAS_BINTANG_DUA_PERSEN := 60.0
const BINTANG_MAKSIMAL := 3
const DIREKTORI_LEVEL := "res://scenes"
const POLA_FILE_LEVEL := "^level_([0-9]+)\\.(tscn|scn)(\\.remap)?$"

var _data: Dictionary = {}
var _daftar_level: Array[Dictionary] = []
var _regex_level: RegEx = null

func _ready() -> void:
	pindai_ulang_level()
	muat()

func pindai_ulang_level() -> void:
	if _regex_level == null:
		_regex_level = RegEx.new()
		_regex_level.compile(POLA_FILE_LEVEL)

	var ditemukan: Array[Dictionary] = []
	var dir := DirAccess.open(DIREKTORI_LEVEL)
	if dir != null:
		for nama_file in dir.get_files():
			var cocok := _regex_level.search(nama_file)
			if cocok == null:
				continue
			var nomor := int(cocok.get_string(1))
			if nomor <= 0:
				continue
			var sudah_ada := false
			for info in ditemukan:
				if int(info["nomor"]) == nomor:
					sudah_ada = true
					break
			if sudah_ada:
				continue
			var ekstensi := cocok.get_string(2)
			ditemukan.append({
				"nomor": nomor,
				"nama": "Level %d" % nomor,
				"scene": "%s/level_%d.%s" % [DIREKTORI_LEVEL, nomor, ekstensi],
			})

	ditemukan.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["nomor"]) < int(b["nomor"])
	)
	_daftar_level = ditemukan

	if _data.is_empty():
		_data = _buat_data_kosong()
	else:
		for info in _daftar_level:
			var kunci := _kunci(int(info["nomor"]))
			if not _data.has(kunci):
				_data[kunci] = {
					"selesai": false,
					"bintang": 0,
					"koin": 0,
					"total_koin": 0,
				}

func daftar_level() -> Array[Dictionary]:
	return _daftar_level.duplicate(true)

func _kunci(nomor: int) -> String:
	return "level_%d" % nomor

func _buat_data_kosong() -> Dictionary:
	var hasil := {}
	for info in _daftar_level:
		hasil[_kunci(int(info["nomor"]))] = {
			"selesai": false,
			"bintang": 0,
			"koin": 0,
			"total_koin": 0,
		}
	return hasil

func muat() -> void:
	if _daftar_level.is_empty():
		pindai_ulang_level()
	_data = _buat_data_kosong()
	var cfg := ConfigFile.new()
	if cfg.load(FILE_SIMPAN) != OK:
		return
	for info in _daftar_level:
		var nomor := int(info["nomor"])
		var kunci := _kunci(nomor)
		if not cfg.has_section_key("level", kunci):
			continue
		var tersimpan = cfg.get_value("level", kunci, null)
		if typeof(tersimpan) != TYPE_DICTIONARY:
			continue
		_data[kunci]["selesai"] = bool(tersimpan.get("selesai", false))
		_data[kunci]["bintang"] = clampi(int(tersimpan.get("bintang", 0)), 0, BINTANG_MAKSIMAL)
		_data[kunci]["koin"] = maxi(0, int(tersimpan.get("koin", 0)))
		_data[kunci]["total_koin"] = maxi(0, int(tersimpan.get("total_koin", 0)))

func simpan() -> void:
	var cfg := ConfigFile.new()
	for info in _daftar_level:
		var nomor := int(info["nomor"])
		var kunci := _kunci(nomor)
		if not _data.has(kunci):
			continue
		cfg.set_value("level", kunci, _data[kunci])
	cfg.set_value("meta", "versi", VERSI_DATA)
	cfg.save(FILE_SIMPAN)

func reset_progres() -> void:
	_data = _buat_data_kosong()
	simpan()

func jumlah_level() -> int:
	return _daftar_level.size()

func info_level(nomor: int) -> Dictionary:
	var kunci := _kunci(nomor)
	if not _data.has(kunci):
		return {"selesai": false, "bintang": 0, "koin": 0, "total_koin": 0}
	return (_data[kunci] as Dictionary).duplicate()

func level_selesai(nomor: int) -> bool:
	var kunci := _kunci(nomor)
	if not _data.has(kunci):
		return false
	return bool(_data[kunci]["selesai"])

func bintang_level(nomor: int) -> int:
	var kunci := _kunci(nomor)
	if not _data.has(kunci):
		return 0
	return int(_data[kunci]["bintang"])

func koin_terbaik(nomor: int) -> int:
	var kunci := _kunci(nomor)
	if not _data.has(kunci):
		return 0
	return int(_data[kunci]["koin"])

func total_koin_level(nomor: int) -> int:
	var kunci := _kunci(nomor)
	if not _data.has(kunci):
		return 0
	return int(_data[kunci]["total_koin"])

func level_terbuka(nomor: int) -> bool:
	if nomor <= 1:
		return nomor == 1
	if not _data.has(_kunci(nomor)):
		return false
	return level_selesai(nomor - 1)

func total_bintang() -> int:
	var jumlah := 0
	for info in _daftar_level:
		jumlah += bintang_level(int(info["nomor"]))
	return jumlah

func nama_level(nomor: int) -> String:
	for info in _daftar_level:
		if int(info["nomor"]) == nomor:
			return str(info["nama"])
	return "Level %d" % nomor

func scene_level(nomor: int) -> String:
	for info in _daftar_level:
		if int(info["nomor"]) == nomor:
			return str(info["scene"])
	return ""

func nomor_dari_scene(path: String) -> int:
	for info in _daftar_level:
		if str(info["scene"]) == path:
			return int(info["nomor"])
	return 0

func hitung_bintang(koin: int, total_koin: int) -> int:
	if total_koin <= 0:
		return BINTANG_MAKSIMAL
	if koin >= total_koin:
		return 3
	var persen := float(koin) / float(total_koin) * 100.0
	if persen >= BATAS_BINTANG_DUA_PERSEN:
		return 2
	if koin > 0:
		return 1
	return 0

func catat_selesai(nomor: int, koin: int, total_koin: int) -> Dictionary:
	var kunci := _kunci(nomor)
	var bintang := hitung_bintang(koin, total_koin)
	if not _data.has(kunci):
		return {
			"bintang": bintang,
			"bintang_terbaik": bintang,
			"rekor_bintang": bintang > 0,
			"koin": koin,
			"total_koin": total_koin,
			"koin_terbaik": koin,
			"rekor_koin": koin > 0,
		}

	var d: Dictionary = _data[kunci]
	var bintang_lama: int = int(d["bintang"])
	var koin_lama: int = int(d["koin"])
	d["selesai"] = true
	d["bintang"] = maxi(bintang_lama, bintang)
	if total_koin > 0:
		d["total_koin"] = total_koin
	d["koin"] = maxi(koin_lama, koin)
	simpan()
	return {
		"bintang": bintang,
		"bintang_terbaik": int(d["bintang"]),
		"rekor_bintang": bintang > bintang_lama,
		"koin": koin,
		"total_koin": total_koin,
		"koin_terbaik": int(d["koin"]),
		"rekor_koin": koin > koin_lama,
	}
