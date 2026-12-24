class_name Tabela
extends StaticBody3D
## Tavandan sarkan reyon tabelası. İsabet alınca bir zincirinden sallanır.

var reyon := ""
var dustu := false
var tur := "tabela"
var _yazilar: Array[Label3D] = []
var _barlar: Array[MeshInstance3D] = []


func kur(ad: String, renk: Color) -> void:
	reyon = ad
	collision_layer = 1
	collision_mask = 0
	var y := Yapici.new()
	y.kutu(Vector3(3.3, 0.85, 0.08), Vector3.ZERO, Yapici.mat(renk, 0.45, 0.35))
	y.kutu(Vector3(3.4, 0.06, 0.1), Vector3(0, 0.44, 0), Yapici.mat("ffffff"))
	for s: float in [-1, 1]:
		y.kutu(Vector3(0.025, 1.25, 0.025), Vector3(s * 1.4, 1.05, 0), Yapici.mat("8a93a3", 0.4))
	y.bitir(self, false)
	for s: float in [1, -1]:
		_yazilar.append(Yapici.etiket(self, ad, Vector3(0, 0.12, 0.045 * s), Vector3(0, 0 if s > 0 else 180, 0), 96, Color.WHITE, clampf(0.06 / (ad.length() + 5), 0.0022, 0.0042)))
		_yazilar[-1].font = Yazi.baslik()
		var arka := MeshInstance3D.new()
		var am := BoxMesh.new()
		am.size = Vector3(2.8, 0.13, 0.01)
		am.material = Yapici.mat(renk.darkened(0.5))
		arka.mesh = am
		arka.position = Vector3(0, -0.27, 0.044 * s)
		add_child(arka)
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(2.76, 0.09, 0.012)
		bm.material = Yapici.mat("fff3b0", 0.5, 1.4)
		b.mesh = bm
		b.position = Vector3(0, -0.27, 0.05 * s)
		add_child(b)
		_barlar.append(b)
	var c := CollisionShape3D.new()
	var k := BoxShape3D.new()
	k.size = Vector3(3.3, 0.85, 0.2)
	c.shape = k
	add_child(c)
	yenile()


func yenile() -> void:
	var o := Durum.reyon_bakilan(reyon) / 10.0
	for b in _barlar:
		b.scale.x = maxf(o, 0.001)
		b.visible = o > 0.0
	for y in _yazilar:
		y.text = "%s  %d/10" % [reyon, roundi(o * 10)]


func vuruldu(_kim: Node) -> void:
	if dustu:
		return
	dustu = true
	Ses.cal("metalPot2", global_position, 4.0)
	Suc.isle("tabela", global_position)
	var t := create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "rotation:z", deg_to_rad(38), 0.9)
	t.parallel().tween_property(self, "position:y", position.y - 0.55, 0.9)
