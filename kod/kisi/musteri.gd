class_name Musteri
extends Kisi
## Alışveriş yapan müşteri. Kandırılabilir, korkutulabilir, güvenliğe koşup ihbar edebilir.

enum Is { GEZ, BAK, UZAN, KASAYA, SIRADA, CIK, KAC, ARA, IHBAR, GOTURULUYOR, TOPLAN, AGLA }

var isi := Is.GEZ
var araba: Node3D
var sepeti: Array[String] = []
var listesi: Array[String] = []
var bakilan_urun := ""
var sure := 0.0
var cocuk := false
var soru := false            ## Ege'ye yol soruyor
var suclu := false           ## üstüne suç atıldı
var kasa: Kasa
var dalgin := 0.0
var _ihbar_konum := Vector3.ZERO
var _araba_yer := Vector3(0, 0, 0.95)
var _isimler := ["Nermin Hanım", "Kadir Bey", "Selin", "Hakan", "Aysel Teyze", "Mert", "Zeynep", "Osman Amca", "Deniz", "Gül Hanım", "Baran", "Ece"]


static func olustur(m: Market, model: String, konum: Vector3, cocuk_mu := false) -> Musteri:
	var k := Musteri.new()
	k.tur = "musteri"
	k.cocuk = cocuk_mu
	Kisi.dokunun(k, m, "mini-characters/" + model, "Çocuk" if cocuk_mu else k._isimler.pick_random(), konum, 0.68 if cocuk_mu else randf_range(0.94, 1.04))
	k.add_to_group("musteri")
	if not cocuk_mu:
		k.araba_ver()
	k.yeni_liste()
	return k


func araba_ver() -> void:
	araba = (load("res://assets/kenney/mini-market/shopping-cart.glb") as PackedScene).instantiate()
	araba.scale = Vector3.ONE * 2.1
	araba.position = _araba_yer
	add_child(araba)


func yeni_liste() -> void:
	listesi.clear()
	sepeti.clear()
	suclu = false
	if araba:
		for c in araba.get_children():
			if c.has_meta("yuk"):
				c.queue_free()
	for i in randi_range(3, 5):
		listesi.append(Veri.urunler.pick_random()["id"])
	isi = Is.GEZ
	hiz = randf_range(1.2, 1.7)
	siradaki()


func sepete_at(id: String) -> void:
	sepeti.append(id)
	if araba and araba.get_parent() == self and sepeti.size() < 8:
		var y := MeshInstance3D.new()
		y.mesh = Veri.urun_mesh(id)
		y.scale = Vector3.ONE * 0.36
		y.position = Vector3(((sepeti.size() - 1) % 2) * 0.12 - 0.06, 0.24, ((sepeti.size() - 1) / 2) * 0.1 - 0.12)
		y.set_meta("yuk", true)
		araba.add_child(y)


func siradaki() -> void:
	if listesi.is_empty():
		_kasaya_git()
		return
	bakilan_urun = listesi.pop_front()
	isi = Is.GEZ
	git(market.urun_onu(bakilan_urun, 1.5 if araba else 1.0))


func _kasaya_git() -> void:
	if cocuk:
		listesi.append(Veri.urunler.filter(func(u: Dictionary) -> bool: return u["reyon"] in ["Temizlik ve Oyuncak", "Atıştırmalık"]).pick_random()["id"])
		siradaki()
		return
	kasa = market.kasalar[0]
	for k in market.kasalar:
		if k.kuyruk.size() < kasa.kuyruk.size() and not k.ekspres or k.ekspres and sepeti.size() <= 5 and k.kuyruk.is_empty():
			kasa = k
	kasa.kuyruk.append(self)
	isi = Is.KASAYA
	git(kasa.sira_yeri(kasa.sirada(self)))


func sirada_hazir() -> bool:
	return isi == Is.SIRADA and kasa and kasa.sirada(self) == 0


func kasadan_gecti() -> void:
	kasa = null
	isi = Is.CIK
	git(Vector3(12 + randf_range(-1, 1), 0, 19.5))


func dusun(dt: float) -> void:
	dalgin = maxf(dalgin - dt, 0.0)
	sure -= dt
	match isi:
		Is.GEZ:
			if vardi():
				isi = Is.BAK
				sure = randf_range(2.0, 4.5)
				dalgin = sure + 1.0
		Is.BAK:
			var u: Urun = market.urunler[bakilan_urun]
			don(u.ev.origin, dt)
			if sure <= 0.0:
				if u.hal == Urun.Hal.RAFTA and (u.isirik or u.acik or u.ezik or u.has_meta("tarih")):
					soyle(["Bunu ısırmışlar!", "Bu 1987'den kalma!", "Iyy, bu ne hal!"][0 if u.isirik else (1 if u.has_meta("tarih") else 2)])
					Ses.cal("question_001", global_position)
					sure = 2.0
					siradaki()
				else:
					isi = Is.UZAN
					sure = 1.6
					oyna("interact-right")
		Is.UZAN:
			if sure <= 0.0:
				sepete_at(bakilan_urun)
				if randf() < 0.18 and not cocuk:
					soru = true
					duygu("question", 4.5)
					soyle("Pardon, %s nerede acaba?" % ["süt", "un", "yumurta", "çay"].pick_random(), 5.0)
					sure = 5.0
					isi = Is.TOPLAN
				else:
					siradaki()
		Is.KASAYA, Is.SIRADA:
			if kasa == null or not is_instance_valid(kasa):
				_kasaya_git()
				return
			var y := kasa.sira_yeri(kasa.sirada(self))
			if vardi():
				if global_position.distance_to(y) > 0.6:
					git(y)
				else:
					isi = Is.SIRADA
					don(global_position + Vector3(0, 0, 1), dt)
		Is.CIK:
			if vardi():
				_bastan_basla()
		Is.KAC:
			if vardi():
				gorus = false
				visible = false
				if Suc.kor_sure <= 0.0 and sure <= 0.0:
					_bastan_basla()
		Is.ARA:
			if sure <= 0.0:
				soyle("Bulamadım, yenisini alırım.")
				isi = Is.CIK
				git(Vector3(12, 0, 19.5))
			elif vardi():
				git(Vector3(randf_range(-14, 14), 0, randf_range(-4, 6)))
				soyle(["Arabam nerede?", "Buradaydı az önce!", "Arabamı gören var mı?"].pick_random(), 2.2)
		Is.IHBAR:
			var g := _guvenlik()
			if g == null:
				siradaki()
			elif global_position.distance_to(g.global_position) < 2.2:
				soyle("Şurada biri bir şeyler yapıyor!")
				Durum.suphe_ekle(22.0 * Durum.dikkat())
				g.call("bak", _ihbar_konum)
				siradaki()
			elif vardi() or sure <= 0.0:
				git(g.global_position)
				sure = 1.0
		Is.TOPLAN:
			if sure <= 0.0:
				soru = false
				siradaki()
		Is.AGLA:
			if fmod(sure, 2.0) < dt:
				soyle(["İSTİYORUUUM!", "ALIN BANAAA!", "ÜÜÜÜÜ!"].pick_random(), 1.8)
				Ses.cal("kedi_miyav", global_position, 5.0, 1.7)
			if sure <= 0.0:
				siradaki()
		Is.GOTURULUYOR:
			if vardi():
				_bastan_basla()


func _bastan_basla() -> void:
	global_position = Vector3(12 + randf_range(-1, 1), 0, 20.5)
	reset_physics_interpolation()
	gorus = true
	visible = true
	if araba == null and not cocuk:
		araba_ver()
	yeni_liste()


func _guvenlik() -> Node3D:
	var e: Node3D = null
	for g in get_tree().get_nodes_in_group("guvenlik"):
		if e == null or global_position.distance_to(g.global_position) < global_position.distance_to(e.global_position):
			e = g
	return e


func kuyruktan_cik() -> void:
	if kasa:
		kasa.kuyruk.erase(self)
		kasa = null


func kac() -> void:
	if isi == Is.KAC:
		return
	kuyruktan_cik()
	isi = Is.KAC
	sure = 12.0
	soyle(Veri.soz("panik"), 2.0)
	duygu("alert", 3.0)
	if randf() < 0.3:
		Ses.cal("ciglik", global_position, -4.0)
	git(Vector3(12 + randf_range(-1.2, 1.2), 0, 19.8), 4.2)


func topla(nokta: Vector3, sn: float, soz_ := "") -> void:
	if isi in [Is.KAC, Is.GOTURULUYOR]:
		return
	kuyruktan_cik()
	isi = Is.TOPLAN
	sure = sn
	git(nokta + Vector3(randf_range(-1.6, 1.6), 0, randf_range(-1.6, 1.6)), 3.6)
	if not soz_.is_empty():
		soyle(soz_)


func arabasiz_kal() -> void:
	kuyruktan_cik()
	isi = Is.ARA
	sure = 14.0
	hiz = 2.4
	soyle("Arabam nerede?!")
	duygu("question", 4.0)


func suca_tepki(id: String, konum: Vector3) -> void:
	super(id, konum)
	if cocuk:
		soyle(["Hahaha, bir daha!", "Ben de yapacağım!"].pick_random())
		return
	if isi in [Is.GEZ, Is.BAK, Is.UZAN, Is.TOPLAN] and int(Veri.seref_haritasi[id]["suphe"]) >= 25 and Durum.itibar < 60:
		isi = Is.IHBAR
		_ihbar_konum = konum
		sure = 0.0
		hiz = 3.4


func yazi() -> String:
	if soru:
		return "E: Doğru yolu göster  ·  Z: Şerefsizlik  ·  " + ad
	return super()


func kullan(kim: Node3D) -> void:
	if soru:
		soru = false
		soyle("Çok teşekkür ederim!")
		duygu("heart")
		Suc.iyilik("%s için yol gösterdi" % ad, 5)
		siradaki()
		return
	super(kim)
