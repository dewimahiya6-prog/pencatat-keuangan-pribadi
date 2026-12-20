# Pencatat Keuangan Pribadi

Aplikasi Flutter **offline** untuk membantu pengguna mencatat transaksi pemasukan dan pengeluaran serta mengelola kategori transaksi. Data disimpan secara lokal menggunakan SQLite sehingga aplikasi tetap dapat digunakan tanpa koneksi internet.

Proyek kelompok mata kuliah **Pemrograman Perangkat Bergerak - Pilihan A**.

---

## 1. Informasi Kelompok

| No | Nama Lengkap | NIM | Kelas | Branch GitHub | Kontribusi |
|----|--------------|-----|-------|---------------|------------|
| 1 | dewi mahiyatul k. | 362558302033 | 2cTRPL | `mayyes` | Setup Repo, Database, Repository |
| 2 | Shinta nuria | 362558302040 | 2cTRPL | `shinta` | CRUD & UI Kategori |
| 3 | Dimas tri ibrahul g. | 3625583020104 | 2cTRPL | `dimas` | CRUD & UI Transaksi, Filter |
| 4 | Hendra yudha prataman| 3625583020101 | 2cTRPL | `Hendraa` | State Management (Provider), Ringkasan Saldo, Tes |

---

## 2. Tujuan Aplikasi

Tujuan dibuatnya aplikasi ini:
1. Membantu pengguna mencatat transaksi pemasukan dan pengeluaran sehari-hari.
2. Menyediakan pengelolaan kategori transaksi (tambah, lihat, ubah, hapus).
3. Menyimpan data secara lokal di perangkat pengguna tanpa membutuhkan internet.
4. Menjaga konsistensi data melalui aturan database (validasi nominal > 0 dan larangan menghapus kategori yang masih dipakai transaksi).
5. Menampilkan ringkasan keuangan berupa total pemasukan, total pengeluaran, dan saldo.

---

## 3. Fitur Aplikasi

### 3.1 Fitur yang Sudah Berjalan
- **Manajemen kategori transaksi**
  - Menambah kategori baru (pemasukan atau pengeluaran).
  - Melihat daftar kategori yang tersimpan.
  - Mengubah kategori melalui form.
  - Menghapus kategori dengan konfirmasi dialog.
- **Aturan penghapusan kategori**
  - Kategori yang sudah digunakan oleh transaksi tidak dapat dihapus.
  - Dicegah di dua lapis: pengecekan `isUsed` pada `CategoryViewModel` dan aturan `ON DELETE RESTRICT` pada foreign key database.
- **Manajemen transaksi**
  - Menambahkan transaksi pemasukan/pengeluaran.
  - Melihat daftar transaksi yang diambil dari database (join dengan tabel kategori).
  - Validasi nominal transaksi harus lebih besar dari 0.
- **Ringkasan keuangan**
  - Menampilkan Total Pemasukan, Total Pengeluaran, dan Saldo.
  - Ringkasan otomatis dihitung ulang setelah kembali dari halaman kategori/transaksi (perbaikan pada `home_view.dart`).
- **Penyimpanan lokal (offline)**
  - Menggunakan SQLite lokal `pencatat_keuangan.db`.
  - Kategori awal otomatis dibuat saat database pertama kali dibentuk.

### 3.2 Fitur yang Sudah Ada di Kode Tetapi Belum Terhubung Penuh ke UI
- **Ubah dan hapus transaksi**
  - Fungsi `updateTransaction` dan `deleteTransaction` sudah tersedia di `TransactionRepository` dan `TransactionViewModel`.
  - Namun tombol/aksi ubah dan hapus transaksi belum ditampilkan di `transaction_list_view.dart`.
- **Filter transaksi berdasarkan bulan dan jenis**
  - Dropdown filter sudah ada di `transaction_list_view.dart`.
  - Saat ini dropdown baru mengubah variabel state, daftar transaksi belum benar-benar tersaring berdasarkan bulan dan jenis tersebut.
  - Fungsi `filterTransactions` dan `getTransactionsByMonth` sebenarnya sudah tersedia di ViewModel dan Repository.
- **Ringkasan per bulan**
  - `SummaryViewModel` saat ini menghitung total keseluruhan transaksi, belum difilter berdasarkan bulan terpilih.

---

## 4. Arsitektur Aplikasi

Aplikasi menerapkan pemisahan tanggung jawab antara UI, state management, repository, dan database.

### 4.1 Diagram Arsitektur

```text
+-----------------------------------------------------------+
|                      View / UI Layer                      |
|-----------------------------------------------------------|
| - HomeView (Ringkasan Keuangan)                           |
| - CategoryListView / CategoryFormView                     |
| - TransactionListView / TransactionFormView               |
+----------------------------+------------------------------+
                             |
                             | memanggil / membaca state
                             v
+-----------------------------------------------------------+
|             ViewModel / State Management Layer            |
|                    (Provider / ChangeNotifier)            |
|-----------------------------------------------------------|
| - SummaryViewModel  : menghitung pemasukan/pengeluaran    |
| - CategoryViewModel : CRUD kategori + cek kategori dipakai|
| - TransactionViewModel: CRUD + filter transaksi           |
+----------------------------+------------------------------+
                             |
                             | memanggil fungsi repository
                             v
+-----------------------------------------------------------+
|                      Repository Layer                     |
|-----------------------------------------------------------|
| - CategoryRepository    : query tabel categories          |
| - TransactionRepository : query tabel transactions + JOIN |
+----------------------------+------------------------------+
                             |
                             | membuka koneksi database
                             v
+-----------------------------------------------------------+
|                   Database Helper Layer                   |
|-----------------------------------------------------------|
| - lib/core/database/database_helper.dart                  |
| - Singleton DatabaseHelper                                |
| - Membuat tabel, foreign key, seed kategori awal          |
| - lib/data/database_helper.dart hanya wrapper export      |
+----------------------------+------------------------------+
                             |
                             v
+-----------------------------------------------------------+
|                 SQLite Lokal (Offline)                    |
|                  pencatat_keuangan.db                     |
|-----------------------------------------------------------|
| - Tabel categories                                        |
| - Tabel transactions                                      |
+-----------------------------------------------------------+
```

### 4.2 Penjelasan Layer
- **View / UI**: Menampilkan halaman dan menerima input pengguna. Menggunakan `Provider` untuk membaca state pada kategori dan ringkasan. Halaman transaksi saat ini sebagian besar menggunakan `FutureBuilder` dan `TransactionRepository` secara langsung.
- **ViewModel**: Mengatur state, memanggil repository, dan memberi notifikasi perubahan melalui `ChangeNotifier`.
- **Repository**: Menjalankan operasi SQL (query, insert, update, delete) ke database.
- **Model**: `Category` dan `TransactionModel` merepresentasikan data tabel dan menyediakan `toMap()` / `fromMap()`.
- **DatabaseHelper**: Singleton yang membuka database, mengaktifkan `PRAGMA foreign_keys = ON`, membuat tabel, menjalankan migrasi versi 1 ke 2, dan mengisi kategori awal.

---

## 5. Skema Database dan Relasi

Database: `pencatat_keuangan.db` (SQLite), versi 2.

### 5.1 Tabel `categories`

| Kolom | Tipe | Constraint | Keterangan |
|-------|------|------------|------------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | ID kategori |
| name | TEXT | NOT NULL | Nama kategori |
| type | TEXT | NOT NULL, CHECK(type IN ('income','expense')) | Jenis kategori |
| created_at | TEXT | NOT NULL | Waktu pembuatan (ISO string) |

### 5.2 Tabel `transactions`

| Kolom | Tipe | Constraint | Keterangan |
|-------|------|------------|------------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | ID transaksi |
| category_id | INTEGER | NOT NULL, FOREIGN KEY REFERENCES categories(id) ON DELETE RESTRICT | Kategori transaksi |
| amount | REAL | NOT NULL, CHECK(amount > 0) | Nominal transaksi |
| date | TEXT | NOT NULL | Tanggal transaksi |
| note | TEXT | NULL | Catatan opsional |

### 5.3 Relasi Antar Tabel

```text
categories (1) -----< (N) transactions
   id                        category_id
```

- Satu kategori dapat digunakan oleh banyak transaksi.
- Setiap transaksi mengacu pada satu kategori melalui `category_id`.
- `category_id` adalah foreign key yang mengacu ke `categories.id`.
- Aturan `ON DELETE RESTRICT` mencegah penghapusan kategori yang masih memiliki transaksi.
- Aplikasi menjalankan `PRAGMA foreign_keys = ON` pada `onConfigure` agar foreign key benar-benar aktif di SQLite.

### 5.4 DDL SQL

```sql
CREATE TABLE categories (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  type TEXT NOT NULL CHECK(type IN ('income', 'expense')),
  created_at TEXT NOT NULL
);

CREATE TABLE transactions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  category_id INTEGER NOT NULL,
  amount REAL NOT NULL CHECK(amount > 0),
  date TEXT NOT NULL,
  note TEXT,
  FOREIGN KEY(category_id) REFERENCES categories(id) ON DELETE RESTRICT
);
```

### 5.5 Data Awal (Seed)
Saat database pertama kali dibuat, aplikasi otomatis menambahkan kategori:
- Makanan (expense)
- Transportasi (expense)
- Gaji (income)
- Belanja (expense)

---

## 6. Struktur Direktori Proyek

```text
pencatat_keuangan_pribadi/
├── android/
├── ios/
├── linux/
├── macos/
├── web/
│   ├── index.html
│   ├── manifest.json
│   ├── favicon.png
│   ├── sqlite3.wasm
│   └── sqflite_sw.js
├── lib/
│   ├── core/
│   │   └── database/
│   │       └── database_helper.dart
│   ├── data/
│   │   ├── database_helper.dart   (wrapper export)
│   │   ├── models/
│   │   │   ├── category.dart
│   │   │   └── transaction_model.dart
│   │   └── repositories/
│   │       ├── category_repository.dart
│   │       └── transaction_repository.dart
│   ├── viewmodels/
│   │   ├── category_viewmodel.dart
│   │   ├── summary_viewmodel.dart
│   │   └── transaction_viewmodel.dart
│   ├── views/
│   │   ├── category/
│   │   │   ├── category_form_view.dart
│   │   │   └── category_list_view.dart
│   │   ├── home/
│   │   │   └── home_view.dart
│   │   └── transaction/
│   │       ├── transaction_form_view.dart
│   │       └── transaction_list_view.dart
│   └── main.dart
├── test/
│   └── models/
│       ├── category_test.dart
│       └── transaction_model_test.dart
├── pubspec.yaml
└── README.md
```

---

## 7. Dependensi

Dependensi utama pada `pubspec.yaml`:

**Dependencies:**
- `flutter` : SDK Flutter.
- `cupertino_icons` : Ikon gaya Cupertino.
- `provider` : State management.
- `sqflite` : Database SQLite lokal untuk Android/iOS.
- `path` : Penggabungan path database.
- `sqflite_common_ffi_web` : Dukungan SQLite untuk Web (WebAssembly).

**Dev Dependencies:**
- `flutter_test` : Pengujian unit/widget.
- `flutter_lints` : Aturan lint kode.
- `sqflite_common_ffi` : Dukungan SQLite untuk lingkungan pengujian desktop.

---

## 8. Cara Menjalankan Aplikasi

### 8.1 Prasyarat
- Flutter SDK sudah terpasang.
- `flutter doctor` menunjukkan status baik.
- Git sudah terpasang.
- Untuk rekomendasi utama: Android Studio beserta Android Emulator (misalnya Medium Phone API 37.2).

### 8.2 Langkah Clone dan Menjalankan

```bash
git clone https://github.com/dewimahiya6-prog/pencatat-keuangan-pribadi.git
cd pencatat-keuangan-pribadi
flutter pub get
flutter run
```

Jika ingin memilih perangkat/emulator tertentu:

```bash
flutter devices
flutter run -d <device-id>
```

### 8.3 Menjalankan di Android Emulator (Disarankan)
1. Buka Android Studio.
2. Jalankan emulator, misalnya `Medium Phone API 37.2`.
3. Pastikan emulator terdeteksi dengan `flutter devices`.
4. Jalankan `flutter run` atau tekan tombol Run di VS Code/Android Studio.

### 8.4 Catatan untuk Platform Web (Chrome)
Kode sudah menyiapkan dukungan Web (`databaseFactoryFfiWeb` dan file `sqlite3.wasm` serta `sqflite_sw.js` di folder `web/`). Namun berdasarkan pengujian di laptop pengembangan, Web/Chrome masih mengalami kendala (lihat bagian **Kendala**). Oleh karena itu, demonstrasi dan uji manual utama dilakukan di **Android Emulator**.

---

## 9. Cara Menjalankan Pengujian

### 9.1 Pengujian Unit / Model

```bash
flutter test
```

Hasil saat pemeriksaan terakhir:

```text
00:07 +7: All tests passed!
```

Artinya 7 pengujian lulus.

File tes yang tersedia:
- `test/models/category_test.dart`
- `test/models/transaction_model_test.dart`

Cakupan pengujian model:
- `Category.toMap()` menghasilkan map dengan key dan value yang benar.
- `Category.toMap()` lalu `Category.fromMap()` mempertahankan data (roundtrip).
- Pengujian model transaksi (konversi map dan pembacaan field hasil JOIN).

Catatan perbaikan yang pernah dilakukan:
- Awalnya 2 tes gagal karena `Category.toMap()` tidak menyertakan `id` secara default.
- Diperbaiki dengan mengubah nilai bawaan parameter `includeId` menjadi `true` di `lib/data/models/category.dart`, sehingga tes lulus 7/7.

### 9.2 Pemeriksaan Statis Kode

```bash
flutter analyze
```

Hasil saat pemeriksaan terakhir:
- Tidak ada error.
- Tidak ada warning serius.
- Terdapat 24 informasi/lint ringan, antara lain:
  - Saran penggunaan `const` pada beberapa widget.
  - Penggunaan `value` pada form field yang sudah deprecated (disarankan `initialValue`).
  - Saran menambahkan parameter `key` pada constructor widget.

---

## 10. Hasil Uji Manual

Pengujian manual dilakukan pada aplikasi yang berjalan di Android (emulator/perangkat Android) dengan data fiktif.

| No | Skenario | Langkah Singkat | Media | Hasil | Keterangan |
|----|----------|-----------------|-------|-------|------------|
| 1 | Menjalankan aplikasi | Jalankan aplikasi | Android | Berhasil | Sampai halaman Ringkasan Keuangan |
| 2 | Ringkasan awal kosong | Buka halaman Ringkasan sebelum ada transaksi | Android | Berhasil | Total Pemasukan Rp 0, Pengeluaran Rp 0, Saldo Rp 0 |
| 3 | Tambah kategori | Tambah kategori `minum` (Pengeluaran) | Android | Berhasil | Kategori tersimpan dan tampil di daftar |
| 4 | Ubah kategori | Ubah `makanan` menjadi `Makanan Ringan` | Android | Berhasil | Perubahan tampil di daftar kategori |
| 5 | Hapus kategori tidak terpakai | Hapus kategori `minum` | Android | Berhasil | Muncul pesan "Kategori berhasil dihapus" |
| 6 | Hapus kategori terpakai | Coba hapus `Makanan Ringan` yang sudah dipakai transaksi | Android | Berhasil dicegah | Muncul pesan "Kategori tidak dapat dihapus karena sudah digunakan transaksi" |
| 7 | Tambah transaksi | Tambah transaksi Rp 25.000 kategori `Makanan Ringan`, tanggal 20/12/2026 | Android | Berhasil | Transaksi tersimpan dan muncul di daftar |
| 8 | Daftar transaksi | Buka halaman Daftar Transaksi | Android | Berhasil | Menampilkan transaksi Rp 30.000, Rp 25.000, dan Rp 50 (beli kopi) |
| 9 | Pembaruan ringkasan saldo | Kembali ke halaman Ringkasan Keuangan setelah transaksi | Android | Berhasil | Total Pengeluaran Rp 55.050, Saldo Rp -55.050 (30.000 + 25.000 + 50) |
| 10 | Menjalankan pengujian otomatis | `flutter test` | Terminal | Berhasil | 7 tes lulus (`+7: All tests passed!`) |
| 11 | Analisis statis kode | `flutter analyze` | Terminal | Berhasil | Tidak ada error, 24 info/lint ringan |
| 12 | Menambah kategori via Web/Chrome | Jalankan `flutter run -d chrome` lalu simpan kategori | Chrome | Gagal | Muncul `Unsupported operation: unsupported result null (null)`; IndexedDB kosong |

---

## 11. Data Fiktif untuk Demo

Semua data berikut adalah **data fiktif** dan aman digunakan saat demonstrasi. Tidak ada data pribadi nyata.

### 11.1 Kategori Fiktif
| Nama Kategori | Jenis |
|---------------|-------|
| Makanan | Pengeluaran (`expense`) |
| Transportasi | Pengeluaran (`expense`) |
| Gaji | Pemasukan (`income`) |
| Belanja | Pengeluaran (`expense`) |
| Kopi | Pengeluaran (`expense`) |
| Uang Saku | Pemasukan (`income`) |

### 11.2 Contoh Transaksi Fiktif
| Tanggal | Kategori | Nominal | Catatan |
|---------|----------|---------|---------|
| 2026-12-20 | Makanan Ringan | Rp 30.000 | Tanpa Catatan |
| 2026-12-20 | Makanan Ringan | Rp 25.000 | Tanpa Catatan |
| 2026-12-20 | Makanan Ringan | Rp 50 | beli kopi |

### 11.2 Contoh Transaksi Fiktif
| Tanggal | Kategori | Nominal | Catatan |
|---------|----------|---------|---------|
| 2026-01-05 | Gaji | Rp 1.500.000 | Gaji bulanan fiktif |
| 2026-01-06 | Makanan | Rp 25.000 | Makan siang fiktif |
| 2026-01-07 | Transportasi | Rp 15.000 | Ongkos fiktif |
| 2026-01-08 | Belanja | Rp 100.000 | Belanja bulanan fiktif |
| 2026-01-09 | Kopi | Rp 18.000 | Kopi susu fiktif |
| 2026-01-10 | Uang Saku | Rp 200.000 | Uang saku fiktif |

### 11.3 Skenario Demo yang Disarankan
1. Buka halaman Ringkasan Keuangan.
2. Masuk ke menu **Lihat Kategori**, tambahkan kategori fiktif `Kopi` (Pengeluaran).
3. Coba hapus kategori `Kopi` sebelum dipakai transaksi (berhasil).
4. Masuk ke menu **Lihat Transaksi**, tambahkan transaksi fiktif:
   - Nominal: `18000`
   - Kategori: `Kopi`
   - Catatan: `Kopi susu fiktif`
5. Kembali ke **Ringkasan Keuangan**, tunjukkan perubahan Total Pengeluaran dan Saldo.
6. Coba hapus kategori `Kopi` yang sudah dipakai transaksi, tunjukkan pesan bahwa kategori tidak dapat dihapus karena sudah digunakan transaksi.

---

## 12. Kendala yang Ditemukan dan Solusinya

### 12.1 SQLite pada Web/Chrome Belum Stabil
- **Gejala awal:** `DatabaseException(getDatabasesPath is null)` saat menjalankan di Chrome.
- **Penyebab:** Fungsi `getDatabasesPath()` tidak tersedia di lingkungan Web.
- **Perbaikan yang sudah dilakukan:**
  - Menambahkan pengecekan `kIsWeb` pada `lib/core/database/database_helper.dart`.
  - Mengatur `databaseFactory = databaseFactoryFfiWeb` di `lib/main.dart` sebelum `runApp`.
- **Gejala lanjutan:** Muncul `Unsupported operation: unsupported result null (null)` saat aplikasi mencoba membaca/menulis database di Chrome, dan IndexedDB masih kosong.
- **Status:** Belum berhasil sepenuhnya di Chrome pada laptop pengembangan.
- **Solusi yang digunakan:** Menjalankan dan menguji aplikasi di **Android Emulator**, karena SQLite native Android berjalan normal dan kategori dapat disimpan serta ditampilkan.

### 12.2 Sebagian Fitur Transaksi Belum Terhubung ke UI
- Tombol ubah dan hapus transaksi belum ada di daftar transaksi.
- Filter bulan dan jenis belum benar-benar menyaring data yang ditampilkan.
- Ringkasan saldo masih menghitung total keseluruhan, belum per bulan.

### 12.3 Lint Ringan
- 24 informasi lint dari `flutter analyze`, sebagian besar saran `const`, penggunaan `value` yang deprecated pada form field, dan saran parameter `key`. Tidak menghalangi jalannya aplikasi.

---

## 13. Pengelolaan Git dan Branch

Rencana alur kerja kelompok:
- Branch utama: `main`.
- Branch anggota: `mahiya`, `shinta`, `dimas`, `Hendraa`.
- Perubahan pada branch masing-masing diperiksa terlebih dahulu sebelum digabungkan ke `main`.
- Tidak menghapus folder `.git` dan tidak menimpa perubahan anggota lain.

---

## 14. Rencana Pengembangan Selanjutnya

Jika waktu memungkinkan:
1. Menghubungkan aksi ubah dan hapus transaksi ke `transaction_list_view.dart`.
2. Menghubungkan dropdown filter bulan dan jenis ke fungsi `filterTransactions` dan `getTransactionsByMonth`.
3. Menyesuaikan ringkasan saldo agar bisa difilter per bulan.
4. Merapikan 24 lint ringan dari `flutter analyze`.
5. Menelusuri lebih lanjut dukungan SQLite Web di Chrome.