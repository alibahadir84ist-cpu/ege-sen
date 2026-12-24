class_name SerefIsleri
extends Node
## Hedefe göre yapılabilecek şerefsizlikleri listeler ve doğru işçiye yollar.

var market: Market
var mahalle: Mahalle          ## telefon sürümünde boş
var ege: Ege
var urun_isi := SerefUrun.new()
var kisi_isi := SerefKisi.new()
var esya_isi := SerefEsya.new()
var mahalle_isi := SerefMahalle.new()


func _ready() -> void:
	add_to_group("seref")
	for w: RefCounted in [urun_isi, kisi_isi, esya_isi, mahalle_isi]:
		w.set("s", self)


func disarida(h: Node) -> bool:
	return h is MahalleKisi or h is Etkilesimli and (h as Etkilesimli).bilgi.has("mahalle")


func hedef() -> Node:
	if ege.incelenen:
		return ege.incelenen
	return ege.hedef if is_instance_valid(ege.hedef) else null


## [{id, ad}] biçiminde, en fazla 9 seçenek.
func secenekler(h: Node) -> Array:
	var l: Array[String] = []
	if h is Urun:
		l = urun_isi.secenek(h)
	elif disarida(h):
		l = mahalle_isi.secenek(h)
	elif h is Kisi or h is KediGovde:
		l = kisi_isi.secenek(h)
	elif h != null and "tur" in h:
		l = esya_isi.secenek(h)
	var s: Array = []
	for id in l.slice(0, 9):
		s.append({"id": id, "ad": "Eline al" if id == "eline_al" else str(Veri.seref_haritasi[id]["ad"]), "yeni": id != "eline_al" and not Durum.yapilan.has(id)})
	return s


func yap(id: String, h: Node) -> void:
	if h is Urun:
		urun_isi.yap(id, h)
	elif disarida(h):
		mahalle_isi.yap(id, h)
	elif h is Kisi or h is KediGovde:
		kisi_isi.yap(id, h)
	elif h != null:
		esya_isi.yap(id, h)
	if randf() < 0.35 and id != "eline_al":
		Olay.mesaj.emit("%s: “%s”" % [Durum.lakap(), Veri.soz("ege_seref")], Color("ffe9a8"))


## E ile normal kullanım (şerefsizlik değil).
func kullan(_kim: Node3D, e: Etkilesimli) -> void:
	if disarida(e):
		mahalle_isi.kullan(e)
	else:
		esya_isi.kullan(e)


# --- ortak yardımcılar

func de(t: String, renk := Color.WHITE) -> void:
	Olay.mesaj.emit(t, renk)


func musteriler(menzil := 999.0, merkez := Vector3.ZERO) -> Array:
	return get_tree().get_nodes_in_group("musteri").filter(func(m: Node) -> bool:
		return (m as Musteri).visible and (m as Musteri).global_position.distance_to(merkez) <= menzil)


func guvenlikler() -> Array:
	return get_tree().get_nodes_in_group("guvenlik")


func hucum(nokta: Vector3, sn: float, soz_ := "") -> int:
	var n := 0
	for m: Musteri in musteriler():
		if not m.cocuk:
			m.topla(nokta, sn, soz_ if n < 3 else "")
			n += 1
	return n


func bekle(sn: float, is_: Callable) -> void:
	var t := create_tween()
	t.tween_interval(maxf(sn, 0.01))
	t.tween_callback(is_)


func anons(t: String) -> void:
	Ses.cal("anons_zili")
	Olay.anons.emit(t)


# --- kendi tuşu olan işler

func cebe_at() -> void:
	var h := hedef()
	if h is Musteri and not Durum.cep.is_empty():
		yap("sucu_at", h)
	elif h is Urun and ege.ulasir(h) or h != null and h == ege.incelenen:
		yap("cebe", h)


func dagit() -> void:
	var h := hedef()
	if ege.incelenen:
		return
	if h is Urun:
		yap("supur", h)
	elif h is Devrilen:
		(h as Devrilen).devir(ege.onu())
	elif h is Top:
		(h as Top).sut(ege.yon())
	elif disarida(h) and h is Etkilesimli:
		var dl: Dictionary = {"cop": "cop_devir", "borek": "borek_devir", "guvercin": "guvercin", "un_cuval": "un_bombasi", "pasta": "pasta", "tavla": "tavla", "araba": "araba_alarm", "susam": "susam"}
		var dt: String = dl.get((h as Etkilesimli).tur, "")
		if dt in mahalle_isi.secenek(h):
			yap(dt, h)
	elif h is Etkilesimli:
		var t: String = {"tv": "tv_kir", "dondurucu": "cam_kir", "kapsul": "kapsul", "tup": "tup", "kasa": "zil", "balonlar": "balon"}.get((h as Etkilesimli).tur, "")
		if t in esya_isi.secenek(h):
			yap(t, h)
	else:
		var u := market.en_yakin_urun(ege.hedef_konum, 1.4)
		if u:
			yap("supur", u)


func boya() -> void:
	var h := hedef()
	if ege.incelenen:
		return
	if h is GuvenlikKamerasi:
		Ses.cal("fis_yazici", ege.global_position, -4.0, 0.6)
		(h as GuvenlikKamerasi).kor_et()
		return
	if ege.hedef_konum.distance_to(ege.kafa.global_position) > (6.0 if ege.ucuncu else 2.8):
		return
	for c in market.kameralar:
		if not c.kor and (c.global_position - ege.kafa.global_position).normalized().dot(ege.yon()) > 0.965 and c.global_position.distance_to(ege.global_position) < 5.0:
			c.kor_et()
			return
	esya_isi.duvar_boya(ege.hedef_konum, ege.hedef_normal)


func islik() -> void:
	Ses.cal("kus_civilti", ege.global_position, 4.0, 0.6)
	Efekt.yazi(ege.global_position + Vector3.UP * 2.1, "fiiyuuu", Color("bfe9ff"))
	Suc.isle("islik", ege.global_position)
	for g: Guvenlik in guvenlikler():
		if g.global_position.distance_to(ege.global_position) < 14.0:
			g.bak(ege.global_position + ege.onu() * 2.0)


func bayil() -> void:
	if Durum.bayildi:
		de("Bugün zaten bir kez bayıldın. İkinciye kimse inanmaz.", Color("ffb3a8"))
		return
	Durum.bayildi = true
	ege.bayil()
	Suc.isle("bayilma", ege.global_position)
	for g: Guvenlik in guvenlikler():
		if g.global_position.distance_to(ege.global_position) < 16.0:
			g.oyala(ege.global_position, 7.0)
			g.soyle("Çocuk bayıldı! Su getirin!", 4.0)
	for g: Polis in get_tree().get_nodes_in_group("polis"):
		if g.global_position.distance_to(ege.global_position) < 18.0:
			g.isi = Polis.Is.BAK
			g.sure = 7.0
			g.soyle("Merkez, bir genç bayıldı! Ambulans... yok, su getirin!", 4.0)
	Durum.suphe_ekle(-60.0)
	Suc.kilik_sure = maxf(Suc.kilik_sure, 9.0)


func etiket_sok() -> bool:
	for c: Dictionary in Durum.cep:
		if c["etiketli"]:
			c["etiketli"] = false
			Ses.cal("metalClick")
			Suc.isle("etiket_sok", ege.global_position)
			Olay.cep_degisti.emit()
			de("%s: etiket söküldü" % Veri.urun(c["id"])["ad"], Color("b8f5c4"))
			return true
	return false


var kopya := {}

## İlk basış ucuz etiketi kopyalar, ikincisi yapıştırır.
func etiket() -> void:
	var h := hedef()
	if not h is Urun:
		return
	var u := h as Urun
	if kopya.is_empty() or kopya["id"] == u.id:
		kopya = {"id": u.id, "fiyat": Durum.fiyat(u.id)}
		Ses.cal("click_001")
		de("Etiket kopyalandı: %s, %s" % [u.bilgi["ad"], Veri.tl(kopya["fiyat"])])
		return
	Durum.fiyat_etiketi[u.id] = int(kopya["fiyat"])
	kopya = {}
	market.etiket_yaz(u.id)
	Ses.cal("scratch_001", u.global_position)
	Suc.isle("etiket_degis", u.global_position)
	de("%s artık %s" % [u.bilgi["ad"], Veri.tl(Durum.fiyat(u.id))], Color("b8f5c4"))
