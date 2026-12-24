class_name Harita
extends Control
## Mahallenin kuşbakışı haritası: yerler, Ege ve bilinen kişiler.

const OLCEK := 2.7
const KISA := {"Emre Bayhan Fırını": ["Emre'nin Fırını", 15.0], "Kahvehane": ["Kahve", -13.0], "Hastane": ["Hastane", 12.0], "Karakol": ["Karakol", -10.0]}
var o: Oyun


func _ready() -> void:
	custom_minimum_size = Vector2(188, 226) * OLCEK * Vector2(1.0, 0.9)


func _nokta(p: Vector3) -> Vector2:
	return Vector2((p.x + 94.0) * OLCEK, (p.z + 20.0) * OLCEK * 0.9)


func _kare(r: Rect2) -> Rect2:
	var a := _nokta(Vector3(r.position.x, 0, r.position.y))
	return Rect2(a, _nokta(Vector3(r.end.x, 0, r.end.y)) - a)


func _draw() -> void:
	var f := Yazi.kalin()
	draw_rect(Rect2(Vector2.ZERO, custom_minimum_size), Color("7fa860"))
	draw_rect(_kare(Rect2(-94, 108, 188, 98)), Color("8d8a72"))
	for r: Rect2 in [Rect2(-94, 24, 188, 10), Rect2(-94, 78, 188, 8), Rect2(-4, 34, 8, 76)]:
		draw_rect(_kare(r), Color("5d626e"))
	var y := PackedVector2Array()
	for p: Vector3 in Mahalle.DAG_YOLU:
		y.append(_nokta(p))
	draw_polyline(y, Color("d9b77a"), 6.0)
	for x: float in [-84, -70, -56, -42, -28, -14, 14, 28, 42, 56, 70, 84]:
		draw_rect(_kare(Rect2(x - 5, 94, 10, 8)), Color("c9b8a0"))
		if x < 0:
			draw_rect(_kare(Rect2(x - 5, 63, 10, 8)), Color("c9b8a0"))
	for l: Array in Mahalle.YERLER:
		var k := _kare(l[1])
		draw_rect(k, Color(l[2]))
		draw_rect(k, Color(1, 1, 1, 0.8), false, 1.5)
		var ad: Array = KISA.get(l[0], [l[0], 0.0])
		var y2 := Vector2(k.get_center().x - 90, k.get_center().y + 5 + float(ad[1]))
		draw_string_outline(f, y2, ad[0], HORIZONTAL_ALIGNMENT_CENTER, 180, 13, 5, Color("1b2030"))
		draw_string(f, y2, ad[0], HORIZONTAL_ALIGNMENT_CENTER, 180, 13, Color.WHITE)
	_isaret(f, Mahalle.DURAK, "Durak", Color("e8413c"))
	for p: Node3D in get_tree().get_nodes_in_group("polis"):
		_isaret(f, p.global_position, "Polis", Color("4f8bff"))
	var e := _nokta(o.ege.global_position)
	var on := Vector2(o.ege.onu().x, o.ege.onu().z).normalized()
	draw_colored_polygon(PackedVector2Array([e + on * 13.0, e + on.orthogonal() * 7.0 - on * 6.0, e - on.orthogonal() * 7.0 - on * 6.0]), Color("ffd23f"))
	draw_string_outline(f, e + Vector2(10, -8), "SEN", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 6, Color("1b2030"))
	draw_string(f, e + Vector2(10, -8), "SEN", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("ffd23f"))


func _isaret(f: Font, p: Vector3, ad: String, renk: Color) -> void:
	var n := _nokta(p)
	draw_circle(n, 5.0, renk)
	draw_string_outline(f, n + Vector2(8, 5), ad, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 4, Color("1b2030"))
	draw_string(f, n + Vector2(8, 5), ad, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
