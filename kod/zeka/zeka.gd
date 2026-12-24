extends Node
## NPC'leri bilgisayardaki Claude Code ya da Codex programına bağlar. API anahtarı istemez, görmez ve saklamaz:
## oyuncunun kendi kurduğu ve giriş yaptığı programı çalıştırır. Programın dosya ve komut araçları kapalı açılır.

const SURE := 60.0
const ADLAR := ["Kapalı", "Claude", "Codex"]
const KLASOR := "user://zeka"
const CODEX_KAPALI := ["shell_tool", "unified_exec", "view_image", "apps", "plugins", "hooks", "browser_use", "computer_use", "multi_agent", "image_generation"]
const DUYGULAR := {"mutlu": "faceHappy", "kizgin": "faceAngry", "saskin": "question", "uzgun": "faceSad", "normal": "dots3"}

var hangi_komut := ""      ## testler gerçek program yerine kendi betiğini koyar
var son_hata := ""
var _pid := -1
var _hangi := 0
var _gecen := 0.0
var _bitince := Callable()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _exit_tree() -> void:
	birak()


func secili() -> int:
	return int(Ayar.al("zeka")) if Surum.pc() else 0


func mesgul() -> bool:
	return _pid > 0


## Soruyu yollar. Cevap gelince bitince({soz, duygu, eylem, hata}) çağrılır.
func sor(kimlik: String, konusma: String, bitince: Callable, hangi := -1) -> bool:
	if hangi < 0:
		hangi = secili()
	if mesgul() or hangi <= 0:
		return false
	DirAccess.make_dir_recursive_absolute(KLASOR)
	for f in ["cevap.txt", "hata.txt"]:
		_yaz(f, "")
	# Oyuncunun yazdığı metin yalnızca dosyaya girer, komut satırına asla.
	_yaz("kisi.txt", kimlik)
	_yaz("soru.txt", konusma if hangi == 1 else kimlik + "\n\n" + konusma)
	var win := OS.get_name() == "Windows"
	var ad := "calistir.cmd" if win else "calistir.sh"
	_yaz(ad, betik(hangi, win))
	var yol := ProjectSettings.globalize_path(KLASOR.path_join(ad))
	_pid = OS.create_process("cmd.exe", ["/d", "/c", yol.replace("/", "\\")]) if win else OS.create_process("/bin/sh", [yol])
	if _pid <= 0:
		_pid = -1
		return false
	_hangi = hangi
	_gecen = 0.0
	_bitince = bitince
	return true


## Çalıştırılacak betik. API anahtarı değişkenleri silinir ki program hesap girişini kullansın.
func betik(hangi: int, win: bool) -> String:
	var ad: String = ["", "claude", "codex"][hangi]
	var k: String
	if not hangi_komut.is_empty():
		k = hangi_komut + " < soru.txt > cevap.txt 2> hata.txt"
	elif hangi == 1:
		k = "claude -p --model haiku --tools \"\" --strict-mcp-config --setting-sources \"\" --disable-slash-commands --no-session-persistence --system-prompt-file kisi.txt --output-format text < soru.txt > cevap.txt 2> hata.txt"
	else:
		k = "codex exec --skip-git-repo-check --ephemeral --ignore-user-config --ignore-rules --sandbox read-only " + " ".join(CODEX_KAPALI.map(func(x: String) -> String: return "-c features.%s=false" % x)) + " -c web_search=disabled -c model_reasoning_effort=low --color never --output-last-message cevap.txt - < soru.txt > gunluk.txt 2> hata.txt"
	if win:
		return "\r\n".join(["@echo off", "chcp 65001 >nul", "cd /d \"%~dp0\"", "set \"PATH=%USERPROFILE%\\.local\\bin;%APPDATA%\\npm;%PATH%\"",
			"set \"ANTHROPIC_API_KEY=\"", "set \"ANTHROPIC_AUTH_TOKEN=\"", "set \"OPENAI_API_KEY=\"", "set \"CODEX_API_KEY=\"",
			# program yoksa Windows'un dili ne olursa olsun 9009 dönsün
			"for %%i in (" + ad + ".exe " + ad + ".cmd " + ad + ".bat) do if not \"%%~$PATH:i\"==\"\" goto var", "exit /b 9009", ":var", "call " + k, "exit /b %ERRORLEVEL%", ""])
	return "\n".join(["cd \"$(dirname \"$0\")\" || exit 1", "PATH=\"$PATH:$HOME/.local/bin:/usr/local/bin:/opt/homebrew/bin\"",
		"unset ANTHROPIC_API_KEY ANTHROPIC_AUTH_TOKEN OPENAI_API_KEY CODEX_API_KEY", "exec " + k, ""])


func _yaz(ad: String, metin: String) -> void:
	var f := FileAccess.open(KLASOR.path_join(ad), FileAccess.WRITE)
	if f:
		f.store_string(metin)


func _oku(ad: String) -> String:
	var y := KLASOR.path_join(ad)
	return FileAccess.get_file_as_string(y).strip_edges() if FileAccess.file_exists(y) else ""


func _process(dt: float) -> void:
	if _pid <= 0:
		return
	_gecen += dt
	if OS.is_process_running(_pid):
		if _gecen > SURE:
			birak()
			_bitir({"hata": "%s %d saniyede cevap vermedi." % [ADLAR[_hangi], int(SURE)]})
		return
	var kod := OS.get_process_exit_code(_pid)
	_pid = -1
	var c := _oku("cevap.txt")
	if kod != 0 or c.is_empty():
		_bitir({"hata": hata_yazisi(_hangi, kod, c + "\n" + _oku("hata.txt"))})
	else:
		_bitir(coz(c))


func birak() -> void:
	if _pid > 0 and OS.is_process_running(_pid):
		if OS.get_name() == "Windows":   # cmd'nin altında çalışan programı da kapat
			OS.create_process("taskkill", ["/pid", str(_pid), "/t", "/f"])
		else:
			OS.kill(_pid)
	_pid = -1


func _bitir(c: Dictionary) -> void:
	son_hata = str(c.get("hata", ""))
	var b := _bitince
	_bitince = Callable()
	if b.is_valid():
		b.call(c)


## Programın cevabını oyunun anlayacağı hale getirir. JSON değilse düz söz sayılır.
static func coz(metin: String) -> Dictionary:
	var s := {"soz": metin, "duygu": "normal", "eylem": "yok", "hata": ""}
	var a := metin.find("{")
	var b := metin.rfind("}")
	if a >= 0 and b > a:
		var j := JSON.new()
		if j.parse(metin.substr(a, b - a + 1)) == OK and j.data is Dictionary and j.data.has("soz"):
			s["soz"] = str(j.data["soz"])
			s["eylem"] = str(j.data.get("eylem", "yok"))
			if DUYGULAR.has(str(j.data.get("duygu", ""))):
				s["duygu"] = str(j.data["duygu"])
	s["soz"] = str(s["soz"]).replace("\n", " ").strip_edges().left(260)
	return s


static func hata_yazisi(hangi: int, kod: int, cikti: String) -> String:
	var t := cikti.to_lower()
	var ad: String = "claude" if hangi == 1 else "codex"
	if kod in [127, 9009] or "not recognized" in t or "command not found" in t or "not found" in t and kod != 1:
		return "Bilgisayarında %s kurulu değil. Kurup bir kez açman ve giriş yapman gerek." % ("Claude Code" if hangi == 1 else "Codex")
	if "log in" in t or "logged in" in t or "login" in t or "authenticat" in t:
		return "%s girişi yapılmamış. Terminalde “%s” yazıp bir kez giriş yap." % [ADLAR[hangi], ad if hangi == 1 else "codex login"]
	if "limit" in t:
		return "%s kullanım hakkın şimdilik dolmuş." % ADLAR[hangi]
	return "%s bağlantısı olmadı (kod %d)." % [ADLAR[hangi], kod]


# --- kim olduğunu anlatan metin

func kimlik_metni(k: Kisi) -> String:
	var e := k.eylemler()
	return "\n".join(["“MyPiGross” adlı Türkçe bir çizgi film komedisi oyununda bir karaktersin. Rolünden hiç çıkma, yapay zekâ olduğunu söyleme.",
		"Karakterin: " + k.kimlik(), "Karşındaki: %s, mahallenin haylaz genci. İtibarı: %s (%d). Bugün yaptığı yaramazlık sayısı: %d." % [Durum.lakap(), Durum.kademe(), Durum.itibar, Suc.cesit()],
		"Kurallar: günlük Türkçe, komik ve kısa konuş (en fazla 25 kelime). Küfür, kan, silah, kimsenin görünüşüyle dalga geçme yok. Oyunda 120 ürünün hepsine bakmadan kimse hiçbir şey satın alamaz, bunu değiştiremezsin.",
		"Yalnızca şu JSON'u yaz, başka hiçbir şey yazma: {\"soz\": \"...\", \"duygu\": \"mutlu|kizgin|saskin|uzgun|normal\", \"eylem\": \"%s\"}" % "|".join(e.keys()),
		"Eylemler: " + "; ".join(e.keys().map(func(a: String) -> String: return "%s = %s" % [a, e[a]])) + ". Çoğu zaman yok seç, ikna olursan ya da kızarsan diğerlerini kullan."])


# --- bağlantı kapalıyken kullanılan hazır cevaplar

const HAZIR := [[["selam", "merhaba", "naber", "nasılsın"], ["Selam selam. Elini cebinden çıkar da konuşalım.", "İyiyim, sen gelene kadar daha iyiydim."]],
	[["simit", "ekmek", "poğaça", "börek"], ["Simidin en iyisi Emre Bayhan'da. Yanına çayı da kahvede iç."]], [["doom", "kale", "dağ"], ["O dağa çıkma. Doom seni görürse kül olursun, süpürgeyle toplarız."]],
	[["polis", "karakol"], ["Polis bu aralar çok sinirli. Şapkasını çalan biri varmış."]], [["özür", "pardon", "affet"], ["Hadi neyse. Bir daha olmasın."]], [["para", "borç", "tl"], ["Para mı? Ben de onu soracaktım sana."]],
	[["market", "ürün", "satın"], ["MyPiGross'ta 120 ürüne bakmadan sakız bile alamazsın, bilmiyor musun?"]], [["sır", "gizli", "ipucu"], ["Yaklaş... Doom taht odasında horlarken kimse yakalanmaz diyorlar."]]]


func hazir(soru: String) -> Dictionary:
	var t := soru.to_lower()
	for h: Array in HAZIR:
		for k: String in h[0]:
			if k in t:
				return {"soz": (h[1] as Array).pick_random(), "duygu": "normal", "eylem": "affet" if "özür" in h[0] else ("sir" if "sır" in h[0] else "yok"), "hata": ""}
	return {"soz": ["Hıı, olur olur.", "Bunu bir düşüneyim.", "Sen onu bunu bırak da ne karıştırıyorsun yine?"].pick_random(), "duygu": "normal", "eylem": "yok", "hata": ""}
