# SOFTWARE REQUIREMENTS SPECIFICATION (SRS)
## CAWIS — Personal Finance Tracker
**Versi:** 1.0  
**Status:** Draft  
**Dokumen Acuan:** PRD CAWIS v1.1  
**Platform Utama:** Android  
**Tanggal:** 22 Desember 2026

---

# 1. Pendahuluan

## 1.1 Tujuan Dokumen

Software Requirements Specification (SRS) ini menjelaskan kebutuhan perangkat lunak CAWIS secara terstruktur sebagai acuan dalam proses perancangan, implementasi, pengujian, dan pemeliharaan aplikasi.

Dokumen mencakup:
- Kebutuhan fungsional.
- Kebutuhan nonfungsional.
- Aktor dan hak akses.
- Use case.
- Aturan bisnis.
- Validasi data.
- Penanganan kesalahan.
- Kriteria penerimaan sistem.
- Batasan dan dependensi teknis.

## 1.2 Ruang Lingkup Sistem

CAWIS merupakan aplikasi pencatatan dan pengelolaan keuangan pribadi berbasis Android.

Sistem memungkinkan pengguna untuk:
1. Mencatat pemasukan dan pengeluaran.
2. Mengelola rekening dan dompet digital.
3. Mencatat transfer antar-akun.
4. Mendeteksi transaksi dari notifikasi bank dan e-wallet yang didukung.
5. Mengelola alokasi dana melalui Pocket.
6. Mengatur anggaran melalui Budget.
7. Membuat dan memantau Financial Goals.
8. Melihat laporan dan analisis keuangan.
9. Menyimpan data secara lokal.
10. Mengaktifkan sinkronisasi cloud secara opsional.

## 1.3 Definisi dan Terminologi

| Istilah | Definisi |
|---|---|
| Account | Rekening bank atau dompet digital yang dimiliki pengguna. |
| Transaction | Aktivitas pemasukan, pengeluaran, atau transfer. |
| Income | Transaksi yang menambah saldo akun. |
| Expense | Transaksi yang mengurangi saldo akun. |
| Transfer | Pemindahan saldo antar-akun milik pengguna. |
| Category | Kategori untuk mengelompokkan transaksi. |
| Pocket | Alokasi dana berdasarkan kebutuhan atau tujuan tertentu. |
| Budget | Batas pengeluaran untuk kategori dan periode tertentu. |
| Financial Goal | Target keuangan yang ingin dicapai pengguna. |
| Notification Listener | Komponen Android untuk menerima notifikasi yang diizinkan pengguna. |
| Local-first | Pendekatan penyimpanan dengan database lokal sebagai sumber data utama. |
| Cloud Sync | Fitur sinkronisasi data lokal dengan server cloud. |

---

# 2. Deskripsi Umum Sistem

## 2.1 Perspektif Produk

CAWIS merupakan aplikasi mobile mandiri dengan pendekatan local-first.

Sistem terdiri dari beberapa komponen:

1. **Flutter Application** — Menangani antarmuka, navigasi, dan interaksi pengguna.
2. **Kotlin Native Integration** — Menangani akses notifikasi Android.
3. **Rust Core Engine** — Menangani business logic, parsing, validasi, perhitungan keuangan, dan operasi database lokal.
4. **SQLite** — Database utama pada perangkat.
5. **Cloud Backend** — Menangani sinkronisasi data apabila pengguna mengaktifkan Cloud Sync.
6. **Neon PostgreSQL** — Database cloud opsional.

## 2.2 Arsitektur Sistem

```text
┌─────────────────────────────────────┐
│          Flutter Application        │
│                                     │
│  UI / Navigation / Riverpod         │
│                                     │
└──────────────┬──────────────────────┘
               │
        flutter_rust_bridge
               │
┌──────────────▼──────────────────────┐
│             Rust Core               │
│                                     │
│  - Transaction Management           │
│  - Notification Parser              │
│  - Transaction Validator             │
│  - Duplicate Detection              │
│  - Financial Calculation            │
│  - SQLite Repository                │
│  - Sync Engine                       │
└──────────────┬──────────────────────┘
               │
          SQLite Local DB

Android NotificationListenerService
               │
               ▼
         Flutter / Dart
               │
               ▼
           Rust Core

Cloud Sync (Optional)
               │
               ▼
       Hono Backend API
               │
               ▼
       Drizzle ORM
               │
               ▼
        Neon PostgreSQL
```

## 2.3 Karakteristik Pengguna

| Aktor | Deskripsi |
|---|---|
| User | Pengguna aplikasi yang mengelola data keuangan pribadi. |
| Android OS | Sistem operasi yang menyediakan layanan notifikasi dan keamanan perangkat. |
| Cloud API | Sistem eksternal yang menerima permintaan sinkronisasi. |

CAWIS pada MVP tidak memiliki role administrator atau operator internal.

## 2.4 Lingkungan Operasional

| Komponen | Teknologi |
|---|---|
| Platform | Android |
| Mobile Framework | Flutter |
| Programming Language | Dart |
| State Management | Riverpod |
| Native Integration | Kotlin |
| Core Engine | Rust |
| Rust Bridge | flutter_rust_bridge |
| Local Database | SQLite |
| SQLite Library | rusqlite |
| Backend | Hono + TypeScript |
| Runtime | Node.js |
| ORM | Drizzle ORM |
| Cloud Database | Neon PostgreSQL |
| Validation | Zod |
| Hosting | Vercel |

Minimum Android SDK dan versi minimum perangkat masih berstatus TBD.

---

# 3. Kebutuhan Fungsional

Setiap kebutuhan memiliki ID unik untuk mempermudah penelusuran requirement dan pembuatan test case.

Prioritas:
- **Must Have:** Wajib tersedia pada MVP.
- **Should Have:** Penting, tetapi dapat dipertimbangkan berdasarkan kebutuhan implementasi.
- **Could Have:** Fitur tambahan.

## 3.1 Onboarding

### FR-ONB-001 — Menampilkan Onboarding
Sistem harus menampilkan lima halaman onboarding kepada pengguna baru.

### FR-ONB-002 — Navigasi Onboarding
Pengguna dapat berpindah antarhalaman onboarding.

### FR-ONB-003 — Memulai Aplikasi
Sistem harus menyediakan tombol Mulai Sekarang untuk menyelesaikan onboarding.

### FR-ONB-004 — Menyimpan Status Onboarding
Sistem harus menyimpan status onboarding agar tidak ditampilkan kembali pada pembukaan aplikasi berikutnya, kecuali pengguna menghapus data aplikasi atau melakukan reset yang relevan.

**Prioritas:** Must Have.

## 3.2 Dashboard

### FR-DASH-001 — Menampilkan Total Balance
Sistem harus menampilkan total saldo dari seluruh akun aktif.

Perhitungan:

`Total Balance = SUM(Saldo Seluruh Akun Aktif)`

### FR-DASH-002 — Menyembunyikan Saldo
Pengguna dapat menyembunyikan atau menampilkan nominal saldo.

### FR-DASH-003 — Menampilkan Ringkasan Keuangan
Sistem harus menampilkan total pemasukan dan pengeluaran berdasarkan periode yang dipilih.

### FR-DASH-004 — Menampilkan Financial Overview
Sistem harus menampilkan grafik ringkasan keuangan.

### FR-DASH-005 — Menampilkan Pocket
Sistem harus menampilkan beberapa Pocket yang dimiliki pengguna.

### FR-DASH-006 — Menampilkan Recent Transactions
Sistem harus menampilkan transaksi terbaru berdasarkan tanggal transaksi.

### FR-DASH-007 — Menampilkan Financial Goals
Sistem dapat menampilkan ringkasan target keuangan apabila pengguna memiliki target aktif.

**Prioritas:** Must Have.

## 3.3 Account Management

### FR-ACC-001 — Membuat Account
Pengguna dapat membuat akun keuangan baru.

Data akun:
- Account ID.
- Nama akun.
- Jenis akun.
- Nama penyedia.
- Saldo awal.
- Saldo saat ini.
- Status akun.
- Created At.
- Updated At.

### FR-ACC-002 — Mengubah Account
Pengguna dapat mengubah informasi akun.

### FR-ACC-003 — Mengarsipkan Account
Pengguna dapat mengarsipkan akun yang tidak digunakan.

### FR-ACC-004 — Melihat Detail Account
Sistem harus menampilkan informasi akun dan riwayat transaksi terkait.

### FR-ACC-005 — Menghitung Saldo Account
Sistem harus memperbarui saldo akun berdasarkan transaksi yang memengaruhi akun tersebut.

Rumus dasar:

`Saldo Akhir = Saldo Awal + Total Income - Total Expense + Transfer Masuk - Transfer Keluar`

Biaya transfer harus mengikuti aturan pencatatan biaya yang akan ditetapkan pada spesifikasi lanjutan.

**Prioritas:** Must Have.

## 3.4 Transaction Management

### FR-TRX-001 — Membuat Income
Pengguna dapat mencatat transaksi pemasukan secara manual.

### FR-TRX-002 — Membuat Expense
Pengguna dapat mencatat transaksi pengeluaran secara manual.

### FR-TRX-003 — Membuat Transfer
Pengguna dapat mencatat pemindahan saldo antar-akun.

Data transfer:
- Source Account.
- Destination Account.
- Amount.
- Transaction Date.
- Note.

### FR-TRX-004 — Mengubah Transaction
Pengguna dapat mengubah transaksi yang sudah tercatat.

### FR-TRX-005 — Menghapus Transaction
Pengguna dapat menghapus transaksi.

### FR-TRX-006 — Melihat Transaction Detail
Sistem harus menampilkan detail transaksi.

### FR-TRX-007 — Menampilkan Transaction History
Sistem harus menampilkan daftar transaksi berdasarkan urutan tanggal terbaru.

### FR-TRX-008 — Mencari Transaction
Pengguna dapat mencari transaksi berdasarkan informasi yang tersedia, seperti nama transaksi atau catatan.

### FR-TRX-009 — Filter Transaction
Pengguna dapat memfilter transaksi berdasarkan:
- Jenis transaksi.
- Akun.
- Kategori.
- Rentang tanggal.

### FR-TRX-010 — Sumber Transaksi
Sistem harus membedakan transaksi yang berasal dari:
- Manual.
- Notification.

### FR-TRX-011 — Mencegah Transfer Ganda
Sistem harus memastikan transfer direpresentasikan sebagai satu aktivitas logis yang memengaruhi dua akun, bukan sebagai pemasukan dan pengeluaran biasa.

**Prioritas:** Must Have.

## 3.5 Category Management

### FR-CAT-001 — Membuat Category
Pengguna dapat membuat kategori pemasukan atau pengeluaran.

### FR-CAT-002 — Mengubah Category
Pengguna dapat mengubah nama dan informasi kategori.

### FR-CAT-003 — Menghapus Category
Pengguna dapat menghapus kategori sesuai aturan keterkaitan data.

### FR-CAT-004 — Mengelompokkan Transaction
Setiap transaksi pemasukan atau pengeluaran dapat dikaitkan dengan kategori.

### FR-CAT-005 — Kategori Default
Sistem menyediakan kategori bawaan untuk membantu pengguna memulai pencatatan.

**Prioritas:** Must Have.

## 3.6 Automatic Transaction Tracking

### FR-AUTO-001 — Meminta Notification Access
Sistem harus memberikan informasi dan mengarahkan pengguna untuk mengaktifkan Notification Access melalui pengaturan Android.

### FR-AUTO-002 — Menerima Notification
Sistem harus menerima notifikasi dari aplikasi yang didukung setelah izin diberikan.

### FR-AUTO-003 — Parsing Notification
Rust Core harus memproses informasi notifikasi untuk mengidentifikasi transaksi.

### FR-AUTO-004 — Validasi Transaction
Sistem harus memeriksa kelengkapan data transaksi sebelum menyimpannya.

Informasi yang diharapkan:
- Nominal.
- Jenis transaksi.
- Informasi akun atau penyedia jika tersedia.
- Tanggal transaksi jika tersedia.
- Identitas sumber notifikasi.

### FR-AUTO-005 — Duplicate Detection
Sistem harus memeriksa kemungkinan transaksi duplikat sebelum menyimpan transaksi hasil parsing.

### FR-AUTO-006 — Menyimpan Transaksi Valid
Transaksi yang berhasil diparsing, memenuhi validasi, dan lolos pemeriksaan duplikasi harus disimpan otomatis.

### FR-AUTO-007 — Review Transaction
Transaksi dengan informasi tidak lengkap, tidak didukung, atau tingkat kepastian parsing yang belum memenuhi batas harus dimasukkan ke daftar review.

### FR-AUTO-008 — Mengelola Review Transaction
Pengguna dapat meninjau, melengkapi, atau mengabaikan transaksi yang masuk daftar review.

### FR-AUTO-009 — Mengatur Notification Access
Pengguna dapat melihat status izin dan diarahkan ke pengaturan Android untuk mengubahnya.

### FR-AUTO-010 — Menghindari Notifikasi Sensitif
Sistem tidak boleh memperlakukan notifikasi OTP, autentikasi, atau informasi keamanan sebagai transaksi keuangan.

**Prioritas:** Must Have untuk alur deteksi transaksi yang didukung. Cakupan aplikasi bank dan e-wallet masih TBD.

## 3.7 Pocket Management

### FR-PKT-001 — Membuat Pocket
Pengguna dapat membuat Pocket berdasarkan kebutuhan tertentu.

### FR-PKT-002 — Mengubah Pocket
Pengguna dapat mengubah nama, deskripsi, dan informasi Pocket.

### FR-PKT-003 — Mengarsipkan Pocket
Pengguna dapat mengarsipkan Pocket yang tidak lagi digunakan.

### FR-PKT-004 — Mengalokasikan Dana
Pengguna dapat mengalokasikan sejumlah dana ke Pocket.

### FR-PKT-005 — Memindahkan Dana Antar-Pocket
Pengguna dapat memindahkan alokasi dana dari satu Pocket ke Pocket lain.

### FR-PKT-006 — Melihat Riwayat Pocket
Sistem harus menampilkan riwayat perubahan alokasi dana.

### FR-PKT-007 — Menghitung Saldo Pocket
Sistem harus menghitung jumlah alokasi dana berdasarkan aktivitas Pocket.

**Aturan penting:** Pocket merupakan alokasi dari uang yang sudah dimiliki. Nilainya tidak boleh ditambahkan kembali ke total aset pengguna.

**Prioritas:** Must Have.

## 3.8 Budget Management

### FR-BUD-001 — Membuat Budget
Pengguna dapat membuat anggaran berdasarkan kategori dan periode.

### FR-BUD-002 — Mengubah Budget
Pengguna dapat mengubah nominal, kategori, dan periode anggaran.

### FR-BUD-003 — Menghapus Budget
Pengguna dapat menghapus anggaran.

### FR-BUD-004 — Menghitung Pengeluaran Budget
Sistem harus menghitung total pengeluaran yang sesuai dengan kategori dan periode anggaran.

### FR-BUD-005 — Menghitung Sisa Budget
Sistem harus menampilkan sisa anggaran.

Rumus:

`Remaining Budget = Budget Amount - Total Eligible Expenses`

### FR-BUD-006 — Menampilkan Progress Budget
Sistem harus menampilkan persentase penggunaan anggaran.

`Budget Usage = (Total Eligible Expenses / Budget Amount) × 100%`

### FR-BUD-007 — Peringatan Budget
Sistem harus memberikan indikator ketika penggunaan anggaran mendekati atau melewati batas.

### FR-BUD-008 — Mencatat Pengeluaran Melebihi Budget
Sistem tetap harus mengizinkan pencatatan pengeluaran meskipun nominalnya melebihi anggaran.

**Aturan penting:**
- Income tidak mengurangi budget.
- Transfer internal tidak mengurangi budget.
- Hanya Expense yang memenuhi kategori dan periode yang diperhitungkan.
- Pengeluaran melebihi budget tetap dapat disimpan.

**Prioritas:** Must Have.

## 3.9 Financial Goals

### FR-GOL-001 — Membuat Goal
Pengguna dapat membuat target keuangan.

Data:
- Goal ID.
- Nama target.
- Target nominal.
- Deadline.
- Deskripsi.
- Progress.
- Status.
- Optional Pocket ID.

### FR-GOL-002 — Mengubah Goal
Pengguna dapat mengubah informasi target keuangan.

### FR-GOL-003 — Menghapus Goal
Pengguna dapat menghapus target keuangan.

### FR-GOL-004 — Menampilkan Progress
Sistem harus menampilkan perkembangan pencapaian target.

### FR-GOL-005 — Menghubungkan Goal dengan Pocket
Pengguna dapat menghubungkan Goal dengan Pocket.

### FR-GOL-006 — Goal Tanpa Pocket
Sistem harus memungkinkan Goal dibuat tanpa harus memiliki Pocket.

### FR-GOL-007 — Notifikasi Pencapaian
Sistem dapat memberikan notifikasi ketika target tercapai.

**Aturan penting:** Kontribusi terhadap Goal yang sudah terhubung dengan Pocket tidak boleh dihitung dua kali sebagai aset atau alokasi tambahan.

**Prioritas:** Must Have.

## 3.10 Reports and Analytics

### FR-RPT-001 — Laporan Income
Sistem harus menampilkan ringkasan pemasukan.

### FR-RPT-002 — Laporan Expense
Sistem harus menampilkan ringkasan pengeluaran.

### FR-RPT-003 — Cashflow
Sistem harus menampilkan perbandingan pemasukan dan pengeluaran.

### FR-RPT-004 — Expense by Category
Sistem harus menampilkan distribusi pengeluaran berdasarkan kategori.

### FR-RPT-005 — Historical Summary
Sistem harus menampilkan ringkasan keuangan berdasarkan periode.

### FR-RPT-006 — Perbandingan Periode
Sistem dapat membandingkan kondisi keuangan antarperiode.

**Aturan penting:** Transfer internal tidak boleh dianggap sebagai pemasukan atau pengeluaran dalam laporan keuangan.

**Prioritas:** Must Have untuk laporan dasar.

## 3.11 Security and Settings

### FR-SEC-001 — Hide Balance
Pengguna dapat menyembunyikan nominal saldo.

### FR-SEC-002 — PIN Protection
Sistem dapat menyediakan perlindungan akses menggunakan PIN.

### FR-SEC-003 — Biometric Authentication
Sistem dapat menggunakan autentikasi biometrik perangkat yang didukung.

### FR-SEC-004 — Permission Management
Sistem harus menyediakan informasi izin aplikasi yang relevan.

### FR-SEC-005 — Local Storage Information
Sistem harus memberikan informasi bahwa data utama disimpan secara lokal.

### FR-SEC-006 — Application Preferences
Pengguna dapat mengatur preferensi aplikasi.

**Prioritas:** Must Have untuk pengaturan dasar dan perlindungan akses yang ditetapkan pada MVP.

## 3.12 Cloud Synchronization

### FR-SYNC-001 — Cloud Sync Optional
Cloud Sync harus bersifat opsional dan tidak wajib digunakan.

### FR-SYNC-002 — Mengaktifkan Cloud Sync
Pengguna dapat mengaktifkan sinkronisasi melalui pengaturan aplikasi.

### FR-SYNC-003 — Sinkronisasi Data
Sistem harus dapat mengirim perubahan data lokal ke backend.

### FR-SYNC-004 — Menerima Data Cloud
Sistem harus dapat menerima perubahan data dari backend.

### FR-SYNC-005 — Retry Synchronization
Sistem harus dapat mencoba kembali proses sinkronisasi yang gagal.

### FR-SYNC-006 — Sync Status
Sistem harus menyimpan status sinkronisasi setiap data yang relevan.

Status yang diusulkan:
- LOCAL_ONLY.
- PENDING_SYNC.
- SYNCED.
- SYNC_FAILED.
- PENDING_DELETE.

### FR-SYNC-007 — Conflict Handling
Sistem harus menyediakan mekanisme penanganan konflik ketika data lokal dan cloud berubah secara bersamaan.

Detail strategi konflik masih TBD.

**Prioritas:** Post-MVP.

---

# 4. Aturan Bisnis

Bagian ini menjelaskan aturan yang wajib dipatuhi oleh sistem agar perhitungan keuangan konsisten.

## 4.1 Aturan Account

**BR-ACC-001:** Setiap akun memiliki identitas unik.

**BR-ACC-002:** Saldo akun dihitung berdasarkan saldo awal dan aktivitas transaksi yang memengaruhinya.

**BR-ACC-003:** Akun yang diarsipkan tidak ditampilkan sebagai akun aktif dalam ringkasan utama.

**BR-ACC-004:** Pengarsipan akun tidak boleh menghapus riwayat transaksi.

## 4.2 Aturan Transaction

**BR-TRX-001:** Setiap transaksi memiliki jenis transaksi yang jelas: Income, Expense, atau Transfer.

**BR-TRX-002:** Income menambah saldo akun.

**BR-TRX-003:** Expense mengurangi saldo akun.

**BR-TRX-004:** Transfer mengurangi saldo akun sumber dan menambah saldo akun tujuan.

**BR-TRX-005:** Transfer tidak dihitung sebagai Income maupun Expense.

**BR-TRX-006:** Perubahan atau penghapusan transaksi harus memperbarui perhitungan saldo terkait.

**BR-TRX-007:** Transaksi harus memiliki tanggal transaksi dan nominal yang valid.

## 4.3 Aturan Pocket

**BR-PKT-001:** Pocket bukan akun keuangan baru.

**BR-PKT-002:** Pocket merepresentasikan alokasi dari aset yang sudah dimiliki.

**BR-PKT-003:** Perubahan alokasi antar-Pocket tidak mengubah total aset.

**BR-PKT-004:** Total alokasi Pocket tidak boleh menyebabkan sistem menghitung aset yang sama lebih dari satu kali.

## 4.4 Aturan Budget

**BR-BUD-001:** Budget merupakan batas pengeluaran, bukan saldo atau aset.

**BR-BUD-002:** Pengeluaran dihitung berdasarkan kategori dan periode yang sesuai.

**BR-BUD-003:** Pengeluaran yang melebihi budget tetap dapat disimpan.

**BR-BUD-004:** Perubahan transaksi harus memperbarui perhitungan budget terkait.

## 4.5 Aturan Financial Goals

**BR-GOL-001:** Goal dapat dibuat tanpa Pocket.

**BR-GOL-002:** Goal dapat dihubungkan dengan Pocket.

**BR-GOL-003:** Kontribusi Goal tidak boleh menggandakan nilai aset.

**BR-GOL-004:** Progress Goal harus diperbarui ketika kontribusi atau nilai pencapaian berubah.

## 4.6 Aturan Notification Tracking

**BR-NOT-001:** Sistem hanya memproses notifikasi dari sumber yang didukung.

**BR-NOT-002:** Sistem harus melakukan validasi sebelum menyimpan transaksi otomatis.

**BR-NOT-003:** Transaksi yang tidak memenuhi validasi tidak boleh langsung disimpan sebagai transaksi final.

**BR-NOT-004:** Sistem harus melakukan pemeriksaan duplikasi.

**BR-NOT-005:** Transaksi yang berasal dari notifikasi harus memiliki penanda sumber otomatis.

**BR-NOT-006:** Data notifikasi tidak boleh dianggap sebagai bukti verifikasi langsung dari bank.

---

# 5. Use Case

## 5.1 Daftar Use Case

| Use Case ID | Use Case | Aktor |
|---|---|---|
| UC-001 | Menyelesaikan Onboarding | User |
| UC-002 | Melihat Dashboard | User |
| UC-003 | Mengelola Account | User |
| UC-004 | Mencatat Income | User |
| UC-005 | Mencatat Expense | User |
| UC-006 | Mencatat Transfer | User |
| UC-007 | Melihat Riwayat Transaksi | User |
| UC-008 | Mengelola Category | User |
| UC-009 | Mengaktifkan Notification Access | User |
| UC-010 | Meninjau Transaksi Otomatis | User |
| UC-011 | Mengelola Pocket | User |
| UC-012 | Mengelola Budget | User |
| UC-013 | Mengelola Financial Goals | User |
| UC-014 | Melihat Reports | User |
| UC-015 | Mengatur Security | User |
| UC-016 | Mengaktifkan Cloud Sync | User |

## 5.2 Detail Use Case

### UC-004 — Mencatat Income

**Aktor:** User  
**Tujuan:** Menambahkan transaksi pemasukan ke dalam sistem.

**Precondition:**
- Aplikasi telah dibuka.
- Pengguna memiliki minimal satu akun aktif.

**Main Flow:**
1. Pengguna membuka halaman Transactions.
2. Pengguna memilih jenis Income.
3. Sistem menampilkan formulir transaksi.
4. Pengguna memasukkan nominal.
5. Pengguna memilih akun.
6. Pengguna memilih kategori.
7. Pengguna memasukkan tanggal dan catatan jika diperlukan.
8. Pengguna menekan tombol Simpan.
9. Sistem memvalidasi data.
10. Sistem menyimpan transaksi.
11. Sistem memperbarui saldo akun.
12. Sistem menampilkan konfirmasi keberhasilan.

**Alternative Flow:**
- Jika nominal tidak valid, sistem menampilkan pesan validasi.
- Jika akun belum tersedia, sistem mengarahkan pengguna untuk membuat akun.
- Jika penyimpanan gagal, sistem menampilkan pesan kesalahan.

**Postcondition:**
- Transaksi tersimpan.
- Saldo akun diperbarui.
- Dashboard dan laporan menggunakan data terbaru.

### UC-006 — Mencatat Transfer

**Aktor:** User  
**Tujuan:** Memindahkan dana antar-akun.

**Precondition:**
- Minimal tersedia dua akun aktif.

**Main Flow:**
1. Pengguna memilih jenis Transfer.
2. Pengguna memilih akun sumber.
3. Pengguna memilih akun tujuan.
4. Pengguna memasukkan nominal.
5. Pengguna memasukkan tanggal dan catatan jika diperlukan.
6. Pengguna menekan Simpan.
7. Sistem memvalidasi data.
8. Sistem mengurangi saldo akun sumber.
9. Sistem menambah saldo akun tujuan.
10. Sistem menyimpan aktivitas transfer.
11. Sistem menampilkan konfirmasi.

**Alternative Flow:**
- Jika akun sumber dan tujuan sama, sistem menolak transaksi.
- Jika nominal tidak valid, sistem menampilkan pesan kesalahan.
- Jika akun sumber tidak memiliki saldo yang mencukupi, kebijakan transaksi harus mengikuti aturan saldo negatif yang masih TBD.

**Postcondition:**
- Saldo kedua akun diperbarui.
- Total aset tidak berubah akibat transfer internal.
- Transfer tidak masuk laporan Income atau Expense.

### UC-009 — Mengaktifkan Notification Access

**Aktor:** User, Android OS  
**Tujuan:** Memberikan izin kepada CAWIS untuk menerima notifikasi yang diperlukan.

**Main Flow:**
1. Pengguna membuka pengaturan Automatic Tracking.
2. Sistem menjelaskan fungsi Notification Access.
3. Pengguna memilih Aktifkan.
4. Sistem mengarahkan pengguna ke pengaturan Android.
5. Pengguna memberikan izin.
6. Sistem memeriksa status izin.
7. Sistem menampilkan status aktif.

**Alternative Flow:**
- Pengguna menolak izin.
- Pengguna keluar dari pengaturan tanpa memberikan izin.
- Sistem tidak dapat memverifikasi status izin.

**Postcondition:**
- Status izin diperbarui.
- Automatic Tracking dapat bekerja apabila izin aktif dan sumber notifikasi didukung.

### UC-010 — Meninjau Transaksi Otomatis

**Aktor:** User  
**Tujuan:** Memeriksa transaksi yang tidak berhasil diproses secara otomatis.

**Main Flow:**
1. Sistem menerima notifikasi.
2. Sistem mencoba melakukan parsing.
3. Sistem menemukan informasi yang belum lengkap atau belum cukup pasti.
4. Sistem memasukkan data ke daftar review.
5. Pengguna membuka daftar review.
6. Pengguna memilih transaksi.
7. Sistem menampilkan informasi yang berhasil dikenali.
8. Pengguna melengkapi atau mengoreksi data.
9. Pengguna menyimpan transaksi.
10. Sistem memvalidasi dan menyimpan transaksi.

**Alternative Flow:**
- Pengguna mengabaikan transaksi.
- Pengguna menghapus item review.
- Data tidak memenuhi validasi sehingga tidak dapat disimpan.

**Postcondition:**
- Transaksi valid tersimpan atau item review diabaikan.

---

# 6. Kebutuhan Data

## 6.1 Entitas Utama

Sistem setidaknya memiliki entitas berikut:

| Entitas | Fungsi |
|---|---|
| Account | Menyimpan informasi akun keuangan. |
| Transaction | Menyimpan aktivitas keuangan. |
| Category | Menyimpan kategori transaksi. |
| Pocket | Menyimpan informasi alokasi dana. |
| Pocket Transaction | Menyimpan riwayat perubahan alokasi Pocket. |
| Budget | Menyimpan anggaran pengguna. |
| Financial Goal | Menyimpan target keuangan. |
| Goal Contribution | Menyimpan kontribusi terhadap Goal. |
| Notification Review | Menyimpan transaksi yang membutuhkan pemeriksaan. |
| Sync Metadata | Menyimpan status sinkronisasi data. |
| App Settings | Menyimpan preferensi aplikasi. |

## 6.2 Data Transaction

Struktur konseptual:

| Field | Tipe Data | Keterangan |
|---|---|---|
| id | UUID | Identitas transaksi. |
| account_id | UUID | Akun terkait. |
| category_id | UUID | Kategori transaksi. |
| type | ENUM | INCOME, EXPENSE, TRANSFER. |
| amount | DECIMAL/INTEGER | Nominal transaksi. |
| transaction_date | DATETIME | Tanggal transaksi. |
| description | TEXT | Catatan transaksi. |
| source | ENUM | MANUAL, NOTIFICATION. |
| created_at | DATETIME | Waktu pembuatan. |
| updated_at | DATETIME | Waktu perubahan. |
| deleted_at | DATETIME NULL | Penanda penghapusan jika menggunakan soft delete. |

Untuk transfer, sistem perlu menyimpan referensi akun tujuan dan hubungan antarrepresentasi transaksi transfer. Struktur finalnya ditetapkan pada SDD dan desain database.

## 6.3 Data Account

| Field | Tipe Data | Keterangan |
|---|---|---|
| id | UUID | Identitas akun. |
| name | VARCHAR | Nama akun. |
| account_type | ENUM | Jenis akun. |
| provider | VARCHAR | Bank atau penyedia e-wallet. |
| initial_balance | INTEGER | Saldo awal. |
| current_balance | INTEGER | Saldo saat ini atau nilai hasil perhitungan. |
| is_archived | BOOLEAN | Status arsip. |
| created_at | DATETIME | Waktu pembuatan. |
| updated_at | DATETIME | Waktu perubahan. |

Strategi penyimpanan saldo—disimpan sebagai nilai turunan atau dihitung dari ledger transaksi—harus diputuskan pada desain teknis. Konsistensi saldo harus tetap terjaga.

## 6.4 Ketentuan Penyimpanan Nominal

Untuk menghindari kesalahan presisi angka desimal, nominal uang sebaiknya disimpan sebagai bilangan bulat dalam satuan mata uang terkecil yang digunakan. Untuk Rupiah, nilai disimpan sebagai integer Rupiah.

---

# 7. Kebutuhan Nonfungsional

## 7.1 Performance

| ID | Requirement |
|---|---|
| NFR-PER-001 | Aplikasi harus dapat membuka halaman utama tanpa menunggu proses cloud. |
| NFR-PER-002 | Operasi pencatatan transaksi lokal harus berjalan secara responsif. |
| NFR-PER-003 | Perhitungan saldo harus menghasilkan nilai yang konsisten. |
| NFR-PER-004 | Daftar transaksi harus mendukung pagination atau mekanisme pemuatan bertahap jika jumlah data besar. |
| NFR-PER-005 | Proses parsing notifikasi tidak boleh menyebabkan UI utama terhambat. |

Target waktu respons numerik akan ditentukan melalui pengujian performa.

## 7.2 Security

| ID | Requirement |
|---|---|
| NFR-SEC-001 | PIN tidak boleh disimpan dalam bentuk plaintext. |
| NFR-SEC-002 | Informasi sensitif harus disimpan menggunakan mekanisme penyimpanan aman Android. |
| NFR-SEC-003 | Sistem tidak boleh meminta PIN ATM, CVV, atau password bank. |
| NFR-SEC-004 | Komunikasi dengan Cloud API harus menggunakan HTTPS. |
| NFR-SEC-005 | Kredensial database cloud tidak boleh ditanamkan pada aplikasi mobile. |
| NFR-SEC-006 | Data notifikasi tidak boleh disimpan lebih lama dari yang diperlukan. |
| NFR-SEC-007 | Pengguna harus memiliki kendali atas izin Notification Access dan Cloud Sync. |

Enkripsi database lokal dapat dipertimbangkan melalui SQLCipher apabila kebutuhan keamanan dan kompleksitas implementasinya mendukung.

## 7.3 Reliability

| ID | Requirement |
|---|---|
| NFR-REL-001 | Data lokal harus tetap tersedia ketika perangkat tidak memiliki koneksi internet. |
| NFR-REL-002 | Kegagalan Cloud Sync tidak boleh menghilangkan data lokal. |
| NFR-REL-003 | Proses penyimpanan transaksi harus menjaga konsistensi database. |
| NFR-REL-004 | Sistem harus mencegah pencatatan transaksi otomatis secara duplikat. |
| NFR-REL-005 | Perubahan transaksi harus memperbarui seluruh perhitungan yang berkaitan. |

## 7.4 Usability

| ID | Requirement |
|---|---|
| NFR-USA-001 | Antarmuka harus mudah dipahami pengguna baru. |
| NFR-USA-002 | Formulir transaksi harus memiliki alur input yang sederhana. |
| NFR-USA-003 | Pesan kesalahan harus menjelaskan masalah dan tindakan yang dapat dilakukan. |
| NFR-USA-004 | Dashboard harus menampilkan informasi keuangan utama secara terstruktur. |
| NFR-USA-005 | Aplikasi harus mendukung berbagai ukuran layar Android yang ditargetkan. |

## 7.5 Maintainability

| ID | Requirement |
|---|---|
| NFR-MAI-001 | Kode harus dipisahkan berdasarkan tanggung jawab dan layer arsitektur. |
| NFR-MAI-002 | Business logic tidak boleh bergantung langsung pada komponen UI Flutter. |
| NFR-MAI-003 | Parser notifikasi harus dirancang modular berdasarkan sumber notifikasi. |
| NFR-MAI-004 | Database harus memiliki mekanisme versioning dan migration. |
| NFR-MAI-005 | Fungsi perhitungan keuangan harus dapat diuji secara terpisah. |

## 7.6 Compatibility

| ID | Requirement |
|---|---|
| NFR-COM-001 | Aplikasi harus berjalan pada versi Android yang ditetapkan sebagai minimum support. |
| NFR-COM-002 | Integrasi Notification Listener harus mengikuti mekanisme izin Android. |
| NFR-COM-003 | Fitur biometrik hanya tersedia jika perangkat mendukungnya. |
| NFR-COM-004 | Aplikasi harus menangani kondisi ketika izin notifikasi dicabut pengguna. |

---

# 8. Validasi dan Penanganan Kesalahan

## 8.1 Validasi Transaction

| Kondisi | Hasil yang Diharapkan |
|---|---|
| Nominal kosong | Transaksi tidak dapat disimpan. |
| Nominal nol | Transaksi ditolak. |
| Nominal negatif | Transaksi ditolak. |
| Akun belum dipilih | Transaksi tidak dapat disimpan. |
| Kategori tidak sesuai jenis transaksi | Sistem menolak kategori tersebut. |
| Tanggal tidak valid | Sistem menampilkan pesan kesalahan. |
| Akun sumber dan tujuan transfer sama | Transfer ditolak. |
| Data transfer tidak lengkap | Transfer tidak dapat disimpan. |

## 8.2 Validasi Budget

| Kondisi | Hasil yang Diharapkan |
|---|---|
| Nominal budget nol | Budget ditolak. |
| Nominal budget negatif | Budget ditolak. |
| Kategori tidak dipilih | Budget tidak dapat disimpan. |
| Periode tidak valid | Budget tidak dapat disimpan. |
| Pengeluaran melewati budget | Transaksi tetap disimpan dan indikator budget diperbarui. |

## 8.3 Validasi Pocket

| Kondisi | Hasil yang Diharapkan |
|---|---|
| Nama Pocket kosong | Pocket tidak dapat dibuat. |
| Alokasi negatif | Sistem menolak alokasi. |
| Alokasi melebihi dana yang tersedia | Sistem menolak atau meminta konfirmasi sesuai kebijakan alokasi yang ditetapkan. |
| Memindahkan dana ke Pocket yang sama | Sistem menolak operasi yang tidak memiliki perubahan. |

## 8.4 Penanganan Kesalahan Sistem

Sistem harus menangani kondisi berikut:
- Database gagal diakses.
- Penyimpanan transaksi gagal.
- Permission Notification Access tidak aktif.
- Notifikasi tidak dapat diparsing.
- Data notifikasi tidak lengkap.
- Terjadi transaksi duplikat.
- Cloud API tidak dapat diakses.
- Sinkronisasi gagal.
- Perangkat kehabisan ruang penyimpanan.

Pesan kesalahan harus informatif tanpa menampilkan informasi teknis sensitif kepada pengguna.

---

# 9. Kebutuhan Antarmuka

## 9.1 Struktur Navigasi

CAWIS menggunakan lima menu navigasi utama:

| Menu | Fungsi |
|---|---|
| Home | Dashboard dan ringkasan keuangan. |
| Transactions | Riwayat dan pengelolaan transaksi. |
| Pockets | Pengelolaan alokasi dana. |
| Goals | Pengelolaan target keuangan. |
| Profile | Pengaturan akun, keamanan, budget, dan preferensi aplikasi. |

Budget dapat diakses melalui Dashboard atau Profile dan memiliki halaman pengelolaan tersendiri.

## 9.2 Design System

| Komponen | Spesifikasi |
|---|---|
| Primary Color | #351044 |
| Secondary Color | #FF6548 |
| Accent Color | #D5F65A |
| Background | #FFF9F5 |
| Surface | #FFFFFF |
| Primary Text | #24132B |
| Secondary Text | #817987 |
| Border | #EAE4EB |
| Income | #269B65 |
| Expense | #DC5555 |
| Heading Font | Sora |
| Body Font | DM Sans |

Gaya antarmuka:
- Modern Flat & Minimalist.
- Tidak menggunakan shadow berlebihan.
- Mengutamakan whitespace.
- Menggunakan border tipis.
- Radius komponen konsisten.
- Responsif terhadap ukuran layar.

---

# 10. Kriteria Penerimaan Sistem

Sistem dapat dinyatakan memenuhi kebutuhan MVP apabila kriteria berikut terpenuhi.

| ID | Kriteria Penerimaan |
|---|---|
| AC-001 | Pengguna dapat menyelesaikan onboarding. |
| AC-002 | Pengguna dapat membuat dan mengelola akun keuangan. |
| AC-003 | Pengguna dapat mencatat pemasukan dan saldo akun bertambah sesuai nominal. |
| AC-004 | Pengguna dapat mencatat pengeluaran dan saldo akun berkurang sesuai nominal. |
| AC-005 | Pengguna dapat melakukan transfer antar-akun tanpa mengubah total aset. |
| AC-006 | Pengguna dapat melihat dan memfilter riwayat transaksi. |
| AC-007 | Pengguna dapat membuat dan mengelola kategori transaksi. |
| AC-008 | Sistem dapat menerima notifikasi ketika izin Android tersedia. |
| AC-009 | Sistem dapat menyimpan transaksi otomatis yang berhasil diparsing dan divalidasi. |
| AC-010 | Sistem dapat mendeteksi transaksi yang berpotensi duplikat. |
| AC-011 | Transaksi yang tidak memenuhi validasi masuk ke daftar review. |
| AC-012 | Pengguna dapat membuat dan mengelola Pocket. |
| AC-013 | Perubahan alokasi Pocket tidak mengubah total aset. |
| AC-014 | Pengguna dapat membuat dan mengelola Budget. |
| AC-015 | Pengeluaran yang melewati Budget tetap dapat dicatat. |
| AC-016 | Pengguna dapat membuat dan memantau Financial Goals. |
| AC-017 | Goal dapat dibuat tanpa harus terhubung dengan Pocket. |
| AC-018 | Goal yang terhubung dengan Pocket tidak menyebabkan penghitungan aset ganda. |
| AC-019 | Sistem dapat menampilkan laporan pemasukan dan pengeluaran. |
| AC-020 | Transfer internal tidak dihitung sebagai pemasukan atau pengeluaran. |
| AC-021 | Pengguna dapat menyembunyikan saldo. |
| AC-022 | Fitur inti tetap dapat digunakan tanpa koneksi internet. |
| AC-023 | Kegagalan sinkronisasi cloud tidak menghilangkan data lokal. |

---

# 11. Batasan Sistem

## 11.1 Batasan MVP

CAWIS MVP tidak mencakup:
- Transfer uang secara langsung.
- Pembayaran melalui aplikasi.
- Integrasi langsung dengan sistem internal bank.
- Verifikasi saldo langsung dari bank.
- Fitur investasi.
- Fitur pinjaman.
- Multi-currency.
- Advanced analytics.
- Export CSV/PDF.
- Recurring transactions.
- Android home screen widgets.
- Cloud Sync sebagai fitur wajib.

## 11.2 Batasan Automatic Tracking

Automatic Tracking bergantung pada:
- Izin Notification Access.
- Ketersediaan notifikasi dari aplikasi sumber.
- Format notifikasi yang dapat dikenali.
- Ketersediaan informasi transaksi.
- Perubahan format notifikasi dari penyedia layanan.

Karena itu, sistem tidak dapat menjamin seluruh transaksi dari semua bank dan e-wallet terdeteksi secara otomatis.

---

# 12. Traceability Matrix

Traceability Matrix menghubungkan kebutuhan produk dengan requirement teknis dan pengujian.

| PRD Feature | SRS Requirement | Test Case Area |
|---|---|---|
| Onboarding | FR-ONB | Onboarding Flow |
| Dashboard | FR-DASH | Dashboard Display |
| Account | FR-ACC | Account Management |
| Transaction | FR-TRX | Transaction CRUD |
| Category | FR-CAT | Category Management |
| Automatic Tracking | FR-AUTO | Notification Parsing |
| Pocket | FR-PKT | Pocket Allocation |
| Budget | FR-BUD | Budget Calculation |
| Financial Goals | FR-GOL | Goal Progress |
| Reports | FR-RPT | Financial Reports |
| Security | FR-SEC | Authentication & Settings |
| Cloud Sync | FR-SYNC | Synchronization |

---

# 13. Open Issues dan Keputusan yang Belum Ditetapkan

Bagian ini sengaja dipertahankan agar keputusan teknis tidak dibuat berdasarkan asumsi.

| ID | Topik | Hal yang Perlu Diputuskan | Status |
|---|---|---|---|
| TBD-001 | Minimum Android | Versi minimum Android yang didukung. | Open |
| TBD-002 | Supported Apps | Daftar bank dan e-wallet yang didukung. | Open |
| TBD-003 | Notification Parser | Strategi parser per aplikasi sumber. | Open |
| TBD-004 | Transfer Fee | Cara pencatatan biaya transfer. | Open |
| TBD-005 | Initial Balance | Aturan saldo awal dan penyesuaian saldo. | Open |
| TBD-006 | Negative Balance | Apakah akun boleh memiliki saldo negatif. | Open |
| TBD-007 | Pocket Funding | Aturan sumber dana dan penarikan dari Pocket. | Open |
| TBD-008 | Goal Contribution | Detail pencatatan kontribusi Goal dan Pocket. | Open |
| TBD-009 | Budget Period | Aturan periode dan kemungkinan budget yang tumpang tindih. | Open |
| TBD-010 | Unknown Notification | Penanganan notifikasi yang tidak dikenali. | Open |
| TBD-011 | Local Backup | Strategi backup dan restore database lokal. | Open |
| TBD-012 | Cloud Authentication | Metode autentikasi pengguna Cloud Sync. | Open |
| TBD-013 | Sync Conflict | Strategi penyelesaian konflik data. | Open |
| TBD-014 | Cloud Data Deletion | Kebijakan penghapusan data cloud. | Open |
| TBD-015 | Data Encryption | Keputusan penggunaan enkripsi database lokal. | Open |

---

# 14. Penutup

SRS CAWIS v1.0 menjadi dasar spesifikasi kebutuhan perangkat lunak untuk proses desain teknis, implementasi, dan pengujian.

Seluruh requirement yang telah ditentukan harus dapat ditelusuri ke implementasi dan test case.

Perubahan kebutuhan harus didokumentasikan melalui revisi versi SRS agar konsistensi antara PRD, SRS, SDD, dan implementasi tetap terjaga.

**Dokumen Status: Draft — Menunggu Finalisasi Open Issues.**