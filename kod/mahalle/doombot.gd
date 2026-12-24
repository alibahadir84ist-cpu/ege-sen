class_name Doombot
extends MahalleKisi
## Kalenin robotları. Öldürmezler, ama gördüklerini Doom'a yetiştirirler.

const ROTALAR := [[Vector3(-14, 0, -15), Vector3(-14, 0, 2)], [Vector3(14, 0, -15), Vector3(14, 0, 2)], [Vector3(-4, 0, -16.5), Vector3(5, 0, -16.5), Vector3(4, 0, 0.5)]]
var rota: Array = []
var dans := 0.0
var sure := 1.0
var _sira := 0
var _alarm := 0.0


static func olustur(m: Mahalle, i: int) -> Doombot:
	var k := Doombot.new()
	k.tur = "doombot"
	k.rota = ROTALAR[i]
	k._sira = 1
	yerlestir(k, m, "mini-characters/character-male-d", "Doombot %d" % (i + 1), Mahalle.KALE + ROTALAR[i][0], 1.12)
	var metal := Doku.duz("6f7a80", 0.35, 0.8)
	k.boya({"body": metal, "head": metal})
	var y := Yapici.new()
	y.kutu(Vector3(0.36, 0.07, 0.03), Vector3(0, 0.19, 0.17), Doku.isik("ff4a3a", 5.0))
	y.kutu(Vector3(0.02, 0.18, 0.02), Vector3(0.1, 0.4, 0), Doku.duz("3a4246", 0.4, 0.8))
	y.kutu(Vector3(0.05, 0.05, 0.05), Vector3(0.1, 0.5, 0), Doku.isik("ff4a3a", 5.0))
	k.tak("head", y, false)
	var d := Yapici.new()
	d.kutu(Vector3(0.24, 0.17, 0.25), Vector3(0, 0.09, 0.01), Doku.duz("2f5a42", 0.5, 0.4))
	d.kutu(Vector3(0.12, 0.1, 0.03), Vector3(0, 0.1, -0.125), Doku.isik("ffd23f", 2.0))
	k.tak("torso", d, false)
	k.gorus_menzili = 10.0
	k.add_to_group("doombot")
	return k


func kimlik() -> String:
	return ad + ", Doktor Doom'un bekçi robotu. Kesik kesik, BÜYÜK HARFLE robot gibi konuşur, gizlice dans etmeyi sever."


func dusun(dt: float) -> void:
	sure -= dt
	_alarm -= dt
	if dans > 0.0:
		dans -= dt
		rotation.y += dt * 5.0
		oyna("emote-yes", 1.8)
		if dans <= 0.0:
			oyna("idle")
			soyle("DANS BİTTİ. UTANÇ MODU AÇIK.", 3.0)
		return
	if _alarm <= 0.0 and mh.kalede(Suc.ege.global_position if Suc.ege else Vector3.ZERO) and ege_gorunur():
		if mh.kilik > 0.0:
			_alarm = 6.0
			soyle("SELAM DOOM. İKİ DOOM. HESAP HATASI.", 2.6)
			return
		_alarm = 9.0
		soyle("İZİNSİZ GİRİŞ! DOOM! DOOM!", 3.0)
		duygu("exclamations", 3.0)
		Ses.cal("tatbikat_alarmi", global_position, 6.0, 1.4)
		dur()
		Olay.gurultu.emit(Suc.ege.global_position, 60.0)
		return
	if vardi() and sure <= 0.0:
		git(Mahalle.KALE + rota[_sira], 1.5)
		_sira = (_sira + 1) % rota.size()
		sure = randf_range(1.0, 2.5)


func suca_tepki(_id: String, _konum: Vector3) -> void:
	pass


func yazi() -> String:
	return "Z: Sırtındaki düğmeye bas  ·  " + ad
