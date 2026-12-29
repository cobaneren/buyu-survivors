# Android İmza Anahtarı (Keystore), GitHub Secrets ve Obtainium Kurulumu

Bu rehber, **Büyü Survivors** için tek seferlik Android release keystore üretmeyi, GitHub Secrets'a eklemeyi ve Obtainium üzerinden otomatik güncelleme almayı anlatır.

> **Güvenlik Uyarısı:** `.keystore` dosyası, `.base64` çıktısı ve şifreler **asla** GitHub reposuna commit edilmemelidir. Keystore dosyasını ve şifrelerini güvenli bir yerde (şifre yöneticisi / çevrimdışı yedek) sakla. Kaybedersen veya değiştirirsen Obtainium mevcut APK'nın üzerine güncelleme kuramaz.

---

## 1. Yerelde Yeni Release Keystore Üret

Bilgisayarında JDK (`keytool`) yüklü olmalı. Proje klasörünün **dışında** güvenli bir klasör aç ve şu komutu çalıştır:

```bash
keytool -genkeypair -v \
  -keystore release.keystore \
  -alias buyusurvivors \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000
```

Sorulacak alanlar:
- Keystore şifresi (güçlü bir şifre seç, kaydet)
- İsim / kuruluş bilgileri (isteğe bağlı, boş veya takma ad olabilir)
- Onay (`yes`)
- Key şifresi (keystore şifresiyle aynı olması için `Enter`'a basabilirsin; farklı girersen ikisini de ayrı kaydet)

---

## 2. Keystore Dosyasını Base64'e Çevir

- **Linux:**
  ```bash
  base64 -w 0 release.keystore > release.keystore.base64
  ```
- **macOS:**
  ```bash
  base64 -i release.keystore | tr -d '\n' > release.keystore.base64
  ```
- **Windows (PowerShell):**
  ```powershell
  [Convert]::ToBase64String([IO.File]::ReadAllBytes("release.keystore")) | Set-Content -NoNewline release.keystore.base64
  ```

---

## 3. GitHub Secrets Ekle

GitHub'da `cobaneren/buyu-survivors` reposunu aç:
**Settings → Secrets and variables → Actions → New repository secret**

Aşağıdaki **4 secret**'ı birebir bu isimlerle ekle:

| Secret Adı | Değer |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | `release.keystore.base64` dosyasının tek satır içeriği |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore şifresi |
| `ANDROID_KEY_ALIAS` | `buyusurvivors` (farklı verdiysen o alias) |
| `ANDROID_KEY_PASSWORD` | Key şifresi (keystore şifresiyle aynıysa aynı şifre) |

İşlem bitince geçici `release.keystore.base64` dosyasını silebilirsin; asıl `release.keystore` yedeğini güvenli sakla.

---

## 4. İlk Sürümü (Release) Üret

4 secret eklendikten sonra proje klasöründe bir sürüm etiketi gönder:

```bash
git tag v0.1.0
git push origin v0.1.0
```

GitHub → **Actions** sekmesinde `Release (Android APK & Windows Zip)` iş akışı çalışır ve bitince **Releases** sayfasına şu dosyaları ekler:
- `buyu-survivors.apk` (imzalı, `versionCode = 100`)
- `buyu-survivors-windows.zip` (çalıştırılabilir Windows paketi)

Sonraki sürümler için etiketi artırman yeterli (`v0.1.1` → `101`, `v0.2.0` → `200`, `v1.0.0` → `10000`).

---

## 5. Obtainium ile Kurulum ve Otomatik Güncelleme

1. Telefonda **Obtainium** uygulamasını aç → **Add App**.
2. **App Source URL** alanına repo adresini yapıştır:
   ```text
   https://github.com/cobaneren/buyu-survivors
   ```
3. (İsteğe bağlı) APK filtresine `buyu-survivors\.apk$` yazabilirsin.
4. **Add** → **Install** ile ilk kurulumu yap.
5. Yeni bir `v*` etiketi yayınlandığında Obtainium aynı paket adı (`com.cobaneren.buyusurvivors`), aynı imza anahtarı ve artan `versionCode` sayesinde doğrudan güncelleyecektir.
