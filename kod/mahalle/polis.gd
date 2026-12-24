class_name Polis
extends MahalleKisi
## Mahallede devriye gezer. Şüphe yükselince kovalar, yakalarsa karakola götürür.

enum Is { DEVRIYE, BAK, KOVALA }

const NOKTALAR := [Vector3(40, 0, 21), Vector3(14, 0, 21.5), Vector3(-10, 0, 37), Vector3(-5.5, 0, 60), Vector3(-34, 0, 76.6), Vector3(5.5, 0, 87), Vector3(30, 0, 62), Vector3(56, 0, 37)]
var isi := Is.DEVRIYE
var sure := 0.0
var sapka: Node3D
var _sira := 0
var _yenile := 0.0
var _kayip := 0.0


static func olustur(m: Mahalle, konum: Vector3, basla: int) -> Polis:
	var k := Polis.new()
	k.tur = "polis"
	k.calisan = true
	k._sira = basla
	yerlestir(k, m, "mini-characters/character-male-c", "Komiser Tahsin" if basla == 0 else "Memur Bekir", konum, 1.08)
	var v := Yapici.new()
	v.kutu(Vector3(0.25, 0.17, 0.25), Vector3(0, 0.1, 0.01), Doku.duz("d8f03c", 0.6))
	v.kutu(Vector3(0.256, 0.03, 0.256), Vector3(0, 0.08, 0.01), Doku.duz("eef2f6", 0.3))
	k.tak("torso", v)
	var y := Yapici.new()
	y.kutu(Vector3(0.5, 0.1, 0.42), Vector3(0, 0.34, -0.01), Doku.duz("1b2b52", 0.6))
	y.kutu(Vector3(0.38, 0.03, 0.14), Vector3(0, 0.29, 0.23), Doku.duz("111722", 0.3))
	y.kutu(Vector3(0.08, 0.07, 0.02), Vector3(0, 0.34, 0.205), Doku.duz("ffd23f", 0.3, 0.6))
	k.sapka = k.tak("head", y)
	k.gorus_menzili = float(Veri.denge["gorus_menzili"]) + 2.0
	k.add_to_group("polis")
	Olay.gurultu.connect(k._duydu)
	return k


func kimlik() -> String:
	return "%s, mahallenin polisi. Kurallara çok bağlı, telsiziyle konuşmayı seviyor, şapkasına çok düşkün. Şapkası şu an %s." % [ad, "yerinde" if sapka.visible else "çalınmış, çok üzgün"]


func eylemler() -> Dictionary:
	var e := super()
	e["kovala"] = "sabrın taştı, kovalamaya başla"
	return e


func _duydu(p: Vector3, m: float) -> void:
	if isi != Is.KOVALA and p.z > 19.0 and p.y < 20.0 and global_position.distance_to(p) < m * 1.7:
		bak(p)


func bak(p: Vector3) -> void:
	if isi == Is.KOVALA:
		return
	isi = Is.BAK
	sure = 5.0
	git(p, 3.6)


func kovala() -> void:
	isi = Is.KOVALA
	_kayip = 0.0
	soyle(["Dur! Polis!", "Teslim ol, etrafın bir kişiyle çevrili!", "Dur yoksa düdük çalarım!"].pick_random(), 3.0)
	duygu("exclamations", 3.0)
	Ses.cal("g_duduk", global_position, 4.0)


func kovaliyor() -> bool:
	return isi == Is.KOVALA


func dusun(dt: float) -> void:
	sure -= dt
	_yenile -= dt
	var ege := Suc.ege
	if ege == null:
		return
	var gordu := ege.global_position.z > 18.4 and ege.global_position.y < 20.0 and Suc.kilik_sure <= 0.0 and ege_gorunur()
	if isi != Is.KOVALA and gordu and Durum.suphe >= float(Veri.denge["suphe_kovala"]):
		kovala()
	match isi:
		Is.DEVRIYE:
			if vardi() and sure <= 0.0:
				_sira = (_sira + 1) % NOKTALAR.size()
				git(NOKTALAR[_sira], 1.9)
				sure = randf_range(1.0, 3.0)
		Is.BAK:
			if vardi():
				rotation.y += dt * 1.6
				if sure <= 0.0:
					isi = Is.DEVRIYE
		Is.KOVALA:
			_kayip = 0.0 if gordu else _kayip + dt
			if ege.global_position.z < 17.0 or ege.global_position.z > 118.0 or _kayip > float(Veri.denge["kovalama_vazgecme"]) or Suc.saklaniyor and _kayip > 0.5:
				isi = Is.BAK
				sure = 4.0
				soyle("Dağa çıktı. O artık Doom'un sorunu." if ege.global_position.z > 118.0 else "Merkez, şüpheliyi kaybettim. Yine.", 3.2)
				Ses.cal("telsiz", global_position, 2.0)
				git(Suc.son_gorulen if Suc.son_gorulen.z > 18.4 else global_position, 3.0)
				return
			if _yenile <= 0.0:
				_yenile = 0.3
				git(ege.global_position if _kayip < 1.5 else Suc.son_gorulen, float(Veri.denge["polis_kosma"]))
			if global_position.distance_to(ege.global_position) < float(Veri.denge["yakalama_mesafesi"]) and not Suc.saklaniyor:
				isi = Is.DEVRIYE
				soyle("Yakaladım! Haydi karakola.")
				ege.call("yakalan")


func suca_tepki(id: String, konum: Vector3) -> void:
	super(id, konum)
	if Durum.suphe >= float(Veri.denge["suphe_kovala"]):
		kovala()
