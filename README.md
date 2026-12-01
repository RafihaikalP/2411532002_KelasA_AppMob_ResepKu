# ResepKu

Implementasi Modul Praktikum 9 Aplikasi Mobile: pengaturan mode gelap dan
tampilan grid disimpan dengan SharedPreferencesAsync, sedangkan favorit dan
catatan pribadi disimpan di SQLite dengan migrasi database versi 1 ke 2.
Fitur Modul 7 dan 8 seperti pencarian, filter cuisine, foto resep, dan detail
tetap tersedia.

## Menjalankan aplikasi

Jalankan `flutter pub get`, lalu `flutter run` dari folder proyek ini.
Foto resep memerlukan koneksi internet pada Android; logo dan placeholder
tersedia sebagai asset lokal.

## Fitur praktikum

- Home dengan logo, pencarian, filter cuisine, serta pilihan tampilan list/grid
  yang tetap tersimpan setelah aplikasi dibuka ulang.
- Mode gelap dan urutan favorit (terbaru atau nama A–Z) disimpan di perangkat.
- Favorit tersimpan di SQLite; catatan pribadi tetap tersimpan setelah aplikasi
  dibuka ulang dan data versi 1 dimigrasikan tanpa dihapus.
- Hapus satu favorit atau semua favorit dengan konfirmasi.
- Detail resep dengan foto, jumlah porsi, kalori, bahan, dan langkah memasak.
- Footer identitas dari Modul 6 tetap dipertahankan.
