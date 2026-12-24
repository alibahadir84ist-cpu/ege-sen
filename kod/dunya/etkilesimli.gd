class_name Etkilesimli
extends StaticBody3D
## E ile kullanılan ya da Z menüsünden şerefsizlik yapılan her eşya.

var tur := ""
var ad := ""
var metin := ""
var eylem := Callable()     ## func(kim, esya)
var bilgi := {}
var kullanilabilir := true


static func yap(ata: Node3D, t: String, isim: String, konum: Vector3, boy: Vector3, yazi_ := "", is_ := Callable(), kati := true) -> Etkilesimli:
	var e := Etkilesimli.new()
	e.tur = t
	e.ad = isim
	e.metin = yazi_
	e.eylem = is_
	e.collision_layer = 5 if kati else 4
	e.collision_mask = 0
	var s := CollisionShape3D.new()
	var k := BoxShape3D.new()
	k.size = boy
	s.shape = k
	s.position.y = boy.y * 0.5
	e.add_child(s)
	ata.add_child(e)
	e.position = konum
	return e


func model(yol: String, olcek := 1.0, donus := 0.0, kayma := Vector3.ZERO) -> Node3D:
	var m: Node3D = (load("res://assets/kenney/" + yol + ".glb") as PackedScene).instantiate()
	m.scale = Vector3.ONE * olcek
	m.rotation_degrees.y = donus
	m.position = kayma
	add_child(m)
	return m


func yazi() -> String:
	return ("E: " + metin) if kullanilabilir and not metin.is_empty() else ad


func kullan(kim: Node3D) -> void:
	if kullanilabilir and eylem.is_valid():
		eylem.call(kim, self)
