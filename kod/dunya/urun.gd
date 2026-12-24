class_name Urun
extends RigidBody3D
## Raftaki, bakılabilen gerçek ürün. Düşse, kırılsa ya da çalınsa da rafa geri döner.

enum Hal { RAFTA, ELDE, YERDE, YOK }

const KIRILAN := ["bal", "fistik_ezmesi", "vis", "zeytinyagi", "limonata", "visneli_gazoz", "karpuz", "yumurta", "tabak", "ahsap_kupa",
	"meyve_kokteyli", "hardal", "ketcap", "sut", "soya_sosu", "cay", "filtre_kahve", "kup_dondurma"]
const YENMEZ := ["Mutfak", "Temizlik ve Oyuncak"]

var id := ""
var bilgi := {}
var ev := Transform3D.IDENTITY
var hal := Hal.RAFTA
var gorsel: MeshInstance3D
var etiket_yazi: Label3D
var tik: Label3D
var isirik := false
var ezik := false
var acik := false
var tur := "urun"
var firlatildi := false
var yanlis_yerde := 0.0
var sutun := {}
var _donus_kimligi := 0


func kur(urun_id: String) -> void:
	id = urun_id
	bilgi = Veri.urun(id)
	name = "Urun_" + id
	freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	freeze = true
	collision_layer = 4
	collision_mask = 1
	mass = 0.7
	continuous_cd = true
	contact_monitor = true
	max_contacts_reported = 3
	body_entered.connect(_carpti)
	gorsel = MeshInstance3D.new()
	gorsel.mesh = Veri.urun_mesh(id)
	gorsel.scale = Vector3.ONE * 1.12
	add_child(gorsel)
	var kutu := gorsel.mesh.get_aabb()
	var s := CollisionShape3D.new()
	var k := BoxShape3D.new()
	k.size = (kutu.size * 1.12).max(Vector3.ONE * 0.22)
	s.shape = k
	s.position.y = k.size.y * 0.5
	add_child(s)


func yazi() -> String:
	if hal == Hal.YERDE:
		return "E: Rafına koy  ·  " + str(bilgi["ad"])
	return "E: İncele  ·  %s  %s" % [bilgi["ad"], Veri.tl(Durum.fiyat(id))]


func yenir() -> bool:
	return not str(bilgi["reyon"]) in YENMEZ


func kirilir() -> bool:
	return id in KIRILAN


func alinabilir() -> bool:
	return hal == Hal.RAFTA or hal == Hal.YERDE


func bakildi_isareti() -> void:
	if tik:
		tik.visible = Durum.bakilan.has(id)


## Rafa, ilk yerine ve ilk haline döner.
func rafa_don() -> void:
	_donus_kimligi += 1
	hal = Hal.RAFTA
	freeze = true
	firlatildi = false
	yanlis_yerde = 0.0
	visible = true
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	collision_layer = 4
	global_transform = ev
	reset_physics_interpolation()
	isirik = false
	acik = false
	ezik = false
	gorsel.scale = Vector3.ONE * 1.12
	gorsel.position = Vector3.ZERO
	gorsel.material_overlay = null


## Ürün ortadan kalkar ve süre sonunda rafta yeniden çıkar. Bar hiçbir zaman kilitlenmez.
func kaybol(sure := -1.0) -> void:
	hal = Hal.YOK
	visible = false
	freeze = true
	collision_layer = 0
	_sonra_don(sure if sure >= 0.0 else float(Veri.denge["yeniden_cikma"]))


func _sonra_don(sure: float) -> void:
	_donus_kimligi += 1
	var k := _donus_kimligi
	var t := create_tween()
	t.tween_interval(sure)
	t.tween_callback(func() -> void:
		if k == _donus_kimligi:
			rafa_don())


func birak(konum: Vector3, hiz: Vector3, firlatma := false) -> void:
	hal = Hal.YERDE
	visible = true
	collision_layer = 4
	global_position = konum
	reset_physics_interpolation()
	freeze = false
	linear_velocity = hiz
	angular_velocity = Vector3(randf_range(-7, 7), randf_range(-7, 7), randf_range(-7, 7)) if firlatma else Vector3.ZERO
	firlatildi = firlatma
	_sonra_don(float(Veri.denge["yeniden_cikma"]) + 4.0)


func dusur(itme: Vector3) -> void:
	if hal == Hal.RAFTA:
		birak(global_position, itme)


func _carpti(diger: Node) -> void:
	if not firlatildi or linear_velocity.length() < 1.5 and hal != Hal.YERDE:
		return
	firlatildi = false
	if diger.has_method("vuruldu"):
		diger.call("vuruldu", self)
	if kirilir():
		kir.call_deferred()
	else:
		Ses.cal("drop_002", global_position)


func kir() -> void:
	if hal == Hal.YOK:
		return
	var renk := renk_tahmini()
	Ses.cal("glass_00%d" % randi_range(1, 6), global_position, 3.0)
	Efekt.parca(global_position + Vector3.UP * 0.1, renk, 22, 3.5, 0.06)
	Efekt.leke(global_position, renk, 1.0, true)
	Durum.zarar_ekle(int(bilgi["fiyat_kurus"]))
	Olay.gurultu.emit(global_position, 9.0)
	kaybol()


func renk_tahmini() -> Color:
	return {"karpuz": Color("e8413c"), "bal": Color("e39a1c"), "sut": Color("f5f7ff"), "ketcap": Color("d62f22"), "hardal": Color("e8b21c"),
		"zeytinyagi": Color("a9a02a"), "yumurta": Color("ffd23f"), "soya_sosu": Color("3a2016"), "cay": Color("a4521c"),
		"filtre_kahve": Color("4a2c18"), "limonata": Color("ffe36b"), "visneli_gazoz": Color("a01830")}.get(id, Color("c9b18a"))


func overlay(renk: Color) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = renk
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gorsel.material_overlay = m


func _physics_process(dt: float) -> void:
	if hal == Hal.YERDE and global_position.y < -2.0:
		rafa_don()
	if yanlis_yerde > 0.0 and hal == Hal.YERDE and str(bilgi["reyon"]) == "Dondurulmuş":
		yanlis_yerde -= dt
		var o := clampf(yanlis_yerde / 6.0, 0.05, 1.0)
		gorsel.scale = Vector3(1.12 + (1.0 - o) * 0.7, 1.12 * o, 1.12 + (1.0 - o) * 0.7)
		if yanlis_yerde <= 0.0:
			Suc.isle("erit", global_position)
			Efekt.leke(global_position, Color("f3c6e8"), 1.2, true)
			Ses.cal("su_akma", global_position, -4.0)
			kaybol()
