class_name Kapi
extends Etkilesimli
## Otomatik sürgülü kapı. Fazla oynanırsa bozulur.

var aciklik := 0.0
var bozuk := false
var engelli := false        ## önüne araba dizilmiş
var gecis := 0
var _kanat: Array[Node3D] = []
var _once := false


func _ready() -> void:
	tur = "kapi"
	ad = "Otomatik kapı"
	collision_layer = 4
	collision_mask = 0
	var s := CollisionShape3D.new()
	var k := BoxShape3D.new()
	k.size = Vector3(0.5, 0.5, 0.4)
	s.shape = k
	s.position = Vector3(0, 3.1, -0.2)
	add_child(s)
	for yon: float in [-1, 1]:
		var n := StaticBody3D.new()
		n.collision_layer = 1
		n.collision_mask = 0
		var c := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = Vector3(2.0, 3.3, 0.12)
		c.shape = b
		n.add_child(c)
		var y := Yapici.new()
		y.kutu(Vector3(1.9, 3.1, 0.03), Vector3.ZERO, Yapici.cam(Color(0.75, 0.95, 0.9, 0.25)))
		y.kutu(Vector3(0.08, 3.3, 0.1), Vector3(-yon * 0.96, 0, 0), Yapici.mat("2f9e6e", 0.5))
		y.kutu(Vector3(2.0, 0.1, 0.1), Vector3(0, 1.6, 0), Yapici.mat("2f9e6e", 0.5))
		y.bitir(n, false)
		n.position = Vector3(yon * 1.0, 1.65, 0)
		add_child(n)
		_kanat.append(n)


func yazi() -> String:
	return "Kapı bozuk, ardına kadar açık" if bozuk else "Z: Kapı sensörüyle oyna"


func _physics_process(dt: float) -> void:
	var yakin := bozuk
	if not yakin:
		for k in get_tree().get_nodes_in_group("yuruyen"):
			var d: Vector3 = (k as Node3D).global_position - global_position
			if absf(d.x) < 2.4 and absf(d.z) < 2.6:
				yakin = true
				break
	if yakin and not _once and not bozuk:
		Ses.cal("kapi_ding_dong", global_position, -12.0)
	_once = yakin
	aciklik = move_toward(aciklik, 1.0 if yakin else 0.0, dt * 2.4)
	_kanat[0].position.x = -1.0 - aciklik * 1.75
	_kanat[1].position.x = 1.0 + aciklik * 1.75
