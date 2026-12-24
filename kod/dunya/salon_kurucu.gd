class_name SalonKurucu
extends RefCounted
## Zemin, duvarlar, tavan ve ışık. Koyu tavan, sarkıt lambalar, sıcak ahşap.

const TAVAN := 6.0
const KORIDOR := [-18.0, -12.0, -6.0, 0.0, 6.0, 12.0, 18.0]


static func kur(m: Market) -> void:
	_zemin(m)
	_duvarlar(m)
	_cephe(m)
	_tavan(m)
	_yazilar(m)
	_isik(m)


static func _zemin(m: Market) -> void:
	var t := Doku.mat("terrazzo004", 1.25, Color("f1e6d6"), 0.13, 0.08)
	var ah := Doku.mat("woodfloor051", 2.4, Color("ffe9cf"), 0.75, 0.4)
	for a in 4:
		for b in 4:
			_plaka(m, Vector2(11, 9), Vector3(-16.5 + a * 11, 0, -13.5 + b * 9), t)
	_plaka(m, Vector2(8.6, 8.2), Vector3(-17.7, 0.006, 13.9), ah)
	# reyonların altındaki koyu bant ve girişten gelen yol çizgisi
	var y := Yapici.new()
	for i in Market.DIZI.size():
		var c := Color(Market.RENKLER[Market.DIZI[i]])
		y.kutu(Vector3(2.1, 0.006, 7.9), Vector3(Market.SUTUNLAR[i % 6], 0.003, Market.SIRALAR[i / 6]), Doku.duz(c.lerp(Color("30343c"), 0.55), 0.35))
	var yol := Doku.duz("2f9e6e", 0.35)
	y.kutu(Vector3(0.16, 0.006, 21), Vector3(12, 0.004, 6.2), yol)
	y.kutu(Vector3(30, 0.006, 0.16), Vector3(-3, 0.004, 6.6), yol)
	y.kutu(Vector3(30, 0.006, 0.16), Vector3(-3, 0.004, -3.75), yol)
	y.kutu(Vector3(3.6, 0.02, 1.9), Vector3(12, 0.01, 16.9), Doku.duz("2c3038", 0.95))
	y.bitir(m, false)
	m.kati(Vector3(0, -0.5, 6), Vector3(90, 1, 60), false)


static func _plaka(m: Node3D, boy: Vector2, p: Vector3, mt: Material) -> void:
	var n := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = boy
	pm.material = mt
	n.mesh = pm
	n.position = p
	m.add_child(n)


static func _duvarlar(m: Market) -> void:
	var siva := Doku.mat("concrete034", 3.5, Color("fdf6ea"), 1.0, 0.3)
	var cita := Doku.mat("planks040", 1.6, Color("f7dcbc"), 0.9, 1.0)
	var tugla := Doku.mat("bricks105", 2.2, Color("ffe3cc"), 1.0, 1.0)
	var karo := Doku.mat("tiles133a", 1.6, Color("eefaff"), 0.6, 0.8)
	var yesil := Doku.duz("1f7a58", 0.6)
	var koyu := Doku.duz("23272f", 0.6)
	var y := Yapici.new()
	# sol duvar: dolapların arkası beyaz karo, kafe tarafı tuğla
	y.kutu(Vector3(0.3, 3.2, 21.0), Vector3(-22.15, 1.6, -7.5), karo)
	y.kutu(Vector3(0.3, 3.2, 15.0), Vector3(-22.15, 1.6, 10.5), tugla)
	# sağ duvar: sıva, üstte renkli bant
	y.kutu(Vector3(0.3, 3.2, 36), Vector3(22.15, 1.6, 0), siva)
	y.kutu(Vector3(0.06, 0.9, 36), Vector3(21.98, 0.45, 0), cita)
	for s: float in [-1, 1]:
		y.kutu(Vector3(0.3, 2.8, 36), Vector3(s * 22.15, 4.6, 0), yesil)
		y.kutu(Vector3(0.1, 0.1, 36), Vector3(s * 21.98, 3.2, 0), koyu)
		m.kati(Vector3(s * 22.15, 3, 0), Vector3(0.3, 6, 36))
	# arka duvar: ahşap çıta
	y.kutu(Vector3(44.6, 3.2, 0.3), Vector3(0, 1.6, -18.15), cita)
	y.kutu(Vector3(44.6, 2.8, 0.3), Vector3(0, 4.6, -18.15), yesil)
	y.kutu(Vector3(44, 0.1, 0.1), Vector3(0, 3.2, -17.98), koyu)
	m.kati(Vector3(0, 3, -18.15), Vector3(44.6, 6, 0.3))
	# arka odaları ayıran bölmeler
	for s: float in [-1, 1]:
		var x := s * 18.4
		y.kutu(Vector3(7.2, 3.4, 0.2), Vector3(x, 1.7, -14.0), cita)
		y.kutu(Vector3(7.2, 0.12, 0.26), Vector3(x, 3.46, -14.0), koyu)
		m.kati(Vector3(x, 1.7, -14.0), Vector3(7.2, 3.4, 0.2))
		y.kutu(Vector3(0.2, 3.4, 4.0), Vector3(s * 11.6, 1.7, -16.0), cita)
		y.kutu(Vector3(0.26, 0.12, 4.0), Vector3(s * 11.6, 3.46, -16.0), koyu)
		m.kati(Vector3(s * 11.6, 1.7, -16.0), Vector3(0.2, 3.4, 4.0))
		y.kutu(Vector3(3.2, 0.7, 0.24), Vector3(s * 13.2, 3.1, -14.0), yesil)
	y.bitir(m)


static func _cephe(m: Market) -> void:
	var koyu := Doku.duz("23272f", 0.45)
	var yesil := Doku.duz("1f7a58", 0.6)
	var y := Yapici.new()
	for p: Array in [[-6.0, 32.0], [18.0, 8.0]]:
		y.kutu(Vector3(p[1], 0.45, 0.3), Vector3(p[0], 0.225, 18.1), koyu)
		m.kati(Vector3(p[0], 1.7, 18.1), Vector3(p[1], 3.4, 0.25))
		var n := int(p[1] / 4.0)
		for i in n + 1:
			y.kutu(Vector3(0.12, 3.1, 0.18), Vector3(p[0] - p[1] / 2 + i * p[1] / n, 1.95, 18.1), koyu)
		y.kutu(Vector3(p[1], 0.06, 0.12), Vector3(p[0], 2.6, 18.1), koyu)
	y.kutu(Vector3(44.6, 2.6, 0.3), Vector3(0, 4.75, 18.15), yesil)
	y.kutu(Vector3(44.6, 0.12, 0.4), Vector3(0, 3.44, 18.15), koyu)
	y.kutu(Vector3(18, 2.0, 0.2), Vector3(0, 4.85, 18.4), Doku.duz("f7f3ea", 0.6))
	m.kati(Vector3(0, 4.7, 18.15), Vector3(44.6, 2.6, 0.3), false)
	# dışarıda çizgili tente
	for i in 22:
		y.kutu(Vector3(2.03, 0.05, 1.8), Vector3(-21.3 + i * 2.03, 3.55, 19.1), Doku.duz("e8413c" if i % 2 == 0 else "fdf6ea", 0.8), Basis(Vector3.RIGHT, 0.32))
	y.bitir(m)
	var c := Yapici.new()
	c.kutu(Vector3(32, 2.9, 0.03), Vector3(-6, 1.95, 18.1), Yapici.cam(Color(0.8, 0.93, 1.0, 0.1)))
	c.kutu(Vector3(8, 2.9, 0.03), Vector3(18, 1.95, 18.1), Yapici.cam(Color(0.8, 0.93, 1.0, 0.1)))
	c.bitir(m, false)


static func _tavan(m: Market) -> void:
	var y := Yapici.new()
	y.kutu(Vector3(44.6, 0.2, 36.6), Vector3(0, TAVAN + 0.1, 0), Doku.duz("2a2f39", 0.95))
	var kiris := Doku.duz("363c48", 0.8)
	for z in range(-15, 16, 6):
		y.kutu(Vector3(44, 0.32, 0.22), Vector3(0, TAVAN - 0.18, z), kiris)
	for x: float in [-9, 9]:
		y.kutu(Vector3(0.75, 0.55, 35), Vector3(x, TAVAN - 0.62, 0), Doku.mat("corrugatedsteel009", 1.0, Color("cfd6e0"), 0.6, 0.8))
		for z in range(-14, 15, 4):
			y.kutu(Vector3(0.95, 0.12, 0.5), Vector3(x, TAVAN - 0.93, z), Doku.duz("d5dbe4", 0.5))
	# koridorların üstünde uzun sarkıt lambalar
	var lamba := Doku.isik("fff3dc", 3.2)
	var govde := Doku.duz("1b1e24", 0.5)
	for x: float in KORIDOR:
		for z: float in [-8.5, 1.0]:
			y.kutu(Vector3(0.2, 0.09, 6.4), Vector3(x, 4.34, z), govde)
			y.kutu(Vector3(0.14, 0.02, 6.3), Vector3(x, 4.285, z), lamba)
			for d: float in [-2.6, 2.6]:
				y.kutu(Vector3(0.015, TAVAN - 4.4, 0.015), Vector3(x, (TAVAN + 4.4) * 0.5, z + d), govde)
	for x: float in [-10, -6, -2, 2, 6.4]:
		y.kutu(Vector3(1.6, 0.09, 0.2), Vector3(x, 4.1, 10.5), govde)
		y.kutu(Vector3(1.5, 0.02, 0.14), Vector3(x, 4.045, 10.5), lamba)
		y.kutu(Vector3(0.015, TAVAN - 4.1, 0.015), Vector3(x, (TAVAN + 4.1) * 0.5, 10.5), govde)
	y.bitir(m, false)
	# yuvarlak ahşap lambalar: kafe ve danışma
	for p: Vector3 in [Vector3(-19.5, 2.75, 14.8), Vector3(-16.5, 2.75, 14.8), Vector3(-18, 2.75, 11.8), Vector3(17.3, 2.7, 10.5), Vector3(19.9, 2.7, 10.5), Vector3(0, 2.8, -15.4)]:
		var n := MeshInstance3D.new()
		var k := CylinderMesh.new()
		k.top_radius = 0.08
		k.bottom_radius = 0.34
		k.height = 0.34
		k.material = Doku.duz("e07a2f", 0.45)
		n.mesh = k
		n.position = p
		m.add_child(n)
		var a := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 0.13
		s.height = 0.26
		s.material = Doku.isik("ffe2ae", 4.0)
		a.mesh = s
		a.position = p - Vector3(0, 0.15, 0)
		m.add_child(a)
		var t := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.015, TAVAN - p.y - 0.15, 0.015)
		b.material = Doku.duz("1b1e24", 0.5)
		t.mesh = b
		t.position = Vector3(p.x, (TAVAN + p.y + 0.15) * 0.5, p.z)
		m.add_child(t)


static func _yazilar(m: Market) -> void:
	var b := Yazi.baslik()
	for p: Array in [["MyPiGross", Vector3(0, 4.85, 18.52), 0.0, 300, "e8413c", 0.0058], ["HOŞ GELDİN", Vector3(12, 4.7, 17.95), 180.0, 150, "fdf6ea", 0.005], ["ÇIKIŞ", Vector3(12, 3.72, 17.9), 180.0, 80, "7dffb0", 0.005],
		["TAZE  ·  GÜNLÜK  ·  UCUZ (BİRAZ)", Vector3(0, 4.55, -17.97), 0.0, 200, "fdf6ea", 0.0052], ["SOĞUK DOLAPLAR", Vector3(-21.97, 4.45, -6.5), 90.0, 190, "cdeffd", 0.0052], ["KAFE", Vector3(-21.97, 4.45, 12.6), 90.0, 220, "ffd9a0", 0.0056],
		["TEKNOLOJİ", Vector3(21.97, 4.45, -7.4), -90.0, 190, "cfe2ff", 0.0052], ["OYUNCAK", Vector3(21.97, 4.45, 2.8), -90.0, 200, "ffd23f", 0.0056], ["DANIŞMA", Vector3(21.97, 4.45, 10.6), -90.0, 180, "fdf6ea", 0.0052],
		["DEPO", Vector3(-13.2, 3.1, -13.86), 0.0, 90, "ffd23f", 0.005], ["PERSONEL", Vector3(13.2, 3.1, -13.86), 0.0, 90, "ffd23f", 0.005]]:
		var l := Yapici.etiket(m, p[0], p[1], Vector3(0, p[2], 0), p[3], Color(p[4]), p[5])
		l.font = b
	var yer := [[Vector3(21.94, 2.1, 13.6), -90.0, "PiKart\nPUAN KAZAN", "2f6fd0", "donut-sprinkles"], [Vector3(-7.6, 2.0, -17.94), 0.0, "SICAK\nEKMEK", "d9913a", "loaf-baguette"], [Vector3(7.6, 2.0, -17.94), 0.0, "SOĞUK\nKEYİF", "2aa9b3", "ice-cream"],
		[Vector3(-21.94, 2.2, 9.6), 90.0, "KAHVE\nMOLASI", "7a4a2a", "cup-coffee"], [Vector3(21.94, 2.2, 6.6), -90.0, "HAFTANIN\nFIRSATI", "e8413c", "pineapple"], [Vector3(-21.94, 2.2, 16.6), 90.0, "TAZE\nTAZE", "4fae4a", "watermelon"]]
	for p: Array in yer:
		_poster(m, p[0], p[1], p[2], p[3], p[4])


static func _poster(m: Market, konum: Vector3, aci: float, metin: String, renk: String, model: String) -> void:
	var n := Node3D.new()
	n.position = konum
	n.rotation_degrees.y = aci
	m.add_child(n)
	var y := Yapici.new()
	y.kutu(Vector3(2.4, 1.5, 0.05), Vector3.ZERO, Doku.duz("23272f", 0.5))
	y.kutu(Vector3(2.28, 1.38, 0.06), Vector3.ZERO, Doku.duz(renk, 0.6))
	y.bitir(n, false)
	var l := Yapici.etiket(n, metin, Vector3(-0.45, 0, 0.04), Vector3.ZERO, 84, Color.WHITE, 0.0032)
	l.font = Yazi.baslik()
	var u := MeshInstance3D.new()
	u.mesh = Veri.sahne_mesh("res://assets/kenney/food-kit/%s.glb" % model)
	var k := u.mesh.get_aabb()
	u.basis = Basis(Vector3.RIGHT, 0.25) * Basis(Vector3.UP, 0.5).scaled(Vector3.ONE * 0.85 / k.get_longest_axis_size())
	u.position = Vector3(0.68, 0, 0.32) - u.basis * k.get_center()
	n.add_child(u)


static func _isik(m: Market) -> void:
	m.ortam = WorldEnvironment.new()
	var e := Environment.new()
	var gok := PanoramaSkyMaterial.new()
	gok.panorama = load("res://assets/doku/gok.hdr")
	gok.energy_multiplier = 1.1
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.sky.sky_material = gok
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("e9ecff")
	e.ambient_light_energy = 0.62
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.tonemap_exposure = 1.18
	e.tonemap_white = 6.0
	e.glow_enabled = true
	e.glow_intensity = 0.45
	e.glow_bloom = 0.04
	e.glow_hdr_threshold = 1.15
	e.adjustment_enabled = true
	e.adjustment_saturation = 1.24
	e.adjustment_contrast = 1.1
	e.adjustment_brightness = 1.04
	m.ortam.environment = e
	m.add_child(m.ortam)
	m.gunes = DirectionalLight3D.new()
	m.gunes.rotation_degrees = Vector3(-34, 22, 0)
	m.gunes.light_color = Color("ffe2b0")
	m.gunes.light_energy = 1.6
	m.gunes.shadow_enabled = true
	m.gunes.shadow_blur = 1.6
	m.gunes.directional_shadow_max_distance = 55.0
	m.add_child(m.gunes)
	# koridor lambaları: rafların yüzünü aydınlatır
	for x: float in KORIDOR:
		for z: float in [-10.6, -6.2, -1.2, 3.2]:
			_omni(m, Vector3(x, 3.5, z), 5.6, 1.35, "fff0d4")
	for x: float in [-10, -6, -2, 2, 6.4]:
		_omni(m, Vector3(x, 3.4, 9.6), 5.4, 1.1, "fff0d4")
	for p: Array in [[Vector3(-19.5, 2.3, 14.8), "ffc27a"], [Vector3(-16.5, 2.3, 14.8), "ffc27a"], [Vector3(-18, 2.3, 11.8), "ffc27a"], [Vector3(18.6, 2.6, 10.0), "ffd9a0"], [Vector3(0, 2.6, -15), "ffd9a0"],
		[Vector3(20.2, 2.8, 3.0), "ffc9ea"], [Vector3(20, 2.6, -7.4), "a9c8ff"], [Vector3(-16.5, 2.6, -16), "ffe0b0"], [Vector3(16.5, 2.6, -16), "ffe0b0"], [Vector3(12, 3.2, 14.6), "fff0d4"], [Vector3(-4, 3.2, 14.8), "fff0d4"]]:
		_omni(m, p[0], 6.0, 1.5, p[1])
	for x in 4:
		_omni(m, Vector3(-19.7, 2.2, -10.6 + x * 3.0), 3.6, 0.9, "bfe9ff")
	# ürünleri öne çıkaran gölgeli spotlar
	for p: Array in [[Vector3(-12, 5.2, 3.6), Vector3(-14.7, 0.8, 1), "ffe0a8"], [Vector3(-6, 5.2, 3.6), Vector3(-3.4, 0.8, 1), "ffd08a"], [Vector3(1.8, 5.2, -1.2), Vector3(0, 0.6, -3.8), "fff0d4"], [Vector3(14.4, 5.2, 13.4), Vector3(15.6, 0.4, 16.4), "ffe6c0"]]:
		var s := SpotLight3D.new()
		m.add_child(s)
		s.look_at_from_position(p[0], p[1])
		s.spot_range = 8.0
		s.spot_angle = 38.0
		s.spot_angle_attenuation = 0.7
		s.light_energy = 5.0
		s.light_color = Color(p[2])
		s.shadow_enabled = true
		m.isiklar.append(s)
	var y := ReflectionProbe.new()
	y.size = Vector3(44, 6, 36)
	y.position = Vector3(0, 3, 0)
	y.origin_offset = Vector3(0, -1.2, 5.5)
	y.box_projection = true
	y.interior = true
	y.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
	y.intensity = 0.85
	y.max_distance = 60
	m.add_child(y)
	m.yansima = y


static func _omni(m: Market, p: Vector3, menzil: float, guc: float, renk: String) -> void:
	var l := OmniLight3D.new()
	l.position = p
	l.omni_range = menzil
	l.omni_attenuation = 1.2
	l.light_energy = guc
	l.light_color = Color(renk)
	l.light_specular = 0.25
	l.set_meta("menzil", menzil)
	m.add_child(l)
	m.isiklar.append(l)


## 0 düşük, 1 orta, 2 yüksek
static func kalite(m: Market, k: int) -> void:
	var e := m.ortam.environment
	var ileri := RenderingServer.get_current_rendering_method() == "forward_plus"
	e.ssao_enabled = k >= 1 and ileri
	e.ssao_radius = 0.7
	e.ssao_intensity = 2.2
	e.ssil_enabled = k >= 2 and ileri
	e.ssil_intensity = 0.9
	e.ssr_enabled = k >= 2 and ileri
	e.ssr_max_steps = 56
	e.ssr_fade_in = 0.2
	e.glow_enabled = k >= 1
	if not ileri:   # Compatibility daha parlak hesaplar
		e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		e.tonemap_exposure = 0.74
		e.adjustment_saturation = 0.98
		e.adjustment_contrast = 1.04
	m.yansima.visible = k >= 1
	m.get_tree().set_group("yansima", "visible", k >= 1)
	var vp := m.get_viewport()
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][k]
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if k == 0 else Viewport.SCREEN_SPACE_AA_DISABLED
	var hafif := k == 0
	var i := 0
	for l in m.isiklar:
		if l is SpotLight3D:
			l.shadow_enabled = k >= 1
			l.visible = not hafif
		else:   # düşük kalitede lambaların üçte biri yeter, kalanını ortam ışığı karşılar
			l.visible = not hafif or i % 3 == 0
			(l as OmniLight3D).omni_range = l.get_meta("menzil") * (1.5 if hafif else 1.0)
			i += 1
	e.ambient_light_energy = (0.95 if ileri else 0.72) if hafif else 0.62
	e.set_meta("ic_isik", e.ambient_light_energy)
	m.gunes_gucu = 1.0 if ileri else 0.55
	vp.scaling_3d_scale = 0.8 if hafif and Dokunmatik.gerekli() else 1.0
	for b in m._bolmeler:
		var mm := (b["sus"] as MultiMeshInstance3D).multimesh
		mm.visible_instance_count = -1 if not hafif else ceili(mm.instance_count * 0.7)
		(b["sus"] as MultiMeshInstance3D).visibility_range_end = 15.0 if hafif else 26.0
