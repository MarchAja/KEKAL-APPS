# KEKAL APPS

Aplikasi mobile **pengelolaan gereja** yang berjalan sepenuhnya **offline**. Dirancang untuk dipegang oleh satu pengurus (admin) untuk mengelola data jemaat dan keuangan gereja tanpa perlu internet maupun login.

## Fitur Utama

### 1. Beranda (Dashboard)
- **Saldo Kas** otomatis: total pemasukan (persembahan + perpuluhan) dikurangi pengeluaran.
- Ringkasan bulan berjalan: jumlah jemaat, persembahan, perpuluhan, dan pengeluaran.
- **Grafik batang** pemasukan 6 bulan terakhir.
- Daftar **ulang tahun jemaat** pada bulan berjalan.
- Tarik layar ke bawah untuk menyegarkan data.

### 2. Data Jemaat
- Tambah, ubah, dan hapus data jemaat (nama, alamat, telepon, tanggal lahir).
- **Pencarian** jemaat berdasarkan nama.
- Tanggal lahir dipakai untuk fitur pengingat ulang tahun di Beranda.

### 3. Keuangan
Terdiri dari tiga kategori dalam satu layar dengan **pemilih bulan** (rekap per bulan):
- **Persembahan** — dengan **kategori** (Mingguan, Pembangunan, Syukur, Diakonia, Lainnya) dan filter per kategori.
- **Korban Perpuluhan** — input manual nama jemaat + jumlah, beserta **rekap total per jemaat** (ikon di kanan atas).
- **Pengeluaran (Kas Keluar)** — pencatatan pengeluaran gereja.
- **Laporan PDF**: cetak/bagikan ringkasan + detail keuangan bulan terpilih (ikon PDF di kanan atas).

### 4. Pengaturan
- **Backup Data** — menyimpan salinan database ke file.
- **Restore Data** — memulihkan data dari file backup.
- Informasi aplikasi.

## Cara Penggunaan

1. **Buka aplikasi** — langsung masuk tanpa login.
2. **Tambah jemaat**: buka tab **Jemaat** → tombol **+** → isi data → **Simpan**.
3. **Catat keuangan**: buka tab **Keuangan** → pilih tab kategori (Persembahan/Perpuluhan/Pengeluaran) → tombol **+** → isi tanggal, jumlah, dan keterangan/nama → **Simpan**.
4. **Ganti bulan**: gunakan panah **◀ ▶** di atas untuk melihat rekap bulan lain.
5. **Filter persembahan**: pada tab Persembahan, ketuk chip kategori (Semua/Mingguan/dst).
6. **Rekap perpuluhan per jemaat**: pada tab Perpuluhan, ketuk ikon di kanan atas.
7. **Cetak laporan**: di layar Keuangan, ketuk ikon **PDF** untuk membuat laporan bulan terpilih, lalu simpan atau bagikan.
8. **Hapus data**: geser item ke kiri pada daftar (akan ada konfirmasi).
9. **Backup berkala**: buka **Pengaturan** → **Backup Data**, simpan ke tempat aman (mis. Google Drive). Pulihkan lewat **Restore Data** bila diperlukan.

> Setelah melakukan **Restore**, tutup dan buka kembali aplikasi agar seluruh data tersegarkan.

## Teknologi

- **Flutter** (Dart) — aplikasi Android/iOS dari satu basis kode.
- **SQLite** (`sqflite`) — penyimpanan data lokal di perangkat.
- `intl` (format Rupiah & tanggal Indonesia), `file_picker` (backup/restore), `pdf` + `printing` (laporan), `fl_chart` (grafik).

## Keamanan & Privasi

- Sepenuhnya **offline** — tanpa izin internet, data tidak dikirim ke mana pun.
- Data tersimpan di area privat aplikasi (sandbox Android).
- `allowBackup` dinonaktifkan agar data tidak dapat diekstrak melalui `adb backup`.
- Catatan: file hasil **Backup** tidak terenkripsi — simpan di tempat yang aman.

## Menjalankan dari Kode Sumber

Membutuhkan [Flutter SDK](https://docs.flutter.dev/get-started/install).

```bash
flutter pub get          # ambil dependency
flutter run              # jalankan ke perangkat/emulator
flutter build apk --release   # buat APK rilis
```

APK hasil build berada di `build/app/outputs/flutter-apk/app-release.apk`.
