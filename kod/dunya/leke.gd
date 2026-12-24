class_name Leke
extends StaticBody3D
## Yerdeki leke. E ile silinir. Kaygansa üstünde koşan kayar.

var kaygan := false
var tur := "leke"
var _mesh: MeshInstance3D


func kur(renk: Color, boy: float, kaygan_mi: bool) -> void:
	kaygan = kaygan_mi
	collision_layer = 4
	collision_mask = 0
	_mesh = MeshInstance3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	var n := 14
	var r: Array[float] = []
	for i in n:
		r.append(boy * randf_range(0.34, 0.55))
	for i in n:
		var a := TAU * i / n
		var b := TAU * (i + 1) / n
		st.add_vertex(Vector3.ZERO)
		st.add_vertex(Vector3(cos(a) * r[i], 0, sin(a) * r[i]))
		st.add_vertex(Vector3(cos(b) * r[(i + 1) % n], 0, sin(b) * r[(i + 1) % n]))
	_mesh.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(renk, 0.85)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.12
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mesh.material_override = m
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh)
	var s := CollisionShape3D.new()
	var k := BoxShape3D.new()
	k.size = Vector3(boy, 0.12, boy)
	s.shape = k
	add_child(s)


func yazi() -> String:
	return "E: Sil"


func kullan(_kim: Node3D) -> void:
	Ses.cal("cloth1", global_position)
	Efekt.parca(global_position + Vector3.UP * 0.1, Color.WHITE, 10, 1.5, 0.04, 0.5)
	Suc.iyilik("Yerdeki lekeyi sildi", 3)
	Efekt.leke_sil(self)
