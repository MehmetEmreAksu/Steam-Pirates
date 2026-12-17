# Steam Pirates • Buhar Korsanları

Godot 1 Grubu | 14–20 Aralık | 3. hafta

Godot 4.8 ile project.godot dosyasını içe aktar ve F5'e bas. Başla düğmesinden sonra her tur bir komut seç. Önce sen ateş edersin. Rakip düşerse karşılık veremez.

| Gelen atış | Saldır | Savun |
| --- | --- | --- |
| Hafif (10) | 20 vur, 10 al | 7 al |
| Ağır (35) | 20 vur, 35 al | 10 vur, hasar alma |

Değerler geçici. İlk testte komutların anlaşılır olup olmadığını ve savaş süresini kaydedin. Tek korsanı yenmek bu denemenin sonu. Tam oyunda hedef boss gemisini yenmek.

## Takım düzeni

- scenes/battle.tscn ana sahne. scripts/battle.gd arayüzü ve geçici çizimleri yönetir.
- scripts/duel.gd savaş kurallarını içerir. Godot PATH üzerindeyse proje kökünde `godot --headless --script tests/duel_test.gd` ile kontrol edin.
- Her iş için ayrı dal açın. Godot'un oluşturduğu .uid dosyalarını ilgili dosyayla birlikte kaydedin.
- 4. hafta için öneri küçük bir ada rotası, tek ürünle ticaret, bir gövde yükseltmesi ve son savaş. Ses ve görsel dosyalarını eklerken kaynaklarını ve lisanslarını kaydedin.
