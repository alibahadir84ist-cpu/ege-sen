class_name FirinKurucu
extends RefCounted
## Emre Bayhan'ın fırını: içine girilen dükkân, tezgâh, ocaklar ve kurcalanacak her şey.


static func kur(m: Mahalle) -> void:
	_yapi(m)
	_tezgah(m)
	_arka(m)


static func _k(ata: Node3D, boy: Vector3, konum: Vector3, mat: Material, donus := Basis.IDENTITY) -> MeshInstance3D:
	return EsyaKurucu._kutu(ata, boy, konum, mat, donus)


static func _e(m: Mahalle, ad: String, isim: String, konum: Vector3, boy: Vector3, yazi := "", kati := false) -> Etkilesimli:
	return MahalleKurucu.esya(m, ad, ad, isim, konum, boy, yazi, kati)


static func _yapi(m: Mahalle) -> void:
	var tugla := Doku.mat("bricks105", 2.2, Color("ffd9bd"), 1.0, 1.0)
	var karo := Doku.mat("tiles133a", 1.6, Color("fff6e6"), 0.6, 0.8)
	var ahsap := Doku.mat("planks040", 1.8, Color("ffe0b8"), 0.8, 0.9)
	var koyu := Doku.duz("4a2f1c", 0.6)
	var y := Yapici.new()
	y.kutu(Vector3(16, 0.04, 14), Vector3(-18, 0.0, 46.5), Doku.mat("woodfloor051", 2.4, Color("ffe0bb"), 0.7, 0.4))
	y.kutu(Vector3(16.4, 0.25, 14.4), Vector3(-18, 4.3, 46.5), Doku.duz("f4e7d2", 0.9))
	for x: float in [-26, -10]:
		y.kutu(Vector3(0.3, 4.2, 14), Vector3(x, 2.1, 46.5), tugla)
		m.kati(Vector3(x, 2.1, 46.5), Vector3(0.3, 4.2, 14))
	y.kutu(Vector3(16, 4.2, 0.3), Vector3(-18, 2.1, 53.5), karo)
	m.kati(Vector3(-18, 2.1, 53.5), Vector3(16, 4.2, 0.3))
	# cephe: iki vitrin, ortada açık kapı
	for s: float in [-1, 1]:
		var cx := -18 + s * 4.7
		y.kutu(Vector3(6.6, 0.8, 0.3), Vector3(cx, 0.4, 39.5), ahsap)
		y.kutu(Vector3(6.6, 1.0, 0.3), Vector3(cx, 3.7, 39.5), ahsap)
		for x: float in [-3.25, 0, 3.25]:
			y.kutu(Vector3(0.14, 2.5, 0.2), Vector3(cx + x, 2.0, 39.5), koyu)
		m.kati(Vector3(cx, 2.1, 39.5), Vector3(6.6, 4.2, 0.3))
	y.kutu(Vector3(3.0, 1.2, 0.3), Vector3(-18, 3.6, 39.5), ahsap)
	y.kutu(Vector3(16.6, 0.9, 0.5), Vector3(-18, 4.75, 39.6), koyu)
	y.kutu(Vector3(1.6, 3.2, 1.6), Vector3(-13.4, 5.6, 51.5), tugla)
	for i in 9:
		y.kutu(Vector3(1.84, 0.06, 1.7), Vector3(-25.3 + i * 1.83, 3.15, 38.7), Doku.duz("d9913a" if i % 2 == 0 else "fff6e6", 0.8), Basis(Vector3.RIGHT, -0.3))
	y.kutu(Vector3(3.4, 0.02, 1.6), Vector3(-18, 0.03, 40.6), Doku.duz("7a3b22", 0.95))
	y.bitir(m)
	var c := Yapici.new()
	for s: float in [-1, 1]:
		c.kutu(Vector3(6.4, 2.4, 0.04), Vector3(-18 + s * 4.7, 2.0, 39.5), Yapici.cam(Color(0.85, 0.95, 1.0, 0.12)))
	c.bitir(m, false)
	var t := _e(m, "firin_tabela", "Dükkân tabelası", Vector3(-18, 1.75, 39.15), Vector3(9.0, 3.4, 0.5), "", false)
	t.collision_layer = 4
	_k(t, Vector3(9.4, 1.3, 0.2), Vector3(0, 3.35, 0), Doku.duz("c8553d", 0.5))
	var l := Yapici.etiket(t, "EMRE BAYHAN FIRINI", Vector3(0, 3.42, -0.12), Vector3(0, 180, 0), 130, Color("fff6e0"), 0.0058)
	l.font = Yazi.baslik()
	t.bilgi["yazi"] = l
	Yapici.etiket(t, "1987'den beri sıcak", Vector3(0, 2.9, -0.12), Vector3(0, 180, 0), 50, Color("ffe0a8"), 0.005)
	(t.get_child(0) as CollisionShape3D).position.y = 1.7
	Efekt.dunya = m.market
	var d := CPUParticles3D.new()
	var dm := SphereMesh.new()
	dm.radius = 0.35
	dm.height = 0.7
	dm.radial_segments = 8
	dm.rings = 4
	var mt := Yapici.cam(Color(0.92, 0.92, 0.95, 0.35))
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dm.material = mt
	d.mesh = dm
	d.amount = 14
	d.lifetime = 4.0
	d.direction = Vector3(0.3, 1, 0)
	d.spread = 12.0
	d.gravity = Vector3(0.15, 0.2, 0)
	d.initial_velocity_max = 0.9
	d.position = Vector3(-13.4, 7.3, 51.5)
	m.add_child(d)
	m.set_meta("baca", d)
	for p: Vector3 in [Vector3(-22, 3.4, 43), Vector3(-14, 3.4, 43), Vector3(-18, 3.4, 49.5)]:
		var o := OmniLight3D.new()
		o.position = p
		o.omni_range = 8.0
		o.light_energy = 1.7
		o.light_color = Color("ffd6a0")
		o.distance_fade_enabled = true
		o.distance_fade_begin = 45.0
		o.set_meta("hep", true)
		m.add_child(o)
		m.lambalar.append(o)
	Ses.dongu("buzdolabi_ugultu", MahalleKurucu.model(m, "furniture-kit/radio", Vector3(-24.6, 1.12, 47.2), 1.4, 160), -22.0, 8.0)


static func _tezgah(m: Mahalle) -> void:
	var ahsap := Doku.mat("planks040", 1.8, Color("ffe0b8"), 0.8, 0.9)
	var y := Yapici.new()
	y.kutu(Vector3(11.4, 1.05, 0.9), Vector3(-20.1, 0.53, 47.1), ahsap)
	y.kutu(Vector3(11.6, 0.08, 1.1), Vector3(-20.1, 1.09, 47.1), Doku.duz("f6efe2", 0.25))
	y.bitir(m)
	m.kati(Vector3(-20.1, 0.55, 47.1), Vector3(11.4, 1.1, 0.9))
	var s := _e(m, "simit_tezgah", "Simit tepsisi", Vector3(-21.6, 1.1, 46.95), Vector3(1.8, 0.6, 0.8), "Kokla")
	_k(s, Vector3(1.8, 0.05, 0.8), Vector3(0, 0.05, 0), Doku.duz("8c949e", 0.3, 0.7))
	var l: Array[Node3D] = []
	for i in 12:
		l.append(MahalleKurucu.simit(s, Vector3(-0.66 + (i % 4) * 0.44, 0.12 + (i / 8) * 0.08, -0.2 + ((i / 4) % 2) * 0.38)))
	s.bilgi["simit"] = l
	var b := _e(m, "borek", "Börek tepsisi", Vector3(-23.9, 1.1, 46.95), Vector3(1.5, 0.5, 0.8), "Kokla")
	var bg := Node3D.new()
	b.add_child(bg)
	_k(bg, Vector3(1.5, 0.06, 0.8), Vector3(0, 0.05, 0), Doku.duz("8c949e", 0.3, 0.7))
	for i in 8:
		_k(bg, Vector3(0.3, 0.13, 0.32), Vector3(-0.53 + (i % 4) * 0.35, 0.14, -0.18 + (i / 4) * 0.36), Doku.duz("dca04e", 0.6))
	b.bilgi["govde"] = bg
	var ks := _e(m, "firin_kasa", "Fırının kasası", Vector3(-16.6, 1.1, 47.1), Vector3(0.8, 0.7, 0.7), "Dokunma")
	_k(ks, Vector3(0.7, 0.25, 0.6), Vector3(0, 0.15, 0), Doku.duz("3a3f4a", 0.4))
	_k(ks, Vector3(0.6, 0.3, 0.2), Vector3(0, 0.42, 0.12), Doku.duz("565d6b", 0.4), Basis(Vector3.RIGHT, 0.4))
	_k(ks, Vector3(0.4, 0.1, 0.02), Vector3(0, 0.48, -0.02), Doku.isik("7dffb0", 1.6), Basis(Vector3.RIGHT, 0.4))
	var v := _e(m, "veresiye", "Veresiye defteri", Vector3(-15.4, 1.1, 47.0), Vector3(0.6, 0.35, 0.6), "Oku")
	_k(v, Vector3(0.44, 0.07, 0.56), Vector3(0, 0.06, 0), Doku.duz("2f4a8a", 0.7))
	_k(v, Vector3(0.4, 0.075, 0.5), Vector3(0.02, 0.062, 0), Doku.duz("fff8e6", 0.9))
	var tz := _e(m, "tuz", "Tuz ve şeker kavanozu", Vector3(-19.4, 1.1, 47.0), Vector3(0.9, 0.55, 0.5), "TUZ solda, ŞEKER sağda")
	for i in 2:
		_k(tz, Vector3(0.3, 0.36, 0.3), Vector3(-0.22 + i * 0.44, 0.2, 0), Yapici.cam(Color(0.96, 0.97, 1.0, 0.75)))
		_k(tz, Vector3(0.32, 0.07, 0.32), Vector3(-0.22 + i * 0.44, 0.41, 0), Doku.duz(["2f6fd0", "e8413c"][i], 0.5))
	tz.bilgi["yazi"] = Yapici.etiket(tz, "TUZ   ŞEKER", Vector3(0, 0.2, -0.17), Vector3(0, 180, 0), 40, Color("23262e"), 0.0022)
	# vitrin
	var p := _e(m, "pasta", "Doğum günü pastası", Vector3(-23.2, 0.9, 40.5), Vector3(1.1, 0.9, 1.0), "Üstünde “Mutlu Yıllar Hüsnü” yazıyor")
	var pg := Node3D.new()
	p.add_child(pg)
	for i in 2:
		var n := MeshInstance3D.new()
		var cy := CylinderMesh.new()
		cy.top_radius = 0.42 - i * 0.13
		cy.bottom_radius = cy.top_radius
		cy.height = 0.26
		cy.radial_segments = 22
		cy.material = Doku.duz(["f9d3e0", "fffaf0"][i], 0.6)
		n.mesh = cy
		n.position.y = 0.16 + i * 0.26
		pg.add_child(n)
	for i in 5:
		_k(pg, Vector3(0.03, 0.16, 0.03), Vector3(cos(i * 1.256) * 0.18, 0.62, sin(i * 1.256) * 0.18), Doku.isik("ffd23f", 1.2))
	p.bilgi["govde"] = pg
	var vt := Yapici.new()
	for s2: float in [-1, 1]:
		vt.kutu(Vector3(6.0, 0.86, 1.1), Vector3(-18 + s2 * 4.7, 0.44, 40.45), ahsap)
		m.kati(Vector3(-18 + s2 * 4.7, 0.45, 40.45), Vector3(6.0, 0.9, 1.1))
	vt.bitir(m)
	for i in 6:
		MahalleKurucu.model(m, "food-kit/" + ["loaf-baguette", "loaf", "croissant", "loaf-round", "pie", "donut-chocolate"][i], Vector3([-21.6, -20.6, -16.2, -14.9, -13.6, -12.3][i], 0.88, 40.5), [1.4, 1.1, 1.5, 1.3, 1.1, 1.5][i], 40 + i * 30)
	var kp := _e(m, "kapali", "AÇIK levhası", Vector3(-16.15, 1.35, 39.2), Vector3(0.8, 0.6, 0.35), "Çevirme")
	_k(kp, Vector3(0.75, 0.45, 0.05), Vector3(0, 0.3, 0), Doku.duz("2f9e6e", 0.5))
	kp.bilgi["yazi"] = Yapici.etiket(kp, "AÇIK", Vector3(0, 0.3, -0.035), Vector3(0, 180, 0), 80, Color.WHITE, 0.003)
	MahalleKurucu.tabela(m, "Tuzlu mu tatlı mı\ndiye sormayınız", Vector3(-10.2, 2.4, 44.0), -90, Vector2(2.4, 0.9), "8a5a34", 44)


static func _arka(m: Mahalle) -> void:
	var tas := Doku.mat("bricks105", 1.6, Color("e8b592"), 1.0, 1.0)
	var y := Yapici.new()
	for x: float in [-23, -19.6]:   # taş ocaklar
		y.kutu(Vector3(3.0, 2.5, 1.5), Vector3(x, 1.25, 52.6), tas)
		y.kutu(Vector3(1.7, 0.9, 0.1), Vector3(x, 1.35, 51.83), Doku.duz("1a1210", 0.9))
		y.kutu(Vector3(1.5, 0.2, 0.12), Vector3(x, 1.0, 51.82), Doku.isik("ff8a2a", 5.0))
		y.kutu(Vector3(2.0, 0.12, 0.3), Vector3(x, 0.86, 51.75), Doku.duz("565d6b", 0.4))
		m.kati(Vector3(x, 1.25, 52.6), Vector3(3.0, 2.5, 1.5))
	y.kutu(Vector3(3.0, 0.08, 1.2), Vector3(-15.6, 0.95, 50.4), Doku.duz("f6efe2", 0.4))   # hamur masası
	for x: float in [-1.4, 1.4]:
		for z: float in [-0.5, 0.5]:
			y.kutu(Vector3(0.1, 0.92, 0.1), Vector3(-15.6 + x, 0.46, 50.4 + z), Doku.duz("8a5a34", 0.7))
	m.kati(Vector3(-15.6, 0.5, 50.4), Vector3(3.0, 1.0, 1.2))
	y.kutu(Vector3(3.2, 0.06, 0.35), Vector3(-15.6, 2.0, 53.15), Doku.duz("8a5a34", 0.7))
	y.bitir(m)
	var o := _e(m, "ocak", "Fırının sıcaklık ayarı", Vector3(-21.3, 1.0, 51.6), Vector3(0.5, 0.8, 0.4), "Şu an 220 derece")
	_k(o, Vector3(0.36, 0.5, 0.08), Vector3(0, 0.35, 0), Doku.duz("23272f", 0.5))
	o.bilgi["yazi"] = Yapici.etiket(o, "220°", Vector3(0, 0.45, -0.05), Vector3(0, 180, 0), 60, Color("7dffb0"), 0.003)
	_k(o, Vector3(0.12, 0.12, 0.08), Vector3(0, 0.24, -0.05), Doku.duz("e8413c", 0.4))
	var ol := OmniLight3D.new()
	ol.position = Vector3(-21.3, 1.4, 50.9)
	ol.omni_range = 5.0
	ol.light_energy = 1.6
	ol.light_color = Color("ff9a4a")
	ol.set_meta("hep", true)
	m.add_child(ol)
	m.lambalar.append(ol)
	var h := _e(m, "hamur", "Hamur teknesi", Vector3(-16.3, 0.98, 50.4), Vector3(1.1, 0.6, 0.9), "Mis gibi hamur")
	_k(h, Vector3(1.0, 0.22, 0.8), Vector3(0, 0.12, 0), Doku.duz("c98f55", 0.7))
	var hm := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.36
	sm.height = 0.5
	sm.radial_segments = 20
	sm.rings = 10
	sm.material = Doku.duz("fbeed3", 0.85)
	hm.mesh = sm
	hm.position.y = 0.24
	h.add_child(hm)
	h.bilgi["hamur"] = hm
	var k := _e(m, "oklava", "Emre'nin oklavası", Vector3(-14.6, 0.98, 50.2), Vector3(0.9, 0.4, 0.5), "Emre'nin göz bebeği")
	_k(k, Vector3(0.7, 0.09, 0.09), Vector3(0, 0.08, 0), Doku.duz("c98f55", 0.6))
	_k(k, Vector3(0.95, 0.045, 0.045), Vector3(0, 0.08, 0), Doku.duz("8a5a34", 0.6))
	for i in 2:
		var u := _e(m, ["un_cuval", "susam"][i], ["Un çuvalı", "Susam çuvalı"][i], Vector3(-11.4, 0, 49.6 + i * 1.6), Vector3(1.0, 1.1, 1.0), "Ağır")
		u.collision_layer = 5
		m.kapat(u.position, Vector3(1, 1, 1))
		_k(u, Vector3(0.85, 0.9, 0.75), Vector3(0, 0.45, 0), Doku.duz(["efe6d2", "d9b77a"][i], 0.95))
		_k(u, Vector3(0.5, 0.18, 0.45), Vector3(0, 0.98, 0), Doku.duz(["ffffff", "f2dca6"][i], 0.95))
		Yapici.etiket(u, ["UN", "SUSAM"][i], Vector3(-0.44, 0.5, 0), Vector3(0, -90, 0), 80, Color("7a4a2a"), 0.0036)
	# yardım işi: sıcak tepsi ocağın önünden vitrine
	var t := _e(m, "tepsi", "Sıcak poğaça tepsisi", Vector3(-18.0, 0.9, 51.9), Vector3(1.0, 0.7, 0.7), "Vitrine taşı (Emre'ye yardım)")
	var tg := Node3D.new()
	t.add_child(tg)
	_k(tg, Vector3(0.9, 0.05, 0.6), Vector3(0, 0.1, 0), Doku.duz("8c949e", 0.3, 0.7))
	for i in 6:
		_k(tg, Vector3(0.2, 0.13, 0.18), Vector3(-0.28 + (i % 3) * 0.28, 0.18, -0.13 + (i / 3) * 0.26), Doku.duz("e0a550", 0.6))
	_k(t, Vector3(1.0, 0.06, 0.7), Vector3(0, 0.02, 0), Doku.duz("565d6b", 0.5))
	_k(t, Vector3(0.1, 0.9, 0.1), Vector3(0, -0.45, 0), Doku.duz("565d6b", 0.5))
	t.bilgi["govde"] = tg
	var r := _e(m, "vitrin_raf", "Vitrin rafı", Vector3(-18.5, 1.1, 47.1), Vector3(0.9, 0.14, 0.8), "Tepsinin yeri burası")
	_k(r, Vector3(0.9, 0.03, 0.7), Vector3(0, 0.02, 0), Doku.duz("c8553d", 0.5))
