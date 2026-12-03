# Gael Yogurt POS (Flutter + SQLite)

Paket kode aplikasi kasir dan pencatatan Open PO Gael Yogurt yang mendukung Android 10 (API 29) hingga versi Android terbaru.

## Cara Build APK Tanpa Install Flutter di Laptop (Gratis via GitHub Actions)
1. Buat repository baru di GitHub.
2. Upload seluruh isi folder ini (`lib/`, `pubspec.yaml`, `.github/`, `README.md`) ke repository tersebut.
3. Buka menu **Actions** di repository GitHub Anda.
4. Workflow **Build Gael Yogurt APK** akan berjalan otomatis dan secara otomatis men-generate folder `android/` dengan `minSdk = 29` (Android 10) serta mem-build file `.apk`.
5. Setelah selesai (centang hijau), klik workflow tersebut dan unduh **Gael-Yogurt-POS-APK** di bagian **Artifacts** paling bawah.

## Cara Build APK di Laptop (Jika Flutter Sudah Terpasang)
1. Buka terminal di dalam folder ini.
2. Jalankan: `flutter create --platforms=android .`
3. Buka `android/app/build.gradle` dan pastikan `minSdk = 29`.
4. Jalankan: `flutter pub get`
5. Jalankan: `flutter build apk --release`
6. File APK siap instal berada di `build/app/outputs/flutter-apk/app-release.apk`.
