class_name Yazi
extends RefCounted
## Baloo 2 yazı tipinin kalınlıkları. Türkçe harflerin hepsi var.

static var _b: Font
static var _k: Font


static func _yap(kalinlik: int) -> FontVariation:
	var f := FontVariation.new()
	f.base_font = load("res://assets/yazi/Baloo2.ttf")
	f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): kalinlik}
	return f


## Tabela ve afişler
static func baslik() -> Font:
	if _b == null:
		_b = _yap(800)
	return _b


static func kalin() -> Font:
	if _k == null:
		_k = _yap(700)
	return _k
