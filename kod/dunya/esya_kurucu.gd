class_name EsyaKurucu
extends RefCounted
## Şerefsizlik yapılacak bütün eşyaları salona yerleştirir. Ne yapacakları SerefIsleri içinde.


static func kur(m: Market) -> void:
	_kasalar(m)
	_danisma(m)
	_arka_odalar(m)
	_sag_duvar(m)
	_sol_duvar(m)
	_koridor(m)
	_kapi(m)
	for k: Array in [[-12, 4.0, 5.6, 0.4], [6, 4.0, 5.6, 0.0], [-6, 4.0, -13.0, 0.0], [12, 4.0, -13.0, 0.3], [12, 4.0, 14.5, PI]]:
		GuvenlikKamerasi.olustur(m, Vector3(k[0], k[1], k[2]), PI + float(k[3]) if k[2] > 0 and k[2] < 14 else float(k[3]))


static func _ekle(m: Market, anahtar: String, e: Etkilesimli) -> Etkilesimli:
	m.esyalar[anahtar] = e
	return e


static func _kasalar(m: Market) -> void:
	var xs := [-10.0, -6.0, -2.0, 2.0]
	for i in xs.size():
		m.kasalar.append(Kasa.olustur(m, i + 1, Vector3(xs[i], 0, 10.5), i == 3))
	for i in 2:
		var e := Etkilesimli.yap(m, "kendin_ode", "Kendin öde kasası", Vector3(5.6 + i * 1.7, 0, 10.6), Vector3(0.9, 1.5, 0.8), "Öde")
		e.model("mini-market/cash-register-self", 1.5, 180, Vector3(0, 0.55, 0))
		var y := Yapici.new()
		y.kutu(Vector3(0.9, 0.55, 0.8), Vector3(0, 0.275, 0), Yapici.mat("2f9e6e", 0.5))
		y.bitir(e)
		m.izgara_kapat(e.position, Vector3(0.9, 1, 0.8), 0.2)
		_ekle(m, "kendin_ode_%d" % i, e)


static func _danisma(m: Market) -> void:
	var y := Yapici.new()
	y.kutu(Vector3(5.0, 1.0, 0.8), Vector3(18.6, 0.5, 10.5), Doku.mat("planks040", 1.6, Color("f7dcbc"), 0.9, 1.0))
	y.kutu(Vector3(5.1, 0.06, 0.95), Vector3(18.6, 1.03, 10.5), Yapici.mat("fff8ea", 0.4))
	y.bitir(m)
	m.kati(Vector3(18.6, 0.5, 10.5), Vector3(5.0, 1.0, 0.8))
	Yapici.etiket(m, "DANIŞMA  ·  İADE", Vector3(18.6, 0.62, 10.08), Vector3(0, 180, 0), 72, Color.WHITE, 0.0045)
	var mk := _ekle(m, "mikrofon", Etkilesimli.yap(m, "mikrofon", "Anons mikrofonu", Vector3(17.2, 1.06, 10.4), Vector3(0.4, 0.55, 0.4), "Anons yap", Callable(), false))
	var a := Yapici.new()
	a.kutu(Vector3(0.24, 0.05, 0.24), Vector3(0, 0.03, 0), Yapici.mat("23262e", 0.4))
	a.kutu(Vector3(0.03, 0.4, 0.03), Vector3(0, 0.24, 0.02), Yapici.mat("8a93a3", 0.3), Basis(Vector3.RIGHT, 0.25))
	a.kutu(Vector3(0.09, 0.09, 0.14), Vector3(0, 0.45, -0.02), Yapici.mat("e8413c", 0.5))
	a.bitir(mk)
	var ia := _ekle(m, "iade", Etkilesimli.yap(m, "iade", "İade masası", Vector3(19.0, 1.06, 10.5), Vector3(0.6, 0.5, 0.6), "İade et", Callable(), false))
	ia.model("mini-market/cash-register", 0.55, 180)
	var pc := _ekle(m, "sikayet", Etkilesimli.yap(m, "bilgisayar", "Danışma bilgisayarı", Vector3(20.4, 1.06, 10.5), Vector3(0.6, 0.5, 0.4), "Fiyat sor", Callable(), false))
	pc.model("furniture-kit/computerScreen", 0.8, 0)


static func _arka_odalar(m: Market) -> void:
	var g := Yapici.mat("6c7788", 0.5)
	# depo
	for p: Array in [[-20.6, -17.0, 0.0], [-19.5, -17.2, 0.0], [-20.5, -15.6, 0.0], [-20.6, -17.0, 0.95], [-17.6, -17.2, 0.0]]:
		_sus(m, "furniture-kit/cardboardBoxClosed", Vector3(p[0], p[2], p[1]), 2.0, p[0] * 37)
	m.kati(Vector3(-20.2, 0.9, -16.8), Vector3(2.4, 1.8, 2.0))
	var ko := _ekle(m, "koli", Etkilesimli.yap(m, "koli", "Değerli koli", Vector3(-16.0, 0, -17.0), Vector3(1.0, 0.9, 1.0), "Bak"))
	ko.model("furniture-kit/cardboardBoxOpen", 2.1)
	Yapici.etiket(ko, "ÇOK DEĞERLİ", Vector3(0, 0.6, 0.5), Vector3.ZERO, 40, Color("c02f2b"), 0.004)
	m.izgara_kapat(ko.position, Vector3.ONE)
	var pa := _ekle(m, "salter", Etkilesimli.yap(m, "salter", "Elektrik panosu", Vector3(-21.8, 1.0, -15.0), Vector3(0.3, 0.9, 0.7), "İncele", Callable(), false))
	_kutu(pa, Vector3(0.2, 0.9, 0.65), Vector3(0, 0.45, 0), g)
	_kutu(pa, Vector3(0.06, 0.2, 0.1), Vector3(0.12, 0.5, 0), Yapici.mat("ffd23f", 0.5, 0.4))
	var kl := _ekle(m, "klima", Etkilesimli.yap(m, "klima", "Klima ayarı", Vector3(-14.2, 1.2, -17.9), Vector3(0.5, 0.4, 0.2), "Bak", Callable(), false))
	_kutu(kl, Vector3(0.45, 0.35, 0.06), Vector3(0, 0.2, 0.05), Yapici.mat("f4f5f8"))
	kl.bilgi["yazi"] = Yapici.etiket(kl, "21°", Vector3(0, 0.2, 0.09), Vector3.ZERO, 64, Color("1f7fd1"), 0.003)
	var mz := _ekle(m, "muzik", Etkilesimli.yap(m, "muzik", "Müzik kutusu", Vector3(-18.6, 0.0, -14.5), Vector3(0.8, 1.2, 0.5), "Dinle"))
	mz.model("furniture-kit/sideTable", 1.0)
	mz.model("furniture-kit/radio", 0.9, 180, Vector3(0, 0.78, 0))
	# personel odası
	var on := _ekle(m, "onluk", Etkilesimli.yap(m, "onluk", "Personel askısı", Vector3(13.2, 0, -17.2), Vector3(0.7, 1.7, 0.7), "Bak"))
	on.model("furniture-kit/coatRackStanding", 1.15)
	_kutu(on, Vector3(0.45, 0.75, 0.16), Vector3(0.12, 0.95, 0.14), Yapici.mat("2f9e6e", 0.8))
	var dl := _ekle(m, "dolap", Etkilesimli.yap(m, "dolap", "Temizlik dolabı", Vector3(20.6, 0, -16.9), Vector3(1.2, 2.2, 1.0), "Saklan"))
	_kutu(dl, Vector3(1.2, 2.2, 0.95), Vector3(0, 1.1, 0), Yapici.mat("7f8ea3", 0.5))
	_kutu(dl, Vector3(0.02, 2.0, 0.02), Vector3(0, 1.1, 0.49), Yapici.mat("23262e"))
	m.izgara_kapat(dl.position, Vector3(1.2, 1, 1))
	_sus(m, "furniture-kit/table", Vector3(17, 0, -16), 1.0, 0)
	_sus(m, "furniture-kit/chair", Vector3(16.6, 0, -15.2), 1.0, 180)
	m.kati(Vector3(17, 0.35, -16), Vector3(1.7, 0.7, 0.9))
	var pl := _ekle(m, "dolap2", Etkilesimli.yap(m, "dolap", "Tuvalet kabini", Vector3(-21.2, 0, 7.2), Vector3(1.2, 2.2, 1.2), "Saklan"))
	_kutu(pl, Vector3(1.2, 2.2, 1.2), Vector3(0, 1.1, 0), Yapici.mat("5aa7e8", 0.5))
	Yapici.etiket(pl, "WC", Vector3(0.61, 1.6, 0), Vector3(0, 90, 0), 96, Color.WHITE, 0.005)
	m.izgara_kapat(pl.position, Vector3(1.2, 1, 1.2))
	# müdür masası
	_sus(m, "furniture-kit/desk", Vector3(0, 0, -15.6), 1.35, 180)
	_sus(m, "furniture-kit/laptop", Vector3(-0.3, 1.03, -15.6), 1.0, 0)
	_sus(m, "furniture-kit/pottedPlant", Vector3(3.2, 0, -17), 1.2, 0)
	m.kati(Vector3(0, 0.5, -15.6), Vector3(2.0, 1.0, 1.1))


static func _sag_duvar(m: Market) -> void:
	for i in 4:
		var t := _ekle(m, "tv_%d" % i, Etkilesimli.yap(m, "tv", "Televizyon", Vector3(21.6, 1.1, -10.5 + i * 2.1), Vector3(0.35, 1.1, 1.7), "Kanal değiştir"))
		t.model("furniture-kit/televisionModern", 1.25, 90)
		var ek := MeshInstance3D.new()
		var em := BoxMesh.new()
		em.size = Vector3(0.02, 0.72, 1.45)
		em.material = Yapici.mat(["3fa7ff", "ff9d3f", "5fd86b", "d85fc8"][i], 0.3, 0.9)
		ek.mesh = em
		ek.position = Vector3(-0.11, 0.64, 0)
		t.add_child(ek)
		t.bilgi = {"ekran": ek, "kirik": false}
	_sus(m, "furniture-kit/speaker", Vector3(21.3, 0, -12.1), 1.0, 90)
	var kp := _ekle(m, "kapsul", Etkilesimli.yap(m, "kapsul", "Kapsül makinesi", Vector3(21.2, 0, -0.6), Vector3(0.9, 1.9, 0.9), "Jeton at (5 TL)"))
	kp.model("mini-market/gacha-machine", 1.95, -90)
	m.izgara_kapat(kp.position, Vector3(0.9, 1, 0.9))
	var or_ := _ekle(m, "oyuncaklar", Etkilesimli.yap(m, "oyuncaklar", "Oyuncak deneme rafı", Vector3(21.3, 0, 2.6), Vector3(0.9, 1.6, 2.8), "Birini dene"))
	_kutu(or_, Vector3(0.8, 0.08, 2.8), Vector3(0, 0.5, 0), Yapici.mat("ff9ec4"))
	_kutu(or_, Vector3(0.8, 0.08, 2.8), Vector3(0, 1.05, 0), Yapici.mat("9ec8ff"))
	_kutu(or_, Vector3(0.08, 1.7, 2.8), Vector3(0.4, 0.85, 0), Yapici.mat("fff1b0"))
	for i in 5:
		var o := MeshInstance3D.new()
		o.mesh = Veri.urun_mesh(["oyuncak_robot", "oyuncak_araba", "ahsap_kupler"][i % 3])
		o.position = Vector3(-0.05, 0.55 + (i % 2) * 0.55, -1.1 + i * 0.55)
		o.rotation.y = -PI / 2
		or_.add_child(o)
	m.izgara_kapat(or_.position, Vector3(0.9, 1, 2.8))
	var bl := _ekle(m, "balonlar", Etkilesimli.yap(m, "balonlar", "Balon demeti", Vector3(20.6, 0, 5.6), Vector3(0.8, 2.2, 0.8), "Dokun"))
	var balonlar: Array[Node3D] = []
	for i in 7:
		var b := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 0.2
		s.height = 0.48
		s.material = Yapici.mat(["e8413c", "ffd23f", "3fa7ff", "5fd86b", "d85fc8", "ff9d3f", "ffffff"][i], 0.25)
		b.mesh = s
		b.position = Vector3(cos(i * 0.9) * 0.3, 1.7 + (i % 3) * 0.28, sin(i * 0.9) * 0.3)
		bl.add_child(b)
		balonlar.append(b)
	bl.bilgi = {"balonlar": balonlar}
	_kutu(bl, Vector3(0.3, 0.2, 0.3), Vector3(0, 0.1, 0), Yapici.mat("8a6bd1"))
	var top := Top.new()
	top.position = Vector3(18.5, 0.3, 6.5)
	m.add_child(top)
	var tp := _ekle(m, "tup", Etkilesimli.yap(m, "tup", "Yangın tüpü", Vector3(21.8, 0.7, -13.2), Vector3(0.4, 0.8, 0.4), "Oku", Callable(), false))
	_tup(tp)


static func _tup(e: Etkilesimli) -> void:
	var s := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.11
	c.bottom_radius = 0.12
	c.height = 0.55
	c.material = Yapici.mat("d62828", 0.3)
	s.mesh = c
	s.position.y = 0.3
	e.add_child(s)
	_kutu(e, Vector3(0.1, 0.12, 0.16), Vector3(0, 0.62, 0), Yapici.mat("23262e", 0.4))


static func _sol_duvar(m: Market) -> void:
	for i in 5:
		var d := _ekle(m, "dondurucu_%d" % i, Etkilesimli.yap(m, "dondurucu", "Dondurucu dolap", Vector3(-21.2, 0, -11.5 + i * 2.55), Vector3(1.2, 2.2, 2.45), "Kapağı aç"))
		d.model("mini-market/freezers-standing", 2.42, 90)
		var c := MeshInstance3D.new()
		var cm := BoxMesh.new()
		cm.size = Vector3(0.03, 1.5, 2.0)
		cm.material = Yapici.cam(Color(0.7, 0.92, 1.0, 0.35))
		c.mesh = cm
		c.position = Vector3(0.66, 1.15, 0)
		d.add_child(c)
		d.bilgi = {"cam": c, "kirik": false, "acik": false}
		m.izgara_kapat(d.position, Vector3(1.2, 1, 2.45))
		if i % 2 == 0:
			Ses.dongu("buzdolabi_ugultu", d, -22.0, 6.0)
	var tu := _ekle(m, "tup2", Etkilesimli.yap(m, "tup", "Yangın tüpü", Vector3(-21.8, 0.7, 4.0), Vector3(0.4, 0.8, 0.4), "Oku", Callable(), false))
	_tup(tu)
	# kafe köşesi
	for p: Array in [[-19.5, 14.8], [-16.5, 14.8], [-18.0, 11.8]]:
		_sus(m, "furniture-kit/tableRound", Vector3(p[0], 0, p[1]), 1.0, 0)
		m.kati(Vector3(p[0], 0.36, p[1]), Vector3(1.2, 0.72, 1.2))
		for s: float in [-1, 1]:
			_sus(m, "furniture-kit/chairCushion", Vector3(p[0] + s * 0.98, 0, p[1]), 1.0, -90 * s)
	var td := _ekle(m, "tadim", Etkilesimli.yap(m, "tadim", "Tadım standı", Vector3(-14.0, 0, 8.2), Vector3(1.4, 1.2, 0.8), "Bir tane al"))
	_kutu(td, Vector3(1.4, 0.95, 0.7), Vector3(0, 0.475, 0), Doku.mat("woodfloor062", 1.5, Color("ffe6c4"), 0.8, 0.5))
	_kutu(td, Vector3(1.5, 0.06, 0.8), Vector3(0, 0.98, 0), Yapici.mat("ffffff"))
	_kutu(td, Vector3(1.4, 0.5, 0.05), Vector3(0, 2.0, 0.35), Yapici.mat("e8413c"))
	Yapici.etiket(td, "TADIN!", Vector3(0, 2.0, 0.31), Vector3(0, 180, 0), 90, Color.WHITE, 0.004)
	var kup: Array[Node3D] = []
	for i in 12:
		var k := _kutu(td, Vector3(0.07, 0.07, 0.07), Vector3(-0.42 + (i % 6) * 0.17, 1.05, -0.12 + (i / 6) * 0.2), Yapici.mat("ffd23f", 0.5))
		kup.append(k)
	td.bilgi = {"kupler": kup}
	m.izgara_kapat(td.position, Vector3(1.4, 1, 0.8))


static func _koridor(m: Market) -> void:
	_ekle(m, "kule", Devrilen.olustur(m, Vector3(0, 0, -3.8), "domates_konservesi", true, "Konserve kulesi"))
	_ekle(m, "stand_1", Devrilen.olustur(m, Vector3(-12, 0, -3.8), "cips", false, "Cips standı"))
	_ekle(m, "stand_2", Devrilen.olustur(m, Vector3(12, 0, -3.8), "sutlu_cikolata", false, "Çikolata standı"))
	_ekle(m, "stand_3", Devrilen.olustur(m, Vector3(-6, 0, -13.2), "portakalli_gazoz", false, "Gazoz standı"))
	var lv := _ekle(m, "levha", Etkilesimli.yap(m, "levha", "Islak zemin levhası", Vector3(6.0, 0, -3.6), Vector3(0.5, 0.8, 0.5), "Oku", Callable(), false))
	for s: float in [-1, 1]:
		_kutu(lv, Vector3(0.42, 0.75, 0.03), Vector3(0, 0.36, s * 0.12), Yapici.mat("ffd21f", 0.6), Basis(Vector3.RIGHT, s * 0.28))
		Yapici.etiket(lv, "DİKKAT\nISLAK", Vector3(0, 0.4, s * 0.145), Vector3(-16 if s > 0 else 16, 0 if s > 0 else 180, 0), 40, Color("23262e"), 0.003)
	var tz := _ekle(m, "terazi", Etkilesimli.yap(m, "terazi", "Manav terazisi", Vector3(-15.0, 0, 5.4), Vector3(0.8, 1.3, 0.7), "Tart"))
	_kutu(tz, Vector3(0.6, 0.9, 0.55), Vector3(0, 0.45, 0), Doku.mat("woodfloor062", 1.5, Color("ffe6c4"), 0.8, 0.5))
	_kutu(tz, Vector3(0.7, 0.05, 0.6), Vector3(0, 0.95, 0), Yapici.mat("c9d0da", 0.25))
	_kutu(tz, Vector3(0.4, 0.3, 0.06), Vector3(0, 1.25, 0.22), Yapici.mat("23262e", 0.3))
	tz.bilgi["yazi"] = Yapici.etiket(tz, "0 g", Vector3(0, 1.25, 0.18), Vector3(0, 180, 0), 48, Color("7dff9a"), 0.003)
	m.izgara_kapat(tz.position, Vector3(0.8, 1, 0.7))
	var fo := _ekle(m, "okuyucu", Etkilesimli.yap(m, "okuyucu", "Fiyat okuyucu", Vector3(9.0, 1.05, 4.72), Vector3(0.4, 0.5, 0.25), "Okut", Callable(), false))
	_kutu(fo, Vector3(0.32, 0.42, 0.1), Vector3(0, 0.22, 0), Yapici.mat("23262e", 0.4))
	_kutu(fo, Vector3(0.24, 0.16, 0.02), Vector3(0, 0.3, 0.055), Yapici.mat("5fd86b", 0.4, 0.8))
	var ps := _ekle(m, "poset", Etkilesimli.yap(m, "poset", "Poşet rulosu", Vector3(-15.0, 0, -3.8), Vector3(0.5, 1.2, 0.5), "Bir poşet al"))
	_kutu(ps, Vector3(0.08, 1.2, 0.08), Vector3(0, 0.6, 0), Yapici.mat("8a93a3"))
	ps.bilgi["rulo"] = _kutu(ps, Vector3(0.36, 0.2, 0.2), Vector3(0, 1.1, 0), Yapici.mat("eafff2", 0.4))
	m.izgara_kapat(ps.position, Vector3(0.5, 1, 0.5), 0.1)
	Efekt.leke(Vector3(6.9, 0, -3.7), Color("9fd4f5"), 1.5, true)


static func _kapi(m: Market) -> void:
	var kp := Kapi.new()
	kp.position = Vector3(12, 0, 18.1)
	m.add_child(kp)
	m.esyalar["kapi"] = kp
	var y := Yapici.new()
	var cam := Yapici.new()
	for x: float in [10.3, 13.7]:
		for dz: float in [-0.4, 0.4]:
			y.kutu(Vector3(0.09, 1.7, 0.09), Vector3(x, 0.85, 15.9 + dz), Doku.duz("23272f", 0.4))
		y.kutu(Vector3(0.09, 0.12, 0.9), Vector3(x, 0.06, 15.9), Doku.duz("23272f", 0.4))
		y.kutu(Vector3(0.1, 0.07, 0.9), Vector3(x, 1.72, 15.9), Doku.isik("ff4a3d", 1.8))
		cam.kutu(Vector3(0.03, 1.5, 0.72), Vector3(x, 0.9, 15.9), Yapici.cam(Color(0.6, 0.9, 1.0, 0.25)))
		m.kati(Vector3(x, 0.85, 15.9), Vector3(0.14, 1.7, 0.9), false)
	y.bitir(m)
	cam.bitir(m, false)
	var al := _ekle(m, "alarm", Etkilesimli.yap(m, "alarm", "Yangın alarmı düğmesi", Vector3(16.2, 1.2, 17.9), Vector3(0.4, 0.4, 0.2), "Oku", Callable(), false))
	_kutu(al, Vector3(0.3, 0.3, 0.08), Vector3(0, 0.2, 0), Yapici.mat("d62828", 0.4))
	_kutu(al, Vector3(0.12, 0.12, 0.06), Vector3(0, 0.2, -0.06), Yapici.mat("ffffff", 0.4))
	var pn := _ekle(m, "pano", Etkilesimli.yap(m, "pano", "Kampanya panosu", Vector3(8.4, 1.0, 17.85), Vector3(1.6, 1.2, 0.2), "Oku", Callable(), false))
	_kutu(pn, Vector3(1.6, 1.15, 0.06), Vector3(0, 0.6, 0), Yapici.mat("a06c40"))
	_kutu(pn, Vector3(1.45, 1.0, 0.03), Vector3(0, 0.6, -0.04), Yapici.mat("fffbe8"))
	pn.bilgi["yazi"] = Yapici.etiket(pn, "BU HAFTA\nPatlıcan 44 TL\nMutluluk: stokta yok", Vector3(0, 0.6, -0.06), Vector3(0, 180, 0), 48, Color("23262e"), 0.0032)
	var ar := _ekle(m, "arabalar", Etkilesimli.yap(m, "araba_park", "Alışveriş arabaları", Vector3(19.0, 0, 15.2), Vector3(3.4, 1.1, 1.2), "Bir araba al"))
	var l: Array[Node3D] = []
	for i in 5:
		l.append(ar.model("mini-market/shopping-cart", 2.1, 90, Vector3(-1.2 + i * 0.55, 0, 0)))
	ar.bilgi["arabalar"] = l
	m.izgara_kapat(ar.position, Vector3(3.4, 1, 1.2))


static func _kutu(ata: Node3D, boy: Vector3, konum: Vector3, mat: Material, donus := Basis.IDENTITY) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = boy
	b.material = mat
	n.mesh = b
	n.transform = Transform3D(donus, konum)
	ata.add_child(n)
	return n


static func _sus(m: Node3D, yol: String, konum: Vector3, olcek: float, donus: float) -> Node3D:
	var n: Node3D = (load("res://assets/kenney/" + yol + ".glb") as PackedScene).instantiate()
	n.position = konum
	n.scale = Vector3.ONE * olcek
	n.rotation_degrees.y = donus
	m.add_child(n)
	return n
