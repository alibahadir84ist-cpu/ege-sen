class_name SokakKurucu
extends RefCounted
## Vitrinden görünen sokak: yol, kaldırım, binalar, ağaçlar ve geçen arabalar.


static func kur(m: Market) -> void:
	var y := Yapici.new()
	y.kutu(Vector3(120, 0.1, 6.0), Vector3(0, -0.06, 21.3), Doku.mat("pavingstones128", 3.0, Color("f2ece2"), 1.0, 0.8))
	y.kutu(Vector3(120, 0.1, 10.0), Vector3(0, -0.12, 29.2), Doku.mat("asphalt031", 4.0, Color("6a6f7a"), 1.0, 0.8))
	y.kutu(Vector3(120, 0.1, 5.0), Vector3(0, -0.06, 36.6), Doku.mat("pavingstones128", 3.0, Color("f2ece2"), 1.0, 0.8))
	for i in range(-14, 15):
		y.kutu(Vector3(1.8, 0.02, 0.16), Vector3(i * 4.0, -0.05, 29.2), Yapici.mat("f4f4f4", 0.8))
	y.kutu(Vector3(4.2, 0.03, 2.0), Vector3(12, 0.015, 19.6), Yapici.mat("2f9e6e", 0.95))
	y.bitir(m, false)
	Yapici.etiket(m, "Buradan çıkınca gün biter", Vector3(12, 0.04, 20.3), Vector3(-90, 180, 0), 64, Color.WHITE, 0.0055, 0)
	var bina := ["a", "c", "b", "e", "d", "f", "h", "g", "a", "e"]
	for i in bina.size():
		_model(m, "city-kit/building-" + bina[i], Vector3(-42 + i * 9.4, 0, 43), 7.0, 180)
	for x: float in [-19, -12, -5, 2, 20]:
		_model(m, "nature-kit/tree_default", Vector3(x, 0, 22.8), 3.6, x * 40)
	for x: float in [-34, -20, -6, 8, 22, 34]:
		_model(m, "nature-kit/tree_oak", Vector3(x, 0, 37.2), 5.0, x * 30)
	var arac := ["sedan", "taxi", "van", "hatchback-sports", "delivery", "suv"]
	for i in arac.size():
		var a := _model(m, "car-kit/" + arac[i], Vector3.ZERO, 1.35, 90 if i % 2 == 0 else -90)
		var yon := 1.0 if i % 2 == 0 else -1.0
		a.position = Vector3(-55 * yon, 0, 31.4 if i % 2 == 0 else 27.0)
		var t := a.create_tween().set_loops()
		t.tween_interval(0.5 + i * 2.3)
		t.tween_property(a, "position:x", 55.0 * yon, 9.0 + i).from(-55.0 * yon)


static func _model(m: Node3D, yol: String, konum: Vector3, olcek: float, donus: float) -> Node3D:
	var n: Node3D = (load("res://assets/kenney/" + yol + ".glb") as PackedScene).instantiate()
	n.position = konum
	n.scale = Vector3.ONE * olcek
	n.rotation_degrees.y = donus
	m.add_child(n)
	return n
