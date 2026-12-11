# Pencatat Keuangan Pribadi

Aplikasi Flutter **offline** untuk mahasiswa mengelola uang bulanan. Proyek kelompok Pemrograman Perangkat Bergerak - **Pilihan A**.

## Anggota Kelompok

| No | Nama Lengkap | NIM | Kelas | Branch GitHub | Kontribusi |
|----|--------------|-----|-------|---------------|------------|
| 1  | Mahiya       | [362558302033] | [2cTRPL] | `mahiya` | Setup Repo, Database, Repository |
| 2  | Shinta       | [NIM] | [Kelas] | `shinta` | CRUD & UI Kategori |
| 3  | Dimas        | [NIM] | [Kelas] | `dimas` | CRUD & UI Transaksi, Filter |
| 4  | Hendra       | [NIM] | [Kelas] | `hendra` | State Management (Provider), Ringkasan Saldo, Tes |

## Fitur Utama
- Kelola kategori pemasukan & pengeluaran.
- Kelola transaksi pemasukan & pengeluaran.
- Validasi nominal transaksi harus > 0.
- Ringkasan total pemasukan, pengeluaran, dan saldo per bulan terpilih.
- Filter transaksi berdasarkan bulan dan jenis.
- Sepenuhnya offline (menggunakan SQLite).

## Cara Menjalankan
Prasyarat: Pastikan Flutter SDK sudah terinstal dan `flutter doctor` berstatus hijau.
```bash
git clone https://github.com/dewimahiya6-prog/pencatat-keuangan-pribadi.git
cd pencatat-keuangan-pribadi
flutter pub get
flutter run