# Cara Build Release CryptoWatch (v1.1.0)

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

Format di `pubspec.yaml`: `version: 1.1.0+110` = nama versi `1.1.0`, versionCode `110`.

Aturan versionCode: `mayor x 100 + minor x 10 + patch`.

| Versi Play | pubspec |
|---|---|
| 1.0.0 | `1.0.0+100` |
| 1.1.0 | `1.1.0+110` |
| 1.1.1 | `1.1.1+111` |
| 1.2.0 | `1.2.0+120` |

Jadi versionCode selalu naik sendiri, dan angkanya bisa dibaca balik jadi nama versi. VersionCode yang sudah pernah di-upload tidak boleh dipakai ulang.

Jangan lupa ganti juga `var versiApp` di `lib\layar\pengaturan.dart`, karena Play tidak mengisi nomor versi ke app.
