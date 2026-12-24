class_name KediGovde
extends StaticBody3D
## Kedinin seçilebilen gövdesi.

var tur := "kedi"
var ad := "Market kedisi"


func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	var s := CollisionShape3D.new()
	var k := BoxShape3D.new()
	k.size = Vector3(0.6, 0.7, 0.7)
	s.shape = k
	s.position.y = 0.35
	add_child(s)


func yazi() -> String:
	return "E: Sev  ·  Z: Şerefsizlik  ·  Market kedisi"


func kullan(_kim: Node3D) -> void:
	Ses.cal("kedi_mir", global_position, 4.0)
	Efekt.yazi(global_position + Vector3.UP * 0.9, "mırrr", Color("ff9ec4"))
	Suc.iyilik("Kediyi sevdi", 1)
