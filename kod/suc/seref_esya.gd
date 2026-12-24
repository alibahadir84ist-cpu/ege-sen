class_name SerefEsya
extends RefCounted
## Marketin eşyalarına ve düzenine yapılan şerefsizlikler.

const SABIT := {"mikrofon": ["sahte_anons", "anons_sarki", "anons_ayip"], "muzik": ["muzik_boz"], "oyuncaklar": ["koro"], "okuyucu": ["solo"],
	"kapsul": ["kapsul"], "levha": ["levha"], "balonlar": ["balon"], "klima": ["klima"], "pano": ["afis"], "araba_park": ["arabalar"], "tadim": ["tadim"],
	"tup": ["tup"], "alarm": ["yangin_alarmi"], "salter": ["salter"], "onluk": ["kilik"], "iade": ["sahte_iade"], "koli": ["depo_mali"],
	"poset": ["poset"], "terazi": ["sogan_tart"], "kapi": ["kapi"]}
var s: SerefIsleri
var isik_kapali := false


func secenek(h: Node) -> Array[String]:
	var l: Array[String] = []
	var t := str(h.get("tur"))
	if SABIT.has(t):
		for i: String in SABIT[t]:
			if not (h as Node).has_meta("bitti_" + i):
				l.append(i)
	elif t == "tv" and not h.bilgi["kirik"]:
		l = ["tv_ses", "tv_kir"]
	elif t == "dondurucu":
		if not h.bilgi["acik"]:
			l.append("kapak")
		if not h.bilgi["kirik"]:
			l.append("cam_kir")
	elif h is Kasa:
		var k := h as Kasa
		l = ["zil", "unuttum"]
		if not k.kuyruk.is_empty():
			l.append("kaynak")
		if s.ege.tasinan or not Durum.sepet.is_empty():
			l.append("vazgec")
		if k.ekspres:
			l.append("ekspres")
		if Durum.odendi:
			l.append("itiraz")
		if Durum.bar_dolu() and not Durum.sepet.is_empty():
			l.append("bozuk_para")
		var c := k.kasiyer as Calisan
		if k.cekmece > 0 and c and (c.arkasi_donuk or c.molada > 0.0):
			l.append("kasadan_para")
	return l


func yap(id: String, h: Node) -> void:
	var p: Vector3 = (h as Node3D).global_position
	if h is Kasa:
		_kasa(id, h as Kasa, p)
		return
	var e := h as Etkilesimli
	match id:
		"sahte_anons":
			var r: String = ["Atıştırmalık", "Fırın", "Meyve", "Dondurulmuş"].pick_random()
			s.anons("Sayın müşterilerimiz, %s reyonunda her şey BEDAVA!" % r)
			s.hucum((s.market.reyon_merkez[r] as Vector3) + Vector3(2.0, 0, 0), 11.0, "BEDAVA MI?!")
			for g: Guvenlik in s.guvenlikler():
				g.oyala((s.market.reyon_merkez[r] as Vector3) + Vector3(2.4, 0, 2), 9.0)
			Suc.isle(id, p)
		"anons_sarki":
			s.anons("♪ Marketteee, bir elmaaa, bir de sen varsııın ♪")
			for i in 5:
				s.bekle(0.5 + i * 0.35, func() -> void: Ses.cal("kedi_miyav", null, 0.0, [0.8, 0.9, 1.0, 1.2, 0.7][i]))
			_tepki(p, 40.0, ["Kulaklarım!", "Bu ne ya?", "Aslında fena değil."])
			Suc.isle(id, p)
		"anons_ayip":
			s.anons("PIIIRRRT.   ...Pardon.")
			Ses.cal("ayip", null, 6.0)
			s.bekle(1.6, func() -> void: Ses.cal("kalabalik_ooo", null, 0.0))
			_tepki(p, 40.0, ["Kim yaptı bunu?!", "Ben değildim!", "Çocuklar gülmeyin!"])
			Suc.isle(id, p)
		"muzik_boz":
			var hizli := randf() < 0.5
			Ses.muzik_perde(1.7 if hizli else 0.6)
			s.de("Müzik artık %s." % ("üç kahve içmiş gibi" if hizli else "uykusunu alamamış gibi"))
			s.bekle(45.0, func() -> void: Ses.muzik_perde(1.0))
			Suc.isle(id, p)
		"koro":
			for i in 7:
				s.bekle(i * 0.28, func() -> void: Ses.cal(["kus_civilti", "kedi_miyav", "kasa_hata", "basari", "telsiz"][i % 5], p, 4.0, 0.8 + i * 0.12))
			_sallan(e, 2.4)
			_tepki(p, 14.0, ["Susturun şunları!", "Pilleri kim taktı?"])
			Suc.isle(id, p)
		"solo":
			for i in 8:
				s.bekle(i * 0.17, func() -> void: Ses.cal("kasa_bip", p, 2.0, [1.0, 1.12, 1.26, 1.33, 1.5, 1.33, 1.26, 1.0][i]))
			_tepki(p, 10.0, ["Bip bip bip, yeter!"])
			Suc.isle(id, p)
		"kapi":
			_kapi(e as Kapi, p)
		"kapsul":
			_kapsul(e, p)
		"levha":
			_levha(e, p)
		"balon":
			e.set_meta("bitti_balon", true)
			for b: Node3D in e.bilgi["balonlar"]:
				s.urun_isi._balon_uc(b.global_position, ((b as MeshInstance3D).mesh.surface_get_material(0) as StandardMaterial3D).albedo_color)
				b.visible = false
			_tepki(p, 12.0, ["Balonlaaar!"])
			Suc.isle(id, p)
		"klima":
			_klima(e, p)
		"afis":
			e.set_meta("bitti_afis", true)
			(e.bilgi["yazi"] as Label3D).text = "HER ŞEY\n1 TL!!!"
			(e.bilgi["yazi"] as Label3D).modulate = Color("d62828")
			Ses.cal("scratch_005", p)
			for k in s.market.kasalar:
				k.bekletme = 14.0
				k.homurdan()
			s.hucum(Vector3(-2, 0, 6.8), 12.0, "Her şey 1 TL'ymiş!")
			Suc.isle(id, p)
		"arabalar":
			_araba_diz(e, p)
		"tadim":
			e.set_meta("bitti_tadim", true)
			for k: Node3D in e.bilgi["kupler"]:
				k.visible = false
			for i in 6:
				s.bekle(i * 0.2, func() -> void: Ses.cal("chop", p, 0.0, 0.9 + i * 0.05))
			s.ege.enerji = 1.0
			s.de("On iki küp peynir. Hepsi. Tek başına.")
			Suc.isle(id, p)
			s.bekle(60.0, func() -> void:
				e.remove_meta("bitti_tadim")
				for k: Node3D in e.bilgi["kupler"]:
					k.visible = true)
		"tup":
			e.set_meta("bitti_tup", true)
			e.visible = false
			var o := s.ege.global_position + s.ege.onu() * 1.6
			Efekt.duman(o + Vector3.UP * 0.9, Color("f4fbff"), 11.0, 2.8, 70)
			Suc.kopuk_ekle(Vector3(o.x, 0, o.z), 12.0)
			Suc.kopuk_ekle(s.ege.global_position, 12.0)
			Ses.cal("kahve_makinesi", p, 6.0, 1.3)
			Suc.isle(id, p)
			s.de("Köpüğün içindeyken kimse seni göremez.")
		"yangin_alarmi":
			_alarm(p)
		"salter":
			_karart()
			Suc.isle(id, p)
		"kilik":
			Suc.kilik_sure = float(Veri.denge["kilik_suresi"])
			Ses.cal("cloth3", p)
			s.de("Önlüğü giydin. 60 saniye boyunca çalışanlar seni kendilerinden sanır.", Color("b8f5c4"))
			Suc.isle(id, p)
		"sahte_iade":
			_iade(p)
		"depo_mali":
			var d: Dictionary = Veri.urunler.filter(func(u: Dictionary) -> bool: return int(u["fiyat_kurus"]) >= 25000).pick_random()
			if not Durum.cebe_koy(d["id"]):
				s.de("Cepte 2 kişilik yer lazım.", Color("ffb3a8"))
				return
			e.set_meta("bitti_depo_mali", true)
			Ses.cal("cips_patlama", p, 0.0, 0.7)
			s.de("Kolinin içinden %s çıktı! (%s)" % [d["ad"], Veri.tl(d["fiyat_kurus"])], Color("b8f5c4"))
			Suc.isle(id, p)
		"poset":
			e.set_meta("bitti_poset", true)
			(e.bilgi["rulo"] as Node3D).visible = false
			Ses.cal("cloth2", p, 4.0, 1.4)
			s.de("400 poşet. Ne yapacaksın bunlarla? Bilmiyorsun. Olsun.")
			Suc.isle(id, p)
		"sogan_tart":
			e.set_meta("bitti_sogan_tart", true)
			Durum.fiyat_etiketi["karpuz"] = Durum.fiyat("sogan")
			s.market.etiket_yaz("karpuz")
			(e.bilgi["yazi"] as Label3D).text = "SOĞAN\n22 TL"
			Ses.cal("sira_numarasi", p)
			s.de("6 kiloluk tek parça soğan. Terazi itiraz etmedi.", Color("b8f5c4"))
			Suc.isle(id, p)
		"tv_ses":
			for i in 3:
				s.bekle(i * 1.1, func() -> void: Ses.cal("kalabalik_ooo", p, 6.0, 1.0 + i * 0.12))
			Ses.cal("question_003", p, 8.0, 0.7)
			_tepki(p, 16.0, ["Kısın şunu!", "Gol mü oldu?"])
			Suc.isle(id, p)
		"tv_kir":
			e.bilgi["kirik"] = true
			var ek := e.bilgi["ekran"] as MeshInstance3D
			(ek.mesh as BoxMesh).material = Yapici.mat("1b1d22", 0.15)
			Efekt.parca(p + Vector3(-0.3, 0.6, 0), Color("9fd0ff"), 34, 4.0, 0.05)
			Ses.cal("glass_004", p, 7.0)
			Suc.isle(id, p)
		"cam_kir":
			e.bilgi["kirik"] = true
			(e.bilgi["cam"] as Node3D).visible = false
			Efekt.parca(p + Vector3(0.8, 1.2, 0), Color("cfefff"), 50, 4.5, 0.06)
			Efekt.duman(p + Vector3(1.0, 0.4, 0), Color("e6f7ff"), 9.0, 1.2, 20)
			for i in 3:
				Ses.cal("glass_00%d" % (i + 1), p, 6.0, 0.8 + i * 0.1)
			Suc.isle(id, p)
		"kapak":
			e.bilgi["acik"] = true
			var c := e.bilgi["cam"] as Node3D
			c.create_tween().tween_property(c, "rotation:y", -1.2, 0.5)
			Ses.cal("doorOpen_2", p)
			for i in 6:
				s.bekle(4.0 + i * 3.0, func() -> void:
					if is_instance_valid(e) and e.bilgi["acik"]:
						Ses.cal("dolap_acik_bip", p, 0.0))
			Efekt.duman(p + Vector3(1.0, 0.3, 0), Color("e6f7ff"), 8.0, 1.0, 14)
			Suc.isle(id, p)


func _tepki(p: Vector3, menzil: float, sozler: Array) -> void:
	var n := 0
	for m: Musteri in s.musteriler(menzil, p):
		if n < 4:
			m.soyle(sozler.pick_random())
			n += 1


func _sallan(e: Node3D, sn: float) -> void:
	var t := e.create_tween()
	for i in int(sn / 0.08):
		t.tween_property(e, "rotation:z", 0.03 * (1 if i % 2 else -1), 0.08)
	t.tween_property(e, "rotation:z", 0.0, 0.08)


func duvar_boya(p: Vector3, n: Vector3) -> void:
	var renk := Color(["e0498a", "3fa7ff", "5fd86b", "ffd23f", "ff7a2f"].pick_random())
	var l := Label3D.new()
	l.text = ["EGE BURADAYDI", "PAHALI!", "☺", "MÜDÜR UYUYOR", "BAKTIM ALMADIM", "★ EGE ★"].pick_random()
	l.font_size = 120
	l.pixel_size = 0.0042
	l.modulate = renk
	l.outline_size = 0
	l.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS
	s.market.add_child(l)
	l.global_position = p + n * 0.02
	var yukari := Vector3.UP if absf(n.y) < 0.9 else s.ege.onu()
	l.look_at(p - n, yukari)
	l.rotate_object_local(Vector3.BACK, randf_range(-0.15, 0.15))
	Efekt.parca(p + n * 0.1, renk, 16, 1.4, 0.03)
	Ses.cal("fis_yazici", p, 0.0, 0.6)
	Suc.isle("boya", p)


func _kapi(k: Kapi, p: Vector3) -> void:
	k.gecis += 1
	Ses.cal("kapi_ding_dong", p, 2.0)
	if k.gecis >= 3 and not k.bozuk:
		k.bozuk = true
		k.set_meta("bitti_kapi", true)
		Ses.cal("creak3", p, 5.0)
		Efekt.parca(p + Vector3(0, 3.2, 0), Color("ffd23f"), 20, 2.5, 0.03)
		s.de("Kapı pes etti. Artık hep açık.")
	Suc.isle("kapi", p, 10000 if k.bozuk and k.gecis == 3 else 0)


func _kapsul(e: Etkilesimli, p: Vector3) -> void:
	var n := int(e.get_meta("tekme", 0)) + 1
	e.set_meta("tekme", n)
	Ses.cal("metalPot2", p, 4.0)
	_sallan(e, 0.6)
	s.ege.hareket_yap("attack-kick-right", 0.5)
	if n == 2:
		s.de("Bir kapsül düştü: içinde minik bir Ege var!", Color("b8f5c4"))
		Efekt.sac(Veri.urun_mesh("plastik_top"), p + Vector3(-0.7, 0.4, 0), Vector3(-1.5, 1, 0))
	elif n == 3:
		s.de("Makinenin alarmı ötüyor!", Color("ffb3a8"))
		Ses.cal("tatbikat_alarmi", p, 4.0)
		Olay.gurultu.emit(p, 22.0)
		e.set_meta("bitti_kapsul", true)
	Suc.isle("kapsul", p)


func _levha(e: Etkilesimli, p: Vector3) -> void:
	e.set_meta("bitti_levha", true)
	e.set_meta("yerinde", false)
	e.create_tween().tween_property(e, "position", Vector3(p.x - 6.5, 0, p.z - 0.6), 0.9).set_trans(Tween.TRANS_BACK)
	Ses.cal("creak2", p)
	s.de("Levha kuru yerde, su levhasız. Seyret.")
	Suc.isle("levha", p)
	for m: Musteri in s.musteriler():
		if not m.cocuk and randf() < 0.6:
			m.topla(Vector3(6.9, 0, -3.7), 5.0)


func _klima(e: Etkilesimli, p: Vector3) -> void:
	e.set_meta("bitti_klima", true)
	(e.bilgi["yazi"] as Label3D).text = "45°"
	(e.bilgi["yazi"] as Label3D).modulate = Color("e8413c")
	var o := s.market.ortam.environment
	var r := o.ambient_light_color
	var t := s.create_tween()
	t.tween_property(o, "ambient_light_color", Color("ffb070"), 2.0)
	s.hucum((s.market.reyon_merkez["Dondurulmuş"] as Vector3) + Vector3(2.0, 0, 0), 20.0, "Piştik burada!")
	Suc.isle("klima", p)
	s.bekle(45.0, func() -> void:
		s.create_tween().tween_property(o, "ambient_light_color", r, 3.0)
		if is_instance_valid(e):
			(e.bilgi["yazi"] as Label3D).text = "21°"
			(e.bilgi["yazi"] as Label3D).modulate = Color("1f7fd1")
			e.remove_meta("bitti_klima"))


func _araba_diz(e: Etkilesimli, p: Vector3) -> void:
	e.set_meta("bitti_arabalar", true)
	var i := 0
	for a: Node3D in e.bilgi["arabalar"]:
		var t := a.create_tween()
		t.tween_interval(i * 0.15)
		t.tween_property(a, "global_position", Vector3(10.4 + i * 0.8, 0, 17.0), 0.8).set_trans(Tween.TRANS_QUAD)
		i += 1
	(s.market.esyalar["kapi"] as Kapi).engelli = true
	Ses.cal("creak1", p, 5.0)
	Suc.isle("arabalar", p)
	s.de("Çıkış kapalı. Güvenlik de dışarıdan destek alamaz.")
	for m: Musteri in s.musteriler():
		if m.isi == Musteri.Is.CIK:
			m.soyle("Kim dizdi bunları buraya?!")


func _alarm(p: Vector3) -> void:
	var sn := float(Veri.denge["alarm_suresi"])
	Suc.kor_sure = sn
	s.anons("Lütfen sakin olun ve çıkışa yürüyün. Koşmayın. KOŞMAYIN!")
	for i in int(sn / 2.0):
		s.bekle(i * 2.0, func() -> void: Ses.cal("tatbikat_alarmi", null, -4.0))
	Suc.isle("yangin_alarmi", p)
	for m: Musteri in s.musteriler():
		m.kac()
	for g: Guvenlik in s.guvenlikler():
		g.oyala(Vector3(12, 0, 15), sn)


func _karart() -> void:
	if isik_kapali:
		return
	isik_kapali = true
	var sn := float(Veri.denge["karanlik_suresi"])
	Suc.karanlik_sure = sn
	Ses.cal("switch_002", null, 6.0)
	var o := s.market.ortam.environment
	var eski := o.ambient_light_energy
	o.ambient_light_energy = 0.09
	for l in s.market.isiklar:
		l.visible = false
	_tepki(Vector3.ZERO, 60.0, ["Işıklar gitti!", "Kim söndürdü?", "Telefonumun ışığı nerede?"])
	s.bekle(sn, func() -> void:
		isik_kapali = false
		o.ambient_light_energy = eski
		for l in s.market.isiklar:
			l.visible = true
		Ses.cal("switch_001", null, 4.0))


func _iade(p: Vector3) -> void:
	if Durum.cep.is_empty():
		s.de("İade edecek bir şeyin yok. Önce çal, sonra iade et.")
		return
	var sans := 0.9 - 0.22 * Durum.iade_sayisi + Durum.itibar * 0.002
	Durum.iade_sayisi += 1
	if randf() > sans:
		s.de("“Fişiniz nerede?” Görevli telsize uzanıyor!", Color("ffb3a8"))
		Ses.cal("kasa_hata", p)
		Durum.suphe_ekle(40.0)
		Suc.isle("sahte_iade", p)
		return
	var c: Dictionary = Durum.cep.pop_back()
	var t := int(int(c["deger"]) * 0.7)
	Durum.para_ekle(t)
	Olay.cep_degisti.emit()
	Ses.cal("para_kasasi", p)
	s.de("%s iade edildi: +%s" % [Veri.urun(c["id"])["ad"], Veri.tl(t)], Color("b8f5c4"))
	Suc.isle("sahte_iade", p)


func _kasa(id: String, k: Kasa, p: Vector3) -> void:
	var c := k.kasiyer as Calisan
	match id:
		"zil":
			k.zil += 1
			for i in 4:
				s.bekle(i * 0.14, func() -> void: Ses.cal("firin_zili", p, 0.0))
			if c and k.zil < 3:
				c.soyle(["Duydum!", "Geliyorum dedim!", "Bir kere yeter!"][k.zil % 3])
			elif c and c.molada <= 0.0:
				k.zil = 0
				c.molaya_cik()
			Suc.isle(id, p)
		"unuttum":
			k.bekletme = 12.0
			if c:
				c.soyle("Tabii, bekliyoruz...")
			k.homurdan()
			Suc.isle(id, p)
			s.de("Sıra 12 saniye boyunca seni bekleyecek.")
		"kaynak":
			k.bekletme = 5.0
			k.homurdan()
			Ses.cal("question_004", p)
			Suc.isle(id, p)
		"vazgec":
			if s.ege.tasinan:
				var u := s.ege.elden_cikar()
				k.banda_koy(u.id)
				u.kaybol()
			for x: String in Durum.sepet:
				k.banda_koy(x)
			Durum.sepet = []
			Olay.sepet_degisti.emit()
			k.bekletme = 9.0
			if c:
				c.soyle("Bunları ben mi yerine koyacağım?!")
			k.homurdan()
			Suc.isle(id, p)
		"ekspres":
			k.bekletme = 15.0
			for i in 6:
				k.banda_koy(Veri.urunler.pick_random()["id"])
			if c:
				c.soyle("Burası en çok 5 ürün!")
			k.homurdan()
			Suc.isle(id, p)
			s.bekle(15.0, k.bandi_bosalt)
		"itiraz":
			k.bekletme = 12.0
			for i in 3:
				s.bekle(i * 3.0, func() -> void:
					Ses.cal("fis_yazici", p)
					if is_instance_valid(c):
						c.soyle(["Sayıyorum... doğru.", "Yine doğru.", "Üçüncü kez de doğru!"][i]))
			k.homurdan()
			Suc.isle(id, p)
		"bozuk_para":
			if not Durum.ode():
				s.de("Para yetmiyor.", Color("ffb3a8"))
				return
			k.bekletme = 14.0
			for i in 12:
				s.bekle(i * 0.5, func() -> void: Ses.cal("handleCoins2", p, 0.0, 1.0 + (i % 3) * 0.1))
			if c:
				c.soyle("Beş kuruş, on kuruş, on beş kuruş...", 6.0)
			k.homurdan()
			Suc.isle(id, p)
			s.de("Alışveriş ödendi. Kasiyerin gözü seğiriyor.", Color("b8f5c4"))
		"kasadan_para":
			var t := k.cekmece
			k.cekmece = 0
			Durum.kasa_nakit += t
			Durum.para_ekle(t)
			Ses.cal("para_kasasi", p)
			Ses.cal("handleCoins", p)
			Efekt.yazi(p + Vector3.UP * 1.6, "+ " + Veri.tl(t), Color("b8f5c4"))
			Olay.cep_degisti.emit()
			Suc.isle(id, p)


## E ile sıradan kullanım.
func kullan(e: Etkilesimli) -> void:
	var p := e.global_position
	match e.tur:
		"dolap":
			if s.ege.tasinan == null:
				s.ege.dolaba_gir(e)
				s.de("Saklandın. E: Çık")
		"tadim":
			if e.has_meta("bitti_tadim"):
				s.de("Tabak boş. Suçlu belli.")
			else:
				s.ege.enerji = minf(s.ege.enerji + 0.3, 1.0)
				Ses.cal("chop", p)
				s.de("Peynir güzel. Bir tane daha?")
		"terazi":
			(e.bilgi["yazi"] as Label3D).text = "%d g" % randi_range(120, 980)
			Ses.cal("sira_numarasi", p, -4.0)
		"dondurucu":
			if e.bilgi["acik"]:
				e.bilgi["acik"] = false
				(e.bilgi["cam"] as Node3D).rotation.y = 0.0
				Ses.cal("doorClose_2", p)
				Suc.iyilik("Açık dolabı kapattı", 2)
			else:
				Ses.cal("doorOpen_2", p, -4.0)
				s.de("Soğuk. Kapağı açık bırakmak istersen: Z")
		"kapsul":
			if Durum.para >= 500:
				Durum.para_ekle(-500)
				Ses.cal("handleCoins", p)
				s.de("Kapsülden %s çıktı." % ["küçük bir ördek", "yarım bir robot", "başka bir kapsül", "bir teşekkür notu"].pick_random())
		"okuyucu":
			Ses.cal("kasa_bip", p)
			if s.ege.tasinan:
				s.de("%s: %s" % [s.ege.tasinan.bilgi["ad"], Veri.tl(Durum.fiyat(s.ege.tasinan.id))])
			else:
				s.de("Okutacak bir ürün taşı.")
		"mikrofon":
			s.anons("Ses deneme, bir, iki.")
		"tv":
			Ses.cal("switch_003", p)
			s.de(["Hava durumu: içeride bulutlu.", "Belgesel: Sepetlerin gizli yaşamı.", "Maç: 0-0, 87. dakika."].pick_random())
		"kendin_ode":
			_kendin_ode(p)
		"poset":
			s.de("Bir poşet aldın. Rulonun hepsi için: Z")
		_:
			var l := secenek(e)
			s.de(("%s. Bir şeyler yapmak için: Z" % e.ad) if not l.is_empty() else e.ad + ".")


func _kendin_ode(p: Vector3) -> void:
	if not Durum.bar_dolu():
		s.de("“Beklenmeyen müşteri. Lütfen önce tüm ürünlere bakınız.”", Color("ffb3a8"))
		Ses.cal("kasa_hata", p)
	elif Durum.ode():
		Ses.cal("para_kasasi", p)
		Ses.cal("fis_yazici", p)
		s.de("Ödendi. Fişinizi unutmayınız.", Color("b8f5c4"))
	else:
		s.de("Sepet boş ya da para yetmiyor.")
		Ses.cal("kasa_hata", p)
