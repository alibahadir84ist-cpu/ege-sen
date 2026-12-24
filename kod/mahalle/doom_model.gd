class_name DoomModel
extends RefCounted
## Doktor Doom'un gerçek insan oranlı modeli: çelik zırh, maske, kumaş pelerin. Pelerin yaylı kemiklerle sallanır.

const YOL := "res://assets/doom/doom.glb"
const OLCEK := 1.12          ## yaklaşık 2,1 metre
static var _m := {}


static func _mat(ad: String, dosya: String, renk: Color, metal: float, sik: float, puruz := 1.0, normal := 1.0) -> StandardMaterial3D:
	if _m.has(ad):
		return _m[ad]
	var m := StandardMaterial3D.new()
	var y := "res://assets/doom/" + dosya
	m.albedo_texture = load(y + "_renk.jpg")
	m.albedo_color = renk
	m.vertex_color_use_as_albedo = true      # köşe renginde pişmiş gölge var
	m.normal_enabled = true
	m.normal_texture = load(y + "_normal.jpg")
	m.normal_scale = normal
	m.roughness_texture = load(y + "_puruz.jpg")
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.roughness = puruz
	m.metallic = metal
	m.metallic_specular = 0.5
	m.uv1_scale = Vector3.ONE * sik
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_m[ad] = m
	return m


static func kumas(renk: Color) -> StandardMaterial3D:
	var m := _mat("kumas" + renk.to_html(), "kumas", renk, 0.0, 8.0, 1.0, 0.5)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.metallic_specular = 0.2
	return m


static func malzeme(ad: String) -> StandardMaterial3D:
	match ad:
		"m_zirh": return _mat(ad, "celik", Color(2.1, 2.08, 2.05), 1.0, 2.2, 0.78, 0.7)
		"m_koyu": return _mat(ad, "zincir", Color(0.7, 0.74, 0.78), 0.85, 9.0)
		"m_yesil": return kumas(YESIL)
		"m_deri": return _mat(ad, "deri", Color(1.0, 0.82, 0.68), 0.0, 3.0, 0.9)
		"m_altin": return _mat(ad, "altin", Color(1.0, 0.80, 0.42), 0.9, 2.0, 1.0)
		"m_ten": return Doku.duz("9c7058", 0.55)
		"m_goz": return Doku.duz("e4e8e2", 0.12)
		"m_iris": return Doku.isik("2f9a52", 0.7)
	var s := Doku.duz("050606", 0.8)
	s.cull_mode = BaseMaterial3D.CULL_DISABLED
	return s


const YESIL := Color(0.22, 0.52, 0.31)


static func kur(canli := true) -> Node3D:
	var n: Node3D = (load(YOL) as PackedScene).instantiate()
	for x in n.find_children("*", "MeshInstance3D", true, false):
		var mi := x as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			mi.set_surface_override_material(i, malzeme(mi.mesh.surface_get_material(i).resource_name))
	if canli:
		_yay(n.find_children("*", "Skeleton3D", true, false)[0])
	return n


## Pelerinin beş kemik zinciri yerçekimi ve hareketle sallanır, bacaklara çarpınca içine girmez.
static func _yay(s: Skeleton3D) -> void:
	var y := SpringBoneSimulator3D.new()
	s.add_child(y)
	y.set_setting_count(5)
	for c in 5:
		y.set_root_bone_name(c, "cape.%d.0" % c)
		y.set_end_bone_name(c, "cape.%d.5" % c)
		y.set_extend_end_bone(c, true)
		y.set_end_bone_length(c, 0.2)
		y.set_stiffness(c, 1.8)
		y.set_drag(c, 0.62)
		y.set_gravity(c, 3.2)
		y.set_radius(c, 0.03)
		y.set_enable_all_child_collisions(c, true)
	for b: Array in [["DEF-hips", 0.20, 0.5, 0.0], ["DEF-thigh.L", 0.11, 0.5, 0.2], ["DEF-thigh.R", 0.11, 0.5, 0.2], ["DEF-shin.L", 0.085, 0.5, 0.22], ["DEF-shin.R", 0.085, 0.5, 0.22], ["DEF-spine.002", 0.19, 0.5, 0.05]]:
		var k := SpringBoneCollisionCapsule3D.new()
		y.add_child(k)
		k.bone_name = b[0]
		k.radius = b[1]
		k.height = b[2]
		k.position_offset = Vector3(0, b[3], 0)


## Pelerin ve kapüşonun rengi (pembe yıkama şakası için).
static func pelerin_rengi(n: Node3D, renk: Color) -> void:
	for ad in ["pelerin", "kapuson"]:
		(n.find_child(ad, true, false) as MeshInstance3D).set_surface_override_material(0, kumas(renk))


static func pelerin(n: Node3D) -> StandardMaterial3D:
	return (n.find_child("pelerin", true, false) as MeshInstance3D).get_surface_override_material(0)


## Taş ya da tunç heykel: aynı model, tek malzeme, donmuş duruş.
static func heykel(ata: Node3D, olcek: float, mat: Material, durus := "idle") -> Node3D:
	var n := kur(false)
	mat = mat.duplicate()
	(mat as BaseMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	n.scale = Vector3.ONE * olcek
	ata.add_child(n)
	for x in n.find_children("*", "MeshInstance3D", true, false):
		(x as MeshInstance3D).material_override = mat
	var a: AnimationPlayer = n.find_children("*", "AnimationPlayer", true, false)[0]
	a.play(durus)
	a.seek(0.4, true)
	a.pause()
	return n


## Yalnızca maske, gözleri boş. Merkezi yüzün ortası.
static func maske(ata: Node3D) -> Node3D:
	var n := kur(false)
	var k := Node3D.new()
	ata.add_child(k)
	var m := n.find_child("maske", true, false) as MeshInstance3D
	var y := MeshInstance3D.new()
	y.mesh = m.mesh
	y.set_surface_override_material(0, malzeme("m_zirh"))
	y.position = Vector3(0, -1.68, -0.06)
	k.add_child(y)
	n.free()
	return k
