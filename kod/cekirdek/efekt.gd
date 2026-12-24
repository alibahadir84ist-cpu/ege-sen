extends Node
## Kısa ömürlü görsel efektler: parçacık, leke, uçan yazı, saçılan eşya.

const LEKE_SINIRI := 60
const SACILAN_SINIRI := 90
var dunya: Node3D
var lekeler: Array[Node3D] = []
var _sacilan: Array[Node3D] = []


func kok() -> Node3D:
	return dunya if is_instance_valid(dunya) else null


func parca(konum: Vector3, renk: Color, adet := 18, hiz := 3.0, boy := 0.06, omur := 0.8, yercekimi := -9.0) -> void:
	if not kok():
		return
	var p := CPUParticles3D.new()
	var m := BoxMesh.new()
	m.size = Vector3.ONE * boy
	var mt := StandardMaterial3D.new()
	mt.albedo_color = renk
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	m.material = mt
	p.mesh = m
	p.amount = adet
	p.lifetime = omur
	p.one_shot = true
	p.explosiveness = 0.95
	p.direction = Vector3.UP
	p.spread = 75.0
	p.initial_velocity_min = hiz * 0.4
	p.initial_velocity_max = hiz
	p.gravity = Vector3(0, yercekimi, 0)
	p.angular_velocity_max = 400.0
	p.scale_amount_min = 0.5
	p.position = konum
	kok().add_child(p)
	p.emitting = true
	_sil(p, omur + 0.3)


func duman(konum: Vector3, renk: Color, sure := 6.0, yaricap := 2.2, adet := 40) -> Node3D:
	if not kok():
		return null
	var p := CPUParticles3D.new()
	var m := SphereMesh.new()
	m.radius = 0.45
	m.height = 0.9
	m.radial_segments = 10
	m.rings = 5
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Color(renk, 0.55)
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material = mt
	p.mesh = m
	p.amount = adet
	p.lifetime = 2.4
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = yaricap * 0.6
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_max = 0.6
	p.gravity = Vector3(0, 0.25, 0)
	p.position = konum
	kok().add_child(p)
	var tw := p.create_tween()
	tw.tween_interval(sure)
	tw.tween_property(p, "emitting", false, 0.0)
	_sil(p, sure + 2.5)
	return p


## Yerde kalan leke. Silinince itibar kazandırır.
func leke(konum: Vector3, renk: Color, boy := 0.8, kaygan := false) -> Node3D:
	if not kok():
		return null
	var l := Leke.new()
	l.kur(renk, boy, kaygan)
	kok().add_child(l)
	l.global_position = Vector3(konum.x, (konum.y if konum.y > 4.0 else 0.0) + 0.012 + lekeler.size() * 0.0004, konum.z)
	lekeler.append(l)
	if lekeler.size() > LEKE_SINIRI:
		leke_sil(lekeler[0])
	return l


func leke_sil(l: Node3D) -> void:
	lekeler.erase(l)
	if is_instance_valid(l):
		l.queue_free()


func yazi(konum: Vector3, metin: String, renk := Color.WHITE, sure := 1.4) -> void:
	if not kok():
		return
	var l := Label3D.new()
	l.text = metin
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.font_size = 48
	l.pixel_size = 0.0045
	l.outline_size = 14
	l.modulate = renk
	l.position = konum
	kok().add_child(l)
	var t := l.create_tween().set_parallel()
	t.tween_property(l, "position:y", konum.y + 0.7, sure)
	t.tween_property(l, "modulate:a", 0.0, sure * 0.4).set_delay(sure * 0.6)
	_sil(l, sure + 0.1)


## Fizikle saçılan süs eşya. Kendiliğinden kaybolur.
func sac(mesh: Mesh, konum: Vector3, itme: Vector3, omur := 12.0) -> RigidBody3D:
	if not kok():
		return null
	var b := RigidBody3D.new()
	b.collision_layer = 0
	b.collision_mask = 1
	b.mass = 0.4
	var s := CollisionShape3D.new()
	var k := BoxShape3D.new()
	var kutu := mesh.get_aabb()
	k.size = kutu.size.max(Vector3.ONE * 0.05) * 0.85
	s.shape = k
	s.position = kutu.get_center()
	b.add_child(s)
	var m := MeshInstance3D.new()
	m.mesh = mesh
	b.add_child(m)
	b.position = konum
	kok().add_child(b)
	b.apply_central_impulse(itme * b.mass)
	b.angular_velocity = Vector3(randf_range(-6, 6), randf_range(-6, 6), randf_range(-6, 6))
	_sacilan.append(b)
	if _sacilan.size() > SACILAN_SINIRI:
		var e: Variant = _sacilan.pop_front()
		if is_instance_valid(e):
			e.queue_free()
	_sil(b, omur)
	return b


func temizle() -> void:
	lekeler.clear()
	_sacilan.clear()


func _sil(n: Node, sure: float) -> void:
	var t := n.create_tween()
	t.tween_interval(sure)
	t.tween_callback(n.queue_free)
