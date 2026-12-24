# MyPiGross

Godot 4.8 ile yapılan 3D süpermarket komedisi. Ege Şen 120 ürüne bakmadan satın alamaz, ama 139 çeşit şerefsizlik yapabilir (telefonda 74). Plan ve kurallar `OYUN_PLANI.md`, gerçek durum `ILERLEME.md` dosyasında.

## Bozulmayacak kurallar

- Satın almanın tek kapısı `Durum.sepete_ekle` ve `Durum.ode`. Bar dolmadan ikisi de açılmaz. Çalmak satın alma değildir.
- Bar her zaman doldurulabilir: çalınan, kırılan, yenen ürün `Urun.kaybol` ile gider ve rafa döner.
- Her şerefsizlik `Suc.isle(id)` üzerinden geçer. Gören var mı bakmak, itibar, şüphe, puan ve kombo orada hesaplanır.
- Sayılar `veri/denge.json`, şerefsizlikler `veri/serefsizlikler.json`, sözler `veri/sozler.json` içinde durur.
- Karakterin adı `veri/denge.json` içindeki `karakter_adi` alanından gelir. Sonların metni `kod/arayuz/pencere.gd` içindedir.
- Mahalle, fırın, kale ve NPC zekâsı yalnızca bilgisayarda: her zaman `Surum.pc()` ile sor. Telefonda `Oyun.mahalle` ve `SerefIsleri.mahalle` boştur.
- NPC'lere bağlanan programlar araçları kapalı açılır, oyuncunun yazdığı metin yalnızca dosyaya girer, komut satırına asla (`kod/zeka/zeka.gd`). API anahtarı istenmez ve saklanmaz.
- Yapay zekâ yalnızca `Kisi.eylemler()` listesindekileri yaptırabilir. Satın almayı açan bir eylem eklenmez.
- Ton çizgi film komedisidir: kan, silah, insana vurma ve görünüşle dalga geçme yok.

## Klasörler

| Klasör | İçinde |
|---|---|
| `kod/cekirdek` | Durum ve kayıt, veri, tuşlar, ses, efektler, sinyaller (`Olay`) |
| `kod/dunya` | Market, raflar, ürünler, ışık, eşyalar, dekor, sokak |
| `kod/kisi` | Müşteri, güvenlik, çalışanlar, kedi |
| `kod/oyuncu` | Ege: yürüme, bakma, taşıma, kamera |
| `kod/mahalle` | Mahalle, trafik, polis, Emre Bayhan ve fırını, dağ, kale, Doom ve robotları |
| `kod/zeka` | NPC'leri Claude Code ya da Codex'e bağlayan köprü |
| `kod/suc` | Suç hesabı ve şerefsizliklerin yaptıkları (`seref_mahalle.gd` mahalle, fırın ve kale) |
| `kod/arayuz` | Ekran, menüler, defterler, ayarlar, konsol |
| `testler` | Otomatik testler ve ekran görüntüsü araçları |

## Yeni şerefsizlik eklemek

1. `veri/serefsizlikler.json` dosyasına, market dışındaysa `yer` alanıyla `veri/mahalle.json` dosyasına kaydını ekle.
2. `kod/suc` içindeki `seref_urun.gd`, `seref_kisi.gd` `seref_esya.gd` ya da `seref_mahalle.gd` dosyasında `secenek` listesine ve `yap` bölümüne ekle. Sonunda `Suc.isle` çağır.
3. `testler/test_seref.gd`, `test_mahalle.gd` ya da `test_kale.gd` dosyasına testini yaz. Listedeki her kaydın denendiğini son test kontrol eder.

## Test

```bash
testler/hepsi.sh <godot>
```

Yedi test grubunu paralel çalıştırır. Kalan 0 olmadan iş bitmiş sayılmaz. Bir mekanik ancak testinde numarası (`M121`) geçiyorsa `ILERLEME.md` dosyasında "geçti" yazılır. `testler/plan_kontrol.gd` bunu denetler.

Görünümü değiştirince asıl modda (Forward+) bak:

```bash
testler/goruntu.sh <godot> <klasör> giris,meyve kasalar,kafe
```

Ekran kartı olmayan makinede yazılımsal Vulkan (`mesa-vulkan-drivers`) gerekir. Yalnızca Compatibility modunda bakmak yanıltır: aynı ışık iki modda çok farklı görünür.

## Dünya

- Market merkezde (z -18..18). Cadde z 24..34, Huzur Sokağı z 78..86, dağ z 108'den sonra, kale zemini y 26. Ölçüler `Mahalle` sabitlerinde.
- Market içindekiler `market.yol`, dışarıdakiler (`MahalleKisi`) `mahalle.yol` ızgarasını kullanır. Yeni katı cisim eklerken `Mahalle.kati` ızgarayı da kapatır.
- Doom'un modeli `assets/doom/doom.glb`, malzemeleri ve pelerin yayları `kod/mahalle/doom_model.gd`. Modeli üreten Blender betikleri `araclar/doom`.
- Yeni kişi eklerken `kimlik()` ve `eylemler()` yaz ki yazışmada karakteri olsun.

## Telefon

- Dokunmatik kontroller `kod/arayuz/dokunmatik.gd` içinde. Bilgisayarda denemek için oyunu `-- --dokunmatik` ile başlat.
- Telefon Compatibility modunu ve Düşük kaliteyi kullanır. Işığı değiştirince iki modda da bak.
- APK: `export_presets.cfg` içindeki "Android" ayarı. Android build-tools 36.1.0 ve bir imza dosyası gerekir. İmza dosyası depoya konmaz.
- Hazır APK `indir` dalında durur, `main` dalına konmaz.

## Sıradaki işler

`ILERLEME.md` içinde "kaldı" ve "yapılmadı" yazanlar. En çok katkı sağlayacak olanlar: sepet ve araba (Adım 16), görevler ve mini oyunlar (Adım 20), büyük vurgunların kalanı (Adım 24).
