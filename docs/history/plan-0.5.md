# Steam Pirates | Tasarım ve geliştirme planı

**18 Aralık 2026 · Sürüm 0.5 · 3. hafta**  
Godot 1 Grubu · PC · Godot 4.8 · [Oyun deposu](https://github.com/MehmetEmreAksu/Steam-Pirates)

Her toplantıda önce **Sıradaki deneme** bölümünü okuyun. Deneme bittikten sonra sonucu, sorumluyu ve değişen kararları en alttaki günlüğe ekleyin. Ekip bir öneriyi benimsediğinde durumunu güncelleyin. Yapılacaklar yalnızca oyunda doğrulandıktan sonra işaretlensin.

## Ortografik harita deneyi · 0.5

| Sürüm | Başlangıç | Görev |
|---|---|---|
| main | scenes/route.tscn | Katmanlı 2D ana oyun. Mevcut pixel art varlıkları korunur. |
| prototype/isometric-world | scenes/ortho.tscn | Ayrı Git çalışma ağacında ortografik kamera, üç farklı ada yüksekliği, dönen 3D gemi ve parçacıklarla buhar. |

**2.5D kararı** — Kamera yaklaşık 33° aşağı bakıyor. Perspektif küçülmesi yok. Oynanışta iki koordinat var. Haritadaki (x, y), 3D sahnede (x / 42, 0, y / 42) noktasına dönüşür. Ada yüzeyine tıklama adanın yüksekliğinde hesaplanır. Diğer tıklamalar sabit uçuş düzlemine düşer. Uçuş yüksekliğini oyuncu kontrol etmez.

### Sorumluluklar

- scripts/world/flight.gd hız, hedef ve harita sınırlarını yönetir.
- scripts/world/navigation.gd liman konumları, yaklaşma noktası, varış ve bölge seçimini tutar. Sahne düğümlerine erişmez.
- scripts/ui/route_hud.gd mini harita seçimini sinyalle bildirir. Aynı tıklamanın dünyaya geçmesini engeller.
- scripts/world/route.gd 2D girdi ile görünümü bağlar. landscape.gd arka plan ve adaları, ship_view.gd gemi ve buharı çizer.
- Deneme dalında scripts/ortho/chart.gd ekran koordinatlarını dönüştürür. airship.gd ve island.gd modelleri, geometry.gd temel şekilleri üretir. Model ve renkler geçicidir.

### Sekiz haftalık kapsam

Dördüncü haftada savaş kurallarını iki koordinatla geliştir. Önce aynı rota üzerinde iki sürümde hedef seçimini, dönüşü ve geminin adalar önünde okunmasını karşılaştır. En fazla bir geliştirme günü ayır. 3D görünüm seçilirse yalnızca o görünümü sürdür. Karar gecikirse 2D ile devam et. Altıncı hafta hedefi değişmedi.

Görünümü daha sonra değiştirmek kamera, efektler, varlıklar ve ekran seçimi için yeniden çalışma gerektirir. Gerçek irtifa eklemek ayrıca rota bulma, çarpışma, düşman kararları, menzil ve kayıt biçimini etkiler. İlk demoda irtifa görsel kalır. Adalar engel oluşturmaz. 3D denemede gemi adaların içinden geçebilir. 3D bulut hacimleri ve serbest irtifa uygulanmadı.

**Doğrulama** — tests/flight_test.gd ve tests/navigation_test.gd ortak uçuş ve varış senaryolarını kapsar. Deneme dalında tests/chart_test.gd üç ada, serbest tıklama, sağ tık ve mini haritayı sınar. tests/preview.gd iki bölgeyi görüntüler. Savaş ve ticaret yeni haritaya henüz bağlanmadı.


## İlk oynanabilir deneme | Gökyüzü rotası

[Godot projesi](../../project.godot) artık Steam-Pirates deposunda. Ana sahne [route.tscn](../../scenes/route.tscn). Mehmet yazılımı ve genel incelemeyi üstleniyor, görsel tasarıma da destek verebilir.

- [x] Serbest uçuş, fareyle rota değiştirme, sağ tıkla durma, küçük harita ve bölgesel ışık geçişi.
- [ ] Günışığı Limanı → Rüzgâr İskelesi → Kül Tersanesi rotasını dene. Varış ve yön değişimi okunuyor mu? Adalar şimdilik geçilebilir.
- [ ] Görsel değerlendirmeden sonra grafik ekibinden önce Rüzgâr İskelesi için yel değirmenli bir siluet iste. Şu anda başlangıç limanı çizimi tekrar kullanılıyor. Gemi iki yöne bakıyor. Sekiz yön ve görünür yükseltmeler sonraki işler.

## Sıradaki deneme | 20 Aralık Pazar

**Bir turda hem manevra yapıp hem ateş edebilmek, buharı harcamaya değer bir karar yaratıyor mu?** Önce kâğıtta iki kişiyle deneyin. Biri korsanın niyetini açıklasın, diğeri kaptan olsun. Aynı karşılaşmayı önce sabit mesafede, sonra serbest konum seçimiyle oynayın. Oyuncunun hangi turda neden karar değiştirdiğini kaydedin.

- [ ] İki sürümde kalan canı, tur sayısını ve kullanılmayan komutları yazın.
- [ ] Oyuncu, menzil değişince beklenen hasarın nasıl değişeceğini tahmin edebiliyor mu?
- [ ] Her tur aynı manevra kazanıyorsa maliyeti veya düşman davranışını değiştirin. Hareket kararları etkilemiyorsa ilk sürümden çıkarın.
- [ ] Görsel deneme için aynı ada ve gemiyi küçük harita ölçeğinde ve savaş yakınlığında karşılaştırın.

## Tasarım kararları

| Konu | Durum | Karar veya aday |
|---|---|---|
| Ana döngü | GDD hedefi | Seyahat → ticaret veya savaş → gelir → gemi geliştirme → boss |
| Ticaret | Kullanıcı tercihi | Her adanın ürün fiyatı sabit. Kargo kapasitesi sınırlı. |
| Seyahat | İlk tercih | Sol tıkla hedef belirle, yeni tıkla rotayı değiştir, hedefte dur. |
| Savaş | GDD hedefi | Sıra tabanlı saldırı ve savunma. İlk karşılaşma bire bir. |
| Buhar | Benimsenen fikir | Silah, savunma ve motor ortak kaynağı kullanır. Sayılar denenecek. |
| Görsel yön | Teknik tercih | Katmanlı 2D ana sürüm ile ortografik deneme karşılaştırılacak. |
| Savaş sunumu | İlk deneme | Haritada serbest konum seçimi. Haritayı durdur, iki gemiye yaklaş, arayüzü aç. Mevcut yandan görünümü yedekte tut. |
| İlerleme | Kararlaştırıldı | Altıncı haftada tek gemi ve görünür yükseltmeler. İkinci gövde demo sonrasında değerlendirilecek. |
| Yenilgi | Açık | Öneri olarak son limana dön, gövdeyi onar, kalıcı geliştirmeleri koru. |

## Savaş deneyi

Başlangıçta oyuncu 60 can, korsan 60 can, mesafe orta, oyuncu 5/8 buhar. İlk turdan sonra her tur başında 3 buhar yenilenir. Aşağıdaki sayılar yalnızca deneme içindir.

1. Korsan sıradaki atışını ve tehlikeli atış alanını haritada gösterir. Üç menzilde vereceği hasar görünür.
2. Kaptan isterse 2 buhar karşılığında hareket çemberi içinde geçerli herhangi bir noktayı fareyle seçer. Yerinde kalmak ve önizleme ücretsizdir.
3. Kaptan tek ana komut seçer. Manevra ve komutun toplam maliyeti mevcut buharı aşamaz.
4. Onayla birlikte gemi seçilen noktaya gider, mesafe güncellenir ve oyuncu komutu uygulanır. Korsan batmışsa ateş edemez. Aksi hâlde yeni mesafeden karşılık verir.
5. Zafer veya yenilgi varsa karşılaşma bir kez sonuçlanır. Aksi hâlde yeni tura geçilir. Savunma yalnızca o tur sürer.

| Komut | Buhar | Yakın | Orta | Uzak |
|---|---:|---:|---:|---:|
| Saçma topu | 3 | 24 | 12 | 4 |
| Standart top | 2 | 12 | 14 | 10 |
| Uzun namlulu top | 4 | 6 | 16 | 22 |
| Savunma | 1 | Gelen hasarı 12 azaltır | Aynı | Aynı |
| Kazanı besle | 0 | 2 buhar ekler | Aynı | Aynı |

Korsan sırasıyla saçma (24/12/4), uzun namlu (6/16/22) ve normal top (12/14/10) kullanır. Üç turdan sonra dizi tekrarlanır. Bu sıra iki denemeyi karşılaştırmayı kolaylaştırır.

**Örnek ilk tur** — Ortada kalıp standart top kullanırsan 14 vurur, 12 alır ve 3 buhar saklarsın. Uzaklaşıp standart top kullanırsan 10 vurur, 4 alır ve 1 buhar saklarsın. Sonraki tur korsan uzun namluya geçeceği için uzakta kalmanın riski artar.

### Serbest manevra nasıl çalışır?

- Savaş başlayınca seyahat hedefi silinir. Diğer korsanlar durur. Kamera iki gemiyi ve hareket alanını çerçeveler. Savaşan gemiler dünya konumlarını korur.
- Kâğıtta 1 cm oyunda 40 dünya birimini temsil etsin. Gemiler 4 cm arayla başlasın. Oyuncu her tur kendi çevresinde 3 cm yarıçaplı bir dairenin içinde herhangi bir noktayı seçebilir. Izgara yoktur.
- Yakın, orta ve uzak yalnızca hasar hesaplama aralıklarıdır. Yeni noktadan düşmana mesafe 3 cm veya daha azsa yakın, 6 cm veya daha azsa orta, 9 cm veya daha azsa uzak sayılır. İlk testte 9 cm dışına çıkılamaz.
- Harita sınırını aşan, başka bir gemiyle çakışan veya adanın içinden geçen düz rotalar seçilemez. Fare hareket ettikçe hayalet gemi, buhar bedeli ve beklenen hasar gösterilir. Sağ tık seçimi iptal eder.
- Yönü anlamlı kılmak için korsanın her üçüncü atışı turun başındaki oyuncu konumuna kilitlenen 2 cm genişliğinde bir şerit olsun. Şeridin dışına çıkmak atışı boşa çıkarır. Diğer iki atış gemiyi takip eder. Böylece her tur yana kaçmak çözüm olmaz.
- Savaş bittiğinde oyuncu son konumundan seyahate devam eder. Yeni rota vermeden hareket başlamaz. İlk denemede korsan sabit kalır. Sürekli uzak durarak kazanmak mümkünse korsana yaklaşma hamlesi eklemeyi deneyin.

## Görsel deneme ve Blender

İlk sürümde dünya Node2D olarak kalır. Tıklanan hedefe doğru gemi yumuşakça yönelir, hızlanır ve varırken yavaşlar. Hareket açısı süreklidir. Sadece görsel en yakın sekiz yönden birine yuvarlanır. Mevcut 2D haritada uzak bulutlar, adalar ve öndeki sis farklı hızlarda kayar. Ada altındaki gölge, geminin hafif salınımı ve önden geçen ince bulutlar yüksekliği hissettirir. Gemi gövdesini ekranda düz bir resim gibi döndürmek yerine yönüne uygun kareyi göster.

| Deneme | Üretim yolu | Karar ölçütü |
|---|---|---|
| Katmanlı 2D | Mevcut çizimle ölçeği dene, ardından sekiz yönü kontrol et | Tıklanan yön anlaşılır mı, yakınlaşınca pikseller tutarlı mı? |
| Blender → sprite | Tek özgün model, sabit ortografik kamera, eşit açılarda saydam kareler, ortak merkez | 16 yönlü dönüş belirgin iyileşiyor mu? Yükseltmeler yeniden üretilebiliyor mu? |
| Canlı 3D gemi | 2D haritada ayrı bir SubViewport içinde tek modeli çiz | Akıcı dönüş ve hareketli parçalar ek kurulum maliyetine değiyor mu? |

Blender modeli seçilirse kaynak model ve üretim betiği saklanır. Her açıda aynı kamera, ışık, ölçek ve merkez kullanılır. Yeni gövde ve parçalar aynı işlemle tekrar üretilebilir.

## Adalar, ticaret ve ilerleme

Önerilen ilk rota üç adadan oluşur. Fiyatlar örnektir. Başlangıçta 40 para ve 4 kargo yeri verilir. Aynı adada alış ve satış fiyatı eşittir.

| Ada | Kömür | Gıda | Makine | Kimlik |
|---|---:|---:|---:|---|
| Maden iskelesi | 8 | 18 | 26 | Ucuz yakıt |
| Bahçe adası | 16 | 7 | 30 | Gıda üretimi |
| Tersane | 20 | 15 | 14 | Gemi ustası |

**İlk hedef** — Madenden 4 kömür alıp tersanede satmak 48 para kazandırır. Dördüncü kömür teslim edilince usta yeni kazanı satışa açar. 60 paraya alınan kazan buhar kapasitesini 8'den 10'a çıkarır. Gemide ikinci bir baca görünür. Denemede kapasiteye hiç ulaşılmıyorsa yükseltmenin etkisini değiştirin.

Teslimat sayacı ilk demo için isteğe bağlıdır. Adanın ihtiyacını karşılamak hizmet açar. Fetih sistemi gerektirmez. İkinci gemi eklenirse geniş ambarlı yük gemisi ile güçlü kazanlı savaş gemisi farklı oyun tarzları sunabilir.

## Teknik sınırlar ve dosya düzeni

Eski prototip **624f599** (voyage.tscn). Harita klavye ile hareket ediyor. Pazar ve savaş ayrı sahneler olarak haritanın üzerine açılıyor. Mevcut duel.gd savaş hesabını sahneden ayırıyor, ancak metin de üretiyor. Aşağıdakiler hedef düzeni gösterir.

| Sorumluluk | Önerilen yer | Sınır |
|---|---|---|
| Seyahat ve kamera | scripts/world/, scenes/world/ | Hedef ve kamera hareketini yönetir. Hasar hesaplamaz. |
| Tur kuralları | scripts/combat/ | Durum ve komuttan sayısal sonuç üretir. Kamera ve butonları bilmez. |
| Savaş görünümü | scenes/combat/, scripts/ui/ | Önizleme, rapor, animasyon. Gerçek tur ile aynı hesaplamayı kullanır. |
| Ticaret | scripts/economy/ | Para, miktar ve kapasiteyi doğrulayıp tek işlemde günceller. |
| Tanımlar | data/ships/, data/islands/, data/weapons/ | Godot Resource dosyalarıyla sabit değerleri saklar. |
| Oturum | scripts/core/ | Güncel can, para, kargo, yükseltmeler ve açılan hizmetleri saklar. |
| Görseller ve ses | assets/sprites/, assets/audio/ | Paylaşılan kaynaklar. Mevcut art/ yollarını topluca taşımayın. |
| Testler | tests/ | Tur, ticaret, sahneye giriş ve dönüş senaryoları. |

Dosyalar ve fonksiyonlar snake_case, sınıflar ve düğümler PascalCase, sabitler UPPER_SNAKE_CASE. GDScript'te açık tipler tercih edilir. Yeni klasörler ilk dosyalarıyla birlikte oluşturulur. Taşımaları küçük değişikliklerle yapın ve sahne bağlantılarını doğrulayın.

## Haftalık teslimler

| Hafta | Tarih | Oynanabilir kabul ölçütü |
|---|---|---|
| 3 | 14–20 Aralık | Kâğıt savaş testi ve görsel yön kararı kaydedildi. |
| 4 | 21–27 Aralık | Tıklayarak korsana git, buharla savaş, haritaya dön. |
| 5 | 28 Aralık–3 Ocak | Üç ada arasında ticaret yap, yükseltme al, etkisini sonraki savaşta gör. |
| 6 | 4–10 Ocak | Yeni oyundan boss zaferine kadar ilerle. Yenilgiden sonra tekrar oyna. |
| 7 | 11–17 Ocak | Ekip dışından oyuncularla dene, en ciddi sorunları düzelt, ses ve görselleri tamamla. |
| 8 | 18–24 Ocak | Temiz bir bilgisayarda PC sürümünü aç, sunum rotasını oyna ve sürümü etiketle. |

Tarihler 3. haftanın 20 Aralık 2026 Pazar günü bittiği ve haftaların kesintisiz ilerlediği varsayımına dayanır. Gecikme olursa önce ikinci gövdeyi, teslimat sayacını ve canlı 3D denemesini erteleyin. Mevcut savaş ekranı kullanılabilir.

## Kontrol listesi

- [ ] Arayüze tıklamak gemiye rota vermez. Savaş bitince eski hedefe kendiliğinden gitmez.
- [ ] Yetersiz buharla komut onaylanmaz. Önizleme durumu değiştirmez. Hasar sıfırın altına düşmez.
- [ ] Batan korsan karşılık vermez. Ödül tek kez alınır. Savaş sırasında Esc ile sonuç atlanamaz.
- [ ] Para veya yer yetmezse envanter ve bakiye birlikte korunur.
- [ ] Aynı gövde tanımını kullanan iki gemiden biri hasar aldığında diğeri etkilenmez.
- [ ] Mevcut duel_test.gd, visits_test.gd ve voyage_test.gd yeni davranışa göre gözden geçirilir ve çalıştırılır.

## Karar günlüğü

| Tarih | Karar veya deneme | Gerekçe ve sonuç | Sorumlu |
|---|---|---|---|
| 18.12.2026 | İlk taslak | Buhar ve basit ticaret öne çıktı. Görsel yöntem, manevra ve gövde sayısı açık. | Ekipte belirlenecek |
| 18.12.2026 | Serbest manevra, tek gemi ve görünür yükseltme seçildi | Üç menzil yalnızca hasar hesabında kullanılır. İlk görsel deneme katmanlı 2D olacak. | Tasarım |

| 18.12.2026 | Harita ve uçuş testleri ana depoya taşındı | Yeni başlangıç sahnesi route.tscn. Önceki sahneler depoda korunuyor. | Yazılım |
| 0.5 | Seyir kuralları görünümden ayrıldı. Ortografik deneme ayrı dalda. | Her iki sürümde aynı hedef ve varış kuralları kullanılıyor. | Yazılım |

Bir sonraki toplantıda aktif yazılımcıları, görsel üretim sorumlusunu ve her teslimin sahibini kaydedin.
