class_name DokunDugme
extends Panel
## Yuvarlak dokunmatik düğme.

var eylem := ""
var yer := Vector2.ZERO
var sol_ust := false
var r := 40.0
var _yazi: Label
var _renk := Color.WHITE
var _stil: StyleBoxFlat


func kur(metin: String, eylem_: String, yaricap: float, renk: Color) -> void:
	eylem = eylem_
	r = yaricap
	_renk = renk
	size = Vector2.ONE * r * 2
	pivot_offset = Vector2.ONE * r
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stil = Arac.kutu(Color(renk, 0.82), int(r), 0, Color(1, 1, 1, 0.65))
	add_theme_stylebox_override("panel", _stil)
	_yazi = Arac.yazi(self, metin, 16, Color.WHITE, 5)
	_yazi.set_anchors_preset(Control.PRESET_FULL_RECT)
	_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_yazi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_yazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	yaz(metin)


func yaz(metin: String) -> void:
	if _yazi.text == metin and _yazi.has_meta("olcu"):
		return
	_yazi.text = metin
	_yazi.set_meta("olcu", true)
	var uzun := 1
	for k in metin.split(" "):
		uzun = maxi(uzun, k.length())
	_yazi.add_theme_font_size_override("font_size", clampi(int(r * 2.9 / uzun), 12, 22))


func merkez(p: Vector2) -> void:
	position = p - Vector2.ONE * r


func icinde(p: Vector2) -> bool:
	return visible and p.distance_to(position + Vector2.ONE * r) <= r + 7.0


func goster(g: bool) -> void:
	visible = g


func basili(b: bool) -> void:
	scale = Vector2.ONE * (0.9 if b else 1.0)
	_stil.bg_color = Color(_renk.lightened(0.3 if b else 0.0), 0.95 if b else 0.82)


func parla() -> void:
	_stil.border_color = Color(1, 0.85, 0.2, 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.008))
