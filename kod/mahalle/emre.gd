class_name Emre
extends MahalleKisi
## Emre Bayhan: fırının sahibi. Tezgâhta durur, arada fırına döner, kızınca oklavayla kovalar.

enum Is { TEZGAH, KOVALA, DON, ARA }

const YER := Vector3(-17.55, 0, 48.55)
var isi := Is.TEZGAH
var sure := 9.0
var arkasi_donuk := false
var kizginlik := 0.0
var kovuldu := 0.0            ## bu süre bitmeden dükkâna girersen yine kovalar
var oklava: Node3D
var _yenile := 0.0


static func olustur(m: Mahalle, konum: Vector3) -> Emre:
	var k := Emre.new()
	k.tur = "emre"
	k.calisan = true
	yerlestir(k, m, "mini-characters/character-male-b", str(Veri.denge.get("firinci_adi", "Emre Bayhan")), konum, 1.05)
	var s := Yapici.new()
	s.kutu(Vector3(0.36, 0.12, 0.32), Vector3(0, 0.36, 0), Doku.duz("ffffff", 0.9))
	s.kutu(Vector3(0.42, 0.17, 0.38), Vector3(0, 0.49, 0), Doku.duz("ffffff", 0.9))
	k.tak("head", s)
	var o := Yapici.new()
	o.kutu(Vector3(0.24, 0.17, 0.02), Vector3(0, 0.07, 0.145), Doku.duz("fdfaf2", 0.9))
	o.kutu(Vector3(0.28, 0.12, 0.25), Vector3(0, -0.02, 0.02), Doku.duz("fdfaf2", 0.9))
	o.kutu(Vector3(0.1, 0.05, 0.022), Vector3(0, 0.1, 0.147), Doku.duz("c8553d", 0.8))
	k.tak("torso", o)
	var y := Yapici.new()
	y.kutu(Vector3(0.05, 0.05, 0.42), Vector3(0, -0.12, 0.12), Doku.duz("c98f55", 0.6))
	k.oklava = k.tak("arm-right", y)
	k.oklava.visible = false
	k.rotation.y = PI
	k.gorus_menzili = 9.0
	k.add_to_group("emre")
	return k


func kimlik() -> String:
	return "%s, mahallenin fırıncısı ve Emre Bayhan Fırını'nın sahibi. Simidiyle gurur duyuyor, oklavası hep elinin altında, sabahın dördünde uyanıyor. Kızgınlığı 100 üzerinden %d. Ege ona %d kez tepsi taşıyıp yardım etti." % [ad, int(kizginlik), Durum.emre_dost]


func eylemler() -> Dictionary:
	var e := super()
	e["kov"] = "oklavayla dükkândan kovala"
	if not has_meta("ikram"):
		e["hediye"] = "bir simit ikram et (gerçekten sevdiysen)"
	return e


func iceride() -> bool:
	return Suc.ege != null and Mahalle.FIRIN.has_point(Vector2(Suc.ege.global_position.x, Suc.ege.global_position.z))


func kovala(soz_ := "") -> void:
	if isi == Is.KOVALA:
		return
	isi = Is.KOVALA
	sure = 16.0
	kovuldu = 45.0
	arkasi_donuk = false
	oklava.visible = (mh.esyalar["oklava"] as Node3D).visible
	soyle(soz_ if not soz_.is_empty() else ("GEL BURAYA! Oklava nerede?! OKLAVAM NEREDE?!" if not oklava.visible else "Oklavanın tadına bakacaksın!"), 3.2)
	duygu("anger", 4.0)
	Ses.cal("g_tahta_2", global_position, 6.0)


func dusun(dt: float) -> void:
	sure -= dt
	_yenile -= dt
	kovuldu = maxf(kovuldu - dt, 0.0)
	kizginlik = maxf(kizginlik - dt * 0.8, 0.0)
	var ege := Suc.ege as Ege
	if ege == null:
		return
	match isi:
		Is.TEZGAH:
			if sure <= 0.0:
				arkasi_donuk = not arkasi_donuk
				sure = randf_range(5.5, 8.0) if arkasi_donuk else randf_range(8.0, 13.0)
				if arkasi_donuk:
					oyna("interact-right")
			rotation.y = lerp_angle(rotation.y, 0.0 if arkasi_donuk else PI, dt * 7.0)
			if kovuldu > 0.0 and iceride() and not arkasi_donuk and ege_gorunur():
				kovala("Ben sana gelme demedim mi?!")
		Is.KOVALA:
			var h := float(Veri.denge["emre_kosma"]) * (1.0 if oklava.visible else 0.72)
			if _yenile <= 0.0:
				_yenile = 0.3
				git(ege.global_position, h)
			var dis := not iceride() and ege.global_position.distance_to(Vector3(-18, 0, 41)) > 13.0
			if sure <= 0.0 or dis or Suc.saklaniyor:
				isi = Is.DON
				soyle("Bir daha gelme! ...Akşama poğaça var gerçi.", 3.5)
				git(YER, 2.4)
				oklava.visible = false
			elif global_position.distance_to(ege.global_position) < 1.35:
				_yakala(ege)
		Is.DON, Is.ARA:
			if vardi():
				if global_position.distance_to(YER) > 0.8:
					git(YER, 2.4)
				else:
					global_position = YER
					isi = Is.TEZGAH
					sure = 8.0


## Kafana un geçirir, kapının önüne koyar.
func _yakala(ege: Ege) -> void:
	isi = Is.DON
	sure = 3.0
	oklava.visible = false
	Efekt.duman(ege.global_position + Vector3.UP * 1.6, Color("fffdf6"), 1.6, 0.8, 24)
	Ses.cal("g_tahta_1", ege.global_position, 6.0)
	Efekt.yazi(ege.global_position + Vector3.UP * 2.2, "TOK!", Color("ffd23f"))
	ege.incelemeyi_birak()
	ege.isinlan(Vector3(-18, 0.05, 36.0), 0.0)
	ege.kayma = 0.3
	Durum.para_ekle(-int(Veri.denge["emre_ceza_kurus"]))
	soyle("Zararı cebinden aldım. Dışarı!", 3.5)
	Olay.mesaj.emit("Emre Bayhan seni dükkândan attı. %s kesti." % Veri.tl(int(Veri.denge["emre_ceza_kurus"])), Color("ff8f80"))
	git(YER, 2.4)


func suca_tepki(id: String, konum: Vector3) -> void:
	super(id, konum)
	if Veri.seref_haritasi[id].get("yer", "") != "firin":
		return
	kizginlik = minf(kizginlik + 45.0, 100.0)
	if kizginlik >= 80.0:
		kovala()
	else:
		soyle(["Gördüm seni! Bir daha yaparsan oklava konuşur.", "Ellerini tezgâhtan çek, evladım.", "Ben bu fırını 1987'de kurdum, böylesini görmedim!"].pick_random(), 3.2)


func yazi() -> String:
	return "E: Konuş  ·  Z: Şerefsizlik  ·  Y: Yazış  ·  " + ad


func kullan(_kim: Node3D) -> void:
	get_tree().call_group("oyun", "emre_konus", self)
