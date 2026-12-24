# MyPiGross: oyun planı

Ege Şen, MyPiGross süpermarketinde dolaşır. Ekranın üstündeki bar, 120 ürünün kaçına baktığını gösterir. **Bar dolmadan hiçbir şey satın alamaz.** Ama kimse ona çalamayacağını söylemedi.

Oyunun derdi şu: dürüst yol uzun ve sıkıcı, kestirme yol eğlenceli ve riskli. Oyuncu her an ikisinin arasında seçim yapar, itibarı ve oyunun sonu buna göre değişir.

## 1. Değişmeyen kurallar

- Godot 4.8, GDScript, 3D. Yazılar Türkçe. Tuşlar tek yerde: `kod/cekirdek/tuslar.gd`.
- Bar %100 olmadan satın alma yolu yoktur: F, araba, kasa, mini oyun, hiçbiri açmaz. **Çalmak satın alma değildir**, her zaman mümkündür ama riski vardır.
- Bar her zaman doldurulabilir. Çalınan, kırılan, yenen ya da düşen ürün 10 saniye sonra rafta yeniden çıkar.
- İtibar uzun vadeli, şüphe kısa vadelidir. Suç görülürse ikisi de etkilenir, görülmezse itibar düşmez.
- Her suçun bir karşılığı, her kötü durumun bir çıkış yolu vardır. Oyuncu kilitlenmez.
- Ton çizgi film komedisidir. Kan, silah ve insanlara vurma yok. Fırlatılan ürün kişiye değerse yalnızca söylenir.
- Ege Şen'in kilosuyla dalga geçilmez. Adı `veri/denge.json` içindeki `karakter_adi` alanından değişir.
- Markalar uydurmadır. Tek istisna Doktor Doom: Marvel'ın karakteridir, yapımcının isteğiyle hayran işi olarak girdi.
- Mahalle, fırın, kale ve NPC zekâsı **yalnızca bilgisayar sürümünde** vardır (`Surum.pc()`). Telefon sürümü kapıdan çıkınca biter.
- Doom'un öldürmesi de çizgi film usulüdür: kül olunur, kan yoktur.
- Sayılar koda gömülmez, `veri/denge.json` içinde durur.

## 2. Tuşlar

| Tuş | İş |
|---|---|
| WASD, fare | Yürü, bak |
| Shift | Koş |
| Boşluk | Zıpla |
| Ctrl | Eğil, sessiz yürü |
| E | İncele, konuş, kullan |
| F | Satın almak için sepete koy (bar dolunca) |
| G | Cebe at ya da hedefteki müşterinin sepetine bırak |
| T | Cepteki alarm etiketini sök (basılı tut) |
| R | Yiyeceği ye |
| X | Dağıt: rafı süpür, devir, kır |
| Sol tık | İncelenen ürünü fırlat |
| B | Sprey boya |
| C | Fiyat etiketini kopyala, yapıştır |
| Z | Şerefsizlik menüsü: hedefe yapılabilecekler |
| J | Şerefsizlik defteri |
| Q | Islık |
| H | İpucu oku |
| Tab | Ürün defteri |
| L | Liste, cep ve itibar defteri |
| V | Kamera değiştir |
| 1, 2, 3 | El salla, dans et, alkışla |
| 4 | Sahte bayılma |
| M | Harita (bilgisayar) |
| Y | Baktığın kişiyle yazış (bilgisayar) |
| Esc | Duraklat |
| F1 | Test konsolu |

## 3. İtibar sistemi

| Kademe | Puan | Etkisi |
|---|---|---|
| Market Efsanesi | 60 ve üstü | Yüzde 10 indirim, herkes selam verir, 80'de müdürlük teklifi |
| Sevilen | 20 ile 59 | Güvenlik daha geç şüphelenir |
| Sıradan Müşteri | -19 ile 19 | Etkisi yok |
| Sabıkalı | -59 ile -20 | Güvenlik daha çabuk şüphelenir, -40'ta afiş asılır |
| Market Belası | -60 ve altı | Yüzde 20 zam, müşteriler kaçar, güvenlik uzaktan görür |

## 4. Şerefsizlik sistemi

- Bilgisayarda 139, telefonda 74 ayrı şerefsizlik var. Market `veri/serefsizlikler.json`, mahalle, fırın ve kale `veri/mahalle.json` içinde: adı, ipucu, puanı, şüphesi, itibar etkisi, zararı ve duyulma mesafesi.
- Hedefe bakıp Z'ye basınca o ürüne, kişiye ya da eşyaya yapılabilecekler çıkar. Sık kullanılanların kendi tuşu da vardır.
- İlk kez yapılan her şerefsizlik deftere işlenir. 12 saniye içinde yenisi yapılırsa puan x2, x3, en fazla x5 olur.
- Aynı şeyi tekrarlamak az puan verir. Oyun yaratıcı olanı ödüllendirir.
- Gören varsa şüphe artar ve itibar düşer. Kimse görmediyse yalnızca eğlencesi kalır.
- Şaka eşyaya, düzene ve sabra yapılır. Kimse yaralanmaz, kimsenin görünüşüyle dalga geçilmez.

## 5. Sonlar

İlk uyan son oynanır, sıra yukarıdan aşağıdır. Bilgisayarda gün otobüs durağında, telefonda market kapısında biter.

| Son | Nasıl olur |
|---|---|
| Karakol | Üçüncü yakalanma |
| MyPiGross Kapandı | Zarar 5.000 TL |
| Doom'un Gazabı | Doom'a yakalanıp kül olarak kalmak (bilgisayar) |
| Mahalleden Sürgün | Mahallenin öfkesi 100 (bilgisayar) |
| Fırının Çırağı | Emre Bayhan'a üç tepsi taşıyıp teklifi kabul etmek (bilgisayar) |
| Doom'u Delirten | Kalede 10 çeşit şerefsizlik yapıp otobüse binmek (bilgisayar) |
| Baş Şerefsiz | 40 farklı şerefsizlik yapıp çıkmak |
| Müdür Ege | İtibar 80, müdürle konuşup teklifi kabul etmek |
| İçeride Kaldı | Kapanışta hâlâ içeride olmak |
| Kıl Payı | Kovalanırken kapıdan ganimetle çıkmak |
| Usta Hırsız | Hiç yakalanmadan 1.500 TL ganimet |
| Küçük İşler | Biraz ganimetle çıkmak |
| Market Efsanesi | Alışverişi ödeyip itibar 60 ile çıkmak |
| Dürüst Müşteri | Alışverişi ödeyip temiz çıkmak |
| Sadece Bakıyordum | 120 ürüne bakıp hiçbir şey almadan çıkmak |

Hiçbiri uymuyorsa Ege elini kolunu sallayarak çıkar, gün boş geçmiş sayılır ve oyuncu geri dönebilir.

## 6. 360 mekanik

Durumları `ILERLEME.md` dosyasında.

### Adım 1: Yürüme ve ürüne bakma

1. **Yürüme:** WASD ile yürünür, fareyle etrafa bakılır.
2. **Koşma:** Shift ile koşulur. Enerji çubuğu 5 saniyede biter, yürüyünce dolar.
3. **Zıplama:** Boşluk tuşuyla zıplanır. Alçak kasaların üstüne çıkılabilir.
4. **Eğilme:** Ctrl ile eğilip alt raftaki ürünlere bakılır.
5. **Etkileşim yazısı:** Ortadaki nokta bir şeye gelince ne yapılacağı yazar: "E: İncele", "E: Aç".
6. **Ürün parlaması:** Bakılan ürünün kenarı parlar, hangisinin seçili olduğu anlaşılır.
7. **Ürün inceleme:** E ile ürün ekrana yaklaşır, arkası bulanıklaşır. Tekrar E ile rafa döner.
8. **Ürün çevirme:** İncelerken fareyle ürün her yöne çevrilir.
9. **Yakınlaştırma:** Fare tekerleğiyle üründeki küçük yazılar okunur.
10. **Kamera değiştirme:** V ile Ege Şen'in gözünden ya da arkasından oynanır.

### Adım 2: Üstteki bar ve satın alma kilidi

11. **Bakılan ürün barı:** Ekranın üstünde dolan bar ve sayı: "Bakılan ürün: 12 / 120".
12. **Satın alma kilidi:** Bar dolmadan hiçbir ürün satın alınamaz. F'ye basınca "Önce tüm ürünlere bakmalısın!" yazar. Çalmak bu kilide bağlı değildir.
13. **Bakma süresi:** Ürün 1 saniye incelenince bakılmış sayılır. Aynı ürün ikinci kez sayılmaz.
14. **Bakıldı işareti:** Bakılan ürünün raf etiketinde yeşil tik çıkar.
15. **Ürün kartı:** İncelerken ürünün adı, fiyatı, gramajı ve komik bir açıklaması görünür.
16. **Reyon barları:** Her reyonun tabelasında kendi küçük barı vardır: "Meyve 5 / 10".
17. **İpucu oku:** H, bakılmamış en yakın ürünü gösterir. 30 saniyede bir kullanılır.
18. **Ürün defteri:** Tab ile bakılan ürünlerin albümü açılır. Bakılmayanlar gölge olarak görünür.
19. **Test konsolu:** F1 ile açılır, oyunu hızlı denemek içindir. Komutları 4. bölümde.
20. **Bar dolma anı:** Bar %100 olunca konfeti patlar, "Alışveriş başladı!" anonsu yapılır ve kilit açılır.

### Adım 3: Reyonlar ve ürünler

21. **On iki reyon:** Meyve, Sebze, Fırın, Süt ve Kahvaltı, Kasap ve Balık, Dondurulmuş, Atıştırmalık, İçecek, Temel Gıda, Hazır Yemek, Mutfak, Temizlik ve Oyuncak. Her birinde 10 ürün, toplam 120.
22. **Manav terazisi:** Meyve tartıya konur, gramaj ve etiket çıkar.
23. **Karpuz tıklatma:** Karpuza vurulur. Tok ses olgun, tiz ses ham demektir.
24. **Buzdolabı kapağı:** Kapak açılır, içi aydınlanır ve soğuk hava çıkar. Açık unutulursa bip sesi gelir.
25. **Buğulu dondurucu:** Cam buğuludur, silinince içindeki ürünler görünür.
26. **Sıcak ekmek:** Fırından 3 dakikada bir ekmek çıkar, zil çalar, buharı tüter.
27. **Kasap sırası:** Makineden numara alınır, ekranda numara yanınca sıra gelir.
28. **Yumurta kontrolü:** Koli açılır, kırık yumurta varsa başka koli seçilir.
29. **Son tüketim tarihi:** Tarihi geçmiş ürünü bulup görevliye veren 10 puan kazanır.
30. **Arka etiket:** Ürünün arkasında içindekiler ve alerjen uyarısı okunur.

### Adım 4: Büyük market ve grafik

31. **Büyük salon:** 44 x 36 metre, 6 metre tavanlı tek salon. 12 reyon, giriş, kasa alanı ve kafe için yer var.
32. **Sıcak ışıklandırma:** Koyu tavanda uzun sarkıt lambalar, raf içinde LED şeritler, meyve ve fırın üstünde sıcak spotlar vardır.
33. **Parlak zemin:** Cilalı taş zemin ışıkları ve rafları hafifçe yansıtır.
34. **Vitrin:** Girişteki camlardan sokak, ağaçlar ve geçen arabalar görünür.
35. **Kasa alanı:** 6 kasa, ürünleri taşıyan bantlar ve numaralı ışıklı tabelalar.
36. **Reyon tabelaları:** Tavandan sarkan renkli tabelalarda reyon adı ve simgesi yazar, uzaktan okunur.
37. **Fiyat etiketleri:** Her ürünün önünde adı ve fiyatı yazan raf etiketi durur.
38. **Dolu raflar:** Her ürünün arkasında süs kopyaları dizilidir. Kopyalar bara sayılmaz, seçilemez.
39. **Görüntü kalitesi:** Ayarlarda Düşük, Orta ve Yüksek seçilir, oyun kapanmadan değişir.
40. **Gün ışığı:** Vitrinden giren ışık sabah, öğle ve akşam farklıdır.

### Adım 5: Hırsızlık

41. **Cebe atma:** G ile bakılan ürün sweatshirt cebine girer. Bar dolmadan da yapılır.
42. **Cep sınırı:** Cep 8 yer alır, ağır ürün 2 yer kaplar. Dolu cep koşmayı yavaşlatır.
43. **Alarm etiketi:** 100 TL ve üstü ürünlerde etiket vardır, kapıdaki alarmı öttürür.
44. **Etiket sökme:** T basılı tutulunca cepteki etiketler tek tek sökülür. Görülürse suçtur.
45. **Kapı alarmı:** Etiketli ürünle kapıdan geçince alarm çalar, güvenlik peşine düşer.
46. **Markette yeme:** R ile yiyecek ödenmeden yenir. Enerji dolar, boş paketi yerde kalır.
47. **Kasadan para alma:** Kasiyer arkasını dönünce çekmeceden para alınır.
48. **Sepetten araklama:** Dalgın müşterinin sepetinden ürün aşırılır.
49. **Depo malı:** Depodaki pahalı koli açılır, içinden değerli bir ürün çıkar.
50. **Ganimet sayacı:** Çalınanların toplam değeri cep ekranında görünür, sonu belirler.

### Adım 6: Gizlilik ve güvenlik

51. **Görüş alanı:** Güvenlik, müşteri ve kameralar yalnızca önlerini görür, rafın arkasını göremez.
52. **Göz göstergesi:** Biri Ege'yi görüyorsa ekranda göz açılır, kimse görmüyorsa kapanır.
53. **Şüphe çubuğu:** 0'dan 100'e çıkar. 40'ta güvenlik izler, 75'te kovalar. Görülmeyince düşer.
54. **Güvenlik kameraları:** 4 kamera sağa sola döner, gördüğü suçu merkeze bildirir.
55. **Kamerayı kör etme:** Kameraya sprey sıkılır ya da ürün fırlatılır.
56. **Sessiz yürüme:** Eğilince görülme mesafesi yarıya iner.
57. **Kovalama:** Güvenlik koşarak yetişmeye çalışır, izini kaybederse son görülen yere bakar.
58. **Saklanma dolabı:** E ile temizlik dolabına girilir. Kimse görmeden girilirse şüphe hızla düşer.
59. **Yakalanma:** Cep boşaltılır, 200 TL ceza kesilir, itibar düşer. Üçüncüde polis gelir.
60. **İhbar:** Suçu gören müşteri güvenliğe koşup haber verir. Yetişmeden araya girilebilir.

### Adım 7: Vandallık

61. **Ürün fırlatma:** İncelenen ürün sol tıkla fırlatılır, kırılabilen ürün parçalanır.
62. **Rafı süpürme:** X ile rafın bir bölümü yere indirilir.
63. **Sprey boya:** B ile duvara, rafa ve kameraya boya sıkılır.
64. **Cam kırma:** Dondurucu camları kırılır, soğuk hava dışarı taşar.
65. **Televizyon kırma:** Ekranlar çatlar, karıncalanır.
66. **Yangın tüpü:** Köpük bulutu çıkar, içindeki kimse Ege'yi göremez.
67. **Stand devirme:** Promosyon standı itilince üstündekilerle birlikte devrilir.
68. **Tabela düşürme:** Reyon tabelası isabet alınca bir zincirinden sallanır.
69. **Zarar sayacı:** Kırılan ve dökülen her şeyin bedeli toplanır.
70. **Kaos seviyesi:** Zarar arttıkça müşteriler paniğe kapılır ve kaçar.

### Adım 8: İtibar

71. **İtibar puanı:** -100 ile +100 arasında gider gelir, ekranda her zaman görünür.
72. **Beş kademe:** Market Belası, Sabıkalı, Sıradan Müşteri, Sevilen, Market Efsanesi.
73. **İtibar defteri:** Son değişiklikler nedeniyle birlikte yazar: "Teyzeye yardım +8".
74. **Güvenliğin tavrı:** İtibar düştükçe güvenlik daha uzaktan görür ve daha çabuk şüphelenir.
75. **Fiyat farkı:** Market Efsanesi yüzde 10 indirim alır, Market Belası yüzde 20 zamlı öder.
76. **Aranıyor afişi:** İtibar -40'ın altına inince duvarlara Ege'nin afişi asılır.
77. **Selam ya da laf:** Müşteriler itibara göre selam verir ya da söylenir.
78. **İyilik yapma:** Döküleni silmek ve düşen ürünü rafa koymak itibarı artırır.
79. **Zararı ödeme:** Müdüre para verilerek zarar kapatılır, itibarın bir kısmı geri gelir.
80. **Görülmeyen suç:** Kimse görmezse itibar düşmez, ama güvenlik tetikte olmaya başlar.

### Adım 9: Dolandırıcılık ve şaşırtma

81. **Etiket değiştirme:** C ile ucuz ürünün etiketi kopyalanır, pahalı ürüne yapıştırılır.
82. **Sahte anons:** Mikrofondan "Bedava çikolata!" denir, herkes o reyona koşar.
83. **Yangın alarmı:** Düğmeye basılınca herkes çıkışa yürür, 25 saniye kimse bakmaz.
84. **Elektrik şalteri:** Işıklar 30 saniye söner, görüş mesafesi yarıya iner, kameralar kapanır.
85. **Suçu başkasına atma:** Cepteki ürün bir müşterinin sepetine bırakılır, güvenlik onun peşine düşer.
86. **Kılık değiştirme:** Personel odasındaki önlük giyilince çalışanlar 60 saniye şüphelenmez.
87. **Rüşvet:** Güvenliğe 200 TL verilir, şüphe sıfırlanır. Efsane itibarda kabul etmez.
88. **Sahte iade:** Çalınan ürün iade masasında paraya çevrilir. Her seferinde inanma ihtimali azalır.
89. **Sahte bayılma:** 4 ile Ege yere yığılır, kovalayan güvenlik durup yardım çağırır. Günde bir kez işler.
90. **Islıkla oyalama:** Q ile ıslık çalınır, yakındaki güvenlik sese bakmaya gelir.

### Adım 10: Sonlar

91. **Son: Dürüst Müşteri:** Bar dolar, liste ödenir, cep boş ve itibar sıfırın üstündedir.
92. **Son: Market Efsanesi:** Liste ödenir ve itibar 60 ya da üstüdür.
93. **Son: Küçük İşler:** Cepte biraz ganimetle, yakalanmadan çıkılır.
94. **Son: Usta Hırsız:** 1.500 TL ve üstü ganimetle, hiç yakalanmadan çıkılır.
95. **Son: Kıl Payı:** Güvenlik kovalarken kapıdan kaçılır.
96. **Son: Karakol:** Üç kez yakalanınca oyun karakolda biter.
97. **Son: MyPiGross Kapandı:** Zarar 5.000 TL'yi geçince market kepenk indirir.
98. **Son: Sadece Bakıyordum:** 120 ürüne bakılır, hiçbir şey alınmadan çıkılır.
99. **Son: İçeride Kaldı:** Kapanışta hâlâ içeride olan Ege geceyi markette geçirir.
100. **Son: Müdür Ege:** İtibar 80 olunca müdür işi Ege'ye devreder.

### Adım 11: Raf şerefsizlikleri

101. **Şerefsizlik menüsü:** Z ile bakılan ürüne, kişiye ya da eşyaya yapılabilecekler listelenir, sayı tuşuyla seçilir.
102. **Şerefsizlik defteri:** J ile açılır. Yapılanlar işaretlenir, yapılmayanlar ipucuyla görünür. Art arda yapınca puan katlanır.
103. **Isırıp geri koyma:** Üründen bir ısırık alınır, rafa geri konur. Alan müşteri çığlığı basar.
104. **Ezme:** Ekmek ve yumuşak ürünler sıkılıp yamultulur.
105. **Paketini açıp bırakma:** Paket açılır, içindeki rafa dökülür, ürün yerinde bırakılır.
106. **Yanlış reyona bırakma:** Ürün elde taşınıp alakasız bir rafa konur.
107. **Dondurmayı eritme:** Dondurulmuş ürün sıcak rafa bırakılır, 6 saniyede yere akar.
108. **Tarihini değiştirme:** Son kullanma tarihi 1987 yapılır, müşteriler reyondan kaçar.
109. **Komik etiket:** Raf etiketine "Tadı ayak gibi" yazılır.
110. **Son: Baş Şerefsiz:** 40 farklı şerefsizlik yapıp çıkınca müdür kapıyı bizzat açar ve arkasından kilitler.

### Adım 12: Müşteriye yapılanlar

111. **Korkutma:** Müşterinin arkasına sessizce gelip "Böö!" denir, elindekiler havaya uçar.
112. **Yanlış yol tarifi:** Süt soran müşteri oyuncak reyonuna yollanır.
113. **Arabasına gizlice ürün atma:** Müşterinin arabasına en pahalı ürün bırakılır, kasada kıyamet kopar.
114. **Arabasını kaçırma:** Araba bir üst koridora itilir, sahibi arar durur.
115. **Listesini değiştirme:** Müşterinin listesi değişir, 6 kutu lolipop almaya başlar.
116. **Söylenti yayma:** "Süt bitiyormuş!" denir, herkes o reyona hücum eder.
117. **Son ürünü kapma:** Müşteri uzanırken ürün önünden kapılır.
118. **Çocuğu gaza getirme:** Çocuğa oyuncak gösterilir, bütün market ağlama sesini duyar.
119. **Taklit etme:** Birinin arkasından yürüyüp her hareketi taklit edilir.
120. **İftira atma:** Müdüre masum bir müşteri şikâyet edilir, güvenlik onu götürür.

### Adım 13: Kasa şerefsizlikleri

121. **Sıraya kaynak yapma:** Sıradakilerin önüne geçilir, arkadan söylenme sesi yükselir.
122. **"Bir şey unuttum":** Kasa açık bırakılıp gidilir, bütün sıra bekler.
123. **Bozuk parayla ödeme:** Kasiyer 5 kuruşları tek tek sayar, sıra uzar.
124. **Kasada vazgeçme:** Bütün ürünler bantta bırakılıp gidilir.
125. **Banda ürün sokuşturma:** Öndekinin alışverişine fazladan ürün eklenir.
126. **Karpuzu soğan diye tartma:** Terazide yanlış tuşa basılır, etiket ucuz çıkar.
127. **Poşet araklama:** Bütün poşet rulosu cebe girer.
128. **Fişe itiraz:** Kasiyer aynı fişi üç kez baştan kontrol eder.
129. **Ekspres kasayı tıkama:** "En çok 5 ürün" yazan kasaya dolu arabayla girilir.
130. **Zille çıldırtma:** Kasa zili durmadan çalınır, kasiyer sonunda molaya çıkar.

### Adım 14: Gürültü ve panik

131. **Anonsta şarkı:** Mikrofondan bağıra bağıra şarkı söylenir.
132. **Anonsta ayıp ses:** Bütün market aynı anda birbirine bakar.
133. **Müziği bozma:** Market müziği hızlanır ya da ağır çekime girer.
134. **Televizyonu bağırtma:** Bütün ekranların sesi sona dayanır.
135. **Oyuncak korosu:** Raftaki bütün oyuncaklar aynı anda çalıştırılır.
136. **Fiyat okuyucu solosu:** Barkod okuyucuyla bip bip konser verilir.
137. **Koridorda futbol:** Plastik top reyona şutlanır, ne gelirse devirir.
138. **Kapıyla oynama:** Otomatik kapı açılıp kapanmaktan arızalanır.
139. **Koku bombası:** Kaşar sıcakta bekletilir, reyon boşalır.
140. **Kapsül makinesini tekmeleme:** İki tekmede bir kapsül düşer, üçüncüde alarm öter.

### Adım 15: Düzeni bozma

141. **Islak zemin levhasını kaçırma:** Levha kuru yere konur, ıslak yerden geçen kayar.
142. **Tuvalet kâğıdı serme:** Rulo koridor boyunca açılır.
143. **Un karı:** 2 kiloluk un patlatılır, reyona kar yağar.
144. **Balon salma:** Balonlar tavana kaçar, çocuklar peşine düşer.
145. **Klimayı bozma:** Market 45 dereceye çıkar, herkes dondurma reyonuna yığılır.
146. **Dolap kapağını açık bırakma:** Soğuk kaçar, dolap bipler, ürünler terler.
147. **Sahte kampanya afişi:** "Her şey 1 TL" afişi asılır, kasada kavga çıkar.
148. **Arabalarla kapı kapatma:** Alışveriş arabaları çıkışın önüne dizilir.
149. **Tadım standını bitirme:** Bütün peynir küpleri tek başına yenir.
150. **Kediyi balığa salma:** Market kedisi balık reyonuna çağrılır.

### Adım 16: Sepet ve alışveriş arabası

151. **Sepet:** Girişten alınır, en fazla 10 ürün taşır.
152. **Araba sürme:** Araba itilir, döner ve hızlanınca zor durur.
153. **Jetonlu araba:** Araba 1 TL ile zincirinden çıkar.
154. **Bozuk teker:** Bazı arabalar sürekli sağa çeker ve gıcırdar.
155. **Arabayla kayma:** Hızlanıp arabanın arkasına binilir ve kayılır.
156. **Yuvarlanan ürünler:** Arabadaki ürünler gerçek gibi sallanır ve yuvarlanır.
157. **Rafa geri koyma:** Vazgeçilen ürün rafına konur. Yanlış rafa konursa görevli homurdanır.
158. **Ağırlık:** Araba doldukça ağırlaşır, dönmesi zorlaşır.
159. **Kırılan ürünler:** Cam kavanoz düşerse kırılır, yer kirlenir ve bedeli hesaba eklenir.
160. **Arabayı park etme:** Araba yerine bırakılınca 1 TL geri gelir.

### Adım 17: Marketteki eşyalar

161. **Otomatik kapı:** Yaklaşınca açılır, uzaklaşınca kapanır.
162. **Işık şalteri:** Reyonların ışığı açılıp kapanır. Karanlıkta müşteriler söylenir.
163. **Anons mikrofonu:** Ege hoparlörden anons yapar, müşteriler dönüp bakar.
164. **Fiyat okuyucu:** Ürünün barkodu okutulur, güncel fiyat ekranda çıkar.
165. **Kahve makinesi:** Bardak konur, içecek seçilir. Kahve 30 saniye hız verir.
166. **Jetonlu at:** 1 TL ile sallanır ve müzik çalar. Ege binebilir.
167. **Televizyon duvarı:** Kumandayla kanal ve ses değişir.
168. **Tekerlekli merdiven:** İtilip üst raflara çıkmak için kullanılır.
169. **Kayıp eşya kutusu:** Bulunan eşya bırakılır, sahibi gelince ödül verir.
170. **Emanet dolabı:** 4 haneli şifreyle açılır, içine eşya konur.

### Adım 18: Fizik ve komik olaylar

171. **Devrilen raf ürünleri:** Çarpınca ürünler raftan düşer.
172. **Konserve kulesi:** En alttaki konserve çekilirse kule yıkılır.
173. **Islak zemin:** Islak yerde koşan kayar. Sarı uyarı levhası yer değiştirir.
174. **Paspas:** Dökülenler silinir, temizledikçe puan gelir.
175. **Uçan balon:** İpi bırakılan balon tavana yapışır.
176. **Reyonda bowling:** Oyuncak top kola şişelerine yuvarlanır, devrilenler sayılır.
177. **Cips patlatma:** Paket fazla sıkılırsa patlar, cipsler etrafa saçılır.
178. **Muz kabuğu:** Yere atılan kabuğa basan müşteri ya da Ege kayar.
179. **Raf düzeltme:** Düşen ürünler yerine dizilir, raf tamamlanınca puan gelir.
180. **Dağınıklık ölçer:** Market çok dağılırsa güvenlik uyarmaya gelir.

### Adım 19: Müşteriler ve çalışanlar

181. **Gezen müşteriler:** Rafları dolaşır, ürün alır, birbirine yol verir.
182. **Kasiyer:** Selam verir, yavaş ya da hızlı çalıştığı günler olur.
183. **Reyon görevlisi:** Boşalan rafı doldurur. Sorulursa ürünün yerini tarif eder.
184. **Güvenlik görevlisi:** Reyonlarda devriye gezer, gürültüye bakmaya gelir, şüphe artınca Ege'yi izler.
185. **Müdür:** Günün görevlerini verir, akşam değerlendirir.
186. **Kaybolan çocuk:** Çocuk elinden tutulup ailesine götürülür.
187. **Yardım isteyen teyze:** Üst raftaki ürünü ister, karşılığında kupon verir.
188. **Tadım standı:** Peynir ya da kek tattırır. Üçüncü turda görevli Ege'yi tanır.
189. **Konuşma seçenekleri:** Kişilerle konuşurken 2 ya da 3 cevaptan biri seçilir.
190. **Dedikodu:** Müşteriler altın ürünlerin ve güvenliğin nerede olduğunu fısıldar.

### Adım 20: Görevler ve mini oyunlar

191. **Alışveriş listesi:** Bar dolunca rastgele 8 ürünlük liste gelir. L ile bakılır.
192. **Yemek tarifi:** Menemen, pankek ya da çilekli pasta için gereken ürünler bulunur.
193. **Günlük görevler:** Her gün 3 küçük görev: "5 karpuza vur" gibi.
194. **Zamana karşı:** Liste 3 dakikada tamamlanırsa altın madalya verilir.
195. **Kasiyer ol:** Ege kasaya geçip barkod okutur, hızlı olan bahşiş alır.
196. **Poşetleme:** Ağırlar alta, yumurta üste. Yanlış dizilen poşet yırtılır.
197. **Fiyat tahmini:** Ürünün fiyatı tahmin edilir, yakın tahmin puan verir.
198. **Yanlış raf avı:** Yanlış yere konmuş 5 ürün bulunur.
199. **Araba yarışı:** Koridorlarda süre tutulan bir tur atılır.
200. **Altın ürünler:** Markete 10 gizli altın ürün saklanır. Üstteki bara sayılmazlar.

### Adım 21: Kasa ve para

201. **Bütçe:** Ege 1.000 TL ile başlar. Arabadaki toplam ekranda görünür.
202. **Kasa sırası:** En kısa sıra seçilir, önüne geçmek isteyenler çıkar.
203. **Kendin öde kasası:** Barkod okutulur, arada bir "Beklenmeyen ürün" diye takılır.
204. **Nakit ya da kart:** Kartta şifre girilir, nakitte para tezgâha konur.
205. **Para üstü kontrolü:** Kasiyer bazen yanlış para verir, fark edip söylersen puan gelir.
206. **İndirim etiketi:** Her gün 5 üründe sarı etiket çıkar.
207. **Kupon kesme:** Broşürden kupon kesilir, kasada kullanılır.
208. **PiKart:** Marketin puan kartı. Biriken puan indirime dönüşür.
209. **İade masası:** Fişi olan ürün geri verilir, para iade edilir.
210. **Fiş:** Alışveriş sonunda ürünleri ve toplamı gösteren fiş çıkar.

### Adım 22: Yaşayan market

211. **Saat:** Market 09.00'da açılır, 22.00'de kapanır. Bir gün 15 dakika sürer. Bilgisayarda gün 25 dakika sürer.
212. **Kapanış anonsu:** 21.45'te anons yapılır, ışıklar sırayla söner.
213. **Elektrik kesintisi:** Ara sıra ışık gider, Ege el fenerini açar.
214. **İndirim çılgınlığı:** Bir ürün 2 dakika yarı fiyatına düşer, herkes oraya koşar.
215. **Hava durumu:** Yağmurlu günde giriş ıslanır, şemsiye standı çıkar.
216. **Market müziği:** Her reyonda müzik biraz değişir.
217. **Ortam sesleri:** Kasa bipleri, dolap uğultusu, araba sesleri yakınlığa göre duyulur.
218. **Gizli depo:** Kartla girilir, içinde kutu labirenti ve altın ürün vardır.
219. **Market kedisi:** Raflarda dolaşır, sevilince mırlar, bazen ipucu gösterir.
220. **Mevsim süsleri:** Yılbaşı, yaz ve okul dönemi için farklı süsler asılır.

### Adım 23: Ege Şen

221. **Ege'nin yorumları:** Ürünlere bakınca kısa ve komik yorum yapar. Bar %25, %50 ve %75 olunca da konuşur.
222. **Kıyafet:** Mont, şapka, gözlük ve ayakkabı seçilir.
223. **Ayna:** Girişteki boy aynasında Ege kendini görür.
224. **Hareketler:** 1, 2, 3 ve 4 ile el sallar, dans eder, alkışlar, omuz silker.
225. **Açlık:** Zamanla karnı guruldar, tadım standı ya da simit iyi gelir.
226. **Telefon:** Mesajlar, alışveriş listesi ve notlar buradadır. Arkadaşları komik istekler yollar.
227. **Fotoğraf modu:** P ile kamera serbest kalır, resim bilgisayara kaydedilir.
228. **Yetenekler:** Seviye atladıkça hızlı bakış, güçlü kol ya da pazarlık seçilir.
229. **Ruh hali:** Uzun sıra canını sıkar, indirim sevindirir. Yürüyüşü ve yorumları değişir.
230. **Lakap:** İtibara göre lakabı değişir: Ege Abi, Şüpheli Ege, Bela Ege gibi.

### Adım 24: Büyük vurgunlar

231. **Karaborsacı:** Otoparktaki adam çalınan malı alır, daha iyi fiyat verir.
232. **Suç ortağı:** Bir müşteri yardım eder: biri oyalar, biri çalar.
233. **Kasa dairesi:** Müdür odasındaki kasa üç ipucuyla açılır.
234. **Kamera odası:** Kayıtlar silinir, geçmiş şüpheler temizlenir.
235. **Müdürün anahtarı:** Cebinden alınır, kilitli kapıları açar.
236. **Altın ürün vurgunu:** 10 altın ürünün hepsi tek günde çalınır.
237. **Sahte müfettiş:** Takım elbiseyle denetim yapılır, bedava ürün istenir.
238. **Kamyon kaçırma:** Yük rampasındaki kamyona koli yüklenir.
239. **Rakip hırsız:** Markette bir hırsız daha vardır, önce o alırsa suç Ege'ye kalır.
240. **Son vurgun:** Hazırlıkların hepsi bitince tek gecelik büyük soygun açılır.

### Adım 25: Menü, kayıt ve ayarlar

241. **Ana menü:** MyPiGross tabelası, Başla, Devam Et, Ayarlar ve Çıkış.
242. **Duraklatma:** Esc oyunu durdurur, menüyü açar.
243. **Otomatik kayıt:** Her 60 saniyede ve çıkışta kaydeder.
244. **Üç kayıt yeri:** Farklı oyunlar ayrı saklanır, üzerinde bar yüzdesi yazar.
245. **Ayarlar:** Ses, müzik, fare hızı, tam ekran ve görüntü kalitesi.
246. **Tuş değiştirme:** Bütün tuşlar menüden değiştirilir.
247. **Başarımlar:** 20 rozet: "Karpuz Uzmanı", "Bowling Kralı" gibi.
248. **Rekorlar ve son albümü:** En iyi skorlar ve görülen sonlar saklanır. Görülmeyen sonlar gölge olarak durur.
249. **Erişilebilirlik:** Büyük yazı, renk körü dostu renkler, kamera sallantısını kapatma.
250. **Öğretici:** İlk 2 dakikada tuşları oynatarak gösterir, istenirse atlanır.

### Adım 26: Mahalle

251. **Mahalleye çıkış:** Market kapısı sokağa açılır, gün bitmez. İki cadde, 18 ev, dükkânlar, park, karakol, hastane.
252. **Trafik:** Sekiz araç şeritlerinde gider, önüne çıkana ve öndeki araca göre durur, bekleyince korna çalar.
253. **Trafik ışığı:** Kavşakta ışık değişir, araçlar kırmızıda durur.
254. **Otobüs durağı:** Gün artık buradan bitirilir: otobüse binince son gelir.
255. **Harita:** M ile kuşbakışı harita: yerler, polisler ve Ege.
256. **Zula:** Evine girince cepteki ganimet yatağın altına saklanır, yakalansan da gitmez.
257. **Karanlık Cemal:** Arka sokaktaki adam ganimeti yüzde 70'ine satın alır.
258. **Gece:** Saat 18.00'den sonra hava kararır, sokak lambaları yanar.
259. **Scooter:** 25 TL'ye kiralanır, koşmaktan hızlıdır, E ile inilir.
260. **Park:** Dilek çeşmesi, kurucu müdür heykeli, salıncak, güvercinler, banklar ve top sahası.

### Adım 27: Mahalleliler ve polis

261. **Mahalleli:** 12 kişi sokakları gezer; tavlacılar, simitçi, yolcular ve çocuklar yerindedir.
262. **Polis:** İki polis devriye gezer. Şüphe 75'i geçince kovalar, izini kaybedince vazgeçer.
263. **Karakol:** Mahallede yakalanan karakolun önüne bırakılır. Ceza ve üç hak kuralı aynıdır.
264. **Mahallenin öfkesi:** Görülen her şerefsizlik öfkeyi artırır, zamanla ve iyilikle azalır.
265. **Uçan terlik:** Teyzeler, öfke büyüyünce herkes terlik atar. İsabet ederse enerji düşer.
266. **Çay molası:** Kahvede çay içince enerji dolar, 10 dakika geçer.
267. **Dilek çeşmesi:** 1 TL atıp dilek tutulur.
268. **Kayıp kedi Paşa:** Panodaki ilanın kedisini bulana 100 TL ve itibar.
269. **Çöpü toplamak:** Devrilen çöp toplanınca itibar gelir, öfke azalır.
270. **Mahalleden sürgün:** Öfke 100 olunca oyun bu sonla biter.

### Adım 28-30: Mahalle şerefsizlikleri

271. **Zile basıp kaçma:** Kapının yanındaki düğme çok davetkâr.
272. **Postaları karıştırma:** Komşular birbirini daha iyi tanısın.
273. **Bahçe cücesi kaçırma:** O da gezmek ister.
274. **Çamaşırları pembeleme:** İpteki beyazlar çok sıkıcı.
275. **Çöp kutusu devirme:** Kediler teşekkür edecek.
276. **Hortumu açık bırakma:** Bahçeler susamış.
277. **Çime yazı yazma:** Çim makinesi kalem gibidir.
278. **Cama yumurta atma:** Kahvaltı servisi.
279. **Araba alarmı öttürme:** Kaportaya hafifçe yaslan.
280. **Egzoza patates sokma:** Pof!
281. **Lastik indirme:** Fısss.
282. **Cama “BENİ YIKA” yazma:** Toz da bir tuvaldir.
283. **Sahte park cezası yazma:** Resmî görünsün yeter.
284. **Trafik ışığını bozma:** Direğin yanındaki gri kutu.
285. **Yolu konilerle kapatma:** Turuncu olan her şey resmîdir.
286. **Yön tabelasını çevirme:** Kütüphaneyi arayanlar kaleyi bulsun.
287. **Çeşmeye deterjan dökme:** Park köpük partisi ister.
288. **Dilek paralarını toplama:** Dilekler sende kalsın, bozukluklar da.
289. **Güvercinleri kaldırma:** Koş ve olacakları izle.
290. **“Boyalıdır” yazısını sökme:** Çizgili pantolon modası.
291. **Çocuğun salıncağını kapma:** Sıra senin (değil).
292. **Heykele külah takma:** Kurucu müdürün başı üşüyor.
293. **Topu çatıya atma:** Çocuklar yukarı baksın.
294. **Tavla taşlarını karıştırma:** Tam da mars oluyordu.
295. **Çaya tuz atma:** Şeker de beyaz, tuz da.
296. **“Hat iptal oldu” deme:** Durakta bekleyen saflar.
297. **İpe bağlı para bırakma:** Eğilsinler, çek.
298. **Scooter kaçırma:** Kiralamak zorunda mısın?
299. **Simitçiden simit aşırma:** Başka yere baktığı an.
300. **Karakola 20 pizza söyleme:** Köşedeki telefon kulübesi.
301. **Polisin şapkasını kapma:** Arkadan yaklaş.
302. **Polis arabasının sirenini açma:** Mavi ışık bedava.
303. **Yanlış adres tarifi:** “Dağdan düz çık, sağda”.
304. **Sahte su kesintisi ilanı:** Kovalar hazır mı?
305. **Kedi ordusu kurma:** Kedilere ne fısıldarsan fısılda.

### Adım 31-32: Emre Bayhan'ın fırınındaki şerefsizlikler

306. **Tezgâhtan simit çalma:** Emre arkasını dönünce.
307. **Simidi ısırıp geri koyma:** Kalite kontrol.
308. **Hamura bütün mayayı boca etme:** Bir paket yetmez.
309. **Fırını 900 dereceye açma:** Daha hızlı pişer.
310. **Tuzla şekeri değiştirme:** İkisi de beyaz, kim bilecek.
311. **Un çuvalını patlatma:** Kar yağsın.
312. **Susamı yere dökme:** Her tanesi minik bir paten.
313. **Emre'nin oklavasını saklama:** Kovalayacak bir şeyi kalmasın.
314. **Börek tepsisini devirme:** Kat kat yerde.
315. **Fırının kasasından bozukluk alma:** Emre arkasını dönünce.
316. **Tabelanın harfini düşürme:** Bir harf çok şey değiştirir.
317. **Veresiye defterini karıştırma:** Herkes herkese borçlu olsun.
318. **Pastaya yüz gömme:** Üstünde “Mutlu Yıllar” yazıyor.
319. **Emre'nin şapkasına un doldurma:** Selam verince görür.
320. **“KAPALI” levhasını çevirme:** Fırında tatil ilanı.

### Adım 33: Emre Bayhan

321. **Emre Bayhan Fırını:** İçine girilen fırın: taş ocaklar, tezgâh, vitrin. Emre tezgâhta durur, arada ocağa döner.
322. **Oklavayla kovalama:** İki kez görülen kovalanır. Yakalanan kafasına un yer, 50 TL öder, kapı önüne konur.
323. **Kovulma:** Kovulan 45 saniye içinde dönerse Emre yine kovalar. Özür dileyince affeder.
324. **Tepsi işi:** Ocaktan tezgâha tepsi taşımak 30 TL ve Emre'nin gönlünü kazandırır.
325. **Fırının çırağı:** Üç tepsiden sonra Emre çıraklık teklif eder, kabul edilirse bu son gelir.

### Adım 34: Doktor Doom'un kalesi

326. **Dağ yolu:** Mahallenin sonundan başlayan virajlı yol kaleye çıkar.
327. **Kale:** Surlar, kuleler, avlu ve taht odası.
328. **Doom'un günü:** Gerçek insan oranlı, çelik zırhlı ve sallanan pelerinlidir. Tahtında uyur, uyanınca kaleyi gezer, gürültüye gider. Uyurken yanından geçilir.
329. **Doom affetmez:** Doom görürse anında küle çevirir. Kaçma şansı yoktur; arkasından, sütun ve fıçı arkasından geçmek gerekir.
330. **Hastane:** Küllerden hastanede uyanılır, cep ve 100 TL gider. İstenirse gün Doom'un Gazabı sonuyla biter.
331. **Doombotlar:** Üç robot nöbet tutar, görünce bağırıp Doom'u çağırır.
332. **Fıçıya saklanma:** Avludaki turşu fıçılarına girilir.
333. **Doom maskesi:** Takınca 40 saniye Doom Ege'yi ikizi sanır.

### Adım 35: Kaledeki şerefsizlikler

334. **Doom'un ziline basıp kaçma:** Kaç, ama gerçekten kaç.
335. **Portreye bıyık çizme:** Zaten bir şey eksikti.
336. **Doom'un tahtına oturma:** Rahat mı diye bakıyordum.
337. **Tahta osuruk yastığı koyma:** Bir sonraki oturuşta.
338. **Pelerini pembe yıkama:** 60 derecede, kırmızı çorapla.
339. **Yedek maskeyi çalma:** Takınca robotlar selam durur.
340. **Doom'un kurabiyelerini yeme:** Kavanozda “DOKUNAN YANAR” yazıyor.
341. **Kaleye market bayrağı çekme:** MyPiGross burada da şube açtı.
342. **Mancınıkla karpuz atma:** Nişan alınmış zaten.
343. **Doombot'u dans moduna alma:** Sırtındaki düğme.
344. **Kırmızı düğmeye basma:** Üstünde “ASLA” yazıyor.
345. **Doom'un hazinesini tırtıklama:** Bir avuçtan kim ne anlar.
346. **Doom heykeline poşet geçirme:** Poşet ister misiniz?
347. **Doom'un günlüğünü hoparlörden okuma:** “Sevgili günlük, bugün yine yalnızım”.
348. **Kazana ketçap dökme:** Plan sosu tutmadı.

### Adım 36: NPC zekâsı ve tamamlayıcılar

349. **Claude ya da Codex:** Ayarlarda NPC zekâsı seçilir: Kapalı, Claude, Codex. API anahtarı istenmez, bilgisayardaki program ve hesap kullanılır.
350. **Bağlantıyı dene:** Düğme bağlantıyı yoklar, sorunu düz Türkçe söyler.
351. **Yazışma:** Birine bakıp Y'ye basınca yazarak konuşulur. Cevap pencerede ve başının üstünde görünür.
352. **Kişilikler:** Herkesin kendi karakteri vardır, o anki itibarını ve yaptıklarını bilir.
353. **Söz dinleyen NPC:** Cevaba göre affeder, şüphelenir, ikram eder, sır verir, kovalar. Yalnızca oyunun izin verdiklerini, günde bir kez.
354. **Kapalı araçlar:** Programlar dosya, komut, tarayıcı ve bilgisayar kullanma araçları kapalı açılır. Yazılan metin komuta karışmaz.
355. **Hazır cevaplar:** Bağlantı kapalı ya da bozuksa hazır cevaplarla konuşulur.
356. **Doom'u delirten:** Kalede 10 çeşit şerefsizlik yapıp eve dönenin sonu.
357. **Mahallenin sesleri:** Çeşme, güvercinler, kornalar ve satıcılar.
358. **Yer adı:** Ekranda bulunulan yer, kalede Doom'un uyanık olup olmadığı yazar.
359. **Kapıda kıl payı:** Güvenlikten kaçıp ganimetle sokağa çıkmak Kıl Payı sonunu açar.
360. **Mahallenin kaydı:** Zula, öfke, ölüm sayısı ve Emre'nin dostluğu kayda girer.

## 7. Bekleyen fikirler

İlk plandan 250'ye sığmayanlar. Yer açılınca eklenebilir: Kafe köşesi, Barista, Tost yapma, Meyve suyu sıkma, Dondurma külahı, Salata barı, Pizza fırını, Tepsi taşıma, Günün menüsü, Masa toplama, İş başvurusu, Raf dizme, Etiket basma, Depo sayımı, El arabası, Ürün bulma, Temizlik turu, Şişe iade makinesi, Maaş günü, Ayın elemanı, El barkod okuyucu, Akıllı araba ekranı, Kapsül makinesi, Koleksiyon rafı, Uzaktan kumandalı araba, Market haritası, Telsiz, Cam silme, Kulaklık, Not defteri, Ünlü aşçı, Doğum günü, Kayıp cüzdan, Yangın tatbikatı, Su borusu, İçeri giren kuş, Sürpriz kupon, Denetim günü, Çekiliş, Şaşkın robot süpürge, Müdavimler, İstek balonu, Dostluk, Rakip alışverişçi, Yorum panosu, Kasa sohbeti, Yön tarifi, Birlikte fotoğraf, Hediye, Hafıza kartları, Koli yerleştirme, Gölgeden tanıma, Kasiyer yarışı, Karpuz parkuru, Konserve kulesi yapma, Balon avı, Doğru tartı, Saklambaç, Bilgi yarışması, Seviye, Rütbe, Haftalık takvim, Zorluk, Serbest mod, Yeni Oyun+, İstatistikler, Ege'nin odası, Jenerik, Gece turu.
