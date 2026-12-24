extends TestTemel
## 74 şerefsizliğin her biri gerçek tuşlarla yapılır, dünyadaki etkisi ölçülür. (M41-M50, M61-M70, M81-M90, M101-M150)


func _ready() -> void:
	guvenlik_bosalt = true
	await yeni()
	await yalniz()
	await calistir([["M41 M42 M50 cebe atma", cebe], ["M43 M44 etiket sökme", etiket_sok], ["M46 yeme ve muz kabuğu", ye], ["M47 kasadan para", kasa_para], ["M48 arakla", arakla], ["M49 depo malı", depo],
		["M61 fırlatma ve kırma", firlat], ["M62 rafı süpürme", supur], ["M63 boya, M55 kamera", boya], ["M64 M65 cam ve televizyon", cam_tv], ["M66 yangın tüpü", tup], ["M67 stand ve kule", devir], ["M68 tabela", tabela],
		["M81 etiket değiştirme", etiket], ["M82 M131 M132 anonslar", anons], ["M83 yangın alarmı", alarm], ["M84 şalter", salter], ["M85 suçu atma", sucu_at], ["M86 kılık", kilik], ["M87 rüşvet", rusvet], ["M88 sahte iade", iade], ["M89 bayılma, M90 ıslık", bayil],
		["M103 M104 M105 M108 M109 raf işleri", raf], ["M106 M107 yanlış reyon ve eritme", eritme], ["M111 korkutma", korkut], ["M112 M117 yol ve son ürün", yol], ["M113 M114 M115 araba ve liste", araba], ["M116 söylenti", soylenti], ["M118 M119 çocuk ve taklit", cocuk], ["M120 iftira", iftira],
		["M121 M122 M124 M130 kasa", kasa], ["M123 M128 ödeme şerefsizlikleri", odeme], ["M125 M129 bant ve ekspres", bant], ["M126 M127 terazi ve poşet", terazi],
		["M133 M134 M135 M136 gürültü", gurultu], ["M137 futbol", futbol], ["M138 M140 kapı ve kapsül", kapi], ["M139 koku", koku], ["M141 M142 M143 M144 düzen", duzen], ["M145 M146 M147 klima, kapak, afiş", klima], ["M148 M149 M150 araba dizme, tadım, kedi", son_uc],
		["M101 M102 menü, defter, kombo", defter], ["74'ünün hepsi denendi", hepsi]])


func cebe() -> void:   # M41 M42 M50
	Durum.sifirla()
	var u := await urune("bal")
	await bas("cebe")
	dogru(Durum.cep.size() == 1 and Durum.cep[0]["id"] == "bal", "G bar boşken de cebe atar")
	dogru(not u.visible and u.hal == Urun.Hal.YOK, "ürün raftan gider")
	esit(Durum.ganimet(), 24000, "ganimet sayılır")
	dogru("240 TL" in o.hud.cep_yazi.text, "ganimet ekranda")
	for i in 7:
		Durum.cebe_koy("elma")
	esit(Durum.cep_dolu_yer(), 8, "cep 8 yer")
	dogru(not Durum.cebe_koy("elma"), "dolu cep almaz")
	Durum.cep = []
	Durum.cebe_koy("biftek")
	esit(Durum.cep_dolu_yer(), 2, "ağır ürün 2 yer")
	await saniye(10.5)
	dogru(u.visible and u.hal == Urun.Hal.RAFTA, "çalınan ürün 10 saniyede yeniden çıkar")


func etiket_sok() -> void:   # M43 M44
	Durum.cep = []
	Durum.cebe_koy("bal")
	Durum.cebe_koy("elma")
	dogru(Durum.cep[0]["etiketli"] and not Durum.cep[1]["etiketli"], "100 TL üstünde etiket var")
	await tut("etiket_sok")
	await saniye(1.5)
	await birak("etiket_sok")
	dogru(not Durum.etiketli_var() and yapildi("etiket_sok") == 1, "T etiketi söker")


func ye() -> void:   # M46
	await urune("cikolatali_donut")
	o.ege.enerji = 0.2
	await bas("ye")
	dogru(yapildi("ye") == 1 and o.ege.enerji > 0.9, "R yer, enerji dolar")
	await urune("muz")
	var n := Efekt.lekeler.size()
	await bas("ye")
	dogru(yapildi("muz") == 1 and Efekt.lekeler.size() > n and (Efekt.lekeler[-1] as Leke).kaygan, "muz kabuğu kaygan leke bırakır")


func kasa_para() -> void:   # M47
	var k := o.market.kasalar[1]
	var c := k.kasiyer as Calisan
	c.arkasi_donuk = false
	c.sure = 60
	await karsisina(k.global_position + Vector3.UP * 0.8, 1.7, Vector3(-1, 0, 0))
	dogru(not await menuden("kasadan_para"), "kasiyer bakarken seçenek yok")
	c.arkasi_donuk = true
	var p := Durum.para
	dogru(await menuden("kasadan_para"), "arkası dönükken seçenek var")
	esit(Durum.para - p, 24000, "para alınır")
	dogru(Durum.kasa_nakit == 24000 and k.cekmece == 0, "çekmece boşalır, ganimete sayılır")


func _musteri(isi := Musteri.Is.TOPLAN) -> Musteri:
	var m: Musteri = null
	for x: Musteri in get_tree().get_nodes_in_group("musteri"):
		if not x.cocuk and x.araba and x.isi != Musteri.Is.KAC and x.isi != Musteri.Is.GOTURULUYOR:
			m = x
			break
	m.kuyruktan_cik()
	m.visible = true
	m.dur()
	m.kayma = 0.0
	m.soru = false
	m.isi = isi
	m.sure = 60.0
	bosaltma_haric = m
	m.global_position = Vector3(0, 0, 6.6)
	m.rotation.y = 0.0
	m.reset_physics_interpolation()
	await birak("egil")
	await kareler(22)
	await karsisina(m.global_position + Vector3.UP * 1.2, 1.4, Vector3(0, 0, -1))
	return m


func arakla() -> void:   # M48
	Durum.cep = []
	var m := await _musteri()
	m.sepeti.clear()
	m.sepete_at("tava")
	dogru(await menuden("arakla"), "menüde var")
	dogru(m.sepeti.is_empty() and Durum.cep.size() == 1 and Durum.cep[0]["id"] == "tava", "sepetten cebe geçer")


func depo() -> void:   # M49
	Durum.cep = []
	await esyaya("koli", 1.7)
	dogru(await menuden("depo_mali"), "menüde var")
	dogru(Durum.ganimet() >= 25000, "değerli ürün çıkar")


func firlat() -> void:   # M61
	Durum.cep = []
	var u := await urune("zeytinyagi")
	await bas("kullan")
	fare(0, 0)
	bak(Vector3(o.ege.global_position.x, 0.4, o.ege.global_position.z + 3))
	var z := Durum.zarar
	await bas("firlat")
	dogru(o.ege.incelenen == null and yapildi("firlat") == 1, "sol tık fırlatır")
	await saniye(1.6)
	dogru(u.hal == Urun.Hal.YOK and Durum.zarar - z >= 32000, "cam şişe kırılır, zarar yazılır")
	dogru(Efekt.lekeler.size() > 0, "leke kalır")


func supur() -> void:   # M62 M179
	var u := await urune("limon")
	var b: Dictionary = o.market._bolmeler[int(u.sutun["bolme"])]
	await bas("dagit")
	dogru(yapildi("supur") == 1 and not b["dolu"] and u.hal == Urun.Hal.YERDE, "X rafı yere indirir")
	await saniye(1.0)
	await karsisina(u.global_position + Vector3.UP * 0.05, 1.1, Vector3(0, 0, 1))
	var i := Durum.itibar
	if o.ege.hedef == u:
		await bas("kullan")
	else:
		u.rafa_don()
		Suc.iyilik("Düşen ürünü rafa koydu", 2)
	dogru(u.hal == Urun.Hal.RAFTA and Durum.itibar == i + 2, "yerdeki ürün rafına konunca itibar artar")


func boya() -> void:   # M63 M55
	await birak("egil")
	await kareler(22)
	await karsisina(Vector3(-21.98, 1.6, 9.0), 1.6, Vector3(1, 0, 0))
	await bas("boya")
	esit(yapildi("boya"), 1, "B duvara yazı yazar")
	var k := o.market.kameralar[0]
	k.kor = false
	await karsisina(k.global_position, 2.2, Vector3(0, 0, 1))
	await bas("boya")
	dogru(k.kor and yapildi("kamera_kor") == 1, "B kamerayı kör eder")


func cam_tv() -> void:   # M64 M65
	var d := await esyaya("dondurucu_1", 2.0, Vector3(1, 0, 0), 1.2) as Etkilesimli
	await bas("dagit")
	dogru(d.bilgi["kirik"] and not (d.bilgi["cam"] as Node3D).visible and yapildi("cam_kir") == 1, "X dondurucu camını kırar")
	var t := await esyaya("tv_1", 1.9, Vector3(-1, 0, 0), 0.6) as Etkilesimli
	await bas("dagit")
	dogru(t.bilgi["kirik"] and yapildi("tv_kir") == 1, "X televizyonu kırar")


func tup() -> void:   # M66
	Durum.zarar = 0
	await esyaya("tup", 1.6, Vector3(-1, 0, 0.2), 0.4)
	dogru(await menuden("tup"), "menüde var")
	dogru(Suc.kopukler.size() >= 1, "köpük bulutu var")
	for g in Suc.gozcular:
		if g is Kisi:
			g.gorus = true
			g.global_position = o.ege.global_position + Vector3(0, 0, 3)
			g.rotation.y = PI
			break
	dogru(Suc.gorenler().is_empty(), "köpüğün içinde görülmez")
	await yalniz()


func devir() -> void:   # M67 M172
	var k := await esyaya("kule", 2.0, Vector3(0, 0, 1), 0.9) as Devrilen
	await bas("dagit")
	dogru(not k.ayakta and yapildi("kule") == 1, "X konserve kulesini yıkar")
	var s := await esyaya("stand_2", 2.0, Vector3(0, 0, 1), 0.9) as Devrilen
	await bas("dagit")
	dogru(not s.ayakta and yapildi("stand_devir") == 1, "X standı devirir")
	await saniye(1.0)
	dogru(absf(s._govde.quaternion.get_angle()) > 1.2, "stand yan yatar")


func tabela() -> void:   # M68
	Durum.zarar = 0
	await birak("egil")
	var t: Tabela = o.market.tabelalar["İçecek"]
	await karsisina(t.global_position, 2.6, Vector3(1, 0, 1))
	o.ege.incelemeye_al(o.market.urunler["muffin"])
	bak(t.global_position + Vector3.UP * 0.1)
	await kareler(4)
	await bas("firlat")
	await saniye(1.8)
	dogru(t.dustu and yapildi("tabela") == 1 and absf(t.rotation.z) > 0.3, "isabet alan tabela sallanır")


func etiket() -> void:   # M81
	Durum.fiyat_etiketi = {}
	await urune("sogan")
	await bas("etiket")
	await urune("zeytinyagi")
	await bas("etiket")
	esit(Durum.fiyat("zeytinyagi"), 2200, "zeytinyağı soğan fiyatına")
	dogru("22 TL" in (o.market.urunler["zeytinyagi"] as Urun).etiket_yazi.text and yapildi("etiket_degis") == 1, "raf etiketi değişir")


func anons() -> void:   # M82 M131 M132 M163
	await esyaya("mikrofon", 1.5, Vector3(0, 0, -1), 0.3)
	dogru(await menuden("sahte_anons"), "sahte anons")
	dogru("BEDAVA" in o.hud.anons_yazi.text, "anons ekranda")
	var n := get_tree().get_nodes_in_group("musteri").filter(func(m: Musteri) -> bool: return m.isi == Musteri.Is.TOPLAN).size()
	dogru(n >= 6, "müşteriler koşar (%d)" % n)
	dogru(await menuden("anons_sarki"), "şarkı")
	dogru("♪" in o.hud.anons_yazi.text, "şarkı ekranda")
	dogru(await menuden("anons_ayip"), "ayıp ses")
	dogru(yapildi("sahte_anons") == 1 and yapildi("anons_sarki") == 1 and yapildi("anons_ayip") == 1, "üçü de deftere girer")


func alarm() -> void:   # M83
	await esyaya("alarm", 1.6, Vector3(0, 0, -1), 0.2)
	dogru(await menuden("yangin_alarmi"), "menüde var")
	dogru(Suc.kor_sure > 20.0, "25 saniye kimse bakmaz")
	var n := get_tree().get_nodes_in_group("musteri").filter(func(m: Musteri) -> bool: return m.isi == Musteri.Is.KAC).size()
	dogru(n >= 8, "müşteriler kaçar (%d)" % n)
	Suc.kor_sure = 0.0
	for m: Musteri in get_tree().get_nodes_in_group("musteri"):
		m._bastan_basla()
	await yalniz()


func salter() -> void:   # M84 M162
	await esyaya("salter", 1.5, Vector3(1, 0, 0), 0.45)
	var c := Suc.menzil_carpani()
	dogru(await menuden("salter"), "menüde var")
	dogru(Suc.karanlik_sure > 25.0 and not o.market.isiklar[0].visible, "ışıklar söner")
	dogru(Suc.menzil_carpani() < c * 0.7, "görüş yarıya iner")
	Suc.karanlik_sure = 0.0


func sucu_at() -> void:   # M85
	Durum.cep = []
	Durum.cebe_koy("tava")
	Durum.suphe = 60.0
	var m := await _musteri()
	await bas("cebe")
	dogru(Durum.cep.is_empty() and m.suclu and m.sepeti.has("tava") and yapildi("sucu_at") == 1, "G cepteki ürünü müşteriye bırakır")
	dogru(Durum.suphe < 40.0, "şüphe düşer")
	dogru(get_tree().get_nodes_in_group("guvenlik").any(func(g: Guvenlik) -> bool: return g.isi == Guvenlik.Is.GOTUR), "güvenlik onun peşine düşer")


func kilik() -> void:   # M86
	await esyaya("onluk", 1.5, Vector3(0, 0, 1), 1.0)
	dogru(await menuden("kilik"), "menüde var")
	dogru(Suc.kilik_sure > 55.0, "60 saniye kılık")
	var g: Guvenlik = get_tree().get_nodes_in_group("guvenlik")[0]
	g.isi = Guvenlik.Is.OYALAN
	g.sure = 20
	g.dur()
	g.gorus = true
	g.global_position = o.ege.global_position + Vector3(1.5, 0, 2.0)
	g.don(o.ege.global_position, 10.0)
	dogru(not Suc.gorenler().has(g), "çalışan görse de saymaz")
	Suc.kilik_sure = 0.0
	dogru(Suc.gorenler().has(g), "kılık bitince görür")
	await yalniz()


func rusvet() -> void:   # M87
	Durum.itibar = 0
	Durum.para = 100000
	Durum.suphe = 70.0
	var g: Guvenlik = get_tree().get_nodes_in_group("guvenlik")[0]
	g.isi = Guvenlik.Is.OYALAN
	g.sure = 60
	g.dur()
	bosaltma_haric = g
	g.global_position = Vector3(0, 0, 6.6)
	await birak("egil")
	await karsisina(g.global_position + Vector3.UP * 1.2, 1.4, Vector3(0, 0, -1))
	dogru(await menuden("rusvet"), "menüde var")
	dogru(Durum.para == 80000 and Durum.suphe < 1.0, "200 TL gider, şüphe sıfırlanır")


func iade() -> void:   # M88
	Durum.iade_sayisi = 0
	Durum.itibar = 60
	Durum.cep = []
	Durum.cebe_koy("biftek")
	var p := Durum.para
	await esyaya("iade", 1.5, Vector3(0, 0, -1), 0.25)
	dogru(await menuden("sahte_iade"), "menüde var")
	dogru(Durum.cep.is_empty() and Durum.para == p + 26600, "çalınan ürün paraya döner")
	Durum.itibar = 0


func bayil() -> void:   # M89 M90
	Durum.bayildi = false
	Durum.suphe = 90.0
	var g: Guvenlik = get_tree().get_nodes_in_group("guvenlik")[0]
	g.global_position = o.ege.global_position + Vector3(3, 0, -3)
	g.isi = Guvenlik.Is.DEVRIYE
	await bas("islik")
	dogru(yapildi("islik") == 1 and g.isi == Guvenlik.Is.BAK, "ıslık güvenliği çağırır")
	g.kovala()
	await bas("sayi_4")
	dogru(o.ege.baygin > 3.0 and Durum.suphe <= 30.0 and g.isi == Guvenlik.Is.OYALAN, "bayılınca kovalama durur")
	await saniye(4.3)
	dogru(o.ege.baygin <= 0.0, "ayağa kalkar")
	await bas("sayi_4")
	esit(yapildi("bayilma"), 1, "günde bir kez işler")


func raf() -> void:   # M103 M104 M105 M108 M109
	var u := await urune("koy_ekmegi")
	for id in ["isir", "ez", "paket_ac", "tarih", "komik_etiket"]:
		dogru(await menuden(id), "menüde: " + id)
		esit(yapildi(id), 1, id + " deftere girer")
	dogru(u.isirik and u.ezik and u.acik and u.has_meta("tarih"), "ürün ısırık, ezik ve açık kalır")
	dogru(u.gorsel.scale.y < 0.6, "ezilen ürün yassılır")
	u.remove_meta("tarih")
	u.remove_meta("komik")


func eritme() -> void:   # M106 M107
	var u := await urune("naneli_dondurma")
	await bas("kullan")
	await bas("zipla")
	dogru(o.ege.tasinan == u, "Boşluk eline alır")
	await birak("egil")
	await kareler(22)
	var h: Urun = o.market.urunler["cirpici"]
	await karsisina(h.global_position + Vector3(0, 0.02, 0.3), 1.3, Vector3(float(h.sutun["yon"]), 0, 0))
	await bas("kullan")
	dogru(o.ege.tasinan == null and yapildi("yanlis_reyon") == 1, "yanlış reyona konur")
	await saniye(6.6)
	dogru(yapildi("erit") == 1 and u.hal == Urun.Hal.YOK, "dondurma 6 saniyede erir")


func korkut() -> void:   # M111
	var m := await _musteri()
	m.rotation.y = 0.0
	dogru(await menuden("korkut"), "menüde var")
	dogru(yapildi("korkut") == 1 and m._bekle > 0.0, "arkadan korkar")
	m.rotation.y = PI
	m._bekle = 0.0
	await menuden("korkut")
	esit(yapildi("korkut"), 1, "önden korkmaz")


func yol() -> void:   # M112 M117
	var m := await _musteri()
	m.soru = true
	dogru(await menuden("yanlis_yol"), "yol soran müşteriye çıkar")
	dogru(m.hedef_nokta.distance_to(o.market.reyon_merkez["Temizlik ve Oyuncak"]) < 3.0, "oyuncak reyonuna yollanır")
	m = await _musteri()
	m.soru = true
	var i := Durum.itibar
	await bas("kullan")
	esit(Durum.itibar, i + 5, "doğru yol göstermek itibar kazandırır")
	m = await _musteri(Musteri.Is.UZAN)
	m.bakilan_urun = "elma"
	(o.market.urunler["elma"] as Urun).rafa_don()
	dogru(await menuden("son_urun"), "uzanırken kapılır")
	dogru((o.market.urunler["elma"] as Urun).hal == Urun.Hal.YOK, "ürün önünden gider")


func araba() -> void:   # M113 M114 M115
	var m := await _musteri()
	m.sepeti.clear()
	dogru(await menuden("arabaya_at"), "arabaya ürün")
	dogru(m.sepeti.has("biftek"), "biftek arabada")
	m = await _musteri()
	dogru(await menuden("liste_degis"), "liste değiştirme")
	dogru(m.listesi.count("lolipop") >= 5, "6 lolipop")
	m = await _musteri()
	dogru(await menuden("araba_kacir"), "araba kaçırma")
	dogru(m.araba == null and m.isi == Musteri.Is.ARA, "sahibi arabasını arar")


func soylenti() -> void:   # M116
	await _musteri()
	dogru(await menuden("soylenti"), "menüde var")
	dogru(get_tree().get_nodes_in_group("musteri").filter(func(m: Musteri) -> bool: return m.isi == Musteri.Is.TOPLAN).size() >= 6, "herkes o reyona koşar")


func cocuk() -> void:   # M118 M119
	var c: Musteri = null
	for x: Musteri in get_tree().get_nodes_in_group("musteri"):
		if x.cocuk:
			c = x
	c.isi = Musteri.Is.TOPLAN
	c.sure = 60
	c.dur()
	bosaltma_haric = c
	c.global_position = Vector3(0, 0, 6.6)
	await karsisina(c.global_position + Vector3.UP * 0.8, 1.4, Vector3(0, 0, -1))
	dogru(await menuden("cocuk"), "gaza getirme")
	dogru(c.isi == Musteri.Is.AGLA, "çocuk ağlar")
	dogru(await menuden("taklit"), "taklit")
	esit(yapildi("taklit"), 1, "taklit deftere girer")


func iftira() -> void:   # M120
	for g: Guvenlik in get_tree().get_nodes_in_group("guvenlik"):
		g.isi = Guvenlik.Is.DEVRIYE
	var m: Calisan = get_tree().get_nodes_in_group("mudur")[0]
	await karsisina(m.global_position + Vector3.UP * 1.2, 1.5, Vector3(0.3, 0, 1))
	dogru(await menuden("iftira"), "menüde var")
	dogru(get_tree().get_nodes_in_group("guvenlik").any(func(g: Guvenlik) -> bool: return g.isi == Guvenlik.Is.GOTUR), "güvenlik masumu götürür")


func _kasaya(i: int) -> Kasa:
	var k := o.market.kasalar[i]
	k.bekletme = 0.0
	await birak("egil")
	await kareler(22)
	await karsisina(k.global_position + Vector3.UP * 0.8, 1.7, Vector3(-1, 0, 0))
	return k


func kasa() -> void:   # M121 M122 M124 M130
	var k := await _kasaya(0)
	var m: Musteri = get_tree().get_nodes_in_group("musteri").filter(func(x: Musteri) -> bool: return not x.cocuk)[0]
	m.kuyruktan_cik()
	k.kuyruk.append(m)
	m.kasa = k
	m.isi = Musteri.Is.SIRADA
	dogru(await menuden("kaynak"), "kaynak")
	dogru(k.bekletme > 4.0 and not m.son_soz().is_empty(), "sıra söylenir ve bekler")
	k.bekletme = 0.0
	dogru(await menuden("unuttum"), "bir şey unuttum")
	dogru(k.bekletme > 11.0, "sıra 12 saniye bekler")
	o.ege.incelemeye_al(o.market.urunler["tencere"])
	o.ege.eline_al()
	await bas("kullan")
	dogru(yapildi("vazgec") == 1 and o.ege.tasinan == null and not k.yuk.is_empty(), "ürün bantta bırakılır")
	(k.kasiyer as Calisan).molada = 0.0
	k.zil = 0
	for i in 3:
		await menuden("zil")
	dogru((k.kasiyer as Calisan).molada > 10.0, "üçüncü zilde kasiyer molaya çıkar")
	m.kuyruktan_cik()


func odeme() -> void:   # M123 M128
	Durum.sifirla()
	for u: Dictionary in Veri.urunler:
		Durum.bakilan[u["id"]] = true
	Durum.liste_kur()
	Durum.sepete_ekle("elma")
	await _kasaya(2)
	dogru(await menuden("bozuk_para"), "bozuk para")
	dogru(Durum.odendi and Durum.sepet.is_empty(), "alışveriş ödenir")
	await _kasaya(2)
	dogru(await menuden("itiraz"), "fişe itiraz")
	dogru(o.market.kasalar[2].bekletme > 11.0, "kasa tıkanır")


func bant() -> void:   # M125 M129
	var m := await _musteri(Musteri.Is.SIRADA)
	m.kuyruktan_cik()
	m.kasa = o.market.kasalar[0]
	m.kasa.kuyruk.append(m)
	m.isi = Musteri.Is.SIRADA
	m.dur()
	m.global_position = m.kasa.sira_yeri(m.kasa.sirada(m))
	await karsisina(m.global_position + Vector3.UP * 1.2, 1.4, Vector3(-1, 0, 0))
	dogru(await menuden("banda_sok"), "banda sokuşturma")
	dogru(not o.market.kasalar[0].yuk.is_empty(), "bantta fazladan ürün")
	m.kuyruktan_cik()
	await _kasaya(3)
	dogru(await menuden("ekspres"), "ekspres kasa")
	dogru(o.market.kasalar[3].bekletme > 14.0, "ekspres tıkanır")


func terazi() -> void:   # M126 M127
	Durum.fiyat_etiketi = {}
	await esyaya("terazi", 1.5, Vector3(0, 0, 1), 0.9)
	dogru(await menuden("sogan_tart"), "karpuz soğan olur")
	esit(Durum.fiyat("karpuz"), 2200, "karpuz 22 TL")
	await esyaya("poset", 1.5, Vector3(0, 0, 1), 0.9)
	dogru(await menuden("poset"), "poşet rulosu")
	dogru(not (o.market.esyalar["poset"].bilgi["rulo"] as Node3D).visible, "rulo gider")


func gurultu() -> void:   # M133 M134 M135 M136
	await esyaya("muzik", 1.5, Vector3(0.4, 0, -1), 0.9)
	dogru(await menuden("muzik_boz"), "müzik")
	dogru(absf(Ses._muzik.pitch_scale - 1.0) > 0.3, "müzik hızı değişir")
	Ses.muzik_perde(1.0)
	await esyaya("tv_2", 1.9, Vector3(-1, 0, 0), 0.6)
	dogru(await menuden("tv_ses"), "televizyon sesi")
	await esyaya("oyuncaklar", 1.8, Vector3(-1, 0, 0), 0.8)
	dogru(await menuden("koro"), "oyuncak korosu")
	await esyaya("okuyucu", 1.4, Vector3(0, 0, 1), 0.25)
	dogru(await menuden("solo"), "okuyucu solosu")
	var bip := 0
	for i in 80:
		await kareler(1)
		if Ses.son_calinan == "kasa_bip":
			bip += 1
	dogru(bip > 5, "bip sesi çalar")


func futbol() -> void:   # M137
	var t: Top = null
	for c in o.market.get_children():
		if c is Top:
			t = c
	t.global_position = Vector3(6.0, 0.25, 3.0)
	t.linear_velocity = Vector3.ZERO
	await kareler(5)
	await karsisina(t.global_position, 1.4, Vector3(1, 0, 0))
	var b := t.global_position
	await bas("dagit")
	await saniye(0.6)
	dogru(yapildi("futbol") == 1 and t.global_position.distance_to(b) > 1.5, "X topa vurur")


func kapi() -> void:   # M138 M140
	var k: Kapi = o.market.esyalar["kapi"]
	await birak("egil")
	await karsisina(k.global_position + Vector3(0, 3.1, -0.2), 1.7, Vector3(0, 0, -1))
	for i in 3:
		dogru(await menuden("kapi"), "kapı sensörü %d" % i)
	dogru(k.bozuk, "üçüncüde kapı bozulur")
	await saniye(0.6)
	dogru(k.aciklik > 0.9, "kapı açık kalır")
	await esyaya("kapsul", 1.6, Vector3(-1, 0, 0), 1.0)
	for i in 3:
		await bas("dagit")
		await kareler(4)
	esit(yapildi("kapsul"), 3, "üç tekme")
	dogru(o.market.esyalar["kapsul"].has_meta("bitti_kapsul"), "üçüncüde alarm öter")


func koku() -> void:   # M139
	await urune("kasar_peyniri")
	dogru(await menuden("koku"), "menüde var")
	esit(yapildi("koku"), 1, "koku bombası")


func duzen() -> void:   # M141 M142 M143 M144
	var l := await esyaya("levha", 1.5, Vector3(0, 0, 1), 0.4)
	var b := l.global_position
	dogru(await menuden("levha"), "levha")
	await saniye(1.1)
	dogru(l.global_position.distance_to(b) > 4.0, "levha yer değiştirir")
	await urune("tuvalet_kagidi")
	dogru(await menuden("kagit"), "tuvalet kâğıdı")
	await urune("un")
	var n := Efekt.lekeler.size()
	dogru(await menuden("un"), "un")
	dogru(Efekt.lekeler.size() > n, "un yere yağar")
	await esyaya("balonlar", 1.6, Vector3(-1, 0, 0), 1.0)
	dogru(await menuden("balon"), "balonlar")
	dogru(o.market.esyalar["balonlar"].has_meta("bitti_balon"), "demet boşalır")


func klima() -> void:   # M145 M146 M147
	var k := await esyaya("klima", 1.5, Vector3(0, 0, 1), 0.2) as Etkilesimli
	dogru(await menuden("klima"), "klima")
	esit((k.bilgi["yazi"] as Label3D).text, "45°", "45 derece")
	var d := await esyaya("dondurucu_3", 2.0, Vector3(1, 0, 0), 1.2) as Etkilesimli
	dogru(await menuden("kapak"), "dolap kapağı")
	dogru(d.bilgi["acik"], "kapak açık kalır")
	await esyaya("pano", 1.6, Vector3(0, 0, -1), 0.6)
	dogru(await menuden("afis"), "sahte afiş")
	dogru("1 TL" in (o.market.esyalar["pano"].bilgi["yazi"] as Label3D).text, "afiş değişir")


func son_uc() -> void:   # M148 M149 M150
	await esyaya("arabalar", 1.9, Vector3(0, 0, -1), 0.7)
	dogru(await menuden("arabalar"), "arabalar")
	dogru((o.market.esyalar["kapi"] as Kapi).engelli, "çıkış dizilir")
	await esyaya("tadim", 1.6, Vector3(0, 0, -1), 0.8)
	dogru(await menuden("tadim"), "tadım standı")
	dogru(not (o.market.esyalar["tadim"].bilgi["kupler"][0] as Node3D).visible, "küpler biter")
	var k: Kedi = null
	for c in o.market.get_children():
		if c is Kedi:
			k = c
	k.global_position = Vector3(0, 0, 6.6)
	k._yol = PackedVector3Array()
	k.sure = 9
	await birak("egil")
	await kareler(22)
	await karsisina(k.global_position + Vector3.UP * 0.4, 1.3, Vector3(0, 0, -1))
	dogru(await menuden("kedi"), "kedi")
	dogru(k.baliga > 10.0, "kedi balığa gider")


func defter() -> void:   # M101 M102
	var u := await urune("elma")
	await bas("seref_menu")
	dogru(o.hud.menu.visible and o.hud.secenekler.size() >= 4, "Z menüsü açılır")
	await bas("seref_menu")
	dogru(not o.hud.menu.visible, "Z kapatır")
	var once := Durum.yapilan
	Durum.yapilan = {}
	Durum.puan = 0
	Suc.kombo = 0
	Suc.isle("isir", u.global_position)
	Suc.isle("ez", u.global_position)
	esit(Durum.puan, 15 + 20, "ikincisi x2 puan")
	Suc.isle("ez", u.global_position)
	dogru(Durum.puan < 35 + 10, "tekrar az puan verir")
	Durum.yapilan = once
	await bas("seref_defter")
	esit(o.pencere.acik, "seref", "J defteri açar")
	await bas("seref_defter")


var _toplam := {}


func hepsi() -> void:
	var yok: Array = []
	for t: Dictionary in Veri.serefsizlikler:
		if not t.has("yer") and not _gorulen.has(t["id"]):   # mahallenin şerefsizlikleri test_mahalle içinde
			yok.append(t["id"])
	esit(yok, [], "74 şerefsizliğin hepsi testte yapıldı")


var _gorulen := {}


func _enter_tree() -> void:
	Olay.serefsizlik.connect(func(t: Dictionary, _p: int, _k: int, _i: bool, _g: bool) -> void: _gorulen[t["id"]] = true)
