class_name MahalleKisi
extends Kisi
## Marketin dışında yaşayan herkesin ortak kısmı: mahallenin yollarını kullanır, dağda zemini takip eder.

var mh: Mahalle
var kaldir := 0.0            ## taht gibi bir şeyin üstünde oturunca


static func yerlestir(k: MahalleKisi, m: Mahalle, model: String, isim: String, konum: Vector3, olcek := 1.0) -> void:
	k.mh = m
	Kisi.dokunun(k, m.market, model, isim, konum, olcek)
	for g in k._govde.find_children("*", "GeometryInstance3D", true, false):
		(g as GeometryInstance3D).visibility_range_end = 95.0


func yol_bul(p: Vector3) -> PackedVector3Array:
	global_position.y = Mahalle.zemin(global_position)   # oturuyorsa kalksın
	return mh.yol(global_position, p)


func _physics_process(dt: float) -> void:
	super(dt)
	if global_position.z > 106.0:
		global_position.y = Mahalle.zemin(global_position) + kaldir


## Renkli kumaş ya da metal gibi görünsün diye gövde parçalarını boyar.
func boya(parcalar: Dictionary) -> void:
	for m in _govde.find_children("*", "MeshInstance3D", true, false):
		for p: String in parcalar:
			if str(m.name).to_lower().contains(p):
				(m as MeshInstance3D).material_override = parcalar[p]


## Kemiğe takılan parça: animasyonla birlikte oynar. Kemikler: head, torso, arm-left, arm-right, leg-left, leg-right.
func tak(kemik: String, y: Yapici, golge := true) -> Node3D:
	var b := BoneAttachment3D.new()
	(_govde.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D).add_child(b)
	b.bone_name = kemik
	if y:
		var m := y.bitir(b, golge)
		m.visibility_range_end = 95.0
	return b


func ege_gorunur() -> bool:
	return Suc.ege != null and not Suc.saklaniyor and gorur_mu(Suc.ege.global_position, Suc.menzil_carpani())
