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
var _supheci := 0.0


static func olustur(m: Mahalle, konum: Vector3) -> Doom:
	var k := Doom.new()
	k.tur = "doom"
	yerlestir(k, m, "", "Doktor Doom", konum, 1.2)
	k.gorus_menzili = float(Veri.denge["doom_gorus"])
	k.add_to_group("doom")
	k.uyu()
	Olay.gurultu.connect(k._duydu)
	return k


func _model_kur(_model: String) -> Node3D:
	return DoomModel.kur()


func pelerin_boya(c: Color) -> void:
	DoomModel.pelerin_rengi(_govde, c)


## Işının çıktığı, ileri uzattığı sol avuç.
func el_yeri() -> Vector3:
	var s: Skeleton3D = _govde.find_children("*", "Skeleton3D", true, false)[0]
	return s.global_transform * s.get_bone_global_pose(s.find_bone("DEF-hand.L")).origin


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
	kaldir = 0.25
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
	oyna("holding-right")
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
