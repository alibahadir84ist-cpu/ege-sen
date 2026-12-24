class_name SerefKisi
extends RefCounted
## İnsanlara ve kediye yapılan şerefsizlikler.

var s: SerefIsleri


func secenek(h: Node) -> Array[String]:
	var l: Array[String] = []
	if h is KediGovde:
		return ["kedi"]
	if h is Guvenlik:
		return ["rusvet", "taklit", "korkut"]
	if h is Calisan:
		if (h as Calisan).gorev == "mudur":
			return ["iftira", "taklit", "korkut"]
		return ["korkut", "taklit"]
	var m := h as Musteri
	if m.cocuk:
		return ["cocuk", "korkut", "taklit"]
	if m.soru:
		l.append("yanlis_yol")
	if m.isi in [Musteri.Is.BAK, Musteri.Is.UZAN]:
		l.append("son_urun")
	if m.isi == Musteri.Is.SIRADA:
		l.append("banda_sok")
	if m.araba:
		l.append("arabaya_at")
		l.append("araba_kacir")
	if not m.sepeti.is_empty():
		l.append("arakla")
	if not Durum.cep.is_empty():
		l.append("sucu_at")
	l.append_array(["korkut", "soylenti", "liste_degis", "taklit"])
	return l


func yap(id: String, h: Node) -> void:
	var p: Vector3 = (h as Node3D).global_position
	match id:
		"kedi":
			var k := h.get_parent() as Kedi
			k.baliga_cagir()
			Ses.cal("kedi_miyav", p)
			Suc.isle("kedi", p)
			s.de("Kedi balık reyonuna gidiyor. Levrek için üzgünüz.")
		"korkut":
			_korkut(h as Kisi)
		"taklit":
			var k := h as Kisi
			s.ege.hareket_yap(["emote-yes", "emote-no", "interact-left"].pick_random(), 2.0)
			k.don(s.ege.global_position, 1.0)
			k.soyle(["Beni mi taklit ediyorsun?", "Kes şunu!", "Komik mi yani?"].pick_random())
			Suc.isle("taklit", p)
		"rusvet":
			_rusvet(h as Guvenlik)
		"iftira":
			_iftira(h as Calisan)
		"cocuk":
			var m := h as Musteri
			m.isi = Musteri.Is.AGLA
			m.sure = 11.0
			m.dur()
			s.ege.hareket_yap("emote-yes", 1.2)
			Suc.isle("cocuk", p)
			for y: Musteri in s.musteriler(12.0, p):
				if y != m:
					y.soyle(["Şu çocuğu susturun!", "Başım şişti!"].pick_random())
		_:
			_musteri(id, h as Musteri, p)


func _korkut(k: Kisi) -> void:
	var p := k.global_position
	var arkadan := k.ileri().dot((s.ege.global_position - p).normalized()) < 0.25
	Efekt.yazi(s.ege.global_position + Vector3.UP * 2.0, "BÖÖ!", Color("ffd23f"))
	if not arkadan:
		k.soyle("Seni gördüm, korkmadım.")
		return
	Ses.cal("ciglik", p, 3.0, 1.0 if k.boy > 0.8 else 1.35)
	k.duygu("drops")
	k.soyle(Veri.soz("korku"))
	k.oyna("jump")
	k.velocity = Vector3.ZERO
	if k is Musteri and not (k as Musteri).sepeti.is_empty():
		for i in mini((k as Musteri).sepeti.size(), 4):
			Efekt.sac(Veri.urun_mesh((k as Musteri).sepeti[i]), p + Vector3.UP * 1.3, Vector3(randf_range(-2, 2), 3.0, randf_range(-2, 2)))
	k._bekle = 1.4
	Suc.isle("korkut", p)


func _rusvet(g: Guvenlik) -> void:
	var r := int(Veri.denge["rusvet_kurus"])
	if Durum.itibar >= 60:
		g.soyle("Sen mi? Senin gibi efendi çocuk mu? Şaka yapıyorsun!")
		return
	if Durum.para < r:
		g.soyle("Bu ne, bozukluk mu?")
		return
	Durum.para_ekle(-r)
	g.soyle("Ben bir şey görmedim. Hava çok güzel.", 3.5)
	Ses.cal("handleCoins", g.global_position)
	Durum.suphe_ekle(-100.0)
	Durum.tetik = 0
	for x: Guvenlik in s.guvenlikler():
		x.oyala(Vector3(12, 0, -16), 16.0)
	Suc.isle("rusvet", g.global_position)


func _iftira(m: Calisan) -> void:
	var l := s.musteriler().filter(func(x: Musteri) -> bool: return not x.cocuk and x.isi not in [Musteri.Is.KAC, Musteri.Is.GOTURULUYOR])
	if l.is_empty() or s.guvenlikler().is_empty():
		m.soyle("Şikâyet edecek kimse kalmamış.")
		return
	var k: Musteri = l.pick_random()
	m.soyle("%s mi yaptı? Güvenlik!" % k.ad, 3.5)
	(s.guvenlikler()[0] as Guvenlik).gotur(k)
	Durum.suphe_ekle(-25.0)
	Suc.isle("iftira", m.global_position)


func _musteri(id: String, m: Musteri, p: Vector3) -> void:
	match id:
		"yanlis_yol":
			m.soru = false
			m.soyle("Oyuncakların orada mı? Peki, sağ ol.")
			m.isi = Musteri.Is.TOPLAN
			m.sure = 14.0
			m.git(s.market.reyon_merkez["Temizlik ve Oyuncak"] + Vector3(1.6, 0, 0), 1.6)
			Suc.isle("yanlis_yol", p)
		"son_urun":
			var u: Urun = s.market.urunler[m.bakilan_urun]
			if u.alinabilir():
				u.kaybol()
				Efekt.yazi(u.global_position, "KAPTIM!", Color("ffd23f"))
			Ses.cal("maximize_003", p)
			m.soyle("Ben onu alacaktım!")
			m.siradaki()
			Suc.isle("son_urun", p)
		"banda_sok":
			var v: Dictionary = Veri.urunler.pick_random()
			if m.kasa:
				m.kasa.banda_koy(v["id"])
				m.kasa.ilerleme = -4.0
				m.kasa.homurdan()
			m.soyle("%s mı? Ben bunu almadım ki!" % v["ad"], 3.5)
			Suc.isle("banda_sok", p)
		"arabaya_at":
			var ne := "biftek"
			if s.ege.tasinan:
				ne = s.ege.tasinan.id
				s.ege.elden_cikar().kaybol()
			m.sepete_at(ne)
			m.set_meta("surpriz", ne)
			Ses.cal("drop_001", p)
			Efekt.yazi(p + Vector3.UP * 1.4, "+ " + str(Veri.urun(ne)["ad"]), Color("ffd23f"))
			Suc.isle("arabaya_at", p)
		"araba_kacir":
			var a := m.araba
			m.araba = null
			var y := a.global_transform
			m.remove_child(a)
			s.market.add_child(a)
			a.global_transform = y
			var t := a.create_tween()
			t.tween_property(a, "global_position", s.market.yol(p, p + s.ege.onu() * 9.0)[-1], 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			t.tween_interval(40.0)
			t.tween_callback(a.queue_free)
			Ses.cal("creak1", p, 3.0)
			m.arabasiz_kal()
			Suc.isle("araba_kacir", p)
		"arakla":
			var ne: String = m.sepeti[-1]
			if not Durum.cebe_koy(ne):
				s.de("Cep dolu.", Color("ffb3a8"))
				return
			m.sepeti.pop_back()
			Ses.cal("handleSmallLeather2", p)
			s.de("%s sepetinden %s aşırıldı." % [m.ad, Veri.urun(ne)["ad"]], Color("b8f5c4"))
			if m.dalgin <= 0.0 and m.gorur_mu(s.ege.global_position, 1.0):
				m.soyle("Elini çek arabamdan!")
				Durum.suphe_ekle(12.0)
			Suc.isle("arakla", p)
		"sucu_at":
			var c: Dictionary = Durum.cep.pop_back()
			m.sepete_at(c["id"])
			m.suclu = true
			Olay.cep_degisti.emit()
			Durum.suphe_ekle(-35.0)
			Suc.isle("sucu_at", p)
			s.de("%s artık %s üzerinde." % [Veri.urun(c["id"])["ad"], m.ad], Color("b8f5c4"))
			if not s.guvenlikler().is_empty():
				(s.guvenlikler()[0] as Guvenlik).gotur(m)
		"soylenti":
			var r: String = ["Süt ve Kahvaltı", "Fırın", "Temel Gıda", "Temizlik ve Oyuncak"].pick_random()
			var ne: String = {"Süt ve Kahvaltı": "Süt bitiyormuş", "Fırın": "Ekmeğe zam geliyormuş", "Temel Gıda": "Yağ bitmiş diyorlar", "Temizlik ve Oyuncak": "Tuvalet kâğıdı kalmamış"}[r]
			Efekt.yazi(s.ege.global_position + Vector3.UP * 2.0, ne + "!", Color("ffd23f"), 2.4)
			s.hucum((s.market.reyon_merkez[r] as Vector3) + Vector3(2.0, 0, 0), 9.0, ne + "?!")
			Suc.isle("soylenti", p)
		"liste_degis":
			m.listesi = ["lolipop", "lolipop", "lolipop", "lolipop", "lolipop", "lolipop"] as Array[String]
			m.soyle("Altı kutu lolipop mu yazmışım? Yazmışsam vardır bir bildiğim.", 3.8)
			Ses.cal("bookFlip2", p)
			if m.isi in [Musteri.Is.GEZ, Musteri.Is.BAK, Musteri.Is.UZAN]:
				m.siradaki()
			Suc.isle("liste_degis", p)
