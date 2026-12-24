class_name Guvenlik
extends Kisi
## Devriye gezer, gürültüye bakar, şüphelenince izler, kovalar ve yakalar.

enum Is { DEVRIYE, BAK, IZLE, KOVALA, ARA, OYALAN, GOTUR }

const NOKTALAR := [Vector3(12, 0, 13), Vector3(6, 0, 6.5), Vector3(12, 0, -3.0), Vector3(6, 0, -13), Vector3(-6, 0, -12), Vector3(-12, 0, -2.6), Vector3(-6, 0, 6.5), Vector3(0, 0, 7), Vector3(18.4, 0, -6), Vector3(-18.4, 0, -3)]
var isi := Is.DEVRIYE
var sure := 0.0
var kayip := 0.0
var _sira := 0
var _yenile := 0.0
var goturulen: Musteri


static func olustur(m: Market, konum: Vector3, basla: int) -> Guvenlik:
	var g := Guvenlik.new()
	g.tur = "guvenlik"
	g.calisan = true
	g._sira = basla
	Kisi.dokunun(g, m, "mini-characters/character-male-c", "Güvenlik", konum, 1.06)
	g.gorus_menzili = float(Veri.denge["gorus_menzili"])
	g.add_to_group("guvenlik")
	Olay.gurultu.connect(g._duydu)
	return g


func _duydu(p: Vector3, m: float) -> void:
	if isi in [Is.DEVRIYE, Is.BAK] and global_position.distance_to(p) < m * 1.6:
		bak(p)


func bak(p: Vector3) -> void:
	if isi in [Is.KOVALA, Is.GOTUR]:
		return
	isi = Is.BAK
	sure = 4.0
	git(p, 3.0)


func oyala(p: Vector3, sn: float) -> void:
	isi = Is.OYALAN
	sure = sn
	git(p, 3.0)


func gotur(m_: Musteri) -> void:
	goturulen = m_
	isi = Is.GOTUR
	sure = 14.0


func dusun(dt: float) -> void:
	sure -= dt
	_yenile -= dt
	var ege := Suc.ege
	if ege == null:
		return
	var gordu: bool = not Suc.saklaniyor and Suc.kor_sure <= 0.0 and Suc.kilik_sure <= 0.0 and gorur_mu(ege.global_position, Suc.menzil_carpani())
	if isi not in [Is.KOVALA, Is.GOTUR, Is.OYALAN] and gordu and Durum.suphe >= float(Veri.denge["suphe_kovala"]):
		kovala()
	match isi:
		Is.DEVRIYE:
			if vardi():
				if sure <= 0.0:
					_sira = (_sira + 1) % NOKTALAR.size()
					git(NOKTALAR[_sira], float(Veri.denge["guvenlik_yurume"]))
					sure = randf_range(0.8, 2.5)
			if gordu and Durum.suphe >= float(Veri.denge["suphe_izle"]):
				isi = Is.IZLE
				soyle(Veri.soz("guvenlik_izle"))
				duygu("dots3")
		Is.BAK, Is.ARA:
			if vardi():
				rotation.y += dt * 1.6
				if sure <= 0.0:
					if isi == Is.ARA:
						soyle(Veri.soz("guvenlik_kayip"))
						Durum.suphe_ekle(-20.0)
					isi = Is.DEVRIYE
			elif isi == Is.ARA:
				sure = 3.5
		Is.IZLE:
			if Durum.suphe < 25.0 or not gordu and sure < -5.0:
				isi = Is.DEVRIYE
				sure = 0.0
			elif gordu:
				sure = 0.0
				if global_position.distance_to(ege.global_position) > 4.0:
					if _yenile <= 0.0:
						_yenile = 0.5
						git(ege.global_position, 2.4)
				else:
					dur()
					don(ege.global_position, dt)
		Is.KOVALA:
			hiz = float(Veri.denge["guvenlik_kosma"])
			if ege.global_position.z > 21.0:   # kapının dışı güvenliğin işi değil
				isi = Is.DEVRIYE
				sure = 3.0
				dur()
				soyle("Dışarısı polisin işi! Memur Bey!", 3.5)
				get_tree().call_group("mahalle", "polis_cagir", ege.global_position)
				return
			if gordu:
				kayip = 0.0
			else:
				kayip += dt
			if Suc.saklaniyor and kayip > 0.5 or kayip > float(Veri.denge["kovalama_vazgecme"]):
				isi = Is.ARA
				sure = 3.5
				git(Suc.son_gorulen, 3.4)
				return
			if _yenile <= 0.0:
				_yenile = 0.25
				git(ege.global_position if kayip < 1.5 else Suc.son_gorulen, hiz)
			if global_position.distance_to(ege.global_position) < float(Veri.denge["yakalama_mesafesi"]) and not Suc.saklaniyor:
				isi = Is.DEVRIYE
				soyle(Veri.soz("guvenlik_yakala"))
				ege.call("yakalan")
		Is.OYALAN:
			if vardi() and sure > 0.0:
				rotation.y += dt * 1.2
			if sure <= 0.0:
				isi = Is.DEVRIYE
		Is.GOTUR:
			if not is_instance_valid(goturulen) or sure <= 0.0:
				isi = Is.DEVRIYE
				return
			if global_position.distance_to(goturulen.global_position) < 1.6 and goturulen.isi != Musteri.Is.GOTURULUYOR:
				soyle("Benimle geliyorsun!")
				goturulen.kuyruktan_cik()
				goturulen.isi = Musteri.Is.GOTURULUYOR
				goturulen.soyle("Ben bir şey yapmadım!", 5.0)
				goturulen.git(Vector3(12, 0, 19.5), 2.0)
				git(Vector3(12, 0, 17), 2.0)
				sure = minf(sure, 9.0)
			elif _yenile <= 0.0 and goturulen.isi != Musteri.Is.GOTURULUYOR:
				_yenile = 0.5
				git(goturulen.global_position, 4.0)


func kovala() -> void:
	isi = Is.KOVALA
	kayip = 0.0
	soyle(Veri.soz("guvenlik_kovala"))
	duygu("exclamations", 3.0)
	Ses.cal("telsiz", global_position, 4.0)


func kovaliyor() -> bool:
	return isi == Is.KOVALA


func suca_tepki(id: String, konum: Vector3) -> void:
	super(id, konum)
	if Durum.suphe >= float(Veri.denge["suphe_kovala"]) and isi != Is.GOTUR:
		kovala()
