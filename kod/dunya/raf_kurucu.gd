class_name RafKurucu
extends RefCounted
## Reyon rafları: meyve kasaları, ahşap fırın rafı, soğuk dolap ve metal raf.

const UZUN := 7.1
const KATLAR := [0.24, 0.8, 1.36]
const KASALI := ["Meyve", "Sebze"]
const AHSAP := ["Fırın", "Hazır Yemek"]
const SOGUK := ["Süt ve Kahvaltı", "Kasap ve Balık", "Dondurulmuş", "İçecek"]


static func govde(m: Market, ad: String, p: Vector3) -> void:
	var renk := Color(Market.RENKLER[ad])
	var kasa: bool = ad in KASALI
	var ahsap: bool = ad in AHSAP or kasa
	var soguk: bool = ad in SOGUK
	var mese := Doku.mat("woodfloor062", 1.5, Color("ffe6c4"), 0.8, 0.5)
	var koyu := Doku.duz("23272f", 0.45)
	var beyaz := Doku.duz("f6f7fa", 0.35)
	var raf := mese if ahsap else beyaz
	var c := Doku.duz(renk, 0.45)
	var arka := Doku.mat("planks037a", 1.6, Color("f4c795"), 0.9, 0.7) if ahsap else (Doku.duz("dff1fb", 0.3) if soguk else Doku.duz(renk.lerp(Color.WHITE, 0.62), 0.6))
	var led := Doku.isik("ffe2b0" if ahsap else ("d9f3ff" if soguk else "fff6e6"), 2.6)
	var y := Yapici.new()
	y.kutu(Vector3(1.3, 0.16, UZUN), p + Vector3(0, 0.08, 0), koyu)
	y.kutu(Vector3(0.06, 1.86, UZUN), p + Vector3(0, 1.1, 0), arka)
	for i in 6:
		var z := -UZUN * 0.5 + 0.09 + i * (UZUN - 0.18) / 5.0
		y.kutu(Vector3(0.1, 1.9, 0.05), p + Vector3(0, 1.1, z), koyu)
	for h: float in KATLAR:
		y.kutu(Vector3(1.36, 0.045, UZUN - 0.1), p + Vector3(0, h, 0), raf)
		for s: float in [-1, 1]:
			if kasa:
				y.kutu(Vector3(0.03, 0.13, UZUN - 0.1), p + Vector3(s * 0.69, h + 0.02, 0), mese)
			else:
				y.kutu(Vector3(0.03, 0.09, UZUN - 0.1), p + Vector3(s * 0.69, h - 0.01, 0), c)
			if h > 0.5:   # raf altı LED şeridi
				y.kutu(Vector3(0.03, 0.012, UZUN - 0.3), p + Vector3(s * 0.62, h - 0.03, 0), led)
	if kasa:   # kasaları bölen tahtalar
		for h: float in KATLAR:
			for i in 6:
				y.kutu(Vector3(1.3, 0.12, 0.025), p + Vector3(0, h + 0.07, -3.45 + i * 1.38), mese)
	# üst alınlık
	y.kutu(Vector3(1.34, 0.06, UZUN), p + Vector3(0, 1.93, 0), koyu)
	y.kutu(Vector3(0.95, 0.3, UZUN), p + Vector3(0, 2.1, 0), c)
	y.kutu(Vector3(1.0, 0.04, UZUN + 0.04), p + Vector3(0, 2.27, 0), Doku.duz(renk.darkened(0.35), 0.5))
	for s: float in [-1, 1]:
		y.kutu(Vector3(0.03, 0.014, UZUN - 0.3), p + Vector3(s * 0.6, 1.895, 0), led)
	if soguk:
		for s: float in [-1, 1]:
			y.kutu(Vector3(0.025, 0.2, UZUN - 0.1), p + Vector3(s * 0.7, 0.34, 0), Yapici.cam(Color(0.8, 0.95, 1.0, 0.16)))
	y.bitir(m)
	for s: float in [-1, 1]:
		var l := Yapici.etiket(m, ad.to_upper().replace("I", "I"), p + Vector3(s * 0.48, 2.1, 0), Vector3(0, 90 * s, 0), 78, Color.WHITE, 0.0032)
		l.font = Yazi.baslik()
		l.text = _buyuk(ad)


## Türkçe büyük harf: i -> İ, ı -> I
static func _buyuk(t: String) -> String:
	return t.replace("i", "İ").replace("ı", "I").to_upper()


## Raf uçları: renkli panel ve öne çıkan ürün yığını.
static func uclar(m: Market, ad: String, p: Vector3, l: Array) -> void:
	var renk := Color(Market.RENKLER[ad])
	var y := Yapici.new()
	for s: float in [-1, 1]:
		var z := s * UZUN * 0.5
		y.kutu(Vector3(1.4, 2.25, 0.07), p + Vector3(0, 1.13, z + s * 0.03), Doku.mat("woodfloor062", 1.5, Color("ffe6c4"), 0.8, 0.5))
		y.kutu(Vector3(1.1, 0.62, 0.02), p + Vector3(0, 1.72, z + s * 0.075), Doku.duz(renk, 0.5))
		var t := Yapici.etiket(m, ["FIRSAT!", "TAZE!", "ÇOK SATAN", "BUNA BAK", "SON GÜN!"][absi(hash(ad) + int(s)) % 5], p + Vector3(0, 1.72, z + s * 0.09), Vector3(0, 0 if s > 0 else 180, 0), 88, Color.WHITE, 0.0026)
		t.font = Yazi.baslik()
	y.bitir(m)


## Bir ürünün süs kopyaları. Meyve ve sebze yığılır, küçük kutular üst üste dizilir.
static func sus(m: Market, id: String, p: Vector3, yon: float, dz: float, kat: int) -> MultiMeshInstance3D:
	var mesh := Veri.urun_mesh(id)
	var k := mesh.get_aabb().size
	var ad := str(Veri.urun(id)["reyon"])
	var yer: Array[Transform3D] = []
	var r := RandomNumberGenerator.new()
	r.seed = hash(id)
	var taban := Basis(Vector3.UP, PI / 2 * yon)
	for h in 3:
		if ad in KASALI:
			_yigin(yer, r, k, p, yon, dz, h, h == kat)
			continue
		var ara := maxf(k.x, 0.1) + 0.025
		var derin := maxf(k.z, 0.1) + 0.02
		var yan := clampi(floori(1.28 / ara), 1, 9)
		var ust := 2 if k.y < 0.2 and k.y > k.z * 0.6 else 1
		for a in yan:
			for d in clampi(floori(0.6 / derin), 1, 3):
				var z := (a - (yan - 1) * 0.5) * ara
				if h == kat and d == 0 and absf(z) < k.x * 0.5 + 0.22:
					continue
				if h == kat and absf(z) < k.x * 0.3 and k.z > 0.24:
					continue
				for q in ust:
					yer.append(Transform3D(taban.rotated(Vector3.UP, r.randf_range(-0.09, 0.09)), p + Vector3(yon * maxf(0.56 - d * derin, 0.14), KATLAR[h] + 0.022 + q * k.y * 0.98, dz + z)))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = yer.size()
	for i in yer.size():
		mm.set_instance_transform(i, yer[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.visibility_range_end = 26.0
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ad in KASALI else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(n)
	return n


static func _yigin(yer: Array[Transform3D], r: RandomNumberGenerator, k: Vector3, p: Vector3, yon: float, dz: float, h: int, oz: bool) -> void:
	var cap := maxf(maxf(k.x, k.z), 0.12) * 0.86
	var yan := clampi(floori(1.24 / cap), 2, 9)
	var der := clampi(floori(0.56 / cap), 1, 4)
	for kat in 2:
		for a in yan - kat:
			for d in der:
				var z := (a - (yan - kat - 1) * 0.5) * cap + r.randf_range(-0.02, 0.02)
				var x := 0.58 - (d + 0.35 * kat) * cap
				if oz and d == 0 and absf(z) < k.x * 0.5 + 0.2 or x < 0.1:
					continue
				var yuk := KATLAR[h] as float + 0.022 + kat * k.y * 0.62 + d * 0.035
				if yuk + k.y > KATLAR[h] + 0.54:
					continue
				var b := Basis(Vector3.UP, r.randf() * TAU) * Basis(Vector3.RIGHT, r.randf_range(-0.3, 0.3))
				yer.append(Transform3D(b, p + Vector3(yon * x, yuk, dz + z)))
