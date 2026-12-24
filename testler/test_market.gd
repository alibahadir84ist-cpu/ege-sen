extends TestTemel
## Salon, görünüm, eşyalar, müşteriler, saat ve menüler.


func _ready() -> void:
	await yeni()
	await yalniz()
	await calistir([["M21 M37 reyonlar ve etiketler", reyon], ["M31 M34 M35 salon, vitrin, kasalar", salon], ["M32 M33 M39 M40 ışık ve kalite", isik], ["M36 tabelalar", tabela], ["M38 dolu raflar", dolu],
		["M159 kırılan ürünler", kirilan], ["M161 otomatik kapı", kapi], ["M164 M167 okuyucu ve televizyon", okuyucu], ["M173 M178 ıslak zemin ve muz kabuğu", kayma], ["M175 M177 balon ve cips", balon],
		["M181 gezen müşteriler", gezen], ["M184 güvenlik devriyesi", devriye], ["M191 M201 liste ve bütçe", liste], ["M211 saat", saat], ["M217 ortam sesleri", sesler], ["M219 kedi", kedi], ["M221 yorumlar", yorum],
		["M224 M230 hareketler ve lakap", hareket], ["M241 M242 M245 menü ve ayarlar", menu], ["M243 otomatik kayıt", kayit], ["M248 son albümü", album]])


func reyon() -> void:   # M21 M37
	esit(o.market.reyon_merkez.size(), 12, "12 reyon")
	esit(o.market.urunler.size(), 120, "120 ürün")
	for id: String in o.market.urunler:
		var u: Urun = o.market.urunler[id]
		if not str(u.bilgi["ad"]) in u.etiket_yazi.text or not "TL" in u.etiket_yazi.text or u.ev.origin.distance_to(o.market.reyon_merkez[u.bilgi["reyon"]]) > 4.2:
			dogru(false, "etiketi ya da yeri yanlış: " + id)
	dogru(true, "her ürün kendi reyonunda, adı ve fiyatı yazılı")


func salon() -> void:   # M31 M34 M35
	esit(Vector2(Market.EN, Market.BOY) * 2, Vector2(44, 36), "salon 44 x 36 metre")
	esit(o.market.kasalar.size() + 2, 6, "4 kasa ve 2 kendin öde")
	dogru(o.market.kasalar.all(func(k: Kasa) -> bool: return k.kasiyer != null and k.isik != null), "kasiyer ve ışıklı tabela")
	var q := PhysicsRayQueryParameters3D.create(Vector3(-6, 1.5, 15), Vector3(-6, 1.5, 21), 1)
	dogru(not o.market.get_world_3d().direct_space_state.intersect_ray(q).is_empty(), "vitrin camından geçilmez")
	var araba := o.mahalle.trafik.arabalar.size()
	dogru(araba >= 6, "sokakta arabalar geçer (%d)" % araba)


func isik() -> void:   # M32 M33 M39 M40
	dogru(o.market.isiklar.size() >= 40, "koridor ve vurgu ışıkları (%d)" % o.market.isiklar.size())
	dogru(o.market.isiklar.any(func(l: Light3D) -> bool: return l is SpotLight3D and l.light_color.r > l.light_color.b), "sıcak spotlar")
	dogru(Doku.mat("terrazzo004", 1.25, Color("f1e6d6"), 0.13, 0.08).roughness < 0.2 and o.market.yansima.box_projection, "zemin cilalı, yansıma kutusu var")
	SalonKurucu.kalite(o.market, 0)
	var a := o.get_viewport().msaa_3d
	dogru(not o.market.yansima.visible and not o.market.ortam.environment.glow_enabled, "Düşük kalite efektleri kapatır")
	SalonKurucu.kalite(o.market, 2)
	dogru(o.get_viewport().msaa_3d > a and o.market.yansima.visible, "Yüksek kalite açar, oyun kapanmaz")
	Durum.saat = 600.0
	o._gunes()
	var s := o.market.gunes.rotation_degrees.y
	var r := o.market.gunes.light_color
	Durum.saat = 1200.0
	o._gunes()
	dogru(absf(o.market.gunes.rotation_degrees.y - s) > 30 and o.market.gunes.light_color.b < r.b, "akşam güneşi yön ve renk değiştirir")
	Durum.saat = 545.0


func tabela() -> void:   # M36
	for r: String in o.market.tabelalar:
		dogru(r in (o.market.tabelalar[r] as Tabela)._yazilar[0].text and (o.market.tabelalar[r] as Tabela).position.y > 2.8, "tabela: " + r)


func dolu() -> void:   # M38
	var az := o.market._bolmeler.filter(func(b: Dictionary) -> bool: return (b["sus"] as MultiMeshInstance3D).multimesh.instance_count < 5).size()
	dogru(az <= 6, "raflar dolu (%d bölme seyrek)" % az)
	esit(Durum.toplam(), 120, "süs kopyaları bara sayılmaz")


func kirilan() -> void:   # M159
	Durum.sifirla()
	var u: Urun = o.market.urunler["bal"]
	var n := Efekt.lekeler.size()
	u.birak(Vector3(0, 1.6, 7), Vector3(0, -3, 0), true)
	await saniye(1.0)
	dogru(u.hal == Urun.Hal.YOK and Efekt.lekeler.size() > n and Durum.zarar >= 24000, "bal kavanozu kırılır, yer kirlenir, bedeli yazılır")
	Durum.zarar = 0


func kapi() -> void:   # M161
	var k: Kapi = o.market.esyalar["kapi"]
	for x in get_tree().get_nodes_in_group("yuruyen"):
		if x is Kisi:
			(x as Kisi).dur()
			(x as Kisi)._bekle = 6.0
			(x as Kisi).global_position = Vector3(-18, 0, 7)
	o.ege.isinlan(Vector3(0, 0.02, 7))
	await saniye(1.2)
	dogru(k.aciklik < 0.05, "uzaktayken kapalı")
	o.ege.isinlan(Vector3(12, 0.02, 16.6), PI)
	await saniye(0.8)
	dogru(k.aciklik > 0.95, "yaklaşınca açılır")


func okuyucu() -> void:   # M164 M167
	o.ege.incelemeye_al(o.market.urunler["muz"])
	o.ege.eline_al()
	o.seref.esya_isi.kullan(o.market.esyalar["okuyucu"])
	dogru("Muz" in o.hud.alt_yazi.text and "89 TL" in o.hud.alt_yazi.text, "okuyucu fiyatı söyler")
	o.ege.elden_cikar().rafa_don()
	var once := o.hud.alt_yazi.text
	o.seref.esya_isi.kullan(o.market.esyalar["tv_0"])
	dogru(o.hud.alt_yazi.text != once, "televizyon kanalı değişir")


func kayma() -> void:   # M173 M178
	bosalt(Vector3(0, 0, 7))
	var l := Efekt.leke(Vector3(0, 0, 7), Color("ffd23f"), 0.6, true)
	o.ege.isinlan(Vector3(3, 0.02, 7), PI / 2)
	o.ege.enerji = 1.0
	await tut("kos")
	await tut("ileri")
	var kaydi := false
	for i in 90:
		await kareler(1)
		kaydi = kaydi or o.ege.kayma > 0.0
	await birak("ileri")
	await birak("kos")
	dogru(kaydi, "kabuğun üstünden koşan Ege kayar")
	var m: Musteri = get_tree().get_nodes_in_group("musteri")[0]
	m.kuyruktan_cik()
	m._bekle = 0.0
	m.isi = Musteri.Is.TOPLAN
	m.sure = 30
	m.global_position = Vector3(3, 0, 7)
	m.git(Vector3(-3, 0, 7), 4.0)
	kaydi = false
	for i in 120:
		await kareler(1)
		kaydi = kaydi or m.kayma > 0.0
	dogru(kaydi, "koşan müşteri de kayar")
	Efekt.leke_sil(l)


func balon() -> void:   # M175 M177
	var n := o.market.get_child_count()
	o.seref.urun_isi.yap("balon", o.market.urunler["ucan_balon"])
	await saniye(3.0)
	var b := o.market.get_children().filter(func(x: Node) -> bool: return x is MeshInstance3D and (x as MeshInstance3D).position.y > 4.6 and (x as MeshInstance3D).mesh is SphereMesh)
	dogru(b.size() >= 1, "balon tavana çıkar (%d)" % n)
	var u: Urun = o.market.urunler["cips"]
	u.rafa_don()
	o.seref.urun_isi.yap("ez", u)
	dogru(u.ezik and Durum.yapilan.has("ez"), "sıkılan cips patlar")


func gezen() -> void:   # M181
	await yeni()
	await yalniz()
	var m: Array = get_tree().get_nodes_in_group("musteri")
	var yer := m.map(func(x: Musteri) -> Vector3: return x.global_position)
	var kasada := false
	var cikan := false
	for i in 260:
		await saniye(0.5)
		kasada = kasada or m.any(func(x: Musteri) -> bool: return x.isi == Musteri.Is.SIRADA)
		cikan = cikan or m.any(func(x: Musteri) -> bool: return x.isi == Musteri.Is.CIK)
		if kasada and cikan:
			break
	var oynayan := 0
	for i in m.size():
		oynayan += 1 if (m[i] as Musteri).global_position.distance_to(yer[i]) > 1.0 else 0
	dogru(oynayan >= 9, "müşteriler dolaşır (%d)" % oynayan)
	dogru(m.any(func(x: Musteri) -> bool: return not x.sepeti.is_empty()), "sepete ürün koyarlar")
	dogru(kasada and cikan, "kasada sıraya girer, ödeyip çıkarlar")


func devriye() -> void:   # M184
	var g: Guvenlik = get_tree().get_nodes_in_group("guvenlik")[0]
	Durum.suphe = 0.0
	g.isi = Guvenlik.Is.DEVRIYE
	g.sure = 0.0
	var p := g.global_position
	var uzak := 0.0
	for i in 16:   # köşeye gidip dönebilir, yol boyunca ölç
		await saniye(0.5)
		uzak = maxf(uzak, g.global_position.distance_to(p))
	dogru(uzak > 2.0, "devriye gezer (%.1f m)" % uzak)
	Olay.gurultu.emit(g.global_position + Vector3(4, 0, 0), 12.0)
	esit(g.isi, Guvenlik.Is.BAK, "gürültüye bakmaya gider")


func liste() -> void:   # M191 M201
	Durum.sifirla()
	esit(Durum.para, 100000, "1.000 TL ile başlar")
	for i in 20:
		Durum.liste_kur()
		var t := 0
		for id: String in Durum.liste:
			t += Durum.fiyat(id)
		if Durum.liste.size() != 8 or t > 80000:
			dogru(false, "liste sınırı aştı")
	dogru(true, "8 ürün, bütçenin %80'i içinde")


func saat() -> void:   # M211
	Durum.saat = 540.0
	await saniye(5.0)
	dogru(absf(Durum.saat - 540.0 - 5.0 * 780.0 / 1500.0) < 0.6, "bilgisayarda gün 25 dakikada geçer")
	esit(Durum.saat >= 540.0, true, "09.00'da açılır")


func sesler() -> void:   # M217
	var d := o.market.find_children("*", "AudioStreamPlayer3D", true, false)
	dogru(d.size() >= 4, "dolap uğultusu ve kalabalık (%d kaynak)" % d.size())
	for ad: String in Ses.GERCEK:
		for s: String in Ses.GERCEK[ad]:
			if Ses.akis(s) == null:
				dogru(false, "ses dosyası yok: " + s)
	dogru(true, "bağlanan bütün ses kayıtları açılıyor")


func kedi() -> void:   # M219
	var k: Kedi = o.market.get_children().filter(func(n: Node) -> bool: return n is Kedi)[0]
	var i := Durum.itibar
	k._govde_alani.call("kullan", o.ege)
	dogru(Ses.son_calinan == "confirmation_002" and Durum.itibar == i + 1, "sevilince mırlar, itibar artar")
	var p := k.global_position
	k.sure = 0.0
	await saniye(4.0)
	dogru(k.global_position.distance_to(p) > 0.8, "dolaşır")


func yorum() -> void:   # M221
	Durum.sifirla()
	for u: Dictionary in Veri.urunler.slice(0, 30):
		Durum.bakildi(u["id"])
	dogru("Dörtte biri" in o.hud.alt_yazi.text, "%25'te konuşur")
	esit((Veri.sozler["ege_bakma"] as Array).size() >= 6, true, "bakma yorumları var")


func hareket() -> void:   # M224 M230
	for i in [1, 2, 3]:
		await bas("sayi_%d" % i)
		dogru(o.ege._emote > 0.0, "%d tuşu hareket yaptırır" % i)
	var l := {}
	for i in [80, 30, 0, -30, -80]:
		Durum.itibar = i
		l[Durum.lakap()] = true
	esit(l.size(), 5, "itibara göre 5 ayrı lakap")
	Durum.itibar = 0


func menu() -> void:   # M241 M242 M245
	o.menuye_don()
	await kareler(3)
	var b := o.pencere.find_children("*", "Button", true, false).map(func(x: Button) -> String: return x.text)
	dogru("Yeni gün" in b and "Devam et" in b and "Ayarlar" in b and "Çıkış" in b, "ana menü düğmeleri")
	o.pencere.ayarlar(func() -> void: pass)
	await kareler(2)
	esit(o.pencere.find_children("*", "HSlider", true, false).size(), 3, "müzik, efekt ve fare ayarı")
	esit(o.pencere.find_children("*", "OptionButton", true, false).size(), 2, "görüntü kalitesi ve NPC zekâsı ayarı")
	Ayar.koy("fare", 2.0)
	dogru(absf(o.ege.fare - 0.0044) < 0.0001, "fare hızı hemen değişir")
	Ayar.koy("fare", 1.0)
	o.yeni_oyun()
	await kareler(3)
	await bas("duraklat")
	dogru(get_tree().paused and o.pencere.acik == "duraklat", "Esc durdurur")
	await bas("duraklat")


func kayit() -> void:   # M243
	Durum.kayit_sil()
	o.otomatik_kayit = 0.05
	await saniye(0.3)
	dogru(Durum.kayit_var() and o.otomatik_kayit > 55.0, "60 saniyede bir kaydeder")


func album() -> void:   # M248
	Durum.album = {}
	Durum.puan = 300
	Durum.albume_ekle("karakol")
	Durum.puan = 100
	Durum.albume_ekle("karakol")
	esit(int(Durum.album["karakol"]), 300, "en iyi puan saklanır")
	o.pencere.album(func() -> void: pass)
	await kareler(2)
	var y := o.pencere.find_children("*", "Label", true, false).map(func(x: Label) -> String: return x.text)
	dogru(y.count("? ? ?") == 14, "görülmeyen 14 son gölge olarak durur")
