extends Node
## Oyuncunun kaydedilen bütün durumu. Kurallar burada korunur.

const KAYIT := "user://kayit.json"
const ALBUM := "user://album.json"
const KADEMELER := [[60, "Market Efsanesi"], [20, "Sevilen"], [-19, "Sıradan Müşteri"], [-59, "Sabıkalı"], [-100, "Market Belası"]]

var bakilan := {}
var para := 0
var itibar := 0
var suphe := 0.0
var tetik := 0            ## Görülmeyen suçların güvenlikte bıraktığı huzursuzluk (0-10)
var cep: Array = []       ## {id, etiketli, deger}
var sepet: Array = []     ## ürün id'leri
var alinan: Array = []    ## parası ödenmiş ürünler
var liste: Array = []
var fiyat_etiketi := {}   ## id -> değiştirilmiş fiyat
var zarar := 0
var yakalanma := 0
var yapilan := {}         ## şerefsizlik id -> kaç kez
var puan := 0
var defter: Array = []    ## itibar değişiklikleri
var saat := 540.0
var bayildi := false
var iade_sayisi := 0
var iyilik := 0
var odendi := false
var kasa_nakit := 0
var zula: Array = []      ## evde saklanan ganimet (yalnızca bilgisayar sürümü)
var ofke := 0.0           ## mahallenin öfkesi, 100 olunca sürgün
var olum := 0             ## Doom kaç kez kül etti
var emre_dost := 0        ## Emre Bayhan'a yapılan yardımlar
var kacis := false        ## marketten kovalanırken çıktı
var kedi_bulundu := false
var album := {}


func _ready() -> void:
	sifirla()
	if FileAccess.file_exists(ALBUM):
		var a: Variant = JSON.parse_string(FileAccess.get_file_as_string(ALBUM))
		if a is Dictionary:
			album = a


func sifirla() -> void:
	bakilan = {}
	para = int(Veri.denge["para_kurus"])
	itibar = 0
	suphe = 0.0
	tetik = 0
	cep = []
	sepet = []
	alinan = []
	liste = []
	fiyat_etiketi = {}
	zarar = 0
	yakalanma = 0
	yapilan = {}
	puan = 0
	defter = []
	saat = float(Veri.denge["acilis_dakika"])
	bayildi = false
	iade_sayisi = 0
	iyilik = 0
	odendi = false
	kasa_nakit = 0
	zula = []
	ofke = 0.0
	olum = 0
	emre_dost = 0
	kacis = false
	kedi_bulundu = false


# --- bar ve satın alma kilidi

func toplam() -> int:
	return Veri.urunler.size()


func bakildi(id: String) -> bool:
	if bakilan.has(id) or not Veri.urun_haritasi.has(id):
		return false
	bakilan[id] = true
	Olay.urun_bakildi.emit(id)
	Olay.bar_degisti.emit(bakilan.size(), toplam())
	if bar_dolu():
		if liste.is_empty():
			liste_kur()
		Olay.bar_doldu.emit()
	return true


func bar_dolu() -> bool:
	return bakilan.size() >= toplam()


func reyon_bakilan(reyon: String) -> int:
	return Veri.urunler.filter(func(u: Dictionary) -> bool: return u["reyon"] == reyon and bakilan.has(u["id"])).size()


## Satın almanın tek kapısı. Bar dolmadan hiçbir yol açılmaz.
func sepete_ekle(id: String) -> bool:
	if not bar_dolu() or sepet.size() >= 30:
		return false
	sepet.append(id)
	Olay.sepet_degisti.emit()
	return true


func liste_kur() -> void:
	var sinir := int(int(Veri.denge["para_kurus"]) * float(Veri.denge["liste_butce_orani"]))
	for _i in 200:
		liste = []
		var t := 0
		var h := Veri.urunler.duplicate()
		h.shuffle()
		for u: Dictionary in h.slice(0, int(Veri.denge["liste_urun"])):
			liste.append(u["id"])
			t += int(u["fiyat_kurus"])
		if t <= sinir:
			return


func liste_tamam() -> bool:
	return not liste.is_empty() and liste.all(func(id: String) -> bool: return alinan.has(id))


func fiyat(id: String) -> int:
	return int(fiyat_etiketi.get(id, Veri.urun(id)["fiyat_kurus"]))


func fiyat_carpani() -> float:
	return 0.9 if itibar >= 60 else (1.2 if itibar <= -60 else 1.0)


func sepet_toplami() -> int:
	var t := 0
	for id: String in sepet:
		t += fiyat(id)
	return roundi(t * fiyat_carpani())


func para_ekle(k: int) -> void:
	para = maxi(para + k, 0)
	Olay.para_degisti.emit(para)


func ode() -> bool:
	var t := sepet_toplami()
	if not bar_dolu() or sepet.is_empty() or t > para:
		return false
	para_ekle(-t)
	alinan.append_array(sepet)
	sepet = []
	odendi = true
	Olay.sepet_degisti.emit()
	return true


# --- cep ve ganimet

func yer(id: String) -> int:
	return 2 if int(Veri.urun(id)["fiyat_kurus"]) >= int(Veri.denge["agir_fiyat_kurus"]) else 1


func cep_dolu_yer() -> int:
	var t := 0
	for c: Dictionary in cep:
		t += yer(c["id"])
	return t


func cebe_koy(id: String) -> bool:
	if cep_dolu_yer() + yer(id) > int(Veri.denge["cep_yeri"]):
		return false
	var f := int(Veri.urun(id)["fiyat_kurus"])
	cep.append({"id": id, "etiketli": f >= int(Veri.denge["etiket_esigi_kurus"]), "deger": f})
	Olay.cep_degisti.emit()
	return true


func ganimet() -> int:
	var t := kasa_nakit
	for c: Dictionary in cep + zula:
		t += int(c["deger"])
	return t


func ofke_ekle(m: float) -> void:
	ofke = clampf(ofke + m, 0.0, 100.0)
	if ofke >= 100.0:
		Olay.son_geldi.emit("surgun")


## Bu yerdeki şerefsizliklerden kaç çeşidi yapıldı: mahalle, firin ya da kale.
func yer_cesidi(yer_: String) -> int:
	return yapilan.keys().filter(func(i: String) -> bool: return Veri.seref_haritasi.has(i) and Veri.seref_haritasi[i].get("yer", "") == yer_).size()


func etiketli_var() -> bool:
	return cep.any(func(c: Dictionary) -> bool: return c["etiketli"])


# --- itibar ve şüphe

func itibar_ekle(fark: int, neden: String) -> void:
	var once := itibar
	itibar = clampi(itibar + fark, -100, 100)
	if itibar == once:
		return
	defter.push_front([neden, itibar - once])
	defter.resize(mini(defter.size(), 12))
	Olay.itibar_degisti.emit(itibar, itibar - once, neden)


func kademe() -> String:
	for k: Array in KADEMELER:
		if itibar >= int(k[0]):
			return k[1]
	return KADEMELER[-1][1]


func lakap() -> String:
	var ad: String = str(Veri.denge["karakter_adi"]).get_slice(" ", 0)
	match kademe():
		"Market Efsanesi": return "Efsane " + ad
		"Sevilen": return ad + " Abi"
		"Sabıkalı": return "Şüpheli " + ad
		"Market Belası": return "Bela " + ad
	return ad


## İtibar düştükçe büyür: güvenlik daha uzaktan görür, daha çabuk şüphelenir.
func dikkat() -> float:
	return clampf(1.0 - itibar * 0.005 + tetik * 0.03, 0.6, 1.8)


func suphe_ekle(m: float) -> void:
	var y := clampf(suphe + m, 0.0, 100.0)
	if is_equal_approx(y, suphe):
		return
	suphe = y
	Olay.suphe_degisti.emit(suphe)


func zarar_ekle(kurus: int) -> void:
	if kurus <= 0:
		return
	zarar += kurus
	Olay.zarar_degisti.emit(zarar)
	if zarar >= int(Veri.denge["zarar_siniri_kurus"]):
		Olay.son_geldi.emit("kapandi")


# --- kayıt

const ALANLAR := ["bakilan", "para", "itibar", "suphe", "tetik", "cep", "sepet", "alinan", "liste", "fiyat_etiketi", "zarar",
	"yakalanma", "yapilan", "puan", "defter", "saat", "bayildi", "iade_sayisi", "iyilik", "odendi", "kasa_nakit",
	"zula", "ofke", "olum", "emre_dost", "kacis", "kedi_bulundu"]


func kaydet(yol := KAYIT) -> bool:
	var d := {"surum": 1}
	for a: String in ALANLAR:
		d[a] = get(a)
	var gecici := yol + ".tmp"
	var f := FileAccess.open(gecici, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(d))
	f.close()
	return DirAccess.rename_absolute(gecici, yol) == OK


func yukle(yol := KAYIT) -> bool:
	if not FileAccess.file_exists(yol):
		return false
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(yol)) != OK or not j.data is Dictionary:
		return false
	var d: Dictionary = j.data
	sifirla()
	for a: String in ALANLAR:
		if not d.has(a) or (typeof(get(a)) in [TYPE_ARRAY, TYPE_DICTIONARY] and typeof(d[a]) != typeof(get(a))):
			continue
		match typeof(get(a)):
			TYPE_INT: set(a, int(d[a]))
			TYPE_FLOAT: set(a, float(d[a]))
			TYPE_BOOL: set(a, bool(d[a]))
			_: set(a, d[a])
	for id: String in bakilan.keys():
		if not Veri.urun_haritasi.has(id):
			bakilan.erase(id)
	return true


func kayit_var() -> bool:
	return FileAccess.file_exists(KAYIT)


func kayit_sil() -> void:
	if kayit_var():
		DirAccess.remove_absolute(KAYIT)


func albume_ekle(son: String) -> void:
	album[son] = maxi(int(album.get(son, 0)), puan)
	var f := FileAccess.open(ALBUM, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(album))
