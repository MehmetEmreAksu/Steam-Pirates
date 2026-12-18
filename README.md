# Steam Pirates

Godot 4.8 • Ortografik deneme [ortho.tscn](scenes/ortho.tscn) • [Proje planı](docs/STEAM_PIRATES_PLAN.md)

Sol tık hedef belirler, sağ tık durdurur. Küçük haritadan uzak hedef seçilebilir. Uçuş testi tests/flight_test.gd dosyasında.

## Önceki prototip (scenes/voyage.tscn)

- WASD veya yön tuşlarıyla uç. Adalar üzerinden geçilebilir.
- Ada merkezine 205 piksel yaklaşınca E ile pazara gir. Şimdilik sadece yer adı ve geri dönüş var.
- Korsana 166 piksel yaklaşınca F ile sıra tabanlı denemeye gir. Savaş isteğe bağlıdır. Sonuç haritadaki gemileri etkilemez.
- Esc veya Haritaya dön ile çık. Ziyaret sırasında seyir ve korsan hareketi durur.

## Sahne düzeni

Voyage içinde Ports ve Pirates altındaki düğümler taşınabilir. Her korsanın speed değeri ve rastgele rotası ayrıdır. scripts/voyage.gd yakınlığı denetler ve market.tscn veya battle.tscn örneğini Overlay altında açar. scripts/duel.gd savaş kurallarını içerir.

art/skyports.png bu prototip için yapay zekâyla üretildi. İki ada ve iki gemi, dört AtlasTexture kaynağı üzerinden kullanılır. Üçüncü ada ilk adanın aynalanmış hâlidir. art/clouds.gdshader gökyüzünü çizer.

## Testler

Godot PATH üzerinde ise proje kökünden çalıştırılır.

```sh
godot --headless --script tests/voyage_test.gd
godot --headless --script tests/visits_test.gd
godot --headless --script tests/duel_test.gd
```