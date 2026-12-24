class_name Kasa
extends Etkilesimli
## Kasa: müşteri kuyruğu, kasiyer, bant ve çekmece.

var no := 1
var ekspres := false
var kuyruk: Array[Node] = []
var kasiyer: Node3D
var bekletme := 0.0       ## sıra ilerlemez
var ilerleme := 0.0
var cekmece := 24000      ## kuruş
var zil := 0
var yuk: Array[MeshInstance3D] = []
var isik: MeshInstance3D


static func olustur(m: Market, n: int, konum: Vector3, eks: bool) -> Kasa:
	var k := Kasa.new()
	k.no = n
	k.ekspres = eks
	k.tur = "kasa"
	k.ad = "Kasa %d" % n
	k.metin = "Öde"
	k.collision_layer = 5
	k.collision_mask = 0
	var s := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(1.0, 1.05, 3.0)
	s.shape = b
	s.position.y = 0.52
	k.add_child(s)
	k.position = konum
	m.add_child(k)
	m.izgara_kapat(konum, Vector3(1.0, 1, 3.0), 0.25)
	var y := Yapici.new()
	y.kutu(Vector3(0.95, 0.82, 3.0), Vector3(0, 0.41, 0), Doku.mat("planks040", 1.6, Color("f7dcbc"), 0.9, 1.0))
	y.kutu(Vector3(1.0, 0.07, 3.05), Vector3(0, 0.86, 0), Doku.duz("f6f7fa", 0.3))
	y.kutu(Vector3(0.6, 0.03, 1.7), Vector3(-0.1, 0.905, -0.6), Yapici.mat("23262e", 0.6))
	y.kutu(Vector3(0.05, 2.2, 0.05), Vector3(0.42, 1.95, 1.35), Yapici.mat("8a93a3", 0.4))
	y.bitir(k)
	k.model("mini-market/cash-register", 0.62, 90, Vector3(0.12, 0.9, 0.75))
	k.isik = MeshInstance3D.new()
	var im := BoxMesh.new()
	im.size = Vector3(0.7, 0.5, 0.14)
	im.material = Yapici.mat("e8413c" if eks else "2f9e6e", 0.5, 0.5)
	k.isik.mesh = im
	k.isik.position = Vector3(0.42, 3.1, 1.35)
	k.add_child(k.isik)
	for a: float in [0, 180]:
		Yapici.etiket(k, "EKSPRES\nEn çok 5 ürün" if eks else str(n), Vector3(0.42, 3.1, 1.35 + (0.08 if a == 0 else -0.08)), Vector3(0, a, 0), 34 if eks else 96, Color.WHITE, 0.0028 if eks else 0.004).font = Yazi.baslik()
	return k


func yazi() -> String:
	if Durum.sepet.is_empty():
		return "%s  ·  Z: Şerefsizlik" % ad
	return "E: Öde  %s  ·  Z: Şerefsizlik" % Veri.tl(Durum.sepet_toplami())


func sira_yeri(i: int) -> Vector3:
	return position + Vector3(-1.05, 0, -0.4 - i * 1.15)


func sirada(k: Node) -> int:
	return kuyruk.find(k)


func _process(dt: float) -> void:
	kuyruk = kuyruk.filter(func(k: Node) -> bool: return is_instance_valid(k))
	if bekletme > 0.0:
		bekletme -= dt
		return
	if kuyruk.is_empty() or not kuyruk[0].call("sirada_hazir"):
		ilerleme = 0.0
		return
	ilerleme += dt
	if ilerleme > 1.2 and yuk.size() < 3 and int(ilerleme * 2) > yuk.size() * 2:
		banda_koy(Veri.urunler.pick_random()["id"])
		Ses.cal("kasa_bip", global_position, -9.0)
	if ilerleme > 5.0:
		ilerleme = 0.0
		bandi_bosalt()
		Ses.cal("para_kasasi", global_position, -10.0)
		kuyruk.pop_front().call("kasadan_gecti")


func banda_koy(id: String) -> void:
	var m := MeshInstance3D.new()
	m.mesh = Veri.urun_mesh(id)
	m.scale = Vector3.ONE * 0.8
	m.position = Vector3(-0.1, 0.92, -1.2 + yuk.size() * 0.34)
	add_child(m)
	yuk.append(m)


func bandi_bosalt() -> void:
	for m in yuk:
		m.queue_free()
	yuk.clear()


func homurdan() -> void:
	for k in kuyruk:
		if k.has_method("soyle"):
			k.call("soyle", Veri.soz("soylenme"), 2.6)
			k.call("duygu", ["anger", "faceAngry", "dots3"].pick_random())
