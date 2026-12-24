class_name Mahalle
extends Node3D
## Marketin dışındaki dünya: cadde, evler, park, Emre Bayhan'ın fırını ve dağdaki Doom kalesi.

const SINIR := Rect2(-94, 18, 188, 196)     ## x ve z sınırları
const KALE := Vector3(0, 26, 182)
const KALE_YARI := 21.0
const DURAK := Vector3(23, 0, 21.6)
const EV_KAPI := Vector3(14, 0, 94.75)
const HASTANE := Vector3(-52, 0, 36.5)
const KARAKOL := Vector3(40, 0, 21.0)
const FIRIN := Rect2(-26, 39.5, 16, 14)
const DAG_YOLU := [Vector3(0, 0, 108), Vector3(24, 4.5, 116), Vector3(29, 6, 121), Vector3(-24, 12.5, 128), Vector3(-29, 14, 134), Vector3(14, 21, 144), Vector3(0, 26, 153), Vector3(0, 26, 162)]
const YERLER := [["MyPiGross", Rect2(-22, -18, 44, 36), "2f9e6e"], ["Emre Bayhan Fırını", Rect2(-26, 39.5, 16, 14), "d9913a"], ["Kahvehane", Rect2(-42.5, 39.5, 15, 10), "8a5a34"],
	["Park", Rect2(8, 41, 44, 33), "5fae52"], ["Karakol", Rect2(33, 8, 14, 9), "3d6fb5"], ["Hastane", Rect2(-58, 39.5, 12, 9), "e8eef5"], ["Evin", Rect2(9, 93, 10, 9), "f2b01e"],
	["Arka sokak", Rect2(-62, 55, 54, 5), "565d6b"], ["DOOM KALESİ", Rect2(-21, 161, 42, 42), "3a7d4a"]]

var market: Market
var esyalar := {}            ## ad -> Etkilesimli
var izgara := AStarGrid2D.new()
var trafik: Trafik
var emre: Emre
var doom: Doom
var lambalar: Array[Light3D] = []
var kilik := 0.0              ## Doom maskesinin kalan süresi
var kedi_takip := 0.0
var _gece := -1.0
var _kedi_yer: Array = []
var _disari := 0.0


func _ready() -> void:
	add_to_group("mahalle")
	izgara.region = Rect2i(SINIR)
	izgara.cell_size = Vector2.ONE
	izgara.offset = Vector2.ONE * 0.5
	izgara.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	izgara.update()
	MahalleKurucu.kur(self)
	FirinKurucu.kur(self)
	KaleKurucu.kur(self)
	_kisiler()


func _kisiler() -> void:
	for i in 12:
		Mahalleli.olustur(self, i, Mahalleli.DURAKLAR[(i * 5 + 2) % Mahalleli.DURAKLAR.size()])
	for a: Array in [["tavla", Vector3(-38.05, 0, 37.6), PI / 2], ["tavla", Vector3(-35.95, 0, 37.6), -PI / 2], ["simitci", Vector3(17.6, 0, 37.0), PI], ["karaborsa", Vector3(-38, 0, 56.5), PI / 2],
		["durak", Vector3(21.2, 0, 21.0), 0.0], ["durak", Vector3(25.0, 0, 21.0), 0.0], ["cocuk", Vector3(41.0, 0, 64.4), PI], ["top", Vector3(44, 0, 50), 0.6], ["top", Vector3(47, 0, 53), -2.4]]:
		Mahalleli.sabit(self, a[0], a[1], a[2])
	Polis.olustur(self, Vector3(38, 0, 22), 0)
	Polis.olustur(self, Vector3(-6, 0, 60), 3)
	emre = Emre.olustur(self, Emre.YER)
	doom = Doom.olustur(self, KALE + Vector3(0, 0, 12.0))
	for i in 3:
		Doombot.olustur(self, i)


# --- yer, yükseklik ve yollar

func kati(merkez: Vector3, boy: Vector3, izgaraya := true, aci := 0.0) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	var s := CollisionShape3D.new()
	var k := BoxShape3D.new()
	k.size = boy
	s.shape = k
	b.add_child(s)
	b.position = merkez
	b.rotation.y = aci
	add_child(b)
	if izgaraya:
		var g := boy if absf(sin(aci)) < 0.5 else Vector3(boy.z, boy.y, boy.x)
		kapat(merkez, g)
	return b


func kapat(merkez: Vector3, boy: Vector3, pay := 0.25, kapali := true) -> void:
	var a := Vector2i(floori(merkez.x - boy.x * 0.5 - pay), floori(merkez.z - boy.z * 0.5 - pay))
	var b := Vector2i(ceili(merkez.x + boy.x * 0.5 + pay), ceili(merkez.z + boy.z * 0.5 + pay))
	izgara.fill_solid_region(Rect2i(a, b - a).intersection(izgara.region), kapali)


func hucre(p: Vector3) -> Vector2i:
	var h := Vector2i(floori(p.x), floori(p.z)).clamp(izgara.region.position, izgara.region.end - Vector2i.ONE)
	if not izgara.is_point_solid(h):
		return h
	for r in range(1, 9):
		for x in range(-r, r + 1):
			for y in range(-r, r + 1):
				if maxi(absi(x), absi(y)) == r and izgara.is_in_boundsv(h + Vector2i(x, y)) and not izgara.is_point_solid(h + Vector2i(x, y)):
					return h + Vector2i(x, y)
	return h


func yol(a: Vector3, b: Vector3) -> PackedVector3Array:
	var s := PackedVector3Array()
	for p in izgara.get_point_path(hucre(a), hucre(b), true):
		s.append(Vector3(p.x, 0, p.y))
	if s.size() > 1:
		s.remove_at(0)
		if s[-1].distance_to(Vector3(b.x, 0, b.z)) < 1.3:
			s[-1] = Vector3(b.x, 0, b.z)
	return s


static func zemin(p: Vector3) -> float:
	return KaleKurucu.yukseklik(p.x, p.z) if p.z > 107.0 else 0.0


## Ekranda yazan yer adı.
func yer_adi(p: Vector3) -> String:
	if p.z < 18.6 and absf(p.x) < 22.5:
		return "MyPiGross"
	if p.y > 24.0 and absf(p.x) < KALE_YARI and absf(p.z - KALE.z) < KALE_YARI:
		return "Doom'un kalesi"
	if p.z > 110.0:
		return "Dağ yolu"
	if FIRIN.has_point(Vector2(p.x, p.z)):
		return "Emre Bayhan Fırını"
	for y: Array in YERLER:
		if (y[1] as Rect2).grow(2.0).has_point(Vector2(p.x, p.z)):
			return y[0]
	if p.z < 40.0:
		return "MyPiGross Caddesi"
	return "Huzur Sokağı" if p.z > 74.0 else "Mahalle"


func kalede(p: Vector3) -> bool:
	return p.y > 24.0 and p.z > KALE.z - KALE_YARI - 1.0


# --- mahalleliler

func mahalleliler(menzil := 999.0, merkez := Vector3.ZERO) -> Array:
	return get_tree().get_nodes_in_group("mahalleli").filter(func(m: Node) -> bool: return (m as Kisi).global_position.distance_to(merkez) <= menzil)


func polis_cagir(p: Vector3) -> void:
	var e: Polis = null
	for g: Polis in get_tree().get_nodes_in_group("polis"):
		if e == null or g.global_position.distance_to(p) < e.global_position.distance_to(p):
			e = g
	if e:
		e.bak(p)


# --- gündüz, gece ve hava

func _physics_process(dt: float) -> void:
	kilik = maxf(kilik - dt, 0.0)
	_kediler(dt)
	Durum.ofke = maxf(Durum.ofke - dt * float(Veri.denge["ofke_dusus"]), 0.0)
	var e := Suc.ege as Ege
	if e == null:
		return
	if e.global_position.y < -12.0:
		e.isinlan(Vector3(12, 0.1, 21))
	var hedef := 1.0 if e.global_position.z > 18.4 else 0.0
	_disari = move_toward(_disari, hedef, dt * 1.6)
	_hava(e.global_position)


## Kedi ordusu Ege'nin peşinden gider, süre bitince yerine döner.
func _kediler(dt: float) -> void:
	var l: Array = (esyalar["kediler"] as Etkilesimli).bilgi["kediler"]
	if _kedi_yer.is_empty():
		_kedi_yer = l.map(func(k: Node3D) -> Vector3: return k.global_position)
	if kedi_takip <= -20.0:
		return
	kedi_takip -= dt
	for i in l.size():
		var k: Node3D = l[i]
		var h: Vector3 = _kedi_yer[i]
		if kedi_takip > 0.0 and Suc.ege:
			var a := Suc.ege.global_position + Suc.ege.global_basis.z * (1.6 + i * 0.7)
			h = a + Suc.ege.global_basis.x * (0.5 if i % 2 else -0.5)
		var u := h - k.global_position
		if u.length() > 0.25:
			k.global_position += u.normalized() * minf(u.length(), dt * 6.0)
			k.global_position.y = zemin(k.global_position) + absf(sin(Time.get_ticks_msec() * 0.012 + i)) * 0.12
			k.rotation.y = atan2(u.x, u.z)


func gece() -> float:
	return clampf((Durum.saat - 1080.0) / 150.0, 0.0, 1.0)


func _hava(p: Vector3) -> void:
	var o := market.ortam.environment
	var g := gece()
	var dag := smoothstep(112.0, 165.0, p.z)
	(o.sky.sky_material as PanoramaSkyMaterial).energy_multiplier = lerpf(1.1, 0.07, g)
	var ic := float(o.get_meta("ic_isik", 0.62))
	o.ambient_light_energy = lerpf(ic, lerpf(ic * 1.05, 0.42, g), _disari)
	o.ambient_light_color = Color("e9ecff").lerp(Color("8fa6ff"), g * _disari).lerp(Color("a9d6b0"), dag * 0.6)
	o.fog_enabled = _disari > 0.02
	o.fog_density = lerpf(0.0, lerpf(0.0006, 0.003, dag), _disari)
	o.fog_light_color = Color("cfe0f2").lerp(Color("141a33"), g).lerp(Color("4e6b56").darkened(g * 0.6), dag * 0.8)
	o.fog_sky_affect = 0.25
	market.gunes.directional_shadow_max_distance = lerpf(55.0, 120.0, _disari)
	if absf(g - _gece) > 0.02:
		_gece = g
		for l in lambalar:
			l.visible = g > 0.05 or l.has_meta("hep")
			if not l.has_meta("hep"):
				l.light_energy = 7.0 * g
