class_name SalonKurucu
extends RefCounted
## Zemin, duvarlar, tavan, ışıklar ve ortam.


static func kur(m: Market) -> void:
	_zemin(m)
	_duvarlar(m)
	_isik(m)


static func _doku() -> ImageTexture:
	var n := 256
	var g := Image.create(n, n, true, Image.FORMAT_RGB8)
	var r := RandomNumberGenerator.new()
	r.seed = 4
	for kx in 2:
		for ky in 2:
			var a := 0.90 if (kx + ky) % 2 == 0 else 0.83
			for x in 128:
				for y in 128:
					var v := a + r.randf_range(-0.012, 0.012)
					if x < 2 or y < 2:
						v = 0.68
					g.set_pixel(kx * 128 + x, ky * 128 + y, Color(v, v * 0.985, v * 0.95))
	g.generate_mipmaps()
	return ImageTexture.create_from_image(g)


static func _zemin(m: Market) -> void:
	var mt := StandardMaterial3D.new()
	mt.albedo_texture = _doku()
	mt.roughness = 0.22
	mt.metallic_specular = 0.55
	mt.uv1_scale = Vector3(5.5, 4.5, 1)
	for a in 4:
		for b in 4:
			var p := MeshInstance3D.new()
			var pm := PlaneMesh.new()
			pm.size = Vector2(11, 9)
			pm.material = mt
			p.mesh = pm
			p.position = Vector3(-16.5 + a * 11, 0, -13.5 + b * 9)
			m.add_child(p)
	m.kati(Vector3(0, -0.5, 6), Vector3(90, 1, 60), false)


static func _duvarlar(m: Market) -> void:
	var krem := Yapici.mat("fffaf0", 0.85)
	var yesil := Yapici.mat("2f9e6e", 0.7)
	var koyu := Yapici.mat("cfe8dc", 0.8)
	var metal := Yapici.mat("4b5563", 0.4)
	var tavan := Yapici.mat("fbfcff", 0.9)
	var panel := Yapici.mat("fff6e0", 0.5, 2.2)
	var y := Yapici.new()
	for s: float in [-1, 1]:
		y.kutu(Vector3(0.3, 5, 36), Vector3(s * 22.15, 2.5, 0), krem)
		y.kutu(Vector3(0.04, 1.0, 36), Vector3(s * 21.98, 0.5, 0), koyu)
		y.kutu(Vector3(0.05, 0.22, 36), Vector3(s * 21.98, 3.7, 0), yesil)
		m.kati(Vector3(s * 22.15, 2.5, 0), Vector3(0.3, 5, 36))
	y.kutu(Vector3(44.6, 5, 0.3), Vector3(0, 2.5, -18.15), krem)
	y.kutu(Vector3(44, 0.22, 0.05), Vector3(0, 3.7, -17.98), yesil)
	m.kati(Vector3(0, 2.5, -18.15), Vector3(44.6, 5, 0.3))
	# arka odaları ayıran bölme: depo solda, personel odası sağda
	for p: Array in [[-17.0, 7.2], [17.0, 7.2]]:
		var x: float = p[0]
		y.kutu(Vector3(p[1], 3.4, 0.2), Vector3(x + (-1.4 if x < 0 else 1.4), 1.7, -14.0), krem)
		y.kutu(Vector3(p[1], 0.2, 0.24), Vector3(x + (-1.4 if x < 0 else 1.4), 3.0, -14.0), yesil)
		m.kati(Vector3(x + (-1.4 if x < 0 else 1.4), 1.7, -14.0), Vector3(p[1], 3.4, 0.2))
		var ic := -11.6 if x < 0 else 11.6
		y.kutu(Vector3(0.2, 3.4, 4.0), Vector3(ic, 1.7, -16.0), krem)
		m.kati(Vector3(ic, 1.7, -16.0), Vector3(0.2, 3.4, 4.0))
	# ön cephe: cam, kapı aralığı x 10-14
	for p: Array in [[-6.0, 32.0], [18.0, 8.0]]:
		y.kutu(Vector3(p[1], 0.5, 0.25), Vector3(p[0], 0.25, 18.1), yesil)
		m.kati(Vector3(p[0], 1.7, 18.1), Vector3(p[1], 3.4, 0.25))
		var n := int(p[1] / 4.0)
		for i in n + 1:
			y.kutu(Vector3(0.12, 3.0, 0.16), Vector3(p[0] - p[1] / 2 + i * p[1] / n, 1.95, 18.1), metal)
	y.kutu(Vector3(44.6, 1.7, 0.3), Vector3(0, 4.2, 18.15), krem)
	y.kutu(Vector3(44.6, 0.2, 0.34), Vector3(0, 3.42, 18.15), yesil)
	m.kati(Vector3(0, 4.2, 18.15), Vector3(44.6, 1.7, 0.3), false)
	y.kutu(Vector3(44.6, 0.2, 36.6), Vector3(0, 5.1, 0), tavan)
	for x in range(-18, 19, 6):
		for z in range(-15, 16, 6):
			y.kutu(Vector3(2.6, 0.05, 0.5), Vector3(x, 4.97, z), panel)
	for z in range(-12, 13, 6):
		y.kutu(Vector3(44, 0.14, 0.14), Vector3(0, 4.9, z + 0.0), Yapici.mat("c9d0da", 0.6))
	y.bitir(m)
	var c := Yapici.new()
	c.kutu(Vector3(32, 2.9, 0.03), Vector3(-6, 1.95, 18.1), Yapici.cam())
	c.kutu(Vector3(8, 2.9, 0.03), Vector3(18, 1.95, 18.1), Yapici.cam())
	c.bitir(m, false)
	Yapici.etiket(m, "MyPiGross", Vector3(12, 4.25, 17.98), Vector3(0, 180, 0), 180, Color("2f9e6e"), 0.005, 0)
	Yapici.etiket(m, "MyPiGross", Vector3(0, 4.2, 18.32), Vector3.ZERO, 256, Color("e8413c"), 0.0062, 12)
	Yapici.etiket(m, "ÇIKIŞ", Vector3(12, 3.5, 17.9), Vector3(0, 180, 0), 90, Color("1fa84a"), 0.005, 8)
	Yapici.etiket(m, "DEPO\nYalnızca personel", Vector3(-13.0, 3.75, -13.86), Vector3.ZERO, 64, Color("7a4a12"), 0.005)
	Yapici.etiket(m, "PERSONEL ODASI", Vector3(13.4, 3.75, -13.86), Vector3.ZERO, 64, Color("7a4a12"), 0.005)
	_posterler(m)
	Yapici.etiket(m, "Müdür", Vector3(0, 3.0, -17.95), Vector3.ZERO, 90, Color("2f9e6e"), 0.006)


## Boş duvarları dolduran kampanya posterleri.
static func _posterler(m: Market) -> void:
	var l := [["TAZE\nTAZE", "4fae4a", "food-kit/watermelon"], ["HAFTANIN\nFIRSATI", "e8413c", "food-kit/pineapple"], ["PiKart\nPUAN KAZAN", "2f6fd0", "food-kit/donut-sprinkles"],
		["SICAK\nEKMEK", "d9913a", "food-kit/loaf-baguette"], ["SOĞUK\nKEYİF", "3fc1c9", "food-kit/ice-cream"], ["KAHVE\nMOLASI", "7a4a2a", "food-kit/cup-coffee"]]
	var yer := [[Vector3(-21.94, 2.6, 13.4), 90.0], [Vector3(-21.94, 2.6, 10.2), 90.0], [Vector3(21.94, 2.7, 10.5), -90.0], [Vector3(-7.6, 2.5, -17.94), 0.0], [Vector3(7.6, 2.5, -17.94), 0.0], [Vector3(21.94, 2.9, 5.8), -90.0]]
	for i in l.size():
		var n := Node3D.new()
		n.position = yer[i][0]
		n.rotation_degrees.y = yer[i][1]
		m.add_child(n)
		var y := Yapici.new()
		y.kutu(Vector3(2.5, 1.7, 0.05), Vector3.ZERO, Yapici.mat(l[i][1], 0.7))
		y.kutu(Vector3(2.62, 1.82, 0.03), Vector3.ZERO, Yapici.mat("ffffff", 0.7))
		y.bitir(n, false)
		Yapici.etiket(n, l[i][0], Vector3(-0.45, 0, 0.03), Vector3.ZERO, 84, Color.WHITE, 0.0029)
		var u := MeshInstance3D.new()
		u.mesh = Veri.sahne_mesh("res://assets/kenney/%s.glb" % l[i][2])
		var k := u.mesh.get_aabb()
		var o := 0.95 / k.get_longest_axis_size()
		u.basis = Basis(Vector3.UP, 0.4).scaled(Vector3.ONE * o)
		u.position = Vector3(0.75, 0, 0.3) - u.basis * k.get_center()
		n.add_child(u)


static func _isik(m: Market) -> void:
	m.ortam = WorldEnvironment.new()
	var e := Environment.new()
	var gok := ProceduralSkyMaterial.new()
	gok.sky_top_color = Color("4a90d9")
	gok.sky_horizon_color = Color("cfe6f7")
	gok.ground_horizon_color = Color("cfe6f7")
	gok.ground_bottom_color = Color("8a8f98")
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.sky.sky_material = gok
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("fff1dc")
	e.ambient_light_energy = 0.46
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_white = 1.6
	e.glow_enabled = true
	e.glow_intensity = 0.35
	e.glow_bloom = 0.03
	e.glow_hdr_threshold = 1.3
	e.adjustment_enabled = true
	e.adjustment_saturation = 1.18
	e.adjustment_contrast = 1.06
	m.ortam.environment = e
	m.add_child(m.ortam)
	m.gunes = DirectionalLight3D.new()
	m.gunes.rotation_degrees = Vector3(-34, 22, 0)
	m.gunes.light_color = Color("ffe9c4")
	m.gunes.light_energy = 0.75
	m.gunes.shadow_enabled = true
	m.gunes.directional_shadow_max_distance = 60.0
	m.add_child(m.gunes)
	for x: float in [-15, -5, 5, 15]:
		for z: float in [-15, -8, -1, 6, 13]:
			var l := OmniLight3D.new()
			l.position = Vector3(x, 4.3, z)
			l.omni_range = 9.5
			l.omni_attenuation = 1.1
			l.light_energy = 0.85
			l.light_color = Color("fff0d6")
			l.light_specular = 0.35
			m.add_child(l)
			m.isiklar.append(l)
	for r: String in ["Meyve", "Sebze", "Fırın", "Kasap ve Balık"]:
		var i := Market.DIZI.find(r)
		var s := SpotLight3D.new()
		s.position = Vector3(Market.SUTUNLAR[i % 6], 4.7, Market.SIRALAR[i / 6])
		s.rotation_degrees.x = -90
		s.spot_range = 6.0
		s.spot_angle = 46.0
		s.light_energy = 1.6
		s.light_color = Color("ffd9a0") if r != "Kasap ve Balık" else Color("ffd4d0")
		s.shadow_enabled = r != "Sebze"
		m.add_child(s)
		m.isiklar.append(s)


## 0 düşük, 1 orta, 2 yüksek
static func kalite(m: Market, k: int) -> void:
	var e := m.ortam.environment
	var ileri := RenderingServer.get_current_rendering_method() == "forward_plus"
	e.ssao_enabled = k >= 1 and ileri
	e.ssao_intensity = 1.6
	e.ssr_enabled = k >= 2 and ileri
	e.ssr_max_steps = 48
	e.sdfgi_enabled = k >= 2 and ileri
	e.sdfgi_use_occlusion = true
	e.sdfgi_energy = 0.8
	e.glow_enabled = k >= 1
	var vp := m.get_viewport()
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][k]
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if k == 0 else Viewport.SCREEN_SPACE_AA_DISABLED
	m.gunes.shadow_enabled = true
	for l in m.isiklar:
		if l is SpotLight3D:
			l.shadow_enabled = k >= 1
