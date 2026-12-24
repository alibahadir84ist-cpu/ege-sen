class_name BasitModel
extends RefCounted
## Hazır modeli olmayan 10 ürünü basit şekillerden kurar.


static func kur(id: String) -> ArrayMesh:
	var p: Array = []
	match id:
		"bulasik_deterjani":
			p = [_s(.16, .16, .34, "59c36a", 0, .17), _s(.06, .09, .08, "ffffff", 0, .38), _s(.045, .045, .06, "ffffff", 0, .44)]
		"sunger":
			p = [_k(.42, .14, .26, "ffd23f", 0, .07), _k(.42, .05, .26, "3aa655", 0, .165)]
		"sabun":
			p = [_k(.34, .13, .22, "f7a8c4", 0, .065), _k(.14, .135, .225, "ffffff", 0, .066)]
		"tuvalet_kagidi":
			for i in 8:
				p.append(_s(.1, .1, .2, "f7f7fb", (i % 4) * .21 - .31, .1 + (i / 4) * .21))
			p.append(_k(.86, .05, .22, "5aa7e8", 0, .21))
		"camasir_deterjani":
			p = [_k(.36, .4, .22, "2f6fd0", 0, .2), _k(.3, .2, .225, "ffffff", 0, .2), _s(.07, .07, .09, "ff8b2b", -.08, .44), _k(.16, .05, .07, "2f6fd0", .09, .44)]
		"plastik_top":
			p = [_t(.2, "e8413c", .2), _s(.203, .203, .07, "ffffff", 0, .2)]
		"ahsap_kupler":
			p = [_k(.2, .2, .2, "e8413c", -.12, .1), _k(.2, .2, .2, "2f6fd0", .12, .1), _k(.2, .2, .2, "ffd23f", 0, .3), _k(.12, .02, .12, "ffffff", 0, .405)]
		"oyuncak_robot":
			p = [_k(.24, .26, .16, "9aa5b5", 0, .24), _k(.2, .16, .16, "b9c2cf", 0, .46), _k(.07, .12, .09, "6c7788", -.07, .06), _k(.07, .12, .09, "6c7788", .07, .06),
				_k(.04, .05, .03, "ffd23f", -.05, .48, .085), _k(.04, .05, .03, "ffd23f", .05, .48, .085), _s(.012, .012, .1, "e8413c", 0, .59), _t(.025, "e8413c", .65), _k(.06, .2, .08, "6c7788", -.16, .25), _k(.06, .2, .08, "6c7788", .16, .25)]
		"ucan_balon":
			p = [_t(.2, "e8413c", .6), _s(.0, .03, .05, "c02f2b", 0, .385), _s(.006, .006, .36, "ffffff", 0, .19)]
		"oyuncak_araba":
			p = [_k(.4, .1, .2, "ffc22e", 0, .12), _k(.22, .1, .17, "ffdf86", -.02, .22), _k(.18, .07, .175, "4a6a8a", -.02, .22)]
			for i in 4:
				p.append(_tek(.06, "26282e", -.12 + (i % 2) * .24, .06, -.1 + (i / 2) * .2))
		_:
			p = [_k(.3, .3, .3, "cccccc", 0, .15)]
	var m := ArrayMesh.new()
	for s: Array in p:
		var st := SurfaceTool.new()
		st.append_from(s[0], 0, s[1])
		st.commit(m)
		m.surface_set_material(m.get_surface_count() - 1, s[2])
	return m


static func renk(h: String, puruz := .55) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(h)
	m.roughness = puruz
	return m


static func _k(x: float, y: float, z: float, c: String, px: float, py: float, pz := 0.0) -> Array:
	var b := BoxMesh.new()
	b.size = Vector3(x, y, z)
	return [b, Transform3D(Basis.IDENTITY, Vector3(px, py, pz)), renk(c)]


static func _s(ust: float, alt: float, h: float, c: String, px: float, py: float) -> Array:
	var b := CylinderMesh.new()
	b.top_radius = ust
	b.bottom_radius = alt
	b.height = h
	b.radial_segments = 14
	b.rings = 1
	return [b, Transform3D(Basis.IDENTITY, Vector3(px, py, 0)), renk(c)]


static func _t(r: float, c: String, py: float) -> Array:
	var b := SphereMesh.new()
	b.radius = r
	b.height = r * 2
	b.radial_segments = 16
	b.rings = 8
	return [b, Transform3D(Basis.IDENTITY, Vector3(0, py, 0)), renk(c, .3)]


static func _tek(r: float, c: String, px: float, py: float, pz: float) -> Array:
	var b := CylinderMesh.new()
	b.top_radius = r
	b.bottom_radius = r
	b.height = .05
	b.radial_segments = 12
	return [b, Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(px, py, pz)), renk(c)]
