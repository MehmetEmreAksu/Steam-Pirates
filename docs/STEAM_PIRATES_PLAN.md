# Steam Pirates | Tasarım ve geliştirme planı

**0.11 · 3D modelden yön kareleri** · [Godot projesi](../project.godot) · [Önceki tasarım notları](history/plan-0.5.md)

Bu dalda geliştirme temeli ortografik 3D dünya. Oyuncu tek düzlemde seyrediyor. main dalında önceki 2D sürüm duruyor. Yükseklik kontrolü kapsam dışında.

## İnceleme rotası

1. Günışığı'nda 40 altınla başla. Kırmızı gemiye, mini haritadaki kırmızı noktaya veya **Korsana git** düğmesine tıkla. Yolculukta sağ tık durdurur.
2. İlk turda sol tıkla hareket çemberinin üst bölümüne git. Sağ tık 1 buhar harcayarak gemiyi imlece döndürür. Borda açısını yakalarsan ayrıca dönüş yapmadan +8 hasar alırsın. Üçüncü tur kilitli atışta kırmızı alanı terk etmeyi dene.
3. Zaferde 35 altın al. **Seyre dön** ile haritaya geç. Aynı rakiple yeniden savaşabilirsin.
4. Rüzgâr İskelesi'nde 7 altına aldığın tahılı Kül Tersanesi'nde 20 altına sat. Ambar dört birim. Ticaret tek başına da yükseltmeyi finanse edebilir.
5. Kül Tersanesi'nde 60 altına kazan al. Yeni parça gövdede görünür. Sonraki karşılaşmada 5/8 yerine 8/10 buharla başla.
6. Yenilgide Günışığı'na dön. Altın, yük ve kazan korunur. Her karşılaşma tam gövdeyle başlar. Oturum kapanınca ilerleme sıfırlanır.

## Savaş kuralları

Buhar eylem puanıdır. Başlangıçta 5/8, yükseltilmiş kazanla 8/10 buhar bulunur. Tur başına bir hareket hakkı var. 150 birime kadar 1, 150 üstünden 300 birime kadar 2 buhar harcanır. Kesikli çizgi ucuz hareketi, dolu dış çizgi erişilebilir sınırı gösterir. Düşmana uzaklık 165–530 birimdir. Doğrusal rota rakibin güvenlik alanından geçemez. Hareket yönü geminin yönü olur. Düşmanın doğrultusu pruvaya göre 60–120 dereceyse borda bonusu uygulanır. 1 buhar harcayarak doğrudan bordaya dönülebilir. Bonus tur sonrasında açı korundukça devam eder.

| Komut | Buhar | Yakın (<215) | Orta (<315) | Uzak |
|---|---:|---:|---:|---:|
| Saçma | 3 | 24 | 12 | 4 |
| Standart | 2 | 12 | 14 | 10 |
| Uzun namlu | 4 | 6 | 16 | 22 |
| Savunma | 0 | Gelen hasarı 12 azaltır | Aynı | Aynı |

Tablo temel hasarı gösterir. Önce atıcının borda bonusu eklenir. Ardından hedefin pruvasından gelen isabet 4 azalır, yandan gelen değişmez, kıçtan gelen 8 artar. Bu bölgeler her iki gemi için de geçerli. Uzun namlu pruva korumasını deler. Örneğin orta menzilde standart top ile pruvaya 10, yan tarafa 14, kıça 22 vurulur. Kendi bordan açıksa bu değerlere 8 eklenir. Korsan atışlarına ek borda bonusu uygulanmaz.

Korsan karşı ateşten sonra sıradaki atışını hazırlamak için en fazla 155 birim gider. Saçma için 215 altına gelir, uzun namlu için en az 315 birim uzaklık arar, kilitli atış öncesi kıça geçmeyi dener. Tercih edilen menzildeyse veya geçerli daha iyi rota yoksa yerini korur. Kırmızı rota mevcut konum ve açıya bağlıdır. Oyuncu manevra yapınca yeniden hesaplanır.

Başlangıçtaki ateş hattına dik yönde en az 150 birim yer değiştirirsen takipli atışın hasarı 6 azalır. Kilitli atış kendi kırmızı alanını kullanır. Fare önizlemesinde mevcut buharla kullanılamayacak silahlar çizgiyle gösterilir. Konum seçimi hasarı ödeme öncesinde gösterir.

Atış veya savunma turu bitirir. Önce oyuncu ateş eder. Batan düşman ateş etmez. Sıradaki tur 3 buhar yenilenir. Korsan saçma, uzun namlu ve kilitli atışı tekrarlar. Kilitli atış turun başındaki 64 birim yarıçaplı alana 26 temel hasar verir.

## Kodun sınırları

| Alan | Dosya | Sorumluluk |
|---|---|---|
| Oturum | scripts/core/session.gd | Seyir → savaş → sonuç → seyir, tek seferlik ödül |
| Ekonomi | scripts/core/voyage_state.gd | Ambar, alım satım, kazan ve bakiye |
| Savaş | scripts/combat/skirmish.gd | Buhar, tur, konum ve düşman niyeti |
| Balistik | scripts/combat/ballistics.gd | Menzil, açı, pruva koruması ve hasar hesabı |
| Oynatım | scripts/ortho/battle_animation.gd | Komutu bir kez uygular, hareketi ve karşı ateşi sırayla gösterir. Animasyon boyunca yeni komut kabul etmez. |
| Dünya | scripts/world/navigation.gd, flight.gd | Hedef, varış ve hareket |
| Limanlar | data/ports/*.tres | İsim, konum, fiyat, tersane ve görsel |
| Sunum | scripts/ortho/ | Kamera, ada sprite'ı, gemi, egzoz ve sahne bağlantıları |
| Arayüz | scripts/ui/ | Mini harita, komutlar ve manevra önizlemesi |

### Görsel üretim · 0.11

Adalar 64×64 piksel çizim olarak kalır. Gemi görselleri tam 3D modelden çevrimdışı üretilir. Oyun sırasında yalnızca yöne karşılık gelen 2D kare görüntülenir.

| Aşama | Uygulama |
|---|---|
| Model | tools/ship_rig.gd içinde kabinli gövde, balon, pervane ve kazan aynı köke bağlıdır. Yan pencereler 48 pikselde okunması için genişletildi. |
| Kamera | atlas_layout.gd içindeki VIEW_OFFSET oyun ve üretim kamerasında ortaktır. Her derece için model Y ekseninde döner. |
| Render | Her varyant ve açı için 192×192 piksel alınır. İki yarılama ile 48×48 elde edilir. Son adımda ortak 20 renk ve saydamlık uygulanır. Kırpılmayı önlemek için çekim ölçeği %94. |
| Atlas | pixel_courier.png, pixel_boiler.png, pixel_raider.png. Her biri 20×18 kare. 0° sağ, 90° aşağı, 180° sol, 270° yukarı. |
| Oynatım | Fizik ve açı sürekli. Gösterilen kare en yakın dereceye yuvarlanır. Salınım ve buhar canlıdır, pervane karede sabittir. |

Gemi üretimi grafik destekli Godot gerektirir. Proje kökünde `godot --script tools/bake_ships.gd --disable-vsync` ve ardından `godot --headless --import` çalıştırılır. Ada üretimi için `godot --headless --script tools/pixel/build.gd` yalnızca pixel_ports.png dosyasını yazar. Önceki 2D gemi çizim betiği üretim zincirinden çıkarıldı.

- tests/heading_preview.gd, .godot/headings.png dosyasına 45° aralıklı sekiz yönü yerleştirir. Yan pencereler baş ve kıç açılarında görünmemeli.
- tests/pixel_art_test.gd paleti, tests/sprite_test.gd yönleri, kırpılmayı ve pencere görünürlüğünü denetler.
- scripts/combat/maneuver.gd menzil, maliyet, rota güvenliği ve korsan kararlarını paylaşır. tests/maneuver_test.gd sınır ve niyet davranışını, tests/sprite_test.gd üç atlasın 1080 karesini doğrular.

## Sıradaki iş

1. Oyun testi yap. Saçma, standart ve uzun namluyla aynı savaşı tekrar et. Pruva korumasının, kıça geçmenin ve borda açmanın hangi turda karar değiştirdiğini kaydet.
2. İkinci düşman davranışını ve yeni ada verilerini dene. Savaş dengesi ile menzil önizlemesini test et.
3. Arayüzü düzenle. Rüzgâr İskelesi yakınında sol üst göstergelerin arkasına giren korsanın okunabilirliğini kontrol et.

## Doğrulama ve sıradaki karar

- [x] tests/rules_test.gd yön ve pruva delme hesabını, tests/loop_test.gd sağ tık ve animasyon sırasında mükerrer komut engelini sınar. Animasyon içeren testte --fixed-fps 60 --quit-after 380 kullan.

- [x] tests/loop_test.gd gerçek düğme olaylarıyla savaş, tek ödül, ticaret, kazan, yenilgi ve dönüşü sınar.
- [x] tests/chart_test.gd, navigation_test.gd ve flight_test.gd seyri sınar.
- [ ] Kullanıcı testi yap. Üç karşılaşmada aynı taktik baskın mı? Dönüş ile hareket arasındaki seçim anlaşılır mı?
- [ ] Korsana ikinci davranış ve boss zaferi ekle. Şimdilik tek taktik davranışlı düşman anında tekrar oynanabilir.
- [ ] Adaların içinden geçişi çöz. Savaşta manevra animasyonlu. Rotada engel hesabı yok. Ada içleri ertelendi. Yeni sanat üretiminden önce oynanış geri bildirimini değerlendir.

## Haftalık teslimler

Orijinal ekip planıdır. Tarihler kulübün güncel duyurusuyla doğrulanmadı. Hedef ile tamamlanan iş ayrı değerlendirilir.

| Hafta | Tarih | Oynanabilir kabul ölçütü |
|---|---|---|
| 3 | 14–20 Aralık | Kâğıt savaş testi ve görsel yön kararı kaydedildi. |
| 4 | 21–27 Aralık | Tıklayarak korsana git, buharla savaş, haritaya dön. |
| 5 | 28 Aralık–3 Ocak | Üç ada arasında ticaret yap, yükseltme al, etkisini sonraki savaşta gör. |
| 6 | 4–10 Ocak | Yeni oyundan boss zaferine kadar ilerle. Yenilgiden sonra tekrar oyna. |
| 7 | 11–17 Ocak | Ekip dışından oyuncularla dene, en ciddi sorunları düzelt, ses ve görselleri tamamla. |
| 8 | 18–24 Ocak | Temiz bir bilgisayarda PC sürümünü aç, sunum rotasını oyna ve sürümü etiketle. |

Tarihler 3. haftanın 20 Aralık 2026 Pazar günü bittiği ve haftaların kesintisiz ilerlediği varsayımına dayanır. Gecikme olursa önce ikinci gövdeyi, teslimat sayacını ve canlı 3D denemesini erteleyin. Mevcut savaş ekranı kullanılabilir.

## Karar günlüğü

- 0.5 — Seyir ve görünüm ayrıldı. Ortografik deneme ayrı çalışma ağacına taşındı.
- 0.6 — Üç ada, tek gemi, ortak buhar bütçesi ve borda açısıyla oynanabilir döngü kuruldu. Tek ürün ve tek yükseltme denge testi için seçildi.


- 0.7 — Ada görünümü ve gemi modeli ayrıldı. Görsel değişiklikler seyir ve savaş kurallarını değiştirmiyor.


- 0.8 — Ortografik savaşta hareket, serbest dönüş, yönlü hasar, korsan manevrası ve sıralı atış animasyonları eklendi. Ada içleri ve kapsamlı arayüz düzeni sonraya bırakıldı.


- 0.9 — Oyun sırasında 3D gemi çizimi yerine 360 yönlü karelere geçildi. Menzil 120'den 300'e çıktı. Kısa adım, yanal kaçış ve öngörülebilir korsan rotası eklendi.


- 0.10 — Adalar ve gemiler yeni düşük çözünürlüklü piksel ızgaralarında baştan çizildi. Gökyüzü aynı ölçeğe uyarlandı. Savaş testi ve denge geri bildirimi bekleniyor.
- 0.11 — Sabit görünen kamara düzeltildi. Tüm varyantlarda 3D model renderı kullanılıyor. Adalar ve savaş kuralları değişmedi.
