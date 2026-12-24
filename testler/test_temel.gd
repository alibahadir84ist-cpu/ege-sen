extends TestTemel
## Yürüme, inceleme, bar, satın alma kilidi, kayıt, menüler. (M1-M20 ve ilgili çekirdek)


func _ready() -> void:
	await yeni()
	await yalniz()
	await calistir([["M1 yürüme ve bakma", m1], ["M2 koşma ve enerji", m2], ["M3 zıplama", m3], ["M4 eğilme", m4], ["M5 M6 yazı ve parlama", m5], ["M7 M8 M9 inceleme", m7],
		["M10 kamera", m10], ["M11 M12 M13 M14 bar ve kilit", m11], ["M15 M16 kart ve reyon barı", m15], ["M17 M18 M19 ipucu, defter, konsol", m17], ["M20 bar dolma anı", m20],
		["satın alma ve liste", alisveris], ["kayıt", kayit], ["menüler", menuler], ["120 ürüne ulaşılıyor", ulasim]])


func m1() -> void:   # M1
	var e := o.ege
	e.isinlan(Vector3(12, 0.02, 8))
	await kareler(5)
	var b := e.global_position
	await tut("ileri")
	await saniye(1.0)
	await birak("ileri")
	dogru(b.z - e.global_position.z > 2.6, "W ileri götürür")
	var y := e.rotation.y
	fare(200, 0)
	dogru(absf(e.rotation.y - y) > 0.2, "fare döndürür")
	e.isinlan(Vector3(20.5, 0.02, 13), -PI / 2)
	await tut("ileri")
	await saniye(1.2)
	await birak("ileri")
	dogru(e.global_position.x < 21.9 and e.global_position.y > -0.1, "duvardan geçilmez, yerden düşülmez")


func m2() -> void:   # M2
	var e := o.ege
	e.isinlan(Vector3(6, 0.02, 6.5), PI / 2)
	e.enerji = 1.0
	await tut("kos")
	await tut("ileri")
	await saniye(1.5)
	var hizli := Vector2(e.velocity.x, e.velocity.z).length()
	dogru(hizli > 5.5, "Shift hızlandırır (%.1f)" % hizli)
	dogru(e.enerji < 0.75, "enerji azalır")
	await birak("kos")
	await birak("ileri")
	var a := e.enerji
	await saniye(1.0)
	dogru(e.enerji > a, "enerji dolar")


func m3() -> void:   # M3
	await kareler(20)
	await bas("zipla")
	await saniye(0.25)
	dogru(o.ege.global_position.y > 0.4, "Boşluk zıplatır")
	await saniye(0.9)
	dogru(o.ege.is_on_floor(), "yere iner")


func m4() -> void:   # M4
	await tut("egil")
	await kareler(30)
	dogru(o.ege.egik and o.ege.kafa.position.y < 1.0, "Ctrl eğer")
	await birak("egil")
	await kareler(30)
	dogru(not o.ege.egik and o.ege.kafa.position.y > 1.5, "kalkar")
	var alt: Urun = null
	for id: String in o.market.urunler:
		if int((o.market.urunler[id] as Urun).sutun["kat"]) == 0:
			alt = o.market.urunler[id]
			break
	await karsisina(alt.global_position + Vector3.UP * 0.1, 1.3, Vector3(float(alt.sutun["yon"]), 0, 0))
	await bas("kullan")
	dogru(o.ege.incelenen == null, "alt raftaki ürün ayakta alınamaz")


func m5() -> void:   # M5 M6
	var u := await urune("elma")
	dogru(o.ege.hedef == u, "ürün hedeflenir")
	dogru("İncele" in o.ege.hedef_yazisi() and "Elma" in o.ege.hedef_yazisi(), "etkileşim yazısı")
	dogru(u.gorsel.material_overlay != null, "parlar")


func m7() -> void:   # M7 M8 M9
	var u := await urune("muz")
	await bas("kullan")
	dogru(o.ege.incelenen == u and o.ege.elde.visible and not u.visible, "E ürünü yaklaştırır")
	var b := o.ege.elde.basis
	fare(120, 40)
	await kareler(3)
	dogru(not o.ege.elde.basis.is_equal_approx(b), "fare ürünü çevirir")
	var y := o.ege._yakin
	var w := InputEventMouseButton.new()
	w.button_index = MOUSE_BUTTON_WHEEL_UP
	w.pressed = true
	o.ege._unhandled_input(w)
	dogru(o.ege._yakin < y, "tekerlek yakınlaştırır")
	await bas("kullan")
	dogru(o.ege.incelenen == null and u.visible and u.hal == Urun.Hal.RAFTA, "E rafa geri koyar")


func m10() -> void:   # M10
	await bas("kamera")
	await kareler(20)
	dogru(o.ege.kamera.global_position.distance_to(o.ege.kafa.global_position) > 1.0, "V arkadan gösterir")
	await bas("kamera")
	await kareler(5)
	dogru(o.ege.kamera.global_position.distance_to(o.ege.kafa.global_position) < 0.2, "V geri döner")


func m11() -> void:   # M11 M12 M13 M14
	Durum.sifirla()
	o.hud.yenile()
	var u := await urune("portakal")
	await bas("kullan")
	await saniye(0.4)
	await bas("kullan")
	esit(Durum.bakilan.size(), 0, "1 saniyeden kısa bakış sayılmaz")
	await bas("kullan")
	await saniye(1.2)
	esit(Durum.bakilan.size(), 1, "1 saniye bakınca sayılır")
	await bas("kullan")
	dogru(u.tik.visible, "yeşil tik çıkar")
	await bas("kullan")
	await saniye(1.2)
	await bas("kullan")
	esit(Durum.bakilan.size(), 1, "aynı ürün ikinci kez sayılmaz")
	dogru("1 / 120" in o.hud.bar_yazi.text, "bar yazısı: " + o.hud.bar_yazi.text)
	for i in 119:
		Durum.bakilan[Veri.urunler[i]["id"]] = true
	Durum.bakilan.erase("portakal") if Durum.bakilan.size() > 119 else null
	while Durum.bakilan.size() > 119:
		Durum.bakilan.erase(Durum.bakilan.keys()[0])
	esit(Durum.bakilan.size(), 119, "119 ürüne bakılmış")
	await urune("portakal")
	for i in 5:
		await bas("satin_al")
	esit(Durum.sepet.size(), 0, "119/120 iken F ile alınamaz")
	Durum.sepet = ["elma"]
	dogru(not Durum.ode(), "119/120 iken ödeme de olmaz")
	Durum.sepet = []


func m15() -> void:   # M15 M16
	Durum.sifirla()
	o.market.isaretleri_yenile()
	await urune("kiraz")
	await bas("kullan")
	await saniye(1.2)
	dogru(o.hud.kart.visible and "Kiraz" in o.hud.kart_yazi.text and "Bakıldı" in o.hud.kart_yazi.text, "ürün kartı")
	await bas("kullan")
	dogru("1/10" in (o.market.tabelalar["Meyve"] as Tabela)._yazilar[0].text, "reyon tabelasında bar")


func m17() -> void:   # M17 M18 M19
	await bas("ipucu")
	dogru(o._ok.visible, "H ipucu oku gösterir")
	await bas("defter")
	esit(o.pencere.acik, "urun", "Tab ürün defteri")
	dogru(get_tree().paused, "defter açıkken oyun durur")
	await _pencere_kapat("defter")
	await bas("konsol")
	esit(o.pencere.acik, "konsol", "F1 konsol")
	o.pencere.konsol_giris.text_submitted.emit("para 777")
	esit(Durum.para, 77700, "konsol komutu çalışır")
	var y := o.ege.global_position
	await _pencere_kapat("duraklat")
	dogru(o.ege.global_position.distance_to(y) < 0.05, "konsol açıkken Ege yürümez")


func _pencere_kapat(t: String) -> void:
	await bas(t)
	esit(o.pencere.acik, "", "pencere kapanır")
	dogru(not get_tree().paused, "oyun sürer")


func m20() -> void:   # M20
	Durum.sifirla()
	var kac := [0]
	var f := func() -> void: kac[0] += 1
	Olay.bar_doldu.connect(f)
	for u: Dictionary in Veri.urunler:
		Durum.bakildi(u["id"])
	Durum.bakildi("elma")
	await kareler(3)
	Olay.bar_doldu.disconnect(f)
	esit(kac[0], 1, "bar bir kez dolar")
	dogru(o.hud.anons_kutu.visible and "Alışveriş başladı" in o.hud.anons_yazi.text, "anons çıkar")
	esit(Durum.liste.size(), 8, "8 ürünlük liste gelir")


func alisveris() -> void:
	var t := 0
	for id: String in Durum.liste:
		t += Durum.fiyat(id)
	dogru(t <= 80000, "liste bütçenin %80'ini geçmez")
	for id: String in Durum.liste:
		await urune(id)
		await bas("satin_al")
	esit(Durum.sepet.size(), 8, "bar dolunca F sepete koyar")
	await birak("egil")
	await kareler(25)
	var k := o.market.kasalar[0]
	await karsisina(k.global_position + Vector3.UP * 0.8, 1.7, Vector3(-1, 0, 0))
	await bas("kullan")
	dogru(Durum.liste_tamam() and Durum.odendi, "kasada ödenir, liste tamamlanır")
	esit(Durum.para, 100000 - t, "para doğru düşer")


func kayit() -> void:
	Durum.sifirla()
	Durum.bakildi("elma")
	Durum.cebe_koy("bal")
	Durum.itibar_ekle(-33, "deneme")
	Durum.yapilan["isir"] = 3
	Durum.saat = 700.0
	dogru(Durum.kaydet("user://t.json"), "kaydeder")
	Durum.sifirla()
	dogru(Durum.yukle("user://t.json"), "yükler")
	dogru(Durum.bakilan.has("elma") and Durum.cep.size() == 1 and Durum.itibar == -33 and int(Durum.yapilan["isir"]) == 3 and Durum.saat == 700.0, "bar, cep, itibar, defter ve saat geri gelir")
	esit(typeof(Durum.itibar), TYPE_INT, "sayı türü korunur")
	var f := FileAccess.open("user://t.json", FileAccess.WRITE)
	f.store_string("{bozuk")
	f.close()
	dogru(not Durum.yukle("user://t.json"), "bozuk kayıt çökertmez")
	Durum.sifirla()


func menuler() -> void:
	await bas("duraklat")
	esit(o.pencere.acik, "duraklat", "Esc duraklatır")
	dogru(get_tree().paused, "oyun durur")
	await bas("duraklat")
	dogru(not get_tree().paused, "Esc sürdürür")
	await bas("seref_defter")
	esit(o.pencere.acik, "seref", "J şerefsizlik defteri")
	await bas("seref_defter")
	await bas("liste")
	esit(o.pencere.acik, "liste", "L liste ve cep")
	await bas("liste")
	o.menuye_don()
	await kareler(3)
	esit(o.pencere.acik, "ana", "ana menü açılır")
	o.yeni_oyun()
	await kareler(3)
	dogru(o.oynaniyor and o.pencere.acik == "", "yeni gün başlar")
	await yalniz()


func ulasim() -> void:
	var yok: Array[String] = []
	Durum.sifirla()
	for u: Dictionary in Veri.urunler:
		var id: String = u["id"]
		var h := o.market.bos_hucre(o.market.urun_onu(id))
		if o.market.yol(Vector3(12, 0, 13), o.market.urun_onu(id)).is_empty() or Vector2(h).distance_to(Vector2(o.market.hucre(o.market.urun_onu(id)))) > 1.5:
			yok.append(id + "(yol)")
			continue
		var n: Urun = o.market.urunler[id]
		o.ege.egik = int(n.sutun["kat"]) == 0
		if o.ege.egik != Input.is_action_pressed("egil"):
			_olay("egil", o.ege.egik)
			await kareler(22)
		o.ege.isinlan(o.market.urun_onu(id, 0.95) + Vector3.UP * 0.02)
		await kareler(1)
		bak(n.global_position + Vector3.UP * 0.08)
		await kareler(2)
		await bas("kullan", 1)
		if o.ege.incelenen == n:
			o.ege.bakma = 0.98
			await kareler(3)
			await bas("kullan", 1)
		else:
			o.ege.incelemeyi_birak()
		if not Durum.bakilan.has(id):
			yok.append(id)
	_olay("egil", false)
	esit(yok, [] as Array[String], "120 ürünün hepsine bakılabiliyor")
	dogru(Durum.bar_dolu(), "bar %100 oluyor")
