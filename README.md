# Harcama Asistanı — iOS

SwiftUI native uygulama. Web (`Spending-Asistant-Web-main`) ile aynı backend API ve tasarım dili.

**Derleme durumu:** Xcode 26 ile `iPhone 17` simülatöründe **BUILD SUCCEEDED** doğrulandı.

## Hızlı başlangıç

### 1. Xcode yolunu ayarlayın (bir kez)

Terminalde `xcodebuild` hata veriyorsa:

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
```

### 2. Backend

```bash
cd Spending-Asistant-App-main
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

`--host 0.0.0.0` gerçek iPhone’un Mac’e bağlanması için önemlidir.

### 3. Projeyi açın

```bash
open SpendingAssistant-iOS/SpendingAssistant.xcodeproj
```

- **Signing & Capabilities** → Team seçin (zorunlu)
- Üst çubuktan simülatör veya **Mesrur iPhone’u** (fiziksel cihaz) seçin
- **⌘R** ile çalıştırın

### 4. API adresi

| Ortam | URL |
|--------|-----|
| Simülatör | `http://127.0.0.1:8000` |
| Gerçek iPhone | `http://<Mac-IP>:8000` (ör. Sistem Ayarları → Ağ) |

Uygulama içinde: **Menü → Hesap ayarları → API bağlantısı**

## Özellikler (web ile eşleşen)

- Giriş / kayıt (JWT, Keychain)
- Özet dashboard (istatistik kartları, pasta/çubuk grafik, 3 ay trend)
- Fiş listesi ve filtreler
- Fiş detay (görsel, düzenleme, silme)
- Fiş yükleme (galeri → analiz → onay)
- AI raporlar
- Harcama asistanı sohbeti
- CSV dışa aktarma (paylaşım sayfası)
- Aydınlık / karanlık tema

## Sorun giderme

| Sorun | Çözüm |
|--------|--------|
| Proje Xcode’da açılmıyor | `python3 scripts/generate_xcode_project.py` |
| Signing hatası | Target → Signing → Team |
| Ağ / login hatası (cihaz) | API URL’de Mac IP; backend `0.0.0.0` ile dinlemeli |
| Analiz çok uzun sürüyor | Donut model CPU’da çalışır; normal |

## Komut satırı derlemesi

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
cd SpendingAssistant-iOS
xcodebuild -scheme SpendingAssistant \
  -destination 'platform=iOS Simulator,name=iPhone 17' build
```

Simülatör adları sürüme göre değişir (`iPhone 16e`, `iPhone 17 Pro` vb.). Listelemek için:

```bash
xcrun simctl list devices available | grep iPhone
```
