class_name KaleKurucu
extends RefCounted
## Dağ, dağa çıkan yol ve Doktor Doom'un kalesi.

const DUVAR := 6.4
static var _gurultu: FastNoiseLite


static func kur(m: Mahalle) -> void:
	_dag(m)
	_surlar(m)
	_ic_kale(m)
	_avlu(m)
	_taht_odasi(m)
	_yansima(m, Vector3(0, 3.6, 11.6), Vector3(24, 7.4, 13), true)
	_yansima(m, Vector3(0, 5.0, -8.0), Vector3(41, 14, 25), false)
	_yansima_hazirla(m)


## Zırh, altın ve kılıç gibi metaller çevresini yansıtsın.
static func _yansima(m: Mahalle, p: Vector3, boy: Vector3, ic: bool) -> void:
	var y := ReflectionProbe.new()
	y.position = Mahalle.KALE + p
	y.size = boy
	y.box_projection = true
	y.interior = ic
	y.ambient_mode = ReflectionProbe.AMBIENT_ENVIRONMENT
	y.max_distance = 60.0
	y.add_to_group("yansima")
	m.add_child(y)


## Yansımalar ilk görülünce hesaplanır ve o an simsiyah durur. Oyun açılırken küçük bir gizli kamera önceden hesaplatır.
static func _yansima_hazirla(m: Mahalle) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var v := SubViewport.new()
	v.size = Vector2i(64, 64)
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	m.add_child(v)
	var k := Camera3D.new()
	k.far = 200.0
	v.add_child(k)
	k.look_at_from_position(Mahalle.KALE + Vector3(0, 14, -40), Mahalle.KALE + Vector3(0, 2, 6))
	k.make_current()
	for i in 60:
		await m.get_tree().process_frame
		if not is_instance_valid(v):
			return
	v.queue_free()


# --- arazi

static func yola_uzaklik(p: Vector3) -> float:
	var e := INF
	for i in Mahalle.DAG_YOLU.size() - 1:
		var a: Vector3 = Mahalle.DAG_YOLU[i]
		var b: Vector3 = Mahalle.DAG_YOLU[i + 1]
		var q := Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), Vector2(a.x, a.z), Vector2(b.x, b.z))
		e = minf(e, q.distance_to(Vector2(p.x, p.z)))
	return e


static func yukseklik(x: float, z: float) -> float:
	if z < 108.0:
		return 0.0
	if _gurultu == null:
		_gurultu = FastNoiseLite.new()
		_gurultu.seed = 5
		_gurultu.frequency = 0.045
	var r := Vector2(x, z - Mahalle.KALE.z).length()
	var h := Mahalle.KALE.y * smoothstep(0.0, 1.0, clampf((70.0 - r) / 37.0, 0.0, 1.0))
	h += 11.0 * smoothstep(50.0, 88.0, absf(x)) * smoothstep(112.0, 135.0, z)
	h += _gurultu.get_noise_2d(x, z) * 5.0 * clampf((r - 33.0) / 7.0, 0.0, 1.0) * smoothstep(110.0, 122.0, z)
	# yol: yakın parçaların yüksekliğini ağırlıkla karıştırır, virajda basamak oluşmaz
	var e := INF
	var top := 0.0
	var ag := 0.0
	for i in Mahalle.DAG_YOLU.size() - 1:
		var a: Vector3 = Mahalle.DAG_YOLU[i]
		var b: Vector3 = Mahalle.DAG_YOLU[i + 1]
		var ab := Vector2(b.x - a.x, b.z - a.z)
		var t := clampf((Vector2(x - a.x, z - a.z)).dot(ab) / ab.length_squared(), 0.0, 1.0)
		var u := Vector2(x, z).distance_to(Vector2(a.x, a.z) + ab * t)
		var w := 1.0 / (pow(u, 5.0) + 0.02)
		e = minf(e, u)
		top += lerpf(a.y, b.y, t) * w
		ag += w
	h = lerpf(top / ag, h, smoothstep(2.8, 7.5, e))
	return maxf(h, 0.0) * smoothstep(108.0, 112.0, z)


static func _dag(m: Mahalle) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const A := 2.0
	const NX := 101
	const NZ := 55
	var y := PackedFloat32Array()
	y.resize(NX * NZ)
	for j in NZ:
		for i in NX:
			y[j * NX + i] = yukseklik(-100.0 + i * A, 107.0 + j * A)
	for j in NZ:
		for i in NX:
			var p := Vector3(-100.0 + i * A, y[j * NX + i], 107.0 + j * A)
			var dx := y[j * NX + mini(i + 1, NX - 1)] - y[j * NX + maxi(i - 1, 0)]
			var dz := y[mini(j + 1, NZ - 1) * NX + i] - y[maxi(j - 1, 0) * NX + i]
			var n := Vector3(-dx, 2.0 * A, -dz).normalized()
			var yl := yola_uzaklik(p)
			var c := Color("93b46a").lerp(Color("8b8379"), smoothstep(0.93, 0.78, n.y)).lerp(Color("6f7468"), smoothstep(12.0, 25.0, p.y) * 0.8)
			c = Color("c9a97c").lerp(c, smoothstep(1.8, 3.8, yl))
			st.set_color(c)
			st.set_normal(n)
			st.add_vertex(p)
			if p.z > 112.0 and (n.y < 0.86 and yl > 3.0 or absf(p.x) > 70.0):
				m.izgara.fill_solid_region(Rect2i(int(p.x) - 1, int(p.z) - 1, 2, 2).intersection(m.izgara.region), true)
	for j in NZ - 1:
		for i in NX - 1:
			var a := j * NX + i
			for k: int in [a, a + 1, a + NX, a + 1, a + NX + 1, a + NX]:
				st.add_index(k)
	var mesh := st.commit()
	var mt := StandardMaterial3D.new()
	mt.vertex_color_use_as_albedo = true
	mt.vertex_color_is_srgb = true
	mt.albedo_texture = load("res://assets/doku/rock023_renk.jpg")
	mt.albedo_color = Color(1.45, 1.45, 1.45)
	mt.normal_enabled = true
	mt.normal_texture = load("res://assets/doku/rock023_normal.jpg")
	mt.normal_scale = 0.7
	mt.roughness = 1.0
	mt.uv1_triplanar = true
	mt.uv1_world_triplanar = true
	mt.uv1_scale = Vector3.ONE / 6.0
	mesh.surface_set_material(0, mt)
	var n2 := MeshInstance3D.new()
	n2.mesh = mesh
	m.add_child(n2)
	var b := StaticBody3D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	var s := CollisionShape3D.new()
	s.shape = mesh.create_trimesh_shape()
	b.add_child(s)
	m.add_child(b)
	for i in 5:   # yol boyunca uyarı tabelaları
		var p: Vector3 = Mahalle.DAG_YOLU[[0, 2, 4, 5, 6][i]]
		var t := ["DOOM KALESİ\nGitme", "Gerçekten gitme", "Ziyaret saati:\nYOK", "Son uyarı\n(ciddiyiz)", "KÖPEK YOK\nDOOM VAR"]
		var q := p + Vector3([3.8, 4.2, -4.4, 4.4, 4.4][i], 0, [3.0, 0.0, 0.0, 0.0, 0.5][i])
		q.y = yukseklik(q.x, q.z)
		MahalleKurucu.model(m, "graveyard-kit/lightpost-single", q + Vector3(1.4, 0, 0), 2.4, 180)
		MahalleKurucu.tabela(m, t[i], q + Vector3(0, 1.6, 0), 180, Vector2(2.4, 1.0), "2a5c39", 48)
		_isik(m, q + Vector3(1.4, 2.8, -0.5), "8dffb0", 1.5, 8.0)


static func _isik(m: Mahalle, p: Vector3, renk: String, guc: float, menzil: float) -> OmniLight3D:
	var o := OmniLight3D.new()
	o.position = p
	o.omni_range = menzil
	o.light_energy = guc
	o.light_color = Color(renk)
	o.distance_fade_enabled = true
	o.distance_fade_begin = 55.0
	o.set_meta("hep", true)
	m.add_child(o)
	m.lambalar.append(o)
	return o


# --- surlar ve kuleler

static func _tas() -> StandardMaterial3D:
	return Doku.mat("bricks089", 3.0, Color("8a948f"), 1.0, 1.0)


static func _giydir(n: Node3D, mt: Material) -> void:
	for g in n.find_children("*", "MeshInstance3D", true, false):
		(g as MeshInstance3D).material_override = mt


static func _surlar(m: Mahalle) -> void:
	var k := Mahalle.KALE
	var r := Mahalle.KALE_YARI
	var y := Yapici.new()
	var tas := _tas()
	var koyu := Doku.mat("bricks089", 2.0, Color("5f6a64"), 1.0, 1.0)
	y.kutu(Vector3(r * 2 + 1.2, 1.4, r * 2 + 1.2), k + Vector3(0, -0.68, 0), Doku.mat("pavingstones128", 3.4, Color("8d948c"), 1.0, 0.9))
	m.kati(k + Vector3(0, -0.5, 0), Vector3(r * 2 + 1.2, 1.04, r * 2 + 1.2), false)
	var duvar := func(c: Vector3, boy: Vector3) -> void:
		y.kutu(boy, k + c + Vector3(0, boy.y * 0.5, 0), tas)
		m.kati(k + c + Vector3(0, boy.y * 0.5, 0), boy)
		var uzun := maxf(boy.x, boy.z)
		var x_mi := boy.x > boy.z
		for i in int(uzun / 1.8):   # mazgallar
			var a := -uzun * 0.5 + 0.9 + i * 1.8
			y.kutu(Vector3(0.9, 0.8, 1.35) if x_mi else Vector3(1.35, 0.8, 0.9), k + c + Vector3(a if x_mi else 0.0, boy.y + 0.4, 0.0 if x_mi else a), koyu)
	duvar.call(Vector3(-r, 0, 0), Vector3(1.2, DUVAR, r * 2))
	duvar.call(Vector3(r, 0, 0), Vector3(1.2, DUVAR, r * 2))
	duvar.call(Vector3(0, 0, r), Vector3(r * 2, DUVAR, 1.2))
	duvar.call(Vector3(-(r + 2.6) * 0.5, 0, -r), Vector3(r - 2.6, DUVAR, 1.2))
	duvar.call(Vector3((r + 2.6) * 0.5, 0, -r), Vector3(r - 2.6, DUVAR, 1.2))
	y.kutu(Vector3(5.4, 2.0, 1.3), k + Vector3(0, DUVAR - 0.6, -r), tas)
	y.kutu(Vector3(5.6, 0.3, 1.5), k + Vector3(0, 4.7, -r), koyu)
	for i in 7:   # yarı açık demir kapı
		y.kutu(Vector3(0.14, 1.5, 0.14), k + Vector3(-2.2 + i * 0.73, 3.95, -r), Doku.duz("2a2f33", 0.4, 0.8))
	y.bitir(m)
	var kule := Doku.mat("bricks089", 3.0, Color("74807a"), 1.0, 1.0)
	var cati := Doku.duz("1f5a36", 0.7)
	for c: Array in [[-1, -1, 7.0], [1, -1, 7.0], [-1, 1, 8.0], [1, 1, 8.0]]:
		var o: float = c[2]
		var p := k + Vector3(c[0] * r, 0, c[1] * r)
		_giydir(MahalleKurucu.model(m, "castle-kit/tower-square-base", p, o), kule)
		_giydir(MahalleKurucu.model(m, "castle-kit/tower-square-mid-windows", p + Vector3(0, o * 1.01, 0), o), kule)
		_giydir(MahalleKurucu.model(m, "castle-kit/tower-square-top-roof-high", p + Vector3(0, o * 2.02, 0), o), cati)
		var pn := Yapici.new()   # yanan pencereler
		for a in 4:
			var yn := Basis(Vector3.UP, a * PI / 2)
			pn.kutu(Vector3(0.7, 1.7, 0.1), p + yn * Vector3(0, o * 1.6, o * 0.47), Doku.isik("58ff8e", 2.0), yn)
		pn.bitir(m, false)
		m.kati(p + Vector3(0, 8, 0), Vector3(o, 16, o))
	for x: float in [-3.7, 3.7]:   # kapıda meşale ve sancaklar
		MahalleKurucu.model(m, "castle-kit/flag-banner-long", k + Vector3(x, 2.6, -r - 0.7), 1.5, 90, Color("4fbf74"))
		_isik(m, k + Vector3(x, 3.0, -r - 2.0), "6dff9a", 3.0, 9.0)
	var z := MahalleKurucu.esya(m, "kale_zil", "kale_zil", "Kalenin kapı zili", k + Vector3(3.3, 0, -r - 1.0), Vector3(0.6, 1.7, 0.5), "Okudun mu? “ÇALMAYIN”")
	EsyaKurucu._kutu(z, Vector3(0.45, 1.6, 0.3), Vector3(0, 0.8, 0), Doku.duz("3a4246", 0.6))
	EsyaKurucu._kutu(z, Vector3(0.2, 0.2, 0.34), Vector3(0, 1.3, 0), Doku.isik("ff4a3a", 2.5))
	Yapici.etiket(z, "ÇALMAYIN", Vector3(0, 0.95, -0.17), Vector3(0, 180, 0), 44, Color.WHITE, 0.0024)


# --- iç kale (taht odası)

static func _ic_kale(m: Mahalle) -> void:
	var k := Mahalle.KALE
	var y := Yapici.new()
	var tas := _tas()
	var koyu := Doku.mat("bricks089", 2.0, Color("4d5853"), 1.0, 1.0)
	const H := 7.5
	# x -12..12, z +5..+18, kapı önde ortada
	for s: float in [-1, 1]:
		y.kutu(Vector3(0.8, H, 13.4), k + Vector3(s * 12, H * 0.5, 11.6), tas)
		m.kati(k + Vector3(s * 12, H * 0.5, 11.6), Vector3(0.8, H, 13.4))
		y.kutu(Vector3(9.8, H, 0.8), k + Vector3(s * 7.1, H * 0.5, 5.0), tas)
		m.kati(k + Vector3(s * 7.1, H * 0.5, 5.0), Vector3(9.8, H, 0.8))
		y.kutu(Vector3(0.9, 3.0, 0.9), k + Vector3(s * 2.7, 1.5, 4.5), koyu)
		for z: float in [8.0, 12.5]:   # sütunlar: arkasına saklanılır
			y.kutu(Vector3(1.1, H, 1.1), k + Vector3(s * 5.4, H * 0.5, z), koyu)
			m.kati(k + Vector3(s * 5.4, H * 0.5, z), Vector3(1.1, H, 1.1))
		for i in 2:
			y.kutu(Vector3(0.9, 3.2, 0.1), k + Vector3(s * (5.2 + i * 3.6), 4.4, 4.56), Doku.isik("58ff8e", 2.4))
	y.kutu(Vector3(24.8, H, 0.8), k + Vector3(0, H * 0.5, 18.2), tas)
	m.kati(k + Vector3(0, H * 0.5, 18.2), Vector3(24.8, H, 0.8))
	y.kutu(Vector3(4.6, H - 4.0, 0.8), k + Vector3(0, 4.0 + (H - 4.0) * 0.5, 5.0), tas)
	y.kutu(Vector3(25.6, 0.6, 14.4), k + Vector3(0, H + 0.3, 11.6), koyu)
	for i in 14:
		y.kutu(Vector3(0.95, 0.9, 0.9), k + Vector3(-12.2 + i * 1.88, H + 1.0, 4.7), koyu)
	y.kutu(Vector3(3.0, 0.03, 9.5), k + Vector3(0, 0.03, 9.6), Doku.duz("1d5c34", 0.95))
	y.kutu(Vector3(3.3, 0.02, 9.7), k + Vector3(0, 0.02, 9.6), Doku.duz("b98a2f", 0.8))
	y.kutu(Vector3(6.0, 0.3, 3.4), k + Vector3(0, 0.1, 16.4), koyu)
	y.bitir(m)
	for s: float in [-1, 1]:
		var p := k + Vector3(s * 9.0, 7.6, 15.0)
		_giydir(MahalleKurucu.model(m, "castle-kit/tower-hexagon-base", p, 6.5), koyu)
		_giydir(MahalleKurucu.model(m, "castle-kit/tower-hexagon-mid", p + Vector3(0, 8.5, 0), 6.5), koyu)
		_giydir(MahalleKurucu.model(m, "castle-kit/tower-hexagon-roof", p + Vector3(0, 11.4, 0), 6.5), Doku.duz("1f5a36", 0.7))
	# kapının üstündeki dev Doom maskesi
	var d := Yapici.new()
	var c := k + Vector3(0, 9.9, 4.5)
	d.kutu(Vector3(3.4, 3.4, 0.4), c, Doku.duz("8c969c", 0.3, 0.8))
	d.kutu(Vector3(3.9, 0.7, 0.6), c + Vector3(0, 1.6, 0), Doku.duz("174f2b", 0.9))
	for s: float in [-1, 1]:
		d.kutu(Vector3(0.5, 3.6, 0.6), c + Vector3(s * 1.8, 0, 0), Doku.duz("174f2b", 0.9))
		d.kutu(Vector3(0.95, 0.36, 0.1), c + Vector3(s * 0.75, 0.45, -0.22), Doku.isik("5dff8a", 6.0), Basis(Vector3.BACK, -s * 0.25))
	d.kutu(Vector3(1.6, 0.5, 0.1), c + Vector3(0, -0.95, -0.2), Doku.duz("0c0f10", 0.9))
	for i in 5:
		d.kutu(Vector3(0.1, 0.5, 0.12), c + Vector3(-0.6 + i * 0.3, -0.95, -0.23), Doku.duz("8c969c", 0.3, 0.8))
	d.bitir(m)
	_isik(m, c + Vector3(0, -0.5, -2.5), "5dff8a", 3.5, 12.0)
	for p: Vector3 in [Vector3(-8, 4.6, 9), Vector3(8, 4.6, 9), Vector3(0, 5.2, 14.5)]:
		_isik(m, k + p, "a5ffc0", 2.6, 11.0)
	_isik(m, k + Vector3(0.8, 2.9, 13.6), "fff0d0", 1.6, 4.5)   # tahtta uyuyan Doom seçilsin


static func _e(m: Mahalle, ad: String, isim: String, konum: Vector3, boy: Vector3, yazi := "", kati := true) -> Etkilesimli:
	return MahalleKurucu.esya(m, ad, ad, isim, Mahalle.KALE + konum, boy, yazi, kati)


static func _avlu(m: Mahalle) -> void:
	var kt := func(a: Node3D, b: Vector3, p: Vector3, mt: Material, d := Basis.IDENTITY) -> MeshInstance3D: return EsyaKurucu._kutu(a, b, p, mt, d)
	var h := _e(m, "doom_heykel", "Doom'un heykeli", Vector3(0, 0, -8), Vector3(2.2, 4.4, 2.2), "“Ben, Doom. Yapan: Doom”")
	kt.call(h, Vector3(2.2, 1.2, 2.2), Vector3(0, 0.6, 0), _tas())
	var g := DoomModel.heykel(h, 1.75, Doku.mat("concrete034", 1.6, Color("7d8c84"), 0.75, 0.9))
	g.position.y = 1.2
	g.rotation.y = PI
	var mn := _e(m, "mancinik", "Doom'un mancınığı", Vector3(-12, 0, -9), Vector3(4.6, 3.2, 3.2), "Yönü: MyPiGross")
	mn.model("castle-kit/siege-catapult", 2.5, 90, Vector3.ZERO)
	for i in 3:
		mn.model("food-kit/watermelon", 1.6, i * 50, Vector3(2.0, 0, -1.4 + i * 0.8))
	MahalleKurucu.model(m, "castle-kit/siege-trebuchet", Mahalle.KALE + Vector3(-16.5, 0, -2.5), 2.2, 90)
	m.kati(Mahalle.KALE + Vector3(-16.5, 1.5, -2.5), Vector3(3, 3, 4))
	var b := _e(m, "bayrak", "Kale sancağı", Vector3(8.5, 0, -14.5), Vector3(0.8, 3.0, 0.8), "Selam dur")
	kt.call(b, Vector3(0.16, 9.0, 0.16), Vector3(0, 4.5, 0), Doku.duz("9aa4ac", 0.3, 0.8))
	b.bilgi["bez"] = kt.call(b, Vector3(3.0, 1.8, 0.05), Vector3(1.6, 7.9, 0), Doku.duz("1d5c34", 0.9))
	b.bilgi["yazi"] = Yapici.etiket(b, "DOOM", Vector3(1.6, 7.9, -0.04), Vector3(0, 180, 0), 180, Color("d9f5c8"), 0.005)
	(b.bilgi["yazi"] as Label3D).double_sided = true
	var p := _e(m, "pelerin", "Doom'un çamaşırları", Vector3(14.2, 0, -8.0), Vector3(3.8, 2.0, 0.5), "“Yalnızca elde yıkayınız”", false)
	for x: float in [-1.9, 1.9]:
		kt.call(p, Vector3(0.12, 2.2, 0.12), Vector3(x, 1.1, 0), Doku.duz("4a3a2a", 0.8))
	kt.call(p, Vector3(3.8, 0.03, 0.03), Vector3(0, 2.1, 0), Doku.duz("d9d9d9", 0.8))
	var bz: Array = []
	for i in 3:
		bz.append(kt.call(p, Vector3(0.95, 1.4, 0.04), Vector3(-1.2 + i * 1.2, 1.38, 0), Doku.duz("1b5e34", 0.95)))
	p.bilgi["bez"] = bz
	var n := 0
	for q: Vector3 in [Vector3(-5.5, 0, -18), Vector3(16.5, 0, -16), Vector3(6.4, 0, 1.6), Vector3(-10.6, 0, 6.6)]:   # saklanma fıçıları
		var f := MahalleKurucu.esya(m, "fici_%d" % n, "fici", "Boş turşu fıçısı", Mahalle.KALE + q, Vector3(1.1, 1.5, 1.1), "Saklan")
		var c := MeshInstance3D.new()
		var cy := CylinderMesh.new()
		cy.top_radius = 0.5
		cy.bottom_radius = 0.5
		cy.height = 1.4
		cy.radial_segments = 14
		cy.material = Doku.mat("planks037a", 1.0, Color("b98a5c"), 0.9, 1.0)
		c.mesh = cy
		c.position.y = 0.7
		f.add_child(c)
		for yk: float in [0.3, 1.1]:
			var hl := MeshInstance3D.new()
			var hm := CylinderMesh.new()
			hm.top_radius = 0.53
			hm.bottom_radius = 0.53
			hm.height = 0.09
			hm.radial_segments = 14
			hm.material = Doku.duz("565d6b", 0.4, 0.7)
			hl.mesh = hm
			hl.position.y = yk
			f.add_child(hl)
		n += 1
	for q: Vector3 in [Vector3(-10, 0, -17), Vector3(11, 0, -2), Vector3(-9, 0, 1)]:
		MahalleKurucu.model(m, "graveyard-kit/fire-basket", Mahalle.KALE + q + Vector3(0, 0.0, 0), 3.0)
		_isik(m, Mahalle.KALE + q + Vector3(0, 1.4, 0), "7dffa5", 2.0, 7.0)


static func _taht_odasi(m: Mahalle) -> void:
	var kt := func(a: Node3D, b: Vector3, p: Vector3, mt: Material, d := Basis.IDENTITY) -> MeshInstance3D: return EsyaKurucu._kutu(a, b, p, mt, d)
	var altin := Doku.duz("d9a72e", 0.3, 0.85)
	var t := _e(m, "taht", "Doom'un tahtı", Vector3(0, 0, 16.6), Vector3(2.2, 3.4, 1.2), "Oturmaya değer")
	kt.call(t, Vector3(2.0, 0.56, 1.0), Vector3(0, 0.45, -0.05), Doku.duz("2c3532", 0.5))
	kt.call(t, Vector3(1.6, 0.1, 0.9), Vector3(0, 0.76, -0.05), Doku.duz("1d5c34", 0.95))
	kt.call(t, Vector3(2.0, 3.0, 0.3), Vector3(0, 1.9, 0.45), Doku.duz("2c3532", 0.5))
	kt.call(t, Vector3(1.5, 1.9, 0.1), Vector3(0, 2.0, 0.27), Doku.duz("1d5c34", 0.95))
	for x: float in [-1, 1]:
		kt.call(t, Vector3(0.22, 3.5, 0.34), Vector3(x, 1.9, 0.45), altin)
		kt.call(t, Vector3(0.24, 0.42, 0.95), Vector3(x * 0.95, 0.98, -0.05), altin)
	var p := _e(m, "portre", "Doom'un portresi", Vector3(-11.45, 1.3, 9.8), Vector3(0.3, 2.6, 2.2), "“Kendi çizimi. Öyle diyor”", false)
	kt.call(p, Vector3(0.12, 2.5, 2.1), Vector3(0, 1.25, 0), altin)
	var rs := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(1.8, 2.2)
	var rm := StandardMaterial3D.new()
	rm.albedo_texture = load("res://assets/doom/portre.jpg")
	rm.roughness = 0.6
	rm.emission_enabled = true      # loş odada da seçilsin
	rm.emission_texture = rm.albedo_texture
	rm.emission_energy_multiplier = 0.5
	qm.material = rm
	rs.mesh = qm
	rs.position = Vector3(0.075, 1.25, 0)
	rs.rotation.y = PI / 2
	p.add_child(rs)
	var kz := _e(m, "kazan", "Fokurdayan kazan", Vector3(-9.2, 0, 14.6), Vector3(2.0, 1.4, 2.0), "Tadına bakma")
	kz.model("graveyard-kit/urn-round", 5.4, 0, Vector3.ZERO)
	tonla_koyu(kz)
	var sv := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.6
	cm.bottom_radius = 0.6
	cm.height = 0.06
	cm.material = Doku.isik("6dff8a", 2.6)
	sv.mesh = cm
	sv.position.y = 1.98
	kz.add_child(sv)
	kz.bilgi["sivi"] = sv
	var kr := _e(m, "kurabiye", "Kurabiye kavanozu", Vector3(9.0, 0, 8.2), Vector3(1.0, 1.5, 1.0), "“DOKUNAN YANAR”")
	kt.call(kr, Vector3(0.9, 0.9, 0.9), Vector3(0, 0.45, 0), _tas())
	kt.call(kr, Vector3(0.5, 0.55, 0.5), Vector3(0, 1.18, 0), Yapici.cam(Color(0.85, 0.95, 1.0, 0.35)))
	kt.call(kr, Vector3(0.54, 0.08, 0.54), Vector3(0, 1.48, 0), Doku.duz("1d5c34", 0.5))
	var kb: Array = []
	for i in 6:
		kb.append(kt.call(kr, Vector3(0.2, 0.05, 0.2), Vector3(-0.1 + (i % 2) * 0.2, 0.96 + (i / 2) * 0.12, 0), Doku.duz("b8793a", 0.9), Basis(Vector3.UP, i)))
	kr.bilgi["kurabiye"] = kb
	var ms := _e(m, "maske", "Yedek maske", Vector3(10.6, 0, 11.4), Vector3(0.9, 1.8, 0.9), "Vitrinde duruyor")
	kt.call(ms, Vector3(0.8, 1.1, 0.8), Vector3(0, 0.55, 0), _tas())
	var mg := Node3D.new()
	mg.position = Vector3(0, 1.4, 0)
	mg.rotation.y = -PI / 2
	ms.add_child(mg)
	DoomModel.maske(mg).scale = Vector3.ONE * 1.5
	ms.bilgi["maske"] = mg
	var dg := _e(m, "dugme", "Kırmızı düğme", Vector3(4.6, 0, 16.8), Vector3(1.0, 1.2, 0.9), "Üstünde “ASLA BASMA” yazıyor")
	kt.call(dg, Vector3(0.9, 0.95, 0.8), Vector3(0, 0.48, 0), Doku.duz("3a4246", 0.5, 0.4))
	kt.call(dg, Vector3(0.5, 0.14, 0.4), Vector3(0, 1.02, 0), Doku.isik("ff2f2f", 2.8))
	Yapici.etiket(dg, "ASLA", Vector3(0, 0.6, -0.42), Vector3(0, 180, 0), 70, Color("ffd23f"), 0.0036)
	var hz := _e(m, "hazine", "Doom'un hazinesi", Vector3(9.4, 0, 15.6), Vector3(2.6, 1.2, 2.0), "Vergisi ödenmemiş")
	for i in 40:
		var a := i * 2.4
		var u := 1.0 - i * 0.022
		kt.call(hz, Vector3(0.2, 0.05, 0.2), Vector3(cos(a) * u * 1.1, 0.05 + i * 0.018, sin(a) * u * 0.8), altin, Basis(Vector3(0.3, 1, 0.2).normalized(), a))
	kt.call(hz, Vector3(0.9, 0.5, 0.6), Vector3(-0.7, 0.3, 0.5), Doku.duz("6b4a2b", 0.7))
	var gn := _e(m, "gunluk", "Doom'un günlüğü", Vector3(-4.4, 0, 16.8), Vector3(0.9, 1.4, 0.8), "“Sevgili günlük...”")
	kt.call(gn, Vector3(0.16, 1.0, 0.16), Vector3(0, 0.5, 0), Doku.duz("6b4a2b", 0.7))
	kt.call(gn, Vector3(0.8, 0.06, 0.6), Vector3(0, 1.05, 0), Doku.duz("6b4a2b", 0.7), Basis(Vector3.RIGHT, 0.35))
	kt.call(gn, Vector3(0.6, 0.07, 0.42), Vector3(0, 1.12, 0), Doku.duz("e0498a", 0.7), Basis(Vector3.RIGHT, 0.35))
	Yapici.etiket(gn, "♥ GÜNLÜK ♥\nOKUMA", Vector3(0, 1.17, -0.03), Vector3(-70, 180, 0), 40, Color.WHITE, 0.0026)


static func tonla_koyu(n: Node3D) -> void:
	MahalleKurucu.tonla(n, Color("59625e"), 0.4)
