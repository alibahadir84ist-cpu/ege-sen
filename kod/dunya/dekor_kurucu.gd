class_name DekorKurucu
extends RefCounted
## Salonu dolduran süs: çiçek standı, oyun köşesi, bitkiler, afişler, depo rafları, kasa önü şekerlikleri.


static func kur(m: Market) -> void:
	_cicek(m)
	_oyun_kosesi(m)
	_bitkiler(m)
	_asili(m)
	_kasa_onu(m)
	_depo(m)
	_mudur(m)
	_sepetler(m)
	_kampanya(m)
	_isiklar(m)


static func _koy(m: Node3D, yol: String, p: Vector3, olcek := 1.0, donus := 0.0) -> Node3D:
	var n: Node3D = (load("res://assets/kenney/%s.glb" % yol) as PackedScene).instantiate()
	n.position = p
	n.scale = Vector3.ONE * olcek
	n.rotation_degrees.y = donus
	m.add_child(n)
	return n


static func _cicek(m: Market) -> void:
	var o := Vector3(16.4, 0, 16.9)
	var mese := Doku.mat("woodfloor062", 1.5, Color("ffe6c4"), 0.8, 0.5)
	var y := Yapici.new()
	for i in 3:
		y.kutu(Vector3(2.4, 0.28 + i * 0.28, 0.42), o + Vector3(0, 0.14 + i * 0.14, -0.42 + i * 0.42), mese)
	y.bitir(m)
	m.kati(o + Vector3(0, 0.5, 0), Vector3(2.4, 1.0, 1.3))
	var l := ["flower_redA", "flower_yellowA", "flower_purpleA", "flower_redB", "flower_yellowB", "flower_purpleB"]
	for i in 3:
		for a in 5:
			var p := o + Vector3(-0.95 + a * 0.475, 0.28 + i * 0.28, -0.42 + i * 0.42)
			var s := MeshInstance3D.new()
			var c := CylinderMesh.new()
			c.top_radius = 0.13
			c.bottom_radius = 0.09
			c.height = 0.2
			c.radial_segments = 14
			c.material = Doku.duz(["e07a2f", "f6f7fa", "2aa9b3"][(a + i) % 3], 0.6)
			s.mesh = c
			s.position = p + Vector3(0, 0.1, 0)
			m.add_child(s)
			_koy(m, "nature-kit/" + l[(a + i * 2) % 6], p + Vector3(0, 0.17, 0), 1.5, a * 50)
	var t := Yapici.etiket(m, "ÇİÇEKLER", o + Vector3(0, 0.18, -0.65), Vector3(0, 180, 0), 60, Color("fff3d6"), 0.0034)
	t.font = Yazi.baslik()


static func _oyun_kosesi(m: Market) -> void:
	var l := [["claw-machine", -17.0 + 6.4, 2.3], ["claw-machine", -9.0, 2.3], ["arcade-machine", -7.4, 2.3], ["arcade-machine", -6.0, 2.3], ["pinball", -4.4, 2.1], ["vending-machine", -2.4, 2.3], ["vending-machine", -0.9, 2.3], ["prize-wheel", 0.9, 2.2], ["ticket-machine", 2.4, 2.2]]
	for k: Array in l:
		_koy(m, "mini-arcade/" + k[0], Vector3(k[1], 0, 17.1), k[2], 180)
		m.kati(Vector3(k[1], 0.9, 17.1), Vector3(1.2, 1.8, 1.0))
	var y := Yapici.new()
	y.kutu(Vector3(14.6, 0.012, 2.4), Vector3(-4.1, 0.006, 16.7), Doku.duz("3a2a5c", 0.8))
	y.kutu(Vector3(14.6, 0.014, 0.08), Vector3(-4.1, 0.008, 15.5), Doku.isik("ff5fc8", 1.6))
	y.kutu(Vector3(5.6, 0.7, 0.1), Vector3(-5, 3.0, 17.6), Doku.duz("241a3a", 0.5))
	y.kutu(Vector3(5.7, 0.05, 0.12), Vector3(-5, 3.37, 17.58), Doku.isik("ff5fc8", 2.6))
	y.kutu(Vector3(5.7, 0.05, 0.12), Vector3(-5, 2.63, 17.58), Doku.isik("5fd8ff", 2.6))
	y.bitir(m, false)
	var t := Yapici.etiket(m, "OYUN KÖŞESİ", Vector3(-5, 3.0, 17.53), Vector3(0, 180, 0), 120, Color("ffe1f6"), 0.0042)
	t.font = Yazi.baslik()
	for k: Array in [[Vector3(-8.5, 2.4, 16.2), "ff7ad9"], [Vector3(-1.6, 2.4, 16.2), "6fd6ff"]]:
		SalonKurucu._omni(m, k[0], 4.2, 1.6, k[1])


static func _bitkiler(m: Market) -> void:
	for p: Vector3 in [Vector3(-11.9, 0, 17.0), Vector3(4.2, 0, 17.0), Vector3(-10.9, 0, -13.2), Vector3(10.9, 0, -13.2), Vector3(-4.6, 0, -17.2), Vector3(4.6, 0, -17.2), Vector3(21.2, 0, 12.6), Vector3(-21.2, 0, 5.6)]:
		var s := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.34
		c.bottom_radius = 0.25
		c.height = 0.6
		c.material = Doku.duz("f6f2ea", 0.5)
		s.mesh = c
		s.position = p + Vector3(0, 0.3, 0)
		m.add_child(s)
		_koy(m, "nature-kit/plant_bushLarge", p + Vector3(0, 0.55, 0), 2.1, p.x * 31)
		_koy(m, "nature-kit/plant_flatTall", p + Vector3(0, 0.55, 0), 2.0, p.z * 23)
		m.kati(p + Vector3(0, 0.5, 0), Vector3(0.6, 1.0, 0.6))


## Kasaların ve ana koridorun üstünde asılı kampanya bezleri.
static func _asili(m: Market) -> void:
	var l := [["%50\nİNDİRİM*", "e8413c"], ["*BAZI\nGÜNLER", "2f6fd0"], ["3 AL\n3 ÖDE", "f2b01e"], ["BAKMAK\nSERBEST", "2f9e6e"], ["ALMAK\nZOR", "e0498a"]]
	for i in l.size():
		var x := -14.0 + i * 6.0
		var y := Yapici.new()
		y.kutu(Vector3(1.5, 1.7, 0.03), Vector3(x, 4.35, 7.5), Doku.duz(l[i][1], 0.8))
		y.kutu(Vector3(1.6, 0.06, 0.06), Vector3(x, 5.22, 7.5), Doku.duz("23272f", 0.5))
		for s: float in [-0.7, 0.7]:
			y.kutu(Vector3(0.012, 0.75, 0.012), Vector3(x + s, 5.6, 7.5), Doku.duz("23272f", 0.5))
		y.bitir(m)
		for s: float in [-1, 1]:
			var t := Yapici.etiket(m, l[i][0], Vector3(x, 4.35, 7.5 + s * 0.022), Vector3(0, 0 if s > 0 else 180, 0), 84, Color.WHITE, 0.0031)
			t.font = Yazi.baslik()


static func _kasa_onu(m: Market) -> void:
	for k in m.kasalar:
		var p := k.position + Vector3(0.05, 0, -1.95)
		var y := Yapici.new()
		y.kutu(Vector3(0.85, 1.05, 0.34), p + Vector3(0, 0.52, 0), Doku.duz("23272f", 0.5))
		y.kutu(Vector3(0.9, 0.05, 0.4), p + Vector3(0, 1.07, 0), Doku.duz("e8413c", 0.5))
		for h: float in [0.3, 0.6, 0.88]:
			y.kutu(Vector3(0.82, 0.02, 0.16), p + Vector3(0, h, -0.22), Doku.duz("f6f7fa", 0.4))
		y.bitir(m)
		m.kati(p + Vector3(0, 0.5, 0), Vector3(0.85, 1.0, 0.45), false)
		m.izgara_kapat(p, Vector3(0.85, 1.0, 0.45), 0.1)
		for i in 3:
			var mesh := Veri.urun_mesh(["lolipop", "karamelli_bar", "sutlu_cikolata"][i])
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = mesh
			mm.instance_count = 4
			for a in 4:
				mm.set_instance_transform(a, Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * 0.62), p + Vector3(-0.29 + a * 0.19, [0.31, 0.61, 0.89][i], -0.24)))
			var n := MultiMeshInstance3D.new()
			n.multimesh = mm
			m.add_child(n)


static func _depo(m: Market) -> void:
	var y := Yapici.new()
	var metal := Doku.duz("4a72b8", 0.4, 0.3)
	for x: float in [-18.6, -16.2]:
		pass
	for z: float in [-17.6]:
		for h: float in [0.15, 1.05, 1.95]:
			y.kutu(Vector3(2.0, 0.06, 0.8), Vector3(-13.2, h, z), Doku.mat("woodfloor062", 1.5, Color("ffe6c4"), 0.8, 0.5))
		for a: float in [-1, 1]:
			for b: float in [-0.38, 0.38]:
				y.kutu(Vector3(0.07, 2.6, 0.07), Vector3(-13.2 + a, 1.3, z + b), metal)
	y.bitir(m)
	m.kati(Vector3(-13.2, 1.3, -17.6), Vector3(2.0, 2.6, 0.8))
	for i in 5:
		_koy(m, "furniture-kit/cardboardBoxClosed", Vector3(-13.9 + (i % 3) * 0.66, [0.18, 1.08][i / 3], -17.6), 1.35, i * 13)


## Ön alandaki kampanya sepetleri: içi top, balon ve şeker dolu.
static func _kampanya(m: Market) -> void:
	for s: Array in [[Vector3(5.4, 0, 14.0), "plastik_top", "e8413c"], [Vector3(-13.6, 0, 12.6), "portakal", "f2b01e"], [Vector3(17.6, 0, 7.0), "karpuz", "4fae4a"]]:
		var p: Vector3 = s[0]
		var k := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.72
		c.bottom_radius = 0.6
		c.height = 0.7
		c.radial_segments = 28
		c.material = Doku.duz(s[2], 0.5)
		k.mesh = c
		k.position = p + Vector3(0, 0.35, 0)
		m.add_child(k)
		m.kati(p + Vector3(0, 0.5, 0), Vector3(1.3, 1.0, 1.3))
		var mesh := Veri.urun_mesh(s[1])
		var b := mesh.get_aabb().size.x
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = 30
		for i in 30:
			var a := i * 2.4
			var r := minf(0.6, sqrt(i / 30.0) * 0.62)
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, a * 0.7), p + Vector3(cos(a) * r, 0.62 + (0.62 - r) * 0.55 + (i % 3) * b * 0.12, sin(a) * r)))
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		m.add_child(n)


static func _mudur(m: Market) -> void:
	_koy(m, "furniture-kit/rugRectangle", Vector3(0, 0.01, -15.4), 1.5, 0)
	_koy(m, "furniture-kit/chairDesk", Vector3(0.1, 0, -16.6), 1.1, 180)
	for s: float in [-1, 1]:
		_koy(m, "furniture-kit/bookcaseOpen", Vector3(s * 2.9, 0, -17.6), 1.15, 180)
		m.kati(Vector3(s * 2.9, 1.0, -17.6), Vector3(1.0, 2.0, 0.6))
		_koy(m, "furniture-kit/books", Vector3(s * 2.9, 1.03, -17.6), 1.2, 180)


static func _sepetler(m: Market) -> void:
	for i in 6:
		_koy(m, "mini-market/shopping-basket", Vector3(9.4, 0.02 + i * 0.13, 15.4), 1.5, 90)
	m.kati(Vector3(9.4, 0.5, 15.4), Vector3(0.6, 1.0, 0.6))
	var t := Yapici.etiket(m, "SEPETLER", Vector3(9.4, 1.35, 15.4), Vector3(0, 0, 0), 50, Color("1f7a58"), 0.004, 10)
	t.font = Yazi.baslik()
	t.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y


static func _isiklar(m: Market) -> void:
	for x: float in [-24, -8, 8, 24]:
		_koy(m, "city-roads/light-curved", Vector3(x, 0, 24.0), 6.0, 180)
	_koy(m, "city-roads/traffic-light", Vector3(16.5, 0, 24.0), 6.0, 180)
	_koy(m, "city-roads/construction-barrier", Vector3(-15, 0, 26.0), 5.0, 10)
	for i in 3:
		_koy(m, "city-roads/construction-cone", Vector3(-13 + i * 1.4, 0, 25.8), 5.0, 0)
