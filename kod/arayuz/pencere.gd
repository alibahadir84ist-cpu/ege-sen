class_name Pencere
extends CanvasLayer
## Tam ekran pencereler: ana menü, duraklat, ayarlar, defterler, sonlar, konsol.

signal kapandi
signal geri

const SONLAR := {
	"karakol": ["KARAKOL", "Üçüncü yakalanışta müdür telefonu kaldırdı. Komiser ifadeni alırken bile cebinden bir çikolata düştü.", "c23b3b"],
	"kapandi": ["MYPIGROSS KAPANDI", "Zarar kasadan büyüktü. Kepenkler indi, tabelası söküldü. Yerine kahveci açılacakmış.", "8a4b2a"],
	"mudur": ["MÜDÜR EGE", "Anahtarlar artık sende. İlk icraatın: 'Önce tüm ürünlere bakınız' tabelası.", "2f9e6e"],
	"iceride": ["İÇERİDE KALDI", "Işıklar söndü, kapılar kilitlendi. Bir market, bir kedi ve sen. Sabaha kadar dondurma serbest.", "33508a"],
	"kil_payi": ["KIL PAYI", "Güvenliğin eli kapüşonuna değdi, ama sadece değdi. Otobüs tam o anda geldi.", "e07a2f"],
	"usta_hirsiz": ["USTA HIRSIZ", "Kimse bir şey görmedi. Sayım yapılınca müdür uzun uzun duvara baktı.", "6a3fb5"],
	"bas_serefsiz": ["BAŞ ŞEREFSİZ", "Kapıyı müdür bizzat açtı. Sen çıkınca arkandan üç kez kilitledi. Adına yönetmelik maddesi yazıldı.", "e0498a"],
	"kucuk_isler": ["KÜÇÜK İŞLER", "Cebinde biraz ganimet, yüzünde küçük bir gülümseme. Büyük değil, ama senin.", "b98a2f"],
	"efsane": ["MARKET EFSANESİ", "120 ürüne baktın, parasını ödedin, teyzeye yol gösterdin. Kasiyer ağladı.", "2f9fd8"],
	"durust": ["DÜRÜST MÜŞTERİ", "Aldın, ödedin, çıktın. Fişin bile cebinde. Kimse inanmayacak.", "4fae4a"],
	"bakiyordum": ["SADECE BAKIYORDUM", "120 ürüne tek tek baktın ve hiçbirini almadın. Reyon görevlisi seni rüyasında görecek.", "607d9c"],
	"cirak": ["FIRININ ÇIRAĞI", "Sabahın dördü, önlük, un ve Emre Bayhan. İlk simidin yamuktu. Emre yine de vitrine koydu.", "d9913a"],
	"surgun": ["MAHALLEDEN SÜRGÜN", "Herkes imza verdi, kediler bile. Bavulunu Nermin Teyze topladı, terliğini de geri istedi.", "8a3b6b"],
	"doom": ["DOOM'UN GAZABI", "Kaleden geriye bir avuç kül ve bir beyaz ayakkabı kaldı. Doom ikisini de süpürttü.", "2a5c39"],
	"doom_belasi": ["DOOM'U DELİRTEN", "Dünyanın en korkulan adamı bugün ağladı. Pembe pelerininin ucuyla gözünü sildi. Kaleyi satılığa çıkardı.", "3a9d5a"],
	"bos": ["BOŞ GÜN", "Elin kolun boş çıktın. Bu da bir sondur, ama iyisi değil.", "6c7788"],
}
const PC_SONLARI := ["cirak", "surgun", "doom", "doom_belasi"]
var acik := ""
var sohbet_giris: LineEdit
var _sohbet_liste: Label
var _sohbet_kaydir: ScrollContainer
var _kok: Control
var _icerik: VBoxContainer
var konsol_giris: LineEdit


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS


func kapat() -> void:
	if _kok:
		_kok.queue_free()
		_kok = null
	konsol_giris = null
	sohbet_giris = null
	acik = ""
	kapandi.emit()


## Bu sürümde görülebilecek sonlar ("bos" dışında).
static func sonlar() -> Array:
	return SONLAR.keys().filter(func(i: String) -> bool: return i != "bos" and (Surum.pc() or i not in PC_SONLARI))


func _yeni(ad: String, renk := Color(0.05, 0.06, 0.1, 0.72), en := 0.0) -> VBoxContainer:
	if _kok:
		_kok.queue_free()
	acik = ad
	_kok = ColorRect.new()
	(_kok as ColorRect).color = renk
	_kok.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_kok)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	_kok.add_child(c)
	var p := Arac.panel(c, Color(0.1, 0.12, 0.18, 0.96), 26, Color("2f9e6e"))
	_icerik = VBoxContainer.new()
	_icerik.add_theme_constant_override("separation", 10)
	if en > 0.0:
		_icerik.custom_minimum_size.x = en
	p.add_child(_icerik)
	return _icerik


func ana_menu(basla: Callable, devam: Callable, cik: Callable) -> void:
	var v := _yeni("ana", Color(0.04, 0.06, 0.1, 0.45), 460)
	var b := Arac.yazi(v, "MyPiGross", 64, Arac.KIRMIZI, 10)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var a := Arac.yazi(v, "Önce 120 ürüne bak. Ya da bakma, kimse görmüyor.", 17, Color("c9d3e0"))
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var ilk := Arac.dugme(v, "Yeni gün", basla)
	var d := Arac.dugme(v, "Devam et", devam)
	d.disabled = not Durum.kayit_var()
	Arac.dugme(v, "Son albümü   %d / %d" % [Durum.album.size(), sonlar().size()], func() -> void: album(ana_menu.bind(basla, devam, cik)))
	Arac.dugme(v, "Ayarlar", func() -> void: ayarlar(ana_menu.bind(basla, devam, cik)))
	Arac.dugme(v, "Çıkış", cik)
	(d if not d.disabled else ilk).grab_focus()


func duraklat(devam: Callable, menuye: Callable) -> void:
	var v := _yeni("duraklat")
	Arac.yazi(v, "Duraklatıldı", 38, Arac.SARI)
	Arac.dugme(v, "Devam et", devam).grab_focus()
	Arac.dugme(v, "Kaydet", func() -> void: Olay.mesaj.emit("Kaydedildi." if Durum.kaydet() else "Kaydedilemedi!", Color.WHITE))
	Arac.dugme(v, "Ayarlar", func() -> void: ayarlar(duraklat.bind(devam, menuye)))
	Arac.dugme(v, "Ana menü", menuye)


func ayarlar(geri: Callable) -> void:
	var v := _yeni("ayarlar", Color(0.05, 0.06, 0.1, 0.72), 520)
	Arac.yazi(v, "Ayarlar", 34, Arac.SARI)
	for a: Array in [["Müzik", "muzik", 0.0, 1.0], ["Efektler", "efekt", 0.0, 1.0], ["Fare hızı", "fare", 0.3, 2.5]]:
		var h := HBoxContainer.new()
		v.add_child(h)
		Arac.yazi(h, a[0], 20).custom_minimum_size.x = 170
		var s := HSlider.new()
		s.min_value = a[2]
		s.max_value = a[3]
		s.step = 0.05
		s.value = Ayar.al(a[1])
		s.custom_minimum_size = Vector2(300, 28)
		s.value_changed.connect(func(d: float) -> void: Ayar.koy(a[1], d))
		h.add_child(s)
	var k := HBoxContainer.new()
	v.add_child(k)
	Arac.yazi(k, "Görüntü", 20).custom_minimum_size.x = 170
	var o := OptionButton.new()
	for x in ["Düşük", "Orta", "Yüksek"]:
		o.add_item(x)
	o.selected = int(Ayar.al("kalite"))
	o.item_selected.connect(func(i: int) -> void: Ayar.koy("kalite", i))
	k.add_child(o)
	if Surum.pc():
		_zeka_ayari(v)
	var t := CheckButton.new()
	t.text = "Tam ekran"
	t.button_pressed = bool(Ayar.al("tam_ekran"))
	t.toggled.connect(func(x: bool) -> void: Ayar.koy("tam_ekran", x))
	v.add_child(t)
	Arac.dugme(v, "Geri", geri).grab_focus()


## NPC'leri Claude Code ya da Codex'e bağlama. Program ve hesap oyuncunun kendi bilgisayarındadır.
func _zeka_ayari(v: VBoxContainer) -> void:
	var h := HBoxContainer.new()
	v.add_child(h)
	Arac.yazi(h, "NPC zekâsı", 20).custom_minimum_size.x = 170
	var o := OptionButton.new()
	for x: String in ["Kapalı (hazır cevaplar)", "Claude (Claude Code)", "Codex"]:
		o.add_item(x)
	o.selected = int(Ayar.al("zeka"))
	h.add_child(o)
	var a := Arac.yazi(v, "", 15, Color("9aa6b8"))
	a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	a.custom_minimum_size.x = 500
	var yaz := func() -> void:
		a.text = ["Birine bakıp Y'ye basınca yazışırsın. Bağlarsan herkes seninle gerçekten konuşur.",
			"Bilgisayarındaki Claude Code ile çalışır. API anahtarı gerekmez, kendi hesabının kullanım hakkından harcar.", "Bilgisayarındaki Codex ile çalışır. API anahtarı gerekmez, kendi hesabının kullanım hakkından harcar."][int(Ayar.al("zeka"))]
	yaz.call()
	var b := Arac.dugme(v, "Bağlantıyı dene", func() -> void:
		var z := int(Ayar.al("zeka"))
		if z == 0:
			a.text = "Önce Claude ya da Codex seç."
		elif Zeka.sor("Bir oyun karakterisin. Yalnızca şunu yaz: {\"soz\": \"Bağlantı tamam, mahalle seni bekliyor!\", \"duygu\": \"mutlu\", \"eylem\": \"yok\"}", "Merhaba", func(c: Dictionary) -> void:
			if is_instance_valid(a):
				a.text = str(c["hata"]) if not str(c["hata"]).is_empty() else "Bağlandı: “%s”" % c["soz"], z):
			a.text = "Deneniyor..."
		else:
			a.text = "Program başlatılamadı ya da bir cevap bekleniyor.", 17)
	b.name = "ZekaDene"
	o.item_selected.connect(func(i: int) -> void:
		Ayar.koy("zeka", i)
		yaz.call())


func sohbet(k: Kisi, konusma: Array, yolla: Callable) -> void:
	var v := _yeni("sohbet", Color(0, 0, 0, 0.3), 660)
	Arac.yazi(v, "%s ile konuşuyorsun" % k.ad, 26, Arac.SARI)
	_sohbet_kaydir = ScrollContainer.new()
	_sohbet_kaydir.custom_minimum_size = Vector2(640, 230)
	_sohbet_kaydir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(_sohbet_kaydir)
	_sohbet_liste = Arac.yazi(_sohbet_kaydir, "", 19)
	_sohbet_liste.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sohbet_liste.custom_minimum_size.x = 620
	sohbet_giris = LineEdit.new()
	sohbet_giris.placeholder_text = "Yaz ve Enter'a bas"
	sohbet_giris.max_length = 240
	sohbet_giris.add_theme_font_size_override("font_size", 20)
	sohbet_giris.keep_editing_on_text_submit = true
	v.add_child(sohbet_giris)
	sohbet_giris.text_submitted.connect(func(t: String) -> void:
		if not Zeka.mesgul():
			sohbet_giris.clear()
			yolla.call(t))
	Arac.yazi(v, "Bağlantı: %s   ·   Esc: kapat" % (Zeka.ADLAR[Zeka.secili()] if Zeka.secili() > 0 else "kapalı, hazır cevaplar (Ayarlar'dan aç)"), 14, Color("9aa6b8"))
	sohbet_yaz(konusma)
	sohbet_giris.grab_focus()


func sohbet_yaz(konusma: Array) -> void:
	if acik != "sohbet":
		return
	var l: Array[String] = []
	for x: Array in konusma.slice(maxi(0, konusma.size() - 30)):
		l.append("%s: %s" % [x[0], x[1]] if not str(x[0]).is_empty() else "(%s)" % x[1])
	_sohbet_liste.text = "\n".join(l) if not l.is_empty() else "..."
	_asagi_kaydir()


func sohbet_bekle(ad: String) -> void:
	if acik == "sohbet":
		_sohbet_liste.text += "\n%s düşünüyor..." % ad
		_asagi_kaydir()


func _asagi_kaydir() -> void:
	await get_tree().process_frame
	if is_instance_valid(_sohbet_kaydir):
		_sohbet_kaydir.scroll_vertical = 100000


func olum(hastane: Callable, bitir: Callable) -> void:
	var v := _yeni("olum", Color(0.02, 0.1, 0.05, 0.86), 640)
	var b := Arac.yazi(v, "KÜL OLDUN", 60, Color("6dff9a"), 10)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var a := Arac.yazi(v, "%s\nDoom seni gördü. Doom affetmez. (%d. kez)" % ["“DOOM SÜPÜRGEYİ GETİRSİN.”" if Durum.olum % 2 else "“DOOM BUGÜN İKİNCİ KEZ SÜPÜRÜYOR.”", Durum.olum], 20)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Arac.dugme(v, "Hastanede uyan (cep boşalır, %s)" % Veri.tl(int(Veri.denge["hastane_kurus"])), hastane, 21).grab_focus()
	Arac.dugme(v, "Kül olarak kal, günü bitir", bitir, 21)


func harita(o: Oyun) -> void:
	var v := _yeni("harita", Color(0.05, 0.06, 0.1, 0.72))
	Arac.yazi(v, "Mahalle haritası", 28, Arac.SARI)
	var h := Harita.new()
	h.o = o
	v.add_child(h)
	Arac.yazi(v, "M ya da Esc: kapat", 14, Color("9aa6b8"))


func _izgara(v: VBoxContainer, sutun: int) -> GridContainer:
	var s := ScrollContainer.new()
	s.custom_minimum_size = Vector2(1040, 330 if Dokunmatik.gerekli() else 500)
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(s)
	var g := GridContainer.new()
	g.columns = sutun
	g.add_theme_constant_override("h_separation", 20)
	g.add_theme_constant_override("v_separation", 3)
	s.add_child(g)
	return g


func _kapat_dugmesi(v: VBoxContainer, ipucu: String) -> void:
	if Dokunmatik.gerekli():
		Arac.dugme(v, "Kapat", func() -> void: geri.emit(), 20)
	else:
		Arac.yazi(v, ipucu, 14, Color("9aa6b8"))


func seref_defteri() -> void:
	var v := _yeni("seref")
	Arac.yazi(v, "Şerefsizlik defteri   %d / %d   ·   %d puan" % [Suc.cesit(), Veri.serefsizlikler.size(), Durum.puan], 28, Color("ff8fd0"))
	var g := _izgara(v, 2)
	var grup := ""
	for t: Dictionary in Veri.serefsizlikler:
		if t["grup"] != grup:
			if g.get_child_count() % 2 == 1:
				Arac.yazi(g, "", 4)
			grup = t["grup"]
			Arac.yazi(g, grup, 20, Arac.SARI)
			Arac.yazi(g, "", 4)
		var n := int(Durum.yapilan.get(t["id"], 0))
		var l := Arac.yazi(g, "✔ %s   x%d" % [t["ad"], n] if n > 0 else "○ " + str(t["ipucu"]), 16, Arac.YESIL if n > 0 else Color("9aa6b8"))
		l.custom_minimum_size.x = 500
	_kapat_dugmesi(v, "J ya da Esc: kapat")


func urun_defteri() -> void:
	var v := _yeni("urun")
	Arac.yazi(v, "Ürün defteri   %d / %d" % [Durum.bakilan.size(), Durum.toplam()], 28, Arac.YESIL)
	var g := _izgara(v, 4)
	for r in Veri.reyonlar:
		while g.get_child_count() % 4 != 0:
			Arac.yazi(g, "", 4)
		Arac.yazi(g, "%s  %d/10" % [r, Durum.reyon_bakilan(r)], 18, Color(Market.RENKLER[r]).lightened(0.3))
		for i in 3:
			Arac.yazi(g, "", 4)
		for u: Dictionary in Veri.urunler:
			if u["reyon"] == r:
				var b := Durum.bakilan.has(u["id"])
				Arac.yazi(g, "✔ " + str(u["ad"]) if b else "○ ???", 15, Arac.KREM if b else Color("66748a")).custom_minimum_size.x = 240
	_kapat_dugmesi(v, "Tab ya da Esc: kapat")


func liste_cep() -> void:
	var v := _yeni("liste", Color(0.05, 0.06, 0.1, 0.72), 900)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 40)
	v.add_child(h)
	var a := VBoxContainer.new()
	var b := VBoxContainer.new()
	var c := VBoxContainer.new()
	for x in [a, b, c]:
		x.custom_minimum_size.x = 270
		h.add_child(x)
	Arac.yazi(a, "Alışveriş listesi", 22, Arac.YESIL)
	if Durum.liste.is_empty():
		Arac.yazi(a, "Bar dolunca gelecek.\n%d ürün kaldı." % (Durum.toplam() - Durum.bakilan.size()), 16)
	for id: String in Durum.liste:
		Arac.yazi(a, "%s %s   %s" % ["✔" if Durum.alinan.has(id) else ("●" if Durum.sepet.has(id) else "○"), Veri.urun(id)["ad"], Veri.tl(Durum.fiyat(id))], 16)
	Arac.yazi(b, "Cep   %d/%d" % [Durum.cep_dolu_yer(), int(Veri.denge["cep_yeri"])], 22, Color("ff8fd0"))
	for x: Dictionary in Durum.cep:
		Arac.yazi(b, "%s%s   %s" % ["! " if x["etiketli"] else "", Veri.urun(x["id"])["ad"], Veri.tl(int(x["deger"]))], 16)
	if Durum.kasa_nakit > 0:
		Arac.yazi(b, "Kasadan nakit   " + Veri.tl(Durum.kasa_nakit), 16)
	Arac.yazi(b, "Toplam ganimet: " + Veri.tl(Durum.ganimet()), 17, Arac.SARI)
	Arac.yazi(c, "İtibar: %s" % Durum.kademe(), 22, Arac.SARI)
	for x: Array in Durum.defter:
		Arac.yazi(c, "%+d   %s" % [int(x[1]), x[0]], 16, Arac.YESIL if int(x[1]) > 0 else Arac.KIRMIZI)
	_kapat_dugmesi(v, "L ya da Esc: kapat")


func secim(baslik: String, l: Array) -> void:
	var v := _yeni("secim", Color(0.05, 0.06, 0.1, 0.5), 560)
	var y := Arac.yazi(v, baslik, 22)
	y.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	y.custom_minimum_size.x = 540
	for i in l.size():
		var d := Arac.dugme(v, l[i][0], l[i][1], 20)
		if i == 0:
			d.grab_focus()


func son(id: String, tekrar: Callable, menuye: Callable) -> void:
	var s: Array = SONLAR[id]
	var v := _yeni("son", Color(Color(s[2]).darkened(0.6), 0.88), 720)
	Arac.yazi(v, "SON", 18, Color("9aa6b8")).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var b := Arac.yazi(v, s[0], 50, Color(s[2]).lightened(0.35), 8)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var a := Arac.yazi(v, s[1], 21)
	a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	a.custom_minimum_size.x = 700
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var o := Arac.yazi(v, "Lakap: %s   ·   İtibar: %+d (%s)\nBakılan ürün: %d/%d   ·   Şerefsizlik: %d çeşit, %d puan\nGanimet: %s   ·   Zarar: %s   ·   Yakalanma: %d" % [Durum.lakap(), Durum.itibar, Durum.kademe(),
		Durum.bakilan.size(), Durum.toplam(), Suc.cesit(), Durum.puan, Veri.tl(Durum.ganimet()), Veri.tl(Durum.zarar), Durum.yakalanma], 18, Arac.SARI)
	o.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Arac.dugme(v, "Yeni gün", tekrar).grab_focus()
	Arac.dugme(v, "Ana menü", menuye)


func album(geri: Callable) -> void:
	var v := _yeni("album", Color(0.05, 0.06, 0.1, 0.8), 760)
	Arac.yazi(v, "Son albümü", 34, Arac.SARI)
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 30)
	v.add_child(g)
	for id: String in sonlar():
		var var_ := Durum.album.has(id)
		Arac.yazi(g, "%s   %d puan" % [SONLAR[id][0], int(Durum.album[id])] if var_ else "? ? ?", 19, Color(SONLAR[id][2]).lightened(0.4) if var_ else Color("66748a")).custom_minimum_size.x = 350
	Arac.dugme(v, "Geri", geri).grab_focus()


func konsol(calistir: Callable) -> void:
	var v := _yeni("konsol", Color(0, 0, 0, 0.35), 640)
	Arac.yazi(v, "Test konsolu   (yardım yaz)", 16, Arac.YESIL)
	konsol_giris = LineEdit.new()
	konsol_giris.add_theme_font_size_override("font_size", 20)
	v.add_child(konsol_giris)
	var c := Arac.yazi(v, "", 15)
	konsol_giris.text_submitted.connect(func(t: String) -> void:
		c.text = str(calistir.call(t))
		if konsol_giris:
			konsol_giris.clear())
	konsol_giris.grab_focus()
