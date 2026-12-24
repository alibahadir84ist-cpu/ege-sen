class_name Devrilen
extends Etkilesimli
## Konserve kulesi ve promosyon standı: X ile devrilir, 45 saniye sonra yeniden kurulur.

var urun_id := ""
var suc := "stand_devir"
var ayakta := true
var _parcalar: Array[Transform3D] = []
var _sus: MultiMeshInstance3D
var _govde: Node3D


static func olustur(m: Market, konum: Vector3, urun: String, kule_mi: bool, isim: String) -> Devrilen:
	var d := Devrilen.new()
	d.tur = "devrilen"
	d.ad = isim
	d.urun_id = urun
	d.suc = "kule" if kule_mi else "stand_devir"
	d.collision_layer = 5
	d.collision_mask = 0
	var s := CollisionShape3D.new()
	var k := BoxShape3D.new()
	k.size = Vector3(1.4, 1.7, 1.4)
	s.shape = k
	s.position.y = 0.85
	d.add_child(s)
	d.position = konum
	m.add_child(d)
	m.izgara_kapat(konum, k.size, 0.2)
	var renk := Color("e8413c") if kule_mi else Color("f2b01e")
	d._govde = Node3D.new()
	d.add_child(d._govde)
	var y := Yapici.new()
	y.kutu(Vector3(1.4, 0.3, 1.4), Vector3(0, 0.15, 0), Yapici.mat(renk, 0.6))
	var mesh := Veri.urun_mesh(urun)
	var b := mesh.get_aabb().size * 1.05
	if kule_mi:
		var n := 5
		var h := 0.3
		while n > 0:
			for a in n:
				for c in n:
					if a in [0, n - 1] or c in [0, n - 1]:
						d._parcalar.append(Transform3D(Basis.IDENTITY, Vector3((a - (n - 1) * 0.5) * b.x, h, (c - (n - 1) * 0.5) * b.z)))
			h += b.y
			n -= 1
	else:
		for kat in 2:
			y.kutu(Vector3(1.2 - kat * 0.35, 0.05, 1.2 - kat * 0.35), Vector3(0, 0.3 + kat * 0.5, 0), Yapici.mat("ffffff"))
			var n2 := 4 - kat
			for a in n2:
				for c in n2:
					d._parcalar.append(Transform3D(Basis(Vector3.UP, randf() * 0.4), Vector3((a - (n2 - 1) * 0.5) * 0.28, 0.33 + kat * 0.5, (c - (n2 - 1) * 0.5) * 0.28)))
		y.kutu(Vector3(0.05, 1.7, 0.05), Vector3(0, 0.95, 0), Yapici.mat("8a93a3"))
		y.kutu(Vector3(1.1, 0.42, 0.05), Vector3(0, 1.75, 0), Yapici.mat("e8413c", 0.6))
		for a: float in [0, 180]:
			Yapici.etiket(d._govde, "3 AL 2 ÖDE", Vector3(0, 1.75, 0.03 if a == 0 else -0.03), Vector3(0, a, 0), 64, Color.WHITE, 0.0032)
	y.bitir(d._govde)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = d._parcalar.size()
	for i in d._parcalar.size():
		mm.set_instance_transform(i, d._parcalar[i])
	d._sus = MultiMeshInstance3D.new()
	d._sus.multimesh = mm
	d.add_child(d._sus)
	return d


func yazi() -> String:
	return ("X: Devir  ·  " + ad) if ayakta else ad + " (yerle bir)"


func vuruldu(_k: Node) -> void:
	devir(Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized())


func devir(yon: Vector3) -> bool:
	if not ayakta:
		return false
	ayakta = false
	_sus.visible = false
	var n := mini(_parcalar.size(), 26)
	for i in n:
		var t: Transform3D = global_transform * _parcalar[i * _parcalar.size() / n]
		Efekt.sac(Veri.urun_mesh(urun_id), t.origin, yon * randf_range(0.6, 3.2) + Vector3(randf_range(-0.8, 0.8), randf_range(0.2, 1.6), randf_range(-0.8, 0.8)), 16.0)
	if suc == "stand_devir":
		var tw := create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		var eksen := Vector3.UP.cross(yon).normalized()
		tw.tween_property(_govde, "quaternion", Quaternion(eksen, deg_to_rad(84)), 0.8)
	Ses.cal("metalPot1", global_position, 5.0)
	Ses.cal("metalPot3", global_position, 3.0, 0.8)
	Suc.isle(suc, global_position)
	var geri := create_tween()
	geri.tween_interval(45.0)
	geri.tween_callback(func() -> void:
		ayakta = true
		_sus.visible = true
		_govde.quaternion = Quaternion.IDENTITY)
	return true
