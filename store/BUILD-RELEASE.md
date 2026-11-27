# Cara Build Release CryptoWatch (v1.0.1+2)

Kunci CoinGecko **tidak disimpan di repo**. Kunci dioper saat build:

```powershell
cd C:\Users\acerr\Documents\papb_crypto
$env:JAVA_HOME="C:\Program Files\Android\Android Studio\jbr"

flutter build appbundle --release --dart-define=CG_KEY=<KUNCI_DEMO>
flutter build apk --release --dart-define=CG_KEY=<KUNCI_DEMO>
```

Hasil:
- `build\app\outputs\bundle\release\app-release.aab` → upload Play
- `build\app\outputs\flutter-apk\app-release.apk` → pasang langsung ke HP

Kalau lupa `--dart-define`, app tetap jalan tapi memakai endpoint publik tanpa kunci (sering kena `429`). Tidak ada error build.

## Kenapa begitu
`lib\layanan\api_koin.dart` membaca:
```dart
var kunciApi = const String.fromEnvironment('CG_KEY');
```
Kosong kalau tidak dioper. Kalau ada, semua permintaan mengirim header `x-cg-demo-api-key`.

## Retry
Permintaan yang kena `429` atau `5xx` dicoba sekali lagi setelah 2 detik sebelum dianggap gagal.

## Naik versi
Setiap upload ke Play harus naik `version` di `pubspec.yaml` (mis. `1.0.2+3`). `+3` adalah versionCode, tidak boleh dipakai ulang.
