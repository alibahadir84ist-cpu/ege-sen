extends TestTemel
## Gizlilik, güvenlik, itibar ve sonlar. (M45, M51-M60, M69-M80, M91-M100, M110)


func _ready() -> void:
	await yeni()
	await calistir([["M51 görüş alanı", gorus], ["M52 göz göstergesi", goz], ["M53 şüphe", suphe], ["M54 kamera görür", kamera], ["M56 sessiz yürüme", sessiz], ["M57 M59 kovalama ve yakalanma", kovala], ["M57 iz kaybettirme", iz], ["M58 dolap", dolap], ["M60 ihbar", ihbar],
		["M45 kapı alarmı", kapi_alarm], ["M69 M70 zarar ve kaos", zarar], ["M71 M72 M73 itibar", itibar], ["M74 M75 itibar etkileri", etki], ["M76 M77 afiş ve selam", afis], ["M78 M79 iyilik ve zararı ödeme", iyilik], ["M80 görülmeyen suç", gorulmeyen],
		["bakılmadan satın alınamıyor", kilit], ["ürünler hep geri dönüyor", geri], ["M91-M100 M110 son seçimi", son_secimi], ["sonlar oynanıyor", son_ekrani], ["M93 kapıdan ganimetle çıkış", cikis]])


func _guvenlik() -> Guvenlik:
	var l := get_tree().get_nodes_in_group("guvenlik")
	for g: Guvenlik in l.slice(1):
		g.gorus = false
		g.isi = Guvenlik.Is.OYALAN
		g.sure = 999
		g.dur()
		g.global_position = Vector3(19, 0, -12)
	var g: Guvenlik = l[0]
	g.gorus = true
	g.kayma = 0.0
	g.isi = Guvenlik.Is.OYALAN
	g.sure = 999
	g.dur()
	return g


func _sahne(uzak := 5.0) -> Guvenlik:
	await yalniz()
	Durum.sifirla()
	o.hud.yenile()
	var g := _guvenlik()
	bosalt(Vector3(0, 0, 6.5))
	o.ege.dolaptan_cik()
	o.ege.isinlan(Vector3(0, 0.02, 6.4), PI)
	g.global_position = Vector3(0, 0, 6.4) + Vector3(-uzak, 0, 0)
	g.rotation.y = PI / 2
	g.reset_physics_interpolation()
	await kareler(3)
	return g


func gorus() -> void:   # M51
	var g := await _sahne()
	dogru(g.gorur_mu(o.ege.global_position, 1.0), "önündekini görür")
	g.rotation.y = -PI / 2
	dogru(not g.gorur_mu(o.ege.global_position, 1.0), "arkasını görmez")
	g.global_position = Vector3(-6, 0, 1)
	o.ege.isinlan(Vector3(0, 0.02, 1))
	g.rotation.y = PI / 2
	await kareler(2)
	dogru(not g.gorur_mu(o.ege.global_position, 1.0), "rafın arkasını görmez")
	g.global_position = Vector3(-20, 0, 6.4)
	o.ege.isinlan(Vector3(0, 0.02, 6.4))
	await kareler(2)
	dogru(not g.gorur_mu(o.ege.global_position, 1.0), "çok uzağı görmez")


func goz() -> void:   # M52
	var g := await _sahne()
	await kareler(3)
	dogru(Suc.goruluyor and "GÖRÜLÜYORSUN" in o.hud.goz.text, "göz açılır")
	g.rotation.y = -PI / 2
	await kareler(3)
	dogru(not Suc.goruluyor and "Kimse" in o.hud.goz.text, "göz kapanır")


func suphe() -> void:   # M53
	var g := await _sahne()
	Suc.isle("ye")
	var s := Durum.suphe
	dogru(s >= 18.0, "görülen suç şüphe artırır (%.0f)" % s)
	g.rotation.y = -PI / 2
	await saniye(2.0)
	dogru(Durum.suphe < s - 4.0, "görülmeyince düşer")
	Durum.suphe = 50.0
	g.isi = Guvenlik.Is.DEVRIYE
	g.rotation.y = PI / 2
	g.sure = 9
	await kareler(4)
	esit(g.isi, Guvenlik.Is.IZLE, "40'ta izler")
	Durum.suphe = 90.0
	await kareler(4)
	esit(g.isi, Guvenlik.Is.KOVALA, "75'te kovalar")


func kamera() -> void:   # M54
	await _sahne()
	_guvenlik().gorus = false
	var k := o.market.kameralar[1]
	k.kor = false
	var on := Vector3(sin(k.merkez_aci), 0, cos(k.merkez_aci))
	o.ege.isinlan(Vector3(k.global_position.x, 0.02, k.global_position.z) + on * 3.5)
	k._t = 0.0
	await kareler(3)
	dogru(k.gorur_mu(o.ege.global_position, 1.0), "kamera önündekini görür")
	Suc.isle("cebe")
	dogru(Durum.suphe > 40.0, "gördüğünü bildirir")
	k.kor = true
	dogru(not k.gorur_mu(o.ege.global_position, 1.0), "kör kamera görmez")


func sessiz() -> void:   # M56
	var g := await _sahne(8.0)
	dogru(Suc.gorenler().has(g), "ayakta 8 metreden görülür")
	await tut("egil")
	await kareler(30)
	dogru(not Suc.gorenler().has(g), "eğilince görülmez")
	await birak("egil")
	await kareler(30)


func kovala() -> void:   # M57 M59
	var g := await _sahne(6.0)
	Durum.cebe_koy("bal")
	Durum.kasa_nakit = 24000
	Durum.para = 124000
	Durum.suphe = 100.0
	g.kovala()
	var kac := [0]
	var f := func(n: int) -> void: kac[0] = n
	Olay.yakalandi.connect(f)
	for i in 300:
		await kareler(1)
		if kac[0] > 0:
			break
	Olay.yakalandi.disconnect(f)
	esit(kac[0], 1, "güvenlik koşup yakalar")
	dogru(Durum.cep.is_empty() and Durum.kasa_nakit == 0, "cep boşalır")
	esit(Durum.para, 80000, "nakit geri alınır, 200 TL ceza")
	esit(Durum.itibar, -15, "itibar düşer")
	dogru(not o.bitti and not o.kovalaniyor(), "ilkinde oyun sürer")


func iz() -> void:   # M57
	var g := await _sahne(6.0)
	Durum.suphe = 100.0
	g.kovala()
	await kareler(10)
	o.ege.isinlan(Vector3(18.5, 0.02, -2))
	g.global_position = Vector3(-18, 0, 6)
	var b := false
	for i in 700:
		await kareler(1)
		if g.isi != Guvenlik.Is.KOVALA:
			b = true
			break
	dogru(b, "görmeyince kovalamayı bırakır")


func dolap() -> void:   # M58
	await _sahne()
	_guvenlik().gorus = false
	Durum.suphe = 80.0
	await esyaya("dolap", 1.8, Vector3(0, 0, 1), 1.2)
	await bas("kullan")
	dogru(Suc.saklaniyor and o.ege.dolapta != null and not o.ege.visible, "E dolaba sokar")
	await saniye(2.0)
	dogru(Durum.suphe < 58.0, "şüphe hızla düşer (%.0f)" % Durum.suphe)
	dogru(Suc.gorenler().is_empty(), "dolapta görülmez")
	await bas("kullan")
	dogru(not Suc.saklaniyor and o.ege.visible, "E çıkarır")


func ihbar() -> void:   # M60
	var g := await _sahne(9.0)
	g.gorus = false
	var m: Musteri = get_tree().get_nodes_in_group("musteri").filter(func(x: Musteri) -> bool: return not x.cocuk)[0]
	m.kuyruktan_cik()
	m.visible = true
	m.isi = Musteri.Is.GEZ
	m.dur()
	m.gorus = true
	m.global_position = o.ege.global_position + Vector3(3, 0, 0)
	m.rotation.y = -PI / 2
	m.kayma = 0.0
	await kareler(1)
	m.isi = Musteri.Is.GEZ
	Suc.isle("supur")
	esit(m.isi, Musteri.Is.IHBAR, "gören müşteri ihbara koşar")
	var s := Durum.suphe
	m.gorus = false
	for i in 600:
		await kareler(1)
		if m.isi != Musteri.Is.IHBAR:
			break
	dogru(m.isi != Musteri.Is.IHBAR and Durum.suphe > 20.0, "güvenliğe haber verir (%.0f, %.0f)" % [s, Durum.suphe])


func kapi_alarm() -> void:   # M45
	var g := await _sahne()
	g.isi = Guvenlik.Is.DEVRIYE
	Durum.cebe_koy("biftek")
	o.ege.isinlan(Vector3(12, 0.02, 14.6), PI)
	await tut("ileri")
	await saniye(0.45)
	await birak("ileri")
	dogru(Durum.suphe > 90.0 and o.kovalaniyor(), "etiketli ürün alarmı öttürür")
	await _sahne()
	o.remove_meta("oten") if o.has_meta("oten") else null
	Durum.cebe_koy("biftek")
	Durum.cep[0]["etiketli"] = false
	o.ege.isinlan(Vector3(12, 0.02, 15.0), PI)
	await tut("ileri")
	await saniye(0.35)
	await birak("ileri")
	dogru(Durum.suphe < 5.0, "etiketi sökülen ürün geçer")


func zarar() -> void:   # M69 M70
	await _sahne()
	Durum.zarar_ekle(130000)
	dogru(o.kaos() == 1 and "Zarar: 1.300 TL" in o.hud.cep_yazi.text, "zarar sayılır, kaos 1")
	var m := get_tree().get_nodes_in_group("musteri")
	for x: Musteri in m:
		if not x.cocuk:
			x.kuyruktan_cik()
			x.visible = true
			x.isi = Musteri.Is.TOPLAN
			x.sure = 9
			x.global_position = o.ege.global_position + Vector3(2, 0, 0)
	Durum.zarar_ekle(130000)
	dogru(m.filter(func(x: Musteri) -> bool: return x.isi == Musteri.Is.KAC).size() >= 6, "müşteriler panikle kaçar")
	for x: Musteri in m:
		x._bastan_basla()


func itibar() -> void:   # M71 M72 M73
	await _sahne()
	for k: Array in [[70, "Market Efsanesi"], [30, "Sevilen"], [0, "Sıradan Müşteri"], [-30, "Sabıkalı"], [-80, "Market Belası"]]:
		Durum.itibar = k[0]
		esit(Durum.kademe(), k[1], "kademe %d" % k[0])
	Durum.itibar = 95
	Durum.itibar_ekle(50, "çok iyi")
	esit(Durum.itibar, 100, "üst sınır 100")
	Durum.itibar_ekle(-500, "çok kötü")
	esit(Durum.itibar, -100, "alt sınır -100")
	dogru(Durum.defter[0][0] == "çok kötü" and int(Durum.defter[0][1]) == -200, "itibar defterine nedeni yazılır")
	dogru("-100" in o.hud.itibar_yazi.text, "ekranda görünür")


func etki() -> void:   # M74 M75
	await _sahne()
	Durum.itibar = 0
	var d := Durum.dikkat()
	Durum.itibar = -80
	dogru(Durum.dikkat() > d + 0.3, "düşük itibarda güvenlik daha dikkatli")
	Durum.itibar = 80
	dogru(Durum.dikkat() < d - 0.3, "yüksek itibarda daha rahat")
	Durum.sepet = ["bal"]
	esit(Durum.sepet_toplami(), 21600, "Efsane %10 indirim")
	Durum.itibar = -80
	esit(Durum.sepet_toplami(), 28800, "Bela %20 zam")
	Durum.sepet = []


func afis() -> void:   # M76 M77
	await _sahne()
	Durum.itibar_ekle(-45, "deneme")
	esit(o._afisler.size(), 4, "-40'ta 4 afiş asılır")
	var m: Musteri = get_tree().get_nodes_in_group("musteri")[0]
	m.soru = false
	m.kullan(o.ege)
	dogru(m.son_soz() in Veri.sozler["selam_kotu"], "müşteri söylenir")
	Durum.itibar_ekle(90, "deneme")
	esit(o._afisler.size(), 0, "itibar düzelince afişler iner")
	m.kullan(o.ege)
	dogru(m.son_soz() in Veri.sozler["selam_iyi"], "müşteri selam verir")


func iyilik() -> void:   # M78 M79 M174
	await _sahne()
	var l := Efekt.leke(Vector3(0, 0, 7.6), Color.RED, 1.2)
	await karsisina(l.global_position, 1.1, Vector3(0, 0, -1))
	await bas("kullan")
	esit(Durum.itibar, 3, "leke silmek +3")
	Durum.zarar = 60000
	var md: Calisan = get_tree().get_nodes_in_group("mudur")[0]
	await karsisina(md.global_position + Vector3.UP * 1.2, 1.5, Vector3(0.3, 0, 1))
	await bas("kullan")
	esit(o.pencere.acik, "secim", "müdürle konuşulur")
	var b := o.pencere.find_children("*", "Button", true, false).filter(func(x: Button) -> bool: return "Zararı öde" in x.text)
	dogru(b.size() == 1, "zararı ödeme seçeneği")
	if b.size() == 1:
		(b[0] as Button).pressed.emit()
		dogru(Durum.zarar == 0 and Durum.para == 40000 and Durum.itibar > 10, "zarar kapanır, itibar artar")


func gorulmeyen() -> void:   # M80
	var g := await _sahne()
	g.gorus = false
	await kareler(2)
	Suc.isle("supur")
	dogru(Durum.itibar == 0 and Durum.suphe < 1.0 and Durum.tetik == 1, "kimse görmezse itibar düşmez, güvenlik tetiklenir")
	g.gorus = true
	g.rotation.y = PI / 2
	await kareler(2)
	Suc.isle("supur")
	dogru(Durum.itibar < 0, "görülürse düşer")


func kilit() -> void:
	await _sahne()
	for u: Dictionary in Veri.urunler.slice(0, 119):
		Durum.bakilan[u["id"]] = true
	esit(Durum.bakilan.size(), 119, "119 / 120")
	for t: Dictionary in Veri.serefsizlikler:
		Durum.yapilan[t["id"]] = 1
	await urune("sosisli_sandvic")
	await bas("satin_al")
	await birak("egil")
	await esyaya("kendin_ode_0", 1.6, Vector3(0, 0, -1), 0.9)
	await bas("kullan")
	Durum.sepet = ["elma"]
	dogru(not Durum.ode() and Durum.alinan.is_empty(), "hiçbir ödeme yolu açılmaz")
	var k := o.market.kasalar[0]
	dogru(not o.seref.esya_isi.secenek(k).has("bozuk_para"), "bozuk para da kilidi açmaz")
	Durum.sepet = []
	Durum.itibar = 100
	await urune("sosisli_sandvic")
	await bas("satin_al")
	esit(Durum.sepet.size(), 0, "itibar 100 bile kilidi açmaz")
	await birak("egil")


func geri() -> void:
	await _sahne()
	for id: String in o.market.urunler:
		var u: Urun = o.market.urunler[id]
		if randf() < 0.5:
			u.kaybol()
		else:
			o.market.bolme_supur(id)
	await saniye(15.0)
	var n := o.market.urunler.values().filter(func(u: Urun) -> bool: return u.hal != Urun.Hal.RAFTA).size()
	esit(n, 0, "yağmalanan 120 ürün rafa döner")


func son_secimi() -> void:   # M91 M92 M93 M94 M95 M96 M97 M98 M99 M100 M110
	await _sahne()
	var hepsi := func() -> void:
		for u: Dictionary in Veri.urunler:
			Durum.bakilan[u["id"]] = true
	var liste := func() -> void:
		hepsi.call()
		Durum.liste = ["elma"]
		Durum.alinan = ["elma"]
	Durum.sifirla()
	esit(o.son_sec(), "bos", "hiçbir şey yapmadan")
	hepsi.call()
	esit(o.son_sec(), "bakiyordum", "120 ürüne bakıp almadan")
	liste.call()
	esit(o.son_sec(), "durust", "ödeyip çıkınca")
	Durum.itibar = 60
	esit(o.son_sec(), "efsane", "itibar 60 ile ödeyince")
	Durum.sifirla()
	Durum.cebe_koy("elma")
	esit(o.son_sec(), "kucuk_isler", "az ganimet")
	for i in 3:
		Durum.cebe_koy("biftek")
	Durum.kasa_nakit = 48000
	esit(o.son_sec(), "usta_hirsiz", "1.500 TL ganimet")
	Durum.yakalanma = 1
	esit(o.son_sec(), "kucuk_isler", "yakalanan usta olamaz")
	for t: Dictionary in Veri.serefsizlikler.slice(0, 40):
		Durum.yapilan[t["id"]] = 1
	esit(o.son_sec(), "bas_serefsiz", "40 çeşit şerefsizlik")
	(get_tree().get_nodes_in_group("guvenlik")[0] as Guvenlik).isi = Guvenlik.Is.KOVALA
	esit(o.son_sec(), "kil_payi", "kovalanırken ganimetle")
	(get_tree().get_nodes_in_group("guvenlik")[0] as Guvenlik).isi = Guvenlik.Is.OYALAN


func _oynat(ad: String, is_: Callable) -> void:
	await yeni()
	await yalniz()
	await is_.call()
	await kareler(4)
	dogru(o.bitti and o.pencere.acik == "son", ad + " ekranı açılır")
	dogru(Durum.album.has(ad), ad + " albüme girer")


func son_ekrani() -> void:
	Durum.album = {}
	await _oynat("karakol", func() -> void:
		for i in 3:
			o.ege_yakalandi())
	await _oynat("kapandi", func() -> void: Durum.zarar_ekle(500000))
	await _oynat("iceride", func() -> void:
		Durum.saat = 1319.9
		await saniye(0.5))
	await _oynat("mudur", func() -> void:
		Durum.itibar = 80
		o.mudur_konus(get_tree().get_nodes_in_group("mudur")[0])
		await kareler(2)
		(o.pencere.find_children("*", "Button", true, false)[0] as Button).pressed.emit())
	var d := o.pencere.find_children("*", "Button", true, false)[0] as Button
	d.pressed.emit()
	await kareler(5)
	dogru(o.oynaniyor and not o.bitti and Durum.itibar == 0, "Yeni gün yeniden başlatır")


func cikis() -> void:   # M93
	await yeni()
	await yalniz()
	Durum.cebe_koy("elma")
	o.ege.isinlan(Vector3(12, 0.02, 15), PI)
	await saniye(0.2)
	await tut("ileri")
	for i in 240:
		await kareler(1)
		if o.ege.global_position.z > 20.5:
			break
	await birak("ileri")
	dogru(not o.bitti and o.disarida(), "bilgisayarda kapı mahalleye açılır, gün bitmez")
	o.bitir(o.son_sec())
	dogru(Durum.album.has("kucuk_isler"), "ganimetle eve dönünce son gelir")
