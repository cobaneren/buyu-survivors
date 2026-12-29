# AGENTS.md — Geliştirme Kuralları

Bu repo **Godot 4.8-stable (GDScript)** ile Android ve Windows PC için geliştirilen **Büyü Survivors** projesidir.

1. **Tek adım kuralı:** Her seferinde yalnızca tek bir küçük adım uygula. Planlanmamış özellik ekleme.
2. **Çalışanı bozma:** Çalışan sahne, script veya export ayarlarını gereksiz yere değiştirme. Büyük refaktör yerine küçük, geri alınabilir değişiklikler yap.
3. **Her parça ayrı dosya:** Her varlık, büyü, UI bileşeni ve yardımcı sistem kendi `.gd` ve `.tscn` dosyasında dursun.
4. **Object pooling:** Sık üretilen ve yok edilen tüm nesneler (düşman, mermi, alan efekti, deneyim taşı vb.) `NodePool` (`scripts/core/node_pool.gd`) üzerinden yönetilir; sıcak döngüde `instantiate()` / `queue_free()` kullanma.
5. **Resmi Godot 4.8 API:** Eski Godot 3/4.x API veya geçici çözüm yazma; şüphede `4.8` resmi dokümanını kontrol et.
6. **Platform kuralları:** Yatay ekran, 60 FPS hedefi, güvenli alan (safe area). Sanal joystick yalnızca Android/dokunmatikte görünür; PC'de gizlenir.
7. **Gizli bilgi yasağı:** `.keystore`, `.jks`, şifre veya token dosyaları **asla** repoya commit edilmez; tüm imzalama bilgileri GitHub Secrets'ta tutulur.
8. **Adım sonu zorunluluğu:** Her adım bittiğinde:
   - Nasıl test edileceğini (PC ve/veya Android/CI) kısaca yaz.
   - Anlamlı bir commit mesajıyla `git commit` at.
