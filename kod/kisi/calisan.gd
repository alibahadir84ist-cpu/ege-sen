class_name Calisan
extends Kisi
## Kasiyer, reyon görevlisi ve müdür.

var gorev := "gorevli"
var kasa: Kasa
var arkasi_donuk := false
var molada := 0.0
var sure := 6.0
var _is: Urun


static func olustur(m: Market, g: String, konum: Vector3, k: Kasa = null) -> Calisan:
	var c := Calisan.new()
	c.gorev = g
	c.tur = g
	c.calisan = true
	c.kasa = k
	Kisi.dokunun(c, m, "mini-characters/character-male-d" if g == "mudur" else "mini-market/character-employee", {"mudur": "Müdür", "kasiyer": "Kasiyer"}.get(g, "Reyon görevlisi"), konum, 1.0)
	c.gorus_menzili = 7.0
	c.add_to_group(g)
	c.sure = randf_range(6, 14)
	if k:
		k.kasiyer = c
	return c


func dusun(dt: float) -> void:
	sure -= dt
	match gorev:
		"kasiyer":
			if molada > 0.0:
				molada -= dt
				kasa.bekletme = maxf(kasa.bekletme, 0.5)
				if molada <= 0.0:
					git(kasa.position + Vector3(0.95, 0, 0.6), 2.0)
				return
			if not vardi():
				return
			if sure <= 0.0:
				arkasi_donuk = not arkasi_donuk
				sure = randf_range(4.0, 6.0) if arkasi_donuk else randf_range(8.0, 16.0)
			don(global_position + (Vector3.RIGHT if arkasi_donuk else Vector3(-1, 0, -0.3)), dt, 5.0)
		"mudur":
			don(global_position + Vector3.BACK, dt, 3.0)
			if sure <= 0.0:
				sure = randf_range(7, 14)
				oyna("emote-yes" if randf() < 0.5 else "idle")
		_:
			if _is and is_instance_valid(_is) and _is.hal == Urun.Hal.YERDE:
				if global_position.distance_to(_is.global_position) < 1.3:
					_is.rafa_don()
					_is = null
					oyna("pick-up")
					sure = 1.5
				elif vardi():
					git(_is.global_position, 2.2)
			elif sure <= 0.0:
				_is = null
				for id: String in market.urunler:
					var u: Urun = market.urunler[id]
					if u.hal == Urun.Hal.YERDE and u.yanlis_yerde <= 0.0 and global_position.distance_to(u.global_position) < 14.0:
						_is = u
						break
				sure = 5.0
				if _is == null:
					git(market.urun_onu(Veri.urunler.pick_random()["id"], 1.1), 1.4)


func molaya_cik() -> void:
	molada = 16.0
	soyle("YETER! Molaya çıkıyorum!", 3.5)
	git(Vector3(15, 0, -15), 2.6)


func yazi() -> String:
	if gorev == "mudur":
		return "E: Müdürle konuş  ·  Z: Şerefsizlik"
	return super()


func kullan(kim: Node3D) -> void:
	if gorev == "mudur":
		get_tree().call_group("oyun", "mudur_konus", self)
		return
	if gorev == "kasiyer":
		soyle(Veri.soz("kasiyer"))
		return
	super(kim)
