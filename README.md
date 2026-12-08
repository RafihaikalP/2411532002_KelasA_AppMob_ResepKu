# ResepKu

Implementasi Modul Praktikum 10 Aplikasi Mobile: animasi Hero, Firebase
Authentication, pengaturan mode gelap dan
tampilan grid disimpan dengan SharedPreferencesAsync, sedangkan favorit dan
catatan pribadi disimpan di SQLite dengan migrasi database versi 1 ke 2.
Fitur Modul 7 dan 8 seperti pencarian, filter cuisine, foto resep, dan detail
tetap tersedia.

## Menjalankan aplikasi

Siapkan project Firebase dan aktifkan metode Email/Password di Firebase
Console. Pasang alat CLI sekali:

```shell
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
```

Di folder proyek jalankan `flutterfire configure` untuk mengganti placeholder
`lib/firebase_options.dart` dan membuat konfigurasi Android. Setelah itu
jalankan `flutter pub get` dan `flutter run`.
Foto resep memerlukan koneksi internet pada Android; logo dan placeholder
tersedia sebagai asset lokal.

Untuk APK rilis bertanda tangan, buat upload keystore lalu isi
`android/key.properties` mengikuti Modul Praktikum 10. Berkas keystore dan
password tidak boleh di-commit.

## Fitur praktikum

- Masuk dan daftar dengan email/password melalui Firebase Authentication.
- Foto resep berpindah dengan Hero dan ikon favorit memakai animasi skala.
- Ikon launcher Android memakai logo ResepKu yang tersedia di assets lokal.
- Home dengan logo, pencarian, filter cuisine, serta pilihan tampilan list/grid
  yang tetap tersimpan setelah aplikasi dibuka ulang.
- Mode gelap dan urutan favorit (terbaru atau nama A–Z) disimpan di perangkat.
- Favorit tersimpan di SQLite; catatan pribadi tetap tersimpan setelah aplikasi
  dibuka ulang dan data versi 1 dimigrasikan tanpa dihapus.
- Hapus satu favorit atau semua favorit dengan konfirmasi.
- Detail resep dengan foto, jumlah porsi, kalori, bahan, dan langkah memasak.
- Pengaturan menampilkan akun aktif dan menyediakan tombol keluar.
- Footer identitas dari Modul 6 tetap dipertahankan.
