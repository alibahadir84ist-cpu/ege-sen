class_name Market
extends Node3D
## Salonu kurar, ürünleri raflara dizer, kişiler için yürüme ızgarasını tutar.

const EN := 22.0
const BOY := 18.0
const HUCRE := 0.5
const SUTUNLAR := [-15.0, -9.0, -3.0, 3.0, 9.0, 15.0]
const SIRALAR := [1.0, -8.5]
const DIZI := ["Meyve", "Sebze", "Fırın", "Atıştırmalık", "İçecek", "Hazır Yemek",
	"Süt ve Kahvaltı", "Kasap ve Balık", "Dondurulmuş", "Temel Gıda", "Mutfak", "Temizlik ve Oyuncak"]
const RENKLER := {"Meyve": "e8583c", "Sebze": "4fae4a", "Fırın": "d9913a", "Atıştırmalık": "e0498a", "İçecek": "2f9fd8", "Hazır Yemek": "f2b01e",
	"Süt ve Kahvaltı": "6fb7ea", "Kasap ve Balık": "c23b3b", "Dondurulmuş": "3fc1c9", "Temel Gıda": "8a6bd1", "Mutfak": "607d9c", "Temizlik ve Oyuncak": "2fb38a"}
const KAPI := Vector3(12, 0, 18)

var urunler := {}          ## id -> Urun
var reyon_merkez := {}     ## reyon -> Vector3
var tabelalar := {}
var esyalar := {}          ## ad -> Etkilesimli
var kasalar: Array[Kasa] = []
var kameralar: Array[GuvenlikKamerasi] = []
var izgara := AStarGrid2D.new()
var isiklar: Array[Light3D] = []
var ortam: WorldEnvironment
var gunes: DirectionalLight3D
var yansima: ReflectionProbe
var gunes_gucu := 1.0
var _bolmeler: Array[Dictionary] = []


func _ready() -> void:
	Efekt.dunya = self
	add_to_group("market")
	izgara.region = Rect2i(int(-EN / HUCRE), int(-BOY / HUCRE), int(EN * 2 / HUCRE), int((BOY * 2 + 6) / HUCRE))
	izgara.cell_size = Vector2(HUCRE, HUCRE)
	izgara.offset = Vector2(HUCRE, HUCRE) * 0.5
	izgara.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	izgara.update()
	SalonKurucu.kur(self)
	for i in DIZI.size():
		_reyon(DIZI[i], Vector3(SUTUNLAR[i % 6], 0, SIRALAR[i / 6]))
	EsyaKurucu.kur(self)
	DekorKurucu.kur(self)
	if not Surum.pc():   # bilgisayarda sokağın yerinde koca bir mahalle var
		SokakKurucu.kur(self)


# --- katı cisimler ve yürüme ızgarası

func kati(merkez: Vector3, boy: Vector3, izgaraya := true) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	var s := CollisionShape3D.new()
	var k := BoxShape3D.new()
	k.size = boy
	s.shape = k
	b.add_child(s)
	b.position = merkez
	add_child(b)
	if izgaraya:
		izgara_kapat(merkez, boy)
	return b


func izgara_kapat(merkez: Vector3, boy: Vector3, pay := 0.4) -> void:
	var a := hucre(merkez - boy * 0.5 - Vector3(pay, 0, pay))
	var b := hucre(merkez + boy * 0.5 + Vector3(pay, 0, pay))
	for x in range(a.x, b.x + 1):
		for y in range(a.y, b.y + 1):
			if izgara.is_in_bounds(x, y):
				izgara.set_point_solid(Vector2i(x, y))


func hucre(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / HUCRE), floori(p.z / HUCRE))


func bos_hucre(p: Vector3) -> Vector2i:
	var h := hucre(p)
	h = h.clamp(izgara.region.position, izgara.region.end - Vector2i.ONE)
	if not izgara.is_point_solid(h):
		return h
	for r in range(1, 14):
		for x in range(-r, r + 1):
			for y in range(-r, r + 1):
				if maxi(absi(x), absi(y)) == r:
					var k := h + Vector2i(x, y)
					if izgara.is_in_boundsv(k) and not izgara.is_point_solid(k):
						return k
	return h


func yol(a: Vector3, b: Vector3) -> PackedVector3Array:
	var s := PackedVector3Array()
	for p in izgara.get_point_path(bos_hucre(a), bos_hucre(b), true):
		s.append(Vector3(p.x, 0, p.y))
	return s


## Ürünün önünde durulacak yer.
func urun_onu(id: String, uzak := 1.15) -> Vector3:
	var u: Urun = urunler[id]
	return Vector3(u.ev.origin.x + float(u.sutun["yon"]) * uzak, 0, u.ev.origin.z)


# --- reyonlar

func _reyon(ad: String, m: Vector3) -> void:
	reyon_merkez[ad] = m
	RafKurucu.govde(self, ad, m)
	kati(m + Vector3(0, 1.0, 0), Vector3(1.36, 2.0, RafKurucu.UZUN))
	var l := Veri.urunler.filter(func(u: Dictionary) -> bool: return u["reyon"] == ad)
	for i in l.size():
		_sutun(l[i]["id"], m, 1.0 if i < 5 else -1.0, (i % 5 - 2) * 1.38, (i * 2 + i / 5) % 3)
	RafKurucu.uclar(self, ad, m, l)
	var tb := Tabela.new()
	tb.kur(ad, Color(RENKLER[ad]))
	add_child(tb)
	tb.position = m + Vector3(0, 3.35, 0)
	tabelalar[ad] = tb


func _sutun(id: String, m: Vector3, yon: float, dz: float, kat: int) -> void:
	var u := Urun.new()
	u.kur(id)
	add_child(u)
	var donus := Basis(Vector3.UP, PI / 2 * yon)
	u.ev = Transform3D(donus, m + Vector3(yon * 0.53, RafKurucu.KATLAR[kat] + 0.022, dz))
	u.global_transform = u.ev
	u.sutun = {"yon": yon, "merkez": m + Vector3(yon * 0.36, 0, dz), "kat": kat}
	urunler[id] = u
	var mi := RafKurucu.sus(self, id, m, yon, dz, kat)
	_bolmeler.append({"id": id, "sus": mi, "dolu": true, "merkez": u.sutun["merkez"], "yon": yon})
	u.sutun["bolme"] = _bolmeler.size() - 1
	var ey: Vector3 = m + Vector3(yon * 0.715, RafKurucu.KATLAR[kat] - 0.03, dz)
	var y := Yapici.new()
	y.kutu(Vector3(0.012, 0.15, 0.52), ey, Doku.duz("fffdf4", 0.7))
	y.kutu(Vector3(0.013, 0.15, 0.05), ey + Vector3(0.0005 * yon, 0, 0.26 * yon), Doku.duz(Color(RENKLER[u.bilgi["reyon"]]), 0.7))
	y.bitir(self, false)
	u.etiket_yazi = Yapici.etiket(self, "", ey + Vector3(yon * 0.009, 0.004, -0.02 * yon), Vector3(0, 90 * yon, 0), 46, Color("23262e"), 0.00115)
	u.etiket_yazi.font = Yazi.kalin()
	u.etiket_yazi.line_spacing = -14
	u.tik = Yapici.etiket(self, "✔", ey + Vector3(yon * 0.014, 0.0, -0.215 * yon), Vector3(0, 90 * yon, 0), 80, Color("1fa84a"), 0.0013, 6)
	etiket_yaz(id)
	u.bakildi_isareti()


func etiket_yaz(id: String, ozel := "") -> void:
	var u: Urun = urunler[id]
	u.etiket_yazi.text = ozel if not ozel.is_empty() else "%s\n%s" % [u.bilgi["ad"], Veri.tl(Durum.fiyat(id))]


func isaretleri_yenile() -> void:
	for id: String in urunler:
		(urunler[id] as Urun).bakildi_isareti()
		etiket_yaz(id)
	for r: String in tabelalar:
		(tabelalar[r] as Tabela).yenile()


## Rafın bir bölmesini yere indirir. Süs ürünler saçılır, 25 saniye sonra raf yeniden dolar.
func bolme_supur(id: String, kuvvet := 2.4) -> bool:
	var b: Dictionary = _bolmeler[int((urunler[id] as Urun).sutun["bolme"])]
	if not b["dolu"]:
		return false
	b["dolu"] = false
	var sus: MultiMeshInstance3D = b["sus"]
	var mesh := sus.multimesh.mesh
	var n := sus.multimesh.instance_count
	for i in mini(n, 14):
		var t := sus.multimesh.get_instance_transform(i * n / mini(n, 14))
		Efekt.sac(mesh, t.origin + Vector3(float(b["yon"]) * 0.25, 0, 0), Vector3(float(b["yon"]) * randf_range(1.0, kuvvet), randf_range(0.4, 1.8), randf_range(-1, 1)))
	sus.visible = false
	(urunler[id] as Urun).dusur(Vector3(float(b["yon"]) * 2.0, 1.2, 0))
	var tw := sus.create_tween()
	tw.tween_interval(25.0)
	tw.tween_callback(func() -> void:
		b["dolu"] = true
		sus.visible = true)
	return true


func en_yakin_urun(p: Vector3, menzil := 2.0) -> Urun:
	var e: Urun = null
	var m := menzil
	for id: String in urunler:
		var u: Urun = urunler[id]
		var d := Vector2(u.ev.origin.x - p.x, u.ev.origin.z - p.z).length()
		if u.hal == Urun.Hal.RAFTA and d < m:
			m = d
			e = u
	return e


func en_yakin_reyon(p: Vector3) -> String:
	var s := ""
	var m := INF
	for r: String in reyon_merkez:
		var c: Vector3 = reyon_merkez[r]
		var d := Vector2(maxf(absf(p.x - c.x) - 0.7, 0), maxf(absf(p.z - c.z) - 3.5, 0)).length()
		if d < m:
			m = d
			s = r
	return s
