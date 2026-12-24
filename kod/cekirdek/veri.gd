extends Node
## Oyunun değişmeyen verileri: ürünler, denge sayıları, şerefsizlikler, sözler.

var urunler: Array[Dictionary] = []
var urun_haritasi := {}
var reyonlar: Array[String] = []
var serefsizlikler: Array[Dictionary] = []
var seref_haritasi := {}
var denge := {}
var sozler := {}
var _mesh := {}


func _enter_tree() -> void:
	var u: Dictionary = _json("res://veri/urunler.json")
	for r in u["reyonlar"]:
		reyonlar.append(str(r))
	for d: Dictionary in u["urunler"]:
		d["fiyat_kurus"] = int(d["fiyat_kurus"])
		urunler.append(d)
		urun_haritasi[d["id"]] = d
	for d: Dictionary in _json("res://veri/serefsizlikler.json"):
		serefsizlikler.append(d)
		seref_haritasi[d["id"]] = d
	if Surum.pc():
		for d: Dictionary in _json("res://veri/mahalle.json"):
			serefsizlikler.append(d)
			seref_haritasi[d["id"]] = d
	denge = _json("res://veri/denge.json")
	sozler = _json("res://veri/sozler.json")


func _json(yol: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(yol))


func urun(id: String) -> Dictionary:
	return urun_haritasi.get(id, {})


func soz(grup: String) -> String:
	var l: Array = sozler.get(grup, ["..."])
	return str(l.pick_random())


func tl(kurus: int) -> String:
	var isaret := "-" if kurus < 0 else ""
	kurus = absi(kurus)
	var tam := str(kurus / 100)
	var yazi := ""
	while tam.length() > 3:
		yazi = "." + tam.right(3) + yazi
		tam = tam.left(-3)
	var kusur := "" if kurus % 100 == 0 else ",%02d" % (kurus % 100)
	return isaret + tam + yazi + kusur + " TL"


## Ürünün tek parça mesh'i. Merkezi tabanında, en uzun kenarı raf boyuna getirilmiş.
func urun_mesh(id: String) -> ArrayMesh:
	if _mesh.has(id):
		return _mesh[id]
	var d := urun(id)
	var m: ArrayMesh
	if str(d["model"]).is_empty():
		m = BasitModel.kur(id)
	else:
		m = sahne_mesh(d["model"])
	var kutu := m.get_aabb()
	var uzun := kutu.get_longest_axis_size()
	var hedef := clampf(uzun * 0.62, 0.2, 0.44)
	var t := Basis.from_scale(Vector3.ONE * hedef / uzun)
	if kutu.size.y < 0.42 * maxf(kutu.size.x, kutu.size.z):
		if kutu.size.z > kutu.size.x * 1.6:
			t = Basis(Vector3.UP, PI / 2) * t
		t = Basis(Vector3.RIGHT, deg_to_rad(62)) * t   # yassı ürünler yüzü görünsün diye dik durur
	m = _donustur(m, Transform3D(t, Vector3.ZERO), true)
	_mesh[id] = m
	return m


## Bir sahnedeki bütün mesh'leri tek ArrayMesh'te birleştirir.
func sahne_mesh(yol: String) -> ArrayMesh:
	var kok: Node = (load(yol) as PackedScene).instantiate()
	var sonuc := ArrayMesh.new()
	_topla(kok, Transform3D.IDENTITY, sonuc)
	kok.free()
	return sonuc


func _topla(n: Node, t: Transform3D, sonuc: ArrayMesh) -> void:
	if n is Node3D:
		t = t * (n as Node3D).transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh:
		var m := (n as MeshInstance3D).mesh
		for i in m.get_surface_count():
			var st := SurfaceTool.new()
			st.append_from(m, i, t)
			st.commit(sonuc)
			sonuc.surface_set_material(sonuc.get_surface_count() - 1, (n as MeshInstance3D).get_active_material(i))
	for c in n.get_children():
		_topla(c, t, sonuc)


func _donustur(m: ArrayMesh, t: Transform3D, tabana: bool) -> ArrayMesh:
	var k := t * m.get_aabb()
	if tabana:
		t.origin -= Vector3(k.get_center().x, k.position.y, k.get_center().z)
	var s := ArrayMesh.new()
	for i in m.get_surface_count():
		var st := SurfaceTool.new()
		st.append_from(m, i, t)
		st.commit(s)
		s.surface_set_material(i, m.surface_get_material(i))
	return s
