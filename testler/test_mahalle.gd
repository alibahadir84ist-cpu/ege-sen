extends TestTemel
## Mahalle: sokak, trafik, polis, Emre Bayhan'ın fırını ve 50 şerefsizlik. Gerçek tuşlarla.

var m: Mahalle
var _gorulen := {}


func _enter_tree() -> void:
	Olay.serefsizlik.connect(func(t: Dictionary, _p: int, _k: int, _i: bool, _g: bool) -> void: _gorulen[t["id"]] = true)


func _ready() -> void:
	await bastan()
	await calistir([["M251 M358 kapıdan mahalleye çıkış", cikis], ["M255 harita", harita], ["yollar her yere varıyor", yollar], ["M252 M253 trafik", trafik], ["M260 park", park], ["M261 gezen mahalleli", gezen],
		["M259 scooter", scooter], ["M256 zula", zula], ["M257 M231 karaborsacı", karaborsa], ["M266 M267 M268 M269 çay, dilek, kedi, çöp", iyilikler], ["M262 M263 polis ve karakol", polis], ["polisten saklanma", polis_kacis],
		["M264 M265 öfke ve terlik", ofke], ["M271-M277 bahçeler", bahceler], ["M278-M284 arabalar ve yol", arabalar], ["M285-M294 park ve meydan", meydan], ["M295-M305 durak, simitçi, polis", sokak],
		["M321 M324 Emre'nin fırını", firin], ["M322 M323 Emre kovalar", kovalama], ["M306-M312 fırın I", firin1], ["M313-M320 fırın II", firin2], ["50 şerefsizliğin hepsi", hepsi], ["M258 M357 gece ve ses", gece], ["M360 kayıt", kayit],
		["M254 otobüsle bitirme", durak], ["M270 M325 sürgün ve çırak sonları", sonlar]])


func bastan() -> void:
	await yeni()
	m = o.mahalle
	await yalniz()


func sifirla() -> void:
	Durum.suphe = 0.0
	Durum.ofke = 0.0
	Suc.kor_sure = 0.0


## Mahalledeki bir eşyanın karşısına geçer.
func git(ad: String, yon := Vector3.BACK, uzak := 1.6, yukari := 0.6) -> Etkilesimli:
	await birak("egil")
	var e: Etkilesimli = m.esyalar[ad]
	await karsisina(e.global_position + Vector3.UP * yukari, uzak, yon)
	return e


## Menüden gerçekten seçilebildiğini ve sayıldığını doğrular.
func sec(id: String, ad: String, yon := Vector3.BACK, uzak := 1.6, yukari := 0.6) -> Etkilesimli:
	sifirla()
	var once := yapildi(id)
	var e := await git(ad, yon, uzak, yukari)
	var oldu := await menuden(id)
	dogru(oldu and yapildi(id) == once + 1, "%s (%s)%s" % [Veri.seref_haritasi[id]["ad"], id, "" if oldu else ", hedef: " + str(o.ege.hedef)])
	return e


func kisiye(k: Kisi, uzak := 1.4, arkadan := false) -> void:
	await birak("egil")
	k.dur()
	k._bekle = 3.0
	await karsisina_kisi(k, uzak, arkadan)


func karsisina_kisi(k: Kisi, uzak: float, arkadan: bool) -> void:
	bosaltma_haric = k
	var y := k.ileri() * (-1.0 if arkadan else 1.0)
	await karsisina(k.global_position + Vector3.UP * 1.0 * k.boy, uzak, y)
	bosaltma_haric = null


# --- dünya

func cikis() -> void:
	dogru(m != null, "mahalle kurulur")
	dogru(Veri.serefsizlikler.size() == 139, "defterde 139 şerefsizlik var")
	o.ege.isinlan(Vector3(12, 0.02, 15), PI)
	esit(m.yer_adi(o.ege.global_position), "MyPiGross", "içerideyken yer adı")
	await saniye(0.2)
	await tut("ileri")
	for i in 200:
		await kareler(1)
		if o.ege.global_position.z > 22.0:
			break
	await birak("ileri")
	dogru(o.oynaniyor and not o.bitti and o.ege.global_position.z > 21.0, "kapıdan çıkınca gün bitmez, sokağa çıkılır")
	dogru("Cadde" in m.yer_adi(o.ege.global_position), "yer adı değişir: " + m.yer_adi(o.ege.global_position))
	await kareler(3)
	dogru(o.hud.yer_yazi != null and "Öfke" in o.hud.yer_yazi.text, "ekranda yer ve öfke yazar")
	dogru("durağına" in o.hud.alt_yazi.text, "durak anlatılır")
	dogru(m.zemin(o.ege.global_position) == 0.0 and absf(o.ege.global_position.y) < 0.1, "zemin düz")


func harita() -> void:
	await bas("harita")
	esit(o.pencere.acik, "harita", "M haritayı açar")
	await bas("harita")
	esit(o.pencere.acik, "", "M kapatır")


func yollar() -> void:
	for h: Array in [["fırın", Vector3(-18, 0, 43)], ["tezgâhın arkası", Vector3(-18.5, 0, 49.2)], ["park", Vector3(30, 0, 51)], ["karakol", Mahalle.KARAKOL], ["arka sokak", Vector3(-38, 0, 57)], ["evin", Mahalle.EV_KAPI + Vector3(0, 0, -2)], ["kale kapısı", Vector3(0, 0, 158)], ["taht", Vector3(0, 0, 194)]]:
		var y := m.yol(Vector3(12, 0, 22), h[1])
		dogru(y.size() > 2 and y[-1].distance_to(h[1]) < 2.5, "marketten %s yolu var (%d adım)" % [h[0], y.size()])


func trafik() -> void:
	var t := m.trafik
	var x := t.arabalar.map(func(a: Dictionary) -> float: return (a["g"] as Node3D).position.x)
	await saniye(1.5)
	var giden := 0
	for i in x.size():
		giden += 1 if absf((t.arabalar[i]["g"] as Node3D).position.x - x[i]) > 1.0 else 0
	dogru(giden >= 4, "arabalar gider (%d)" % giden)
	# yola çıkınca dururlar
	var a: Dictionary = t.arabalar[0]
	(a["g"] as Node3D).position.x = 50.0
	a["hiz"] = 7.0
	o.ege.isinlan(Vector3(64, 0.02, 31.3))
	await saniye(3.0)
	dogru(float(a["hiz"]) < 0.4 and (a["g"] as Node3D).position.x < 62.5, "önüne çıkınca araba durur (%.1f)" % (a["g"] as Node3D).position.x)
	o.ege.isinlan(Vector3(60, 0.02, 21))
	(a["g"] as Node3D).position.x = -30.0
	for b in t.arabalar.slice(1):
		(b["g"] as Node3D).position.x = 80.0 * float(b["yon"]) + randf() * 4.0
	t.kirmizi = true
	t._sayac = 6.0
	await saniye(5.0)
	dogru((a["g"] as Node3D).position.x < -6.0 and float(a["hiz"]) < 0.5, "kırmızıda durur (%.1f)" % (a["g"] as Node3D).position.x)
	await saniye(5.0)
	dogru((a["g"] as Node3D).position.x > -4.0, "yeşilde geçer")


func park() -> void:
	for e in ["cesme", "heykel", "salincak", "bank_0", "guvercin", "top", "simit_araba", "telefon", "tavla"]:
		dogru(m.esyalar.has(e), "var: " + e)
	await git("heykel", Vector3(0, 0, -1), 2.4, 1.0)
	dogru("heykeli" in str(o.ege.hedef.get("ad")), "heykele bakılır")
	o.ege.enerji = 0.1
	await git("bank_3", Vector3(0, 0, -1), 1.4, 0.4)
	await bas("kullan")
	dogru(o.ege.enerji > 0.9, "banka oturunca dinlenir")


func gezen() -> void:
	var l := m.mahalleliler().filter(func(k: Mahalleli) -> bool: return k.rol.is_empty())
	esit(l.size(), 12, "12 mahalleli")
	var y := l.map(func(k: Kisi) -> Vector3: return k.global_position)
	var duvar := 0
	for i in 40:
		await saniye(0.5)
		for k: Mahalleli in l:
			var h := Vector2i(floori(k.global_position.x), floori(k.global_position.z))
			if m.izgara.is_in_boundsv(h) and m.izgara.is_point_solid(h):
				duvar += 1
	var giden := 0
	for i in l.size():
		giden += 1 if (l[i] as Kisi).global_position.distance_to(y[i]) > 3.0 else 0
	dogru(giden >= 8, "çoğu gezer (%d)" % giden)
	dogru(duvar <= 6, "duvarın içinden geçmezler (%d)" % duvar)


func scooter() -> void:
	var p := Durum.para
	var s := await git("scooter_1", Vector3(0, 0, -1), 1.5, 0.6)
	await bas("kullan")
	dogru(o.ege.binek != null and not s.visible, "kiralanıp binilir")
	esit(p - Durum.para, 2500, "25 TL kira")
	o.ege.isinlan(Vector3(20, 0.02, 82), PI / 2)
	await tut("ileri")
	await saniye(1.6)
	dogru(Vector2(o.ege.velocity.x, o.ege.velocity.z).length() > 9.0, "koşmaktan hızlı (%.1f)" % Vector2(o.ege.velocity.x, o.ege.velocity.z).length())
	await birak("ileri")
	await bas("kullan")
	dogru(o.ege.binek == null and s.visible, "E ile inilir")


func zula() -> void:
	Durum.cep = []
	Durum.cebe_koy("biftek")
	Durum.cebe_koy("elma")
	var g := Durum.ganimet()
	await git("ev", Vector3(0, 0, -1), 1.5, 1.0)
	await bas("kullan")
	dogru(Durum.cep.is_empty() and Durum.zula.size() == 2 and Durum.ganimet() == g, "cep zulaya boşalır, ganimet sayılır")
	o.ege_yakalandi()
	dogru(Durum.zula.size() == 2, "yakalanınca zula gitmez")


func karaborsa() -> void:
	sifirla()
	var k: Mahalleli = get_tree().get_nodes_in_group("rol_karaborsa")[0]
	var p := Durum.para
	var d := 0
	for c: Dictionary in Durum.zula:
		d += int(int(c["deger"]) * 0.7)
	await kisiye(k)
	await bas("kullan")
	esit(o.pencere.acik, "secim", "teklif gelir")
	(o.pencere.find_children("*", "Button", true, false)[0] as Button).pressed.emit()
	await kareler(3)
	esit(Durum.para - p, d, "yüzde 70'ine satılır")
	dogru(Durum.zula.is_empty(), "zula boşalır")


func iyilikler() -> void:
	o.ege.enerji = 0.0
	await git("cay", Vector3(0, 0, -1), 1.4, 0.7)
	await bas("kullan")
	dogru(o.ege.enerji > 0.9, "çay enerji verir")
	await saniye(0.3)
	var p := Durum.para
	await git("cesme", Vector3(0, 0, -1), 5.0, 0.6)
	await bas("kullan")
	esit(p - Durum.para, 100, "dilek 1 TL")
	Durum.itibar = 0
	await git("pasa", Vector3(1, 0, 0), 1.3, 0.4)
	await bas("kullan")
	dogru(Durum.kedi_bulundu and Durum.itibar == 10, "kayıp kedi bulunur")
	await sec("cop_devir", "cop_2", Vector3(0, 0, -1), 1.5, 0.6)
	Durum.itibar = 0
	await git("cop_2", Vector3(0, 0, -1), 1.5, 0.4)
	await bas("kullan")
	dogru(Durum.itibar == 3 and not m.esyalar["cop_2"].has_meta("bitti_cop_devir"), "çöp toplanınca itibar gelir")


# --- polis ve öfke

func polis() -> void:
	sifirla()
	Durum.yakalanma = 0
	var g: Polis = get_tree().get_nodes_in_group("polis")[0]
	o.ege.isinlan(Vector3(-20, 0.02, 21.5), PI / 2)
	bosalt(o.ege.global_position, g)
	g.global_position = Vector3(-31, 0, 21.5)
	g.rotation.y = PI / 2
	g.dur()
	g.gorus = true
	Durum.suphe = 95.0
	await saniye(0.4)
	dogru(g.kovaliyor() and o.kovalaniyor(), "şüphe yüksekse polis kovalar")
	Durum.cebe_koy("elma")
	for i in 40:
		await saniye(0.2)
		if Durum.yakalanma > 0:
			break
	esit(Durum.yakalanma, 1, "yakalar")
	dogru(o.ege.global_position.distance_to(Mahalle.KARAKOL) < 6.0 and Durum.cep.is_empty(), "karakolun önüne götürür, cep boşalır")
	g.gorus = false


func polis_kacis() -> void:
	sifirla()
	var g: Polis = get_tree().get_nodes_in_group("polis")[0]
	o.ege.isinlan(Vector3(-60, 0.02, 82))
	g.global_position = Vector3(-30, 0, 21)
	g.kovala()
	Suc.son_gorulen = Vector3(-34, 0, 22)
	await saniye(8.5)
	dogru(not g.kovaliyor(), "izini kaybedince vazgeçer")
	g.global_position = Vector3(12, 0, 24)
	var gv: Guvenlik = o.seref.guvenlikler()[0]
	o.ege.isinlan(Vector3(12, 0.02, 26))
	gv.global_position = Vector3(12, 0, 15)
	gv.kovala()
	await saniye(0.4)
	dogru(not gv.kovaliyor(), "market güvenliği sokağa çıkmaz")


func ofke() -> void:
	sifirla()
	var t: Mahalleli = null
	for k: Mahalleli in m.mahalleliler():
		if k.teyze:
			t = k
			break
	dogru(t != null, "teyze var")
	t.global_position = Vector3(-16, 0, 80)
	o.ege.isinlan(Vector3(-12, 0.02, 80), PI / 2)
	t.dur()
	t._bekle = 0.0
	t._terlik = 0.0
	t.isi = Mahalleli.Is.DUR
	t.sure = 20.0
	t.rotation.y = PI / 2
	t.gorus = true
	await kareler(3)
	o.ege.enerji = 1.0
	Suc.isle("posta", o.ege.global_position)
	dogru(Durum.ofke > 2.0, "görülünce mahalle öfkelenir (%.1f)" % Durum.ofke)
	await saniye(0.8)
	dogru(o.ege.enerji < 0.8 and "erli" in t.son_soz(), "teyze terliği tutturur")
	t.gorus = false
	Durum.ofke = 50.0
	await saniye(2.0)
	dogru(Durum.ofke < 50.0, "öfke zamanla diner")


# --- mahalle şerefsizlikleri

func bahceler() -> void:   # M271 M272 M273 M274 M275 M276 M277
	await sec("zil_kac", "zil_0", Vector3(0, 0, 1), 1.4, 1.0)
	o.ege.isinlan(Vector3(-70, 0.02, 84))
	await saniye(2.4)
	var ev := m.mahalleliler().filter(func(k: Mahalleli) -> bool: return k.isi == Mahalleli.Is.EVDEN)
	dogru(ev.size() == 1, "ev sahibi kapıya çıkar")
	await sec("posta", "posta_0", Vector3(0, 0, 1), 1.4, 0.9)
	var c := await sec("cuce", "cuce", Vector3(0, 0, 1), 1.4, 0.5)
	dogru(c.global_position.distance_to(Vector3(30, 1.95, 57)) < 0.1, "cüce çeşmenin tepesinde")
	var cm := await sec("camasir", "camasir", Vector3(0, 0, 1), 1.6, 1.4)
	dogru((((cm.bilgi["bez"][0] as MeshInstance3D).mesh as BoxMesh).material as StandardMaterial3D).albedo_color.b > 0.7, "çamaşırlar pembe")
	await sec("hortum", "hortum", Vector3(0, 0, -1), 1.4, 0.5)
	await saniye(1.0)
	dogru(Efekt.lekeler.any(func(l: Node3D) -> bool: return is_instance_valid(l) and l.global_position.z > 85.0), "su birikintisi olur")
	await sec("cim_yazi", "cim", Vector3(0, 0, -1), 1.5, 0.5)
	await sec("yumurta", "pencere_0", Vector3(0, 0, 1), 2.0, 0.6)


func arabalar() -> void:   # M278 M279 M280 M281 M282 M283 M284
	var i := 0
	for id in ["araba_alarm", "egzoz", "lastik", "beni_yika", "sahte_ceza"]:
		await sec(id, "araba_%d" % i, Vector3(0, 0, 1) if m.esyalar["araba_%d" % i].global_position.z < 82.0 else Vector3(0, 0, -1), 2.2, 0.9)
		i += 1
	await sec("trafik_isik", "trafik", Vector3(0, 0, -1), 1.4, 0.7)
	dogru(m.trafik.bozuk > 30.0, "ışıklar bozulur")
	var i2 := 0
	for a: Dictionary in m.trafik.arabalar:   # hepsi kavşağa yaklaşıyor olsun
		(a["g"] as Node3D).position.x = -float(a["yon"]) * (22.0 + (i2 / 2) * 9.0)
		i2 += 1
	await saniye(8.0)
	dogru(m.trafik.duran() >= 3, "trafik kilitlenir (%d araç duruyor)" % m.trafik.duran())
	m.trafik.bozuk = 0.01
	await sec("koni", "koni", Vector3(0, 0, 1), 1.6, 0.4)
	dogru(m.trafik.koni > 30.0, "yol kapanır")
	m.trafik.koni = 0.0


func meydan() -> void:   # M285 M286 M287 M288 M289 M290 M291 M292 M293 M294
	await sec("tabela_cevir", "yon", Vector3(0, 0, -1), 1.4, 1.4)
	dogru(m.mahalleliler().any(func(k: Mahalleli) -> bool: return k.isi == Mahalleli.Is.ADRES), "birileri kaleye yürür")
	await sec("cesme_kopuk", "cesme", Vector3(0, 0, -1), 5.0, 0.6)
	var p := Durum.para
	await sec("cesme_para", "cesme", Vector3(0, 0, -1), 5.0, 0.6)
	esit(Durum.para - p, 4500, "45 TL dilek parası")
	var gv := await sec("guvercin", "guvercin", Vector3(0, 0, -1), 2.4, 0.3)
	await saniye(1.5)
	dogru((gv.bilgi["kuslar"][0] as Node3D).position.y > 3.0, "kuşlar havalanır")
	var b := await sec("bank_boya", "bank_0", Vector3(0, 0, 1), 1.5, 0.5)
	dogru(not (b.bilgi["yazi"] as Node3D).visible, "yazı sökülür")
	await sec("salincak", "salincak", Vector3(0, 0, 1), 1.8, 1.2)
	await sec("heykel", "heykel", Vector3(0, 0, -1), 2.4, 1.0)
	var t := await sec("top_cati", "top", Vector3(1, 0, 0), 1.4, 0.35)
	await saniye(1.5)
	dogru(t.global_position.y > 8.0, "top çatıda")
	var tv := await sec("tavla", "tavla", Vector3(0, 0, -1), 1.4, 0.7)
	dogru(not (tv.bilgi["tas"][0] as Node3D).visible, "taşlar saçılır")
	await saniye(2.6)
	await sec("cay_tuz", "cay", Vector3(0, 0, -1), 1.4, 0.7)


func sokak() -> void:   # M295 M296 M297 M298 M299 M300 M301 M302 M303 M304 M305
	await sec("durak_yalan", "durak", Vector3(0, 0, 1), 1.8, 1.2)
	await saniye(1.0)
	dogru((get_tree().get_nodes_in_group("rol_durak")[0] as Kisi).global_position.distance_to(Vector3(21.2, 0, 21)) > 2.0, "bekleyenler koşar")
	await sec("ipli_para", "durak", Vector3(0, 0, 1), 1.8, 1.2)
	await sec("scooter", "scooter_0", Vector3(0, 0, -1), 1.4, 0.6)
	dogru(o.ege.binek != null, "kaçırılan scooter sürülür")
	await bas("kullan")
	await sec("simit_asir", "simit_araba", Vector3(-0.4, 0, -1), 1.8, 1.0)
	await sec("pizza", "telefon", Vector3(0, 0, -1), 1.6, 1.2)
	await saniye(4.4)
	dogru(m.mahalleliler().any(func(k: Kisi) -> bool: return k.ad == "Pizzacı"), "pizzacı yola çıkar")
	await sec("siren", "polis_arabasi", Vector3(0, 0, 1), 2.2, 0.9)
	await sec("su_kesinti", "ilan", Vector3(1, 0, 0), 1.6, 1.3)
	dogru("KESİK" in (m.esyalar["ilan"].bilgi["yazi"] as Label3D).text, "ilan değişir")
	await sec("kedi_ordusu", "kediler", Vector3(0, 0, -1), 1.8, 0.3)
	o.ege.isinlan(Vector3(-30, 0.02, 57))
	await saniye(3.5)
	dogru((m.esyalar["kediler"].bilgi["kediler"][0] as Node3D).global_position.distance_to(o.ege.global_position) < 4.0, "kediler peşinden gelir")
	sifirla()
	var g: Polis = get_tree().get_nodes_in_group("polis")[1]
	g.global_position = Vector3(-60, 0, 37)
	g.isi = Polis.Is.DEVRIYE
	await kisiye(g, 1.3, true)
	dogru(await menuden("polis_sapka"), "polis şapkası")
	dogru(not g.sapka.visible, "şapka gider")
	var k: Mahalleli = m.mahalleliler().filter(func(x: Mahalleli) -> bool: return x.rol.is_empty() and x.isi != Mahalleli.Is.EVDEN)[0]
	k.isi = Mahalleli.Is.DUR
	k.sure = 9.0
	k.global_position = Vector3(-70, 0, 37)
	await kisiye(k)
	dogru(await menuden("yanlis_adres"), "yanlış adres")
	dogru(k.isi == Mahalleli.Is.ADRES, "kaleye doğru yola çıkar")
	await sec("cop_devir", "cop_0", Vector3(0, 0, -1), 1.5, 0.6)


# --- fırın

func firin() -> void:
	sifirla()
	var e := m.emre
	esit(e.ad, "Emre Bayhan", "fırının sahibi Emre Bayhan")
	dogru("EMRE BAYHAN" in (m.esyalar["firin_tabela"].bilgi["yazi"] as Label3D).text, "tabelada adı yazar")
	o.ege.isinlan(Vector3(-18, 0.02, 36.5), PI)
	await kareler(3)
	await tut("ileri")
	await saniye(2.0)
	await birak("ileri")
	dogru(e.iceride() and o.ege.global_position.z > 42.0, "kapıdan yürüyerek girilir")
	esit(m.yer_adi(o.ege.global_position), "Emre Bayhan Fırını", "yer adı")
	e.isi = Emre.Is.TEZGAH
	e.arkasi_donuk = false
	e.rotation.y = PI
	await kisiye(e, 2.4)   # tezgâhın müşteri tarafından
	dogru(o.ege.global_position.z < 46.4 and o.ege.hedef == e, "tezgâhın önünden Emre'ye bakılır")
	await bas("kullan")
	esit(o.pencere.acik, "secim", "Emre konuşur")
	(o.pencere.find_children("*", "Button", true, false)[-1] as Button).pressed.emit()
	await kareler(2)
	e.sure = 0.0
	e._bekle = 0.0
	await saniye(0.3)
	dogru(e.arkasi_donuk, "arada fırına döner")
	var p := Durum.para
	await git("tepsi", Vector3(0, 0, -1), 1.3, 0.2)
	await bas("kullan")
	dogru(o.tepsi_elde, "tepsi alınır")
	await git("vitrin_raf", Vector3(0, 0, -1), 1.3, 0.1)
	await bas("kullan")
	dogru(not o.tepsi_elde and Durum.emre_dost == 1 and Durum.para == p + 3000, "tepsi taşınınca Emre 30 TL verir")


func kovalama() -> void:
	sifirla()
	var e := m.emre
	e.kizginlik = 0.0
	e.global_position = Emre.YER
	e.isi = Emre.Is.TEZGAH
	e.arkasi_donuk = false
	e.sure = 30.0
	e._bekle = 0.0
	e.rotation.y = PI
	e.gorus = true
	o.ege.isinlan(Vector3(-20, 0.02, 44.5), PI)
	await kareler(20)
	Suc.isle("simit_cal", o.ege.global_position)
	dogru(e.kizginlik > 40.0 and e.isi == Emre.Is.TEZGAH, "ilkinde yalnızca kızar")
	Suc.isle("simit_isir", o.ege.global_position)
	dogru(e.isi == Emre.Is.KOVALA and e.oklava.visible, "ikincisinde oklavayla kovalar")
	var p := Durum.para
	for i in 60:
		await saniye(0.2)
		if o.ege.global_position.z < 38.0:
			break
	dogru(o.ege.global_position.z < 38.0 and p - Durum.para == 5000, "yakalayınca dükkândan atar, 50 TL keser")
	dogru(e.kovuldu > 20.0, "bir süre kovulmuş sayılırsın")
	for i in 40:
		await saniye(0.25)
		if e.isi == Emre.Is.TEZGAH:
			break
	esit(e.isi, Emre.Is.TEZGAH, "Emre tezgâha döner")
	o.ege.isinlan(Vector3(-20, 0.02, 44.5), PI)
	e.arkasi_donuk = false
	e.sure = 20.0
	await saniye(1.2)
	esit(e.isi, Emre.Is.KOVALA, "kovulmuşken girersen yine kovalar")
	e.gorus = false
	e.kovuldu = 0.0
	e.isi = Emre.Is.TEZGAH
	e.oklava.visible = false
	e.global_position = Emre.YER
	e.dur()


func firin1() -> void:   # M306 M307 M308 M309 M310 M311 M312
	await sec("simit_cal", "simit_tezgah", Vector3(0, 0, -1), 1.4, 0.2)
	await sec("simit_isir", "simit_tezgah", Vector3(0, 0, -1), 1.4, 0.2)
	var h := await sec("hamur_maya", "hamur", Vector3(0, 0, -1), 1.4, 0.3)
	await saniye(5.0)
	dogru((h.bilgi["hamur"] as Node3D).scale.x > 4.0, "hamur dükkâna yayılır (%.1f)" % (h.bilgi["hamur"] as Node3D).scale.x)
	var oc := await sec("firin_kis", "ocak", Vector3(0, 0, -1), 1.2, 0.4)
	esit((oc.bilgi["yazi"] as Label3D).text, "900°", "900 derece")
	var t := await sec("tuz_seker", "tuz", Vector3(0, 0, -1), 1.4, 0.2)
	dogru((t.bilgi["yazi"] as Label3D).text.begins_with("ŞEKER"), "etiketler yer değiştirir")
	await sec("un_bombasi", "un_cuval", Vector3(-1, 0, 0), 1.4, 0.6)
	await sec("susam", "susam", Vector3(-1, 0, 0), 1.4, 0.6)
	await saniye(1.4)
	dogru(m.emre.kayma > 0.0, "Emre susamda kayar")
	await saniye(2.0)


func firin2() -> void:   # M313 M314 M315 M316 M317 M318 M319 M320
	var k := await sec("oklava", "oklava", Vector3(0.2, 0, -1), 1.4, 0.1)
	dogru(not k.visible, "oklava saklanır")
	await sec("borek_devir", "borek", Vector3(0, 0, -1), 1.4, 0.2)
	m.emre.arkasi_donuk = false
	await git("firin_kasa", Vector3(0, 0, -1), 1.4, 0.3)
	dogru(not await menuden("firin_kasa"), "Emre bakarken kasaya el uzatılmaz")
	m.emre.arkasi_donuk = true
	m.emre.sure = 20.0
	var p := Durum.para
	await sec("firin_kasa", "firin_kasa", Vector3(0, 0, -1), 1.4, 0.3)
	esit(Durum.para - p, 9000, "90 TL bozukluk")
	await sec("firin_tabela", "firin_tabela", Vector3(0, 0, -1), 1.7, 0.9)
	await sec("veresiye", "veresiye", Vector3(0, 0, -1), 1.4, 0.1)
	await sec("pasta", "pasta", Vector3(0, 0, 1), 1.5, 0.3)
	await sec("kapali", "kapali", Vector3(0, 0, -1), 1.3, 0.3)
	esit((m.esyalar["kapali"].bilgi["yazi"] as Label3D).text, "KAPALI", "levha döner")
	m.emre._bekle = 0.0
	m.emre.global_position = Emre.YER
	m.emre.rotation.y = 0.0
	await karsisina(Emre.YER + Vector3.UP * 1.3, 1.6, Vector3(1, 0, 0.1))
	dogru(await menuden("emre_sapka"), "Emre'nin şapkası")


func hepsi() -> void:
	var l := Veri.serefsizlikler.filter(func(t: Dictionary) -> bool: return t.get("yer", "") in ["mahalle", "firin"])
	esit(l.size(), 50, "mahalle 35, fırın 15")
	esit(l.filter(func(t: Dictionary) -> bool: return not _gorulen.has(t["id"])).map(func(t: Dictionary) -> String: return t["id"]), [], "hepsi denendi")


# --- gece, kayıt ve sonlar

func gece() -> void:
	o.ege.isinlan(Vector3(12, 0.02, 22))
	Durum.saat = 1295.0
	await saniye(1.2)
	dogru(m.gece() > 0.9 and m.lambalar.any(func(l: Light3D) -> bool: return not l.has_meta("hep") and l.visible and l.light_energy > 2.0), "gece sokak lambaları yanar")
	var g := (o.market.ortam.environment.sky.sky_material as PanoramaSkyMaterial).energy_multiplier
	dogru(g < 0.3, "gökyüzü kararır (%.2f)" % g)
	Durum.saat = 700.0
	await saniye(0.4)
	dogru(not m.lambalar.any(func(l: Light3D) -> bool: return not l.has_meta("hep") and l.visible), "gündüz sönerler")
	dogru(m.esyalar["cesme"].find_children("*", "AudioStreamPlayer3D", true, false).size() == 1, "çeşmeden su sesi gelir")


func kayit() -> void:
	Durum.zula = [{"id": "biftek", "etiketli": false, "deger": 38000}]
	Durum.ofke = 33.0
	Durum.olum = 2
	Durum.emre_dost = 2
	dogru(Durum.kaydet("user://test_mahalle.json"), "kaydedilir")
	Durum.sifirla()
	dogru(Durum.zula.is_empty() and Durum.ofke == 0.0, "sıfırlanır")
	Durum.yukle("user://test_mahalle.json")
	dogru(Durum.zula.size() == 1 and Durum.ofke == 33.0 and Durum.olum == 2 and Durum.emre_dost == 2, "zula, öfke, ölüm ve Emre'nin dostluğu geri gelir")
	DirAccess.remove_absolute("user://test_mahalle.json")


func durak() -> void:
	await bastan()
	Durum.album = {}
	Durum.cebe_koy("elma")
	await git("durak", Vector3(0, 0, 1), 1.8, 1.2)
	await bas("kullan")
	esit(o.pencere.acik, "secim", "durak sorar")
	(o.pencere.find_children("*", "Button", true, false)[0] as Button).pressed.emit()
	await kareler(5)
	dogru(o.bitti and Durum.album.has("kucuk_isler"), "otobüsle gün biter")
	await bastan()
	Durum.cebe_koy("elma")
	Durum.kacis = true
	esit(o.son_sec(), "kil_payi", "M359 kovalanırken marketten çıkmak kıl payı sayılır")


func sonlar() -> void:
	await bastan()
	Durum.album = {}
	Durum.ofke_ekle(100.0)
	await kareler(4)
	dogru(o.bitti and Durum.album.has("surgun"), "öfke 100 olunca sürgün")
	await bastan()
	Durum.emre_dost = 3
	o.emre_konus(m.emre)
	await kareler(2)
	(o.pencere.find_children("*", "Button", true, false)[0] as Button).pressed.emit()
	await kareler(4)
	dogru(o.bitti and Durum.album.has("cirak"), "üç tepsiden sonra çıraklık")
