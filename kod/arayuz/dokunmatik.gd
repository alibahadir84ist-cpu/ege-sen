class_name Dokunmatik
extends CanvasLayer
## Telefon kontrolleri: solda yürüme çubuğu, sağda sürükleyerek bakma, duruma göre değişen düğmeler.

const BAKIS := 0.0052
var o: Oyun
var _kok: Control
var _cubuk: Control
var _topuz: Control
var _yuru := -1
var _bak := -1
var _merkez := Vector2.ZERO
var _dugme := {}          ## ad -> DokunDugme
var _tutan := {}          ## parmak -> DokunDugme
var _egik := false


## Telefon, tablet ya da deneme için --dokunmatik
static func gerekli() -> bool:
	return OS.has_feature("mobile") or OS.get_cmdline_user_args().has("--dokunmatik") or OS.has_feature("web") and DisplayServer.is_touchscreen_available()


func _ready() -> void:
	layer = 6
	_kok = Control.new()
	_kok.set_anchors_preset(Control.PRESET_FULL_RECT)
	_kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_kok)
	_cubuk = _daire(92.0, Color(1, 1, 1, 0.16), Color(1, 1, 1, 0.5))
	_topuz = _daire(40.0, Color(1, 1, 1, 0.55), Color.WHITE)
	# ad, yazı, tuş eylemi, sağ alttan uzaklık, yarıçap, renk
	for d: Array in [["kullan", "Kullan", "kullan", Vector2(112, 118), 62.0, "2f9e6e"], ["seref_menu", "ŞEREFSİZLİK", "seref_menu", Vector2(112, 262), 54.0, "c2337a"],
		["dagit", "Dağıt", "dagit", Vector2(240, 84), 42.0, "d9582f"], ["cebe", "Cebe at", "cebe", Vector2(244, 188), 44.0, "8a5bd1"],
		["zipla", "Zıpla", "zipla", Vector2(345, 74), 36.0, "3d6fb5"], ["egil", "Eğil", "", Vector2(345, 160), 36.0, "3d6fb5"],
		["firlat", "Fırlat", "firlat", Vector2(240, 84), 42.0, "d9582f"], ["ye", "Ye", "ye", Vector2(345, 74), 38.0, "e07a2f"], ["satin_al", "Sepete", "satin_al", Vector2(345, 164), 38.0, "2f7fbf"],
		["eline", "Eline al", "zipla", Vector2(232, 286), 38.0, "5c6b80"], ["boya", "Boya", "boya", Vector2(232, 286), 34.0, "c2337a"], ["islik", "Islık", "islik", Vector2(326, 246), 32.0, "5c6b80"],
		["etiket", "Etiket", "etiket", Vector2(318, 326), 32.0, "5c6b80"], ["etiket_sok", "Etiketi sök", "etiket_sok", Vector2(440, 110), 40.0, "b98a2f"], ["bayil", "BAYIL!", "sayi_4", Vector2(440, 214), 44.0, "c23b3b"]]:
		_ekle(d[0], d[1], d[2], d[3], d[4], d[5], false)
	var x := 14.0
	for d: Array in [["duraklat", "II", "duraklat"], ["seref_defter", "Defter", "seref_defter"], ["liste", "Cep", "liste"], ["defter", "Ürünler", "defter"], ["ipucu", "İpucu", "ipucu"], ["kamera", "Kamera", "kamera"]]:
		_ekle(d[0], d[1], d[2], Vector2(x + 30, 172), 29.0, "39445a", true)
		x += 66.0
	get_viewport().size_changed.connect(_yerles)
	_yerles()


func _daire(r: float, ic: Color, kenar: Color) -> Control:
	var c := Panel.new()
	c.size = Vector2.ONE * r * 2
	var s := Arac.kutu(ic, int(r), 0, kenar)
	c.add_theme_stylebox_override("panel", s)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_meta("r", r)
	_kok.add_child(c)
	return c


func _ekle(ad: String, yazi: String, eylem: String, yer: Vector2, r: float, renk: String, sol_ust: bool) -> void:
	var d := DokunDugme.new()
	d.kur(yazi, eylem, r, Color(renk))
	d.yer = yer
	d.sol_ust = sol_ust
	_kok.add_child(d)
	_dugme[ad] = d


func _guvenli() -> Rect2:
	var b := _kok.get_viewport_rect().size
	if DisplayServer.get_name() == "headless" or not OS.has_feature("mobile"):
		return Rect2(Vector2.ZERO, b)
	var p := Vector2(DisplayServer.window_get_size())
	var g := Rect2(DisplayServer.get_display_safe_area())
	return Rect2(g.position / p * b, g.size / p * b).intersection(Rect2(Vector2.ZERO, b))


func _yerles() -> void:
	var g := _guvenli()
	for ad: String in _dugme:
		var d: DokunDugme = _dugme[ad]
		d.merkez(g.position + d.yer if d.sol_ust else g.end - d.yer)
	_cubuk_koy(Vector2(g.position.x + 150, g.end.y - 140))


func _cubuk_koy(m: Vector2) -> void:
	_merkez = m
	_cubuk.position = m - _cubuk.size * 0.5
	_topuz.position = m - _topuz.size * 0.5


func _process(_dt: float) -> void:
	var oynuyor := o.oynaniyor and not o.bitti and o.pencere.acik == ""
	visible = oynuyor
	if not oynuyor:
		_birak_hepsi()
		return
	var e := o.ege
	var h := o.seref.hedef()
	var inc := e.incelenen != null
	var tas := e.tasinan != null
	var dol := e.dolapta != null
	var urun: bool = h is Urun and (inc or e.ulasir(h))
	var bos := not inc and not tas and not dol
	var goster := {"kullan": inc or tas or dol or not e.hedef_yazisi().is_empty(), "seref_menu": not dol and h != null and not tas, "dagit": bos, "cebe": urun or h is Musteri and not Durum.cep.is_empty(),
		"zipla": bos, "egil": not inc and not dol, "firlat": inc or tas, "ye": inc and urun and (h as Urun).yenir(), "satin_al": inc, "eline": inc, "boya": bos, "islik": bos, "etiket": bos and urun,
		"etiket_sok": not dol and Durum.etiketli_var(), "bayil": Durum.suphe >= 70.0 and not Durum.bayildi and not dol}
	var menu := o.hud.menu.visible
	for ad: String in _dugme:
		(_dugme[ad] as DokunDugme).goster(not menu and goster.get(ad, not inc))
	(_dugme["kullan"] as DokunDugme).yaz("Rafa koy" if inc else ("Bırak" if tas else ("Çık" if dol else _fiil(e.hedef_yazisi()))))
	(_dugme["egil"] as DokunDugme).yaz("Kalk" if _egik else "Eğil")
	if e.alt_raf_bekliyor() and not _egik:
		(_dugme["egil"] as DokunDugme).parla()


## "E: İncele  ·  Elma" -> "İncele"
static func _fiil(t: String) -> String:
	var p := t.get_slice("  ·  ", 0)
	return p.trim_prefix("E: ") if p.begins_with("E: ") else "Bak"


func _input(ev: InputEvent) -> void:
	if not visible:
		return
	if ev is InputEventScreenTouch:
		if ev.pressed:
			_dokun(ev.index, ev.position)
		else:
			_kaldir(ev.index)
	elif ev is InputEventScreenDrag:
		if ev.index == _yuru:
			_yurut(ev.position)
		elif ev.index == _bak:
			o.ege.bakis(ev.relative * BAKIS * float(Ayar.al("fare")))


func _dokun(i: int, p: Vector2) -> void:
	if o.hud.menu.visible:
		if not o.hud.menu.get_global_rect().has_point(p):   # menünün dışına dokunmak kapatır
			o.hud.menu_kapat()
		return
	for ad: String in _dugme:
		var d: DokunDugme = _dugme[ad]
		if d.icinde(p):
			_tutan[i] = d
			d.basili(true)
			if ad == "egil":
				_egik = not _egik
				_eylem("egil", _egik)
			else:
				_eylem(d.eylem, true)
			return
	if p.x < _kok.get_viewport_rect().size.x * 0.4 and _yuru < 0:
		_yuru = i
		_cubuk_koy(p.max(Vector2(100, 100)))
		_yurut(p)
	elif _bak < 0:
		_bak = i


func _kaldir(i: int) -> void:
	if _tutan.has(i):
		var d: DokunDugme = _tutan[i]
		d.basili(false)
		if not d.eylem.is_empty():
			_eylem(d.eylem, false)
		_tutan.erase(i)
	if i == _yuru:
		_yuru = -1
		_yon(Vector2.ZERO)
		_yerles()
	if i == _bak:
		_bak = -1


func _birak_hepsi() -> void:
	for i: int in _tutan.keys():
		_kaldir(i)
	if _yuru >= 0:
		_kaldir(_yuru)
	_bak = -1
	if _egik:
		_egik = false
		_eylem("egil", false)


func _yurut(p: Vector2) -> void:
	var r := 78.0
	var d := (p - _merkez).limit_length(r)
	_topuz.position = _merkez + d - _topuz.size * 0.5
	_yon(d / r)


## Çubuğu sonuna kadar itince Ege koşar.
func _yon(v: Vector2) -> void:
	for k: Array in [["sag", v.x], ["sol", -v.x], ["geri", v.y], ["ileri", -v.y]]:
		if k[1] > 0.12:
			Input.action_press(k[0], k[1])
		else:
			Input.action_release(k[0])
	if v.length() > 0.96 and v.y < -0.3:
		Input.action_press("kos")
	else:
		Input.action_release("kos")


func _eylem(ad: String, basili: bool) -> void:
	if ad.is_empty():
		return
	var e := InputEventAction.new()
	e.action = ad
	e.pressed = basili
	Input.parse_input_event(e)
