extends TestTemel
## Dağ yolu, Doktor Doom'un kalesi ve NPC'lerin Claude ya da Codex'e bağlanması.

var m: Mahalle
var d: Doom
var _gorulen := {}


func _enter_tree() -> void:
	Olay.serefsizlik.connect(func(t: Dictionary, _p: int, _k: int, _i: bool, _g: bool) -> void: _gorulen[t["id"]] = true)


func _ready() -> void:
	await bastan()
	await calistir([["M326 M327 dağ yolu yürünür", dag], ["M328 Doom'un günü", doom_gunu], ["Doom'un modeli", model], ["M329 M330 Doom görür, öldürür", oldurme], ["M329 arkadan görmez, sütun saklar", gormez], ["M331 robotlar haber verir", robot],
		["M332 fıçıya saklanma", fici], ["M333 M339 maske", maske], ["M334-M341 kale I", kale1], ["M342-M348 kale II", kale2], ["15 kale şerefsizliği", hepsi], ["M356 Doom'u delirten son", son],
		["M349 M350 ayarlar ve bağlantı denemesi", ayar], ["M351 M352 yazışma", yazisma], ["M353 NPC eylemleri", eylem], ["M354 araçlar kapalı", guvenli], ["M355 hata ve hazır cevap", hata]])


func bastan() -> void:
	await yeni()
	m = o.mahalle
	d = m.doom
	await yalniz()


func yer(x: float, z: float) -> Vector3:
	return Mahalle.KALE + Vector3(x, 0.05, z)


## Doom'u uyanık ama kör ve uzakta tutar.
func doom_uzak() -> void:
	d.gorus = false
	if d.uyuyor():
		d.uyan()
	d.gorus = false
	d.isi = Doom.Is.BAK
	d.sure = 999.0
	d.dur()
	d.global_position = yer(-17, -18)


func git(ad: String, yon := Vector3(0, 0, -1), uzak := 1.6, yukari := 0.6) -> Etkilesimli:
	await birak("egil")
	var e: Etkilesimli = m.esyalar[ad]
	await karsisina(e.global_position + Vector3.UP * yukari, uzak, yon)
	return e


func sec(id: String, ad: String, yon := Vector3(0, 0, -1), uzak := 1.6, yukari := 0.6) -> Etkilesimli:
	var once := yapildi(id)
	var e := await git(ad, yon, uzak, yukari)
	var oldu := await menuden(id)
	dogru(oldu and yapildi(id) == once + 1, "%s (%s)%s" % [Veri.seref_haritasi[id]["ad"], id, "" if oldu else ", hedef: " + str(o.ege.hedef)])
	return e


func dag() -> void:
	o.ege.isinlan(Vector3(0, 0.05, 106), PI)
	await kareler(5)
	await tut("ileri")
	var i := 1
	for n in 60 * 70:
		await kareler(1)
		var h: Vector3 = Mahalle.DAG_YOLU[i] if i < Mahalle.DAG_YOLU.size() else yer(0, -15)
		var u := h - o.ege.global_position
		o.ege.bak(atan2(-u.x, -u.z), 0.0)
		if Vector2(u.x, u.z).length() < 1.2:
			i += 1
			if i > Mahalle.DAG_YOLU.size():
				break
	await birak("ileri")
	dogru(m.kalede(o.ege.global_position) and o.ege.global_position.y > 25.5, "yürüyerek kaleye çıkılır, demir kapıdan girilir %s" % o.ege.global_position)
	esit(m.yer_adi(o.ege.global_position), "Doom'un kalesi", "yer adı")
	for x: float in [-30, -10, 10, 30]:
		var p := Vector3(x, 0, 135)
		var q := PhysicsRayQueryParameters3D.create(Vector3(x, 60, 135), Vector3(x, -5, 135), 1)
		var r := o.ege.get_world_3d().direct_space_state.intersect_ray(q)
		dogru(not r.is_empty() and absf(r["position"].y - Mahalle.zemin(p)) < 0.9, "arazi ile hesap uyuşur")


func doom_gunu() -> void:
	d.uyu()
	dogru(d.uyuyor() and not d.gorus, "tahtında uyur")
	o.ege.isinlan(yer(3, 11), PI)
	await saniye(1.0)
	dogru(not o.ege.oldu, "uyurken yanında durulur")
	Olay.gurultu.emit(o.ege.global_position, 20.0)
	dogru(not d.uyuyor(), "gürültü uyandırır")
	o.ege.isinlan(Vector3(12, 0.05, 22))
	d.gorus = false
	d.isi = Doom.Is.GEZ
	d._sira = 0
	d.sure = 0.0
	var gordu := {}
	for i in 150:
		await saniye(0.5)
		gordu[d.isi] = true
		if d.uyuyor():
			break
	dogru(gordu.has(Doom.Is.GEZ) and d.uyuyor(), "kaleyi dolaşıp tahta döner")


## Gerçek insan oranlı model: iskelet, hareketler, sallanan pelerin.
func model() -> void:
	doom_uzak()
	var iskelet: Skeleton3D = d._govde.find_children("*", "Skeleton3D", true, false)[0]
	dogru(iskelet.get_bone_count() > 80, "parmaklarına kadar iskeleti var (%d kemik)" % iskelet.get_bone_count())
	for a in ["idle", "walk", "sprint", "sit", "holding-right"]:
		dogru(d._anim.has_animation(a), "hareketi var: " + a)
	d.oyna("idle")
	await kareler(30)
	var bas := iskelet.global_transform * iskelet.get_bone_global_pose(iskelet.find_bone("DEF-head")).origin
	var boy := bas.y - d.global_position.y
	dogru(boy > 1.6 and boy < 2.0, "insan boyunda (baş %.2f m)" % boy)
	for n: MeshInstance3D in d._govde.find_children("*", "MeshInstance3D", true, false):
		for i in n.mesh.get_surface_count():
			if n.get_surface_override_material(i) == null:
				dogru(false, "malzemesiz yüzey: " + n.name)
	var kemik := iskelet.find_bone("cape.2.4")
	var once := iskelet.get_bone_global_pose(kemik).origin
	d.git(Mahalle.KALE + Vector3(-17, 0, -4), 3.0)
	await kareler(45)
	dogru(iskelet.get_bone_global_pose(kemik).origin.distance_to(once) > 0.04, "yürürken pelerini sallanır (%.2f m)" % iskelet.get_bone_global_pose(kemik).origin.distance_to(once))
	d.dur()
	await kareler(4)
	d.oyna("holding-right")
	await kareler(20)
	var el := d.global_transform.affine_inverse() * d.el_yeri()
	dogru(el.y > 1.2 and el.y < 2.2 and el.z > 0.35, "ışın uzattığı elinden çıkar %s" % el.snapped(Vector3.ONE * 0.01))
	doom_uzak()


func oldurme() -> void:
	doom_uzak()
	Durum.album = {}
	Durum.cebe_koy("elma")
	var p := Durum.para
	o.ege.isinlan(yer(4, -14), 0.0)
	d.global_position = yer(4, 0)
	d.rotation.y = PI
	d.isi = Doom.Is.GEZ
	d.sure = 9.0
	d.dur()
	d.gorus = true
	await kareler(6)
	dogru(o.ege.oldu and Durum.olum == 1, "Doom görür görmez öldürür")
	dogru("AFFETMEZ" in d.son_soz(), "Doom affetmez")
	await saniye(1.8)
	esit(o.pencere.acik, "olum", "KÜL OLDUN ekranı")
	(o.pencere.find_children("*", "Button", true, false)[0] as Button).pressed.emit()
	await kareler(5)
	dogru(not o.ege.oldu and o.ege.global_position.distance_to(Mahalle.HASTANE) < 1.5 and Durum.cep.is_empty() and p - Durum.para == 10000, "hastanede uyanılır, cep ve 100 TL gider")
	dogru(d.uyuyor(), "Doom işini bitirip uyur")
	d.uyan()
	d.gorus = true
	d.global_position = yer(4, 0)
	d.rotation.y = PI
	o.ege.isinlan(yer(4, -10), 0.0)
	await saniye(2.2)
	(o.pencere.find_children("*", "Button", true, false)[1] as Button).pressed.emit()
	await kareler(5)
	dogru(o.bitti and Durum.album.has("doom"), "kül olarak kalınca Doom'un Gazabı sonu")
	await bastan()


func gormez() -> void:
	doom_uzak()
	d.global_position = yer(0, 0)
	d.rotation.y = PI
	d.gorus = true
	o.ege.isinlan(yer(0, 4.0), 0.0)
	await kareler(20)
	dogru(not o.ege.oldu, "arkasındakini görmez")
	d.global_position = yer(-5.4, 6.2)
	d.rotation.y = 0.0
	o.ege.isinlan(yer(-5.4, 9.4), 0.0)
	await kareler(20)
	dogru(not o.ege.oldu, "sütunun arkası güvenli")
	d.gorus = false


func robot() -> void:
	doom_uzak()
	var b: Doombot = get_tree().get_nodes_in_group("doombot")[0]
	b.global_position = yer(-14, -8)
	b.rotation.y = PI
	b.dur()
	b.sure = 9.0
	b.gorus = true
	b._alarm = 0.0
	d.sure = 0.0
	d.isi = Doom.Is.GEZ
	d.sure = 60.0
	d.global_position = yer(10, 1)
	o.ege.isinlan(yer(-14, -14), 0.0)
	await kareler(20)
	dogru("GİRİŞ" in b.son_soz(), "robot bağırır")
	dogru(d.isi == Doom.Is.BAK and not d.vardi(), "Doom sese gelir")
	b.gorus = false
	doom_uzak()


func fici() -> void:
	doom_uzak()
	await git("fici_0", Vector3(0, 0, 1), 1.4, 0.8)
	await bas("kullan")
	dogru(o.ege.dolapta != null and Suc.saklaniyor, "fıçıya girilir")
	d.global_position = yer(-5.5, -14)
	d.rotation.y = PI
	d.gorus = true
	await kareler(30)
	dogru(not o.ege.oldu, "fıçıdayken Doom bulamaz")
	d.gorus = false
	doom_uzak()
	await bas("kullan")
	dogru(o.ege.dolapta == null, "fıçıdan çıkılır")


func maske() -> void:
	doom_uzak()
	await sec("doom_maske", "maske", Vector3(-1, 0, 0), 1.5, 1.2)
	dogru(m.kilik > 30.0, "maske takılır")
	o.ege.isinlan(yer(4, -10), 0.0)
	d.global_position = yer(4, -5)
	d.rotation.y = PI
	d.gorus = true
	await saniye(1.8)
	dogru(not o.ege.oldu and d.son_soz() != "", "Doom ikizi sanır: " + d.son_soz())
	m.kilik = 0.1
	await saniye(0.5)
	dogru(o.ege.oldu, "maskenin süresi bitince küle çevirir")
	await saniye(1.6)
	(o.pencere.find_children("*", "Button", true, false)[0] as Button).pressed.emit()
	await kareler(3)


func kale1() -> void:   # M334 M335 M336 M337 M338 M340 M341
	d.uyu()
	await sec("kale_zil", "kale_zil", Vector3(0, 0, -1), 1.5, 1.1)
	dogru(not d.uyuyor() and d.isi == Doom.Is.BAK, "zil Doom'u kapıya getirir")
	doom_uzak()
	await sec("doom_biyik", "portre", Vector3(1, 0, 0), 1.7, 1.0)
	d.uyu()
	await git("taht", Vector3(0.9, 0, -1), 2.2, 1.6)
	await bas("seref_menu")
	dogru(not o.hud.menu.visible or not o.hud.secenekler.any(func(x: Dictionary) -> bool: return x["id"] == "taht_otur"), "Doom otururken tahta oturulmaz")
	if o.hud.menu.visible:
		await bas("seref_menu")
	doom_uzak()
	await sec("taht_otur", "taht", Vector3(0, 0, -1), 2.0, 1.4)
	await sec("taht_yastik", "taht", Vector3(0, 0, -1), 2.0, 1.4)
	dogru(d.yastik, "yastık yerinde")
	d.uyu()
	dogru(not d.yastik and "TAHT" in d.son_soz(), "Doom yastığa oturur")
	doom_uzak()
	await sec("doom_pelerin", "pelerin", Vector3(0, 0, -1), 1.7, 1.3)
	dogru(d.pembe, "Doom'un pelerini pembe")
	await sec("doom_kurabiye", "kurabiye", Vector3(-1, 0, 0), 1.6, 1.2)
	var b := await sec("bayrak", "bayrak", Vector3(0, 0, -1), 1.6, 1.0)
	esit((b.bilgi["yazi"] as Label3D).text, "MyPiGross", "kalede market bayrağı")


func kale2() -> void:   # M342 M343 M344 M345 M346 M347 M348
	doom_uzak()
	await sec("mancinik", "mancinik", Vector3(1, 0, 0.2), 3.2, 1.0)
	await saniye(5.0)
	esit(int(Durum.get_meta("karpuz", 0)), 1, "karpuz markete iner")
	var b: Doombot = get_tree().get_nodes_in_group("doombot")[1]
	b.dur()
	b._bekle = 4.0
	bosaltma_haric = b
	await karsisina(b.global_position + Vector3.UP, 1.4, -b.ileri())
	dogru(await menuden("doombot_ayar"), "robotun düğmesi")
	dogru(b.dans > 20.0, "robot dans eder")
	await sec("kirmizi_dugme", "dugme", Vector3(0, 0, -1), 1.6, 0.9)
	doom_uzak()
	var p := Durum.para
	await sec("hazine", "hazine", Vector3(-1, 0, -0.2), 2.4, 0.4)
	esit(Durum.para - p, 40000, "400 TL altın")
	await sec("doom_heykel", "doom_heykel", Vector3(0, 0, -1), 2.4, 1.0)
	await sec("doom_gunluk", "gunluk", Vector3(0, 0, -1), 1.6, 1.0)
	doom_uzak()
	await sec("kazan", "kazan", Vector3(1, 0, -0.3), 2.2, 0.8)


func hepsi() -> void:
	var l := Veri.serefsizlikler.filter(func(t: Dictionary) -> bool: return t.get("yer", "") == "kale")
	esit(l.size(), 15, "15 kale şerefsizliği")
	esit(l.filter(func(t: Dictionary) -> bool: return not _gorulen.has(t["id"])).map(func(t: Dictionary) -> String: return t["id"]), [], "hepsi denendi")


func son() -> void:
	esit(Durum.yer_cesidi("kale"), 15, "defterde 15 kale şerefsizliği")
	esit(o.son_sec(), "doom_belasi", "10 kale şerefsizliğiyle eve dönünce")


# --- NPC zekâsı: gerçek program yerine aynı biçimde cevap veren küçük betikler

func ayar() -> void:
	Ayar._d["zeka"] = 0
	esit(Zeka.secili(), 0, "başta kapalı")
	o.pencere.ayarlar(func() -> void: pass)
	await kareler(2)
	var ob: OptionButton = null
	for x: OptionButton in o.pencere.find_children("*", "OptionButton", true, false):
		if x.item_count == 3 and "Claude" in x.get_item_text(1):
			ob = x
	dogru(ob != null and "Codex" in ob.get_item_text(2), "ayarlarda Claude ve Codex seçeneği var")
	ob.item_selected.emit(1)
	esit(Zeka.secili(), 1, "Claude seçilir")
	Zeka.hangi_komut = "sh -c 'cat >/dev/null; printf \"{\\\"soz\\\": \\\"Bağlantı tamam\\\", \\\"duygu\\\": \\\"mutlu\\\", \\\"eylem\\\": \\\"yok\\\"}\"'"
	(o.pencere.find_child("ZekaDene", true, false) as Button).pressed.emit()
	dogru(Zeka.mesgul(), "deneme başlar, oyun donmaz")
	await cevap_bekle()
	dogru(o.pencere.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return "Bağlandı" in l.text), "bağlantı sonucu ekranda yazar")
	o._kapat()


func cevap_bekle(sn := 20.0) -> void:
	var t := Time.get_ticks_msec()
	while Zeka.mesgul() and Time.get_ticks_msec() - t < sn * 1000.0:
		OS.delay_msec(15)
		await get_tree().process_frame
	await get_tree().process_frame


func yazisma() -> void:
	Zeka.hangi_komut = "sh -c 'cat >/dev/null; printf \"Tabii: {\\\"soz\\\": \\\"Simit taze, sen bayatsın.\\\", \\\"duygu\\\": \\\"mutlu\\\", \\\"eylem\\\": \\\"yok\\\"}\"'"
	var e := m.emre
	bosaltma_haric = e
	e._bekle = 5.0
	await karsisina(e.global_position + Vector3.UP * 1.2, 2.1, Vector3(0, 0, -1))
	await bas("yazis")
	esit(o.pencere.acik, "sohbet", "Y yazışma açar")
	o.pencere.sohbet_giris.text_submitted.emit("Simit taze mi?")
	dogru(Zeka.mesgul(), "soru yollanır")
	var kisi := Zeka._oku("kisi.txt")
	dogru("Emre Bayhan" in kisi and "fırın" in kisi and "120 ürün" in kisi, "karakteri ve kuralları anlatılır")
	dogru("Simit taze mi?" in Zeka._oku("soru.txt"), "yazdığın soru gider")
	await cevap_bekle()
	dogru("sen bayatsın" in o.pencere._sohbet_liste.text and "sen bayatsın" in e.son_soz(), "cevap hem pencerede hem balonda")
	await bas("duraklat")
	esit(o.pencere.acik, "", "Esc kapatır")
	for k: Kisi in [m.doom, get_tree().get_nodes_in_group("polis")[0], get_tree().get_nodes_in_group("doombot")[0], get_tree().get_nodes_in_group("musteri")[0], get_tree().get_nodes_in_group("mudur")[0], m.mahalleliler()[0]]:
		dogru(k.kimlik().length() > 25 and k.eylemler().has("yok"), "kişiliği var: " + k.ad)


func eylem() -> void:
	var e := m.emre
	e.kizginlik = 70.0
	dogru(o.npc_eylem(e, "affet") and e.kizginlik == 0.0, "affetmek işe yarar")
	dogru(not o.npc_eylem(e, "affet"), "aynı eylem günde bir kez")
	dogru(not o.npc_eylem(e, "bana_bedava_market_ver") and not o.npc_eylem(e, "oldur"), "listede olmayan eylem uygulanmaz")
	o.ege.enerji = 0.0
	dogru(o.npc_eylem(e, "hediye") and o.ege.enerji == 1.0, "simit ikram eder")
	dogru(o.npc_eylem(e, "kov") and e.isi == Emre.Is.KOVALA, "kovalar")
	dogru(o.npc_eylem(get_tree().get_nodes_in_group("polis")[0], "kovala"), "polis kovalar")
	dogru(o.npc_eylem(m.mahalleliler()[0], "sir"), "sır verir")
	dogru(Durum.sepet.is_empty() and not Durum.sepete_ekle("elma"), "hiçbir konuşma satın almayı açmaz")


func guvenli() -> void:
	Zeka.hangi_komut = ""
	for win: bool in [true, false]:
		var c := Zeka.betik(1, win)
		dogru('--tools ""' in c and "--strict-mcp-config" in c and "--no-session-persistence" in c, "Claude araçsız açılır")
		dogru(("ANTHROPIC_API_KEY=\"" in c) if win else ("unset ANTHROPIC_API_KEY" in c), "API anahtarı kullanılmaz")
		if win:
			dogru("goto var" in c and "exit /b 9009" in c, "Windows'ta program yoksa anlaşılır")
		var x := Zeka.betik(2, win)
		dogru("--sandbox read-only" in x and "features.shell_tool=false" in x and "features.computer_use=false" in x and "features.browser_use=false" in x, "Codex araçsız ve salt okunur açılır")
	var kotu := "\"; echo bozuldu > /tmp/kotu & del *"
	Zeka.hangi_komut = "cat"
	Zeka.sor("x", kotu, func(_c: Dictionary) -> void: pass, 1)
	dogru(not kotu in FileAccess.get_file_as_string("user://zeka/calistir.sh"), "yazılan metin komuta karışmaz")
	await cevap_bekle()


func hata() -> void:
	Zeka.hangi_komut = "olmayan_program_xyz"
	var c := []
	Zeka.sor("x", "y", func(s: Dictionary) -> void: c.append(s), 1)
	await cevap_bekle()
	dogru(c.size() == 1 and "kurulu değil" in str(c[0]["hata"]), "kurulu değilse söyler: " + str(c))
	dogru("giriş" in Zeka.hata_yazisi(2, 1, "Error: Not logged in. Run `codex login`"), "giriş yapılmamışsa söyler")
	dogru("hakkın" in Zeka.hata_yazisi(1, 1, "You've hit your usage limit"), "hak dolmuşsa söyler")
	esit(Zeka.coz("düz yazı")["soz"], "düz yazı", "JSON gelmezse de konuşur")
	esit(Zeka.coz("{\"soz\": \"a\", \"duygu\": \"xx\", \"eylem\": \"kov\"}")["duygu"], "normal", "bilinmeyen duygu normal sayılır")
	Ayar._d["zeka"] = 0
	dogru(str(Zeka.hazir("bana bir sır ver")["eylem"]) == "sir" and str(Zeka.hazir("merhaba")["soz"]).length() > 5, "kapalıyken hazır cevaplar çalışır")
	Zeka.hangi_komut = ""
