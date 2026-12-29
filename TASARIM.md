# TASARIM.md — Büyü Survivors

Godot 4.8-stable (GDScript) ile **Android** ve **PC (Windows)** için tek proje, yatay ekran, büyü temalı survivors oyunu.

## 1. Çekirdek Oyun Döngüsü
- Oyuncu serbestçe yürür; aktif büyü **en yakın düşmana otomatik atılır**.
- Düşmanlar dalgalar halinde oyuncuya yaklaşır; temas halinde oyuncuya hasar verir.
- Oyuncu seviye atladığında **3 rastgele parçadan 1'ini** seçer.
- Hedef: **60 FPS**, basit/okunabilir görsel dil, her ekran oranına uyan arayüz.

## 2. Büyü Sistemi
```text
Büyü = Çekirdek + Tetikleyici + Dönüştürücü
```
- **Zincir sınırı:** Bir büyü zinciri en fazla **6 kez** tetiklenebilir.

### Element Evrimleri (aynı element eklenince)
| Element | Seviye 1 | Seviye 2 | Seviye 3 |
| --- | --- | --- | --- |
| **Ateş** | Ateş Topu | Alev Işını | Meteor |
| **Su** | Su Damlası | Dalga | Tsunami |
| **Toprak** | Taş | Dev Kaya | Deprem |
| **Rüzgâr** | Rüzgâr Bıçağı | Hortum | Fırtına |

### Element Karışımları (farklı element birleşince)
| Karışım | Yeni Element | Etki |
| --- | --- | --- |
| **Su + Rüzgâr** | Buz | Dondurur, donan düşman kırılır |
| **Ateş + Rüzgâr** | Elektrik | Düşmanlar arasında sıçrar |
| **Ateş + Toprak** | Lav | Yakan göl oluşturur |
| **Su + Ateş** | Kaynar Girdap | Düşmanları içine çeker |
| **Toprak + Rüzgâr** | Kum | Kalıcı alan, zamanla hasar |
| **Su + Toprak** | Sarmaşık | Kök salar, düşmanı sıkar |

### Tetikleyiciler
- **Çarpınca**
- **Sekince**
- **Düşman ölünce**
- **Süre dolunca**

### Dönüştürücüler
- **Bölün**
- **Büyü**
- **Çek**
- **Patla**

## 3. Platform Gereksinimleri
- Tek Godot 4.8-stable projesi, **yatay ekran** (`sensor_landscape`).
- **Android:**
  - Sol alt sanal joystick (çoklu dokunmatik)
  - Büyük, rahat dokunulabilir butonlar
  - Çentik/kamera deliği uyumu (`DisplayServer.get_display_safe_area()`)
  - Donanım geri tuşu (`NOTIFICATION_WM_GO_BACK_REQUEST`) ve arka plana geçince otomatik duraklatma (`NOTIFICATION_APPLICATION_PAUSED`)
- **PC (Windows):**
  - `WASD` / ok tuşları ile hareket
  - Fare ile menüler
  - `ESC` ile duraklatma
  - Pencere ve tam ekran geçişi (`F11` ve duraklatma menüsü butonu)
  - Sanal joystick **görünmez**

## 4. Dağıtım (GitHub Actions & Obtainium)
- Her `v*` sürüm etiketinde GitHub Actions:
  - **İmzalı Android APK** (`buyu-survivors.apk`)
  - **Windows zip paketi** (`buyu-survivors-windows.zip`)
  üretip GitHub **Releases** sayfasına yükler.
- Obtainium uyumluluğu:
  - Sabit paket adı: `com.cobaneren.buyusurvivors`
  - Tek ve değişmeyen release imza anahtarı (GitHub Secrets'ta)
  - Etiketten otomatik artan `versionCode` (`vX.Y.Z` → `X*10000 + Y*100 + Z`)

## 5. Yapım Sırası
1. **Adım 1 (Mevcut):** Yürüyen büyücü, tek düşman tipi, su damlası, can, duraklatma, yeniden başlatma, Android/PC kontrolleri, object pooling, GitHub Actions (APK + Windows zip). Grafik için basit şekiller.
2. **Adım 2:** Deneyim taşı (XP pool), seviye sistemi ve 3 parçadan 1 seçme ekranı.
3. **Adım 3:** Büyü Çekirdek + Tetikleyici + Dönüştürücü altyapısı ve **6 tetikleme zincir sınırı**.
4. **Adım 4:** Temel 4 element (Ateş, Su, Toprak, Rüzgâr) ve aynı element evrimleri.
5. **Adım 5:** Element karışımları (Buz, Elektrik, Lav, Kaynar Girdap, Kum, Sarmaşık).
6. **Adım 6:** Düşman çeşitleri, dalga/zorluk ölçekleme, ses efektleri ve görsel cilalama.
7. **Adım 7:** Performans profilleme (60 FPS stres testi) ve Android/Windows son dengeleme.
