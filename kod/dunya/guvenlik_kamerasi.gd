class_name GuvenlikKamerasi
extends StaticBody3D
## Sağa sola dönen kamera. Boyanınca ya da isabet alınca kör olur.

var tur := "kamera"
var ad := "Güvenlik kamerası"
var calisan := true
var kor := false
var _t := 0.0
var _bas: Node3D
var _lens: MeshInstance3D
var _koni: MeshInstance3D
var merkez_aci := 0.0


static func olustur(m: Market, konum: Vector3, aci: float) -> GuvenlikKamerasi:
	var k := GuvenlikKamerasi.new()
	k.merkez_aci = aci
	k._t = randf() * TAU
	k.collision_layer = 5
	k.collision_mask = 0
	k.position = konum
	m.add_child(k)
	m.kameralar.append(k)
	return k


func _ready() -> void:
	var s := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(0.5, 0.5, 0.5)
	s.shape = b
	add_child(s)
	var y := Yapici.new()
	y.kutu(Vector3(0.05, 1.0, 0.05), Vector3(0, 0.6, 0), Yapici.mat("6c7788", 0.4))
	y.bitir(self)
	_bas = Node3D.new()
	add_child(_bas)
	var g := Yapici.new()
	g.kutu(Vector3(0.2, 0.2, 0.42), Vector3.ZERO, Yapici.mat("f4f5f8", 0.4))
	g.kutu(Vector3(0.24, 0.04, 0.5), Vector3(0, 0.12, 0.02), Yapici.mat("2f9e6e", 0.5))
	g.bitir(_bas)
	_lens = MeshInstance3D.new()
	var l := SphereMesh.new()
	l.radius = 0.075
	l.height = 0.15
	l.material = Yapici.mat("e8413c", 0.2, 1.5)
	_lens.mesh = l
	_lens.position.z = 0.22
	_bas.add_child(_lens)
	_koni = MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.05
	c.bottom_radius = 1.9
	c.height = 5.2
	c.radial_segments = 20
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1, 0.35, 0.25, 0.028)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	c.material = m
	_koni.mesh = c
	_koni.rotation_degrees.x = -90
	_koni.position.z = 2.7
	_koni.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bas.add_child(_koni)
	_bas.rotation.x = deg_to_rad(32)


func _process(dt: float) -> void:
	if kor or Suc.karanlik_sure > 0.0:
		_koni.visible = false
		return
	_koni.visible = true
	_t += dt * 0.55
	rotation.y = merkez_aci + sin(_t) * 0.95


func gorur_mu(p: Vector3, _carpan: float) -> bool:
	if kor or Suc.karanlik_sure > 0.0:
		return false
	var h := p + Vector3.UP * 1.2
	var d := h - global_position
	var duz := Vector2(d.x, d.z)
	if duz.length() > 8.5:
		return false
	var on := Vector2(global_basis.z.x, global_basis.z.z).normalized()
	if duz.length() > 0.6 and on.dot(duz.normalized()) < cos(deg_to_rad(27)):
		return false
	var q := PhysicsRayQueryParameters3D.create(global_position, h, 1, [get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func suca_tepki(_id: String, _k: Vector3) -> void:
	Durum.suphe_ekle(8.0)
	Ses.cal("telsiz", global_position, 2.0)


func kor_et(renk := Color("e0498a")) -> void:
	if kor:
		return
	kor = true
	(_lens.mesh as SphereMesh).material = Yapici.mat(renk, 0.9)
	Efekt.parca(global_position, renk, 14, 2.0)
	Suc.isle("kamera_kor", global_position)


func vuruldu(_kim: Node) -> void:
	kor_et(Color("23262e"))


func yazi() -> String:
	return "Kamera kör" if kor else "B: Boya  ·  Güvenlik kamerası"
