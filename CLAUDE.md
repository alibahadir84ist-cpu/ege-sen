# MyPiGross

Godot 4.8 ile yapılan 3D süpermarket komedisi. Ege Şen 120 ürüne bakmadan satın alamaz, ama 74 çeşit şerefsizlik yapabilir. Plan ve kurallar `OYUN_PLANI.md`, gerçek durum `ILERLEME.md` dosyasında.

## Bozulmayacak kurallar

- Satın almanın tek kapısı `Durum.sepete_ekle` ve `Durum.ode`. Bar dolmadan ikisi de açılmaz. Çalmak satın alma değildir.
- Bar her zaman doldurulabilir: çalınan, kırılan, yenen ürün `Urun.kaybol` ile gider ve rafa döner.
- Her şerefsizlik `Suc.isle(id)` üzerinden geçer. Gören var mı bakmak, itibar, şüphe, puan ve kombo orada hesaplanır.
- Sayılar `veri/denge.json`, şerefsizlikler `veri/serefsizlikler.json`, sözler `veri/sozler.json` içinde durur.
- Karakterin adı `veri/denge.json` içindeki `karakter_adi` alanından gelir. Sonların metni `kod/arayuz/pencere.gd` içindedir.
- Ton çizgi film komedisidir: kan, silah, insana vurma ve görünüşle dalga geçme yok.

## Klasörler

| Klasör | İçinde |
|---|---|
| `kod/cekirdek` | Durum ve kayıt, veri, tuşlar, ses, efektler, sinyaller (`Olay`) |
| `kod/dunya` | Market, raflar, ürünler, ışık, eşyalar, dekor, sokak |
| `kod/kisi` | Müşteri, güvenlik, çalışanlar, kedi |
| `kod/oyuncu` | Ege: yürüme, bakma, taşıma, kamera |
| `kod/suc` | Suç hesabı ve 74 şerefsizliğin yaptıkları |
| `kod/arayuz` | Ekran, menüler, defterler, ayarlar, konsol |
| `testler` | Otomatik testler ve ekran görüntüsü araçları |

## Yeni şerefsizlik eklemek

1. `veri/serefsizlikler.json` dosyasına kaydını ekle.
2. `kod/suc` içindeki `seref_urun.gd`, `seref_kisi.gd` ya da `seref_esya.gd` dosyasında `secenek` listesine ve `yap` bölümüne ekle. Sonunda `Suc.isle` çağır.
3. `testler/test_seref.gd` dosyasına testini yaz. Listedeki her kaydın denendiğini son test kontrol eder.

## Test

```bash
testler/hepsi.sh <godot>
```

Dört test grubunu paralel çalıştırır. Kalan 0 olmadan iş bitmiş sayılmaz. Bir mekanik ancak testinde numarası (`M121`) geçiyorsa `ILERLEME.md` dosyasında "geçti" yazılır. `testler/plan_kontrol.gd` bunu denetler.

Görünümü değiştirince asıl modda (Forward+) bak:

```bash
testler/goruntu.sh <godot> <klasör> giris,meyve kasalar,kafe
```

Ekran kartı olmayan makinede yazılımsal Vulkan (`mesa-vulkan-drivers`) gerekir. Yalnızca Compatibility modunda bakmak yanıltır: aynı ışık iki modda çok farklı görünür.

## Telefon

- Dokunmatik kontroller `kod/arayuz/dokunmatik.gd` içinde. Bilgisayarda denemek için oyunu `-- --dokunmatik` ile başlat.
- Telefon Compatibility modunu ve Düşük kaliteyi kullanır. Işığı değiştirince iki modda da bak.
- APK: `export_presets.cfg` içindeki "Android" ayarı. Android build-tools 36.1.0 ve bir imza dosyası gerekir. İmza dosyası depoya konmaz.
- Hazır APK `indir` dalında durur, `main` dalına konmaz.

## Sıradaki işler

`ILERLEME.md` içinde "kaldı" ve "yapılmadı" yazanlar. En çok katkı sağlayacak olanlar: sepet ve araba (Adım 16), görevler ve mini oyunlar (Adım 20), büyük vurgunlar (Adım 24).
