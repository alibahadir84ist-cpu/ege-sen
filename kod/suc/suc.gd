extends Node
## Şerefsizliklerin tek kapısı: gören var mı bakar, itibarı, şüpheyi, zararı, puanı ve komboyu işler.

var gozcular: Array[Node] = []   ## gorur_mu(konum) bilen herkes: kişiler ve kameralar
var ege: Node3D
var kombo := 0
var kombo_sure := 0.0
var kor_sure := 0.0              ## alarm sırasında kimse bakmaz
var karanlik_sure := 0.0
var kilik_sure := 0.0
var goruluyor := false
var son_gorulen := Vector3.ZERO
var saklaniyor := false
var kopukler: Array[Vector3] = []


func sifirla() -> void:
	gozcular.clear()
	kopukler.clear()
	kombo = 0
	kombo_sure = 0.0
	kor_sure = 0.0
	karanlik_sure = 0.0
	kilik_sure = 0.0
	goruluyor = false
	saklaniyor = false


func _physics_process(dt: float) -> void:
	if not is_instance_valid(ege):
		return
	kor_sure = maxf(kor_sure - dt, 0.0)
	karanlik_sure = maxf(karanlik_sure - dt, 0.0)
	kilik_sure = maxf(kilik_sure - dt, 0.0)
	if kombo_sure > 0.0:
		kombo_sure -= dt
		if kombo_sure <= 0.0:
			kombo = 0
	goruluyor = not gorenler().is_empty()
	if goruluyor:
		son_gorulen = ege.global_position
	else:
		var hiz := float(Veri.denge["suphe_dusus"]) * (4.0 if saklaniyor else 1.0)
		Durum.suphe_ekle(-hiz * dt)


func menzil_carpani() -> float:
	var c := Durum.dikkat()
	if karanlik_sure > 0.0:
		c *= 0.5
	if is_instance_valid(ege) and ege.get("egik"):
		c *= 0.5
	return c


## Şu an Ege'yi görenler. Kılık varsa çalışanlar sayılmaz.
func gorenler() -> Array[Node]:
	var s: Array[Node] = []
	if saklaniyor or kor_sure > 0.0 or not is_instance_valid(ege):
		return s
	for k in kopukler:
		if k.distance_to(ege.global_position) < 2.6:
			return s
	for g in gozcular:
		if not is_instance_valid(g) or not g.is_inside_tree():
			continue
		if kilik_sure > 0.0 and g.get("calisan"):
			continue
		if g.call("gorur_mu", ege.global_position, menzil_carpani()):
			s.append(g)
	return s


## Bir şerefsizlik işlenir. Gören olduysa true döner.
func isle(id: String, konum := Vector3.INF, ek_zarar := -1) -> bool:
	var t: Dictionary = Veri.seref_haritasi[id]
	if konum == Vector3.INF:
		konum = ege.global_position if is_instance_valid(ege) else Vector3.ZERO
	var g := gorenler()
	var goruldu := not g.is_empty()
	var kac := int(Durum.yapilan.get(id, 0))
	Durum.yapilan[id] = kac + 1
	kombo = mini(kombo + 1, int(Veri.denge["kombo_ust"])) if kac == 0 or kombo == 0 else kombo
	kombo_sure = float(Veri.denge["kombo_suresi"])
	var p := maxi(1, roundi(float(t["puan"]) * kombo * (1.0 if kac == 0 else float(Veri.denge["tekrar_carpani"]))))
	Durum.puan += p
	Durum.zarar_ekle(ek_zarar if ek_zarar >= 0 else int(t["zarar"]) * 100)
	if goruldu:
		Durum.suphe_ekle(float(t["suphe"]) * Durum.dikkat())
		if int(t["itibar"]) != 0:
			Durum.itibar_ekle(int(t["itibar"]), str(t["ad"]))
		if t.get("yer", "") in ["mahalle", "firin"]:
			Durum.ofke_ekle(float(t["suphe"]) * float(Veri.denge["ofke_carpani"]))
		for k in g:
			if k.has_method("suca_tepki"):
				k.call("suca_tepki", id, konum)
	elif int(t["suphe"]) > 0:
		Durum.tetik = mini(Durum.tetik + 1, 10)
	if float(t["duyulma"]) > 0.0:
		Olay.gurultu.emit(konum, float(t["duyulma"]))
	Olay.serefsizlik.emit(t, p, kombo, kac == 0, goruldu)
	return goruldu


func iyilik(neden: String, miktar: int) -> void:
	Durum.iyilik += 1
	Durum.itibar_ekle(miktar, neden)
	Ses.cal("confirmation_002")


func cesit() -> int:
	return Durum.yapilan.size()


func kopuk_ekle(k: Vector3, sure: float) -> void:
	kopukler.append(k)
	get_tree().create_timer(sure, false).timeout.connect(func() -> void: kopukler.erase(k))
