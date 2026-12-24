class_name Ege
extends CharacterBody3D
## Ege Şen: yürüme, bakma, inceleme, taşıma ve kamera.

signal hedef_degisti(yazi: String)

var kafa: Node3D
var kamera: Camera3D
var kol: SpringArm3D
var ucuncu := false
var egik := false
var enerji := 1.0
var kilitli := false            ## menü açık
var hedef: Node = null
var hedef_konum := Vector3.ZERO
var hedef_normal := Vector3.UP
var incelenen: Urun = null
var tasinan: Urun = null
var bakma := 0.0
var fare := 0.0022
var dolapta: Etkilesimli = null
var baygin := 0.0
var elde: MeshInstance3D
var _govde: Node3D
var _anim: AnimationPlayer
var _son := ""
var _adim := 0.0
var _emote := 0.0
var _yaw := 0.0
var _pitch := 0.0
var _sekil: CollisionShape3D
var _kosuyor := false
var _dondurme := Vector2.ZERO
var _yakin := 0.62
var kayma := 0.0
var _kayma_yon := Vector3.ZERO
var binek: Node3D = null         ## altındaki scooter
var _binek_esya: Etkilesimli = null
var oldu := false


func _ready() -> void:
	add_to_group("yuruyen")
	add_to_group("ege")
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 0.3
	fare = float(Veri.denge["fare_hizi"])
	_sekil = CollisionShape3D.new()
	var c := CapsuleShape3D.new()
	c.radius = 0.45
	c.height = 1.75
	_sekil.shape = c
	_sekil.position.y = 0.875
	add_child(_sekil)
	_govde = (load("res://assets/ege-sen/ege-sen.glb") as PackedScene).instantiate()
	_govde.scale = Vector3.ONE * 2.4
	_govde.rotation.y = PI
	add_child(_govde)
	_anim = _govde.find_children("*", "AnimationPlayer", true, false)[0]
	for a in ["idle", "walk", "sprint", "holding-both", "crouch"]:
		_anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	kafa = Node3D.new()
	kafa.position.y = 1.56
	add_child(kafa)
	kol = SpringArm3D.new()
	kol.spring_length = 0.0
	kol.collision_mask = 1
	kol.margin = 0.15
	kafa.add_child(kol)
	kamera = Camera3D.new()
	kamera.fov = 72
	kamera.near = 0.05
	kamera.far = 420 if Surum.pc() else 160
	kol.add_child(kamera)
	kamera.current = true
	elde = MeshInstance3D.new()
	elde.visible = false
	elde.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kamera.add_child(elde)
	_gorunum()
	Suc.ege = self


func bak(yaw: float, pitch: float) -> void:
	_yaw = yaw
	_pitch = clampf(pitch, -1.35, 1.35)
	rotation.y = _yaw
	kafa.rotation.x = _pitch


## Fare ya da parmak hareketi: incelerken ürünü, yoksa bakışı çevirir.
func bakis(r: Vector2) -> void:
	if kilitli or baygin > 0.0:
		return
	if incelenen:
		_dondurme += r * 4.5
	else:
		bak(_yaw - r.x, _pitch - r.y)


## Alt raftaki bir ürüne ayakta bakılıyor, eğilmek gerek.
func alt_raf_bekliyor() -> bool:
	return is_instance_valid(hedef) and hedef is Urun and alt_raf(hedef) and not egik


func yon() -> Vector3:
	return -kamera.global_basis.z


func onu() -> Vector3:
	return -global_basis.z


func _gorunum() -> void:
	kol.spring_length = 3.1 if ucuncu else 0.0
	kol.position = Vector3(0.55, 0.35, 0) if ucuncu else Vector3.ZERO
	for m in _govde.find_children("*", "MeshInstance3D", true, false):
		(m as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ucuncu else GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY


func kamera_degis() -> void:
	ucuncu = not ucuncu
	_gorunum()


func _unhandled_input(e: InputEvent) -> void:
	if kilitli or baygin > 0.0:
		return
	if e is InputEventMouseMotion and (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or e.has_meta("test")):
		bakis((e as InputEventMouseMotion).relative * fare)
	elif e is InputEventMouseButton and e.pressed and incelenen:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			_yakin = maxf(_yakin - 0.05, 0.36)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_yakin = minf(_yakin + 0.05, 0.9)


func _physics_process(dt: float) -> void:
	if oldu:
		return
	if baygin > 0.0:
		baygin -= dt
		_govde.rotation.x = -PI * 0.48
		_govde.position.y = 0.25
		if baygin <= 0.0:
			_govde.rotation.x = 0.0
			_govde.position.y = 0.0
		return
	if dolapta:
		return
	_hareket(dt)
	_hedef_bul()
	_incele(dt)
	if tasinan:
		elde.position = elde.position.lerp(Vector3(0.32, -0.3, -0.62), dt * 10.0)


func _hareket(dt: float) -> void:
	var d := Vector2.ZERO
	var serbest := not kilitli and incelenen == null
	if serbest:
		d = Input.get_vector("sol", "sag", "ileri", "geri")
	egik = serbest and Input.is_action_pressed("egil") or egik and _tavan_var()
	var dn := Veri.denge
	_kosuyor = serbest and Input.is_action_pressed("kos") and d.y < 0.2 and d.length() > 0.1 and enerji > 0.02 and not egik
	enerji = clampf(enerji + (-dt / float(dn["enerji_suresi"]) if _kosuyor else dt / 7.0), 0.0, 1.0)
	if enerji <= 0.02:
		enerji = 0.0
	var h := float(dn["egilme_hizi"]) if egik else (float(dn["kosma"]) if _kosuyor else float(dn["yurume"]))
	if binek:
		h = float(dn["scooter_hizi"])
	if _kosuyor and binek == null:
		h *= 1.0 - 0.22 * Durum.cep_dolu_yer() / float(dn["cep_yeri"])
	var v := (global_basis * Vector3(d.x, 0, d.y)).normalized() * h if d.length() > 0.05 else Vector3.ZERO
	if kayma > 0.0:
		kayma -= dt
		v = _kayma_yon * 5.0
	var tut := 3.2 if binek else 12.0
	velocity.x = lerpf(velocity.x, v.x, minf(dt * tut, 1.0))
	velocity.z = lerpf(velocity.z, v.z, minf(dt * tut, 1.0))
	if is_on_floor():
		if serbest and Input.is_action_just_pressed("zipla") and not egik:
			velocity.y = float(dn["ziplama"])
	else:
		velocity.y -= 12.5 * dt
	move_and_slide()
	var c := _sekil.shape as CapsuleShape3D
	c.height = move_toward(c.height, 1.15 if egik else 1.75, dt * 4.0)
	_sekil.position.y = c.height * 0.5
	kafa.position.y = move_toward(kafa.position.y, 0.95 if egik else 1.56, dt * 4.0)
	_canlandir(dt)
	if _kosuyor and kayma <= 0.0:
		for l in Efekt.lekeler:
			if is_instance_valid(l) and (l as Leke).kaygan and l.global_position.distance_to(global_position) < 0.6:
				kayma = 0.6
				_kayma_yon = Vector3(velocity.x, 0, velocity.z).normalized()
				Ses.cal("kayma", global_position)
				break


func _tavan_var() -> bool:
	return test_move(global_transform, Vector3.UP * 0.55) and (_sekil.shape as CapsuleShape3D).height < 1.7


func _canlandir(dt: float) -> void:
	_emote -= dt
	var h := Vector2(velocity.x, velocity.z).length()
	var a := "idle"
	if not is_on_floor():
		a = "jump"
	elif egik:
		a = "crouch"
	elif h > 4.2:
		a = "sprint"
	elif h > 0.4:
		a = "walk"
	elif tasinan or incelenen:
		a = "holding-both"
	if _emote > 0.0 and h < 0.4:
		return
	if binek:
		a = "holding-both"
	if a != _son:
		_son = a
		_anim.play(a, 0.15)
	_anim.speed_scale = clampf(h / (6.0 if a == "sprint" else 3.0), 0.8, 1.6) if a in ["sprint", "walk"] else 1.0
	if h > 0.6 and is_on_floor() and binek == null:
		_adim += h * dt
		if _adim > (2.3 if h > 4.2 else 1.6):
			_adim = 0.0
			if not egik:
				Ses.cal("footstep0%d" % randi_range(0, 9), global_position, -14.0)


func hareket_yap(a: String, sn := 1.6) -> void:
	_emote = sn
	_son = a
	_anim.play(a, 0.1)
	_anim.speed_scale = 1.0


func _hedef_bul() -> void:
	var b := kafa.global_position
	var y := yon()
	var menzil := 2.7
	var bas := b
	if ucuncu:
		bas = kamera.global_position
		menzil += bas.distance_to(b)
	var q := PhysicsRayQueryParameters3D.create(bas, bas + y * menzil, 1 | 4 | 8, [get_rid()])
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	var h: Node = null
	hedef_konum = bas + y * menzil
	hedef_normal = -y
	if not r.is_empty():
		hedef_konum = r["position"]
		hedef_normal = r["normal"]
		if "tur" in r["collider"]:
			h = r["collider"]
	if h == null:
		h = _yakin_urun(hedef_konum)
	if not is_instance_valid(hedef) or h != hedef:
		if is_instance_valid(hedef) and hedef is Urun:
			(hedef as Urun).gorsel.material_overlay = null
		hedef = h
		if hedef is Urun:
			(hedef as Urun).overlay(Color(1, 0.95, 0.6, 0.32))
	hedef_degisti.emit(hedef_yazisi())


## Rafa bakınca oradaki gerçek ürünü kolay seçtirir.
func _yakin_urun(p: Vector3) -> Urun:
	var m := get_tree().get_first_node_in_group("market") as Market
	if m == null or p.y > 2.1:
		return null
	var u := m.en_yakin_urun(p, 0.62)
	return u if u and absf(u.global_position.y - p.y) < 0.42 else null


func hedef_yazisi() -> String:
	if incelenen or not is_instance_valid(hedef):
		return ""
	if hedef is Urun:
		var u := hedef as Urun
		if not u.alinabilir():
			return ""
		if alt_raf(u) and not egik:
			return "Ctrl: Eğil  ·  " + str(u.bilgi["ad"])
	return str(hedef.call("yazi")) if hedef.has_method("yazi") else ""


func alt_raf(u: Urun) -> bool:
	return u.hal == Urun.Hal.RAFTA and int(u.sutun.get("kat", 1)) == 0


func ulasir(u: Urun) -> bool:
	return u.alinabilir() and (egik or not alt_raf(u))


func incelemeye_al(u: Urun) -> void:
	if tasinan:
		return
	incelenen = u
	bakma = 0.0
	_dondurme = Vector2.ZERO
	_yakin = 0.62
	u.hal = Urun.Hal.ELDE
	u.visible = false
	u.freeze = true
	u.collision_layer = 0
	u._donus_kimligi += 1
	_elde_goster(u)
	Ses.cal("cloth1", null, -8.0)


func _elde_goster(u: Urun) -> void:
	elde.mesh = u.gorsel.mesh
	var k := elde.mesh.get_aabb()
	elde.scale = Vector3.ONE * (0.26 / k.get_longest_axis_size())
	elde.position = Vector3(0, -0.5, -0.6)
	elde.rotation = Vector3.ZERO
	elde.visible = true


func _incele(dt: float) -> void:
	if incelenen == null:
		return
	var orta := elde.mesh.get_aabb().get_center() * elde.scale.x
	elde.basis = (Basis(Vector3.RIGHT, _dondurme.y) * Basis(Vector3.UP, _dondurme.x)).scaled(elde.scale)
	elde.position = elde.position.lerp(Vector3(0, 0.02, -_yakin) - elde.basis.orthonormalized() * orta, minf(dt * 12.0, 1.0))
	bakma += dt
	if bakma >= float(Veri.denge["bakma_suresi"]) and Durum.bakildi(incelenen.id):
		Ses.cal("confirmation_001", null, -6.0)
		incelenen.bakildi_isareti()


func incelemeyi_birak() -> void:
	if incelenen == null:
		return
	var u := incelenen
	incelenen = null
	elde.visible = false
	var a := u.isirik
	var b := u.acik
	var c := u.ezik
	var s := u.gorsel.scale
	u.rafa_don()
	u.isirik = a
	u.acik = b
	u.ezik = c
	u.gorsel.scale = s
	Ses.cal("drop_001", u.global_position, -8.0)


## İncelenen ürünü elden çıkarır, rafa koymaz (cebe girdi, yendi, atıldı).
func elden_cikar() -> Urun:
	var u := incelenen if incelenen else tasinan
	incelenen = null
	tasinan = null
	elde.visible = false
	return u


func eline_al() -> void:
	if incelenen:
		tasinan = incelenen
		incelenen = null
		elde.basis = Basis(Vector3.UP, 0.5).scaled(elde.scale * 0.95)


func birakma_yeri() -> Vector3:
	return hedef_konum + hedef_normal * 0.12


func firlat() -> void:
	var u := elden_cikar()
	if u == null:
		return
	hareket_yap("attack-melee-right", 0.5)
	u.birak(kafa.global_position + yon() * 0.75, yon() * 11.0 + Vector3.UP * 1.6, true)
	Ses.cal("cloth3", global_position)
	Suc.isle("firlat", global_position)


func dolaba_gir(d: Etkilesimli) -> void:
	dolapta = d
	Suc.saklaniyor = true
	visible = false
	kamera_yer(true)
	Ses.cal("doorClose_1", global_position)


func dolaptan_cik() -> void:
	if dolapta == null:
		return
	dolapta = null
	Suc.saklaniyor = false
	visible = true
	kamera_yer(false)
	Ses.cal("doorOpen_1", global_position)


func kamera_yer(icerde: bool) -> void:
	kol.top_level = icerde
	if icerde:
		var o := dolapta.global_basis.z
		if absf(dolapta.global_position.x) > 20.9:
			o = Vector3(-signf(dolapta.global_position.x), 0, 0)
		kol.global_position = dolapta.global_position + o * 0.75 + Vector3.UP * 1.5
		kol.look_at(kol.global_position + o)
		kol.spring_length = 0.0
	else:
		kol.rotation = Vector3.ZERO
		_gorunum()


func bin(e: Etkilesimli) -> void:
	if binek:
		return
	_binek_esya = e
	e.visible = false
	e.collision_layer = 0
	binek = MahalleKurucu.scooter_gorsel(self)


func in_() -> void:
	if binek == null:
		return
	binek.queue_free()
	binek = null
	if is_instance_valid(_binek_esya):
		_binek_esya.global_position = Vector3(global_position.x, global_position.y, global_position.z) + onu() * 0.9
		_binek_esya.reset_physics_interpolation()
		_binek_esya.visible = true
		_binek_esya.collision_layer = 4
	_binek_esya = null


## Doom'un ışını: çizgi film usulü küle döner.
func kul_ol() -> void:
	oldu = true
	in_()
	incelemeyi_birak()
	elden_cikar()
	velocity = Vector3.ZERO
	_govde.visible = false
	Efekt.parca(global_position + Vector3.UP, Color("2b2e33"), 90, 2.6, 0.07, 1.8, -5.0)
	Efekt.parca(global_position + Vector3.UP, Color("6dff9a"), 40, 5.0, 0.05, 0.9, -2.0)
	Efekt.leke(global_position, Color("2b2e33"), 1.1)
	var t := kafa.create_tween()
	t.tween_property(kafa, "position:y", 0.22, 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


func diril() -> void:
	oldu = false
	_govde.visible = true
	kafa.position.y = 1.56


func bayil() -> void:
	baygin = 4.0
	incelemeyi_birak()
	Ses.cal("drop_004", global_position, 6.0)


func yakalan() -> void:
	incelemeyi_birak()
	get_tree().call_group("oyun", "ege_yakalandi")


func isinlan(p: Vector3, yaw := 0.0) -> void:
	global_position = p
	velocity = Vector3.ZERO
	bak(yaw, 0.0)
	reset_physics_interpolation()
