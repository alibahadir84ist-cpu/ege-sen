class_name Kisi
extends CharacterBody3D
## Marketteki herkesin ortak kısmı: yürüme, görme, konuşma, animasyon.

var ad := "Kişi"
var tur := "kisi"
var calisan := false
var boy := 1.0
var hiz := 1.5
var market: Market
var hedef_nokta := Vector3.ZERO
var gorus := true
var gorus_menzili := 9.0
var _yol := PackedVector3Array()
var _yi := 0
var _anim: AnimationPlayer
var _balon: Label3D
var _balon_sure := 0.0
var _govde: Node3D
var _son_anim := ""
var _bekle := 0.0
var kayma := 0.0
var _duygu: Sprite3D
var _duygu_tw: Tween


static func dokunun(k: Kisi, m: Market, model: String, isim: String, konum: Vector3, olcek := 1.0) -> void:
	k.market = m
	k.ad = isim
	k.boy = olcek
	k.collision_layer = 8
	k.collision_mask = 0
	k.add_to_group("yuruyen")
	var s := CollisionShape3D.new()
	var c := CapsuleShape3D.new()
	c.radius = 0.42 * olcek
	c.height = 1.75 * olcek
	s.shape = c
	s.position.y = c.height * 0.5
	k.add_child(s)
	k._govde = k._model_kur(model)
	if model.is_empty():
		k._govde.scale = Vector3.ONE * DoomModel.OLCEK
	else:
		k._govde.scale = Vector3.ONE * 2.4 * olcek
	k.add_child(k._govde)
	k._anim = k._govde.find_children("*", "AnimationPlayer", true, false)[0]
	for a in ["idle", "walk", "sprint", "holding-both", "sit"]:
		if k._anim.has_animation(a):
			k._anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	k._balon = Label3D.new()
	k._balon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	k._balon.font = Yazi.kalin()
	k._balon.font_size = 46
	k._balon.pixel_size = 0.004
	k._balon.outline_size = 16
	k._balon.outline_modulate = Color("23262e")
	k._balon.width = 520
	k._balon.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	k._balon.position.y = 2.05 * olcek
	k._balon.no_depth_test = true
	k._balon.visible = false
	k.add_child(k._balon)
	k.position = konum
	m.add_child(k)
	Suc.gozcular.append(k)
	k.oyna("idle")


## Kenney karakteri. Kendi modeli olan kişiler (Doom) bunu değiştirir.
func _model_kur(model: String) -> Node3D:
	return (load("res://assets/kenney/%s.glb" % model) as PackedScene).instantiate()


func oyna(a: String, h := 1.0) -> void:
	if not _anim.has_animation(a):
		return
	if a == _son_anim:
		_anim.speed_scale = h
		return
	_son_anim = a
	_anim.play(a, 0.18)
	_anim.speed_scale = h


func soyle(metin: String, sure := 2.8) -> void:
	_balon.text = metin
	_balon.visible = true
	_balon_sure = sure


## Başın üstünde kısa bir duygu balonu.
func duygu(ad_: String, sure := 2.2) -> void:
	if _duygu == null:
		_duygu = Sprite3D.new()
		_duygu.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_duygu.pixel_size = 0.011
		_duygu.no_depth_test = true
		_duygu.position.y = 2.45 * boy
		add_child(_duygu)
	_duygu.texture = load("res://assets/2d/duygu/emote_%s.png" % ad_)
	_duygu.visible = true
	_duygu.scale = Vector3.ONE * 0.2
	if _duygu_tw:
		_duygu_tw.kill()
	_duygu_tw = _duygu.create_tween()
	_duygu_tw.tween_property(_duygu, "scale", Vector3.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_duygu_tw.tween_interval(sure)
	_duygu_tw.tween_callback(_duygu.hide)


func son_soz() -> String:
	return _balon.text if _balon.visible else ""


func git(p: Vector3, h := -1.0) -> void:
	hedef_nokta = p
	if h > 0.0:
		hiz = h
	_yol = yol_bul(p)
	_yi = 0


func yol_bul(p: Vector3) -> PackedVector3Array:
	return market.yol(global_position, p)


func dur() -> void:
	_yol = PackedVector3Array()
	_yi = 0


func vardi() -> bool:
	return _yi >= _yol.size()


func don(p: Vector3, dt: float, h := 9.0) -> void:
	var d := p - global_position
	d.y = 0
	if d.length() > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), minf(dt * h, 1.0))


func ileri() -> Vector3:
	return Vector3(sin(rotation.y), 0, cos(rotation.y))


func _physics_process(dt: float) -> void:
	if _balon_sure > 0.0:
		_balon_sure -= dt
		_balon.visible = _balon_sure > 0.0
	if kayma > 0.0:
		kayma -= dt
		_govde.rotation.x = -PI * 0.45 * minf(kayma, 1.0)
		if kayma <= 0.0:
			_govde.rotation.x = 0.0
		return
	if _bekle > 0.0:
		_bekle -= dt
		dusun(dt)
		return
	if not vardi():
		var h := _yol[_yi]
		var d := h - global_position
		d.y = 0
		var adim := hiz * dt
		if d.length() <= maxf(adim, 0.12):
			_yi += 1
		else:
			global_position += d.normalized() * adim
			don(h, dt)
		oyna("sprint" if hiz > 3.2 else "walk", clampf(hiz / (4.5 if hiz > 3.2 else 1.7), 0.7, 1.6))
		_kaygan_mi()
	elif _son_anim in ["walk", "sprint"]:
		oyna("idle")
	dusun(dt)


func _kaygan_mi() -> void:
	if Engine.get_physics_frames() % 6 != get_instance_id() % 6:
		return
	for l in Efekt.lekeler:
		if is_instance_valid(l) and (l as Leke).kaygan and l.global_position.distance_to(global_position) < 0.55:
			if hiz > 3.0 or not market.esyalar["levha"].get_meta("yerinde", true) and l.global_position.distance_to(Vector3(6.9, 0, -3.7)) < 1.5:
				kay()
				return


func kay() -> void:
	if kayma > 0.0:
		return
	kayma = 1.8
	duygu("stars")
	soyle(["Hoooop!", "Ayağım kaydı!", "Kim koydu bunu buraya!"].pick_random())
	Ses.cal("kayma", global_position)


func dusun(_dt: float) -> void:
	pass


## Yalnızca önünü görür. Rafın arkasını göremez.
func gorur_mu(p: Vector3, carpan: float) -> bool:
	if not gorus or kayma > 0.0:
		return false
	var d := p - global_position
	d.y = 0
	var u := d.length()
	if u > gorus_menzili * carpan:
		return false
	if u > 0.9 and ileri().dot(d / u) < cos(deg_to_rad(float(Veri.denge["gorus_acisi"]))):
		return false
	var goz := global_position + Vector3.UP * 1.55 * boy
	var bas := p + Vector3.UP * (0.85 if Suc.ege and Suc.ege.get("egik") else 1.45)
	var q := PhysicsRayQueryParameters3D.create(goz, bas, 1)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func suca_tepki(_id: String, konum: Vector3) -> void:
	don(konum, 1.0)
	duygu(["exclamation", "anger", "faceAngry"].pick_random())
	if _balon_sure < 0.6:
		soyle(Veri.soz("gordum"))


## Yapay zekâya anlatılan kişilik. Alt sınıflar değiştirir.
func kimlik() -> String:
	return "%s, MyPiGross marketinde %s." % [ad, {"musteri": "alışveriş yapan bir müşteri", "guvenlik": "çok ciddi ama kolay kandırılan güvenlik görevlisi", "kasiyer": "mola saatini sayan kasiyer",
		"mudur": "her şeyi tabelayla çözmeye çalışan müdür", "gorevli": "düşen ürünleri toplamaktan bıkmış reyon görevlisi"}.get(tur, "sıradan biri")]


## Konuşunca yapabilecekleri: ad -> açıklama. Oyun bunların dışındakini uygulamaz.
func eylemler() -> Dictionary:
	return {"yok": "yalnızca konuş", "affet": "gönlün oldu, şüphelenmeyi bırak", "supheli": "kızdın, ondan şüphelen", "sir": "kulağına işe yarar bir sır söyle"}


func yazi() -> String:
	return "E: Konuş  ·  Z: Şerefsizlik%s  ·  " % ("  ·  Y: Yazış" if Surum.pc() else "") + ad


func kullan(_kim: Node3D) -> void:
	don(_kim.global_position, 1.0)
	soyle(Veri.soz("selam_iyi" if Durum.itibar >= 20 else ("selam_kotu" if Durum.itibar <= -20 else "selam_orta")))
	Ses.cal("select_002", global_position, -8.0)
