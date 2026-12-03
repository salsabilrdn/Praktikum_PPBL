# Blog Post Modul 11

Aplikasi Flutter untuk mengonsumsi REST API Blog Post Laravel. Susunan `lib` dan komponen mengikuti 32 langkah pada materi dosen *Membuat Konsumsi API Flutter* yang bernomor Modul 12.

Nama: Salsabila Rahmadina  
NIM: 707012400067

## Menjalankan aplikasi

1. Jalankan MySQL dan backend pada `Praktikum/Pekan 10/praktikum_laravel_707012400067`.
2. Dari folder backend jalankan `php artisan serve --host=0.0.0.0 --port=8000`.
3. Dari folder ini jalankan `flutter pub get` dan `flutter run`.

Alamat bawaan adalah `http://10.0.2.2:8000/api` untuk Android Emulator. Untuk HP fisik gunakan IP laptop pada jaringan yang sama:

```powershell
flutter run --dart-define=API_BASE_URL=http://IP_LAPTOP:8000/api
```

Izin INTERNET dan HTTP lokal sudah ditambahkan pada AndroidManifest.xml. Konfigurasi tersebut diperlukan untuk server pengembangan lokal.

## Fitur

- Daftar dan detail artikel dapat dibaca sebagai tamu.
- Registrasi, login dengan Sanctum, penyimpanan token shared_preferences, pemulihan sesi, dan logout.
- CRUD artikel; tombol ubah dan hapus hanya tampil untuk pemilik artikel.
- Lampiran gambar atau dokumen maksimal 5 MB, pratinjau gambar, ganti lampiran dengan POST dan `_method=PATCH`, hapus lampiran dengan `remove_file=1`.
- AuthCubit dan PostCubit memisahkan logika dari halaman. ApiService menangani respons dan pesan validasi dari Laravel.

## Validasi dan pengujian

```powershell
flutter analyze
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/blog_test.dart -d ID_EMULATOR
flutter build apk --release
```

Tes integrasi berkomunikasi dengan backend Laravel yang nyata. Driver menyimpan tangkapan layar PNG aplikasi ke `docs/bukti` beserta catatan metode, endpoint, dan status HTTP pada `integration-results.json`. Akun pengujian memakai alamat email unik setiap proses agar kasus duplikat 409 dapat diulang.

Pada tes otomatis, hasil pemilihan file diberikan lewat channel FilePicker dengan jalur file fixture yang benar. Aplikasi tetap membaca byte file, menampilkan pratinjau, memeriksa batas ukuran, dan mengirim multipart ke Laravel. Dialog pemilih file Android perlu diperiksa tersendiri bila demonstrasi manual dilakukan. Fixture gambar berada pada `docs/fixtures/lampiran_flutter.jpg`.

Tes pemulihan sesi membuat instansi MyApp dan ApiService baru tanpa menghapus token. Kondisi koneksi gagal memakai port uji 8999 yang tidak menjalankan server, sehingga backend aktif tidak perlu dihentikan. Endpoint lampiran diperiksa melalui respons file HTTP 200; pemeriksaan tambahan pada APK release berhasil membuka lampiran di Chrome Android, dengan bukti native-lampiran-di-browser.png.

APK rilis dihasilkan pada `build/app/outputs/flutter-apk/app-release.apk`. Folder `build`, `.dart_tool`, dan rahasia konfigurasi backend tidak diperlukan pada repositori sumber.

Konfigurasi Gradle proyek membatasi heap Java, memakai satu worker, dan menetapkan `shrink=false` agar kompilasi praktikum lebih ringan pada laptop. APK tetap dibangun menggunakan `flutter build apk --release` sehingga kode Dart memakai AOT release. Optimasi ukuran bytecode Java/Kotlin melalui R8 dilewati; ukuran APK menjadi lebih besar. Opsi ini hanya berlaku pada proyek ini dan tidak mengubah konfigurasi Gradle global.

## Hasil pemeriksaan akhir

Rangkaian integrasi Laravel telah lulus; lihat `docs/bukti/hasil-pengujian.txt`. Kedua APK release juga diperiksa melalui penghentian proses aplikasi dan pembukaan kembali dari launcher. Identitas pengguna pulih tanpa login ulang. Server Laravel benar-benar dihentikan lalu dihidupkan kembali, dan tombol Coba Lagi berhasil memuat data. Bukti asli dan SHA-256 tersedia pada `native-persistence.json`, `native-server-recovery.json`, serta PNG yang dirujuk.
