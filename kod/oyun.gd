class_name Oyun
extends Node3D
## Ana sahne: marketi kurar, girişleri dağıtır, günü ve sonları yönetir.

const BASLANGIC := Vector3(12, 0.05, 13.2)
const MODELLER := ["character-female-a", "character-male-a", "character-female-c", "character-male-b", "character-female-d", "character-male-e", "character-female-f", "character-male-g", "character-female-e", "character-male-d"]

var market: Market
var mahalle: Mahalle           ## yalnızca bilgisayar sürümünde
var tepsi_elde := false
var sohbet_kisi: Kisi
var _konusma: Array = []
var _verilen := {}
var _cikis_yazisi := false
var ege: Ege
var hud: Hud
var seref: SerefIsleri
var pencere: Pencere
var oynaniyor := false
var bitti := false
var otomatik_kayit := 60.0
var _t_sure := 0.0
var _ipucu_bekle := 0.0
var _ok: Label3D
var _afisler: Array[Node3D] = []
var _dusuk_uyari := false
var _menu_kamera: Camera3D
var _konsol := Konsol.new(self)
var _dokun: Dokunmatik


func _ready() -> void:
	add_to_group("oyun")
	process_mode = Node.PROCESS_MODE_ALWAYS
	pencere = Pencere.new()
	pencere.geri.connect(func() -> void:
		if oynaniyor:
			_kapat())
	if Dokunmatik.gerekli():
		get_window().content_scale_factor = 1.18
	add_child(pencere)
	Ayar.degisti = _ayar_degisti
	Ayar.yukle()
	Olay.son_geldi.connect(func(id: String) -> void: bitir.call_deferred(id))
	Olay.bar_doldu.connect(_bar_doldu)
	Olay.urun_bakildi.connect(_bakildi)
	Olay.itibar_degisti.connect(func(_a: int, _b: int, _c: String) -> void: _afis_kontrol())
	Olay.zarar_degisti.connect(_kaos)
	if OS.get_cmdline_user_args().has("--hemen"):
		yeni_oyun()
	else:
		menuye_don()


func _exit_tree() -> void:
	Ayar.degisti = Callable()


func _ayar_degisti() -> void:
	if ege:
		ege.fare = float(Veri.denge["fare_hizi"]) * float(Ayar.al("fare"))
	if market:
		SalonKurucu.kalite(market, int(Ayar.al("kalite")))


# --- kurulum

func _kur() -> void:
	Zeka.birak()
	_konusma.clear()
	_verilen.clear()
	tepsi_elde = false
	for n: Node in [_dokun, hud, seref, ege, mahalle, market]:
		if is_instance_valid(n):
			n.free()
	Efekt.temizle()
	Suc.sifirla()
	bitti = false
	_dusuk_uyari = false
	_cikis_yazisi = false
	remove_meta("kaos") if has_meta("kaos") else null
	_afisler.clear()
	market = Market.new()
	market.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(market)
	ege = Ege.new()
	ege.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(ege)
	ege.isinlan(BASLANGIC)
	seref = SerefIsleri.new()
	seref.process_mode = Node.PROCESS_MODE_PAUSABLE
	seref.market = market
	seref.ege = ege
	add_child(seref)
	if Surum.pc():
		mahalle = Mahalle.new()
		mahalle.market = market
		mahalle.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(mahalle)
		seref.mahalle = mahalle
		_uzakta_gizle()
		for k: String in mahalle.esyalar:
			(mahalle.esyalar[k] as Etkilesimli).eylem = seref.kullan
	for k: String in market.esyalar:
		var e: Etkilesimli = market.esyalar[k]
		if not e.eylem.is_valid():
			e.eylem = seref.kullan
	_kisiler()
	hud = Hud.new()
	hud.dokunmatik = Dokunmatik.gerekli()
	hud.ege = ege
	hud.seref = seref
	add_child(hud)
	if hud.dokunmatik:
		_dokun = Dokunmatik.new()
		_dokun.o = self
		add_child(_dokun)
	_ok = Label3D.new()
	_ok.text = "▼"
	_ok.font_size = 160
	_ok.pixel_size = 0.005
	_ok.modulate = Color("ffd23f")
	_ok.outline_size = 20
	_ok.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_ok.no_depth_test = true
	_ok.visible = false
	market.add_child(_ok)
	var ug := Node3D.new()
	ug.position = Vector3(0, 2, 6)
	market.add_child(ug)
	Ses.dongu("g_kalabalik", ug, -26.0, 40.0)
	_ayar_degisti()
	market.isaretleri_yenile()
	_afis_kontrol()


## Marketin küçük eşyaları sokağın öbür ucundan zaten seçilmez, çizilmesin.
func _uzakta_gizle() -> void:
	for n in market.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		if g.visibility_range_end <= 0.0 and g.get_aabb().get_longest_axis_size() * g.global_basis.get_scale().x < 3.0:
			g.visibility_range_end = 38.0
	for l in market.isiklar:
		l.distance_fade_enabled = true
		l.distance_fade_begin = 45.0


func _kisiler() -> void:
	for i in int(Veri.denge["musteri_sayisi"]):
		Musteri.olustur(market, MODELLER[i % MODELLER.size()], market.urun_onu(Veri.urunler[(i * 13 + 4) % 120]["id"], 1.5))
	Musteri.olustur(market, "character-female-b", Vector3(18.5, 0, 3), true)
	Musteri.olustur(market, "character-male-f", Vector3(-12, 0, 6.5), true)
	Guvenlik.olustur(market, Vector3(6, 0, 7), 0)
	Guvenlik.olustur(market, Vector3(-6, 0, -12), 5)
	for k in market.kasalar:
		Calisan.olustur(market, "kasiyer", k.position + Vector3(0.95, 0, 0.6), k)
	Calisan.olustur(market, "gorevli", Vector3(-12, 0, -3))
	Calisan.olustur(market, "mudur", Vector3(1.8, 0, -16.4))
	var kd := Kedi.new()
	kd.market = market
	market.add_child(kd)
	kd.global_position = Vector3(-12, 0, 7)
	for g in get_tree().get_nodes_in_group("musteri") + get_tree().get_nodes_in_group("guvenlik"):
		(g as Kisi).reset_physics_interpolation()
	Suc.gozcular.append_array(market.kameralar)


func yeni_oyun() -> void:
	Durum.sifirla()
	Durum.kayit_sil()
	_baslat()
	seref.de("%s: “Sadece bakıp çıkacağım.”" % Durum.lakap(), Color("ffe9a8"))


func devam_et() -> void:
	if not Durum.yukle():
		yeni_oyun()
		return
	_baslat()
	seref.de("Kaldığın yerden devam.")


func _baslat() -> void:
	get_tree().paused = false
	_kur()
	pencere.kapat()
	oynaniyor = true
	Ses.muzik("market_1")
	fare(true)


func menuye_don() -> void:
	get_tree().paused = false
	oynaniyor = false
	Durum.sifirla()
	_kur()
	hud.visible = false
	ege.kilitli = true
	_menu_kamera = Camera3D.new()
	_menu_kamera.fov = 58
	market.add_child(_menu_kamera)
	_menu_kamera.look_at_from_position(Vector3(17.2, 3.2, 8.2), Vector3(-1, 0.9, -1.5))
	_menu_kamera.make_current()
	ege.isinlan(BASLANGIC)
	fare(false)
	Ses.muzik("market_3")
	pencere.ana_menu(yeni_oyun, devam_et, func() -> void: get_tree().quit())


func fare(yakala: bool) -> void:
	if DisplayServer.get_name() != "headless" and not Dokunmatik.gerekli():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if yakala else Input.MOUSE_MODE_VISIBLE


# --- girişler

## Konsolda yazı kutusu Esc'i yuttuğu için onu önce burada yakala.
func _input(e: InputEvent) -> void:
	if pencere and pencere.acik == "sohbet" and not e.is_echo() and e.is_action_pressed("duraklat"):
		_kapat()
		get_viewport().set_input_as_handled()
		return
	if pencere and pencere.acik == "konsol" and not e.is_echo() and (e.is_action_pressed("duraklat") or e.is_action_pressed("konsol")):
		_kapat()
		get_viewport().set_input_as_handled()


func _unhandled_input(e: InputEvent) -> void:
	if e.is_echo() or e is InputEventMouse and e.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if pencere.acik != "":
		_pencere_girisi(e)
		return
	if not oynaniyor or bitti or ege.baygin > 0.0:
		return
	if e.is_action_pressed("duraklat"):
		if hud.menu.visible:
			hud.menu_kapat()
		else:
			_ac(pencere.duraklat.bind(_kapat, _menuye_kaydet))
	elif e.is_action_pressed("konsol"):
		_ac(pencere.konsol.bind(_konsol.calistir))
	elif e.is_action_pressed("seref_defter"):
		_ac(pencere.seref_defteri)
	elif e.is_action_pressed("defter"):
		_ac(pencere.urun_defteri)
	elif e.is_action_pressed("liste"):
		_ac(pencere.liste_cep)
	elif e.is_action_pressed("harita") and mahalle:
		_ac(pencere.harita.bind(self))
	elif e.is_action_pressed("yazis") and mahalle:
		yazis()
	elif e.is_action_pressed("kamera"):
		ege.kamera_degis()
	elif ege.dolapta:
		if e.is_action_pressed("kullan"):
			ege.dolaptan_cik()
	else:
		_oyun_girisi(e)
	get_viewport().set_input_as_handled()


func _oyun_girisi(e: InputEvent) -> void:
	for i in range(1, 10):
		if e.is_action_pressed("sayi_%d" % i):
			if not hud.menu_sec(i - 1):
				_emote(i)
			return
	if e.is_action_pressed("kullan"):
		_kullan()
	elif e.is_action_pressed("satin_al"):
		_satin_al()
	elif e.is_action_pressed("cebe"):
		seref.cebe_at()
	elif e.is_action_pressed("ye"):
		var h := seref.hedef()
		if ege.tasinan and ege.tasinan.yenir():
			seref.yap("ye", ege.tasinan)
		elif h is Urun and (h == ege.incelenen or ege.ulasir(h)) and (h as Urun).yenir():
			seref.yap("ye", h)
	elif e.is_action_pressed("zipla") and ege.incelenen:
		ege.eline_al()
	elif e.is_action_pressed("firlat"):
		if ege.incelenen or ege.tasinan:
			ege.firlat()
	elif e.is_action_pressed("dagit"):
		seref.dagit()
	elif e.is_action_pressed("boya"):
		seref.boya()
	elif e.is_action_pressed("etiket"):
		seref.etiket()
	elif e.is_action_pressed("islik"):
		seref.islik()
	elif e.is_action_pressed("seref_menu"):
		hud.menu_ac()
	elif e.is_action_pressed("ipucu"):
		ipucu_goster()


func _pencere_girisi(e: InputEvent) -> void:
	var p := pencere.acik
	if p in ["ana", "son", "secim", "sohbet", "olum"]:
		return
	if e.is_action_pressed("duraklat") or p == "seref" and e.is_action_pressed("seref_defter") or p == "urun" and e.is_action_pressed("defter") or p == "liste" and e.is_action_pressed("liste") or p == "konsol" and e.is_action_pressed("konsol") or p == "harita" and e.is_action_pressed("harita"):
		if oynaniyor:
			_kapat()
		get_viewport().set_input_as_handled()


func _ac(f: Callable) -> void:
	hud.menu_kapat()
	ege.kilitli = true
	get_tree().paused = true
	fare(false)
	f.call()


func _kapat() -> void:
	pencere.kapat()
	get_tree().paused = false
	ege.kilitli = false
	fare(true)


func _menuye_kaydet() -> void:
	Durum.kaydet()
	pencere.kapat()
	menuye_don()


func _emote(i: int) -> void:
	match i:
		1: ege.hareket_yap("emote-yes", 1.4)
		2:
			ege.hareket_yap("jump", 1.0)
			Ses.cal("top_sekme", ege.global_position)
		3: ege.hareket_yap("interact-right", 1.0)
		4: seref.bayil()


func _kullan() -> void:
	if ege.binek:
		ege.in_()
		return
	if ege.incelenen:
		ege.incelemeyi_birak()
		return
	if ege.tasinan:
		seref.urun_isi.birak()
		return
	var h := ege.hedef
	if not is_instance_valid(h):
		return
	if h is Urun:
		var u := h as Urun
		if u.hal == Urun.Hal.YERDE:
			u.rafa_don()
			Suc.iyilik("Düşen ürünü rafa koydu", 2)
		elif ege.ulasir(u):
			ege.incelemeye_al(u)
		return
	if h is Kasa:
		_kasada_ode(h)
	elif h.has_method("kullan"):
		h.call("kullan", ege)


func _satin_al() -> void:
	var h := seref.hedef()
	if not h is Urun or not (h == ege.incelenen or ege.ulasir(h)):
		return
	var u := h as Urun
	if Durum.sepete_ekle(u.id):
		if ege.incelenen:
			ege.elden_cikar()
		u.kaybol(4.0)
		Ses.cal("drop_002")
		seref.de("%s sepette. Kasada öde." % u.bilgi["ad"], Color("b8f5c4"))
	else:
		Ses.cal("error_004")
		seref.de("Önce tüm ürünlere bakmalısın! (%d ürün kaldı)" % (Durum.toplam() - Durum.bakilan.size()) if not Durum.bar_dolu() else "Sepet dolu.", Color("ffb3a8"))


func _kasada_ode(k: Kasa) -> void:
	if Durum.sepet.is_empty():
		if k.kasiyer:
			k.kasiyer.call("soyle", Veri.soz("kasiyer"))
		if not Durum.bar_dolu():
			seref.de("Satın almak için önce 120 ürüne bakman lazım.")
		return
	var supheli := false
	for id: String in Durum.sepet:
		if Durum.fiyat_etiketi.has(id) and Durum.fiyat(id) * 3 < int(Veri.urun(id)["fiyat_kurus"]):
			supheli = true
	if supheli and Durum.itibar < 0:
		k.kasiyer.call("soyle", "Bu etiket pek gerçekçi değil...", 3.0)
		Durum.suphe_ekle(35.0)
		for id: String in Durum.sepet:
			Durum.fiyat_etiketi.erase(id)
			market.etiket_yaz(id)
		Olay.sepet_degisti.emit()
		return
	if Durum.ode():
		Ses.cal("para_kasasi", k.global_position)
		Ses.cal("fis_yazici", k.global_position)
		k.kasiyer.call("soyle", "Teşekkürler, yine bekleriz!")
		seref.de("Ödendi. %s" % ("Liste tamam, kapıdan çıkabilirsin!" if Durum.liste_tamam() else "Listede eksik var (L)."), Color("b8f5c4"))
	else:
		seref.de("Para yetmiyor: %s gerek." % Veri.tl(Durum.sepet_toplami()), Color("ffb3a8"))


# --- gün akışı

func _physics_process(dt: float) -> void:
	if not oynaniyor or bitti or get_tree().paused:
		return
	Durum.saat += dt * (float(Veri.denge["kapanis_dakika"]) - float(Veri.denge["acilis_dakika"])) / float(Veri.denge["pc_gun_saniye" if Surum.pc() else "gun_saniye"])
	var kapanis := float(Veri.denge["kapanis_dakika"])
	if not _dusuk_uyari and Durum.saat > kapanis - 15.0:
		_dusuk_uyari = true
		seref.anons("Sayın müşterilerimiz, 15 dakika içinde kapatıyoruz.")
		Ses.muzik("kapanis")
	if Durum.saat >= kapanis:
		if disarida():
			seref.anons("MyPiGross kapandı. Son otobüs kalkıyor!")
			bitir(son_sec())
		else:
			bitir("iceride")
		return
	otomatik_kayit -= dt
	if otomatik_kayit <= 0.0:
		otomatik_kayit = 60.0
		Durum.kaydet()
	_ipucu_bekle = maxf(_ipucu_bekle - dt, 0.0)
	_gunes()
	if Input.is_action_pressed("etiket_sok") and Durum.etiketli_var():
		_t_sure += dt
		if _t_sure > 1.2:
			_t_sure = 0.0
			seref.etiket_sok()
	else:
		_t_sure = 0.0
	_kapi_kontrol()


func _gunes() -> void:
	var o := (Durum.saat - 540.0) / 780.0
	market.gunes.rotation_degrees = Vector3(-20.0 - sin(o * PI) * 28.0, lerpf(48.0, -48.0, o), 0)
	market.gunes.light_color = Color("ffe9c4").lerp(Color("ff9a55"), clampf((o - 0.6) * 2.5, 0, 1))
	market.gunes.light_energy = 1.5 * market.gunes_gucu * clampf((1.0 - o) * 4.0, 0.05, 1.0)


func _kapi_kontrol() -> void:
	var p := ege.global_position
	if p.z > 15.4 and p.z < 16.6 and absf(p.x - 12) < 1.8 and Durum.etiketli_var() and not has_meta("oten"):
		set_meta("oten", true)
		get_tree().create_timer(8.0, false).timeout.connect(remove_meta.bind("oten"))
		Ses.cal("tatbikat_alarmi", p, 6.0)
		Ses.cal("dolap_acik_bip", p, 6.0)
		seref.de("KAPI ALARMI! Cepte sökülmemiş etiket var!", Color("ff8f80"))
		Durum.suphe_ekle(100.0)
		Suc.son_gorulen = p
		for g: Guvenlik in seref.guvenlikler():
			if g.isi != Guvenlik.Is.OYALAN:
				g.kovala()
	if p.z > 19.8 and mahalle == null:
		bitir(son_sec())
	elif p.z > 19.8 and not _cikis_yazisi:
		_cikis_yazisi = true
		seref.de("Mahalleye çıktın. Günü bitirmek için otobüs durağına git (sağda). Harita: M", Color("ffe9a8"))
	if mahalle and p.z > 19.0 and p.z < 24.0 and Durum.ganimet() > 0 and seref.guvenlikler().any(func(g: Guvenlik) -> bool: return g.kovaliyor()):
		Durum.kacis = true


func kovalaniyor() -> bool:
	return seref.guvenlikler().any(func(g: Guvenlik) -> bool: return g.kovaliyor()) or get_tree().get_nodes_in_group("polis").any(func(g: Polis) -> bool: return g.kovaliyor())


## Kapıdan çıkınca hangi son?
func son_sec() -> String:
	var g := Durum.ganimet()
	if Durum.yer_cesidi("kale") >= int(Veri.denge["kale_belasi"]):
		return "doom_belasi"
	if g > 0 and (kovalaniyor() or Durum.kacis):
		return "kil_payi"
	if g >= int(Veri.denge["usta_ganimet_kurus"]) and Durum.yakalanma == 0:
		return "usta_hirsiz"
	if Suc.cesit() >= int(Veri.denge["bas_serefsiz"]):
		return "bas_serefsiz"
	if g > 0:
		return "kucuk_isler"
	if Durum.liste_tamam():
		return "efsane" if Durum.itibar >= 60 else "durust"
	if Durum.bar_dolu() and Durum.alinan.is_empty():
		return "bakiyordum"
	return "bos"


func bitir(id: String) -> void:
	if bitti or not oynaniyor:
		return
	bitti = true
	oynaniyor = false
	ege.incelemeyi_birak()
	ege.kilitli = true
	if id != "bos":
		Durum.albume_ekle(id)
	Durum.kayit_sil()
	hud.visible = false
	fare(false)
	Ses.cal("basari" if id not in ["karakol", "kapandi", "bos", "doom", "surgun"] else "kasa_hata")
	get_tree().paused = true
	pencere.son(id, yeni_oyun, func() -> void:
		pencere.kapat()
		menuye_don())


func ege_yakalandi() -> void:
	if bitti:
		return
	Durum.yakalanma += 1
	Olay.yakalandi.emit(Durum.yakalanma)
	Ses.cal("kasa_hata")
	for c: Dictionary in Durum.cep:
		(market.urunler[c["id"]] as Urun).rafa_don()
	Durum.para_ekle(-Durum.kasa_nakit)
	Durum.cep = []
	Durum.kasa_nakit = 0
	Olay.cep_degisti.emit()
	Durum.itibar_ekle(int(Veri.denge["yakalanma_itibar"]), "Yakalandı")
	if Durum.yakalanma >= int(Veri.denge["yakalanma_siniri"]):
		bitir("karakol")
		return
	Durum.para_ekle(-int(Veri.denge["ceza_kurus"]))
	Durum.suphe_ekle(-100.0)
	Durum.kacis = false
	var karakol := disarida()
	if karakol:
		Durum.saat += 20.0
		ege.in_()
		ege.isinlan(Mahalle.KARAKOL + Vector3(-3.0, 0.05, 1.0), PI)
	else:
		ege.isinlan(Vector3(4, 0.05, -14.6), PI)
	for g: Polis in get_tree().get_nodes_in_group("polis"):
		g.isi = Polis.Is.DEVRIYE
	for g: Guvenlik in seref.guvenlikler():
		g.isi = Guvenlik.Is.DEVRIYE
	seref.de("Yakalandın! Cepler boşaldı, %s ceza. (%d/3)" % [Veri.tl(int(Veri.denge["ceza_kurus"])), Durum.yakalanma], Color("ff8f80"))


func disarida() -> bool:
	return mahalle != null and ege.global_position.z > 18.6


# --- mahalle

func durak() -> void:
	var g := Durum.ganimet()
	_ac(pencere.secim.bind("Otobüs geldi. Binersen gün biter.\nGanimet: %s   ·   Mahallenin öfkesi: %d/100" % [Veri.tl(g), int(Durum.ofke)], [
		["Bin, günü bitir", func() -> void:
			_kapat()
			bitir(son_sec())], ["Kal, daha işim var", _kapat]]))


## Evde saklanan ganimet yakalanınca gitmez.
func zula() -> void:
	if Durum.cep.is_empty():
		seref.de("Zulada %d ürün var. Cebin boş, saklayacak bir şey yok." % Durum.zula.size())
		return
	for c: Dictionary in Durum.cep:
		c["etiketli"] = false
		Durum.zula.append(c)
		(market.urunler[c["id"]] as Urun).rafa_don()
	seref.de("%d ürün yatağın altında. Artık kimse alamaz. Zula: %d ürün" % [Durum.cep.size(), Durum.zula.size()], Color("b8f5c4"))
	Durum.cep = []
	Ses.cal("doorClose_1", ege.global_position)
	Olay.cep_degisti.emit()


func karaborsa_sat(k: Kisi) -> void:
	var l: Array = Durum.cep + Durum.zula
	if l.is_empty():
		k.soyle("Emanet yoksa muhabbet de yok. Pşşt.", 3.0)
		return
	var t := 0
	for c: Dictionary in l:
		t += int(int(c["deger"]) * float(Veri.denge["karaborsa_orani"]))
	_ac(pencere.secim.bind("Karanlık Cemal: “%d parça mal... %s veririm. Soru sormam, sen de sorma.”" % [l.size(), Veri.tl(t)], [
		["Sat (%s)" % Veri.tl(t), func() -> void:
			for c: Dictionary in Durum.cep:
				(market.urunler[c["id"]] as Urun).rafa_don()
			Durum.cep = []
			Durum.zula = []
			Durum.para_ekle(t)
			Durum.kasa_nakit += t
			Ses.cal("handleCoins", ege.global_position)
			Olay.cep_degisti.emit()
			_kapat()
			k.soyle("Seni hiç görmedim. Sen de beni.", 3.0)], ["Vazgeç", _kapat]]))


func tepsi_koy() -> void:
	if not tepsi_elde:
		seref.de("Buraya sıcak tepsi konur. Ocağın önünden al.")
		return
	tepsi_elde = false
	Durum.emre_dost += 1
	Durum.para_ekle(3000)
	Durum.ofke_ekle(-6.0)
	Suc.iyilik("Emre Bayhan'a yardım etti", 4)
	mahalle.emre.kizginlik = 0.0
	mahalle.emre.soyle(["Eline sağlık! Al şu 30 lirayı.", "Bak ne güzel, çalmadan da oluyormuş.", "Sende fırıncı bileği var evlat."].pick_random(), 3.5)
	Ses.cal("firin_zili", ege.global_position)
	var g: Node3D = (mahalle.esyalar["tepsi"] as Etkilesimli).bilgi["govde"]
	seref.bekle(6.0, func() -> void: g.visible = true)


func emre_konus(e: Emre) -> void:
	var n := Durum.emre_dost
	var l: Array = []
	if n >= int(Veri.denge["cirak_tepsi"]) and Durum.itibar > -20:
		l.append(["Teklifi kabul et: fırının çırağı ol", func() -> void:
			_kapat()
			bitir("cirak")])
	l.append(["Yardım edeyim mi?", func() -> void:
		_kapat()
		e.soyle("Ocağın önündeki tepsiyi al, tezgâhtaki kırmızı örtüye koy. (%d/%d)" % [n, int(Veri.denge["cirak_tepsi"])], 4.5)])
	l.append(["Bir simit alabilir miyim?", func() -> void:
		_kapat()
		e.soyle("Afiyet olsun, bu benden!" if Durum.bar_dolu() else "Önce MyPiGross'ta 120 ürüne bak. Mahalle kuralı, ben koymadım.", 4.0)
		if Durum.bar_dolu():
			ege.enerji = 1.0])
	l.append(["Özür dile", func() -> void:
		_kapat()
		e.kizginlik = 0.0
		e.kovuldu = 0.0
		e.soyle("Özrün kabul. Ama ellerini görebileceğim bir yerde tut.", 3.5)])
	l.append(["Hiç, kokuya geldim", _kapat])
	var s := "%s: “Evlat, üç gündür... yani üç tepsidir bana yardım ediyorsun. Bu fırın bir gün senin olabilir.”" % e.ad if l.size() > 4 else ("%s: “Sen yine mi geldin?! Oklavam nerede?”" % e.ad if e.kizginlik > 40.0 else "%s: “Hoş geldin! Simit yeni çıktı.”" % e.ad)
	_ac(pencere.secim.bind(s, l))


## Doom gördü. Kaçış yok.
func doom_oldur(d: Doom) -> void:
	if bitti or ege.oldu:
		return
	ege.dolaptan_cik()
	ege.kilitli = true
	Durum.olum += 1
	var a := d.global_position + Vector3.UP * 2.0
	var b := ege.global_position + Vector3.UP * 1.1
	var n := MeshInstance3D.new()
	var k := CylinderMesh.new()
	k.top_radius = 0.09
	k.bottom_radius = 0.09
	k.height = maxf(a.distance_to(b), 0.1)
	k.material = Doku.isik("6dff9a", 9.0)
	n.mesh = k
	mahalle.add_child(n)
	n.global_position = (a + b) * 0.5
	n.global_basis = Basis(Quaternion(Vector3.UP, (b - a).normalized()))
	Ses.cal("g_carpma_1", null, 6.0, 0.5)
	Ses.cal("tatbikat_alarmi", null, -4.0, 0.5)
	ege.kul_ol()
	var t := n.create_tween()
	t.tween_property(n, "scale", Vector3(0.05, 1, 0.05), 0.5)
	t.tween_callback(n.queue_free)
	seref.bekle(1.5, func() -> void:
		if not bitti:
			_ac(pencere.olum.bind(_hastane, func() -> void:
				ege.diril()
				_kapat()
				bitir("doom"))))


func _hastane() -> void:
	ege.diril()
	_kapat()
	for c: Dictionary in Durum.cep:
		(market.urunler[c["id"]] as Urun).rafa_don()
	Durum.cep = []
	Durum.para_ekle(-int(Veri.denge["hastane_kurus"]))
	Durum.saat += 30.0
	Durum.suphe_ekle(-100.0)
	mahalle.kilik = 0.0
	mahalle.doom.uyu()
	ege.isinlan(Mahalle.HASTANE + Vector3.UP * 0.05, 0.0)
	Olay.cep_degisti.emit()
	seref.de("Doktorlar seni bir kavanozdan geri topladı. Kül tablosu parası: %s" % Veri.tl(int(Veri.denge["hastane_kurus"])), Color("ffb3a8"))


# --- yazışma: NPC'ler Claude ya da Codex'e bağlıysa onlarla, değilse hazır cevaplarla

func yazis() -> void:
	var h := seref.hedef()
	if not h is Kisi or ege.incelenen:
		seref.de("Yazışmak için birine bak ve Y'ye bas.")
		return
	if h is Doom and mahalle.kilik <= 0.0:
		return
	if h != sohbet_kisi:
		_konusma.clear()
	sohbet_kisi = h
	(h as Kisi).don(ege.global_position, 1.0, 60.0)
	_ac(pencere.sohbet.bind(sohbet_kisi, _konusma, _soyle))


func _soyle(metin: String) -> void:
	metin = metin.strip_edges().left(240)
	if metin.is_empty() or Zeka.mesgul() or not is_instance_valid(sohbet_kisi):
		return
	_konusma.append([Durum.lakap(), metin])
	pencere.sohbet_yaz(_konusma)
	var k := sohbet_kisi
	if Zeka.secili() > 0:
		var son := _konusma.slice(maxi(0, _konusma.size() - 8)).map(func(x: Array) -> String: return "%s: %s" % [x[0], x[1]])
		if Zeka.sor(Zeka.kimlik_metni(k), "\n".join(son) + "\n%s:" % k.ad, _cevap.bind(k)):
			pencere.sohbet_bekle(k.ad)
			return
	_cevap(Zeka.hazir(metin), k)


func _cevap(c: Dictionary, k: Kisi) -> void:
	if not is_instance_valid(k):
		return
	var hata := str(c.get("hata", ""))
	if not hata.is_empty():
		_konusma.append(["", hata])
		c = Zeka.hazir(str(_konusma[maxi(0, _konusma.size() - 2)][1]))
	_konusma.append([k.ad, str(c["soz"])])
	k.soyle(str(c["soz"]), 6.0)
	k.duygu(Zeka.DUYGULAR.get(c["duygu"], "dots3"))
	if pencere.acik == "sohbet":
		pencere.sohbet_yaz(_konusma)
	npc_eylem(k, str(c["eylem"]))


## Yapay zekâ yalnızca bu listeden seçebilir. Her biri kişi başına günde bir kez işler, satın alma kuralına dokunamaz.
func npc_eylem(k: Kisi, eylem: String) -> bool:
	var anahtar := "%d_%s" % [k.get_instance_id(), eylem]
	if eylem == "yok" or not k.eylemler().has(eylem) or _verilen.has(anahtar):
		return false
	_verilen[anahtar] = true
	match eylem:
		"affet":
			Durum.suphe_ekle(-35.0)
			Durum.ofke_ekle(-12.0)
			if k is Emre:
				(k as Emre).kizginlik = 0.0
				(k as Emre).kovuldu = 0.0
			seref.de("%s gönlünü aldı." % k.ad, Color("b8f5c4"))
		"supheli":
			Durum.suphe_ekle(20.0)
			seref.de("%s senden şüphelendi." % k.ad, Color("ffb3a8"))
		"hediye":
			ege.enerji = 1.0
			k.set_meta("ikram", true)
			k.set("_hediye", true)
			Ses.cal("chop", ege.global_position)
			seref.de("%s sana yiyecek ikram etti." % k.ad, Color("b8f5c4"))
		"sir":
			seref.de(_sir(), Color("ffe9a8"))
		"kac":
			(k as Mahalleli).kac()
		"polis":
			mahalle.polis_cagir(ege.global_position)
			Durum.suphe_ekle(25.0)
		"kovala":
			(k as Polis).kovala()
		"kov":
			(k as Emre).kovala()
		"oldur":
			(k as Doom).mh.kilik = 0.0
			(k as Doom).oldur(ege)
	return true


func _sir() -> String:
	var l := ["Doom şu an %s." % ("tahtında uyuyor" if mahalle.doom.uyuyor() else "kalede dolaşıyor"), "Kayıp kedi Paşa arka sokağın en dibinde."]
	var y := Veri.serefsizlikler.filter(func(t: Dictionary) -> bool: return not Durum.yapilan.has(t["id"]))
	if not y.is_empty():
		l.append("Denenmemiş bir şerefsizlik: “%s”" % y.pick_random()["ipucu"])
	return "Sır: " + str(l.pick_random())


func mudur_konus(m: Calisan) -> void:
	var l: Array = []
	var z := Durum.zarar
	if Durum.itibar >= 80:
		l.append(["Teklifi kabul et: müdür ol", func() -> void:
			_kapat()
			bitir("mudur")])
	if z > 0 and Durum.para > 0:
		var t := mini(z, Durum.para)
		l.append(["Zararı öde (%s)" % Veri.tl(t), func() -> void:
			Durum.para_ekle(-t)
			Durum.zarar -= t
			Olay.zarar_degisti.emit(Durum.zarar)
			Durum.itibar_ekle(clampi(t / 5000, 2, 25), "Zararı ödedi")
			_kapat()
			m.soyle("Dürüstlüğün gözlerimi yaşarttı.")])
	l.append(["Hiç, öyle bakıyordum", _kapat])
	var s := "Müdür: “Ege, senin gibisi bu markete lazım. Anahtarları al.”" if Durum.itibar >= 80 else ("Müdür: “Yine mi sen?!”" if Durum.itibar <= -20 else "Müdür: “Buyurun, bir sorun mu var?”")
	_ac(pencere.secim.bind(s, l))


func _bakildi(id: String) -> void:
	market.tabelalar[str(Veri.urun(id)["reyon"])].yenile()
	var n := Durum.bakilan.size()
	if n in [30, 60, 90]:
		seref.de("%s: “%s”" % [Durum.lakap(), {30: "Dörtte biri bitti. Ayaklarım da.", 60: "Yarısı! Kimse durduramaz.", 90: "Son 30. Gözlerim kapanıyor."}[n]], Color("ffe9a8"))
		Ses.cal("basari")
	elif randf() < 0.3:
		seref.de("%s: “%s”" % [Durum.lakap(), Veri.soz("ege_bakma")], Color("ffe9a8"))


func _bar_doldu() -> void:
	if not is_instance_valid(ege):
		return
	Ses.cal("konfeti")
	Ses.cal("basari")
	for c in ["e8413c", "ffd23f", "3fa7ff", "5fd86b", "d85fc8"]:
		Efekt.parca(ege.global_position + Vector3(0, 2.4, 0) + ege.onu() * 1.5, Color(c), 40, 5.0, 0.06, 2.2, -3.5)
	seref.anons("Alışveriş başladı! Bütün ürünlere bakan ilk müşterimiz: %s!" % Veri.denge["karakter_adi"])


func ipucu_goster() -> void:
	if _ipucu_bekle > 0.0:
		seref.de("İpucu %d saniye sonra." % ceili(_ipucu_bekle))
		return
	var e: Urun = null
	for id: String in market.urunler:
		var u: Urun = market.urunler[id]
		if not Durum.bakilan.has(id) and (e == null or u.ev.origin.distance_to(ege.global_position) < e.ev.origin.distance_to(ege.global_position)):
			e = u
	if e == null:
		seref.de("Bakılmamış ürün kalmadı!")
		return
	_ipucu_bekle = float(Veri.denge["ipucu_bekleme"])
	_ok.global_position = e.ev.origin + Vector3(0, 0.75, 0)
	_ok.visible = true
	Ses.cal("sira_numarasi")
	seref.de("En yakın bakılmamış ürün: %s reyonu" % e.bilgi["reyon"])
	var t := _ok.create_tween()
	t.tween_interval(12.0)
	t.tween_callback(_ok.hide)


func _afis_kontrol() -> void:
	if not is_instance_valid(market):
		return
	if Durum.itibar <= -40 and _afisler.is_empty():
		for k: Array in [[Vector3(-13.0, 2.0, -13.86), 0.0], [Vector3(4.6, 2.2, -17.96), 0.0], [Vector3(21.95, 2.4, 8.0), -90.0], [Vector3(-21.95, 2.6, 5.6), 90.0]]:
			var n := Node3D.new()
			n.position = k[0]
			n.rotation_degrees.y = k[1]
			market.add_child(n)
			var y := Yapici.new()
			y.kutu(Vector3(1.0, 1.4, 0.03), Vector3.ZERO, Yapici.mat("f4e3bd", 0.9))
			y.bitir(n)
			Yapici.etiket(n, "ARANIYOR", Vector3(0, 0.52, 0.02), Vector3.ZERO, 72, Color("a02020"), 0.0028)
			var r := Sprite3D.new()
			r.texture = load("res://assets/ikon.png")
			r.pixel_size = 0.62 / r.texture.get_width()
			r.position = Vector3(0, 0.05, 0.02)
			n.add_child(r)
			Yapici.etiket(n, "%s\nÖdül: 1 poşet cips" % Durum.lakap(), Vector3(0, -0.48, 0.02), Vector3.ZERO, 40, Color("3a2a18"), 0.0028)
			_afisler.append(n)
		if hud:
			seref.de("Duvarlara afişin asıldı. Fotoğraf fena değil.", Color("ffb3a8"))
	elif Durum.itibar > -30 and not _afisler.is_empty():
		for a in _afisler:
			a.queue_free()
		_afisler.clear()


## Zarar arttıkça müşteriler kaçmaya başlar.
func _kaos(z: int) -> void:
	if not is_instance_valid(seref):
		return
	var k := z / (int(Veri.denge["zarar_siniri_kurus"]) / 4)
	if k > int(get_meta("kaos", 0)):
		set_meta("kaos", k)
		seref.anons(["", "Lütfen ürünleri fırlatmayalım.", "Kim yapıyorsa dursun. Rica ediyoruz.", "Bu market ağlıyor. Biz de ağlıyoruz."][mini(k, 3)])
		for m: Musteri in seref.musteriler(12.0, ege.global_position):
			m.kac()
	elif z == 0:
		set_meta("kaos", 0)


func kaos() -> int:
	return int(get_meta("kaos", 0))


func _notification(w: int) -> void:
	var suruyor := oynaniyor and not bitti
	if w == NOTIFICATION_WM_CLOSE_REQUEST and suruyor:
		Durum.kaydet()
	elif w == NOTIFICATION_APPLICATION_PAUSED and suruyor:   # telefonda başka uygulamaya geçildi
		Durum.kaydet()
		if pencere.acik == "":
			_ac(pencere.duraklat.bind(_kapat, _menuye_kaydet))
	elif w == NOTIFICATION_WM_GO_BACK_REQUEST:   # Android geri tuşu
		if suruyor and pencere.acik == "":
			_ac(pencere.duraklat.bind(_kapat, _menuye_kaydet))
		elif suruyor and pencere.acik != "secim":
			_kapat()
		elif pencere.acik == "ana":
			get_tree().quit()
