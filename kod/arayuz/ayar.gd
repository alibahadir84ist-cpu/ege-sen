class_name Ayar
extends RefCounted
## Kalıcı ayarlar.

const YOL := "user://ayarlar.cfg"
const ILK := {"muzik": 0.6, "efekt": 0.9, "fare": 1.0, "kalite": 2, "tam_ekran": true}
static var _d := {}
static var degisti := Callable()


static func yukle() -> void:
	_d = ILK.duplicate()
	var c := ConfigFile.new()
	if c.load(YOL) == OK:
		for k: String in ILK:
			_d[k] = c.get_value("ayar", k, ILK[k])
	uygula()


static func al(k: String) -> Variant:
	return _d.get(k, ILK[k])


static func koy(k: String, v: Variant) -> void:
	_d[k] = v
	var c := ConfigFile.new()
	for x: String in _d:
		c.set_value("ayar", x, _d[x])
	c.save(YOL)
	uygula()


static func uygula() -> void:
	Ses.seviye("Muzik", float(al("muzik")))
	Ses.seviye("Efekt", float(al("efekt")))
	if DisplayServer.get_name() != "headless" and not OS.has_feature("editor_hint"):
		var tam := bool(al("tam_ekran")) and not OS.get_cmdline_user_args().has("--pencere")
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if tam else DisplayServer.WINDOW_MODE_WINDOWED)
	if degisti.is_valid():
		degisti.call()
