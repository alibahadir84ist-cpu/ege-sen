class_name Kedi
extends Node3D
## Market kedisi. Dolaşır, sevilir, balığa çağrılır.

var tur := "kedi"
var ad := "Market kedisi"
var market: Market
var sure := 3.0
var baliga := 0.0
var _yol := PackedVector3Array()
var _yi := 0
var _anim: AnimationPlayer
var _govde_alani: StaticBody3D


func _ready() -> void:
	var g: Node3D = (load("res://assets/kenney/cube-pets/animal-cat.glb") as PackedScene).instantiate()
	g.scale = Vector3.ONE * 0.3
	add_child(g)
	_anim = g.find_children("*", "AnimationPlayer", true, false)[0]
	for a in ["walk", "run"]:
		_anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	_govde_alani = KediGovde.new()
	add_child(_govde_alani)


func git(p: Vector3) -> void:
	_yol = market.yol(global_position, p)
	_yi = 0
	_anim.play("walk")


func _physics_process(dt: float) -> void:
	sure -= dt
	baliga = maxf(baliga - dt, 0.0)
	if _yi < _yol.size():
		var d := _yol[_yi] - global_position
		d.y = 0
		var h := (3.4 if baliga > 0.0 else 0.9) * dt
		if d.length() < maxf(h, 0.1):
			_yi += 1
		else:
			global_position += d.normalized() * h
			rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), dt * 8.0)
	elif _anim.current_animation == "walk":
		_anim.play("static")
	if sure <= 0.0:
		sure = randf_range(5, 11)
		if baliga > 0.0:
			var u: Urun = market.urunler["levrek"]
			if global_position.distance_to(u.ev.origin) < 2.6 and u.hal == Urun.Hal.RAFTA:
				market.bolme_supur("levrek")
				u.kaybol()
				Efekt.yazi(global_position + Vector3.UP, "HART HART!", Color("ffd23f"))
				Ses.cal("kedi_miyav", global_position, 3.0)
		else:
			git(Vector3(randf_range(-16, 16), 0, randf_range(-4, 7)))


func baliga_cagir() -> void:
	baliga = 14.0
	sure = 5.0
	git(market.urun_onu("levrek", 1.1))
