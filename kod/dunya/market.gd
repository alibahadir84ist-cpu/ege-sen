class_name Market
extends Node3D
## Salonu kurar, ürünleri raflara dizer, kişiler için yürüme ızgarasını tutar.

const EN := 22.0
const BOY := 18.0
const YUKSEK := 5.0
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
	var renk := Color(RENKLER[ad])
	var ahsap: bool = ad in ["Meyve", "Sebze", "Fırın"]
	var soguk: bool = ad in ["Süt ve Kahvaltı", "Kasap ve Balık", "Dondurulmuş"]
	var g := Yapici.mat("b98050" if ahsap else ("eef5fb" if soguk else "e6e8ee"), 0.6)
	var t := Yapici.mat("a06c40" if ahsap else ("d5e6f3" if soguk else "f4f5f8"), 0.5)
	var c := Yapici.mat(renk, 0.5)
	var y := Yapici.new()
	var uz := 7.1
	y.kutu(Vector3(1.36, 0.2, uz), m + Vector3(0, 0.1, 0), Yapici.mat(renk.darkened(0.45), 0.6))
	y.kutu(Vector3(0.07, 1.8, uz), m + Vector3(0, 1.1, 0), g)
	for h: float in [0.24, 0.8, 1.36]:
		y.kutu(Vector3(1.34, 0.045, uz), m + Vector3(0, h, 0), t)
		for s: float in [-1, 1]:
			y.kutu(Vector3(0.025, 0.1, uz), m + Vector3(s * 0.675, h + 0.005, 0), c)
	for s: float in [-1, 1]:
		y.kutu(Vector3(1.4, 2.0, 0.08), m + Vector3(0, 1.0, s * uz * 0.5), c)
	y.kutu(Vector3(0.5, 0.14, uz), m + Vector3(0, 2.02, 0), c)
	if soguk:
		for s: float in [-1, 1]:
			y.kutu(Vector3(0.04, 0.04, uz - 0.2), m + Vector3(s * 0.24, 1.93, 0), Yapici.mat("bfe9ff", 0.4, 1.6))
	y.bitir(self)
	kati(m + Vector3(0, 1.0, 0), Vector3(1.36, 2.0, uz))
	var l := Veri.urunler.filter(func(u: Dictionary) -> bool: return u["reyon"] == ad)
	for i in l.size():
		_sutun(l[i]["id"], m, 1.0 if i < 5 else -1.0, (i % 5 - 2) * 1.38, (i * 2 + i / 5) % 3)
	var tb := Tabela.new()
	tb.kur(ad, renk)
	add_child(tb)
	tb.position = m + Vector3(0, 3.35, 0)
	tabelalar[ad] = tb


func _sutun(id: String, m: Vector3, yon: float, dz: float, kat: int) -> void:
	var yuk: Array[float] = [0.265, 0.825, 1.385]
	var u := Urun.new()
	u.kur(id)
	add_child(u)
	var donus := Basis(Vector3.UP, PI / 2 * yon)
	u.ev = Transform3D(donus, m + Vector3(yon * 0.5, yuk[kat], dz))
	u.global_transform = u.ev
	u.sutun = {"yon": yon, "merkez": m + Vector3(yon * 0.36, 0, dz), "kat": kat}
	urunler[id] = u
	# süs kopyaları
	var mesh := Veri.urun_mesh(id)
	var k := mesh.get_aabb().size
	var ara := maxf(k.x, 0.12) + 0.035
	var derin := maxf(k.z, 0.12) + 0.03
	var yerler: Array[Transform3D] = []
	var yan := clampi(floori(1.26 / ara), 1, 7)
	for h in 3:
		if k.y > 0.5:
			break
		for a in yan:
			for d in clampi(floori(0.56 / derin), 1, 2):
				var z := (a - (yan - 1) * 0.5) * ara
				var x := 0.53 - d * derin
				if h == kat and absf(z) < k.x * 0.5 + 0.24 and d == 0:
					continue
				if h == kat and absf(z) < k.x * 0.3 and k.z > 0.24:
					continue
				yerler.append(Transform3D(donus.rotated(Vector3.UP, randf_range(-0.12, 0.12)), m + Vector3(yon * maxf(x, 0.2), yuk[h], dz + z)))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = yerler.size()
	for i in yerler.size():
		mm.set_instance_transform(i, yerler[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	add_child(mi)
	_bolmeler.append({"id": id, "sus": mi, "dolu": true, "merkez": u.sutun["merkez"], "yon": yon})
	u.sutun["bolme"] = _bolmeler.size() - 1
	# fiyat etiketi ve bakıldı işareti
	var ey: Vector3 = m + Vector3(yon * 0.7, yuk[kat] - 0.035, dz)
	var plaka := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(0.012, 0.13, 0.5)
	pm.material = Yapici.mat("fffbe8", 0.8)
	plaka.mesh = pm
	plaka.position = ey
	plaka.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(plaka)
	u.etiket_yazi = Yapici.etiket(self, "", ey + Vector3(yon * 0.009, 0, 0), Vector3(0, 90 * yon, 0), 40, Color("23262e"), 0.00115)
	u.tik = Yapici.etiket(self, "✔", ey + Vector3(yon * 0.012, 0.02, -0.29 * yon), Vector3(0, 90 * yon, 0), 90, Color("1fa84a"), 0.0016, 8)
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
