# SiPustaka API 707012400067

Tugas Praktikum Modul 10 nomor 1, mengikuti materi REST API Laravel dosen. Proyek ini mengelola buku, sampul buku, dan peminjaman milik pengguna yang login. Laravel 12, PHP 8.2 atau lebih baru, MySQL/MariaDB XAMPP, dan Laravel Sanctum digunakan untuk implementasinya.

## Menjalankan

1. Aktifkan MySQL di XAMPP dan buat database `db_sipustaka` dengan collation `utf8mb4_unicode_ci`.
2. Jalankan `composer install`, salin `.env.example` menjadi `.env`, lalu sesuaikan koneksi MySQL. Pada komputer praktikum ini `.env` sudah disiapkan.
3. Jalankan `php artisan key:generate` dan `php artisan migrate` pada instalasi baru.
4. Jalankan `php artisan serve --host=127.0.0.1 --port=8001`.

URL API adalah `http://localhost:8001/api`. Port 8001 dipakai agar proyek Blog Post yang berjalan di port 8000 tetap dapat digunakan.

Untuk menguji aturan `max:2048` dengan PNG berukuran lebih dari 2 MB, PHP harus menerima unggahan yang lebih besar sebelum validasi Laravel. Server pengujian dapat dijalankan langsung dengan:

```powershell
php -d upload_max_filesize=8M -d post_max_size=12M -S 127.0.0.1:8001 -t public vendor/laravel/framework/src/Illuminate/Foundation/resources/server.php
```

## Struktur data

- `books`: judul, penulis, penerbit, tahun_terbit, stok, cover, cover_name, dan timestamps.
- `loans`: book_id, user_id, tanggal_pinjam, tanggal_kembali, status, dan timestamps.
- Foreign key menghubungkan loans ke books dan users. Status hanya `Dipinjam` atau `Dikembalikan`.
- `user_id` peminjaman diambil dari token. Pengguna hanya dapat melihat daftar miliknya sendiri; perubahan dan penghapusan milik pengguna lain ditolak dengan 403.
- Kolom cover menyimpan lokasi privat dan disembunyikan pada JSON. Atribut cover_url menunjuk endpoint publik.

## Endpoint

| Metode | URL | Akses |
|---|---|---|
| POST | /api/auth/register | Publik |
| POST | /api/auth/login | Publik |
| GET | /api/auth/me | Bearer token |
| POST | /api/auth/logout | Bearer token |
| GET | /api/books | Publik |
| GET | /api/books/{id} | Publik |
| GET | /api/books/{id}/cover | Publik |
| POST | /api/books | Bearer token |
| PATCH | /api/books/{id} | Bearer token |
| DELETE | /api/books/{id} | Bearer token |
| GET | /api/loans | Bearer token |
| GET | /api/loans/{id} | Bearer token pemilik |
| POST | /api/loans | Bearer token |
| PATCH | /api/loans/{id} | Bearer token pemilik |
| DELETE | /api/loans/{id} | Bearer token pemilik |

## Validasi dan upload

Form Request memvalidasi semua isian sebelum controller menyimpan data. Tahun terbit dan stok harus bilangan bulat; stok tidak boleh negatif. ID buku pada peminjaman harus ada di tabel books, tanggal kembali tidak boleh sebelum tanggal pinjam, dan status mengikuti dua nilai yang ditentukan modul.

Field upload bernama `cover`, bersifat opsional, berformat jpg/jpeg/png, dan berukuran maksimal 2048 KB. Saat mengganti sampul, gunakan `POST /api/books/{id}` dengan body form-data berisi `_method=PATCH` dan cover bertipe File. File disimpan pada `storage/app/private/books`, dan sampul lama dihapus setelah penggantian berhasil atau buku dihapus.

## Pengujian

Collection Postman berada di `postman/SiPustaka_707012400067.postman_collection.json`. Jalankan request sesuai urutan nomor. Collection membuat akun uji dengan email unik, menyimpan token serta ID dari respons, lalu mencabut token melalui logout pada akhir pengujian. Password akun uji adalah `Praktikum123!`.

Salin empat file dari `postman/fixtures` ke `%USERPROFILE%/Postman/files/SiPustaka_707012400067` sebelum mengimpor collection. Pada komputer praktikum ini berkas sudah disalin. Request 08 memakai `sampul-awal.jpg`, 14 memakai `terlalu-besar.png`, 15 memakai `format-salah.txt`, dan 16 memakai `sampul-baru.jpg`. Collection menggunakan path relatif terhadap folder kerja Postman sehingga dapat dijalankan pada Collection Runner. Lihat [dokumentasi folder kerja Postman](https://learning.postman.com/latest-v-12/docs/getting-started/installation/settings/working-directory).

Pengujian kode dapat dijalankan dengan `php artisan test --filter=SiPustakaApiTest`. Pengujian ini memakai SQLite dalam memori dan penyimpanan file khusus pengujian sehingga database MySQL praktikum tidak dihapus. Hasil pengujian dan screenshot Postman disimpan di `docs/bukti`.

Hasil praktikum: collection final **SiPustaka 707012400067 Final Modul 10** menjalankan 36 request dengan **38 pemeriksaan lulus, 0 gagal, dan 0 error**. Pengujian fitur Laravel menghasilkan **5 tes lulus dengan 62 assertions**. Bukti asli Postman tersedia pada `docs/bukti/00-ringkasan-runner.png` dan `01.png` sampai `36.png`; `provenance.json` mencatat nama berkas serta SHA-256-nya.

Dokumentasi laporan diperbarui pada 29 November 2026 dengan pengujian langsung melalui request editor Postman bertema terang. Collection `postman/SiPustaka_Dokumentasi_Jelas.postman_collection.json` memakai alamat server lengkap agar endpoint mudah dibaca. Folder `docs/bukti-jelas` memuat 36 hasil request, dua tampilan tambahan form-data, dan tujuh screenshot kode asli dari Visual Studio Code. PNG disimpan utuh; pemotongan area yang relevan dilakukan di Word. Pada rangkaian pengujian tersebut, buku bersampul memiliki ID 12, buku tanpa sampul ID 13, dan peminjaman ID 4. Token kedua akun dicabut melalui logout pada akhir rangkaian.
