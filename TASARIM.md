# TASARIM.md — Büyü Survivors

Godot 4.8-stable (GDScript) ile **Android** ve **PC (Windows)** için tek proje, yatay ekran, büyü temalı survivors oyunu.

## 1. Çekirdek Oyun Döngüsü
- **Saf 4 Büyü Slotu** vardır (**aksesuar slotu yoktur**).
- Oyun başında oyuncu **1 başlangıç elementi** seçer (*Ateş, Su, Toprak, Rüzgâr*).
- Her aktif slot kendi ritmiyle **en yakın düşmana otomatik atılır**.
- Düşmanlar ölünce havuzlu **XP taşı** düşer. Seviye atlayınca **3 karttan 1'i** seçilir:
  - Boş slot varsa → **yeni element büyüsü**
  - Var olan bir büyü → **evrim** (`Lv 1 → Lv 2 → Lv 3`)
  - İki uyumlu element **ikisi de Lv 2+** olduysa → **karışım (2 slot birleşir → 1 yeni büyü + 1 boş slot açılır!)**
- **Kötü RNG yumuşatma:** **Yenile (Reroll)** ve **Pas Geç (+1 Yenile, +15 Can)**.
- **Wiki bağımlılığına son:** Her kartta evrim/karışım sonucu ve etkisi doğrudan yazar.
- Hedef: **60 FPS**, basit ve okunaklı şekiller, her ekran oranına uyan arayüz.

## 2. Element Evrimleri ve Karışımları
- **Zincir sınırı:** Bir büyü zinciri en fazla **6 kez** tetiklenebilir.
- **Veri odaklı genişletilebilirlik:** `ElementRegistry` tablosu `"a+b"` anahtarıyla çalışır; ileride 3. kademe hibritler (`electric+fire` vb.) tek satırla eklenebilir.

### Temel Elementler (aynı element büyüyünce)
| Element | Lv 1 | Lv 2 | Lv 3 | Doğal Kimlik |
| --- | --- | --- | --- | --- |
| **Ateş** | Ateş Topu | Alev Işını | Meteor | Doğal patlama ve yüksek hasar |
| **Su** | Su Damlası | Dalga | Tsunami | Hızlı akış ve geri itme |
| **Toprak** | Taş | Dev Kaya | Deprem | Ağır darbe ve sarsıntı/yavaşlatma |
| **Rüzgâr** | Rüzgâr Bıçağı | Hortum | Fırtına | Yüksek hız ve delip geçme |

### Karışımlar (`Lv 2+` + `Lv 2+` → 1 slot boşalır)
| Karışım | Yeni Element | Doğal Etki |
| --- | --- | --- |
| **Su + Rüzgâr** | Buz | Dondurur, donan düşman kırılır |
| **Ateş + Rüzgâr** | Elektrik | Düşmanlar arası doğal sıçrar |
| **Ateş + Toprak** | Lav | Yakan göl bırakır |
| **Su + Ateş** | Kaynar Girdap | Düşmanları içine çeker |
| **Toprak + Rüzgâr** | Kum | Kalıcı alan, zamanla hasar |
| **Su + Toprak** | Sarmaşık | Kök salar, düşmanı sıkar |

## 3. Platform Gereksinimleri
- Tek Godot 4.8-stable projesi, **yatay ekran** (`sensor_landscape`).
- **Android:** sanal joystick (sol alt), büyük butonlar, çentik güvenli alanı, geri tuşu ve arka plana geçince duraklatma.
- **PC (Windows):** `WASD`/ok tuşları, fare ile menüler, `ESC` duraklatma, `F11`/menü tam ekran. Joystick **görünmez**.

## 4. Dağıtım (GitHub Actions & Obtainium)
- Her `v*` sürüm etiketinde imzalı `buyu-survivors.apk` ve `buyu-survivors-windows.zip` üretilip GitHub Releases'a yüklenir.
- Sabit paket adı: `com.cobaneren.buyusurvivors` | Artan `versionCode`: `X*10000 + Y*100 + Z`.

## 5. Yapım Sırası
1. **Adım 1 (Tamam — v0.1.0):** Yürüyen büyücü, tek düşman tipi, su damlası, can, duraklatma, yeniden başlatma, CI/CD.
2. **Adım 2 (Tamam — v0.2.0):** Havuzlu XP taşları, seviye sistemi, 3 kartlı seçim ekranı.
3. **Adım 3 (Tamam — v0.3.0):** `SpellRecipe`, havuzlu `SpellPulse`, 6 tetikleme zincir sınırı.
4. **Adım 4 (Tamam — v0.4.0):** Başlangıç element seçimi, `ElementRegistry`, 4 temel element + evrimler, Yenile/Pas Geç.
5. **Adım 5 (Tamam — v0.5.0):** 6 element karışımı + havuzlu `HazardZone`.
6. **Adım 6 (Mevcut — v0.6.0):** Saf **4 Büyü Slotu** (aksesuar yok) + **Lv 2+ Karışım (1 yuva boşalır)** + 4 yuva HUD göstergesi.
7. **Adım 7:** Düşman çeşitleri, dalga/zorluk ölçekleme, ses efektleri, 60 FPS stres testi ve son dengeleme.
