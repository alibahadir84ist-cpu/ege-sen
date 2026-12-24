extends Node
## Sabit noktalardan ekran görüntüsü alır.
## godot --path . res://testler/ekran.tscn -- --pencere --hemen klasor=/tmp/x noktalar=giris,meyve

const NOKTA := {
	"giris": [Vector3(12, 1.7, 16.5), Vector3(3, 1.3, 2)],
	"meyve": [Vector3(-11.6, 1.7, 5.6), Vector3(-15, 0.9, 1)],
	"firin": [Vector3(0.2, 1.6, 5.4), Vector3(-3, 0.95, 1.4)],
	"dondurulmus": [Vector3(-0.2, 1.6, -4.4), Vector3(-3.0, 0.9, -9)],
	"kasalar": [Vector3(5.5, 2.2, 5.6), Vector3(-5, 0.9, 11.5)],
	"kafe": [Vector3(-11.8, 1.9, 6.4), Vector3(-19, 0.7, 13.5)],
	"genel": [Vector3(20.4, 3.4, 8.6), Vector3(-4, 0.4, 1)],
	"sag": [Vector3(15.5, 1.8, 5.4), Vector3(21.5, 1.0, -4)],
	"sol": [Vector3(-16.8, 1.8, 6.4), Vector3(-21.5, 1.0, -7)],
	"depo": [Vector3(-12.6, 1.7, -14.6), Vector3(-20, 0.7, -16.6)],
	"mudur": [Vector3(4.4, 1.8, -12.8), Vector3(0, 1.0, -16)],
	"danisma": [Vector3(16.6, 1.7, 6.6), Vector3(18.8, 0.8, 11)],
	"disari": [Vector3(4, 2.4, 24.5), Vector3(6, 2.2, 14)],
	"raf": [Vector3(4.9, 1.5, 1.2), Vector3(3.2, 0.95, 0.8)],
}


func _ready() -> void:
	var klasor := "user://"
	var ist: Array = NOKTA.keys()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("klasor="):
			klasor = a.trim_prefix("klasor=")
		elif a.begins_with("noktalar="):
			ist = Array(a.trim_prefix("noktalar=").split(","))
	var o: Oyun = load("res://sahneler/oyun.tscn").instantiate()
	add_child(o)
	for i in 90:
		await get_tree().physics_frame
	o.hud.visible = OS.get_cmdline_user_args().has("--hud")
	var k := Camera3D.new()
	k.fov = 70
	add_child(k)
	k.make_current()
	for n: String in ist:
		k.look_at_from_position(NOKTA[n][0], NOKTA[n][1])
		k.reset_physics_interpolation()
		for i in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(klasor.path_join(n + ".png"))
		print("kaydedildi ", n)
	get_tree().quit()
