class_name MahalleKurucu
extends RefCounted
## Cadde, binalar, evler, bahçeler ve park.

static var _kutular := {}


static func kur(m: Mahalle) -> void:
	_zemin(m)
	_binalar(m)
	_evler(m)
	_park(m)
	_cadde(m)
	_kahve(m)
	_bahce_esyalari(m)
	_arabalar(m)
	_agaclar(m)
	_lambalar(m)
	m.trafik = Trafik.kur(m)


# --- ortak kısayollar

static func model(ata: Node3D, yol: String, konum: Vector3, olcek := 1.0, donus := 0.0, renk := Color.WHITE) -> Node3D:
	var n: Node3D = (load("res://assets/kenney/" + yol + ".glb") as PackedScene).instantiate()
	n.position = konum
	n.scale = Vector3.ONE * olcek
	n.rotation_degrees.y = donus
	ata.add_child(n)
	if renk != Color.WHITE:
		tonla(n, renk)
	return n


static func tonla(n: Node3D, renk: Color, metal := 0.0) -> void:
	for g in n.find_children("*", "MeshInstance3D", true, false):
		var mi := g as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var mt := mi.get_active_material(i) as BaseMaterial3D
			if mt:
				mt = mt.duplicate()
				mt.albedo_color = renk
				mt.metallic = metal
				mi.set_surface_override_material(i, mt)


static func kutu(yol: String) -> AABB:
	if not _kutular.has(yol):
		_kutular[yol] = Veri.sahne_mesh("res://assets/kenney/" + yol + ".glb").get_aabb()
	return _kutular[yol]


## Modeli koyar, ölçüsü kadar katı cisim ekler, yürüme ızgarasını kapatır.
static func yapi(m: Mahalle, yol: String, konum: Vector3, olcek: float, donus := 0.0, renk := Color.WHITE) -> Node3D:
	var n := model(m, yol, konum, olcek, donus, renk)
	var k := kutu(yol)
	m.kati(konum + Basis(Vector3.UP, deg_to_rad(donus)) * k.get_center() * olcek, k.size * olcek, true, deg_to_rad(donus))
	return n


## Aynı modelden çok sayıda: tek çizimde.
static func cok(ata: Node3D, yol: String, l: Array, menzil := 0.0, renk := Color.WHITE) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Veri.sahne_mesh("res://assets/kenney/" + yol + ".glb")
	for i in mm.mesh.get_surface_count():   # Kenney'nin turkuaz yaprakları burada çimene uysun
		var mt := mm.mesh.surface_get_material(i) as BaseMaterial3D
		var yaprak := mt.resource_name.begins_with("leafs")
		if mt and (yaprak or renk != Color.WHITE):
			mt = mt.duplicate()
			mt.albedo_color = Color("5fa544") if yaprak else renk
			mm.mesh.surface_set_material(i, mt)
	mm.instance_count = l.size()
	for i in l.size():
		mm.set_instance_transform(i, l[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.visibility_range_end = menzil
	ata.add_child(n)
	return n


static func yer(p: Vector3, olcek := 1.0, donus := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, deg_to_rad(donus)).scaled(Vector3.ONE * olcek), p)


static func esya(m: Mahalle, ad: String, tur: String, isim: String, konum: Vector3, boy: Vector3, yazi := "", kati_mi := true) -> Etkilesimli:
	var e := Etkilesimli.yap(m, tur, isim, konum, boy, yazi, Callable(), kati_mi)
	e.bilgi["mahalle"] = true
	m.esyalar[ad] = e
	if kati_mi:
		m.kapat(konum, boy)
	return e


static func tabela(ata: Node3D, metin: String, konum: Vector3, aci: float, boy: Vector2, renk: String, yazi_boy := 90) -> Label3D:
	var n := Node3D.new()
	n.position = konum
	n.rotation_degrees.y = aci
	ata.add_child(n)
	var y := Yapici.new()
	y.kutu(Vector3(boy.x + 0.12, boy.y + 0.12, 0.12), Vector3.ZERO, Doku.duz("20252e", 0.5))
	y.kutu(Vector3(boy.x, boy.y, 0.14), Vector3.ZERO, Doku.duz(renk, 0.55))
	y.bitir(n)
	var l := Yapici.etiket(n, metin, Vector3(0, 0, 0.08), Vector3.ZERO, yazi_boy, Color("fffaf0"), 0.006, 0)
	l.font = Yazi.baslik()
	return l


# --- zemin

static func _zemin(m: Mahalle) -> void:
	var cim := Doku.mat("grass004", 3.2, Color("c4e08f"), 1.0, 0.5)
	var asfalt := Doku.mat("asphalt031", 4.0, Color("7b808b"), 1.0, 0.8)
	var kaldirim := Doku.mat("pavingstones128", 3.0, Color("f2ece3"), 1.0, 0.8)
	for x: StandardMaterial3D in [cim, asfalt, kaldirim]:   # dış zemin ıslak gibi parlamasın
		x.metallic_specular = 0.08 if x == cim else 0.2
	var y := Yapici.new()
	for x in range(-150, 150, 30):
		for z in [33.0, 63.0, 93.0]:
			y.kutu(Vector3(30, 0.1, 30), Vector3(x + 15, -0.1, z), cim)
		y.kutu(Vector3(30, 0.1, 42), Vector3(x + 15, -0.13, -3), cim)
	y.kutu(Vector3(260, 0.1, 9.6), Vector3(0, -0.055, 29.0), asfalt)
	y.kutu(Vector3(260, 0.1, 5.9), Vector3(0, -0.045, 21.2), kaldirim)
	for s: float in [-1, 1]:
		y.kutu(Vector3(126, 0.1, 5.6), Vector3(s * 67.0, -0.045, 36.7), kaldirim)
		y.kutu(Vector3(3.0, 0.1, 36), Vector3(s * 5.5, -0.045, 57.4), kaldirim)
		y.kutu(Vector3(126, 0.1, 2.6), Vector3(s * 67.0, -0.045, 76.6), kaldirim)
		y.kutu(Vector3(126, 0.1, 2.4), Vector3(s * 67.0, -0.045, 87.2), kaldirim)
		y.kutu(Vector3(3.0, 0.1, 22), Vector3(s * 5.5, -0.045, 99.4), kaldirim)
	y.kutu(Vector3(8, 0.1, 78), Vector3(0, -0.056, 72.8), asfalt)
	y.kutu(Vector3(260, 0.1, 8.1), Vector3(0, -0.057, 82.0), asfalt)
	y.kutu(Vector3(56, 0.1, 5), Vector3(-36, -0.05, 57.0), Doku.mat("concrete034", 3.0, Color("9a958c"), 1.0, 0.6))
	var cizgi := Doku.duz("f2f2ee", 0.8)
	for i in range(-32, 33):
		if absi(i) > 1 and i not in [3]:
			y.kutu(Vector3(1.8, 0.02, 0.16), Vector3(i * 4.0, -0.012, 29.0), cizgi)
	for i in range(0, 17):
		if absf(38.0 + i * 4.0 - 82.0) > 4.5:
			y.kutu(Vector3(0.16, 0.02, 1.8), Vector3(0, -0.012, 38.0 + i * 4.0), cizgi)
	for i in 9:   # yaya geçitleri: market kapısı ve kavşak
		y.kutu(Vector3(3.4, 0.02, 0.5), Vector3(12, -0.012, 24.8 + i * 1.05), cizgi)
		y.kutu(Vector3(0.5, 0.02, 2.6), Vector3(-3.6 + i * 0.9, -0.012, 36.4), cizgi)
	y.kutu(Vector3(4.2, 0.03, 2.0), Vector3(12, 0.015, 19.6), Doku.duz("2f9e6e", 0.95))
	y.bitir(m, false)
	m.kati(Vector3(0, -0.5, 63), Vector3(260, 1, 100), false)
	m.kati(Vector3(58.5, -0.5, 5), Vector3(73, 1, 28), false)
	m.kati(Vector3(-58.5, -0.5, 5), Vector3(73, 1, 28), false)
	for s: float in [-1, 1]:   # mahalle sınırı
		m.kati(Vector3(s * 94.5, 10, 110), Vector3(1, 60, 200), false)
		var t := tabela(m, "MAHALLE SINIRI\nOtobüs durağı arkanda", Vector3(s * 93.4, 3.0, 36.6), -90 * s, Vector2(3.6, 1.3), "3d6fb5", 50)
		t.line_spacing = -8
	m.kati(Vector3(0, 40, 214.5), Vector3(200, 60, 1), false)
	# yolun ortası pahalı, yaya geçidi ucuz: insanlar geçitten geçer
	m.izgara.fill_weight_scale_region(Rect2i(-94, 24, 188, 10), 5.0)
	m.izgara.fill_weight_scale_region(Rect2i(10, 24, 4, 10), 1.0)
	m.izgara.fill_weight_scale_region(Rect2i(-94, 78, 188, 8), 1.6)


# --- binalar

## Bitişik nizam bina sırası.
const BINA_RENK := ["ffffff", "ffe2b8", "ffd0c2", "d9ecff", "e2f2d0", "f3dcff", "fff0a8"]
const EV_RENK := ["ffe9b0", "ffc9b5", "cfe6ff", "ffffff", "e6ffd0", "ffd6ea", "f4d9b0"]


static func _sira(m: Mahalle, x0: float, x1: float, z: float, donus: float, l: Array, olcek := 7.0) -> void:
	var x := x0
	var i := 0
	while x < x1:
		var y: String = "city-kit/building-" + str(l[i % l.size()])
		var k := kutu(y)
		var en := k.size.x * olcek
		if x + en > x1 + 2.5:
			break
		var n := model(m, y, Vector3(x + en * 0.5, 0, z), olcek, donus, Color(BINA_RENK[absi(int(x) + i * 3) % BINA_RENK.size()]))
		n.position.x -= (Basis(Vector3.UP, deg_to_rad(donus)) * k.get_center() * olcek).x
		x += en + 0.15
		i += 1
	m.kati(Vector3((x0 + x) * 0.5, 6, z), Vector3(x - x0, 12, 7.0))


static func _binalar(m: Mahalle) -> void:
	_sira(m, 23.6, 33.0, 13.0, 0, ["c"])
	_sira(m, 33.2, 46.8, 12.6, 0, ["e"], 8.0)
	_sira(m, 47.2, 93.5, 13.0, 0, ["b", "a", "f", "d", "g", "h", "c"])
	_sira(m, -93.5, -23.4, 13.0, 0, ["d", "h", "g", "a", "f", "c", "b", "e", "a"])
	_sira(m, -93.5, -59.0, 43.6, 180, ["a", "g", "c", "f", "d"])
	_sira(m, -57.6, -44.6, 43.8, 180, ["e"], 7.6)
	_sira(m, 54.5, 93.5, 43.6, 180, ["g", "b", "h", "f", "a", "d"])
	tabela(m, "KARAKOL", Vector3(39.8, 4.3, 17.2), 0, Vector2(5.2, 1.0), "24407a", 120)
	tabela(m, "HASTANE", Vector3(-51.3, 4.2, 39.4), 180, Vector2(5.2, 1.0), "d64545", 120)
	for a: Array in [["BERBER HAYRİ", 60.5, 39.9, 180.0, "8a3b6b"], ["TERZİ", 74.0, 39.9, 180.0, "7a5a2a"], ["ÇİÇEKÇİ", 87.0, 39.9, 180.0, "2f9e6e"], ["ECZANE", -65.0, 39.9, 180.0, "c23b3b"], ["KIRTASİYE", -79.0, 39.9, 180.0, "2f6fd0"],
		["KASAP RECEP", 55.0, 16.7, 0.0, "a83232"], ["MANAV", 70.0, 16.7, 0.0, "4fae4a"], ["HALI YIKAMA", -40.0, 16.7, 0.0, "2aa9b3"], ["ÇİLİNGİR", -58.0, 16.7, 0.0, "565d6b"], ["PASTACI (RAKİP)", -76.0, 16.7, 0.0, "e0498a"]]:
		tabela(m, a[0], Vector3(a[1], 3.6, a[2]), a[3], Vector2(4.4, 0.8), a[4], 78)
	# ufukta görünen uzak binalar
	for i in 9:
		model(m, "city-kit/building-" + ["f", "g", "b"][i % 3], Vector3(-112, 0, 20 + i * 13.0), 11.0, 90)
		model(m, "city-kit/building-" + ["g", "a", "f"][i % 3], Vector3(112, 0, 20 + i * 13.0), 11.0, -90)


static func _evler(m: Mahalle) -> void:
	var l := ["b", "d", "n", "s", "u", "c", "k", "e", "r", "g", "a", "i", "h"]
	var cit: Array = []
	var i := 0
	for x: float in [-84, -70, -56, -42, -28, -14]:   # sokağın kuzeyi, kapılar güneye bakar
		yapi(m, "city-kit-suburban/building-type-" + str(l[i % l.size()]), Vector3(x, 0, 66.4), 7.4, 0, Color(EV_RENK[i % 7]))
		_cit(m, cit, x, 74.4)
		i += 1
	for x: float in [-84, -70, -56, -42, -28, -14, 14, 28, 42, 56, 70, 84]:   # güneyi
		yapi(m, "city-kit-suburban/building-type-" + str(l[i % l.size()]), Vector3(x, 0, 98.4), 7.4, 180, Color("ffb347") if x == 14.0 else Color(EV_RENK[(i * 3 + 1) % 7]))
		_cit(m, cit, x, 89.4)
		i += 1
	cok(m, "city-kit-suburban/fence", cit, 90.0, Color("d9c2a6"))
	var ev := esya(m, "ev", "ev", "Evin", Vector3(Mahalle.EV_KAPI.x, 0, Mahalle.EV_KAPI.z), Vector3(1.5, 2.3, 0.5), "Eve gir, ganimeti sakla")
	_k(ev, Vector3(1.3, 2.2, 0.12), Vector3(0, 1.1, 0), Doku.duz("e8413c", 0.5))
	_k(ev, Vector3(0.1, 0.1, 0.1), Vector3(0.45, 1.05, -0.1), Doku.duz("ffd23f", 0.3, 0.8))
	tabela(m, "EGE'NİN EVİ", Vector3(14, 2.75, 94.7), 180, Vector2(2.6, 0.5), "f2b01e", 54)


static func _cit(_m: Mahalle, l: Array, x: float, z: float) -> void:
	for i in range(-2, 3):
		if i != 0:   # ortası bahçe kapısı
			l.append(yer(Vector3(x + i * 2.4, 0, z), 5.0, 0))


static func _k(ata: Node3D, boy: Vector3, konum: Vector3, mat: Material, donus := Basis.IDENTITY) -> MeshInstance3D:
	return EsyaKurucu._kutu(ata, boy, konum, mat, donus)


# --- park

static func _park(m: Mahalle) -> void:
	var y := Yapici.new()
	var tas := Doku.mat("pavingstones128", 2.4, Color("e6dccb"), 1.0, 0.8)
	y.kutu(Vector3(3, 0.06, 33), Vector3(30, -0.01, 57.4), tas)
	y.kutu(Vector3(44, 0.06, 3), Vector3(30, -0.012, 57.0), tas)
	y.kutu(Vector3(12, 0.06, 12), Vector3(30, -0.008, 57.0), tas)
	y.kutu(Vector3(8, 0.05, 6), Vector3(42, -0.01, 66.5), Doku.duz("d9b77a", 1.0))
	y.bitir(m, false)
	var c := esya(m, "cesme", "cesme", "Dilek çeşmesi", Vector3(30, 0, 57), Vector3(7.6, 1.3, 7.6), "Dilek tut (1 TL)")
	c.model("fantasy-town-kit/fountain-round-detail", 4.0)
	var su := _k(c, Vector3(5.6, 0.06, 5.6), Vector3(0, 0.78, 0), Yapici.cam(Color(0.35, 0.75, 0.95, 0.6)))
	c.bilgi["su"] = su
	var fis := CPUParticles3D.new()
	var dm := SphereMesh.new()
	dm.radius = 0.05
	dm.height = 0.1
	dm.radial_segments = 6
	dm.rings = 3
	dm.material = Yapici.cam(Color(0.75, 0.93, 1.0, 0.75))
	fis.mesh = dm
	fis.amount = 90
	fis.lifetime = 1.1
	fis.direction = Vector3.UP
	fis.spread = 16.0
	fis.initial_velocity_min = 3.6
	fis.initial_velocity_max = 4.6
	fis.position.y = 1.7
	c.add_child(fis)
	Ses.dongu("g_su_1", c, -10.0, 16.0)
	var paralar: Array[Node3D] = []
	for i in 18:
		var a := i * 2.4
		paralar.append(_k(c, Vector3(0.12, 0.03, 0.12), Vector3(cos(a) * (1.4 + i % 4 * 0.35), 0.82, sin(a) * (1.4 + i % 4 * 0.35)), Doku.duz("ffd23f", 0.2, 0.9)))
	c.bilgi["paralar"] = paralar
	# heykel
	var h := esya(m, "heykel", "heykel", "Kurucu müdür heykeli", Vector3(30, 0, 45), Vector3(1.8, 3.4, 1.8), "Oku")
	_k(h, Vector3(1.8, 1.1, 1.8), Vector3(0, 0.55, 0), Doku.mat("concrete034", 1.5, Color("cfc8ba")))
	var g := h.model("mini-characters/character-male-d", 3.6, 180, Vector3(0, 1.1, 0))
	for x in g.find_children("*", "MeshInstance3D", true, false):
		(x as MeshInstance3D).material_override = Doku.duz("8c7a4a", 0.35, 0.75)
	(g.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer).play("emote-yes")
	(g.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer).pause()
	Yapici.etiket(h, "KURUCU MÜDÜR\n“Önce bakınız.”", Vector3(0, 0.6, -0.92), Vector3(0, 180, 0), 56, Color("4a3f2a"), 0.004)
	# salıncak
	var s := esya(m, "salincak", "salincak", "Salıncak", Vector3(42, 0, 67), Vector3(3.4, 2.6, 0.6), "", false)
	for x: float in [-1.7, 1.7]:
		for z: float in [-0.7, 0.7]:
			_k(s, Vector3(0.1, 2.7, 0.1), Vector3(x, 1.3, z * 0.55), Doku.duz("e8413c", 0.4), Basis(Vector3.RIGHT, -z * 0.35))
	_k(s, Vector3(3.6, 0.1, 0.1), Vector3(0, 2.55, 0), Doku.duz("e8413c", 0.4))
	var otur: Array[Node3D] = []
	for x: float in [-0.8, 0.8]:
		var o := Node3D.new()
		o.position = Vector3(x, 2.5, 0)
		s.add_child(o)
		_k(o, Vector3(0.6, 0.06, 0.3), Vector3(0, -1.95, 0), Doku.duz("2f6fd0", 0.5))
		for d: float in [-0.27, 0.27]:
			_k(o, Vector3(0.03, 1.95, 0.03), Vector3(d, -0.98, 0), Doku.duz("9aa4ac", 0.3, 0.8))
		var t := o.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		t.tween_property(o, "rotation:x", 0.16, 1.1)
		t.tween_property(o, "rotation:x", -0.16, 1.1)
		otur.append(o)
	s.bilgi["otur"] = otur
	# banklar
	var n := 0
	for p: Array in [[Vector3(25, 0, 51.5), 0.0], [Vector3(35, 0, 51.5), 0.0], [Vector3(25, 0, 62.5), 180.0], [Vector3(35, 0, 62.5), 180.0], [Vector3(14, 0, 59.6), 180.0]]:
		var b := esya(m, "bank_%d" % n, "bank", "Boyalı bank", p[0], Vector3(1.9, 1.0, 0.9), "Otur")
		b.model("graveyard-kit/bench", 2.4, p[1])
		b.bilgi["yazi"] = null
		if n < 2:
			var kg := Node3D.new()
			b.add_child(kg)
			kg.position = Vector3(0, 0.95, 0.42)
			_k(kg, Vector3(0.95, 0.5, 0.02), Vector3.ZERO, Doku.duz("fffdf2", 0.9))
			for r: float in [0, 180]:
				Yapici.etiket(kg, "DİKKAT\nBOYALIDIR", Vector3(0, 0, 0.015 if r == 0 else -0.015), Vector3(0, r, 0), 60, Color("d62828"), 0.0034)
			b.bilgi["yazi"] = kg
		n += 1
	# güvercinler
	var gv := esya(m, "guvercin", "guvercin", "Güvercinler", Vector3(17, 0, 52), Vector3(3.2, 0.9, 3.2), "Yem at", false)
	var kuslar: Array[Node3D] = []
	for i in 12:
		var k := Node3D.new()
		var a := i * 2.399
		k.position = Vector3(cos(a), 0, sin(a)) * (0.4 + i * 0.1)
		k.rotation.y = a * 3.0
		gv.add_child(k)
		_k(k, Vector3(0.16, 0.15, 0.26), Vector3(0, 0.17, 0), Doku.duz(["9aa3b2", "7f8898", "c9ced8"][i % 3], 0.8))
		_k(k, Vector3(0.1, 0.12, 0.1), Vector3(0, 0.29, 0.12), Doku.duz("5f7f74", 0.5))
		_k(k, Vector3(0.03, 0.03, 0.07), Vector3(0, 0.28, 0.19), Doku.duz("f2a03c", 0.6))
		kuslar.append(k)
	gv.bilgi["kuslar"] = kuslar
	# top ve oyun alanı
	var tp := esya(m, "top", "top", "Çocukların topu", Vector3(45.5, 0, 51.6), Vector3(0.7, 0.7, 0.7), "Pas ver", false)
	var tm := MeshInstance3D.new()
	tm.mesh = Veri.urun_mesh("plastik_top")
	tm.scale = Vector3.ONE * 1.3
	tp.add_child(tm)
	tp.bilgi["gorsel"] = tm
	var cit: Array = []
	for i in 18:
		if absf(8.8 + i * 2.42 - 30.0) > 2.6:
			cit.append(yer(Vector3(8.8 + i * 2.42, 0, 41.2), 5.0))
			cit.append(yer(Vector3(8.8 + i * 2.42, 0, 73.6), 5.0))
	cok(m, "city-kit-suburban/fence", cit, 80.0, Color("d9c2a6"))
	tabela(m, "ÇİMLERE BASMAYINIZ\n(Bakabilirsiniz)", Vector3(26.4, 1.5, 41.0), 180, Vector2(2.6, 0.9), "4fae4a", 46)


# --- cadde eşyaları

static func _cadde(m: Mahalle) -> void:
	var d := esya(m, "durak", "durak", "Otobüs durağı", Mahalle.DURAK + Vector3(0, 0, -1.6), Vector3(4.6, 2.6, 0.5), "Otobüse bin, günü bitir")
	_k(d, Vector3(4.6, 2.3, 0.08), Vector3(0, 1.3, -0.1), Yapici.cam(Color(0.7, 0.9, 1.0, 0.3)))
	for x: float in [-2.3, 2.3]:
		_k(d, Vector3(0.12, 2.6, 0.12), Vector3(x, 1.3, 0), Doku.duz("2c3038", 0.4))
		_k(d, Vector3(0.12, 0.12, 1.7), Vector3(x, 2.55, 0.75), Doku.duz("2c3038", 0.4))
	_k(d, Vector3(5.0, 0.12, 2.0), Vector3(0, 2.66, 0.7), Doku.duz("e8413c", 0.5))
	_k(d, Vector3(3.4, 0.1, 0.5), Vector3(0, 0.5, 0.3), Doku.duz("c98f55", 0.6))
	var dl := Yapici.etiket(d, "OTOBÜS DURAĞI  ·  EVE DÖN", Vector3(0, 2.66, 1.72), Vector3.ZERO, 62, Color.WHITE, 0.0055)
	dl.font = Yazi.baslik()
	# simitçi
	var s := esya(m, "simit_araba", "simit_araba", "Simitçi arabası", Vector3(16.2, 0, 36.6), Vector3(1.6, 1.8, 1.2), "Bak")
	s.model("fantasy-town-kit/stall-red", 1.55, 180)
	var hl: Array[Node3D] = []
	for i in 6:
		hl.append(simit(s, Vector3(-0.45 + (i % 3) * 0.45, 0.95 + (i / 3) * 0.1, -0.35)))
	s.bilgi["simit"] = hl
	# telefon kulübesi
	var t := esya(m, "telefon", "telefon", "Telefon kulübesi", Vector3(8.4, 0, 36.9), Vector3(1.0, 2.4, 1.0), "Saatini sor")
	_k(t, Vector3(1.0, 0.2, 1.0), Vector3(0, 2.35, 0), Doku.duz("d62828", 0.4))
	_k(t, Vector3(1.0, 0.1, 1.0), Vector3(0, 0.05, 0), Doku.duz("d62828", 0.4))
	for x: float in [-0.46, 0.46]:
		for z: float in [-0.46, 0.46]:
			_k(t, Vector3(0.08, 2.3, 0.08), Vector3(x, 1.2, z), Doku.duz("d62828", 0.4))
	_k(t, Vector3(0.4, 0.6, 0.2), Vector3(0, 1.4, 0.3), Doku.duz("23272f", 0.5))
	_k(t, Vector3(0.9, 2.1, 0.02), Vector3(0, 1.2, 0.46), Yapici.cam())
	# yön tabelası
	var yn := esya(m, "yon", "yon", "Yön tabelası", Vector3(-8.6, 0, 36.2), Vector3(0.6, 3.0, 0.6), "Oku")
	_k(yn, Vector3(0.12, 3.0, 0.12), Vector3(0, 1.5, 0), Doku.duz("6b4a2b", 0.8))
	var ok := Node3D.new()
	ok.position.y = 2.4
	yn.add_child(ok)
	for a: Array in [["KÜTÜPHANE →", 0.35, "2f6fd0"], ["← DOOM KALESİ", -0.2, "2a5c39"]]:
		_k(ok, Vector3(2.2, 0.42, 0.08), Vector3(0, a[1], 0), Doku.duz(a[2], 0.6))
		for r: float in [0, 180]:
			Yapici.etiket(ok, a[0], Vector3(0, a[1], 0.05 if r == 0 else -0.05), Vector3(0, r, 0), 52, Color.WHITE, 0.0045)
	yn.bilgi["ok"] = ok
	# trafik kutusu ve koniler
	var tk := esya(m, "trafik", "trafik", "Trafik ışığı kutusu", Vector3(8.2, 0, 23.0), Vector3(0.7, 1.3, 0.5), "Kurcalamak yasaktır")
	_k(tk, Vector3(0.7, 1.3, 0.45), Vector3(0, 0.65, 0), Doku.duz("8c949e", 0.5, 0.3))
	_k(tk, Vector3(0.2, 0.2, 0.02), Vector3(0, 0.95, 0.23), Doku.duz("ffd23f", 0.6))
	var kn := esya(m, "koni", "koni", "Koni yığını", Vector3(47.5, 0, 36.6), Vector3(1.4, 1.0, 1.0), "Bak")
	for i in 4:
		kn.model("city-roads/construction-cone", 8.5, i * 40, Vector3(-0.4 + (i % 2) * 0.8, 0.0, -0.2 + (i / 2) * 0.45))
	# ilan panosu
	var il := esya(m, "ilan", "ilan", "Mahalle panosu", Vector3(-7.6, 0, 40.6), Vector3(0.4, 2.2, 2.2), "Oku")
	_k(il, Vector3(0.12, 1.3, 2.1), Vector3(0, 1.45, 0), Doku.duz("a06c40", 0.8))
	for z: float in [-0.9, 0.9]:
		_k(il, Vector3(0.12, 0.9, 0.12), Vector3(0, 0.45, z), Doku.duz("6b4a2b", 0.8))
	_k(il, Vector3(0.02, 1.1, 1.9), Vector3(0.08, 1.45, 0), Doku.duz("fff8e6", 0.9))
	il.bilgi["yazi"] = Yapici.etiket(il, "KAYIP KEDİ: PAŞA\nGri, asil, huysuz.\nBulana 100 TL", Vector3(0.1, 1.45, 0), Vector3(0, 90, 0), 56, Color("23262e"), 0.004)
	# scooterlar
	for i in 3:
		var sc := esya(m, "scooter_%d" % i, "scooter", "Kiralık scooter", Vector3(26.5 + i * 0.9, 0, 36.8), Vector3(0.5, 1.2, 1.3), "Kirala (25 TL)", false)
		scooter_gorsel(sc)
	# çöp kutuları
	for i in 5:
		var p: Vector3 = [Vector3(-27.0, 0, 36.6), Vector3(34.5, 0, 36.6), Vector3(-6.8, 0, 66), Vector3(-47, 0, 58.6), Vector3(52, 0, 21.4)][i]
		var c := esya(m, "cop_%d" % i, "cop", "Çöp kutusu", p, Vector3(0.9, 1.1, 0.9), "Kapağı kapalı")
		var gv := Node3D.new()
		c.add_child(gv)
		_k(gv, Vector3(0.75, 0.95, 0.75), Vector3(0, 0.48, 0), Doku.duz("3a6b4f", 0.6))
		_k(gv, Vector3(0.85, 0.1, 0.85), Vector3(0, 1.0, 0), Doku.duz("2b523c", 0.6))
		c.bilgi["govde"] = gv
	# kediler
	var kd := esya(m, "kediler", "kediler", "Sokak kedileri", Vector3(-20, 0, 57), Vector3(2.4, 0.9, 1.6), "Sev", false)
	var kl: Array[Node3D] = []
	for i in 5:
		var k := kd.model("cube-pets/animal-cat", 0.62 + i * 0.05, i * 70, Vector3(-0.9 + i * 0.45, 0, (i % 2) * 0.6 - 0.3))
		kl.append(k)
	kd.bilgi["kediler"] = kl
	var pk := esya(m, "pasa", "pasa", "Gri bir kedi (Paşa mı?)", Vector3(-59, 0, 57.4), Vector3(0.9, 0.9, 0.9), "Kucağına al", false)
	pk.bilgi["kedi"] = pk.model("cube-pets/animal-cat", 0.9, 90)
	tonla(pk.bilgi["kedi"], Color("9fb0c8"))
	tabela(m, "ARKA SOKAK\n(burada bir şey olmaz)", Vector3(-8.0, 2.6, 54.2), 90, Vector2(3.0, 0.9), "565d6b", 46)


static func simit(ata: Node3D, p: Vector3) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.075
	t.outer_radius = 0.17
	t.rings = 14
	t.ring_segments = 8
	t.material = Doku.duz("b8702c", 0.75)
	n.mesh = t
	n.position = p
	ata.add_child(n)
	return n


static func scooter_gorsel(ata: Node3D) -> Node3D:
	var n := Node3D.new()
	ata.add_child(n)
	_k(n, Vector3(0.24, 0.07, 0.95), Vector3(0, 0.17, 0), Doku.duz("23272f", 0.5))
	_k(n, Vector3(0.06, 1.05, 0.06), Vector3(0, 0.66, -0.5), Doku.duz("5fd86b", 0.4), Basis(Vector3.RIGHT, 0.12))
	_k(n, Vector3(0.62, 0.05, 0.05), Vector3(0, 1.17, -0.43), Doku.duz("23272f", 0.5))
	for z: float in [-0.52, 0.48]:
		_k(n, Vector3(0.07, 0.24, 0.24), Vector3(0, 0.12, z), Doku.duz("15181d", 0.8), Basis(Vector3.RIGHT, 0.78))
	return n


# --- kahvehane

static func _kahve(m: Mahalle) -> void:
	_sira(m, -42.4, -28.0, 43.8, 180, ["e", "a"], 7.4)
	tabela(m, "KAHVEHANE", Vector3(-35.4, 3.7, 40.0), 180, Vector2(5.4, 0.9), "8a5a34", 100)
	var yz := Yapici.new()
	for i in 6:
		yz.kutu(Vector3(1.7, 0.06, 2.6), Vector3(-39.8 + i * 1.72, 3.0, 38.6), Doku.duz("c23b3b" if i % 2 == 0 else "fdf6ea", 0.8), Basis(Vector3.RIGHT, -0.2))
	yz.bitir(m)
	for a: Array in [["tavla", "tavla", "Tavla masası", Vector3(-37, 0, 37.6), "Seyret"], ["cay", "cay", "Çay tepsisi", Vector3(-32.6, 0, 37.6), "Otur, çay iç"]]:
		var t := esya(m, a[0], a[1], a[2], a[3], Vector3(1.1, 0.95, 1.1), a[4])
		_k(t, Vector3(1.1, 0.06, 1.1), Vector3(0, 0.78, 0), Doku.duz("9a6236", 0.5))
		_k(t, Vector3(0.12, 0.76, 0.12), Vector3(0, 0.38, 0), Doku.duz("2c3038", 0.5))
		for s: float in [-1, 1]:
			model(m, "furniture-kit/chair", a[3] + Vector3(s * 1.05, 0, 0), 1.0, 90 * -s)
	var tv: Etkilesimli = m.esyalar["tavla"]
	_k(tv, Vector3(0.7, 0.05, 0.7), Vector3(0, 0.83, 0), Doku.duz("6b3f1f", 0.5))
	var tas: Array[Node3D] = []
	for i in 14:
		tas.append(_k(tv, Vector3(0.055, 0.03, 0.055), Vector3(-0.28 + (i % 7) * 0.093, 0.875, -0.24 if i < 7 else 0.24), Doku.duz("f7f1e3" if i % 3 else "23272f", 0.4)))
	tv.bilgi["tas"] = tas
	var c: Etkilesimli = m.esyalar["cay"]
	for i in 4:
		var p := Vector3(-0.25 + (i % 2) * 0.5, 0.81, -0.2 + (i / 2) * 0.4)
		_k(c, Vector3(0.16, 0.015, 0.16), p, Doku.duz("f4f6f8", 0.3))
		_k(c, Vector3(0.08, 0.13, 0.08), p + Vector3(0, 0.07, 0), Yapici.cam(Color(0.72, 0.18, 0.05, 0.85)))


# --- bahçeler

static func _bahce_esyalari(m: Mahalle) -> void:
	var i := 0
	for p: Array in [[-70, 74.2, 180], [-42, 74.2, 180], [-14, 74.2, 180], [28, 89.6, 0], [56, 89.6, 0]]:
		var z := esya(m, "zil_%d" % i, "zil", "Kapı zili", Vector3(float(p[0]) - 1.7, 0, p[1]), Vector3(0.45, 1.5, 0.45), "Bas (gerçekten misafirsen)")
		_k(z, Vector3(0.3, 1.4, 0.3), Vector3(0, 0.7, 0), Doku.mat("bricks105", 1.2, Color("ffe3cc")))
		_k(z, Vector3(0.12, 0.12, 0.34), Vector3(0, 1.2, 0), Doku.isik("ffd23f", 1.4))
		z.bilgi["kapi"] = Vector3(float(p[0]), 0, 71.8 if float(p[1]) < 80.0 else 92.8)
		i += 1
	i = 0
	for p: Array in [[-28, 75.0], [-56, 75.0], [42, 88.9], [70, 88.9]]:
		var k := esya(m, "posta_%d" % i, "posta", "Posta kutusu", Vector3(float(p[0]) + 1.8, 0, p[1]), Vector3(0.45, 1.3, 0.6), "Başkasının mektubu okunmaz")
		_k(k, Vector3(0.08, 0.95, 0.08), Vector3(0, 0.48, 0), Doku.duz("6b4a2b", 0.8))
		_k(k, Vector3(0.36, 0.32, 0.56), Vector3(0, 1.1, 0), Doku.duz(["e8413c", "2f6fd0", "ffd23f", "2f9e6e"][i], 0.45))
		k.bilgi["bayrak"] = _k(k, Vector3(0.03, 0.24, 0.08), Vector3(0.2, 1.26, 0), Doku.duz("ffffff", 0.5))
		i += 1
	var c := esya(m, "cuce", "cuce", "Bahçe cücesi", Vector3(-31.5, 0, 72.2), Vector3(0.6, 1.0, 0.6), "Selam ver", false)
	cuce_gorsel(c)
	var cm := esya(m, "camasir", "camasir", "Çamaşır ipi", Vector3(-46.6, 0, 72.0), Vector3(4.2, 1.9, 0.4), "Ütü ister bunlar", false)
	for x: float in [-2.1, 2.1]:
		_k(cm, Vector3(0.1, 2.0, 0.1), Vector3(x, 1.0, 0), Doku.duz("8c949e", 0.5))
	_k(cm, Vector3(4.2, 0.02, 0.02), Vector3(0, 1.9, 0), Doku.duz("ffffff", 0.8))
	var bez: Array[MeshInstance3D] = []
	for x in 5:
		bez.append(_k(cm, Vector3(0.62, 0.8 - (x % 2) * 0.25, 0.03), Vector3(-1.6 + x * 0.8, 1.48 + (x % 2) * 0.12, 0), Doku.duz("fdfdfb", 0.95)))
	cm.bilgi["bez"] = bez
	var ho := esya(m, "hortum", "hortum", "Bahçe hortumu", Vector3(24.2, 0, 91.4), Vector3(0.8, 1.0, 0.8), "Musluk kapalı", false)
	_k(ho, Vector3(0.12, 0.8, 0.12), Vector3(0, 0.4, 0), Doku.duz("8c949e", 0.4, 0.6))
	for r in 3:
		var tr := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.24
		tm.outer_radius = 0.31
		tm.rings = 18
		tm.ring_segments = 6
		tm.material = Doku.duz("2f9e6e", 0.5)
		tr.mesh = tm
		tr.position = Vector3(0, 0.06 + r * 0.06, 0.35)
		ho.add_child(tr)
	var cb := esya(m, "cim", "cim", "Çim biçme makinesi", Vector3(45.4, 0, 91.6), Vector3(0.9, 1.0, 1.1), "Motoru soğuk", false)
	_k(cb, Vector3(0.7, 0.35, 0.9), Vector3(0, 0.35, 0), Doku.duz("e8413c", 0.4))
	_k(cb, Vector3(0.6, 0.06, 0.06), Vector3(0, 1.0, 0.85), Doku.duz("23272f", 0.5))
	for x: float in [-0.28, 0.28]:
		_k(cb, Vector3(0.04, 0.9, 0.04), Vector3(x, 0.72, 0.65), Doku.duz("8c949e", 0.4, 0.6), Basis(Vector3.RIGHT, 0.5))
	i = 0
	for x: float in [-56, 70]:
		var kz := x < 0
		var pn := esya(m, "pencere_%d" % i, "pencere", "Salon penceresi", Vector3(x + 2.4, 1.1, 71.7 if kz else 94.2), Vector3(1.6, 1.3, 0.3), "Perde kapalı", false)
		_k(pn, Vector3(1.6, 1.3, 0.1), Vector3(0, 0.65, 0), Doku.duz("fdf6ea", 0.6))
		pn.bilgi["cam"] = _k(pn, Vector3(1.4, 1.1, 0.12), Vector3(0, 0.65, 0), Doku.duz("9fd3ee", 0.1, 0.3))
		i += 1


static func cuce_gorsel(n: Node3D) -> void:
	_k(n, Vector3(0.34, 0.3, 0.26), Vector3(0, 0.15, 0), Doku.duz("2f6fd0", 0.6))
	_k(n, Vector3(0.28, 0.24, 0.26), Vector3(0, 0.42, 0), Doku.duz("f2c09a", 0.7))
	_k(n, Vector3(0.24, 0.2, 0.08), Vector3(0, 0.34, 0.14), Doku.duz("ffffff", 0.9))
	var s := MeshInstance3D.new()
	var k := CylinderMesh.new()
	k.top_radius = 0.0
	k.bottom_radius = 0.21
	k.height = 0.44
	k.radial_segments = 10
	k.material = Doku.duz("e8413c", 0.6)
	s.mesh = k
	s.position.y = 0.75
	n.add_child(s)


# --- park etmiş arabalar

static func _arabalar(m: Mahalle) -> void:
	var i := 0
	for p: Array in [["sedan", -62, 79.3], ["suv", -36, 79.3], ["hatchback-sports", -20, 84.8], ["van", 20, 84.8], ["taxi", 36, 79.3], ["sedan", 62, 84.8]]:
		var a := esya(m, "araba_%d" % i, "araba", "Park etmiş araba", Vector3(p[1], 0, p[2]), Vector3(4.1, 1.8, 2.1), "Senin değil")
		a.bilgi["govde"] = a.model("car-kit/" + str(p[0]), 1.45, 90)
		i += 1
	var pa := esya(m, "polis_arabasi", "polis_arabasi", "Polis arabası", Vector3(44.6, 0, 20.4), Vector3(4.1, 2.1, 2.1), "Dokunma")
	pa.bilgi["govde"] = pa.model("car-kit/sedan", 1.45, 90)
	tonla(pa.bilgi["govde"], Color("8fb4ff"))
	Yapici.etiket(pa, "POLİS", Vector3(0, 0.95, 1.1), Vector3.ZERO, 90, Color.WHITE, 0.005, 8)
	pa.bilgi["isik"] = [_k(pa, Vector3(0.3, 0.16, 0.5), Vector3(0, 1.98, -0.35), Doku.duz("2f6fd0", 0.3)), _k(pa, Vector3(0.3, 0.16, 0.5), Vector3(0, 1.98, 0.35), Doku.duz("d62828", 0.3))]


static func _agaclar(m: Mahalle) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	var a: Array = []
	var b: Array = []
	var c: Array = []
	for x in range(-88, 90, 11):
		if absi(x) > 8 and not (x > -44 and x < -26) and absf(x - 23.0) > 4.0 and absf(x - 12.0) > 4.0:
			a.append(yer(Vector3(x, 0, 23.0), 3.2, r.randf() * 360))
	for p: Vector3 in [Vector3(12, 0, 46), Vector3(18, 0, 45), Vector3(41, 0, 45), Vector3(48, 0, 46), Vector3(11, 0, 69), Vector3(19, 0, 67), Vector3(24, 0, 70), Vector3(36, 0, 70), Vector3(50, 0, 70), Vector3(50, 0, 60), Vector3(10.4, 0, 54), Vector3(37, 0, 47.5)]:
		b.append(yer(p, 4.6 + r.randf(), r.randf() * 360))
		m.kati(p + Vector3.UP * 1.5, Vector3(0.7, 3, 0.7))
	for x in range(-91, 92, 14):
		if absi(x) > 9:
			c.append(yer(Vector3(x, 0, 103.8), 5.0 + r.randf(), r.randf() * 360))
			if x < 0:
				c.append(yer(Vector3(x, 0, 61.0), 3.6, r.randf() * 360))
	for i in 150:   # dağın eteği ve sırtlar
		var p := Vector3(r.randf_range(-92, 92), 0, r.randf_range(112, 208))
		var y := KaleKurucu.yukseklik(p.x, p.z)
		if KaleKurucu.yola_uzaklik(p) > 4.5 and Vector2(p.x, p.z - Mahalle.KALE.z).length() > 36.0:
			c.append(yer(Vector3(p.x, y - 0.2, p.z), r.randf_range(3.0, 5.4), r.randf() * 360))
	cok(m, "nature-kit/tree_default", a)
	cok(m, "nature-kit/tree_oak", b)
	cok(m, "graveyard-kit/pine", c.filter(func(t: Transform3D) -> bool: return t.origin.z > 110.0).map(func(t: Transform3D) -> Transform3D: return Transform3D(t.basis.scaled(Vector3.ONE * 0.7), t.origin)))
	cok(m, "nature-kit/tree_oak", c.filter(func(t: Transform3D) -> bool: return t.origin.z <= 110.0))
	var cicek: Array = []
	for i in 60:
		cicek.append(yer(Vector3(r.randf_range(9, 51), 0, [r.randf_range(42, 50), r.randf_range(64, 73)][i % 2]), 2.2, r.randf() * 360))
	cok(m, "nature-kit/flower_yellowA", cicek.slice(0, 20), 45.0)
	cok(m, "nature-kit/flower_redA", cicek.slice(20, 40), 45.0)
	cok(m, "nature-kit/flower_purpleA", cicek.slice(40), 45.0)


static func _lambalar(m: Mahalle) -> void:
	var l: Array = []
	var i := 0
	for p: Array in [[-80, 24.0, 0], [-54, 24.0, 0], [-28, 24.0, 0], [2, 23.6, 0], [30, 24.0, 0], [60, 24.0, 0], [84, 24.0, 0], [-68, 34.6, 180], [-26.6, 34.6, 180], [22, 34.6, 180], [54, 34.6, 180],
		[-4.4, 48, 90], [-4.4, 70, 90], [30, 50.4, 0], [38, 62, 0], [-70, 78.2, 180], [-40, 78.2, 180], [20, 78.2, 180], [50, 78.2, 180], [-4.4, 100, 90]]:
		l.append(yer(Vector3(p[0], 0, p[1]), 6.2, p[2]))
		var o := OmniLight3D.new()
		o.position = Vector3(p[0], 4.0, p[1]) + Basis(Vector3.UP, deg_to_rad(float(p[2]))) * Vector3(0, 0, 0.9)
		o.omni_range = 13.0
		o.light_color = Color("ffd9a0")
		o.distance_fade_enabled = true
		o.distance_fade_begin = 60.0
		o.distance_fade_length = 15.0
		o.visible = false
		m.add_child(o)
		m.lambalar.append(o)
		i += 1
	cok(m, "city-roads/light-curved", l)
