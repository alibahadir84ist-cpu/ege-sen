class_name SerefUrun
extends RefCounted
## Ürüne yapılan şerefsizlikler.

const YUMUSAK := ["Fırın", "Meyve", "Sebze", "Atıştırmalık", "Hazır Yemek"]
var s: SerefIsleri


func secenek(u: Urun) -> Array[String]:
	var l: Array[String] = []
	var r := str(u.bilgi["reyon"])
	if u == s.ege.incelenen:
		l.append("eline_al")
	l.append("cebe")
	match u.id:
		"tuvalet_kagidi": l.append("kagit")
		"un": l.append("un")
		"ucan_balon": l.append("balon")
		"kasar_peyniri": l.append("koku")
	if u.yenir():
		l.append("ye")
		if not u.isirik:
			l.append("isir")
	if r in YUMUSAK and not u.ezik:
		l.append("ez")
	if not u.acik and r not in ["Meyve", "Sebze"]:
		l.append("paket_ac")
	if not u.has_meta("tarih"):
		l.append("tarih")
	if not u.has_meta("komik"):
		l.append("komik_etiket")
	l.append("supur")
	return l


func _al(u: Urun) -> void:
	if s.ege.incelenen == u or s.ege.tasinan == u:
		s.ege.elden_cikar()


func yap(id: String, u: Urun) -> void:
	var p := u.global_position if u.visible else s.ege.global_position + s.ege.onu() * 0.7 + Vector3.UP
	match id:
		"eline_al":
			s.ege.eline_al()
			s.de("Elinde: %s.  E: bırak  ·  Sol tık: fırlat" % u.bilgi["ad"])
		"cebe":
			if not Durum.cebe_koy(u.id):
				s.de("Cep doldu! Bir şeyleri kapıdan çıkarman lazım.", Color("ffb3a8"))
				Ses.cal("error_004")
				return
			_al(u)
			u.kaybol()
			Ses.cal("handleSmallLeather", s.ege.global_position)
			Efekt.yazi(p, "+ " + Veri.tl(int(u.bilgi["fiyat_kurus"])), Color("b8f5c4"))
			Suc.isle("cebe", p)
		"ye":
			_al(u)
			u.kaybol()
			s.ege.enerji = 1.0
			Ses.cal("chop", s.ege.global_position)
			Efekt.parca(p, u.renk_tahmini(), 12, 1.6, 0.03)
			Suc.isle("ye", p, int(u.bilgi["fiyat_kurus"]))
			if u.id == "muz":
				var l := Efekt.leke(s.ege.global_position + s.ege.onu() * 0.9, Color("ffd23f"), 0.55, true)
				l.set_meta("muz", true)
				Suc.isle("muz", p)
				s.de("Muz kabuğu yerde. Üstünden koşan düşer.")
		"isir":
			u.isirik = true
			u.gorsel.scale = Vector3(0.86, 1.02, 0.86)
			_isirik_izi(u)
			Ses.cal("chop", p, 0.0, 1.2)
			Suc.isle("isir", p)
		"ez":
			u.ezik = true
			u.gorsel.scale = Vector3(1.4, 0.42, 1.4)
			Ses.cal("cloth4", p, 3.0, 0.7)
			if u.id == "cips":
				Ses.cal("cips_patlama", p, 4.0)
				Efekt.parca(p, Color("ffd98a"), 30, 4.0, 0.05)
			Suc.isle("ez", p)
		"paket_ac":
			u.acik = true
			Ses.cal("cips_patlama", p, -2.0)
			Efekt.parca(p, u.renk_tahmini(), 24, 2.6, 0.045)
			Efekt.leke(Vector3(p.x, 0, p.z) + Vector3(float(u.sutun["yon"]) * 0.6, 0, 0), u.renk_tahmini(), 0.6)
			Suc.isle("paket_ac", p)
		"tarih":
			u.set_meta("tarih", true)
			s.market.etiket_yaz(u.id, "%s\nSKT: 03.04.1987" % u.bilgi["ad"])
			Ses.cal("scratch_002", p)
			Suc.isle("tarih", p)
			for m: Musteri in s.musteriler(4.0, p):
				m.soyle("1987 mi?! Ben buradan almam!")
				m.siradaki()
		"komik_etiket":
			u.set_meta("komik", true)
			var y: String = ["Tadı ayak gibi", "Müdür de sevmiyor", "Alana sabır dileriz", "Kedi bile yemedi", "Fotoğraf temsilidir, kendisi de"].pick_random()
			s.market.etiket_yaz(u.id, y)
			Ses.cal("scratch_003", p)
			Suc.isle("komik_etiket", p)
		"supur":
			if s.market.bolme_supur(u.id):
				Ses.cal("drop_003", p, 6.0, 0.8)
				Ses.cal("metalPot3", p, -2.0)
				Suc.isle("supur", p)
		"kagit":
			_al(u)
			u.kaybol()
			_kagit_ser()
			Suc.isle("kagit", p)
		"un":
			_al(u)
			u.kaybol()
			Ses.cal("cips_patlama", p, 6.0, 0.6)
			Efekt.duman(p + Vector3.UP, Color("ffffff"), 7.0, 2.6, 60)
			for i in 5:
				Efekt.leke(p + Vector3(randf_range(-2, 2), 0, randf_range(-2, 2)), Color("fbfbf6"), 1.6)
			Suc.kopuk_ekle(Vector3(p.x, 0, p.z), 7.0)
			Suc.isle("un", p)
			for m: Musteri in s.musteriler(5.0, p):
				m.soyle("Kar mı yağıyor?!")
		"balon":
			_al(u)
			u.kaybol()
			_balon_uc(p, Color("e8413c"))
			Suc.isle("balon", p)
		"koku":
			_al(u)
			u.kaybol(25.0)
			Efekt.duman(Vector3(p.x, 0.8, p.z), Color("a8c94a"), 14.0, 2.4, 34)
			Suc.isle("koku", p)
			for m: Musteri in s.musteriler(8.0, p):
				m.soyle(["Bu koku ne?!", "Biri mi öldü?", "Gözüm yaşardı!"].pick_random())
				m.topla(p + (m.global_position - p).normalized() * 11.0, 6.0)
			for g: Guvenlik in s.guvenlikler():
				if g.global_position.distance_to(p) < 7.0:
					g.oyala(p + (g.global_position - p).normalized() * 9.0, 8.0)
					g.soyle("Öğk! Nefes alamıyorum.")


func _isirik_izi(u: Urun) -> void:
	Efekt.parca(u.global_position if u.visible else s.ege.global_position + Vector3.UP * 1.4, u.renk_tahmini(), 8, 1.4, 0.03)


func _kagit_ser() -> void:
	var y := Yapici.new()
	var m := Yapici.mat("fdfdfd", 0.95)
	var p := s.ege.global_position
	var d := s.ege.onu()
	var x := 0.0
	for i in 22:
		x += 0.55
		var q := p + d * x + s.ege.global_basis.x * sin(i * 0.7) * 0.35
		y.kutu(Vector3(0.24, 0.008, 0.6), Vector3(q.x, 0.02 + i * 0.0003, q.z), m, Basis(Vector3.UP, atan2(d.x, d.z) + cos(i * 0.7) * 0.4))
	var n := y.bitir(s.market, false)
	Ses.cal("cloth2", p, 4.0, 0.7)
	Efekt._sil(n, 60.0)


func _balon_uc(p: Vector3, renk: Color) -> void:
	var b := MeshInstance3D.new()
	var k := SphereMesh.new()
	k.radius = 0.2
	k.height = 0.48
	k.material = Yapici.mat(renk, 0.25)
	b.mesh = k
	b.position = p
	s.market.add_child(b)
	var t := b.create_tween()
	t.tween_property(b, "position", Vector3(p.x + randf_range(-1, 1), 4.7, p.z + randf_range(-1, 1)), 2.6).set_trans(Tween.TRANS_SINE)
	t.tween_interval(30.0)
	t.tween_callback(func() -> void:
		Ses.cal("balon_pat", b.global_position)
		b.queue_free())


## Elde taşınan ürünü bakılan yere koyar.
func birak() -> void:
	var u := s.ege.tasinan
	if u == null:
		return
	var h: Node = s.ege.hedef if is_instance_valid(s.ege.hedef) else null
	if h is Musteri:
		s.kisi_isi.yap("arabaya_at", h)
		return
	if h is Kasa:
		s.esya_isi.yap("vazgec", h)
		return
	s.ege.elden_cikar()
	var p := s.ege.birakma_yeri()
	var r := s.market.en_yakin_reyon(p)
	var yakin := Vector2(p.x - (s.market.reyon_merkez[r] as Vector3).x, 0).length() < 1.3 and p.y > 0.15
	if yakin and r == str(u.bilgi["reyon"]):
		u.rafa_don()
		s.de("%s yerine kondu." % u.bilgi["ad"])
		return
	u.birak(p, Vector3.ZERO)
	Ses.cal("drop_001", p)
	if yakin:
		u.yanlis_yerde = 6.0
		Suc.isle("yanlis_reyon", p)
		s.de("%s artık %s reyonunda." % [u.bilgi["ad"], r])
	elif str(u.bilgi["reyon"]) == "Dondurulmuş":
		u.yanlis_yerde = 6.0
