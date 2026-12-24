extends Node
## Bütün tuşlar burada tanımlanır.

const LISTE := {
	"ileri": [KEY_W, KEY_UP], "geri": [KEY_S, KEY_DOWN], "sol": [KEY_A, KEY_LEFT], "sag": [KEY_D, KEY_RIGHT],
	"kos": [KEY_SHIFT], "zipla": [KEY_SPACE], "egil": [KEY_CTRL],
	"kullan": [KEY_E], "satin_al": [KEY_F], "cebe": [KEY_G], "etiket_sok": [KEY_T], "ye": [KEY_R],
	"dagit": [KEY_X], "boya": [KEY_B], "etiket": [KEY_C], "islik": [KEY_Q], "ipucu": [KEY_H],
	"seref_menu": [KEY_Z], "seref_defter": [KEY_J], "defter": [KEY_TAB], "liste": [KEY_L], "kamera": [KEY_V],
	"yazis": [KEY_Y], "harita": [KEY_M],
	"duraklat": [KEY_ESCAPE], "konsol": [KEY_F1],
}


func _enter_tree() -> void:
	for ad: String in LISTE:
		if InputMap.has_action(ad):
			continue
		InputMap.add_action(ad)
		for k: Key in LISTE[ad]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(ad, e)
	for i in range(1, 10):
		var e := InputEventKey.new()
		e.physical_keycode = (KEY_0 + i) as Key
		InputMap.add_action("sayi_%d" % i)
		InputMap.action_add_event("sayi_%d" % i, e)
	InputMap.add_action("firlat")
	var f := InputEventMouseButton.new()
	f.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("firlat", f)
