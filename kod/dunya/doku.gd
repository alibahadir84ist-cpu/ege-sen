class_name Doku
extends RefCounted
## Gerçek dokulu malzemeler (ambientCG, CC0). Kutulara dünya koordinatından giydirilir.

static var _onbellek := {}


static func mat(ad: String, metre := 2.0, renk := Color.WHITE, puruz := 1.0, normal := 0.6) -> StandardMaterial3D:
	var k := "%s|%s|%s|%s" % [ad, metre, renk.to_html(), puruz]
	if _onbellek.has(k):
		return _onbellek[k]
	var m := StandardMaterial3D.new()
	var y := "res://assets/doku/" + ad
	m.albedo_texture = load(y + "_renk.jpg")
	m.albedo_color = renk
	m.normal_enabled = normal > 0.0
	m.normal_texture = load(y + "_normal.jpg")
	m.normal_scale = normal
	m.roughness_texture = load(y + "_puruz.jpg")
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.roughness = puruz
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE / metre
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_onbellek[k] = m
	return m


## Yumuşak tonlu düz malzeme. Işık açısına göre kenarları hafifçe parlar.
static func duz(renk: Variant, puruz := 0.5, metal := 0.0) -> StandardMaterial3D:
	var c := Color(renk) if renk is String else renk as Color
	var k := "d%s|%s|%s" % [c.to_html(), puruz, metal]
	if _onbellek.has(k):
		return _onbellek[k]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = puruz
	m.metallic = metal
	_onbellek[k] = m
	return m


static func isik(renk: Variant, guc := 3.0) -> StandardMaterial3D:
	var c := Color(renk) if renk is String else renk as Color
	var k := "i%s|%s" % [c.to_html(), guc]
	if _onbellek.has(k):
		return _onbellek[k]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = guc
	_onbellek[k] = m
	return m
