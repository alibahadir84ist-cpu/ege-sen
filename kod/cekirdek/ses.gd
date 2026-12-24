extends Node
## Ses ve müzik. Ses dosyası adıyla çalınır: Ses.cal("kasa_bip")

const MUZIKLER := ["market_1", "market_2", "market_3"]
var _havuz: Array[AudioStreamPlayer] = []
var _havuz3: Array[AudioStreamPlayer3D] = []
var _muzik: AudioStreamPlayer
var _onbellek := {}
var son_calinan := ""
var _i := 0
var _k := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for ad in ["Muzik", "Efekt"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, ad)
	for i in 10:
		var p := AudioStreamPlayer.new()
		p.bus = "Efekt"
		add_child(p)
		_havuz.append(p)
	for i in 16:
		var p := AudioStreamPlayer3D.new()
		p.bus = "Efekt"
		p.unit_size = 5.0
		p.max_distance = 32.0
		add_child(p)
		_havuz3.append(p)
	_muzik = AudioStreamPlayer.new()
	_muzik.bus = "Muzik"
	_muzik.volume_db = -15.0
	add_child(_muzik)
	_muzik.finished.connect(muzik_sonraki)


func akis(ad: String) -> AudioStream:
	if not _onbellek.has(ad):
		var s: AudioStream = null
		for u in ["wav", "ogg"]:
			var y := "res://assets/sesler/%s.%s" % [ad, u]
			if ResourceLoader.exists(y):
				s = load(y)
				break
		if s == null:
			push_warning("Ses yok: " + ad)
		_onbellek[ad] = s
	return _onbellek[ad]


func cal(ad: String, konum: Variant = null, db := 0.0, perde := 1.0) -> void:
	var s := akis(ad)
	if s == null:
		return
	son_calinan = ad
	if konum is Vector3:
		_k = (_k + 1) % _havuz3.size()
		var p := _havuz3[_k]
		p.stream = s
		p.global_position = konum
		p.volume_db = db
		p.pitch_scale = perde
		p.play()
	else:
		_i = (_i + 1) % _havuz.size()
		var p := _havuz[_i]
		p.stream = s
		p.volume_db = db
		p.pitch_scale = perde
		p.play()


func dongu(ad: String, ata: Node3D, db := -8.0, menzil := 9.0) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	var s := akis(ad)
	if s is AudioStreamWAV:
		s = s.duplicate()
		(s as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
		(s as AudioStreamWAV).loop_end = int(s.get_length() * (s as AudioStreamWAV).mix_rate)
	p.stream = s
	p.volume_db = db
	p.max_distance = menzil
	p.bus = "Efekt"
	p.autoplay = true
	ata.add_child(p)
	return p


func muzik(ad: String, perde := 1.0) -> void:
	var y := "res://assets/muzik/%s.ogg" % ad
	if _muzik.stream == null or _muzik.stream.resource_path != y:
		_muzik.stream = load(y)
		_muzik.play()
	_muzik.pitch_scale = perde


func muzik_perde(p: float) -> void:
	_muzik.pitch_scale = p


func muzik_sonraki() -> void:
	_i += 1
	muzik(MUZIKLER[_i % MUZIKLER.size()])


func seviye(hat: String, oran: float) -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(hat), clampf(oran, 0.0, 1.0))
