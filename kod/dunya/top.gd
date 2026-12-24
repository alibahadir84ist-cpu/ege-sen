class_name Top
extends RigidBody3D
## Koridorda şutlanan plastik top.

var tur := "top"
var ad := "Plastik top"
var _bekle := 0.0


func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	mass = 0.35
	contact_monitor = true
	max_contacts_reported = 3
	continuous_cd = true
	angular_damp = 0.6
	linear_damp = 0.35
	var pm := PhysicsMaterial.new()
	pm.bounce = 0.65
	physics_material_override = pm
	var s := CollisionShape3D.new()
	var k := SphereShape3D.new()
	k.radius = 0.2
	s.shape = k
	s.position.y = 0.0
	add_child(s)
	var g := MeshInstance3D.new()
	g.mesh = BasitModel.kur("plastik_top")
	g.position.y = -0.2
	add_child(g)
	body_entered.connect(_carpti)


func yazi() -> String:
	return "X: Şut çek"


func sut(yon: Vector3) -> void:
	linear_velocity = Vector3.ZERO
	apply_central_impulse((yon.normalized() * 11.0 + Vector3.UP * 3.2) * mass)
	_bekle = 2.5
	Ses.cal("top_sekme", global_position, 3.0)
	Suc.isle("futbol", global_position)


func _physics_process(dt: float) -> void:
	_bekle -= dt
	if global_position.y < -2 or absf(global_position.x) > 23 or global_position.z > 19:
		global_position = Vector3(18.5, 0.4, 6.5)
		linear_velocity = Vector3.ZERO


func _carpti(b: Node) -> void:
	if linear_velocity.length() > 1.0:
		Ses.cal("top_sekme", global_position, clampf(linear_velocity.length() - 8, -12, 2))
	if _bekle <= 0.0 or linear_velocity.length() < 2.5:
		return
	if b.has_method("vuruldu"):
		b.call("vuruldu", self)
		return
	var m := get_tree().get_first_node_in_group("market") as Market
	var u := m.en_yakin_urun(global_position, 1.3) if m else null
	if u:
		m.bolme_supur(u.id, 1.8)
