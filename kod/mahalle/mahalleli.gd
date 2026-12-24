class_name Mahalleli
extends MahalleKisi
## Sokakta gezen, oturan, bekleyen mahalle sakinleri.

enum Is { GEZ, DUR, SABIT, TOPLAN, KAC, ADRES, EVDEN }

const DURAKLAR := [Vector3(-70, 0, 36.5), Vector3(-45, 0, 37.5), Vector3(-18, 0, 37.5), Vector3(-8, 0, 21), Vector3(12, 0, 22), Vector3(30, 0, 21), Vector3(60, 0, 21), Vector3(70, 0, 37), Vector3(24, 0, 49),
	Vector3(34, 0, 62), Vector3(14, 0, 66), Vector3(46, 0, 58), Vector3(-5.5, 0, 50), Vector3(5.5, 0, 72), Vector3(-30, 0, 76.6), Vector3(-60, 0, 76.6), Vector3(30, 0, 76.6), Vector3(62, 0, 87), Vector3(-44, 0, 87), Vector3(-15, 0, 43), Vector3(-20, 0, 43.5)]
const KISILER := [["Nermin Teyze", "character-female-b", "camdan bakan, her şeyi bilen, terlik atan mahalle teyzesi"], ["Kadir Amca", "character-male-e", "emekli, her şeye söylenen amca"], ["Selin", "character-female-a", "acelesi olan üniversiteli"],
	["Hüsnü Bey", "character-male-a", "mahallenin çok ciddi muhtarı"], ["Aysel Teyze", "character-female-d", "eli bol, kek yapan teyze"], ["Mert", "character-male-b", "kulaklığından başka şey duymayan genç"],
	["Zeynep", "character-female-c", "köpeği olmayan ama köpek gezdiren kadın"], ["Osman Amca", "character-male-g", "eski futbolcu olduğunu söyleyen amca"], ["Gül Hanım", "character-female-e", "çiçeklerine çok düşkün komşu"],
	["Baran", "character-male-f", "her şeyi videoya çeken genç"], ["Ece", "character-female-f", "mahallenin kitap kurdu"], ["Rıza Bey", "character-male-d", "arabasını günde üç kez yıkayan komşu"]]
var isi := Is.GEZ
var sure := 0.0
var rol := ""
var aciklama := ""
var teyze := false
var ihbar := false
var _terlik := 0.0
var _hediye := false


static func olustur(m: Mahalle, i: int, konum: Vector3) -> Mahalleli:
	var b: Array = KISILER[i % KISILER.size()]
	var k := Mahalleli.new()
	k.tur = "mahalleli"
	k.aciklama = b[2]
	k.teyze = "Teyze" in str(b[0])
	yerlestir(k, m, "mini-characters/" + str(b[1]), b[0], konum, randf_range(0.95, 1.04))
	k.add_to_group("mahalleli")
	k.gorus_menzili = 10.0
	k.sure = randf_range(0.5, 5.0)
	k.isi = Is.DUR
	return k


static func sabit(m: Mahalle, r: String, konum: Vector3, aci: float) -> Mahalleli:
	var k := Mahalleli.new()
	k.tur = "mahalleli"
	k.rol = r
	k.isi = Is.SABIT
	var b: Array = {"tavla": ["Tavlacı amca", "character-male-e", "kahvede tavla oynayan, mars olmaktan korkan amca"], "simitci": ["Simitçi", "character-male-a", "sesi bütün caddeden duyulan sokak simitçisi"],
		"karaborsa": ["Karanlık Cemal", "character-male-f", "arka sokakta 'emanet' alıp satan, fısıldayarak konuşan adam"], "durak": ["Bekleyen yolcu", "character-female-c", "otobüsü yarım saattir bekleyen yolcu"],
		"cocuk": ["Çocuk", "character-female-b", "salıncak sırası bekleyen inatçı çocuk"], "top": ["Topçu çocuk", "character-male-f", "sokakta top oynayan çocuk"]}[r]
	k.aciklama = b[2]
	yerlestir(k, m, "mini-characters/" + str(b[1]), b[0], konum, 0.68 if r in ["cocuk", "top"] else 1.0)
	k.rotation.y = aci
	k.set_meta("aci", aci)
	k.set_meta("yer", konum)
	k.add_to_group("mahalleli")
	k.add_to_group("rol_" + r)
	k.gorus_menzili = 7.0
	if r == "tavla":
		k._otur()
	return k


func kimlik() -> String:
	return "%s, %s. Caddede yaşıyor, Doom'un kalesinden korkuyor, Emre Bayhan'ın simidini seviyor." % [ad, aciklama]


func eylemler() -> Dictionary:
	var e := super()
	e["kac"] = "korkup uzaklaş"
	e["polis"] = "polise haber ver"
	if not _hediye:
		e["hediye"] = "ona yiyecek bir şey ikram et (enerjisi dolar)"
	return e


func dusun(dt: float) -> void:
	sure -= dt
	_terlik -= dt
	match isi:
		Is.DUR:
			if sure <= 0.0:
				isi = Is.GEZ
				git(DURAKLAR.pick_random(), randf_range(1.3, 1.9))
		Is.GEZ:
			if vardi():
				isi = Is.DUR
				sure = randf_range(2.0, 7.0)
				if randf() < 0.25:
					oyna(["interact-right", "emote-yes", "emote-no"].pick_random())
		Is.SABIT:
			if rol == "karaborsa" and sure <= 0.0:
				sure = randf_range(9, 16)
				if Suc.ege and Suc.ege.global_position.distance_to(global_position) < 7.0:
					soyle("Pşşt... Emanet varsa alırım.")
			elif rol == "simitci" and sure <= 0.0:
				sure = randf_range(6, 10)
				rotation.y = float(get_meta("aci")) + (PI if randf() < 0.5 else 0.0)
				if Suc.ege and Suc.ege.global_position.distance_to(global_position) < 18.0:
					soyle("Simiiit! Taze simiiit!", 2.0)
		Is.TOPLAN, Is.ADRES, Is.KAC, Is.EVDEN:
			if vardi() and sure <= 0.0:
				if isi == Is.ADRES:
					soyle("Burası... kütüphane değil. KAÇIN!", 3.5)
					Ses.cal("ciglik", global_position, 2.0)
				if isi == Is.EVDEN:
					queue_free()
					return
				_eve_don()


func _eve_don() -> void:
	if rol.is_empty():
		isi = Is.GEZ
		git(DURAKLAR.pick_random(), randf_range(1.3, 1.9))
	else:
		var y: Vector3 = get_meta("yer")
		if global_position.distance_to(y) > 1.0:
			git(y, 1.8)
			sure = 0.0
			isi = Is.TOPLAN
			return
		global_position = y
		rotation.y = float(get_meta("aci"))
		isi = Is.SABIT
		if rol == "tavla":
			_otur()


func _otur() -> void:
	global_position.y = 0.46
	oyna("sit")


func topla(p: Vector3, sn: float, soz_ := "", h := 3.4) -> void:
	isi = Is.TOPLAN
	sure = sn
	git(p + Vector3(randf_range(-1.8, 1.8), 0, randf_range(-1.8, 1.8)), h)
	if not soz_.is_empty():
		soyle(soz_)


func kac() -> void:
	isi = Is.KAC
	sure = 1.0
	duygu("alert", 3.0)
	soyle(Veri.soz("panik"))
	var d := (global_position - Suc.ege.global_position).normalized() if Suc.ege else Vector3.RIGHT
	git(global_position + d * 18.0, 4.4)


func suca_tepki(id: String, konum: Vector3) -> void:
	super(id, konum)
	var t: Dictionary = Veri.seref_haritasi[id]
	if (teyze or Durum.ofke >= float(Veri.denge["terlik_ofkesi"])) and _terlik <= 0.0 and rol.is_empty():
		terlik_at()
	elif int(t["suphe"]) >= 30 and Durum.itibar < 60 and not ihbar and (rol.is_empty() or rol == "simitci"):
		ihbar = true
		soyle("Memur Bey! Memur Beeey!", 3.0)
		mh.polis_cagir(konum)
		get_tree().create_timer(12.0, false).timeout.connect(set.bind("ihbar", false))


## Anadolu'nun en isabetli savunma sistemi.
func terlik_at() -> void:
	_terlik = 6.0
	soyle(["Al sana terlik!", "Terliğimin tadına bak!", "O terlik geri gelecek!"].pick_random(), 2.4)
	oyna("attack-melee-right")
	_bekle = 0.6
	var y := Yapici.new()
	y.kutu(Vector3(0.12, 0.03, 0.3), Vector3.ZERO, Doku.duz("e0498a", 0.6))
	y.kutu(Vector3(0.14, 0.05, 0.08), Vector3(0, 0.04, -0.04), Doku.duz("fdf6ea", 0.6))
	var n := Node3D.new()
	mh.add_child(n)
	y.bitir(n, false)
	n.global_position = global_position + Vector3.UP * 1.4
	var h := Suc.ege.global_position + Vector3.UP * 1.0
	var t := n.create_tween().set_parallel()
	t.tween_property(n, "global_position", h, 0.55)
	t.tween_property(n, "rotation", Vector3(14, 6, 0), 0.55)
	t.chain().tween_callback(_terlik_degdi.bind(n, h))


func _terlik_degdi(n: Node3D, h: Vector3) -> void:
	n.queue_free()
	var e := Suc.ege as Ege
	if e and e.global_position.distance_to(h - Vector3.UP) < 1.3 and not e.egik:
		e.enerji = maxf(e.enerji - 0.45, 0.0)
		e.kayma = 0.35
		Efekt.yazi(e.global_position + Vector3.UP * 2.1, "ŞAP!", Color("ff8fd0"))
		Ses.cal("chop", e.global_position, 4.0)


func yazi() -> String:
	if rol == "karaborsa":
		return "E: Ganimeti sat  ·  Z: Şerefsizlik  ·  Y: Yazış  ·  " + ad
	return super()


func kullan(kim: Node3D) -> void:
	if rol == "karaborsa":
		get_tree().call_group("oyun", "karaborsa_sat", self)
		return
	if rol == "simitci":
		soyle("Önce markette 120 ürüne bak, sonra simit al. Mahalle kuralı!", 3.2)
		return
	super(kim)
