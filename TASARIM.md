# TASARIM.md — Büyü Survivors

Godot 4.8-stable (GDScript) ile **Android** ve **PC (Windows)** için tek proje, yatay ekran, büyü temalı survivors oyunu.

## 1. Çekirdek Oyun Döngüsü
- Oyun başında oyuncu **1 ana element** seçer (Ateş, Su, Toprak, Rüzgâr).
- **Tek ana büyü slotu** vardır; karar yükü düşük, mobil ekran okunaklıdır.
- Oyuncu yürür; ana büyü **en yakın düşmana otomatik atılır**.
- Düşmanlar ölünce havuzlu **XP taşı** düşer. Seviye atlayınca **3 karttan 1'i** seçilir.
- **Kötü RNG yumuşatma:** Her seviye atlamada **Yenile (Reroll)** ve **Pas Geç (+1 Yenile, +15 Can)** seçenekleri vardır.
- **Wiki bağımlılığına son:** Her kartta evrim/karışım sonucu ve etkisi doğrudan yazar.
- Hedef: **60 FPS**, basit ve okunaklı şekiller, her ekran oranına uyan arayüz.

## 2. Büyü Sistemi (Seçenek A — Element Kimliği)
```text
Büyü = Çekirdek Element (doğal efekt) + Tetikleyici (ne zaman?) + Şekil Dönüştürücü (nasıl çoğalsın/büyüsün?)
```
- **Zincir sınırı:** Bir büyü zinciri en fazla **6 kez** tetiklenebilir.
- **Veri odaklı genişletilebilirlik:** Elementler ve karışımlar `ElementRegistry` tablosunda tutulur; ileride 2. ve 3. kademe karışımlar (ör. `Elektrik + Ateş → Plazma` gibi) tek satır tablo girdisiyle eklenebilir.

### Element Evrimleri (aynı element eklenince)
| Element | Kademe 1 | Kademe 2 | Kademe 3 | Doğal Kimlik |
| --- | --- | --- | --- | --- |
| **Ateş** | Ateş Topu | Alev Işını | Meteor | Yüksek hasar, doğal patlama |
| **Su** | Su Damlası | Dalga | Tsunami | Hızlı akış, doğal itme |
| **Toprak** | Taş | Dev Kaya | Deprem | Ağır darbe, doğal sarsıntı/yavaşlatma |
| **Rüzgâr** | Rüzgâr Bıçağı | Hortum | Fırtına | Hızlı hareket, doğal delip geçme |

### Element Karışımları (Adım 5'te aktif edilecek, tablo hazır)
| Karışım | Yeni Element | Doğal Etki |
| --- | --- | --- |
| **Su + Rüzgâr** | Buz | Dondurur, donan kırılır |
| **Ateş + Rüzgâr** | Elektrik | Düşmanlar arasında doğal sıçrar / seker |
| **Ateş + Toprak** | Lav | Yakan göl bırakır |
| **Su + Ateş** | Kaynar Girdap | Düşmanları içine çeker |
| **Toprak + Rüzgâr** | Kum | Kalıcı alan, zamanla hasar |
| **Su + Toprak** | Sarmaşık | Kök salar, düşmanı sıkar |

> **İleri kademe karışım notu:** `ElementRegistry.COMBINATIONS` sıralı anahtar (`"a+b"`) yapısıyla çalışır; ileride `"electric+fire"` gibi hibrit karışımlar doğrudan eklenebilir.

### Genel Tetikleyiciler ("Ne zaman çalışsın?")
- **Çarpınca** (varsayılan)
- **Düşman ölünce**
- **Süre dolunca**

### Genel Şekil Dönüştürücüler ("Nasıl çoğalsın / büyüsün?")
- **Bölün** (2 küçük parçaya ayrılır)
- **Büyü** (boyut, alan ve hasar artar)

*(Eski genel `Sekince / Çek / Patla` kartları **Seçenek A** gereği kaldırıldı; bu etkiler ilgili elementlerin doğal özelliğidir.)*

## 3. Platform Gereksinimleri
- Tek Godot 4.8-stable projesi, **yatay ekran** (`sensor_landscape`).
- **Android:** sanal joystick (sol alt), büyük butonlar, çentik güvenli alanı (`DisplayServer.get_display_safe_area()`), geri tuşu ve arka plana geçince duraklatma.
- **PC (Windows):** `WASD`/ok tuşları, fare ile menüler, `ESC` duraklatma, `F11`/menü tam ekran. Joystick **görünmez**.

## 4. Dağıtım (GitHub Actions & Obtainium)
- Her `v*` sürüm etiketinde imzalı `buyu-survivors.apk` ve `buyu-survivors-windows.zip` üretilip GitHub Releases'a yüklenir.
- Sabit paket adı: `com.cobaneren.buyusurvivors` | Artan `versionCode`: `X*10000 + Y*100 + Z`.

## 5. Yapım Sırası
1. **Adım 1 (Tamam — v0.1.0):** Yürüyen büyücü, tek düşman tipi, su damlası, can, duraklatma, yeniden başlatma, Android/PC kontrolleri, CI/CD.
2. **Adım 2 (Tamam — v0.2.0):** Havuzlu XP taşları, seviye sistemi, HUD XP barı, 3 kartlı seçim ekranı.
3. **Adım 3 (Tamam — v0.3.0):** `SpellRecipe`, havuzlu `SpellPulse`, 6 tetikleme zincir sınırı.
4. **Adım 4 (Mevcut — v0.4.0):** Başlangıç element seçimi, `ElementRegistry` (genişletilebilir veri tablosu), 4 temel element + aynı element evrimleri, genel kartların sadeleştirilmesi (**Seçenek A**), kartlarda açık tarif önizlemesi ve **Yenile / Pas Geç**.
5. **Adım 5:** 6 element karışımı (**Buz, Elektrik, Lav, Kaynar Girdap, Kum, Sarmaşık**) ve isteğe bağlı üst kademe hibritler (`Elektrik + Ateş` vb.).
6. **Adım 6:** Düşman çeşitleri, dalga/zorluk ölçekleme, ses efektleri ve görsel cilalama.
7. **Adım 7:** Performans profilleme (60 FPS stres testi) ve Android/Windows son dengeleme.
