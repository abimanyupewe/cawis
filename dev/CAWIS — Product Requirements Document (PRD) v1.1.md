# CAWIS
## Product Requirements Document (PRD)

| Informasi | Detail |
|---|---|
| Product Name | CAWIS |
| Product Type | Personal Finance Tracker |
| Document | Product Requirements Document |
| Version | 1.1 |
| Status | Draft |
| Platform | Android |
| Framework | Flutter |
| Architecture | Local-First |
| Target Release | MVP |

---

# 1. Product Overview

## 1.1 Background

Pengelolaan keuangan pribadi membutuhkan pencatatan transaksi yang konsisten agar pengguna dapat memahami kondisi keuangannya.

Namun, pencatatan manual sering kali membutuhkan waktu dan kedisiplinan. Pengguna juga perlu berpindah-pindah aplikasi untuk memeriksa rekening, e-wallet, dan riwayat transaksi.

CAWIS dikembangkan sebagai aplikasi personal finance tracker yang membantu pengguna mengelola keuangan dalam satu tempat melalui pencatatan transaksi manual maupun otomatis.

CAWIS mengutamakan penyimpanan lokal sehingga pengguna dapat menggunakan fitur utama tanpa registrasi atau koneksi internet.

## 1.2 Product Vision

Menjadi aplikasi pengelolaan keuangan pribadi yang membantu pengguna memahami, mengatur, dan mengontrol kondisi keuangan dengan cara yang sederhana, praktis, dan aman.

## 1.3 Product Mission

1. Menyederhanakan proses pencatatan transaksi.
2. Mengotomatisasi pencatatan melalui notifikasi transaksi.
3. Memberikan informasi kondisi keuangan secara mudah dipahami.
4. Membantu pengguna mengatur alokasi uang.
5. Membantu pengguna mengontrol pengeluaran melalui budget.
6. Membantu pengguna mencapai target keuangan.
7. Memberikan fleksibilitas penyimpanan lokal dan cloud.

## 1.4 Product Value Proposition

CAWIS membantu pengguna mengelola keuangan tanpa harus mencatat semuanya secara manual.

Nilai utama produk:

- Automatic Transaction Tracking.
- Personal Financial Overview.
- Account Management.
- Pocket-Based Money Management.
- Budget Management.
- Financial Goals Tracking.
- Local-First Data Management.
- Optional Cloud Synchronization.

---

# 2. Product Goals & Objectives

## 2.1 Product Goals

| ID | Goal | Description |
|---|---|---|
| PG-001 | Simplify Tracking | Mempermudah pencatatan transaksi harian. |
| PG-002 | Automate Recording | Mengurangi pencatatan manual melalui deteksi notifikasi. |
| PG-003 | Financial Awareness | Membantu pengguna memahami pemasukan dan pengeluaran. |
| PG-004 | Money Organization | Membantu pengguna mengatur alokasi uang. |
| PG-005 | Expense Control | Membantu pengguna mengontrol pengeluaran melalui budget. |
| PG-006 | Goal Achievement | Membantu pengguna memantau target keuangan. |
| PG-007 | Data Ownership | Memberikan kontrol terhadap penyimpanan data. |

## 2.2 Success Metrics

| Metric | Measurement |
|---|---|
| Transaction Creation | Keberhasilan pembuatan transaksi. |
| Auto Detection Success | Persentase notifikasi yang berhasil dikenali. |
| Duplicate Prevention | Jumlah transaksi duplikat yang berhasil dicegah. |
| Data Accuracy | Konsistensi perhitungan saldo. |
| Budget Adoption | Penggunaan fitur budget. |
| Pocket Adoption | Penggunaan fitur pocket. |
| Goal Adoption | Penggunaan fitur financial goals. |
| Offline Availability | Fitur inti dapat digunakan tanpa internet. |

Target numerik ditentukan setelah pengujian internal dan UAT.

---

# 3. Target Users

## 3.1 Primary Users

Individu yang ingin mengelola keuangan pribadi melalui pencatatan transaksi dan pemantauan kondisi keuangan.

## 3.2 User Characteristics

- Menggunakan smartphone Android.
- Memiliki satu atau lebih rekening bank atau e-wallet.
- Melakukan transaksi keuangan secara rutin.
- Membutuhkan pencatatan pemasukan dan pengeluaran.
- Ingin mengetahui kondisi keuangan secara praktis.
- Membutuhkan pengaturan alokasi uang.
- Ingin mengontrol pengeluaran berdasarkan anggaran.
- Menginginkan kontrol terhadap data keuangan pribadi.

## 3.3 User Problems & Solutions

| Problem | CAWIS Solution |
|---|---|
| Pencatatan transaksi membutuhkan waktu. | Automatic Transaction Tracking. |
| Transaksi tersebar di berbagai aplikasi. | Centralized Transaction Management. |
| Sulit mengetahui total kondisi keuangan. | Financial Dashboard. |
| Kesulitan mengatur alokasi uang. | Pocket Management. |
| Pengeluaran sulit dikontrol. | Budget Management. |
| Sulit memantau target keuangan. | Financial Goals. |
| Khawatir data harus disimpan di cloud. | Local-First Storage. |

---

# 4. Product Scope

## 4.1 MVP Scope

MVP berfokus pada pengelolaan transaksi, rekening, alokasi uang, anggaran, dan target keuangan.

| Module | Features | Priority |
|---|---|---|
| Onboarding | Introduction dan pengenalan fitur | Must Have |
| Dashboard | Total balance | Must Have |
| Dashboard | Income & expense summary | Must Have |
| Dashboard | Financial overview chart | Must Have |
| Dashboard | My Pockets | Must Have |
| Dashboard | Recent Transactions | Must Have |
| Account | Account management | Must Have |
| Transaction | Manual transaction | Must Have |
| Transaction | Edit dan delete transaction | Must Have |
| Transaction | Transfer antar-rekening | Must Have |
| Transaction | Transaction history | Must Have |
| Category | Income dan expense categories | Must Have |
| Notification | Notification access | Must Have |
| Notification | Transaction parsing | Must Have |
| Notification | Duplicate detection | Must Have |
| Pocket | Create dan manage pockets | Must Have |
| Pocket | Money allocation | Must Have |
| Budget | Create dan manage budget | Must Have |
| Budget | Budget progress monitoring | Must Have |
| Goals | Create dan monitor financial goals | Must Have |
| Goals | Optional pocket association | Should Have |
| Reports | Financial summary | Must Have |
| Security | Hide balance | Must Have |
| Security | PIN dan biometrik | Should Have |
| Settings | Application preferences | Must Have |
| Storage | Local database | Must Have |

## 4.2 Post-MVP Scope

| Module | Features |
|---|---|
| Cloud Sync | Sinkronisasi antarperangkat |
| Backup | Cloud backup dan restore |
| Reports | Laporan keuangan lebih lengkap |
| Analytics | Analisis pola pengeluaran |
| Recurring Transactions | Transaksi berulang |
| Export | Ekspor laporan CSV atau PDF |
| Advanced Security | Database encryption |
| Multiple Currency | Dukungan berbagai mata uang |
| Android Widget | Ringkasan keuangan di home screen |

Cloud Sync dapat dikembangkan setelah fondasi data lokal dan mekanisme sinkronisasi siap.

## 4.3 Out of Scope

Hal-hal berikut tidak termasuk dalam cakupan awal CAWIS:

- Internet banking atau mobile banking.
- Transfer uang secara langsung.
- Pembayaran tagihan.
- Integrasi langsung dengan sistem internal bank.
- Pengelolaan investasi.
- Peminjaman uang.
- Penyimpanan PIN ATM, CVV, atau password bank.
- Verifikasi saldo secara langsung melalui bank.

---

# 5. Product Features & Requirements

## 5.1 Onboarding

### Description

Memperkenalkan CAWIS kepada pengguna sebelum masuk ke aplikasi.

### Features

- Lima slide onboarding.
- Ilustrasi menggunakan maskot CAWIS.
- Background bergantian Coral dan Dark Plum.
- Navigasi next dan skip.
- Tombol mulai pada slide terakhir.

### Onboarding Content

| Slide | Title | Description |
|---|---|---|
| 1 | Welcome to CAWIS | Kelola keuangan harianmu dengan lebih mudah dan teratur. |
| 2 | Automatic Tracking | Transaksi tercatat otomatis dari notifikasi bank dan e-wallet. |
| 3 | Financial Insights | Pantau pemasukan dan pengeluaran dalam satu tampilan. |
| 4 | Pockets & Goals | Atur alokasi uang dan capai target keuanganmu. |
| 5 | Your Data, Your Control | Data tersimpan secara lokal dengan pilihan sinkronisasi cloud. |

---

## 5.2 Home Dashboard

### Description

Menampilkan ringkasan kondisi keuangan pengguna.

### Sections

| Section | Description |
|---|---|
| Header | Sapaan, tanggal, profil, dan notifikasi. |
| Total Balance | Total saldo seluruh rekening. |
| Income & Expense | Ringkasan pemasukan dan pengeluaran. |
| Financial Overview | Grafik arus keuangan. |
| My Pockets | Ringkasan pocket pengguna. |
| Recent Transactions | Transaksi terbaru. |
| Financial Goals | Target aktif jika tersedia. |

### Business Rules

1. Total balance dihitung dari seluruh rekening aktif.
2. Saldo pocket tidak ditambahkan kembali ke total balance.
3. Transfer internal tidak dihitung sebagai pemasukan atau pengeluaran.
4. Periode income, expense, dan grafik harus konsisten.
5. Pengguna dapat menyembunyikan nominal saldo.
6. Data dashboard diperbarui setelah transaksi berhasil disimpan.

---

## 5.3 Account Management

### Description

Mengelola rekening bank dan e-wallet sebagai sumber dana pengguna.

### Features

- Tambah rekening.
- Edit rekening.
- Hapus atau arsipkan rekening.
- Menentukan saldo awal.
- Melihat saldo rekening.
- Melihat transaksi berdasarkan rekening.

### Account Attributes

- Account ID.
- Account Name.
- Account Type.
- Institution Name.
- Initial Balance.
- Current Balance.
- Currency.
- Created At.
- Updated At.

### Business Rules

1. Setiap transaksi pemasukan dan pengeluaran harus terhubung dengan rekening.
2. Saldo rekening dihitung berdasarkan saldo awal dan mutasi transaksi.
3. Penghapusan rekening harus mempertimbangkan transaksi yang sudah terhubung.
4. Rekening yang memiliki riwayat transaksi sebaiknya diarsipkan, bukan dihapus permanen.
5. Transfer harus memiliki rekening sumber dan rekening tujuan yang berbeda.

---

## 5.4 Transaction Management

### Description

Mengelola seluruh aktivitas keuangan pengguna.

### Transaction Types

- Income.
- Expense.
- Transfer.

### Transaction Sources

- Manual.
- Automatic Detection.

### Features

- Create transaction.
- Edit transaction.
- Delete transaction.
- Transaction history.
- Transaction detail.
- Search transaction.
- Filter transaction.
- Assign category.
- Assign account.
- Transaction source identification.

### Transaction Attributes

- Transaction ID.
- Account ID.
- Destination Account ID (untuk transfer).
- Category ID.
- Transaction Type.
- Amount.
- Description.
- Transaction Date.
- Source.
- Created At.
- Updated At.

### Business Rules

1. Nominal transaksi harus lebih besar dari nol.
2. Setiap transaksi harus memiliki jenis transaksi.
3. Setiap pemasukan dan pengeluaran harus terhubung dengan rekening.
4. Transfer memiliki rekening sumber dan rekening tujuan.
5. Transfer tidak dihitung sebagai pemasukan atau pengeluaran eksternal.
6. Transfer harus memperbarui saldo kedua rekening.
7. Transaksi otomatis dapat diperiksa dan dikoreksi pengguna.
8. Penghapusan transaksi harus memperbarui perhitungan saldo.
9. Nominal disimpan sebagai integer untuk mata uang Rupiah.

### Transfer Example

Pengguna memiliki:

| Account | Initial Balance |
|---|---:|
| Bank A | Rp5.000.000 |
| Bank B | Rp2.000.000 |

Pengguna memindahkan Rp1.000.000 dari Bank A ke Bank B.

| Account | Final Balance |
|---|---:|
| Bank A | Rp4.000.000 |
| Bank B | Rp3.000.000 |
| Total | Rp7.000.000 |

Total aset tidak berubah.

---

## 5.5 Automatic Transaction Tracking

### Description

Mendeteksi notifikasi transaksi dari aplikasi bank dan e-wallet Android yang didukung.

### Workflow

1. Pengguna memberikan Notification Access.
2. Android menerima notifikasi.
3. NotificationListenerService menerima event.
4. Data diteruskan ke Flutter.
5. Rust memproses dan mengidentifikasi informasi transaksi.
6. Sistem memvalidasi hasil parsing.
7. Sistem memeriksa kemungkinan duplikasi.
8. Transaksi yang valid langsung disimpan ke database lokal.
9. Dashboard diperbarui.

### Extracted Information

- Application Source.
- Transaction Type.
- Amount.
- Transaction Date.
- Merchant atau Description jika tersedia.
- Account Information jika tersedia.

### Business Rules

1. Sistem hanya memproses aplikasi yang didukung.
2. Format notifikasi yang tidak dikenal tidak boleh menghasilkan transaksi secara sembarangan.
3. Sistem harus mencegah duplikasi.
4. Pengguna dapat menonaktifkan Notification Access.
5. Informasi sensitif yang tidak diperlukan tidak boleh disimpan.
6. OTP dan notifikasi autentikasi tidak boleh diproses sebagai transaksi.
7. Hasil parsing bukan bukti verifikasi transaksi dari bank.
8. Transaksi yang tidak dapat dikenali harus masuk ke daftar yang perlu ditinjau.
9. Transaksi yang valid langsung disimpan tanpa konfirmasi manual.

---

## 5.6 Category Management

### Description

Mengelompokkan transaksi berdasarkan jenis kebutuhan.

### Default Expense Categories

- Food & Beverage.
- Transportation.
- Shopping.
- Bills.
- Entertainment.
- Health.
- Education.
- Others.

### Default Income Categories

- Salary.
- Business.
- Freelance.
- Gift.
- Others.

### Features

- Create category.
- Edit category.
- Delete category.
- Assign icon.
- Assign color.
- Category type.

### Business Rules

1. Kategori memiliki tipe Income atau Expense.
2. Transfer tidak menggunakan kategori pemasukan atau pengeluaran.
3. Kategori yang telah digunakan transaksi tidak boleh dihapus tanpa penanganan transaksi terkait.

---

## 5.7 Pocket Management

### Description

Mengatur alokasi uang berdasarkan kebutuhan atau tujuan.

Pocket merupakan bagian dari uang yang sudah dimiliki pengguna, bukan rekening atau aset tambahan.

### Example Pockets

- Daily Needs.
- Savings.
- Entertainment.
- Emergency Fund.

### Features

- Create pocket.
- Edit pocket.
- Delete atau archive pocket.
- Allocate money.
- Move allocation.
- View allocation history.

### Business Rules

1. Pocket merupakan alokasi dana.
2. Total alokasi tidak boleh melebihi dana yang tersedia.
3. Pemindahan dana antar-pocket tidak mengubah total aset.
4. Setiap perubahan alokasi harus memiliki riwayat.
5. Penghapusan pocket harus menangani saldo alokasi yang masih tersedia.
6. Alokasi pocket tidak boleh menyebabkan saldo rekening bertambah atau berkurang secara fiktif.

---

## 5.8 Budget Management

### Description

Membantu pengguna mengontrol pengeluaran berdasarkan batas anggaran yang telah ditentukan.

Budget merupakan batas pengeluaran, bukan alokasi saldo.

### Features

- Create budget.
- Edit budget.
- Delete budget.
- Select expense category.
- Set budget amount.
- Set budget period.
- Monitor budget usage.
- Monitor remaining budget.
- Budget warning.

### Budget Period

- Weekly.
- Monthly.
- Yearly.

### Example

| Category | Budget | Used | Remaining |
|---|---:|---:|---:|
| Food | Rp1.000.000 | Rp650.000 | Rp350.000 |
| Transport | Rp500.000 | Rp300.000 | Rp200.000 |
| Entertainment | Rp300.000 | Rp250.000 | Rp50.000 |

### Business Rules

1. Budget hanya digunakan untuk mengontrol pengeluaran.
2. Budget harus memiliki kategori dan periode.
3. Pengeluaran yang sesuai kategori dan periode akan mengurangi sisa budget.
4. Pemasukan tidak mengurangi budget.
5. Transfer internal tidak dihitung sebagai pengeluaran budget.
6. Pengeluaran yang melebihi budget tetap dapat dicatat.
7. Sistem memberikan indikator ketika penggunaan budget mendekati atau melewati batas.
8. Penggunaan budget dihitung berdasarkan transaksi pengeluaran yang valid.

---

## 5.9 Financial Goals

### Description

Membantu pengguna menetapkan dan memantau target keuangan.

### Features

- Create goal.
- Edit goal.
- Delete goal.
- Set target amount.
- Set deadline.
- Monitor progress.
- Optional pocket association.
- Achievement notification.

### Example

Target: Membeli Laptop.

- Target: Rp10.000.000.
- Terkumpul: Rp4.500.000.
- Progress: 45%.

### Business Rules

1. Target nominal harus lebih besar dari nol.
2. Progress tidak boleh bernilai negatif.
3. Kontribusi harus tercatat.
4. Target yang tercapai memiliki status completed.
5. Goal dapat berdiri sendiri tanpa Pocket.
6. Goal dapat dihubungkan dengan Pocket secara opsional.
7. Kontribusi yang berasal dari Pocket tidak boleh dihitung dua kali.
8. Target keuangan tidak secara otomatis mengubah saldo rekening.

---

## 5.10 Reports & Analytics

### Description

Menyediakan informasi kondisi keuangan berdasarkan transaksi pengguna.

### Features

- Income summary.
- Expense summary.
- Cash flow overview.
- Expense by category.
- Financial comparison.
- Historical transaction summary.

### Business Rules

1. Laporan menggunakan data transaksi yang valid.
2. Transfer internal tidak dihitung sebagai income atau expense.
3. Periode laporan harus konsisten.
4. Data laporan harus mengikuti perubahan transaksi.

---

## 5.11 Security & Settings

### Features

- Hide balance.
- App PIN.
- Biometric authentication.
- Notification permission management.
- Application preferences.
- Local storage information.
- Cloud Sync settings ketika tersedia.

### Business Rules

1. PIN tidak boleh disimpan dalam bentuk plaintext.
2. Pengguna dapat menggunakan aplikasi tanpa Cloud Sync.
3. Pengguna dapat menonaktifkan Notification Access.
4. Pengaturan keamanan dapat dikelola melalui Profile.

---

# 6. Navigation Structure

CAWIS menggunakan lima menu utama pada Bottom Navigation.

| Menu | Responsibilities |
|---|---|
| Home | Ringkasan kondisi keuangan |
| Transactions | Seluruh aktivitas transaksi |
| Pockets | Pengelolaan alokasi uang |
| Goals | Target keuangan |
| Profile | Profil dan pengaturan aplikasi |

Budget dapat diakses melalui Home atau menu Profile/Settings dan memiliki halaman pengelolaan tersendiri.

---

# 7. User Journey

## 7.1 First-Time User

```text
Open CAWIS
    |
Onboarding
    |
Start Now
    |
Initial Setup
    |
Set Currency (IDR)
    |
Add First Account
    |
Optional Security Setup
    |
Dashboard
```

Notification Access diminta melalui penjelasan dan persetujuan pengguna.

Pengguna tetap dapat menggunakan aplikasi tanpa memberikan izin tersebut.

## 7.2 Manual Transaction

```text
Open Transactions
    |
Tap Add Transaction
    |
Select Income / Expense / Transfer
    |
Enter Amount
    |
Select Account
    |
Select Category (Income / Expense)
    |
Enter Description
    |
Save
    |
Update Balance and Dashboard
```

## 7.3 Automatic Transaction

```text
Bank / E-Wallet Notification
    |
Android Notification Listener
    |
Flutter
    |
Rust Parser
    |
Validation
    |
Duplicate Detection
    |
SQLite
    |
Dashboard Updated
```

## 7.4 Pocket Allocation

```text
Open Pockets
    |
Select Pocket
    |
Allocate Money
    |
Validate Available Funds
    |
Save Allocation
    |
Update Pocket Balance
```

## 7.5 Budget Management

```text
Open Budget
    |
Create Budget
    |
Select Category
    |
Set Amount
    |
Set Period
    |
Save
    |
Monitor Spending
```

## 7.6 Financial Goals

```text
Open Goals
    |
Create Goal
    |
Set Target Amount
    |
Set Deadline
    |
Optional: Link Pocket
    |
Save
    |
Monitor Progress
```

---

# 8. Non-Functional Requirements

| ID | Category | Requirement |
|---|---|---|
| NFR-001 | Performance | Operasi lokal harus responsif. |
| NFR-002 | Security | Data sensitif harus dilindungi. |
| NFR-003 | Privacy | Pemrosesan notifikasi dilakukan secara lokal. |
| NFR-004 | Reliability | Perhitungan keuangan harus konsisten. |
| NFR-005 | Availability | Fitur inti dapat digunakan offline. |
| NFR-006 | Maintainability | Struktur aplikasi harus modular. |
| NFR-007 | Scalability | Mendukung penambahan fitur. |
| NFR-008 | Compatibility | Mendukung versi Android yang ditentukan. |
| NFR-009 | Usability | Navigasi mudah dipahami. |
| NFR-010 | Data Integrity | Data tidak boleh mengalami inkonsistensi akibat operasi transaksi. |

---

# 9. Design Requirements

## 9.1 Design Direction

Modern Flat & Minimalist.

Prinsip desain:

- Tidak menggunakan extreme radius.
- Tidak menggunakan shadow.
- Menggunakan subtle border.
- Mengutamakan whitespace.
- Layout bersih dan terstruktur.
- Maskot digunakan sebagai identitas visual.

## 9.2 Color Palette

| Token | Hex |
|---|---|
| Dark Plum | #351044 |
| Soft Lavender | #F0E6F4 |
| Coral | #FF6548 |
| Lime Green | #D5F65A |
| Warm White | #FFF9F5 |
| White | #FFFFFF |
| Text Primary | #24132B |
| Text Secondary | #817987 |
| Border | #EAE4EB |
| Income | #269B65 |
| Expense | #DC5555 |

## 9.3 Typography

| Usage | Font | Weight |
|---|---|---|
| Heading | Sora | 600–700 |
| Financial Amount | Sora | 700 |
| Body | DM Sans | 400 |
| Label | DM Sans | 500 |
| Button | DM Sans | 700 |

## 9.4 Component Radius

| Component | Radius |
|---|---:|
| Card | 12 px |
| Button | 10 px |
| Input | 8 px |
| Dialog | 14 px |
| Bottom Sheet | 16 px |
| Badge | 6 px |

Shadow: None.

Border: 1 px.

---

# 10. Technical Constraints

| Layer | Technology |
|---|---|
| Mobile | Flutter |
| Language | Dart |
| State Management | Riverpod |
| Android Native | Kotlin |
| Core Engine | Rust |
| Rust Bridge | flutter_rust_bridge |
| Local Database | SQLite |
| Rust SQLite | rusqlite |
| Backend | Hono |
| Backend Language | TypeScript |
| Runtime | Node.js |
| Package Manager | npm |
| ORM | Drizzle ORM |
| Validation | Zod |
| Cloud Database | Neon PostgreSQL |
| Hosting | Vercel |

Technical principles:

1. SQLite menjadi primary database.
2. Neon PostgreSQL digunakan untuk Cloud Sync pada pengembangan berikutnya.
3. Flutter tidak menyimpan credential database cloud.
4. Rust menangani business logic inti yang menjadi tanggung jawab core engine.
5. Kotlin menangani integrasi NotificationListenerService.
6. Hono menggunakan pendekatan modular monolith.
7. Seluruh komunikasi cloud menggunakan HTTPS.

---

# 11. MVP Acceptance Criteria

MVP dianggap memenuhi tujuan awal ketika:

- Pengguna dapat menggunakan aplikasi tanpa registrasi.
- Pengguna dapat membuat dan mengelola rekening.
- Pengguna dapat mencatat pemasukan dan pengeluaran.
- Pengguna dapat melakukan transfer antar-rekening.
- Transfer tidak mengubah total aset.
- Saldo rekening diperbarui dengan benar.
- Dashboard menampilkan ringkasan keuangan.
- Pengguna dapat mengelola kategori.
- Pengguna dapat membuat dan mengelola pocket.
- Alokasi pocket tidak menggandakan saldo.
- Pengguna dapat membuat dan memantau budget.
- Pengeluaran dapat diperhitungkan terhadap budget.
- Pengguna dapat membuat financial goals.
- Goal dapat dihubungkan dengan Pocket secara opsional.
- Sistem dapat memproses format notifikasi transaksi yang didukung.
- Sistem dapat mencegah duplikasi transaksi.
- Transaksi otomatis yang valid langsung disimpan.
- Pengguna dapat menyembunyikan nominal saldo.
- Fitur inti dapat berjalan tanpa internet.
- Tidak ada inkonsistensi pada perhitungan keuangan.

---

# 12. Risks & Mitigation

| Risk | Impact | Mitigation |
|---|---|---|
| Format notifikasi berubah | Parser gagal | Modular parser dan regression testing |
| Notifikasi tidak lengkap | Data transaksi tidak akurat | Validasi dan koreksi manual |
| Transaksi duplikat | Saldo tidak akurat | Idempotency dan duplicate detection |
| Perhitungan saldo salah | Kesalahan laporan | Unit testing dan financial integrity testing |
| Database rusak | Kehilangan data | Backup dan recovery strategy |
| Pocket dihitung sebagai aset tambahan | Total saldo salah | Pisahkan ledger rekening dan alokasi pocket |
| Budget menghitung transfer | Pengeluaran tidak akurat | Exclude internal transfer |
| Goal dan Pocket dihitung ganda | Progress tidak akurat | Definisikan sumber kontribusi secara konsisten |

---

# 13. Future Considerations

Fitur yang dapat dipertimbangkan setelah MVP:

- Cloud Sync antarperangkat.
- Recurring Transactions.
- Advanced Financial Analytics.
- Export CSV atau PDF.
- Multiple Currency.
- Advanced Budgeting.
- Automatic Financial Insights.
- Widget Android.
- ATM Card Metadata Management.

---

# 14. Open Decisions

Hal berikut masih perlu ditetapkan sebelum implementasi terkait dimulai.

| ID | Decision | Status |
|---|---|---|
| OD-001 | Minimum Android version | Open |
| OD-002 | Daftar bank dan e-wallet yang didukung | Open |
| OD-003 | Strategi parsing notifikasi per aplikasi | Open |
| OD-004 | Detail penanganan transfer dan biaya admin | Open |
| OD-005 | Strategi saldo awal dan penyesuaian saldo | Open |
| OD-006 | Detail hubungan Pocket dan Goals | Open |
| OD-007 | Strategi backup lokal | Open |
| OD-008 | Strategi autentikasi Cloud Sync | Open |
| OD-009 | Strategi conflict resolution | Open |
| OD-010 | Kebijakan penghapusan data | Open |
| OD-011 | Aturan budget dan periode yang tumpang tindih | Open |
| OD-012 | Penanganan notifikasi transaksi yang tidak lengkap | Open |

---

# 15. Conclusion

CAWIS dikembangkan sebagai aplikasi personal finance tracker yang mengutamakan kemudahan pencatatan transaksi, otomatisasi, pengelolaan alokasi uang, pengendalian pengeluaran, dan kontrol data pengguna.

Prioritas MVP adalah membangun fondasi pengelolaan keuangan yang akurat dan dapat diandalkan.

Pengembangan dilakukan secara bertahap dengan pendekatan local-first. Otomatisasi notifikasi menjadi kemampuan utama, sedangkan Cloud Sync dikembangkan setelah fondasi lokal stabil.

**Product Principle:**

"Build the financial core first, automate the workflow second, and synchronize the data third."