class_name Hud
extends CanvasLayer
## Oyun içi ekran: bar, itibar, şüphe, cep, ipuçları, mesajlar ve şerefsizlik menüsü.

var ege: Ege
var dokunmatik := false
var seref: SerefIsleri
var bar: ProgressBar
var bar_yazi: Label
var suphe_bar: ProgressBar
var goz: Label
var itibar_bar: ProgressBar
var itibar_yazi: Label
var puan_yazi: Label
var para_yazi: Label
var cep_yazi: Label
var ipucu: HBoxContainer
var _ipucu_metin := ""
var alt_yazi: Label
var anons_yazi: Label
var anons_kutu: PanelContainer
var olaylar: VBoxContainer
var kart: PanelContainer
var kart_yazi: Label
var menu: PanelContainer
var menu_liste: VBoxContainer
var secenekler: Array = []
var menu_hedef: Node = null
var nisan: Label
var enerji: ProgressBar
var _mesaj_sure := 0.0
var _anons_sure := 0.0
var _kok: Control
var yer_yazi: Label


func _ready() -> void:
	layer = 5
	_kok = Control.new()
	_kok.set_anchors_preset(Control.PRESET_FULL_RECT)
	_kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_kok)
	_ust()
	_sol()
	_sag()
	_orta()
	_alt()
	Olay.bar_degisti.connect(func(_a: int, _b: int) -> void: yenile())
	Olay.para_degisti.connect(func(_a: int) -> void: yenile())
	Olay.cep_degisti.connect(yenile)
	Olay.sepet_degisti.connect(yenile)
	Olay.zarar_degisti.connect(func(_a: int) -> void: yenile())
	Olay.itibar_degisti.connect(_itibar)
	Olay.mesaj.connect(mesaj)
	Olay.anons.connect(_anons)
	Olay.serefsizlik.connect(_serefsizlik)
	yenile()


func _yer(c: Control, x: float, y: float, dx := 0.0, dy := 0.0) -> void:
	c.anchor_left = x
	c.anchor_right = x
	c.anchor_top = y
	c.anchor_bottom = y
	c.offset_left = dx
	c.offset_right = dx
	c.offset_top = dy
	c.offset_bottom = dy
	c.grow_horizontal = Control.GROW_DIRECTION_BOTH if x == 0.5 else (Control.GROW_DIRECTION_BEGIN if x > 0.5 else Control.GROW_DIRECTION_END)
	c.grow_vertical = Control.GROW_DIRECTION_BOTH if y == 0.5 else (Control.GROW_DIRECTION_BEGIN if y > 0.5 else Control.GROW_DIRECTION_END)


func _ust() -> void:
	var p := Arac.panel(_kok, Arac.KOYU, 10)
	_yer(p, 0.5, 0, 0, 12)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	p.add_child(v)
	bar_yazi = Arac.yazi(v, "", 19)
	bar_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bar = Arac.bar(v, Arac.YESIL, Vector2(460, 16))
	bar.max_value = Durum.toplam()
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(h)
	goz = Arac.yazi(h, "", 15)
	goz.custom_minimum_size.x = 138
	suphe_bar = Arac.bar(h, Arac.KIRMIZI, Vector2(330, 10))
	suphe_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER


func _sol() -> void:
	var p := Arac.panel(_kok, Arac.KOYU, 12)
	_yer(p, 0, 0, 14, 12)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	p.add_child(v)
	para_yazi = Arac.yazi(v, "", 22, Arac.SARI)
	cep_yazi = Arac.yazi(v, "", 15)
	var h := HBoxContainer.new()
	v.add_child(h)
	Arac.yazi(h, "Enerji ", 13, Color("a9b4c4"))
	enerji = Arac.bar(h, Color("5ab8ff"), Vector2(120, 8))
	enerji.size_flags_vertical = Control.SIZE_SHRINK_CENTER


func _sag() -> void:
	var p := Arac.panel(_kok, Arac.KOYU, 12)
	_yer(p, 1, 0, -14, 12)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	p.add_child(v)
	itibar_yazi = Arac.yazi(v, "", 17)
	itibar_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	itibar_bar = Arac.bar(v, Arac.SARI, Vector2(230, 12))
	itibar_bar.max_value = 200
	puan_yazi = Arac.yazi(v, "", 15, Color("ffb3e0"))
	puan_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	olaylar = VBoxContainer.new()
	olaylar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	olaylar.alignment = BoxContainer.ALIGNMENT_BEGIN
	_kok.add_child(olaylar)
	_yer(olaylar, 1, 0, -14, 122)


func _orta() -> void:
	nisan = Arac.yazi(_kok, "•", 26, Color.WHITE, 6)
	_yer(nisan, 0.5, 0.5)
	ipucu = Arac.tuslar(_kok, "", 21)
	_yer(ipucu, 0.5, 0.5, 0, 78)
	kart = Arac.panel(_kok, Color(1, 0.97, 0.9, 0.95), 16, Arac.SARI)
	_yer(kart, 0.5, 0.5, -330, 0)
	kart_yazi = Arac.yazi(kart, "", 18, Color("23262e"))
	kart_yazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kart_yazi.custom_minimum_size.x = 270
	kart.visible = false
	menu = Arac.panel(_kok, Color(0.13, 0.08, 0.17, 0.95), 14, Color("e0498a"))
	_yer(menu, 0.5, 0.5, 310, 0)
	menu_liste = VBoxContainer.new()
	menu.add_child(menu_liste)
	menu.visible = false


func _alt() -> void:
	alt_yazi = Arac.yazi(_kok, "", 21, Color.WHITE, 8)
	alt_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	alt_yazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	alt_yazi.custom_minimum_size.x = 820
	_yer(alt_yazi, 0.5, 1, 0, -58)
	if dokunmatik:
		alt_yazi.offset_top = -26.0
		alt_yazi.offset_bottom = -26.0
		alt_yazi.custom_minimum_size.x = 480
	var t := Arac.tuslar(_kok, "" if dokunmatik else "E: İncele   G: Cebe at   Z: Şerefsizlik   X: Dağıt   B: Boya   J: Defter   L: Cep ve liste   H: İpucu%s" % ("   M: Harita   Y: Yazış" if Surum.pc() else ""), 15)
	t.modulate.a = 0.85
	_yer(t, 0.5, 1, 0, -10)
	anons_kutu = Arac.panel(_kok, Color(0.91, 0.25, 0.23, 0.94), 12)
	_yer(anons_kutu, 0.5, 0, 0, 112)
	anons_yazi = Arac.yazi(anons_kutu, "", 20)
	anons_kutu.visible = false


func yenile() -> void:
	bar.value = Durum.bakilan.size()
	bar_yazi.text = "Bakılan ürün: %d / %d%s" % [Durum.bakilan.size(), Durum.toplam(), "   ·   Alışveriş açık!" if Durum.bar_dolu() else ""]
	para_yazi.text = Veri.tl(Durum.para)
	var s := "Cep: %d/%d   Ganimet: %s" % [Durum.cep_dolu_yer(), int(Veri.denge["cep_yeri"]), Veri.tl(Durum.ganimet())]
	if Durum.etiketli_var():
		s += "\nCepte alarm etiketi var!" + ("" if dokunmatik else " (T: sök)")
	if not Durum.sepet.is_empty():
		s += "\nSepet: %d ürün, %s" % [Durum.sepet.size(), Veri.tl(Durum.sepet_toplami())]
	if Durum.zarar > 0:
		s += "\nZarar: " + Veri.tl(Durum.zarar)
	cep_yazi.text = s
	itibar_bar.value = Durum.itibar + 100
	itibar_yazi.text = "%s   %+d" % [Durum.kademe(), Durum.itibar] if Durum.itibar != 0 else Durum.kademe() + "   0"
	puan_yazi.text = "Şerefsizlik: %d puan   %d/%d" % [Durum.puan, Suc.cesit(), Veri.serefsizlikler.size()]
	var r := Arac.YESIL if Durum.itibar >= 20 else (Arac.KIRMIZI if Durum.itibar <= -20 else Arac.SARI)
	itibar_bar.add_theme_stylebox_override("fill", Arac.kutu(r, 8, 0))


func _process(dt: float) -> void:
	var saat := int(Durum.saat)
	para_yazi.text = "%s    %02d.%02d" % [Veri.tl(Durum.para), saat / 60, saat % 60]
	suphe_bar.value = Durum.suphe
	enerji.value = ege.enerji * 100 if ege else 100.0
	var k := Suc.goruluyor
	_yer_yenile()
	goz.text = "Saklandın" if Suc.saklaniyor else ("● GÖRÜLÜYORSUN" if k else "Kimse bakmıyor")
	goz.add_theme_color_override("font_color", Arac.KIRMIZI if k else Arac.YESIL)
	if _mesaj_sure > 0.0:
		_mesaj_sure -= dt
		alt_yazi.modulate.a = clampf(_mesaj_sure * 2.0, 0, 1)
	if _anons_sure > 0.0:
		_anons_sure -= dt
		anons_kutu.visible = _anons_sure > 0.0
	if ege:
		_ipucu_yenile()


func _yer_yenile() -> void:
	var m := seref.mahalle if seref else null
	if m == null or ege == null:
		return
	if yer_yazi == null:
		yer_yazi = Arac.yazi(para_yazi.get_parent(), "", 15, Color("bfe9ff"))
	var p := ege.global_position
	var s := m.yer_adi(p)
	if p.z > 18.6:
		s += "   Öfke: %d/100" % int(Durum.ofke)
	if m.kilik > 0.0:
		s += "\nDoom maskesi: %d sn" % ceili(m.kilik)
	elif m.kalede(p):
		s += "\nDOOM UYUYOR" if m.doom.uyuyor() else "\nDOOM UYANIK! (%d m)" % int(m.doom.global_position.distance_to(p))
	if get_tree().get_first_node_in_group("oyun").get("tepsi_elde"):
		s += "\nElinde sıcak tepsi var"
	yer_yazi.text = s


func _ipucu_yenile() -> void:
	kart.visible = ege.incelenen != null
	nisan.visible = ege.incelenen == null and ege.dolapta == null
	if ege.incelenen:
		var u := ege.incelenen
		kart_yazi.text = "%s\n%s  ·  %s\n\n%s\n\n%s" % [u.bilgi["ad"], Veri.tl(Durum.fiyat(u.id)), u.bilgi["miktar"], u.bilgi["aciklama"],
			"✔ Bakıldı" if Durum.bakilan.has(u.id) else "Bakılıyor... %d%%" % mini(99, int(ege.bakma / float(Veri.denge["bakma_suresi"]) * 100))]
		_ipucu_yaz("E: Rafa koy   F: Sepete   G: Cebe   R: Ye   Boşluk: Eline al   Sol tık: Fırlat   Z: Şerefsizlik", true)
	elif ege.dolapta:
		_ipucu_yaz("E: Dolaptan çık")
	elif ege.tasinan:
		_ipucu_yaz("Elinde %s   E: Bırak   Sol tık: Fırlat" % ege.tasinan.bilgi["ad"])
	else:
		_ipucu_yaz(ege.hedef_yazisi())
	if menu.visible and (not is_instance_valid(menu_hedef) or seref.hedef() != menu_hedef):
		menu_kapat()


func _ipucu_yaz(t: String, asagi := false) -> void:
	if t == _ipucu_metin:
		return
	_ipucu_metin = t
	if dokunmatik:   # düğmeler ne yapılacağını zaten yazıyor, burada yalnızca hedefin adı kalsın
		var p := Array(t.split("  ·  ")).filter(func(x: String) -> bool: return not (x.length() > 2 and x.substr(0, 3) in ["E: ", "Z: ", "X: ", "B: "]))
		t = "" if asagi or ege.incelenen else ("Alt raf: Eğil" if ege.alt_raf_bekliyor() else "  ·  ".join(p))
	ipucu.offset_top = 300.0 if asagi else 78.0
	ipucu.offset_bottom = ipucu.offset_top
	if asagi:   # inceleme ipuçları altta, menünün yolundan uzakta dursun
		_yer(ipucu, 0.5, 1, 0, -112)
	else:
		_yer(ipucu, 0.5, 0.5, 0, 78)
	Arac.tus_doldur(ipucu, t, 21)


func mesaj(t: String, renk := Color.WHITE) -> void:
	alt_yazi.text = t
	alt_yazi.add_theme_color_override("font_color", renk)
	alt_yazi.modulate.a = 1.0
	_mesaj_sure = clampf(t.length() * 0.06, 2.6, 6.0)


func _anons(t: String) -> void:
	anons_yazi.text = "ANONS:  " + t
	anons_kutu.visible = true
	_anons_sure = 6.0


func _itibar(_y: int, fark: int, neden: String) -> void:
	_satir("İtibar %+d   %s" % [fark, neden], Arac.YESIL if fark > 0 else Arac.KIRMIZI, 15)
	yenile()


func _serefsizlik(t: Dictionary, p: int, kat: int, ilk: bool, goruldu: bool) -> void:
	_satir("%s%s  +%d%s%s" % ["YENİ!  " if ilk else "", t["ad"], p, "  x%d" % kat if kat > 1 else "", "  (gördüler)" if goruldu else ""], Color("ffb3e0") if not ilk else Color("ff8fd0"), 18 if ilk else 15)
	yenile()


func _satir(t: String, renk: Color, boy: int) -> void:
	var l := Arac.yazi(olaylar, t, boy, renk, 6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if olaylar.get_child_count() > 6:
		olaylar.get_child(0).queue_free()
	var w := l.create_tween()
	w.tween_interval(3.6)
	w.tween_property(l, "modulate:a", 0.0, 0.6)
	w.tween_callback(l.queue_free)


# --- şerefsizlik menüsü

func menu_ac() -> void:
	var h := seref.hedef()
	if menu.visible:
		menu_kapat()
		return
	if h == null or h is Urun and not (h == ege.incelenen or ege.ulasir(h)):
		mesaj("Şerefsizlik için bir ürüne, kişiye ya da eşyaya bak.")
		return
	secenekler = seref.secenekler(h)
	if secenekler.is_empty():
		mesaj("Buna yapılacak bir şey kalmadı. Şimdilik.")
		return
	menu_hedef = h
	for c in menu_liste.get_children():
		c.queue_free()
	Arac.yazi(menu_liste, "Ne yapsak?", 20, Color("ff8fd0"))
	for i in secenekler.size():
		if dokunmatik:
			var b := Arac.dugme(menu_liste, "%s%s" % [secenekler[i]["ad"], "  ★" if secenekler[i]["yeni"] else ""], menu_sec.bind(i), 17)
			b.custom_minimum_size = Vector2(250, 0)
			for s in ["normal", "hover", "pressed"]:
				b.add_theme_stylebox_override(s, Arac.kutu(Color("5b2a6b") if s != "pressed" else Color("c2337a"), 8, 7))
			b.focus_mode = Control.FOCUS_NONE
			continue
		Arac.yazi(menu_liste, "%d   %s%s" % [i + 1, secenekler[i]["ad"], "   ★" if secenekler[i]["yeni"] else ""], 18)
	Arac.yazi(menu_liste, "Dokun, seç" if dokunmatik else "Sayıya bas  ·  Z: kapat", 13, Color("b9a8c8"))
	menu.visible = true
	menu.reset_size()
	Ses.cal("open_001", null, -6.0)


func menu_kapat() -> void:
	menu.visible = false
	secenekler = []
	menu_hedef = null


func menu_sec(i: int) -> bool:
	if not menu.visible or i >= secenekler.size():
		return false
	var id: String = secenekler[i]["id"]
	var h := menu_hedef
	menu_kapat()
	if is_instance_valid(h):
		seref.yap(id, h)
	return true
