# SiPustaka Mobile

Aplikasi Flutter untuk konsumsi REST API SiPustaka menggunakan http, Cubit, dan token Sanctum. Proyek praktikum Salsabila Rahmadina, NIM 707012400067.

## Menjalankan aplikasi

1. Jalankan MySQL dan proyek API SiPustaka dari Pekan 10.
2. Pada folder backend jalankan `php artisan serve --host=0.0.0.0 --port=8001`.
3. Pada folder proyek Flutter jalankan `flutter pub get`, kemudian `flutter run`.

Alamat default emulator adalah `http://10.0.2.2:8001/api`. Untuk HP pada jaringan yang sama, gunakan `flutter run --dart-define=API_BASE_URL=http://IP_LAPTOP:8001/api`. Periksa alamat IPv4 laptop melalui `ipconfig`.

## Susunan kode

- `config`: alamat API, batas waktu request, warna, dan tema.
- `models`: User, Book, Loan, dan berkas sampul.
- `services`: ApiService dan ApiException.
- `cubits`: AuthCubit, BookCubit, LoanCubit, serta state masing-masing.
- `pages`: login, registrasi, katalog, detail, form buku, dan daftar peminjaman.
- `widgets` dan `utils`: field, tombol, tampilan informasi, dan SnackBar.

## Fitur

Katalog dan detail buku bersifat publik. Setelah login, pengguna dapat menambah, mengubah, dan menghapus buku, mengunggah atau mengganti sampul jpg/jpeg/png maksimal 2 MB, meminjam buku, melihat peminjaman sendiri, mengubah status menjadi Dikembalikan, dan menghapus catatan peminjaman. Laravel menentukan kepemilikan peminjaman dan aplikasi menampilkan pesan penolakan dari server.

Login menyimpan `access_token` menggunakan shared_preferences. Saat dibuka kembali, token dibaca dan diperiksa melalui `/auth/me`. Logout mencabut token pada Laravel lalu menghapus token perangkat. Form registrasi berisi nama, email, dan password; field password_confirmation dikirim dengan nilai password untuk memenuhi validasi backend.

## Pemeriksaan dan bukti

`flutter analyze` lulus tanpa masalah. Pengujian antarmuka tersedia pada `integration_test/sipustaka_test.dart` dan dijalankan dengan:

```
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/sipustaka_test.dart -d emulator-5556
```

Driver menyimpan PNG asli aplikasi di `docs/bukti`, beserta hasil dan jejak method, path, status HTTP, serta waktu pada `integration-results.json`. Jejak tidak merekam token, password, atau isi request.

Pemilihan berkas native dipasok fixture melalui hook pengujian. Pratinjau, validasi ukuran/ekstensi, unggahan multipart, dan seluruh respons API tetap dijalankan oleh aplikasi Flutter dan Laravel nyata. Validasi lokal tidak diberi label HTTP 422. Tes tambahan mengirim berkas txt langsung melalui Cubit untuk memeriksa validasi 422 Laravel.

Backend SiPustaka yang sudah dibuat pada Pekan 10 mengembalikan HTTP 422 untuk email yang telah terdaftar. ApiService tetap menangani 409 agar dapat menerima kontrak server yang menggunakannya. Backend lama dipertahankan.

Skenario server tidak tersedia memakai alamat `http://10.0.2.2:8999/api`, yang tidak memiliki server berjalan. Bukti pemulihan sesi pada integration test menggunakan ApiService baru dan shared_preferences asli; pemeriksaan restart proses APK release juga telah berhasil dan didokumentasikan pada bagian hasil pemeriksaan akhir.

## Membuat APK

Jalankan `flutter build apk --release`. APK tersedia di `build/app/outputs/flutter-apk/app-release.apk`. Untuk HP, sesuaikan API_BASE_URL pada perintah build. Folder build dan .dart_tool tidak perlu diunggah ke repositori.

## Hasil pemeriksaan akhir

Rangkaian integrasi Laravel telah lulus; lihat `docs/bukti/hasil-pengujian.txt`. Kedua APK release juga diperiksa melalui penghentian proses aplikasi dan pembukaan kembali dari launcher. Identitas pengguna pulih tanpa login ulang. Server Laravel benar-benar dihentikan lalu dihidupkan kembali, dan tombol Coba Lagi berhasil memuat data. Bukti asli dan SHA-256 tersedia pada `native-persistence.json`, `native-server-recovery.json`, serta PNG yang dirujuk.

## Tema antarmuka

SiPustaka menggunakan gradasi pink rose (#C2185B dan #DB2777), latar pink muda (#FFF4F8), dan placeholder sampul pink pastel. Warna status berhasil dan gagal tetap mengikuti makna masing-masing.

## Revisi warna pink

Rangkaian integrasi tema pink lulus dan menghasilkan 31 screenshot baru. Bukti penghentian proses APK dan pemulihan server dari versi awal disimpan sebagai riwayat di `docs/bukti/riwayat_sebelum_pink`; bukti tersebut bukan pengujian ulang APK pink.
