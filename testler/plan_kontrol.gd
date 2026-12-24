extends SceneTree
## MyPiGross plan kontrolü. Çalıştırma: godot --headless --path . --script res://testler/plan_kontrol.gd
## Hiçbir dosyayı değiştirmez. Her şey tamamsa çıkış kodu 0, eksik varsa 1.

const MEKANIK := 360
const EN_AZ_URUN := 100
const EN_AZ_REYON := 12
var eksik: Array[String] = []
var test_metni := {}


func _init() -> void:
	_urunler()
	_plan()
	_ilerleme()
	_sonuc()
	for e in eksik.slice(0, 40):
		print("- ", e)
	if eksik.size() > 40:
		print("- ve %d eksik daha" % (eksik.size() - 40))
	print("PLAN KONTROL: TAMAM" if eksik.is_empty() else "PLAN KONTROL: EKSİK (%d)" % eksik.size())
	quit(0 if eksik.is_empty() else 1)


func _oku(yol: String) -> String:
	if not FileAccess.file_exists(yol):
		eksik.append("%s bulunamadı" % yol)
		return ""
	return FileAccess.get_file_as_string(yol)


func _urunler() -> void:
	var veri: Variant = JSON.parse_string(_oku("res://veri/urunler.json"))
	if not veri is Dictionary or not veri.get("urunler") is Array:
		eksik.append("urunler.json okunamadı")
		return
	var idler := {}
	var reyonlar := {}
	for u: Dictionary in veri["urunler"]:
		var kimlik := str(u.get("id", ""))
		if kimlik.is_empty() or idler.has(kimlik):
			eksik.append("ürün id boş ya da tekrar ediyor: '%s'" % kimlik)
		idler[kimlik] = true
		reyonlar[u.get("reyon", "")] = true
		for alan in ["ad", "reyon", "miktar", "aciklama"]:
			if str(u.get(alan, "")).is_empty():
				eksik.append("%s: '%s' alanı boş" % [kimlik, alan])
		if float(u.get("fiyat_kurus", 0)) <= 0:
			eksik.append("%s: fiyat yok" % kimlik)
		var model := str(u.get("model", ""))
		if not model.is_empty() and not FileAccess.file_exists(model):
			eksik.append("%s: model yok (%s)" % [kimlik, model])
	print("Ürün: %d, reyon: %d" % [idler.size(), reyonlar.size()])
	if idler.size() < EN_AZ_URUN:
		eksik.append("en az %d ürün olmalı" % EN_AZ_URUN)
	if reyonlar.size() < EN_AZ_REYON:
		eksik.append("en az %d reyon olmalı" % EN_AZ_REYON)


func _plan() -> void:
	var r := RegEx.create_from_string("(?m)^(\\d+)\\. \\*\\*")
	var var_olan := {}
	for m in r.search_all(_oku("res://OYUN_PLANI.md")):
		var_olan[int(m.get_string(1))] = true
	var yok := range(1, MEKANIK + 1).filter(func(i: int) -> bool: return not var_olan.has(i))
	print("OYUN_PLANI.md mekanik: %d / %d" % [MEKANIK - yok.size(), MEKANIK])
	if not yok.is_empty():
		eksik.append("OYUN_PLANI.md içinde %d mekanik yok, ilki %d" % [yok.size(), yok[0]])
	_oku("res://CLAUDE.md")


func _ilerleme() -> void:
	var durum := {}
	for satir in _oku("res://ILERLEME.md").split("\n"):
		var h := satir.strip_edges().trim_prefix("|").trim_suffix("|").split("|")
		if h.size() < 4 or not h[0].strip_edges().is_valid_int():
			continue
		durum[int(h[0])] = [h[1].strip_edges(), h[2].strip_edges(), h[3].strip_edges().replace("`", "")]
	var gecen := 0
	for i in range(1, MEKANIK + 1):
		if not durum.has(i):
			eksik.append("ILERLEME.md içinde %d. satır yok" % i)
		elif durum[i][1] != "geçti":
			eksik.append("%d %s: %s" % [i, durum[i][0], durum[i][1]])
		elif not durum[i][2].ends_with(".gd") or not FileAccess.file_exists("res://" + durum[i][2].trim_prefix("res://")):
			eksik.append("%d %s: test dosyası yok (%s)" % [i, durum[i][0], durum[i][2]])
		elif not _test_var(i, durum[i][2].trim_prefix("res://")):
			eksik.append("%d %s: %s içinde M%d yazmıyor" % [i, durum[i][0], durum[i][2], i])
		else:
			gecen += 1
	print("Geçen mekanik: %d / %d" % [gecen, MEKANIK])


## Test dosyasında mekaniğin numarası (örnek: M121) geçmeli.
func _test_var(no: int, yol: String) -> bool:
	if not test_metni.has(yol):
		test_metni[yol] = FileAccess.get_file_as_string("res://" + yol)
	return RegEx.create_from_string("\\bM%d\\b" % no).search(test_metni[yol]) != null


func _sonuc() -> void:
	const YOL := "res://testler/sonuc.json"
	var veri: Variant = JSON.parse_string(_oku(YOL)) if FileAccess.file_exists(YOL) else null
	if not veri is Dictionary or not veri.has("gecen") or not veri.has("kalan"):
		eksik.append("testler/sonuc.json yok ya da okunamadı, bütün testleri çalıştır")
		return
	print("Test: %d geçti, %d kaldı" % [int(veri["gecen"]), int(veri["kalan"])])
	if int(veri["kalan"]) != 0 or int(veri["gecen"]) <= 0:
		eksik.append("kalan test var")
	var son := [0, ""]
	_en_yeni("res://", son)
	if son[0] > FileAccess.get_modified_time(YOL):
		eksik.append("son testten sonra dosya değişti (%s), testleri yeniden çalıştır" % son[1])


func _en_yeni(klasor: String, son: Array) -> void:
	for d in DirAccess.get_directories_at(klasor):
		if not d.begins_with(".") and d not in ["assets", "yedekler", "addons"]:
			_en_yeni(klasor.path_join(d), son)
	for f in DirAccess.get_files_at(klasor):
		if f.get_extension() in ["gd", "tscn", "tres", "gdshader"] or f == "urunler.json":
			var yol := klasor.path_join(f)
			var zaman := FileAccess.get_modified_time(yol)
			if zaman > son[0]:
				son[0] = zaman
				son[1] = yol
