# Modul 11 — Konsumsi API Flutter

Salsabila Rahmadina — 707012400067 — D4SIKC-48-01.

## Isi

- `mobile11`: Blog Post, autentikasi, CRUD artikel, dan lampiran.
- `sipustaka_mobile_707012400067`: SiPustaka dengan tema pink, buku, sampul, dan peminjaman.
- `docs/bukti` pada setiap aplikasi: screenshot dan catatan pengujian. Bukti SiPustaka sebelum revisi warna dipisahkan pada folder riwayat.

Backend ada di repositori ini pada `Modul_10/praktikum_laravel_707012400067` dan `Modul_10/sipustaka_api_707012400067`.

## Menjalankan

Aktifkan MySQL. Jalankan API Blog Post pada port 8000 atau SiPustaka pada port 8001 dari proyek backend yang sesuai:

```sh
php artisan serve --host=0.0.0.0 --port=8001
```

Dari folder aplikasi Flutter, jalankan `flutter pub get`. Untuk HP melalui USB:

```sh
adb reverse tcp:8001 tcp:8001
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8001/api
```

Untuk Blog Post, ganti port menjadi 8000. Untuk Android Emulator gunakan `http://10.0.2.2:8001/api`; untuk HP melalui Wi-Fi gunakan IP laptop pada jaringan yang sama. Selalu berikan `API_BASE_URL` sesuai perangkat.

APK release dapat dibangun dengan alamat yang sama:

```sh
flutter build apk --release --dart-define=API_BASE_URL=http://127.0.0.1:8001/api
```

APK ada di `build/app/outputs/flutter-apk/app-release.apk`. Arsip ini berisi kode sumber; hasil build, cache, dan konfigurasi lokal dikecualikan dari Git.
