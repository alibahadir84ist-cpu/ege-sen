extends TestTemel
## Telefon kontrolleri: gerçek dokunma olaylarıyla. Çalıştırırken --dokunmatik gerekir.

var d: Dokunmatik


func _ready() -> void:
	await yeni()
	await yalniz()
	d = o._dokun
	await calistir([["çubukla yürüme ve koşma", yuru], ["sürükleyerek bakma", bakma], ["düğmeler duruma göre", dugmeler], ["dokunarak inceleme ve cebe atma", incele], ["menüden dokunarak seçme", menu],
		["eğilme düğmesi", egil], ["iki parmak birlikte", iki], ["pencereler ve geri tuşu", pencere], ["dokunuş ürün fırlatmaz", firlatmaz], ["telefon sürümü eskisi gibi", telefon]])


func par(i: int, p: Vector2, basili: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = p * _olcek()
	e.pressed = basili
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	await kareler(2)


func sur(i: int, p: Vector2, r: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = p * _olcek()
	e.relative = r * _olcek()
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	await kareler(1)


## Olaylar pencere pikselinde verilir, arayüz kendi ölçüsünü kullanır.
func _olcek() -> Vector2:
	return get_viewport().get_final_transform().get_scale()


func dug(ad: String) -> DokunDugme:
	return d._dugme[ad]


func orta(ad: String) -> Vector2:
	return dug(ad).position + Vector2.ONE * dug(ad).r


func dokun(ad: String) -> void:
	dogru(dug(ad).visible, "düğme görünür: " + ad)
	await par(5, orta(ad), true)
	await par(5, orta(ad), false)


func yuru() -> void:
	dogru(d != null and d.visible, "dokunmatik katman açık")
	o.ege.isinlan(Vector3(12, 0.02, 8))
	await kareler(3)
	var b := o.ege.global_position
	await par(0, Vector2(160, 420), true)
	await sur(0, Vector2(160, 380), Vector2(0, -40))
	await saniye(1.0)
	var v := Vector2(o.ege.velocity.x, o.ege.velocity.z).length()
	dogru(b.z - o.ege.global_position.z > 0.8 and v < 4.0, "çubuk ileri yürütür")
	await sur(0, Vector2(160, 300), Vector2(0, -80))
	await saniye(0.8)
	dogru(Vector2(o.ege.velocity.x, o.ege.velocity.z).length() > 5.0, "sonuna kadar itince koşar")
	await par(0, Vector2(160, 300), false)
	await saniye(0.6)
	dogru(Vector2(o.ege.velocity.x, o.ege.velocity.z).length() < 0.3, "bırakınca durur")


func bakma() -> void:
	var y := o.ege.rotation.y
	var g := get_viewport().get_visible_rect().size
	await par(1, Vector2(g.x * 0.6, g.y * 0.35), true)
	await sur(1, Vector2(g.x * 0.6 + 90, g.y * 0.35), Vector2(90, 0))
	await par(1, Vector2(g.x * 0.6, g.y * 0.35), false)
	dogru(absf(o.ege.rotation.y - y) > 0.3, "sağda sürüklemek bakışı çevirir")


func dugmeler() -> void:
	await urune("portakal")
	dogru(dug("kullan").visible and dug("kullan")._yazi.text == "İncele", "düğme ne yapacağını yazar: " + dug("kullan")._yazi.text)
	dogru(dug("cebe").visible and dug("seref_menu").visible and not dug("firlat").visible, "ürün karşısında cebe at ve şerefsizlik var")
	Durum.cebe_koy("biftek")
	await kareler(2)
	dogru(dug("etiket_sok").visible, "etiketli ürün varken sökme düğmesi çıkar")
	Durum.cep.clear()
	Durum.suphe = 90.0
	await kareler(2)
	dogru(dug("bayil").visible, "kovalanırken bayılma düğmesi çıkar")
	Durum.suphe = 0.0
	var g := get_viewport().get_visible_rect()
	for ad: String in d._dugme:
		var k := Rect2(dug(ad).position, dug(ad).size)
		if not g.encloses(k):
			dogru(false, "ekran dışında: " + ad)
	var l := ["kullan", "seref_menu", "dagit", "cebe", "zipla", "egil", "boya", "islik", "etiket", "etiket_sok", "bayil"]
	for a: String in l:
		for b: String in l:
			if a < b and orta(a).distance_to(orta(b)) < dug(a).r + dug(b).r - 2.0:
				dogru(false, "%s ile %s üst üste" % [a, b])


func incele() -> void:
	Durum.sifirla()
	var u := await urune("portakal")
	await dokun("kullan")
	dogru(o.ege.incelenen == u, "dokununca ürün ele alınır")
	dogru(dug("firlat").visible and dug("ye").visible and dug("satin_al").visible, "inceleme düğmeleri gelir")
	await saniye(1.2)
	dogru(Durum.bakilan.has("portakal"), "bakıldı sayılır")
	var b := o.ege.elde.basis
	await par(1, Vector2(620, 200), true)
	await sur(1, Vector2(680, 220), Vector2(60, 20))
	await par(1, Vector2(680, 220), false)
	dogru(not o.ege.elde.basis.is_equal_approx(b), "parmakla ürün çevrilir")
	await dokun("cebe")
	esit(Durum.cep.size(), 1, "cebe atılır")


func menu() -> void:
	await urune("koy_ekmegi")
	await dokun("seref_menu")
	dogru(o.hud.menu.visible, "menü açılır")
	await kareler(2)
	dogru(not dug("kullan").visible, "menü açıkken düğmeler çekilir")
	var b := o.hud.menu_liste.find_children("*", "Button", true, false)
	dogru(b.size() == o.hud.secenekler.size() and b.size() >= 5, "seçenekler düğme olur")
	var i := o.hud.secenekler.map(func(x: Dictionary) -> String: return x["id"]).find("isir")
	(b[i] as Button).pressed.emit()
	await kareler(2)
	esit(yapildi("isir"), 1, "dokunulan şerefsizlik yapılır")


func egil() -> void:
	await urune("elma")
	await birak("egil")
	await kareler(25)
	await dokun("egil")
	await kareler(30)
	dogru(o.ege.egik, "eğil düğmesi basılı kalır")
	await dokun("egil")
	await kareler(30)
	dogru(not o.ege.egik, "ikinci dokunuş kaldırır")


func iki() -> void:
	o.ege.isinlan(Vector3(12, 0.02, 8))
	await kareler(3)
	await par(0, Vector2(160, 420), true)
	await sur(0, Vector2(160, 370), Vector2(0, -50))
	var y := o.ege.rotation.y
	var z := o.ege.global_position
	await par(1, Vector2(640, 200), true)
	for i in 10:
		await sur(1, Vector2(640 + i * 6, 200), Vector2(6, 0))
	await saniye(0.4)
	dogru(absf(o.ege.rotation.y - y) > 0.2 and o.ege.global_position.distance_to(z) > 0.7, "yürürken aynı anda bakılır")
	await dokun("zipla")
	await saniye(0.15)
	dogru(o.ege.global_position.y > 0.2, "üçüncü parmakla zıplanır")
	await par(1, Vector2(700, 200), false)
	await par(0, Vector2(160, 370), false)


func pencere() -> void:
	await saniye(0.8)
	await dokun("seref_defter")
	esit(o.pencere.acik, "seref", "defter açılır")
	dogru(not d.visible, "pencere açıkken düğmeler gizlenir")
	var k := o.pencere.find_children("*", "Button", true, false).filter(func(x: Button) -> bool: return x.text == "Kapat")
	dogru(k.size() == 1, "Kapat düğmesi var")
	(k[0] as Button).pressed.emit()
	await kareler(3)
	dogru(o.pencere.acik == "" and not get_tree().paused, "Kapat oyuna döndürür")
	o._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await kareler(3)
	esit(o.pencere.acik, "duraklat", "Android geri tuşu duraklatır")
	o._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await kareler(3)
	esit(o.pencere.acik, "", "ikinci geri sürdürür")
	o._notification(NOTIFICATION_APPLICATION_PAUSED)
	await kareler(3)
	dogru(o.pencere.acik == "duraklat" and Durum.kayit_var(), "başka uygulamaya geçince duraklatıp kaydeder")
	o._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await kareler(2)


func firlatmaz() -> void:
	var u := await urune("portakal")
	await dokun("kullan")
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.device = InputEvent.DEVICE_ID_EMULATION
	o._unhandled_input(e)
	await kareler(2)
	dogru(o.ege.incelenen == u, "ekrana dokunmak ürünü yanlışlıkla fırlatmaz")


## Mahalle, kale ve NPC zekâsı yalnızca bilgisayarda: telefonda kapıdan çıkınca gün yine biter.
func telefon() -> void:
	dogru(o.mahalle == null and not Surum.pc(), "telefonda mahalle kurulmaz")
	esit(Veri.serefsizlikler.size(), 74, "telefonda 74 şerefsizlik")
	esit(Pencere.sonlar().size(), 11, "telefonda 11 son")
	esit(Zeka.secili(), 0, "telefonda NPC zekâsı yok")
	Durum.album = {}
	o.ege.incelemeyi_birak()
	Durum.cep.clear()
	Durum.cebe_koy("elma")
	for c: Dictionary in Durum.cep:
		c["etiketli"] = false
	o.ege.isinlan(Vector3(12, 0.02, 19.9), PI)
	await kareler(4)
	dogru(o.bitti, "telefonda kapıdan çıkınca gün biter")
