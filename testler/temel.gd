class_name TestTemel
extends Node
## Testlerin ortak kısmı: oyunu açar, tuş ve fareyi gerçek girişlerle kullanır, sonucu sayar.

var o: Oyun
var gecen := 0
var kalan := 0
var _ad := ""
var bosaltma_haric: Node = null
var guvenlik_bosalt := false


func dogru(kosul: bool, ne: String) -> void:
	if kosul:
		gecen += 1
	else:
		kalan += 1
		printerr("KALDI  %s: %s" % [_ad, ne])
		print("KALDI  %s: %s" % [_ad, ne])


func esit(a: Variant, b: Variant, ne: String) -> void:
	dogru(a == b, "%s (beklenen %s, gelen %s)" % [ne, b, a])


func kareler(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func saniye(s: float) -> void:
	await get_tree().create_timer(s, true, true).timeout


func bas(eylem: String, sure := 2) -> void:
	_olay(eylem, true)
	await kareler(sure)
	_olay(eylem, false)
	await kareler(1)


func tut(eylem: String) -> void:
	_olay(eylem, true)
	await kareler(1)


func birak(eylem: String) -> void:
	_olay(eylem, false)
	await kareler(1)


func _olay(eylem: String, basili: bool) -> void:
	var k := InputMap.action_get_events(eylem)[0]
	var e: InputEvent
	if k is InputEventKey:
		e = InputEventKey.new()
		e.physical_keycode = (k as InputEventKey).physical_keycode
		e.keycode = (k as InputEventKey).physical_keycode
	else:
		e = InputEventMouseButton.new()
		e.button_index = (k as InputEventMouseButton).button_index
	e.set("pressed", basili)
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func fare(x: float, y: float) -> void:
	var e := InputEventMouseMotion.new()
	e.relative = Vector2(x, y)
	e.set_meta("test", true)
	o.ege._unhandled_input(e)


func yeni() -> void:
	if o:
		o.free()
		await kareler(2)
	get_tree().paused = false
	o = load("res://sahneler/oyun.tscn").instantiate()
	add_child(o)
	if not o.oynaniyor:
		o.yeni_oyun()
	seed(12)
	await kareler(6)


## Herkesi uzaklaştırır, görüşlerini kapatır. Kurallar tek başına denenebilsin diye.
func yalniz() -> void:
	for k in Suc.gozcular:
		if k is Kisi:
			(k as Kisi).gorus = false
		elif k is GuvenlikKamerasi:
			(k as GuvenlikKamerasi).kor = true
	await kareler(1)


## Noktanın çevresindeki kişileri uzağa yollar ki hedefin önüne geçmesinler.
func bosalt(p: Vector3, haric: Node = null) -> void:
	for k: Node in get_tree().get_nodes_in_group("yuruyen"):
		if k is Musteri and k != haric and (k as Musteri).global_position.distance_to(p) < 4.5:
			(k as Musteri).kuyruktan_cik()
			(k as Musteri).isi = Musteri.Is.TOPLAN
			(k as Musteri).sure = 25.0
			(k as Musteri).dur()
			(k as Musteri).global_position = Vector3(8 + randf(), 0, -16 + randf_range(-0.8, 0.8))
		elif k is Guvenlik and k != haric and guvenlik_bosalt and (k as Guvenlik).global_position.distance_to(p) < 4.5:
			(k as Guvenlik).dur()
			(k as Guvenlik).isi = Guvenlik.Is.OYALAN
			(k as Guvenlik).sure = 30.0
			(k as Guvenlik).global_position = Vector3(9.8, 0, -15.6)
		elif k is Calisan and k != haric and (k as Calisan).gorev == "gorevli" and (k as Calisan).global_position.distance_to(p) < 4.5:
			(k as Calisan).dur()
			(k as Calisan).global_position = Vector3(6.6, 0, -16)
		elif k is Mahalleli and k != haric and (k as Mahalleli).rol.is_empty() and (k as Kisi).global_position.distance_to(p) < 6.0:
			(k as Mahalleli).dur()
			(k as Mahalleli).isi = Mahalleli.Is.DUR
			(k as Mahalleli).sure = 25.0
			(k as Kisi).global_position = Vector3(-84 + randf() * 3.0, 0, 87)
		elif k is Polis and k != haric and (k as Kisi).global_position.distance_to(p) < 6.0:
			(k as Polis).dur()
			(k as Polis).sure = 25.0
			(k as Kisi).global_position = Vector3(84, 0, 87)


## Ege'yi bir noktanın karşısına koyup ona baktırır.
func karsisina(p: Vector3, uzak := 1.5, yon := Vector3.BACK) -> void:
	bosalt(p, bosaltma_haric)
	var y := p + yon.normalized() * uzak
	o.ege.isinlan(Vector3(y.x, Mahalle.zemin(y) + 0.04 if y.z > 107.0 else 0.02, y.z))
	await kareler(2)
	bak(p)
	await kareler(3)


func bak(p: Vector3) -> void:
	var d := p - o.ege.kafa.global_position
	o.ege.bak(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()))


func urune(id: String) -> Urun:
	var u: Urun = o.market.urunler[id]
	if u.hal != Urun.Hal.RAFTA:
		u.rafa_don()
	var alt := int(u.sutun["kat"]) == 0
	if alt:
		await tut("egil")
		await kareler(25)
	else:
		await birak("egil")
		await kareler(25)
	await karsisina(u.global_position + Vector3.UP * 0.1, 1.35, Vector3(float(u.sutun["yon"]), 0, 0))
	return u


func esyaya(ad: String, uzak := 1.6, yon := Vector3.BACK, yukari := 0.5) -> Node3D:
	await birak("egil")
	await kareler(20)
	var e: Node3D = o.market.esyalar[ad]
	await karsisina(e.global_position + Vector3.UP * yukari, uzak, yon)
	return e


## Z menüsünü gerçek tuşla açar, istenen şerefsizliği sayı tuşuyla seçer.
func menuden(id: String) -> bool:
	await bas("seref_menu")
	var i := o.hud.secenekler.map(func(x: Dictionary) -> String: return x["id"]).find(id)
	if i < 0:
		if o.hud.menu.visible:
			await bas("seref_menu")
		return false
	await bas("sayi_%d" % (i + 1))
	await kareler(2)
	return true


func yapildi(id: String) -> int:
	return int(Durum.yapilan.get(id, 0))


func calistir(sinif: Array) -> void:
	for t: Array in sinif:
		_ad = t[0]
		var once := gecen + kalan
		var bas_ := Time.get_ticks_msec()
		await (t[1] as Callable).call()
		if gecen + kalan == once:
			dogru(false, "test hiçbir şey ölçmedi")
		print("  %-46s %5.1f sn" % [t[0], (Time.get_ticks_msec() - bas_) / 1000.0])
	for e in ["egil", "kos", "ileri", "etiket_sok"]:
		_olay(e, false)
	print("SONUC %d %d" % [gecen, kalan])
	if o:
		o.free()
	get_tree().quit(1 if kalan > 0 else 0)
