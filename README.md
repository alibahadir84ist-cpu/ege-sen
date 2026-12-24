# MyPiGross

Ege Şen bir süpermarkete girer. Kural basit: **120 ürünün hepsine bakmadan hiçbir şey satın alamaz.** Ama kimse çalamayacağını, raf deviremeyeceğini ya da anonsta şarkı söyleyemeyeceğini söylemedi.

![Market](belge/market.jpg)

| | |
|---|---|
| ![Meyve reyonu](belge/meyve.jpg) | ![Güvenlik kovalıyor](belge/kovalama.jpg) |
| ![Mahalle](belge/mahalle.jpg) | ![Doktor Doom](belge/doom.jpg) |

- **Koca bir mahalle (bilgisayar):** cadde, park, kahvehane, karakol, evler, trafik ve gece
- **Emre Bayhan'ın fırını (bilgisayar):** simidi güzel, oklavası hızlı
- **Doktor Doom'un kalesi (bilgisayar):** dağın tepesinde. Doom seni görürse anında kül olursun
- **Yapay zekâlı NPC'ler (bilgisayar):** istersen herkes Claude ya da Codex ile gerçekten konuşur
- **139 şerefsizlik (telefonda 74):** hırsızlık, vandallık, dolandırıcılık, müşterilere ve kasiyerlere yapılanlar
- **İtibar sistemi:** Market Belası'ndan Market Efsanesi'ne 5 kademe. Fiyatlar, güvenlik ve insanların tavrı değişir
- **15 ayrı son (telefonda 11):** Usta Hırsız, Müdür Ege, Fırının Çırağı, Doom'u Delirten ve diğerleri
- **Gizlilik:** gören olursa şüphe artar, güvenlik kovalar. Saklan, bayıl numarası yap ya da rüşvet ver

## Telefonda oynamak (Android)

1. Telefondan [MyPiGross.apk](https://github.com/alibahadir84ist-cpu/ege-sen/raw/indir/MyPiGross.apk) dosyasını indir.
2. İndirilen dosyaya dokun. Telefon izin isterse tarayıcıya "bilinmeyen uygulama yükleme" izni ver.
3. **Yükle** ve aç.

Sol başparmakla yürü (sonuna kadar itince koşar), sağ tarafta sürükleyerek etrafına bak. Düğmeler neye baktığına göre değişir. 64 bit Android telefon gerekir. Oyun takılırsa Ayarlar'da görüntü zaten Düşük'tedir, öyle bırak.

## Bilgisayarda oynamak (Windows)

1. [MyPiGross-Windows.zip](https://github.com/alibahadir84ist-cpu/ege-sen/raw/indir/MyPiGross-Windows.zip) dosyasını indir.
2. Zip'e sağ tıkla, **Tümünü ayıkla**.
3. `MyPiGross.exe` dosyasını aç. Windows uyarırsa **Ek bilgi**, sonra **Yine de çalıştır**.

Oyun yavaşsa Ayarlar'dan görüntüyü Düşük yap. Godot gerekmez. Kaynak koddan açmak istersen Godot 4.8 ile `project.godot` dosyasını **Import** et.

## NPC'leri Claude ya da Codex'e bağlamak

API anahtarı gerekmez. Oyun, bilgisayarında kurulu programı senin hesabınla çalıştırır.

1. [Claude Code](https://code.claude.com/docs/en/setup) ya da [Codex](https://github.com/openai/codex) kur. Terminalde bir kez `claude` (ya da `codex login`) yazıp giriş yap.
2. Oyunda **Ayarlar**, **NPC zekâsı** kısmından birini seç, **Bağlantıyı dene**'ye bas.
3. Birine bak ve **Y**'ye bas, yaz. Söylediklerine göre affedebilir, sır verebilir ya da seni kovalayabilir.

Her mesaj hesabının kullanım hakkından harcar. Program dosya, komut ve tarayıcı araçları kapalı açılır, bilgisayarına dokunamaz. Bağlantı kapalıyken NPC'ler hazır cevap verir. Bu özellik kendi hesabınla kişisel kullanım içindir.

## Tuşlar

| Tuş | İş |
|---|---|
| WASD, fare, Shift, Boşluk, Ctrl | Yürü, bak, koş, zıpla, eğil |
| E | İncele, konuş, kullan |
| Z | Hedefe yapılabilecek şerefsizlikler |
| G / T | Cebe at / alarm etiketini sök |
| F | Sepete koy (bar dolunca) |
| X / B / C | Dağıt / sprey boya / etiket değiştir |
| R / Q / 4 | Ye / ıslık / sahte bayılma |
| J / Tab / L / H | Şerefsizlik defteri / ürün defteri / liste ve cep / ipucu |
| M / Y | Harita / baktığın kişiyle yazış (bilgisayar) |
| V / Esc | Kamera / duraklat |

Durum: yapım aşamasında. Neyin bittiği [ILERLEME.md](ILERLEME.md) dosyasında.

Doktor Doom, Marvel'a ait bir karakterdir. Bu ücretsiz bir hayran oyunudur ve Marvel ile bağlantısı yoktur.

Modeller ve sesler: Kenney, OpenGameArt, ambientCG, Poly Haven (CC0). Yazı tipi: Baloo 2 (OFL). Ayrıntılar `assets/VARLIKLAR.md` ve `assets/INDIRILENLER.md` dosyalarında.
