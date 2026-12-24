class_name Arac
extends RefCounted
## Arayüz parçaları için kısa kurucular.

const KOYU := Color(0.09, 0.11, 0.16, 0.86)
const KREM := Color("fff8ea")
const YESIL := Color("5fd38a")
const KIRMIZI := Color("ff6b5e")
const SARI := Color("ffd23f")


static func kutu(renk := KOYU, kose := 12, ic := 12, kenar := Color.TRANSPARENT) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = renk
	s.set_corner_radius_all(kose)
	s.set_content_margin_all(ic)
	if kenar.a > 0:
		s.border_color = kenar
		s.set_border_width_all(3)
	return s


static func panel(ata: Node, renk := KOYU, ic := 12, kenar := Color.TRANSPARENT) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", kutu(renk, 12, ic, kenar))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ata.add_child(p)
	return p


static func yazi(ata: Node, metin: String, boy := 18, renk := KREM, kenar := 0) -> Label:
	var l := Label.new()
	l.text = metin
	l.add_theme_font_size_override("font_size", boy)
	l.add_theme_color_override("font_color", renk)
	if kenar > 0:
		l.add_theme_constant_override("outline_size", kenar)
		l.add_theme_color_override("font_outline_color", Color(0.08, 0.1, 0.14))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ata.add_child(l)
	return l


static func bar(ata: Node, renk: Color, boy: Vector2) -> ProgressBar:
	var b := ProgressBar.new()
	b.custom_minimum_size = boy
	b.show_percentage = false
	b.max_value = 100
	b.add_theme_stylebox_override("background", kutu(Color(0, 0, 0, 0.45), 8, 0))
	b.add_theme_stylebox_override("fill", kutu(renk, 8, 0))
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ata.add_child(b)
	return b


static func dugme(ata: Node, metin: String, is_: Callable, boy := 24) -> Button:
	var b := Button.new()
	b.text = metin
	b.add_theme_font_size_override("font_size", boy)
	b.add_theme_stylebox_override("normal", kutu(Color("2f9e6e"), 10, 12))
	b.add_theme_stylebox_override("hover", kutu(Color("3cc088"), 10, 12))
	b.add_theme_stylebox_override("pressed", kutu(Color("23785a"), 10, 12))
	b.add_theme_stylebox_override("focus", kutu(Color.TRANSPARENT, 10, 12, SARI))
	b.add_theme_stylebox_override("disabled", kutu(Color("4b5563"), 10, 12))
	b.custom_minimum_size = Vector2(320, 0)
	b.pressed.connect(func() -> void: Ses.cal("click_001"))
	b.pressed.connect(is_)
	ata.add_child(b)
	return b


static func yerles(c: Control, onayar: Control.LayoutPreset, kayma := Vector2.ZERO) -> void:
	c.set_anchors_and_offsets_preset(onayar, Control.PRESET_MODE_MINSIZE)
	c.grow_horizontal = [Control.GROW_DIRECTION_END, Control.GROW_DIRECTION_BOTH, Control.GROW_DIRECTION_BEGIN][roundi(c.anchor_left * 2)]
	c.grow_vertical = [Control.GROW_DIRECTION_END, Control.GROW_DIRECTION_BOTH, Control.GROW_DIRECTION_BEGIN][roundi(c.anchor_top * 2)]
	c.position += kayma
	c.offset_left += 0.0
