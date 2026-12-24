class_name Yapici
extends RefCounted
## Aynı malzemeli kutuları tek mesh'te toplar. Az çizim çağrısı, hızlı kurulum.

var _st := {}


func kutu(boy: Vector3, merkez: Vector3, mat: Material, donus := Basis.IDENTITY) -> void:
	if not _st.has(mat):
		_st[mat] = SurfaceTool.new()
		(_st[mat] as SurfaceTool).begin(Mesh.PRIMITIVE_TRIANGLES)
	var b := BoxMesh.new()
	b.size = boy
	(_st[mat] as SurfaceTool).append_from(b, 0, Transform3D(donus, merkez))


func bitir(ata: Node3D, golge := true) -> MeshInstance3D:
	var m := ArrayMesh.new()
	for mat: Material in _st:
		(_st[mat] as SurfaceTool).commit(m)
		m.surface_set_material(m.get_surface_count() - 1, mat)
	var n := MeshInstance3D.new()
	n.mesh = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if golge else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ata.add_child(n)
	return n


static func mat(renk: Variant, puruz := 0.7, isik := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(renk) if renk is String else renk
	m.roughness = puruz
	if isik > 0.0:
		m.emission_enabled = true
		m.emission = m.albedo_color
		m.emission_energy_multiplier = isik
	return m


static func cam(renk := Color(0.75, 0.9, 1.0, 0.18)) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = renk
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.05
	m.metallic_specular = 0.8
	return m


static func etiket(ata: Node3D, metin: String, konum: Vector3, donus: Vector3, boy := 48, renk := Color.WHITE, piksel := 0.005, kenar := 0) -> Label3D:
	var l := Label3D.new()
	l.text = metin
	l.font = Yazi.kalin()
	l.line_spacing = -12
	l.font_size = boy
	l.pixel_size = piksel
	l.modulate = renk
	l.outline_size = kenar
	l.position = konum
	l.rotation_degrees = donus
	l.double_sided = false
	l.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS
	if boy * piksel < 0.09:   # küçük yazılar uzaktan okunmaz, çizilmesin
		l.visibility_range_end = 11.0
	ata.add_child(l)
	return l
