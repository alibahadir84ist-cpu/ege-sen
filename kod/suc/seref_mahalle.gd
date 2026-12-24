class_name SerefMahalle
extends RefCounted
## Mahallede, Emre Bayhan'ın fırınında ve Doom'un kalesinde yapılan şerefsizlikler.

const SABIT := {"zil": ["zil_kac"], "posta": ["posta"], "cuce": ["cuce"], "camasir": ["camasir"], "cop": ["cop_devir"], "hortum": ["hortum"], "cim": ["cim_yazi"], "pencere": ["yumurta"],
	"araba": ["araba_alarm", "egzoz", "lastik", "beni_yika", "sahte_ceza"], "polis_arabasi": ["siren"], "trafik": ["trafik_isik"], "koni": ["koni"], "yon": ["tabela_cevir"], "cesme": ["cesme_kopuk", "cesme_para"],
	"guvercin": ["guvercin"], "salincak": ["salincak"], "heykel": ["heykel"], "top": ["top_cati"], "tavla": ["tavla"], "cay": ["cay_tuz"], "durak": ["durak_yalan", "ipli_para"], "simit_araba": ["simit_asir"],
	"telefon": ["pizza"], "ilan": ["su_kesinti"], "kediler": ["kedi_ordusu"],
	"simit_tezgah": ["simit_cal", "simit_isir"], "hamur": ["hamur_maya"], "ocak": ["firin_kis"], "tuz": ["tuz_seker"], "un_cuval": ["un_bombasi"], "susam": ["susam"], "oklava": ["oklava"], "borek": ["borek_devir"],
	"firin_tabela": ["firin_tabela"], "veresiye": ["veresiye"], "pasta": ["pasta"], "kapali": ["kapali"],
	"kale_zil": ["kale_zil"], "portre": ["doom_biyik"], "pelerin": ["doom_pelerin"], "maske": ["doom_maske"], "kurabiye": ["doom_kurabiye"], "bayrak": ["bayrak"], "mancinik": ["mancinik"], "dugme": ["kirmizi_dugme"],
	"hazine": ["hazine"], "doom_heykel": ["doom_heykel"], "gunluk": ["doom_gunluk"], "kazan": ["kazan"]}
const CUCE_YERLERI := [[Vector3(30, 1.95, 57), "çeşmenin tepesinde"], [Vector3(23, 2.72, 20.7), "durağın çatısında"], [Vector3(-19.9, 1.13, 47.1), "Emre'nin tezgâhında"], [Vector3(9.4, 0, 19.4), "marketin kapısında"], [Vector3(-31.5, 0, 72.2), "evinde, ama değişmiş biri olarak"]]
var s: SerefIsleri
var _cuce := 0


func mh() -> Mahalle:
	return s.mahalle


# --- seçenekler

func secenek(h: Node) -> Array[String]:
	var l: Array[String] = []
	if h is Kisi:
		return kisi_secenek(h as Kisi)
	var t := str(h.get("tur"))
	for i: String in SABIT.get(t, []):
		if not h.has_meta("bitti_" + i):
			l.append(i)
	match t:
		"bank":
			if h.bilgi["yazi"] and (h.bilgi["yazi"] as Node3D).visible:
				l.append("bank_boya")
		"scooter":
			if h.visible:
				l.append("scooter")
		"firin_kasa":
			if mh().emre.arkasi_donuk and not h.has_meta("bitti_firin_kasa"):
				l.append("firin_kasa")
		"taht":
			if not mh().doom.uyuyor():
				l.append("taht_otur")
				if not h.has_meta("bitti_taht_yastik"):
					l.append("taht_yastik")
	return l


func kisi_secenek(k: Kisi) -> Array[String]:
	var l: Array[String] = []
	if k is Doombot:
		if (k as Doombot).dans <= 0.0:
			l.append("doombot_ayar")
		return l
	if k is Doom:
		return l
	if k is Emre and not k.has_meta("bitti_emre_sapka"):
		l.append("emre_sapka")
	if k is Polis and (k as Polis).sapka.visible:
		l.append("polis_sapka")
	if k is Mahalleli and (k as Mahalleli).rol.is_empty() and (k as Mahalleli).isi != Mahalleli.Is.EVDEN:
		l.append("yanlis_adres")
	l.append_array(["korkut", "taklit"])
	return l


# --- yardımcılar

func _bitti(e: Node, id: String, sure := 0.0, geri := Callable()) -> void:
	e.set_meta("bitti_" + id, true)
	if sure > 0.0:
		var t := e.create_tween()
		t.tween_interval(sure)
		t.tween_callback(func() -> void:
			e.remove_meta("bitti_" + id)
			if geri.is_valid():
				geri.call())


func _tepki(p: Vector3, menzil: float, sozler: Array) -> void:
	for m: Kisi in mh().mahalleliler(menzil, p):
		m.don(p, 1.0)
		m.soyle(sozler.pick_random())


## En yakın n mahalleliyi bir yere koşturur.
func _hucum(p: Vector3, n: int, sn: float, sozler: Array) -> Array:
	var l := mh().mahalleliler().filter(func(m: Mahalleli) -> bool: return m.rol.is_empty() and m.isi in [Mahalleli.Is.GEZ, Mahalleli.Is.DUR])
	l.sort_custom(func(a: Kisi, b: Kisi) -> bool: return a.global_position.distance_squared_to(p) < b.global_position.distance_squared_to(p))
	l = l.slice(0, n)
	for i in l.size():
		(l[i] as Mahalleli).topla(p, sn, sozler[i % sozler.size()] if i < 3 else "")
	return l


func _rol(r: String) -> Array:
	return s.get_tree().get_nodes_in_group("rol_" + r)


func _ev_sahibi(kapi: Vector3, kus: String) -> void:
	var m := mh()
	s.bekle(2.0, func() -> void:
		var k := Mahalleli.olustur(m, randi() % Mahalleli.KISILER.size(), kapi)
		k.isi = Mahalleli.Is.EVDEN
		k.sure = 7.0
		k.don(s.ege.global_position, 1.0, 60.0)
		Ses.cal("doorOpen_1", kapi)
		if s.ege.global_position.distance_to(kapi) < 9.0 and not Suc.saklaniyor and k.gorur_mu(s.ege.global_position, 1.2):
			k.soyle("YAKALADIM SENİ! Annene söyleyeceğim!", 3.5)
			k.terlik_at()
			Durum.suphe_ekle(30.0)
			Durum.ofke_ekle(5.0)
		else:
			k.soyle(kus, 3.5))


func _kutu(ata: Node3D, boy: Vector3, konum: Vector3, mat: Material, donus := Basis.IDENTITY) -> MeshInstance3D:
	return EsyaKurucu._kutu(ata, boy, konum, mat, donus)


func _yaz(ata: Node3D, t: String, p: Vector3, aci: Vector3, boy: int, renk: Color, piksel := 0.004) -> Label3D:
	var l := Yapici.etiket(ata, t, p, aci, boy, renk, piksel, 0)
	l.double_sided = true
	l.visibility_range_end = 60.0
	return l


func _doy(t: String) -> void:
	s.ege.enerji = 1.0
	Ses.cal("chop", s.ege.global_position)
	s.de(t, Color("b8f5c4"))


# --- yapılanlar

func yap(id: String, h: Node) -> void:
	var p: Vector3 = (h as Node3D).global_position
	match str(Veri.seref_haritasi[id].get("yer", "")):
		"mahalle":
			_mahalle(id, h, p)
		"firin":
			_firin(id, h, p)
		"kale":
			_kale(id, h, p)
		_:
			s.kisi_isi.yap(id, h)


func _mahalle(id: String, h: Node, p: Vector3) -> void:
	var e := h as Etkilesimli
	match id:
		"zil_kac":
			Ses.cal("kapi_ding_dong", p, 6.0)
			_bitti(e, id, 14.0)
			_ev_sahibi(e.bilgi["kapi"], ["Kim o? ...Kimse yok. Kapı mı çaldı ben mi yaşlandım?", "Yine o veletler!", "Kargo? Kargooo?"].pick_random())
			s.de("KAÇ!", Color("ffd23f"))
		"posta":
			_bitti(e, id, 60.0)
			(e.bilgi["bayrak"] as Node3D).rotation.x = PI / 2
			Ses.cal("cloth2", p, 4.0)
			for i in 7:
				Efekt.sac(_kagit(), p + Vector3.UP * 1.2, Vector3(randf_range(-2, 2), 2.5, randf_range(-2, 2)), 14.0)
			_hucum(p, 2, 9.0, ["Bu elektrik faturası senin!", "Sen niye bana aşk mektubu yazdın Kadir?!"])
		"cuce":
			var y: Array = CUCE_YERLERI[_cuce % CUCE_YERLERI.size()]
			_cuce += 1
			Efekt.duman(p + Vector3.UP * 0.5, Color("ffffff"), 0.8, 0.5, 14)
			e.global_position = y[0]
			e.reset_physics_interpolation()
			Ses.cal("drop_002", p)
			s.de("Cüce artık %s." % y[1], Color("b8f5c4"))
		"camasir":
			_bitti(e, id, 90.0)
			for b: MeshInstance3D in e.bilgi["bez"]:
				(b.mesh as BoxMesh).material = Doku.duz("ff9ecb", 0.95)
			Efekt.parca(p + Vector3.UP * 1.5, Color("ff9ecb"), 30, 3.0)
			Ses.cal("cloth3", p, 4.0)
			_tepki(p, 16.0, ["Beyaz gömleklerim!", "Pembe de yakışır aslında."])
		"cop_devir":
			var g: Node3D = e.bilgi["govde"]
			e.set_meta("bitti_cop_devir", true)
			e.metin = "Çöpü topla (iyilik)"
			g.create_tween().tween_property(g, "rotation:x", PI * 0.48, 0.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			for i in 7:
				Efekt.sac(Veri.urun_mesh(["muz", "elma", "koy_ekmegi", "sut"][i % 4]), p + Vector3(0, 0.9, 0.5), Vector3(randf_range(-1.5, 1.5), 1.5, randf_range(0.5, 2.5)), 25.0)
			Efekt.leke(p + Vector3(0, 0, 0.9), Color("7a6a3a"), 1.0)
			Ses.cal("metalPot1", p, 4.0)
			s.bekle(1.2, func() -> void: Ses.cal("kedi_miyav", p, 2.0))
		"hortum":
			_bitti(e, id, 50.0)
			var f := _fiskiye(e, Vector3(0, 0.8, 0), Color(0.5, 0.8, 1.0, 0.7), 4.0)
			Ses.cal("g_su_2", p, 6.0)
			for i in 5:
				s.bekle(i * 0.9, func() -> void: Efekt.leke(p + Vector3(randf_range(-2.5, 2.5), 0, randf_range(-3.5, -1.0)), Color(0.45, 0.65, 0.85, 0.6), 1.3, true))
			s.bekle(40.0, f.queue_free)
			_tepki(p, 14.0, ["Suyu kim açtı?!", "Bahçe değil havuz bu!"])
		"cim_yazi":
			_bitti(e, id)
			Ses.cal("buzdolabi_ugultu", p, 14.0, 2.2)
			var l := _yaz(mh(), str(Veri.denge["karakter_adi"]).get_slice(" ", 0).to_upper() + "\nBURADAYDI", Vector3(42, 0.02, 91.9), Vector3(-90, 180, 0), 200, Color("4f7a2c"), 0.0072)
			l.modulate.a = 0.0
			l.create_tween().tween_property(l, "modulate:a", 1.0, 2.0)
			var t := e.create_tween()
			for x: float in [38.5, 45.4, 38.8, 45.4]:
				t.tween_property(e, "position:x", x, 0.5)
			Efekt.parca(p + Vector3.UP * 0.4, Color("7fb04a"), 60, 5.0, 0.05, 1.6)
		"yumurta":
			_bitti(e, id, 40.0)
			for i in 4:
				var y := _kutu(e, Vector3(0.3, 0.34, 0.03), Vector3(randf_range(-0.5, 0.5), randf_range(0.3, 1.0), 0.09 if p.z < 80.0 else -0.09), Doku.duz(["ffd23f", "fffbe8"][i % 2], 0.3))
				y.create_tween().tween_property(y, "position:y", y.position.y - 0.25, 6.0)
				s.bekle(38.0, y.queue_free)
				s.bekle(i * 0.18, func() -> void: Ses.cal("drop_002", p, 4.0, 1.2))
			_ev_sahibi(Vector3(p.x - 2.4, 0, 71.6 if p.z < 80.0 else 92.8), "Menemen mi yağıyor?!")
		"araba_alarm":
			_bitti(e, id, 25.0)
			for i in 14:
				s.bekle(i * 0.6, func() -> void:
					Ses.cal("dolap_acik_bip", p, 8.0, 0.8 if i % 2 else 1.1)
					Efekt.parca(p + Vector3(2.1 if i % 2 else -2.1, 0.8, 0), Color("ffb02e"), 5, 1.5, 0.08, 0.4))
			_sars(e.bilgi["govde"])
			_tepki(p, 22.0, ["Kimin arabası bu?!", "Susturun şunu!", "Benimki değil, benimki daha kötü ötüyor."])
		"egzoz":
			_bitti(e, id, 60.0)
			Ses.cal("drop_002", p)
			s.bekle(1.6, func() -> void:
				Ses.cal("balon_pat", p, 10.0, 0.5)
				Efekt.duman(p + Vector3(-2.4, 0.6, 0), Color("2b2e36"), 3.0, 1.0, 26)
				Efekt.sac(Veri.urun_mesh("sogan"), p + Vector3(-2.3, 0.7, 0), Vector3(-7, 4, 0))
				Efekt.yazi(p + Vector3.UP * 2.4, "PAAAT!", Color("ffd23f"))
				_sars(e.bilgi["govde"]))
		"lastik":
			_bitti(e, id, 120.0, func() -> void: (e.bilgi["govde"] as Node3D).rotation.x = 0.0)
			Ses.cal("cloth4", p, 8.0, 0.5)
			var g: Node3D = e.bilgi["govde"]
			g.create_tween().tween_property(g, "rotation:x", 0.085, 1.8)
			Efekt.yazi(p + Vector3.UP * 1.9, "fısssss", Color("bfe9ff"), 2.0)
		"beni_yika":
			_bitti(e, id)
			_yaz(e, "BENİ YIKA", Vector3(0.25, 1.32, 1.12), Vector3.ZERO, 64, Color("f4f1e6"), 0.004)
			_yaz(e, "BENİ YIKA", Vector3(-0.25, 1.32, -1.12), Vector3(0, 180, 0), 64, Color("f4f1e6"), 0.004)
			Ses.cal("scratch_001", p)
		"sahte_ceza":
			_bitti(e, id, 90.0)
			_kutu(e, Vector3(0.05, 0.3, 0.4), Vector3(1.0, 1.25, 0), Doku.duz("fffbe0", 0.9), Basis(Vector3.BACK, 0.7))
			Ses.cal("fis_yazici", p)
			_hucum(p + Vector3(0, 0, -2.4 if p.z > 82.0 else 2.4), 1, 9.0, ["CEZA MI?! “Fazla güzel park etmekten” 900 TL mi?!"])
		"trafik_isik":
			_bitti(e, id, 45.0)
			mh().trafik.bozuk = 35.0
			Efekt.parca(p + Vector3.UP * 1.2, Color("ffe27a"), 40, 4.0, 0.04, 0.6)
			Ses.cal("kasa_hata", p, 8.0)
			_tepki(p, 26.0, ["Hem yeşil hem kırmızı!", "Trafik felç!"])
		"koni":
			_koni(e, p)
		"tabela_cevir":
			_bitti(e, id, 80.0, func() -> void: (e.bilgi["ok"] as Node3D).rotation.y = 0.0)
			var o: Node3D = e.bilgi["ok"]
			o.create_tween().tween_property(o, "rotation:y", PI, 0.7).set_trans(Tween.TRANS_BACK)
			Ses.cal("creak1", p, 4.0)
			for m: Mahalleli in _hucum(p, 2, 0.0, ["Kütüphane bu taraftaymış.", "Aa, yol değişmiş."]):
				m.isi = Mahalleli.Is.ADRES
				m.git(Vector3(0, 0, 157), 2.6)
		"cesme_kopuk":
			_kopuk(e, p)
		"cesme_para":
			_bitti(e, id, 120.0, func() -> void:
				for x: Node3D in e.bilgi["paralar"]:
					x.visible = true)
			for x: Node3D in e.bilgi["paralar"]:
				x.visible = false
			Durum.para_ekle(4500)
			Ses.cal("handleCoins", p, 4.0)
			s.de("45 TL dilek topladın. 45 kişinin dileği artık tutmayacak.", Color("b8f5c4"))
		"guvercin":
			_guvercin(e, p)
		"bank_boya":
			(e.bilgi["yazi"] as Node3D).visible = false
			Ses.cal("cloth2", p)
			for m: Mahalleli in _hucum(p + Vector3(0, 0, 1.2), 2, 9.0, ["Oh, biraz oturayım."]):
				s.bekle(6.0, func() -> void:
					if is_instance_valid(m):
						m.soyle("PANTOLONUM ÇİZGİLİ OLDU!", 3.5)
						m.duygu("faceAngry"))
			s.bekle(70.0, func() -> void: (e.bilgi["yazi"] as Node3D).visible = true)
		"salincak":
			_bitti(e, id, 20.0)
			s.ege.hareket_yap("sit", 3.5)
			s.ege.enerji = 1.0
			for c: Mahalleli in _rol("cocuk"):
				c.soyle("SIRA BENDEYDİ! ANNEEEE!", 4.0)
				c.duygu("faceSad", 4.0)
				Ses.cal("kedi_miyav", c.global_position, 5.0, 1.7)
			s.de("Uuuu! Salıncak senin. Vicdanın da sallanıyor.")
		"heykel":
			_bitti(e, id, 150.0)
			var kn := e.model("city-roads/construction-cone", 11.0, 20, Vector3(0, 3.42, 0))
			Ses.cal("drop_004", p, 4.0)
			s.bekle(148.0, kn.queue_free)
			_tepki(p, 18.0, ["Kurucumuza saygısızlık!", "Aslında daha uzun göründü."])
		"top_cati":
			_bitti(e, id, 60.0, func() -> void: e.position = Vector3(45.5, 0, 51.6))
			Ses.cal("top_sekme", p, 6.0)
			var t := e.create_tween()
			t.tween_property(e, "position", Vector3(55, 17, 47), 0.7).set_ease(Tween.EASE_OUT)
			t.tween_property(e, "position", Vector3(60, 9.2, 44), 0.6).set_ease(Tween.EASE_IN)
			for c: Mahalleli in _rol("top"):
				c.soyle(["TOPUMUZ!", "Abi yaa!", "Onu sen alacaksın oradan!"].pick_random(), 3.5)
				c.duygu("faceSad", 3.0)
		"tavla":
			_bitti(e, id, 60.0, func() -> void:
				for x: Node3D in e.bilgi["tas"]:
					x.visible = true)
			for x: Node3D in e.bilgi["tas"]:
				x.visible = false
				Efekt.sac((x as MeshInstance3D).mesh, x.global_position, Vector3(randf_range(-2, 2), 3, randf_range(-2, 2)))
			Ses.cal("g_tahta_3", p, 6.0)
			for a: Mahalleli in _rol("tavla"):
				a.oyna("emote-no")
				a.soyle(["MARS OLUYORDUM!", "Zaten hile yapıyordun!", "Otuz yıllık seri bozuldu!"].pick_random(), 4.0)
				a.duygu("anger", 4.0)
		"cay_tuz":
			_bitti(e, id, 60.0)
			Ses.cal("g_tabak_1", p)
			s.bekle(2.0, func() -> void:
				for a: Mahalleli in _rol("tavla"):
					Efekt.parca(a.global_position + Vector3.UP * 1.3 + a.ileri() * 0.4, Color("a8552a"), 24, 4.0, 0.05, 0.7)
					a.soyle(["PÜFFF! Tuzlu bu!", "Çayın tansiyonu çıkmış!"].pick_random(), 3.5))
		"durak_yalan":
			_bitti(e, id, 50.0)
			s.ege.hareket_yap("interact-right", 1.0)
			for y: Mahalleli in _rol("durak"):
				y.soyle(["İptal mi?! Mülakatım vardı!", "Yürüyerek mi gideceğim?!"].pick_random(), 3.5)
				y.isi = Mahalleli.Is.TOPLAN
				y.sure = 25.0
				y.git(Vector3(62, 0, 21), 4.0)
		"ipli_para":
			_ipli_para(e, p)
		"scooter":
			s.ege.bin(e)
			Ses.cal("dolap_acik_bip", p, 4.0, 1.4)
			s.de("Scooter kiralanmadı, ama sürülüyor. E: in", Color("ffd23f"))
		"simit_asir":
			_bitti(e, id, 15.0)
			(e.bilgi["simit"][0] as Node3D).visible = false
			s.bekle(14.0, func() -> void: (e.bilgi["simit"][0] as Node3D).visible = true)
			_doy("Bir simit eksildi. Bir Ege arttı.")
		"pizza":
			_pizza(e, p)
		"polis_sapka":
			var k := h as Polis
			var arkadan := k.ileri().dot((s.ege.global_position - p).normalized()) < 0.3
			k.sapka.visible = false
			Ses.cal("cloth1", p, 4.0)
			k.duygu("alert", 3.0)
			if arkadan:
				k.soyle("Kafam... üşüdü? ŞAPKAM NEREDE?!", 3.5)
				k._bekle = 3.0
			else:
				k.soyle("Şapkamı geri ver!", 3.0)
				Durum.suphe_ekle(40.0)
			s.bekle(75.0, func() -> void:
				if is_instance_valid(k):
					k.sapka.visible = true)
		"siren":
			_siren(e, p)
		"yanlis_adres":
			var m := h as Mahalleli
			m.soyle("Dağdan düz, demir kapıdan sağa... Allah razı olsun evladım!", 3.5)
			m.isi = Mahalleli.Is.ADRES
			m.sure = 0.0
			m.git(Vector3(0, 0, 157), 2.4)
		"su_kesinti":
			_bitti(e, id, 90.0, func() -> void: (e.bilgi["yazi"] as Label3D).text = "KAYIP KEDİ: PAŞA\nGri, asil, huysuz.\nBulana 100 TL")
			(e.bilgi["yazi"] as Label3D).text = "SULAR 3 GÜN\nKESİK OLACAKTIR\n(gerçekten)"
			Ses.cal("scratch_005", p)
			_hucum(Vector3(30, 0, 51.5), 6, 14.0, ["KOVA GETİRİN!", "Çeşmeden dolduralım!", "Banyo yapmadım daha!"])
		"kedi_ordusu":
			_bitti(e, id, 70.0)
			mh().kedi_takip = 60.0
			for i in 4:
				s.bekle(i * 0.3, func() -> void: Ses.cal("kedi_miyav", p, 4.0, 0.9 + i * 0.08))
			s.de("Kediler artık senin emrinde. Bir dakika boyunca.", Color("b8f5c4"))
	Suc.isle(id, p)


func _kagit() -> BoxMesh:
	var b := BoxMesh.new()
	b.size = Vector3(0.24, 0.01, 0.16)
	b.material = Doku.duz("fffdf4", 0.9)
	return b


func _sars(g: Node3D) -> void:
	var t := g.create_tween()
	for i in 6:
		t.tween_property(g, "rotation:z", 0.05 if i % 2 == 0 else -0.05, 0.07)
	t.tween_property(g, "rotation:z", 0.0, 0.1)


func _fiskiye(ata: Node3D, p: Vector3, renk: Color, hiz: float) -> CPUParticles3D:
	var f := CPUParticles3D.new()
	var m := SphereMesh.new()
	m.radius = 0.05
	m.height = 0.1
	m.radial_segments = 6
	m.rings = 3
	m.material = Yapici.cam(renk)
	f.mesh = m
	f.amount = 70
	f.lifetime = 1.0
	f.direction = Vector3(0, 1, -0.6)
	f.spread = 22.0
	f.initial_velocity_min = hiz * 0.8
	f.initial_velocity_max = hiz * 1.2
	f.position = p
	ata.add_child(f)
	return f


func _koni(e: Etkilesimli, p: Vector3) -> void:
	_bitti(e, "koni", 45.0)
	mh().trafik.koni = 38.0
	mh().trafik.koni_x = p.x
	for i in 6:
		var k := MahalleKurucu.model(mh(), "city-roads/construction-cone", Vector3(p.x, 0, 25.2 + i * 1.5), 8.5, i * 30)
		s.bekle(38.0, k.queue_free)
	Ses.cal("drop_004", p, 4.0)
	_tepki(p, 25.0, ["Yol mu kapalı? Kim kapattı?", "Belediye çalışıyor herhalde."])


func _kopuk(e: Etkilesimli, p: Vector3) -> void:
	_bitti(e, "cesme_kopuk", 75.0)
	var m := SphereMesh.new()
	m.radius = 0.5
	m.height = 1.0
	m.radial_segments = 14
	m.rings = 7
	m.material = Doku.duz("fbfdff", 0.35)
	for i in 34:
		var b := MeshInstance3D.new()
		b.mesh = m
		var a := i * 2.399
		var u := 0.4 + i * 0.125
		e.add_child(b)
		b.position = Vector3(cos(a) * u, 0.7 + maxf(0.0, 1.8 - u * 0.5) * randf_range(0.4, 1.0), sin(a) * u)
		b.scale = Vector3.ONE * 0.05
		var t := b.create_tween()
		t.tween_interval(i * 0.12)
		t.tween_property(b, "scale", Vector3.ONE * randf_range(0.9, 1.9), 2.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_interval(50.0)
		t.tween_property(b, "scale", Vector3.ONE * 0.01, 5.0)
		t.tween_callback(b.queue_free)
	Ses.cal("sifon", p, 6.0)
	Suc.kopuk_ekle(p, 55.0)
	_hucum(p + Vector3(0, 0, 5.5), 4, 14.0, ["KÖPÜK PARTİSİ!", "Çeşme kuduz mu oldu?!", "Bedava yıkama!"])


func _guvercin(e: Etkilesimli, p: Vector3) -> void:
	_bitti(e, "guvercin", 26.0)
	Ses.cal("kus_civilti", p, 10.0, 0.6)
	Ses.cal("cloth3", p, 10.0, 0.7)
	for k: Node3D in e.bilgi["kuslar"]:
		var y := k.position
		var t := k.create_tween()
		t.tween_property(k, "position", y + Vector3(randf_range(-14, 14), randf_range(9, 16), randf_range(-14, 14)), randf_range(1.6, 2.6)).set_ease(Tween.EASE_OUT)
		t.tween_interval(20.0)
		t.tween_property(k, "position", y, 2.5)
	for m: Kisi in mh().mahalleliler(15.0, p):
		s.bekle(1.4, func() -> void:
			if is_instance_valid(m):
				Efekt.leke(m.global_position + Vector3(0.3, 0, 0.2), Color("f7f7f0"), 0.5)
				m.soyle(["Kafama mı yaptı o?!", "Uğurdur, uğur!"].pick_random(), 3.0))


func _ipli_para(e: Etkilesimli, p: Vector3) -> void:
	_bitti(e, "ipli_para", 40.0)
	var b := BoxMesh.new()
	b.size = Vector3(0.4, 0.02, 0.2)
	b.material = Doku.duz("4fae6a", 0.8)
	var n := MeshInstance3D.new()
	n.mesh = b
	mh().add_child(n)
	n.global_position = Vector3(p.x - 5.0, 0.04, 21.6)
	var l := _hucum(n.global_position, 3, 12.0, ["Aa, 200 lira!", "Benim o, düşürmüştüm!"])
	var t := n.create_tween()
	for i in 4:
		t.tween_interval(2.4)
		t.tween_callback(func() -> void:
			Ses.cal("g_yay_1", n.global_position, 4.0)
			for m: Mahalleli in l:
				if is_instance_valid(m) and m.global_position.distance_to(n.global_position) < 5.0:
					m.oyna("pick-up")
					m.soyle(["Kaçıyor!", "Rüzgâr mı var?", "Gel buraya!"].pick_random(), 1.8))
		t.tween_property(n, "position", n.position + Vector3((i + 1) * 1.6, 0.0, 0), 0.25)
	t.tween_callback(n.queue_free)


func _pizza(e: Etkilesimli, p: Vector3) -> void:
	_bitti(e, "pizza", 90.0)
	Ses.cal("telsiz", p)
	s.ege.hareket_yap("interact-right", 1.6)
	s.de("“Alo? Karakola yirmi karışık. Evet, yirmi. Adı: Komiser Tahsin.”")
	s.bekle(4.0, func() -> void:
		var k := Mahalleli.olustur(mh(), 9, Vector3(60, 0, 21))
		k.ad = "Pizzacı"
		k.isi = Mahalleli.Is.EVDEN
		k.sure = 26.0
		k.git(Mahalle.KARAKOL + Vector3(1, 0, 0.5), 4.2)
		var y := Yapici.new()
		for i in 10:
			y.kutu(Vector3(0.3, 0.035, 0.3), Vector3(0, -0.05 + i * 0.045, 0.28), Doku.duz(["f7efe0", "e8413c"][i % 2], 0.8))
		k.tak("torso", y)
		k.soyle("YİRMİ KARIŞIK PİZZA! Kim ödeyecek?", 6.0)
		for g: Polis in s.get_tree().get_nodes_in_group("polis"):
			g.isi = Polis.Is.BAK
			g.sure = 22.0
			g.git(Mahalle.KARAKOL, 3.6)
			g.soyle("Yirmi pizza mı?! Ben diyetteyim!", 4.0))


func _siren(e: Etkilesimli, p: Vector3) -> void:
	_bitti(e, "siren", 40.0)
	var l: Array = []
	for i in 2:
		var o := OmniLight3D.new()
		o.position = Vector3(0, 2.4, -0.5 + i)
		o.omni_range = 14.0
		o.light_color = Color("3b7bff") if i == 0 else Color("ff3b30")
		o.light_energy = 6.0
		e.add_child(o)
		l.append(o)
	for i in 24:
		s.bekle(i * 0.5, func() -> void:
			(l[0] as Light3D).visible = i % 2 == 0
			(l[1] as Light3D).visible = i % 2 == 1
			if i % 4 == 0:
				Ses.cal("tatbikat_alarmi", p, 6.0, 1.2))
	s.bekle(12.4, func() -> void:
		for o: Node in l:
			o.queue_free())
	_tepki(p, 30.0, ["Yangın mı var?!", "Kaçın, ben de kaçıyorum!"])


# --- fırın

func _firin(id: String, h: Node, p: Vector3) -> void:
	var e := h as Etkilesimli
	var em := mh().emre
	match id:
		"simit_cal":
			for x: Node3D in e.bilgi["simit"]:
				if x.visible:
					x.visible = false
					s.bekle(40.0, func() -> void: x.visible = true)
					break
			_doy("Sıcacık simit. Suçun susamlı hali.")
		"simit_isir":
			_bitti(e, id, 40.0)
			var x: MeshInstance3D = e.bilgi["simit"][3]
			x.scale = Vector3(0.6, 1, 1)
			Ses.cal("chop", p)
			_hucum(Vector3(-18, 0, 44), 1, 9.0, ["Emre Bey, bu simidin yarısı yok!"])
			s.bekle(38.0, func() -> void: x.scale = Vector3.ONE)
		"hamur_maya":
			_bitti(e, id, 60.0)
			var g: MeshInstance3D = e.bilgi["hamur"]
			var t := g.create_tween()
			t.tween_property(g, "scale", Vector3(9.5, 7.0, 7.5), 9.0).set_trans(Tween.TRANS_SINE)
			t.tween_interval(16.0)
			t.tween_property(g, "scale", Vector3.ONE, 6.0)
			for i in 6:
				s.bekle(i * 1.4, func() -> void: Ses.cal("g_plop_1", p, 6.0, 0.6 + i * 0.05))
			em.soyle("HAMURUM CANLANDI! HERKES GERİ ÇEKİLSİN!", 5.0)
			em.duygu("alert", 5.0)
			_tepki(p, 14.0, ["Hamur bana bakıyor!", "Bu ekmek beni yiyecek!"])
		"firin_kis":
			_bitti(e, id, 45.0, func() -> void:
				(e.bilgi["yazi"] as Label3D).text = "220°"
				(e.bilgi["yazi"] as Label3D).modulate = Color("7dffb0"))
			(e.bilgi["yazi"] as Label3D).text = "900°"
			(e.bilgi["yazi"] as Label3D).modulate = Color("ff5a3c")
			for x: float in [-23, -19.6]:
				Efekt.duman(Vector3(x, 1.9, 51.4), Color("23262e"), 9.0, 1.6, 40)
			Ses.cal("firin_zili", p, 8.0)
			em.arkasi_donuk = true
			em.sure = 12.0
			em.soyle("EKMEKLER KÖMÜR OLDU! KÖMÜR!", 4.0)
		"tuz_seker":
			_bitti(e, id, 70.0, func() -> void: (e.bilgi["yazi"] as Label3D).text = "TUZ   ŞEKER")
			(e.bilgi["yazi"] as Label3D).text = "ŞEKER   TUZ"
			Ses.cal("g_tabak_2", p)
			for m: Mahalleli in _hucum(Vector3(-18, 0, 43.8), 2, 12.0, ["İki poğaça alayım.", "Bana da tatlı açma."]):
				s.bekle(8.0, func() -> void:
					if is_instance_valid(m):
						Efekt.parca(m.global_position + Vector3.UP * 1.4, Color("e8c07a"), 20, 3.5)
						m.soyle(["Bu açma DENİZ SUYU gibi!", "Peynirli poğaça ŞEKERLİ!"].pick_random(), 3.5))
		"un_bombasi":
			_bitti(e, id, 50.0)
			Ses.cal("balon_pat", p, 10.0, 0.5)
			Efekt.duman(p + Vector3(-2.0, 1.4, -1.0), Color("fffdf8"), 9.0, 3.2, 90)
			Suc.kopuk_ekle(s.ege.global_position, 9.0)
			for i in 4:
				Efekt.leke(p + Vector3(randf_range(-4, 0), 0, randf_range(-3, 1)), Color("fffdf8"), 1.6)
			em.soyle("Göremiyorum! Kim bastırdı kışı?!", 4.0)
		"susam":
			_bitti(e, id, 50.0)
			for i in 6:
				Efekt.leke(Vector3(-13.5 - i * 1.1, 0, 48.6 + (i % 2) * 0.6), Color("ecd59a"), 1.0, true)
			Ses.cal("drop_003", p, 4.0)
			s.bekle(1.2, func() -> void:
				if is_instance_valid(em) and not Suc.saklaniyor:
					em.kay())
		"oklava":
			_bitti(e, id, 100.0, func() -> void: e.visible = true)
			e.visible = false
			em.oklava.visible = false
			Ses.cal("cloth1", p)
			s.de("Oklava artık güvende. Senden. Yani senin sayende.", Color("b8f5c4"))
		"borek_devir":
			_bitti(e, id, 60.0, func() -> void: (e.bilgi["govde"] as Node3D).visible = true)
			(e.bilgi["govde"] as Node3D).visible = false
			for i in 8:
				Efekt.sac(_borek(), p + Vector3(randf_range(-0.5, 0.5), 0.3, 0), Vector3(randf_range(-1.5, 1.5), 1.5, randf_range(-3, -1)), 25.0)
			Ses.cal("metalPot2", p, 8.0)
			em.soyle("KAT KAT AÇTIM ONU BEN! KAT KAT!", 4.0)
		"firin_kasa":
			_bitti(e, id, 120.0)
			Durum.kasa_nakit += 9000
			Durum.para_ekle(9000)
			Ses.cal("handleCoins", p, 2.0)
			s.de("90 TL bozukluk. Cebin çan gibi çalıyor.", Color("b8f5c4"))
			Olay.cep_degisti.emit()
		"firin_tabela":
			_bitti(e, id, 150.0, func() -> void: (e.bilgi["yazi"] as Label3D).text = "EMRE BAYHAN FIRINI")
			(e.bilgi["yazi"] as Label3D).text = ["EMRE BAYHAN  IRINI", "EMRE BAYHAN FIRI I", " MRE BAYHAN FIRINI"].pick_random()
			var b := BoxMesh.new()
			b.size = Vector3(0.5, 0.7, 0.1)
			b.material = Doku.duz("fff6e0", 0.6)
			Efekt.sac(b, p + Vector3(0, 3.3, -0.4), Vector3(0, 0.5, -1.5), 20.0)
			Ses.cal("metalPot3", p, 6.0)
			em.soyle("TABELAM! O harfin parası ayrı ödendi!", 3.5)
		"veresiye":
			_bitti(e, id, 80.0)
			Ses.cal("bookFlip1", p)
			_hucum(Vector3(-18, 0, 43.5), 3, 13.0, ["Ben mi 40 simit yemişim?!", "Kadir'in borcu niye bende?!", "Bu imza benim değil!"])
		"pasta":
			_bitti(e, id, 70.0, func() -> void: (e.bilgi["govde"] as Node3D).scale = Vector3.ONE)
			(e.bilgi["govde"] as Node3D).scale = Vector3(1.35, 0.35, 1.35)
			Efekt.parca(p + Vector3.UP * 0.6, Color("ffe3ee"), 50, 4.0, 0.08, 1.0)
			_doy("Yüzünde krema var. Pişmanlık yok.")
			_hucum(Vector3(-20, 0, 43.0), 1, 9.0, ["O BENİM DOĞUM GÜNÜ PASTAMDI!"])
		"emre_sapka":
			_bitti(em, id, 80.0)
			em.soyle("Hoş geld... HAPŞUUU!", 4.0)
			Efekt.duman(em.global_position + Vector3.UP * 1.9, Color("ffffff"), 2.0, 0.7, 26)
			Ses.cal("cloth2", p, 6.0)
			em._bekle = 2.0
		"kapali":
			_bitti(e, id, 60.0, func() -> void: (e.bilgi["yazi"] as Label3D).text = "AÇIK")
			(e.bilgi["yazi"] as Label3D).text = "KAPALI"
			Ses.cal("click_002", p)
			for m: Mahalleli in _hucum(Vector3(-18, 0, 37), 2, 6.0, ["Kapalı mı? Fırıncı tatil yapar mı?", "Eyvah, ekmeksiz kaldık!"]):
				m.duygu("faceSad", 3.0)
			s.bekle(9.0, func() -> void:
				if is_instance_valid(em):
					em.soyle("Bugün niye kimse gelmiyor?..", 3.5))
	Suc.isle(id, p)


func _borek() -> BoxMesh:
	var b := BoxMesh.new()
	b.size = Vector3(0.3, 0.13, 0.32)
	b.material = Doku.duz("dca04e", 0.6)
	return b


# --- kale

func _kale(id: String, h: Node, p: Vector3) -> void:
	var e := h as Etkilesimli
	var d := mh().doom
	match id:
		"kale_zil":
			_bitti(e, id, 25.0)
			for i in 4:
				s.bekle(i * 0.35, func() -> void: Ses.cal("g_zil_2", p, 12.0, 0.6))
			d.zile_git()
			s.de("KAÇ! Doom kapıya geliyor!", Color("ff8f80"))
		"doom_biyik":
			_bitti(e, id)
			for yon: float in [-1, 1]:   # portredeki burnun hemen altı
				_kutu(e, Vector3(0.02, 0.055, 0.17), Vector3(0.09, 1.145, 0.155 + yon * 0.075), Doku.duz("15110d", 0.9), Basis(Vector3.RIGHT, yon * 0.22))
				_kutu(e, Vector3(0.02, 0.1, 0.035), Vector3(0.09, 1.165, 0.155 + yon * 0.165), Doku.duz("15110d", 0.9), Basis(Vector3.RIGHT, yon * -0.5))
			Ses.cal("scratch_001", p)
			s.de("Portre artık daha dürüst.", Color("b8f5c4"))
		"taht_otur":
			s.ege.hareket_yap("sit", 3.0)
			Ses.cal("basari")
			s.de("%s: “Doom kim? Ben Ege. Kale benim. Kurabiye getirin.”" % Durum.lakap(), Color("ffe9a8"))
		"taht_yastik":
			e.set_meta("bitti_taht_yastik", true)
			d.yastik = true
			Ses.cal("cloth1", p)
			s.de("Yastık hazır. Doom dönünce kulaklarını aç.", Color("b8f5c4"))
		"doom_pelerin":
			_bitti(e, id)
			for b: MeshInstance3D in e.bilgi["bez"]:
				(b.mesh as BoxMesh).material = Doku.duz("ff7fbf", 0.95)
			d.pembe = true
			d.pelerin_boya(Color("ff7fbf"))
			Efekt.parca(p + Vector3.UP * 1.4, Color("ff9ecb"), 40, 3.0)
			Ses.cal("sifon", p, 2.0)
		"doom_maske":
			_bitti(e, id, 100.0, func() -> void: (e.bilgi["maske"] as Node3D).visible = true)
			(e.bilgi["maske"] as Node3D).visible = false
			mh().kilik = float(Veri.denge["maske_suresi"])
			Ses.cal("metalClick", p, 4.0)
			s.de("Maskeyi taktın. %d saniye boyunca Doom seni ikizi sanacak." % int(mh().kilik), Color("b8f5c4"))
		"doom_kurabiye":
			_bitti(e, id, 120.0, func() -> void:
				for k: Node3D in e.bilgi["kurabiye"]:
					k.visible = true)
			for k: Node3D in e.bilgi["kurabiye"]:
				k.visible = false
			_doy("Altı kurabiye. Doom'un damla çikolatalısı efsaneymiş.")
			s.bekle(12.0, func() -> void:
				if is_instance_valid(d) and not d.uyuyor():
					d.soyle("KURABİYELERİM... KURABİYELERİM NEREDE?!", 4.0))
		"bayrak":
			_bitti(e, id)
			((e.bilgi["bez"] as MeshInstance3D).mesh as BoxMesh).material = Doku.duz("e8413c", 0.9)
			(e.bilgi["yazi"] as Label3D).text = "MyPiGross"
			(e.bilgi["yazi"] as Label3D).font_size = 120
			(e.bilgi["yazi"] as Label3D).modulate = Color.WHITE
			Ses.cal("cloth3", p, 6.0)
			Ses.cal("basari")
		"mancinik":
			_mancinik(e, p)
		"doombot_ayar":
			(h as Doombot).dans = 25.0
			(h as Doombot).dur()
			(h as Doombot).soyle("DANS MODU. DIM TIS DIM TIS.", 4.0)
			(h as Doombot).duygu("music", 6.0)
			Ses.cal("dolap_acik_bip", p, 2.0, 1.6)
		"kirmizi_dugme":
			_disko(e, p)
		"hazine":
			_bitti(e, id, 90.0)
			Durum.kasa_nakit += 40000
			Durum.para_ekle(40000)
			Ses.cal("handleCoins", p, 6.0)
			Olay.cep_degisti.emit()
			s.de("Bir avuç Doom altını: 400 TL.", Color("b8f5c4"))
		"doom_heykel":
			_bitti(e, id)
			_kutu(e, Vector3(0.95, 1.05, 0.95), Vector3(0, 4.12, 0.02), Doku.duz("fbfbf7", 0.4))
			_yaz(e, "MyPiGross", Vector3(0, 4.12, -0.47), Vector3(0, 180, 0), 60, Color("e8413c"), 0.0028)
			Ses.cal("cloth2", p, 6.0)
			s.de("Poşet 25 kuruştu. Bu Doom'a bizden.", Color("b8f5c4"))
		"doom_gunluk":
			_bitti(e, id, 60.0)
			var l := ["Sevgili günlük, bugün yine kimse gelmedi. Kötülük yalnız bir meslek.", "Sevgili günlük, annem aradı. Maskeyle terliyormuşum.", "Sevgili günlük, Emre Bayhan'ın simidini özledim ama dağdan inmeye üşeniyorum."]
			s.anons("(Kale hoparlörü) “%s”" % l.pick_random())
			d.soyle("O GÜNLÜK ÖZELDİ!", 4.0)
		"kazan":
			_bitti(e, id, 90.0, func() -> void: ((e.bilgi["sivi"] as MeshInstance3D).mesh as CylinderMesh).material = Doku.isik("6dff8a", 2.6))
			((e.bilgi["sivi"] as MeshInstance3D).mesh as CylinderMesh).material = Doku.isik("ff3b2a", 2.0)
			Efekt.duman(p + Vector3.UP * 2.3, Color("ff8a6a"), 6.0, 1.2, 30)
			Efekt.parca(p + Vector3.UP * 2.1, Color("ff4a3a"), 40, 4.0)
			Ses.cal("sifon", p, 4.0, 0.6)
			s.de("Dünyayı ele geçirme iksiri artık patates sosu.", Color("b8f5c4"))
	Suc.isle(id, p)


## Karpuz kaleden markete uçar.
func _mancinik(e: Etkilesimli, p: Vector3) -> void:
	_bitti(e, "mancinik", 30.0)
	Ses.cal("creak2", p, 10.0)
	Ses.cal("g_yay_3", p, 10.0, 0.6)
	var n := MeshInstance3D.new()
	n.mesh = Veri.sahne_mesh("res://assets/kenney/food-kit/watermelon.glb")
	n.scale = Vector3.ONE * 5.0
	mh().add_child(n)
	var a := p + Vector3.UP * 4.0
	var b := Vector3(randf_range(-10, 6), 7.0, randf_range(-6, 8))
	var t := n.create_tween()
	t.tween_method(func(x: float) -> void:
		n.global_position = a.lerp(b, x) + Vector3.UP * sin(x * PI) * 38.0
		n.rotation.x = x * 20.0, 0.0, 1.0, 4.5)
	t.tween_callback(func() -> void:
		Efekt.parca(b, Color("e8413c"), 120, 9.0, 0.25, 2.0)
		Efekt.parca(b, Color("3aa655"), 60, 8.0, 0.25, 2.0)
		Ses.cal("drop_004", null, 6.0, 0.5)
		n.queue_free()
		s.anons("Sayın müşterilerimiz, çatımıza karpuz isabet etmiştir. İndirim değildir.")
		Durum.set_meta("karpuz", int(Durum.get_meta("karpuz", 0)) + 1)
		for m: Musteri in s.musteriler(14.0, Vector3(b.x, 0, b.z)):
			m.kac())


func _disko(e: Etkilesimli, p: Vector3) -> void:
	_bitti(e, "kirmizi_dugme", 40.0)
	s.anons("(Kale) KIYAMET MAKİNESİ: 3... 2... 1... Hata. Disko modu açılıyor.")
	Ses.muzik_perde(1.5)
	var l: Array = []
	for i in 6:
		var o := OmniLight3D.new()
		o.position = Mahalle.KALE + Vector3(-8 + (i % 3) * 8.0, 4.5, 8 + (i / 3) * 6.0)
		o.omni_range = 12.0
		o.light_energy = 6.0
		mh().add_child(o)
		l.append(o)
	for i in 28:
		s.bekle(i * 0.45, func() -> void:
			for o: OmniLight3D in l:
				o.light_color = Color.from_hsv(randf(), 0.9, 1.0))
	s.bekle(13.0, func() -> void:
		for o: Node in l:
			o.queue_free()
		Ses.muzik_perde(0.75 if mh().kalede(s.ege.global_position) else 1.0))
	for b: Doombot in s.get_tree().get_nodes_in_group("doombot"):
		b.dans = maxf(b.dans, 12.0)
		b.dur()


# --- E ile normal kullanım

func kullan(e: Etkilesimli) -> void:
	var p := e.global_position
	var o := s.get_tree().get_first_node_in_group("oyun") as Oyun
	match e.tur:
		"durak":
			o.durak()
		"ev":
			o.zula()
		"cop":
			if e.has_meta("bitti_cop_devir"):
				e.remove_meta("bitti_cop_devir")
				e.metin = "Kapağı kapalı"
				(e.bilgi["govde"] as Node3D).rotation.x = 0.0
				Durum.ofke_ekle(-8.0)
				Suc.iyilik("Çöpü topladı", 3)
			else:
				s.de("Kapağı kapalı. Şimdilik.")
		"cesme":
			if Durum.para >= 100:
				Durum.para_ekle(-100)
				Ses.cal("g_su_2", p)
				s.de("Dilek tuttun: “%s”" % ["Bar dolsun artık.", "Emre Bayhan beni affetsin.", "Doom uyuyor olsun.", "Kasada sıra olmasın."].pick_random(), Color("ffe9a8"))
				Durum.ofke_ekle(-2.0)
		"cay":
			s.ege.enerji = 1.0
			Durum.saat += 10.0
			Ses.cal("g_tabak_3", p)
			s.ege.hareket_yap("sit", 2.4)
			s.de("Çay kahveden. On dakika geçti, dünya güzelleşti.", Color("b8f5c4"))
		"bank":
			if e.bilgi["yazi"] and (e.bilgi["yazi"] as Node3D).visible:
				s.de("“Boyalıdır” yazıyor. Tabela varsa doğrudur.")
			else:
				s.ege.enerji = 1.0
				s.ege.hareket_yap("sit", 2.4)
		"scooter":
			var k := int(Veri.denge["scooter_kira_kurus"])
			if Durum.para < k:
				s.de("Kiralamak için %s lazım." % Veri.tl(k), Color("ffb3a8"))
			elif s.ege.binek == null and e.visible:
				Durum.para_ekle(-k)
				s.ege.bin(e)
				s.de("Scooter kiralandı. Shift gerekmez. E: in", Color("b8f5c4"))
		"fici":
			s.ege.dolaba_gir(e)
		"ilan":
			s.de("Panoda: " + (e.bilgi["yazi"] as Label3D).text.replace("\n", " "))
		"pasa":
			if not Durum.kedi_bulundu:
				Durum.kedi_bulundu = true
				Durum.para_ekle(10000)
				Durum.ofke_ekle(-20.0)
				Suc.iyilik("Kayıp kedi Paşa'yı buldu", 10)
				Ses.cal("kedi_mir", p, 6.0)
				e.visible = false
				e.collision_layer = 0
				s.de("Paşa bulundu! Sahibinden 100 TL ödül. Paşa ise pek memnun değil.", Color("b8f5c4"))
		"kediler", "guvercin":
			Ses.cal("kedi_mir" if e.tur == "kediler" else "kus_civilti", p, 4.0)
			Suc.iyilik("Hayvanları sevdi", 1)
		"top":
			Ses.cal("top_sekme", p)
			for c: Mahalleli in _rol("top"):
				c.soyle("Güzel pas abi!")
		"tepsi":
			if o.tepsi_elde or not (e.bilgi["govde"] as Node3D).visible:
				s.de("Tepsi fırında, bekle.")
			else:
				o.tepsi_elde = true
				(e.bilgi["govde"] as Node3D).visible = false
				Ses.cal("g_tabak_1", p)
				s.de("Tepsi elinde, sıcak! Tezgâhtaki kırmızı örtüye koy.", Color("ffe9a8"))
		"vitrin_raf":
			o.tepsi_koy()
		"firin_tabela", "simit_araba", "koni":
			s.de("%s. Ağzın sulandı ama önce 120 ürüne bakman lazım." % e.ad if e.tur == "simit_araba" else e.ad)
		"yon":
			s.de("Kütüphane sağda, Doom Kalesi solda. Ya da tam tersi." if e.has_meta("bitti_tabela_cevir") else "Kütüphane sağda, Doom Kalesi solda, dağın tepesinde.")
		"zil":
			Ses.cal("kapi_ding_dong", p)
			_ev_sahibi(e.bilgi["kapi"], "Hoş geldin evladım, içeri gel... Yok, gelme.")
		_:
			s.de("%s: %s" % [e.ad, e.metin] if not e.metin.is_empty() else e.ad)
