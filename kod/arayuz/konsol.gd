class_name Konsol
extends RefCounted
## F1 test konsolu komutları.

var o: Oyun


func _init(oyun: Oyun) -> void:
	o = oyun


func calistir(satir: String) -> String:
	var p := satir.strip_edges().to_lower().split(" ", false)
	if p.is_empty():
		return ""
	var a := " ".join(p.slice(1))
	match p[0]:
		"yardım", "yardim":
			return "bar doldur|sıfırla|kalan · para 500 · itibar -50 · şüphe 80 · zarar 4000 · saat 21 · ışınla meyve|kasa|kapı|depo|müdür|fırıncı|park|kale|taht|ev|durak|karakol|arka · cep biftek · şerefsizlik (hepsini işaretle) · son karakol"
		"bar":
			if a == "doldur":
				for u: Dictionary in Veri.urunler:
					Durum.bakildi(u["id"])
				o.market.isaretleri_yenile()
				return "Bar doldu."
			if a in ["sıfırla", "sifirla"]:
				Durum.bakilan = {}
				Olay.bar_degisti.emit(0, Durum.toplam())
				o.market.isaretleri_yenile()
				return "Bar boşaldı."
			var l := Veri.urunler.filter(func(u: Dictionary) -> bool: return not Durum.bakilan.has(u["id"])).map(func(u: Dictionary) -> String: return u["ad"])
			return "%d ürün kaldı: %s" % [l.size(), ", ".join(l.slice(0, 12))]
		"para":
			Durum.para = int(a) * 100
			Olay.para_degisti.emit(Durum.para)
			return Veri.tl(Durum.para)
		"itibar":
			Durum.itibar_ekle(int(a) - Durum.itibar, "Konsol")
			return Durum.kademe()
		"şüphe", "suphe":
			Durum.suphe = 0.0
			Durum.suphe_ekle(float(a))
			return str(Durum.suphe)
		"zarar":
			Durum.zarar_ekle(int(a) * 100)
			return Veri.tl(Durum.zarar)
		"saat":
			Durum.saat = float(a) * 60.0
			return a + ".00"
		"ışınla", "isinla":
			var y := {"kasa": Vector3(-4, 0, 7), "kapı": Vector3(12, 0, 14), "depo": Vector3(-13, 0, -13), "müdür": Vector3(2, 0, -13.4), "danışma": Vector3(17.5, 0, 8.6), "fırıncı": Vector3(-18, 0, 37), "park": Vector3(30, 0, 49), "kale": Vector3(0, 26, 158), "taht": Vector3(0, 26, 188), "ev": Vector3(14, 0, 91), "durak": Vector3(23, 0, 22.6), "karakol": Vector3(37, 0, 21), "arka": Vector3(-34, 0, 57)}
			for r in Veri.reyonlar:
				if r.to_lower().begins_with(a):
					y[a] = (o.market.reyon_merkez[r] as Vector3) + Vector3(2.2, 0, 0)
			if not y.has(a):
				return "Öyle bir yer yok."
			o.ege.isinlan(y[a] + Vector3.UP * 0.05, o.ege.rotation.y)
			return "Işınlandın."
		"cep":
			return "Cepte." if Veri.urun_haritasi.has(a) and Durum.cebe_koy(a) else "Olmadı."
		"şerefsizlik", "serefsizlik":
			for t: Dictionary in Veri.serefsizlikler:
				Durum.yapilan[t["id"]] = 1
			o.hud.yenile()
			return "Hepsi işaretlendi."
		"son":
			if Pencere.SONLAR.has(a):
				o._kapat()
				o.bitir(a)
				return a
	return "Bilinmeyen komut. yardım yaz."
