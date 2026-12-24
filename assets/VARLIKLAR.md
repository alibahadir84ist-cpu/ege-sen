# Ek modeller, sesler ve müzik

Hepsi `OYUN_PLANI.md` için seçildi. İnternetten başka dosya indirmek gerekmez. İlk paketteki `assets/kenney/MODELLER.md` geçerliliğini korur.

## Ölçek ve yön

| Klasör | Boyutu şununla çarp | Ön yüzü | Not |
|---|---|---|---|
| mini-characters | 2,4 (çocuk 1,6) | +Z | Animasyon adları character-employee ile aynı |
| cube-pets | kedi 0,22, köpek 0,3, papağan ve civciv 0,14 | +Z | Animasyonlar: static, walk, run |
| furniture-kit | 1 (zaten metre) | -Z | Godot'nun ileri yönüyle aynı |
| car-kit | 1,6 | +Z | Vitrinin dışındaki sokak |
| toy-car-kit | 0,35 | +Z | Uzaktan kumandalı arabalar, jeton |
| city-kit | 7 | | Sokağın karşısındaki binalar |
| holiday-kit | 1 | | Yılbaşı süsleri |

Yön bilgisini ilk kullanımda ekran görüntüsüyle doğrula.

## Kim hangi model

| Kişi | Model (mini-characters) |
|---|---|
| Güvenlik görevlisi | character-male-c (polis şapkalı) |
| Müdür | character-male-d (takım elbise, kırmızı kravat) |
| Kadın müfettiş | character-female-d (gri takım) |
| Aşçı ve barista | character-male-e (askılı, gözlüklü) |
| Yardım isteyen teyze | character-female-c, elinde aid-cane |
| Kaybolan çocuk ve kuzen | character-female-b ve character-male-f, 1,6 ile çarpılmış |
| Kasiyer ve reyon görevlisi | character-employee (mini-market) |
| 8 müdavim ve diğer müşteriler | Kalan modeller. Aynı modeli kullananları kıyafet rengi, boy ve gözlükle ayır |

Ege Şen her zaman `assets/ege-sen/ege-sen.glb` modelidir, başka kimsede kullanılmaz.

## Ne nerede kullanılır

| Yer | Modeller |
|---|---|
| Kafe | tableRound, chairCushion, stoolBar, kitchenBar, kitchenCoffeeMachine, kitchenBlender, kitchenStove, pottedPlant |
| Televizyon duvarı | televisionModern, televisionVintage, speaker, radio |
| Depo ve ofis | cardboardBoxClosed, cardboardBoxOpen, bookcaseOpen, desk, chairDesk, computerScreen |
| Ege'nin odası | bedSingle, desk, bookcaseOpenLow, rugRound, lampRoundFloor, books |
| Sokak | car-kit, city-kit, holiday-kit/tree |
| Market kedisi, içeri giren kuş | cube-pets/animal-cat, cube-pets/animal-parrot |
| Ayna | bathroomMirror |

## Sesler (`assets/sesler`)

Dosyalar sesine göre değil adına göre eşleştirildi. Kulağa uymayanı kullanıcı söyleyince değiştir.

| Olay | Dosya |
|---|---|
| Barkod okutma | kasa_bip.wav |
| Kasada hata | kasa_hata.wav |
| Ödeme | para_kasasi.wav |
| Fiş | fis_yazici.wav |
| Anons öncesi | anons_zili.wav |
| Otomatik kapı | kapi_ding_dong.wav |
| Fırın | firin_zili.wav |
| Şarküteri numarası | sira_numarasi.wav |
| Karpuz | karpuz_olgun.wav, karpuz_ham.wav |
| Bar dolunca | konfeti.wav, basari.wav |
| Cips, balon, top | cips_patlama.wav, balon_pat.wav, top_sekme.wav |
| Kayma | kayma.wav |
| Kedi | kedi_miyav.wav, kedi_mir.wav (döngü) |
| Kuş | kus_civilti.wav |
| Dolap uğultusu, açık kapı | buzdolabi_ugultu.wav (döngü), dolap_acik_bip.wav |
| Yağmur, su | yagmur.wav (döngü), su_akma.wav (döngü) |
| Tatbikat | tatbikat_alarmi.wav (döngü) |
| Kahve | kahve_makinesi.wav |
| Telsiz | telsiz.wav |
| Adım | footstep00.ogg ile footstep09.ogg, rastgele |
| Dolap kapağı | doorOpen_1.ogg, doorClose_1.ogg |
| Jeton, bozuk para | handleCoins.ogg, handleCoins2.ogg |
| Kavanoz kırılması | glass_001.ogg ile glass_006.ogg |
| Araba gıcırtısı | creak1.ogg ile creak3.ogg |
| Ürünü alma, bırakma | cloth1.ogg, drop_001.ogg |
| Bakıldı işareti | confirmation_001.ogg |
| Kilitli F | error_004.ogg |
| Menü | click_001.ogg, select_001.ogg, back_001.ogg |
| Defter ve harita | bookFlip1.ogg, bookOpen.ogg |

Başka ses gerekirse kodla üret, indirme.

## Müzik (`assets/muzik`)

| Dosya | Kullanım | Sahibi |
|---|---|---|
| market_1.ogg | Gündüz, giriş ve genel | Furniture Shop, SkyleTheFrench |
| market_2.ogg | Reyonlar | Which Brand of Mustard Shall I Buy, congusbongus |
| market_3.ogg | Kafe ve mini oyunlar | Cozy Puzzle In-Game 1, MintoDog |
| kapanis.ogg | Akşam ve kapanış | Elevator Music, Pro Sensory |

Müzik konuşmaların ve seslerin altında kalsın, geçişler 2 saniye yumuşasın.

## Lisans

Modeller ve ses paketleri Kenney (kenney.nl), müzikler OpenGameArt. Hepsi CC0: ücretsiz, isim vermek zorunlu değil. `.wav` sesleri bu oyun için üretildi. Mobilyalar FBX'ten GLB'ye çevrildi ve metre boyuna getirildi.

## Model boyutları

mini-characters ve diğerleri büyütülmemiş halidir, furniture-kit metredir. Genişlik x yükseklik x derinlik.

**car-kit:** cone 0.48x0.60x0.48, delivery 1.50x1.65x3.25, garbage-truck 1.60x1.60x3.45, hatchback-sports 1.30x1.10x2.85, sedan 1.50x1.30x2.55, suv 1.50x1.30x2.70, taxi 1.50x1.50x2.75, truck 1.50x1.30x2.95, van 1.50x1.35x2.75

**city-kit:** building-a 0.88x1.29x0.94, building-b 0.97x1.29x0.94, building-c 0.88x0.89x1.09, building-d 0.84x1.29x0.90, building-e 1.64x0.89x1.01, building-f 0.84x1.69x1.03, building-g 0.97x1.69x0.92, building-h 0.88x1.29x1.01, detail-awning 0.40x0.40x0.15, detail-parasol-a 0.35x0.45x0.40, detail-parasol-b 0.35x0.45x0.40, low-detail-building-a 0.50x2.00x0.50, low-detail-building-b 0.50x2.23x0.50, low-detail-building-c 0.50x2.25x0.50

**cube-pets:** animal-cat 1.25x1.71x1.78, animal-chick 2.20x1.61x1.35, animal-dog 1.26x1.53x1.50, animal-parrot 2.20x1.61x1.90

**furniture-kit:** bathroomMirror 0.60x0.87x0.29, bedSingle 1.14x0.75x2.25, bench 0.80x0.94x0.40, bookcaseOpen 0.80x1.76x0.50, bookcaseOpenLow 0.80x0.80x0.50, books 0.30x0.21x0.19, cardboardBoxClosed 0.42x0.56x0.42, cardboardBoxOpen 0.74x0.56x0.42, ceilingFan 0.91x0.27x1.05, chair 0.40x0.94x0.40, chairCushion 0.40x0.92x0.40, chairDesk 0.67x1.22x0.63, chairRounded 0.40x0.91x0.40, coatRackStanding 0.55x1.54x0.55, computerKeyboard 0.56x0.06x0.24, computerScreen 0.79x0.59x0.21, desk 1.47x0.77x0.78, kitchenBar 0.86x0.84x0.42, kitchenBarEnd 0.20x0.84x0.42, kitchenBlender 0.27x0.46x0.22, kitchenCoffeeMachine 0.38x0.35x0.48, kitchenFridge 0.86x1.84x0.58, kitchenFridgeSmall 0.86x1.20x0.58, kitchenMicrowave 0.58x0.36x0.46, kitchenSink 0.86x0.98x0.90, kitchenStove 0.86x0.90x0.90, lampRoundFloor 0.30x1.72x0.35, lampSquareCeiling 0.24x0.46x0.24, laptop 0.53x0.32x0.48, loungeChair 0.98x0.92x0.82, loungeSofa 1.96x0.92x0.82, plantSmall1 0.19x0.28x0.19, plantSmall2 0.19x0.28x0.19, plantSmall3 0.20x0.29x0.17, pottedPlant 0.42x1.31x0.48, radio 0.63x0.46x0.20, rugRectangle 3.14x0.02x1.84, rugRound 1.84x0.02x1.84, sideTable 1.07x0.77x0.44, speaker 0.30x1.27x0.30, stoolBar 0.53x0.87x0.46, table 1.68x0.65x0.89, tableCloth 1.68x0.65x0.89, tableCoffee 1.32x0.46x0.80, tableRound 1.39x0.73x1.60, televisionModern 1.37x0.91x0.26, televisionVintage 0.82x0.54x0.54, trashcan 0.42x0.86x0.47, washer 0.78x0.94x0.78

**holiday-kit:** candy-cane-green 0.30x0.45x0.10, lights-green 1.01x0.32x0.06, lights-red 1.01x0.32x0.06, nutcracker 0.55x1.08x0.35, present-a-cube 0.45x0.57x0.45, present-a-round 0.55x0.57x0.55, present-b-cube 0.45x0.47x0.45, present-b-round 0.55x0.47x0.55, sled 0.63x0.38x1.00, snowflake-a 0.35x0.40x0.09, snowflake-b 0.37x0.40x0.09, snowman-hat 1.08x1.36x0.69, snowman 1.10x1.06x0.69, sock-red 0.31x0.62x0.20, tree-decorated 1.19x2.29x1.19, tree 1.19x1.92x1.19, wreath-decorated 0.67x0.76x0.26

**mini-characters:** aid-cane 0.10x0.32x0.23, aid-glasses 0.33x0.10x0.18, aid-sunglasses 0.33x0.10x0.18, character-female-a 1.10x0.78x0.50, character-female-b 0.77x0.72x0.42, character-female-c 0.77x0.78x0.50, character-female-d 0.77x0.78x0.50, character-female-e 0.77x0.72x0.53, character-female-f 0.77x0.67x0.44, character-male-a 0.77x0.67x0.34, character-male-b 0.77x0.66x0.39, character-male-c 0.77x0.79x0.46, character-male-d 0.77x0.72x0.34, character-male-e 0.77x0.68x0.34, character-male-f 0.77x0.67x0.34, character-male-g 0.77x0.67x0.40, item-luggage 0.10x0.22x0.27

**toy-car-kit:** gate-finish 1.55x1.16x0.30, item-box 0.45x0.45x0.45, item-coin-gold 0.26x0.26x0.10, item-coin-silver 0.26x0.26x0.10, vehicle-monster-truck 0.62x0.75x0.88, vehicle-racer 0.56x0.45x0.88, vehicle-vintage-racer 0.55x0.32x0.88
