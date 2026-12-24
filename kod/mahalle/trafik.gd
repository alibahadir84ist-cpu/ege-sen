class_name Trafik
extends Node3D
## Caddedeki arabalar: birbirine, yayaya, kırmızı ışığa ve konilere göre durur. Uzun bekleyen korna çalar.

const SERIT := {1.0: 31.3, -1.0: 26.7}
const UC := 116.0
const DURMA := 5.6          ## kırmızıda kavşağa bu kadar kala durur
var arabalar: Array[Dictionary] = []
var kirmizi := false
var bozuk := 0.0
var koni := 0.0
var koni_x := 0.0
var _sayac := 12.0
var _isik: Array[MeshInstance3D] = []
var _yaya: Array = []


static func kur(m: Mahalle) -> Trafik:
	var t := Trafik.new()
	m.add_child(t)
	var l := ["sedan", "taxi", "van", "hatchback-sports", "delivery", "suv", "garbage-truck", "truck"]
	for i in l.size():
		var g := AnimatableBody3D.new()
		g.sync_to_physics = false
		g.collision_layer = 1
		g.collision_mask = 0
		var s := CollisionShape3D.new()
		var k := BoxShape3D.new()
		k.size = Vector3(4.2, 2.0, 2.0)
		s.shape = k
		s.position.y = 1.0
		g.add_child(s)
		var yon := 1.0 if i % 2 == 0 else -1.0
		var n := MahalleKurucu.model(g, "car-kit/" + str(l[i]), Vector3.ZERO, 1.45, 90 * yon)
		n.name = "govde"
		t.add_child(g)
		g.position = Vector3(-90 + i * 27.0, 0, SERIT[yon])
		t.arabalar.append({"g": g, "yon": yon, "hiz": 6.0, "azami": 7.0 + (i * 7 % 5) * 0.6, "bekle": 0.0})
	for x: float in [-6.6, 6.6]:
		var d := Node3D.new()
		t.add_child(d)
		d.position = Vector3(x, 0, 23.4 if x > 0 else 34.6)
		var y := Yapici.new()
		y.kutu(Vector3(0.14, 3.6, 0.14), Vector3(0, 1.8, 0), Doku.duz("2c3038", 0.5))
		y.kutu(Vector3(0.36, 1.0, 0.36), Vector3(0, 3.7, 0), Doku.duz("1b1e24", 0.5))
		y.bitir(d)
		for r in 2:
			var b := MeshInstance3D.new()
			var km := BoxMesh.new()
			km.size = Vector3(0.42, 0.28, 0.24)
			b.mesh = km
			b.position = Vector3(0, 3.95 - r * 0.45, 0)
			b.set_meta("kirmizi", r == 0)
			d.add_child(b)
			t._isik.append(b)
	t._isik_goster()
	return t


func _isik_goster() -> void:
	for b in _isik:
		var kr: bool = b.get_meta("kirmizi")
		var yan := kr == kirmizi if bozuk <= 0.0 else randf() < 0.5
		b.material_override = Doku.isik("ff3b2f" if kr else "37e06a", 4.0) if yan else Doku.duz("3a1a18" if kr else "173a22", 0.6)


func _physics_process(dt: float) -> void:
	_sayac -= dt
	koni = maxf(koni - dt, 0.0)
	if bozuk > 0.0:
		bozuk -= dt
		if Engine.get_physics_frames() % 12 == 0:
			_isik_goster()
		if bozuk <= 0.0:
			_isik_goster()
	elif _sayac <= 0.0:
		kirmizi = not kirmizi
		_sayac = 7.0 if kirmizi else 15.0
		_isik_goster()
	if Engine.get_physics_frames() % 10 == 0:
		_yaya = get_tree().get_nodes_in_group("yuruyen").filter(func(k: Node3D) -> bool: return k.global_position.z > 24.0 and k.global_position.z < 34.0)
	for a in arabalar:
		_yurut(a, dt)


func _yurut(a: Dictionary, dt: float) -> void:
	var g: AnimatableBody3D = a["g"]
	var yon: float = a["yon"]
	var b := bosluk(a)
	var hedef: float = 0.0 if b < 2.4 else (a["azami"] if b > 9.0 else maxf(float(a["azami"]) * (b - 1.6) / 7.4, 1.6))
	a["hiz"] = move_toward(a["hiz"], hedef, dt * (5.0 if hedef > float(a["hiz"]) else 16.0))
	g.position.x += yon * float(a["hiz"]) * dt
	if g.position.x * yon > UC:
		g.position.x = -UC * yon
		g.reset_physics_interpolation()
	if float(a["hiz"]) < 0.15:
		a["bekle"] = float(a["bekle"]) + dt
		if float(a["bekle"]) > 4.0:
			a["bekle"] = randf_range(-3.0, 1.5)
			Ses.cal("bong_001", g.global_position, 2.0, randf_range(0.6, 0.8))
			Efekt.yazi(g.global_position + Vector3.UP * 2.6, ["DÜÜÜT!", "Dat dat!", "Hadi be!", "Yeşil yandı abi!"].pick_random(), Color("ffd23f"))
	else:
		a["bekle"] = maxf(float(a["bekle"]) - dt * 2.0, 0.0)


## Aracın burnundan öndeki ilk engele kadar kalan metre.
func bosluk(a: Dictionary) -> float:
	var g: AnimatableBody3D = a["g"]
	var yon: float = a["yon"]
	var burun := g.position.x * yon + 2.2
	var e := 99.0
	for d in arabalar:
		if d != a and d["yon"] == yon:
			var u := (d["g"] as Node3D).position.x * yon - 2.2 - burun
			if u > -1.0:
				e = minf(e, u)
	for k: Variant in _yaya:
		if is_instance_valid(k) and absf((k as Node3D).global_position.z - g.position.z) < 1.9:
			var u := (k as Node3D).global_position.x * yon - 0.6 - burun
			if u > -3.4:
				e = minf(e, maxf(u, 0.0))
	if kirmizi or bozuk > 0.0:
		var u := -DURMA - burun
		if u > -0.6:
			e = minf(e, maxf(u, 0.0))
	if koni > 0.0:
		var u := koni_x * yon - 1.2 - burun
		if u > -1.0:
			e = minf(e, maxf(u, 0.0))
	return e


func duran() -> int:
	return arabalar.filter(func(a: Dictionary) -> bool: return float(a["hiz"]) < 0.3).size()
