# Steam Pirates

Godot 4.8 ile project.godot dosyasını açıp F5 ile haritayı başlatın.
WASD veya yön tuşlarıyla üç ada arasında serbestçe uçabilirsiniz.
Bu aşamada ada üzerinden geçilebilir. Ticaret ve yanaşma henüz yok.

- scenes/voyage.tscn içindeki Ports düğümünden adaları taşıyabilirsiniz.
- scripts/voyage.gd hareketi, harita sınırlarını ve kamerayı yönetir.
- scripts/port.gd ve scripts/ship.gd geçici çizimleri içerir.
- scenes/battle.tscn eski bağımsız denemedir. Haritaya bağlı değildir.

Test komutu `godot --headless --script tests/voyage_test.gd`