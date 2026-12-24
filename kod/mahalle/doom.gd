class_name Doom
extends MahalleKisi
## Doktor Doom: kalesinde dolaşır, tahtında uyur. Birini görürse sormaz, küle çevirir.

enum Is { UYU, GEZ, BAK, SEYRET, OLDUR }

const ROTA := [Vector3(-7.5, 0, 9.5), Vector3(0, 0, -2.0), Vector3(-9, 0, -8), Vector3(9, 0, -12), Vector3(8, 0, 9.5)]   ## kaleye göre
const TAHT := Vector3(0, 0, 16.2)
var isi := Is.UYU
var sure := 14.0
var yastik := false
var pembe := false
var _sira := 0
var pelerin: Node3D
var _supheci := 0.0


static func olustur(m: Mahalle, konum: Vector3) -> Doom:
	var k := Doom.new()
	k.tur = "doom"
	yerlestir(k, m, "mini-characters/character-male-a", "Doktor Doom", konum, 1.32)
	var metal := Doku.duz("9aa4ac", 0.28, 0.85)
	k.boya({"body": metal, "head": metal})
	var yesil := Doku.duz("174f2b", 0.95)
	var koyu := Doku.duz("0c0f10", 0.9)
	var b := Yapici.new()
	# başlık
	b.kutu(Vector3(0.54, 0.12, 0.44), Vector3(0, 0.36, -0.03), yesil)
	b.kutu(Vector3(0.07, 0.4, 0.42), Vector3(-0.255, 0.15, -0.03), yesil)
	b.kutu(Vector3(0.07, 0.4, 0.42), Vector3(0.255, 0.15, -0.03), yesil)
	b.kutu(Vector3(0.54, 0.46, 0.07), Vector3(0, 0.13, -0.22), yesil)
	b.kutu(Vector3(0.34, 0.1, 0.3), Vector3(0, 0.45, -0.07), yesil)
	# maske: kaş, göz yarıkları, burun, ağız ızgarası ve perçinler
	b.kutu(Vector3(0.42, 0.3, 0.05), Vector3(0, 0.15, 0.17), Doku.duz("b9c2c9", 0.22, 0.9))
	b.kutu(Vector3(0.4, 0.05, 0.05), Vector3(0, 0.25, 0.19), Doku.duz("7e8890", 0.3, 0.9))
	for s: float in [-1, 1]:
		b.kutu(Vector3(0.12, 0.055, 0.02), Vector3(s * 0.095, 0.19, 0.195), koyu, Basis(Vector3.BACK, s * 0.2))
		b.kutu(Vector3(0.065, 0.024, 0.012), Vector3(s * 0.095, 0.19, 0.206), Doku.isik("5dff8a", 5.0), Basis(Vector3.BACK, s * 0.2))
		for y: float in [0.23, 0.02]:
			b.kutu(Vector3(0.022, 0.022, 0.02), Vector3(s * 0.18, y, 0.2), Doku.duz("5d666d", 0.4, 0.8))
	b.kutu(Vector3(0.05, 0.1, 0.05), Vector3(0, 0.14, 0.2), Doku.duz("a9b3ba", 0.25, 0.9))
	b.kutu(Vector3(0.2, 0.06, 0.012), Vector3(0, 0.055, 0.198), koyu)
	for i in 4:
		b.kutu(Vector3(0.012, 0.06, 0.016), Vector3(-0.066 + i * 0.044, 0.055, 0.204), Doku.duz("9aa4ac", 0.3, 0.8))
	k.tak("head", b)
	var g := Yapici.new()
	var tunik := Doku.duz("1f6b3a", 0.9)
	g.kutu(Vector3(0.25, 0.2, 0.25), Vector3(0, 0.09, 0.01), tunik)
	g.kutu(Vector3(0.3, 0.13, 0.28), Vector3(0, -0.05, 0.01), tunik)
	g.kutu(Vector3(0.27, 0.035, 0.27), Vector3(0, 0.015, 0.01), Doku.duz("d9a72e", 0.3, 0.8))
	for s: float in [-1, 1]:
		g.kutu(Vector3(0.05, 0.05, 0.03), Vector3(s * 0.09, 0.17, 0.14), Doku.duz("ffd23f", 0.25, 0.9))
	k.tak("torso", g)
	k.pelerin = k.tak("torso", null)
	k.pelerin_boya(Color("1b5e34"))
	k.gorus_menzili = float(Veri.denge["doom_gorus"])
	k.add_to_group("doom")
	k.uyu()
	Olay.gurultu.connect(k._duydu)
	return k


func pelerin_boya(c: Color) -> void:
	for x in pelerin.get_children():
		x.queue_free()
	var y := Yapici.new()
	var m := Doku.duz(c, 0.95)
	y.kutu(Vector3(0.46, 0.4, 0.03), Vector3(0, 0.02, -0.18), m, Basis(Vector3.RIGHT, 0.16))
	y.kutu(Vector3(0.36, 0.06, 0.24), Vector3(0, 0.19, -0.05), m)
	y.bitir(pelerin)


func kimlik() -> String:
	return "Doktor Doom, dağdaki kalenin kibirli hükümdarı. Kendinden üçüncü tekil şahısla bahseder ('Doom affetmez'). Şu an karşısındakini maskesi yüzünden kendi ikizi ya da saygın bir kötü adam sanıyor. Kurabiyelerine çok düşkün."


func eylemler() -> Dictionary:
	return {"yok": "yalnızca konuş", "oldur": "sahte olduğunu anladın, onu küle çevir", "sir": "kibirle bir sırrını ağzından kaçır"}


func uyuyor() -> bool:
	return isi == Is.UYU


func uyu() -> void:
	isi = Is.UYU
	sure = float(Veri.denge["doom_uyku"])
	gorus = false
	kaldir = 0.72
	global_position = Mahalle.KALE + TAHT + Vector3.UP * kaldir
	rotation.y = PI
	dur()
	oyna("sit")
	if yastik:
		yastik = false
		(mh.esyalar["taht"] as Etkilesimli).remove_meta("bitti_taht_yastik")
		Ses.cal("ayip", global_position, 10.0, 0.7)
		soyle("DOOM... YAPMADI. BU TAHT YAPTI!", 4.0)
		Efekt.yazi(global_position + Vector3.UP * 2.6, "PIRRRT", Color("b6ff7a"), 2.0)
		Olay.mesaj.emit("Doom osuruk yastığına oturdu. Bütün kale duydu.", Color("b8f5c4"))


func uyan(neden := "") -> void:
	gorus = true
	kaldir = 0.0
	if isi == Is.UYU:
		global_position = Mahalle.KALE + Vector3(0, 0, 14.6)
		reset_physics_interpolation()
		oyna("idle")
	isi = Is.GEZ
	sure = 0.0
	if not neden.is_empty():
		soyle(neden, 3.0)


func _duydu(p: Vector3, m: float) -> void:
	if not mh.kalede(p) or isi in [Is.OLDUR, Is.SEYRET]:
		return
	var uzak := global_position.distance_to(p)
	if uzak < m * (1.0 if isi == Is.UYU else 1.8):
		if isi == Is.UYU:
			uyan("DOOM'U KİM UYANDIRDI?!")
		isi = Is.BAK
		sure = 6.0
		git(p, 3.6)


## Zile basıldı: kapıya kadar gelir, bakar, döner.
func zile_git() -> void:
	if isi == Is.OLDUR:
		return
	if isi == Is.UYU:
		uyan()
	soyle("DOOM GELİYOR! PİJAMALARINI... ZIRHINI GİYSİN!", 4.0)
	isi = Is.BAK
	sure = 7.0
	git(Mahalle.KALE + Vector3(0, 0, -19.0), 4.2)


func dusun(dt: float) -> void:
	sure -= dt
	var ege := Suc.ege as Ege
	if ege == null:
		return
	if isi not in [Is.UYU, Is.OLDUR] and mh.kalede(ege.global_position) and ege_gorunur():
		if mh.kilik > 0.0:
			_supheci += dt
			if _supheci > 1.0 and _balon_sure <= 0.0:
				soyle(["İkizim! Annem senden bahsetmemişti.", "Doom, Doom'u selamlar.", "Bu maske... Doom'a çok yakışmış."].pick_random(), 3.0)
			don(ege.global_position, dt)
		else:
			oldur(ege)
			return
	else:
		_supheci = 0.0
	match isi:
		Is.UYU:
			if fmod(sure, 3.0) < dt:
				duygu("sleeps", 1.6)
			if sure <= 0.0:
				uyan("Doom'un uykusu bitti. Kaleyi teftiş edecek.")
		Is.GEZ:
			if vardi() and sure <= 0.0:
				if _sira >= ROTA.size():
					_sira = 0
					isi = Is.SEYRET
					git(Mahalle.KALE + Vector3(0, 0, 13.6), 1.9)
					return
				git(Mahalle.KALE + ROTA[_sira], 1.9)
				_sira += 1
				sure = randf_range(1.5, 3.5)
				if randf() < 0.45:
					soyle(["Doom her şeyi görür. Arkası hariç.", "Kurabiyelerimi sayacağım.", "Bir gün o market de Doom'un olacak!", "Reed bunu görseydi..."].pick_random(), 3.0)
		Is.BAK:
			if vardi():
				rotation.y += dt * 1.8
				if sure <= 0.0:
					isi = Is.GEZ
		Is.SEYRET:
			if vardi():
				uyu()


func oldur(ege: Ege) -> void:
	if isi == Is.OLDUR or ege.oldu:
		return
	isi = Is.OLDUR
	dur()
	rotation.y = atan2(ege.global_position.x - global_position.x, ege.global_position.z - global_position.z)
	oyna("holding-right" if _anim.has_animation("holding-right") else "interact-right")
	soyle("DOOM AFFETMEZ!", 4.0)
	get_tree().call_group("oyun", "doom_oldur", self)


func suca_tepki(_id: String, _konum: Vector3) -> void:
	pass


func yazi() -> String:
	return "Y: Yazış  ·  Z: Şerefsizlik  ·  Doktor Doom" if mh.kilik > 0.0 else ("Doktor Doom uyuyor. Sessiz ol." if uyuyor() else "KAÇ!")


func kullan(_kim: Node3D) -> void:
	if uyuyor() and mh.kilik <= 0.0:
		uyan("KİM DÜRTTÜ DOOM'U?!")
		rotation.y = atan2(Suc.ege.global_position.x - global_position.x, Suc.ege.global_position.z - global_position.z)
	elif mh.kilik > 0.0:
		soyle("Konuş, ikizim. Doom dinliyor.", 2.6)
