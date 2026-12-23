# dokumentasi_lapangan (Pertemuan 11)

Praktikum Pertemuan 11: **Akses Penyimpanan Perangkat** (Studi Kasus: Penyimpanan Permanen Aplikasi Dokumentasi Lapangan) — Mata Kuliah Pemrograman Mobile (ST407), Universitas Amikom Yogyakarta.

Oleh: **Yezha Amanando Rifky Zafian (23.11.5629)**

## Fitur Utama (Langkah 1–9)
- Penyimpanan internal permanen khusus aplikasi dengan `path_provider` (`getApplicationDocumentsDirectory`) pada subfolder `dokumentasi_lapangan`.
- Validasi ekstensi berkas (`.jpg`, `.jpeg`, `.png`), penamaan berbasis ID foto, dan pembatasan penghapusan hanya di direktori aplikasi.
- Catatan metadata pendamping `catatan_dokumentasi.json` (`id`, `pathFoto`, `pathPermanen`, `judul`, `keterangan`, `waktuAmbil`).
- Layar `DaftarBerkasScreen` menampilkan nama berkas, ukuran (B/KB/MB), tanggal perubahan, serta konfirmasi hapus yang konsisten dengan metadata JSON.
- Pengiriman parameter `foto` dan `pathFoto` (`foto.pathTampil`) ke `DetailFotoScreen` melalui `Navigator.push`.
- Persistensi data: `muatDariPenyimpanan()` dipanggil otomatis saat aplikasi dibuka (`main.dart`) dan menyaring berkas yang sudah tidak ada.

## Latihan 1–5
1. **Latihan 1 (`latihan-1-ekspor-galeri`):** Ekspor foto permanen ke galeri publik melalui tombol di `DetailFotoScreen` menggunakan package `gal` dan izin `Permission.photos` (`READ_MEDIA_IMAGES`, tanpa `WRITE_EXTERNAL_STORAGE`).
2. **Latihan 2 (`latihan-2-pencarian-berkas`):** Pencarian real-time case-insensitive berdasarkan nama berkas di `DaftarBerkasScreen`.
3. **Latihan 3 (`latihan-3-pengurutan-berkas`):** Pengurutan daftar berkas berdasarkan tanggal (terbaru/terlama) dan ukuran (terbesar/terkecil) langsung tanpa memuat ulang dari disk.
4. **Latihan 4 (`latihan-4-kompres-foto`):** Pengaturan kualitas kompresi (`Asli 100%`, `85%`, `75%`, `50%`) sebelum foto disalin ke penyimpanan permanen beserta tampilan informasi ukuran/kualitas.
5. **Latihan 5 (`latihan-5-backup-restore-json`):** Backup (`catatan_backup_<timestamp>.json`) dan restore catatan JSON pendamping dengan pemuatan ulang otomatis dan penyaringan berkas hilang.

## Cara Menjalankan
```bash
flutter pub get
flutter run
```

## Pengujian Unit
```bash
flutter test
```
