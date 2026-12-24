extends Node
## Sistemlerin birbirini tanımadan haberleştiği sinyaller.
@warning_ignore_start("unused_signal")
signal urun_bakildi(id: String)
signal bar_degisti(bakilan: int, toplam: int)
signal bar_doldu
signal mesaj(yazi: String, renk: Color)
signal anons(yazi: String)
signal itibar_degisti(yeni: int, fark: int, neden: String)
signal suphe_degisti(yeni: float)
signal para_degisti(kurus: int)
signal cep_degisti
signal sepet_degisti
signal zarar_degisti(kurus: int)
signal serefsizlik(tanim: Dictionary, puan: int, kat: int, ilk: bool, goruldu: bool)
signal gurultu(konum: Vector3, mesafe: float)
signal yakalandi(kacinci: int)
signal son_geldi(id: String)
signal menu_iste(baslik: String, secenekler: Array)
@warning_ignore_restore("unused_signal")
