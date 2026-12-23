# SOFTWARE DESIGN DESCRIPTION (SDD)
## CAWIS — Personal Finance Tracker

**Versi:** 1.0  
**Status:** Draft  
**Dokumen Acuan:** PRD CAWIS v1.1 dan SRS CAWIS v1.0  
**Platform:** Android  
**Tanggal:** 22 Desember 2026

---

# 1. Pendahuluan

## 1.1 Tujuan Dokumen

Software Design Description (SDD) menjelaskan rancangan teknis CAWIS sebagai pedoman implementasi aplikasi.

Dokumen ini mencakup:

- Arsitektur sistem.
- Pembagian tanggung jawab komponen.
- Struktur project.
- Arsitektur aplikasi Flutter.
- Integrasi Kotlin dan Rust.
- Desain database lokal.
- Desain backend dan database cloud.
- Alur komunikasi antarkomponen.
- Keamanan dan pengelolaan data.
- Strategi sinkronisasi.
- Strategi testing dan deployment.

## 1.2 Prinsip Desain

CAWIS menggunakan prinsip berikut:

1. **Local-first:** SQLite menjadi penyimpanan utama.
2. **Offline-ready:** fitur inti tidak bergantung pada koneksi internet.
3. **Separation of Concerns:** setiap komponen memiliki tanggung jawab yang jelas.
4. **Modular Architecture:** fitur dapat dikembangkan secara independen.
5. **Data Consistency:** seluruh perhitungan keuangan harus konsisten.
6. **Privacy-focused:** data keuangan tetap berada di perangkat kecuali pengguna mengaktifkan Cloud Sync.
7. **Testability:** business logic dapat diuji tanpa menjalankan UI.

---

# 2. Arsitektur Sistem

## 2.1 Arsitektur Tingkat Tinggi

CAWIS menggunakan arsitektur hybrid yang menggabungkan Flutter, Kotlin, Rust, dan SQLite.

```text
                    CAWIS ANDROID APP
┌──────────────────────────────────────────────────┐
│                                                  │
│                  PRESENTATION                    │
│                                                  │
│       Flutter UI + Riverpod + Navigation         │
│                                                  │
├──────────────────────────────────────────────────┤
│                                                  │
│                  APPLICATION                     │
│                                                  │
│       Use Cases / Application Services           │
│                                                  │
├──────────────────────────────────────────────────┤
│                                                  │
│                    DOMAIN                        │
│                                                  │
│       Entities / Business Rules / Contracts      │
│                                                  │
├──────────────────────────────────────────────────┤
│                                                  │
│                INFRASTRUCTURE                     │
│                                                  │
│       Rust Bridge / Local Repository / API        │
│                                                  │
└──────────────────────┬───────────────────────────┘
                       │
                       ▼
                 RUST CORE ENGINE
┌──────────────────────────────────────────────────┐
│                                                  │
│  Transaction Engine                              │
│  Account Engine                                  │
│  Pocket Engine                                   │
│  Budget Engine                                   │
│  Goal Engine                                     │
│  Notification Parser                             │
│  Financial Calculation                           │
│  Local Database Repository                       │
│  Synchronization Engine                          │
│                                                  │
└──────────────────────┬───────────────────────────┘
                       │
                       ▼
                  SQLITE DATABASE


ANDROID NATIVE
┌──────────────────────────────────────────────────┐
│                                                  │
│  NotificationListenerService                     │
│            │                                     │
│            ▼                                     │
│  Notification Validation / Filtering             │
│            │                                     │
│            ▼                                     │
│  Flutter MethodChannel                           │
│                                                  │
└──────────────────────────────────────────────────┘


OPTIONAL CLOUD
┌──────────────────────────────────────────────────┐
│                FLUTTER APPLICATION               │
│                       │                          │
│                       ▼                          │
│                 Hono API Client                  │
└───────────────────────┬──────────────────────────┘
                        │ HTTPS
                        ▼
┌──────────────────────────────────────────────────┐
│                  HONO BACKEND                    │
│                                                  │
│  Authentication                                  │
│  Sync API                                        │
│  Validation                                      │
│  Business Services                               │
│  Drizzle ORM                                     │
│                                                  │
└───────────────────────┬──────────────────────────┘
                        │
                        ▼
                 NEON POSTGRESQL
```

## 2.2 Pembagian Tanggung Jawab

| Komponen | Tanggung Jawab |
|---|---|
| Flutter | UI, navigasi, interaksi pengguna. |
| Riverpod | State management dan dependency injection. |
| Dart Application Layer | Menjalankan use case dan mengatur alur aplikasi. |
| Kotlin | Integrasi fitur native Android, terutama Notification Listener. |
| Rust | Business logic, perhitungan keuangan, parsing, validasi, dan operasi database lokal. |
| SQLite | Penyimpanan data lokal. |
| Hono | Backend API untuk Cloud Sync. |
| Drizzle ORM | Interaksi backend dengan database. |
| Neon PostgreSQL | Penyimpanan cloud opsional. |

---

# 3. Arsitektur Flutter

## 3.1 Pendekatan Arsitektur

Flutter menggunakan pendekatan Clean Architecture dengan pemisahan:

- Presentation Layer.
- Application Layer.
- Domain Layer.
- Infrastructure Layer.

Business logic keuangan utama ditempatkan pada Rust Core. Dart Application Layer bertugas mengorkestrasi interaksi antara UI dan Rust.

## 3.2 Presentation Layer

Bertanggung jawab terhadap tampilan dan interaksi pengguna.

Komponen:

- Pages.
- Widgets.
- Providers.
- UI State.
- Navigation.

Contoh:

```text
presentation/
├── home/
│   ├── pages/
│   │   └── home_page.dart
│   ├── widgets/
│   │   ├── balance_card.dart
│   │   ├── income_expense_card.dart
│   │   ├── pocket_section.dart
│   │   └── recent_transaction_list.dart
│   └── providers/
│       └── home_provider.dart
│
├── transactions/
├── accounts/
├── pockets/
├── budgets/
├── goals/
├── reports/
└── settings/
```

Presentation Layer tidak boleh melakukan query database secara langsung.

## 3.3 Application Layer

Bertanggung jawab mengatur alur aplikasi.

Contoh:

```text
application/
├── use_cases/
│   ├── create_transaction.dart
│   ├── update_transaction.dart
│   ├── delete_transaction.dart
│   ├── create_account.dart
│   ├── transfer_funds.dart
│   ├── create_budget.dart
│   └── create_goal.dart
│
├── services/
│   ├── transaction_service.dart
│   └── sync_service.dart
│
└── dto/
    ├── transaction_dto.dart
    └── dashboard_dto.dart
```

Use case mengatur kebutuhan aplikasi, tetapi tidak menjadi tempat implementasi algoritma perhitungan keuangan utama.

## 3.4 Domain Layer

Domain Layer berisi representasi konsep bisnis dan kontrak sistem.

```text
domain/
├── entities/
│   ├── account.dart
│   ├── transaction.dart
│   ├── category.dart
│   ├── pocket.dart
│   ├── budget.dart
│   └── financial_goal.dart
│
├── enums/
│   ├── transaction_type.dart
│   ├── account_type.dart
│   └── sync_status.dart
│
└── contracts/
    ├── transaction_repository.dart
    ├── account_repository.dart
    └── sync_repository.dart
```

Domain Layer tidak boleh bergantung pada Flutter Widget, SQLite, atau Hono.

## 3.5 Infrastructure Layer

Bertanggung jawab terhadap komunikasi dengan sistem eksternal dan implementasi repository.

```text
infrastructure/
├── rust_bridge/
│   ├── cawis_core_client.dart
│   └── generated/
│
├── repositories/
│   ├── transaction_repository_impl.dart
│   ├── account_repository_impl.dart
│   └── pocket_repository_impl.dart
│
├── native/
│   └── notification_channel.dart
│
├── network/
│   ├── api_client.dart
│   └── sync_api.dart
│
└── storage/
    └── secure_storage.dart
```

Repository implementation bertugas menghubungkan kontrak Domain dengan Rust Core atau layanan eksternal.

---

# 4. Rust Core Engine

## 4.1 Tujuan

Rust digunakan sebagai core engine untuk mengelola business logic keuangan CAWIS.

Alasan pemilihan Rust:

- Performa tinggi.
- Memory safety.
- Cocok untuk business logic yang membutuhkan konsistensi.
- Dapat digunakan sebagai library native.
- Memungkinkan pemisahan engine dari UI.

Rust bukan pengganti Flutter. Flutter tetap menangani antarmuka aplikasi.

## 4.2 Struktur Project Rust

```text
rust/
└── cawis_core/
    ├── Cargo.toml
    └── src/
        ├── lib.rs
        │
        ├── domain/
        │   ├── entities/
        │   ├── enums/
        │   └── errors/
        │
        ├── application/
        │   ├── transaction/
        │   ├── account/
        │   ├── pocket/
        │   ├── budget/
        │   ├── goal/
        │   └── reports/
        │
        ├── infrastructure/
        │   ├── database/
        │   ├── repositories/
        │   └── notification/
        │
        ├── services/
        │   ├── balance_service.rs
        │   ├── transaction_service.rs
        │   └── analytics_service.rs
        │
        └── bridge/
            └── api.rs
```

## 4.3 Modul Rust

| Modul | Tanggung Jawab |
|---|---|
| Account | Pengelolaan akun dan saldo. |
| Transaction | Pencatatan dan perubahan transaksi. |
| Category | Pengelolaan kategori. |
| Pocket | Pengelolaan alokasi dana. |
| Budget | Perhitungan anggaran. |
| Goal | Pengelolaan target keuangan. |
| Reports | Perhitungan laporan. |
| Notification | Parsing dan validasi notifikasi. |
| Database | Operasi SQLite. |
| Sync | Pengelolaan metadata sinkronisasi. |

## 4.4 Financial Calculation Engine

Seluruh perhitungan keuangan harus memiliki satu sumber implementasi utama.

Contoh perhitungan saldo:

```text
Account Balance =
Initial Balance
+ Income
- Expense
+ Incoming Transfer
- Outgoing Transfer
```

Perhitungan total aset:

```text
Total Assets =
SUM(Account Balances)
```

Pocket dan Goal tidak ditambahkan kembali ke total aset karena keduanya merupakan representasi alokasi atau target dari aset yang sudah dimiliki.

## 4.5 Rust Bridge

Komunikasi Dart dan Rust menggunakan `flutter_rust_bridge`.

Contoh alur:

```text
Flutter UI
    │
    ▼
Dart Use Case
    │
    ▼
Rust Bridge
    │
    ▼
Rust Core Function
    │
    ▼
SQLite Repository
    │
    ▼
Result
    │
    ▼
Flutter UI Update
```

Bridge harus menyediakan fungsi yang jelas, seperti:

- create_transaction
- update_transaction
- delete_transaction
- get_transactions
- get_dashboard_summary
- create_account
- transfer_funds
- create_budget
- get_budget_progress
- create_pocket
- get_financial_reports

Error dari Rust harus dikonversi menjadi respons terstruktur agar Dart dapat menampilkan pesan yang sesuai.

---

# 5. Integrasi Kotlin dan Android

## 5.1 Tujuan

Kotlin digunakan untuk mengakses fitur native Android yang diperlukan CAWIS, terutama NotificationListenerService.

## 5.2 Notification Architecture

```text
Bank / E-Wallet Application
            │
            ▼
      Android Notification
            │
            ▼
 NotificationListenerService
            │
            ▼
    Notification Filtering
            │
            ▼
       MethodChannel
            │
            ▼
       Flutter / Dart
            │
            ▼
         Rust Core
            │
            ▼
    Parsing and Validation
            │
       ┌────┴────┐
       ▼         ▼
    Valid     Uncertain
       │         │
       ▼         ▼
    SQLite   Review List
```

## 5.3 Tanggung Jawab Kotlin

Kotlin bertugas:

1. Menerima notifikasi Android.
2. Memeriksa sumber notifikasi.
3. Mengambil informasi notifikasi yang diperlukan.
4. Meneruskan informasi melalui MethodChannel.
5. Menangani perubahan status layanan.
6. Mengelola integrasi dengan pengaturan Android.

Kotlin tidak bertugas menentukan apakah suatu notifikasi merupakan transaksi yang valid secara bisnis.

Keputusan tersebut dilakukan oleh Rust Core.

## 5.4 Notification Data Contract

Struktur konseptual data notifikasi:

```json
{
  "package_name": "com.example.bank",
  "notification_title": "Transaction Notification",
  "notification_text": "Transaction information",
  "received_at": "2026-12-22T10:30:00Z",
  "source": "notification"
}
```

Data tersebut merupakan contoh kontrak internal, bukan format notifikasi baku dari bank.

Sistem harus membatasi data yang diteruskan dan tidak menyimpan informasi sensitif yang tidak diperlukan.

## 5.5 Parser Strategy

Parser dirancang modular berdasarkan sumber notifikasi.

```text
notification/
├── parser/
│   ├── parser_registry.rs
│   ├── parser_trait.rs
│   └── providers/
│       ├── provider_a.rs
│       ├── provider_b.rs
│       └── provider_c.rs
│
├── validator.rs
├── duplicate_detector.rs
└── notification_service.rs
```

Setiap parser harus memiliki kemampuan untuk:

- Mengenali format sumber.
- Mengekstrak informasi transaksi.
- Mengidentifikasi informasi yang belum tersedia.
- Menghasilkan hasil parsing terstruktur.
- Menandai data yang membutuhkan review.

Format notifikasi dapat berubah sewaktu-waktu. Karena itu, parser harus mudah diperbarui.

---

# 6. Desain Database Lokal

## 6.1 Database

Database lokal menggunakan SQLite.

SQLite menjadi sumber data utama untuk:

- Account.
- Transaction.
- Category.
- Pocket.
- Budget.
- Financial Goal.
- Notification Review.
- Application Settings.
- Sync Metadata.

## 6.2 Entity Relationship Diagram

```text
┌──────────────┐
│   Account    │
├──────────────┤
│ id           │
│ name         │
│ type         │
│ provider     │
│ initial_bal. │
│ archived     │
└──────┬───────┘
       │
       │
       ▼
┌──────────────┐       ┌──────────────┐
│ Transaction  │───────│  Category    │
├──────────────┤       ├──────────────┤
│ id           │       │ id           │
│ account_id   │       │ name         │
│ category_id  │       │ type         │
│ type         │       └──────────────┘
│ amount       │
│ date         │
│ source       │
└──────────────┘


┌──────────────┐       ┌─────────────────────┐
│    Pocket    │───────│ Pocket Transaction  │
├──────────────┤       ├─────────────────────┤
│ id           │       │ id                  │
│ name         │       │ pocket_id           │
│ description  │       │ amount              │
│ status       │       │ transaction_type    │
└──────────────┘       │ created_at          │
                       └─────────────────────┘


┌──────────────┐
│    Budget    │
├──────────────┤
│ id           │
│ category_id  │
│ amount       │
│ start_date   │
│ end_date     │
└──────────────┘


┌──────────────────┐
│ Financial Goal   │
├──────────────────┤
│ id               │
│ pocket_id        │
│ name             │
│ target_amount    │
│ deadline         │
│ status           │
└────────┬─────────┘
         │
         ▼
┌──────────────────┐
│ Goal Contribution│
├──────────────────┤
│ id               │
│ goal_id          │
│ amount           │
│ created_at       │
└──────────────────┘
```

Diagram ini merupakan rancangan konseptual. Struktur relasi transfer, kontribusi Goal, dan alokasi Pocket perlu difinalisasi sebelum migration database dibuat.

## 6.3 Tabel Utama

### accounts

| Field | Tipe | Keterangan |
|---|---|---|
| id | TEXT | Primary Key UUID |
| name | TEXT | Nama akun |
| account_type | TEXT | Jenis akun |
| provider | TEXT | Nama penyedia |
| initial_balance | INTEGER | Saldo awal |
| is_archived | INTEGER | Status arsip |
| created_at | TEXT | Waktu pembuatan |
| updated_at | TEXT | Waktu perubahan |

### transactions

| Field | Tipe | Keterangan |
|---|---|---|
| id | TEXT | Primary Key |
| account_id | TEXT | Relasi akun |
| category_id | TEXT NULL | Relasi kategori |
| transfer_group_id | TEXT NULL | Pengelompokan transfer |
| type | TEXT | INCOME, EXPENSE, TRANSFER |
| amount | INTEGER | Nominal |
| description | TEXT NULL | Catatan |
| transaction_date | TEXT | Tanggal transaksi |
| source | TEXT | MANUAL, NOTIFICATION |
| created_at | TEXT | Waktu pembuatan |
| updated_at | TEXT | Waktu perubahan |
| deleted_at | TEXT NULL | Soft delete |

Untuk transfer, rancangan ini menggunakan `transfer_group_id` agar dua sisi transfer dapat dihubungkan sebagai satu aktivitas logis.

### categories

| Field | Tipe | Keterangan |
|---|---|---|
| id | TEXT | Primary Key |
| name | TEXT | Nama kategori |
| type | TEXT | INCOME atau EXPENSE |
| icon | TEXT NULL | Identitas ikon |
| is_default | INTEGER | Kategori bawaan |
| created_at | TEXT | Waktu pembuatan |

### pockets

| Field | Tipe | Keterangan |
|---|---|---|
| id | TEXT | Primary Key |
| name | TEXT | Nama Pocket |
| description | TEXT NULL | Deskripsi |
| allocated_amount | INTEGER | Nilai alokasi atau cache |
| status | TEXT | ACTIVE atau ARCHIVED |
| created_at | TEXT | Waktu pembuatan |
| updated_at | TEXT | Waktu perubahan |

Nilai `allocated_amount` sebaiknya diperlakukan sebagai nilai turunan dari riwayat alokasi, bukan sumber kebenaran tunggal.

### pocket_transactions

| Field | Tipe | Keterangan |
|---|---|---|
| id | TEXT | Primary Key |
| pocket_id | TEXT | Relasi Pocket |
| amount | INTEGER | Nominal |
| transaction_type | TEXT | ALLOCATE, WITHDRAW, MOVE_IN, MOVE_OUT |
| reference_id | TEXT NULL | Referensi aktivitas |
| created_at | TEXT | Waktu pembuatan |

### budgets

| Field | Tipe | Keterangan |
|---|---|---|
| id | TEXT | Primary Key |
| category_id | TEXT | Relasi kategori |
| amount | INTEGER | Nominal budget |
| start_date | TEXT | Awal periode |
| end_date | TEXT | Akhir periode |
| created_at | TEXT | Waktu pembuatan |
| updated_at | TEXT | Waktu perubahan |

### financial_goals

| Field | Tipe | Keterangan |
|---|---|---|
| id | TEXT | Primary Key |
| pocket_id | TEXT NULL | Relasi Pocket opsional |
| name | TEXT | Nama target |
| target_amount | INTEGER | Nominal target |
| deadline | TEXT NULL | Tenggat |
| status | TEXT | Status Goal |
| created_at | TEXT | Waktu pembuatan |

### goal_contributions

| Field | Tipe | Keterangan |
|---|---|---|
| id | TEXT | Primary Key |
| goal_id | TEXT | Relasi Goal |
| amount | INTEGER | Nominal kontribusi |
| reference_id | TEXT NULL | Referensi aktivitas |
| created_at | TEXT | Waktu pembuatan |

Kontribusi Goal harus memiliki aturan hubungan yang jelas dengan alokasi Pocket agar tidak menghasilkan penghitungan ganda.

## 6.4 Database Constraints

Database harus menerapkan:

- Primary Key untuk setiap entitas.
- Foreign Key untuk relasi.
- CHECK constraint untuk nominal positif.
- Index pada tanggal transaksi.
- Index pada account_id.
- Index pada category_id.
- Index pada transfer_group_id.
- Unique constraint untuk identitas yang harus unik.
- Transactional database operation untuk perubahan saldo dan transfer.

## 6.5 Database Migration

Migration digunakan untuk mengelola perubahan struktur database.

Contoh:

```text
database/
├── migrations/
│   ├── 001_create_accounts.sql
│   ├── 002_create_categories.sql
│   ├── 003_create_transactions.sql
│   ├── 004_create_pockets.sql
│   ├── 005_create_budgets.sql
│   └── 006_create_goals.sql
│
└── database.rs
```

Setiap perubahan struktur harus memiliki versi migration.

---

# 7. Desain Backend Cloud

## 7.1 Tujuan

Backend hanya digunakan ketika pengguna mengaktifkan Cloud Sync.

Backend tidak menjadi ketergantungan untuk fitur inti aplikasi.

## 7.2 Teknologi

| Komponen | Teknologi |
|---|---|
| Framework | Hono |
| Language | TypeScript |
| Runtime | Node.js |
| ORM | Drizzle ORM |
| Validation | Zod |
| Database | Neon PostgreSQL |
| Hosting | Vercel |

## 7.3 Struktur Backend

```text
backend/
├── src/
│   ├── index.ts
│   │
│   ├── routes/
│   │   ├── auth.routes.ts
│   │   ├── sync.routes.ts
│   │   └── health.routes.ts
│   │
│   ├── modules/
│   │   ├── auth/
│   │   ├── sync/
│   │   └── user/
│   │
│   ├── application/
│   │   ├── services/
│   │   └── use-cases/
│   │
│   ├── infrastructure/
│   │   ├── database/
│   │   ├── repositories/
│   │   └── providers/
│   │
│   ├── middleware/
│   │   ├── auth.middleware.ts
│   │   └── error.middleware.ts
│   │
│   └── shared/
│       ├── errors/
│       └── validators/
│
├── drizzle/
├── drizzle.config.ts
├── package.json
└── tsconfig.json
```

Backend menggunakan modular monolith. Setiap modul dipisahkan berdasarkan domain, tetapi tetap berada dalam satu aplikasi.

## 7.4 API Design

Prefix API:

`/api/v1`

Endpoint konseptual:

| Method | Endpoint | Fungsi |
|---|---|---|
| POST | /auth/register | Registrasi pengguna |
| POST | /auth/login | Login |
| POST | /auth/refresh | Refresh session |
| GET | /sync/changes | Mengambil perubahan cloud |
| POST | /sync/push | Mengirim perubahan lokal |
| GET | /health | Memeriksa status API |

Endpoint autentikasi masih membutuhkan keputusan provider dan mekanisme autentikasi.

## 7.5 Cloud Database

Database cloud memiliki struktur domain yang mengikuti data lokal, dengan tambahan:

- user_id.
- server_created_at.
- server_updated_at.
- deleted_at.
- version atau revision.
- Identitas sinkronisasi.

Setiap data milik pengguna harus dibatasi berdasarkan identitas pengguna yang telah terautentikasi.

---

# 8. Desain Synchronization

## 8.1 Prinsip

Cloud Sync tidak boleh mengubah prinsip local-first.

SQLite tetap menjadi sumber data utama untuk pengalaman aplikasi pada perangkat.

## 8.2 Sync Metadata

Setiap data yang perlu disinkronkan dapat memiliki metadata:

| Field | Fungsi |
|---|---|
| sync_status | Status sinkronisasi |
| synced_at | Waktu sinkronisasi terakhir |
| deleted_at | Penanda penghapusan |
| version | Versi data |

Status:

```text
LOCAL_ONLY
PENDING_SYNC
SYNCED
SYNC_FAILED
PENDING_DELETE
```

## 8.3 Sync Flow

```text
User Changes Data
       │
       ▼
Save to SQLite
       │
       ▼
Set PENDING_SYNC
       │
       ▼
Check Cloud Sync
       │
       ├── Disabled → Finish
       │
       ▼
Check Internet
       │
       ├── Offline → Retry Later
       │
       ▼
Send Changes to API
       │
       ▼
Backend Validation
       │
       ▼
Save to PostgreSQL
       │
       ▼
Return Sync Result
       │
       ▼
Update Local Metadata
```

## 8.4 Idempotency

Permintaan sinkronisasi harus dirancang agar pengiriman ulang tidak membuat data duplikat.

Setiap operasi sinkronisasi harus memiliki identitas unik yang dapat digunakan untuk mengenali operasi yang sama.

## 8.5 Conflict Resolution

Strategi konflik belum ditentukan.

Beberapa opsi yang dapat dievaluasi:
- Last-write-wins.
- Version-based conflict detection.
- User-assisted conflict resolution.

Untuk data keuangan, pemilihan strategi harus mempertimbangkan kemungkinan perubahan transaksi pada lebih dari satu perangkat.

---

# 9. Keamanan Sistem

## 9.1 Local Security

- PIN tidak disimpan dalam bentuk plaintext.
- Data autentikasi perangkat menggunakan Android Keystore atau secure storage.
- Akses biometrik mengikuti kemampuan perangkat.
- Database lokal tidak boleh dapat diakses melalui endpoint eksternal.
- Data notifikasi sensitif harus diminimalkan.

## 9.2 Cloud Security

- Komunikasi menggunakan HTTPS.
- Token autentikasi tidak disimpan secara tidak aman.
- Database hanya dapat diakses melalui backend.
- Validasi dilakukan di backend.
- Data setiap pengguna harus terisolasi.
- API harus membatasi akses berdasarkan identitas pengguna.

## 9.3 Notification Privacy

CAWIS hanya memproses informasi yang diperlukan untuk identifikasi transaksi.

Notifikasi yang berisi OTP, kode keamanan, atau autentikasi tidak boleh diproses sebagai transaksi.

---

# 10. Strategi Testing

## 10.1 Unit Testing

Unit testing dilakukan pada fungsi business logic.

Contoh:

- Perhitungan saldo akun.
- Perhitungan total aset.
- Perhitungan budget.
- Perhitungan progress Goal.
- Parsing notifikasi.
- Duplicate detection.
- Transfer antar-akun.
- Perubahan alokasi Pocket.

Rust Core menjadi area utama untuk unit testing perhitungan keuangan.

## 10.2 Integration Testing

Pengujian integrasi dilakukan pada:

- Dart dan Rust Bridge.
- Kotlin dan Flutter MethodChannel.
- Rust dan SQLite.
- Hono dan PostgreSQL.
- API dan proses Cloud Sync.

## 10.3 Widget Testing

Widget testing dilakukan untuk memeriksa:

- Dashboard.
- Transaction Form.
- Account Form.
- Pocket Card.
- Budget Progress.
- Goal Card.
- Dialog dan Bottom Sheet.

## 10.4 End-to-End Testing

Skenario utama:

1. Pengguna menyelesaikan onboarding.
2. Pengguna membuat akun.
3. Pengguna mencatat pemasukan.
4. Pengguna mencatat pengeluaran.
5. Pengguna melakukan transfer.
6. Pengguna membuat Pocket.
7. Pengguna membuat Budget.
8. Pengguna membuat Financial Goal.
9. Pengguna melihat laporan.
10. Pengguna mengaktifkan Automatic Tracking.

---

# 11. Deployment Architecture

## 11.1 Android Application

Build aplikasi Flutter untuk Android dengan Rust Core yang telah dikompilasi menjadi library native.

Komponen:

- Flutter application.
- Dart runtime.
- Kotlin native integration.
- Rust native library.
- SQLite database.

Rust tidak dijalankan sebagai proses terpisah oleh pengguna. Rust diintegrasikan ke dalam aplikasi melalui native library dan bridge.

## 11.2 Backend

Backend Hono di-deploy ke Vercel dengan konfigurasi runtime Node.js yang sesuai.

Database menggunakan Neon PostgreSQL.

Environment variable sensitif harus dikelola melalui konfigurasi environment hosting, bukan disimpan dalam repository.

---

# 12. Keputusan Arsitektur

| ID | Keputusan | Alasan |
|---|---|---|
| ADR-001 | Flutter untuk mobile | Mendukung pengembangan Android dengan UI lintas platform. |
| ADR-002 | Riverpod untuk state management | Pemisahan state dan dependency management. |
| ADR-003 | Kotlin untuk Android integration | Mengakses fitur native Android. |
| ADR-004 | Rust sebagai Core Engine | Menempatkan business logic dan perhitungan pada komponen terpisah. |
| ADR-005 | SQLite untuk database lokal | Mendukung local-first dan offline operation. |
| ADR-006 | flutter_rust_bridge | Menjembatani Dart dan Rust. |
| ADR-007 | Hono untuk backend | Backend TypeScript modular dengan target deployment Vercel. |
| ADR-008 | Drizzle ORM | Pengelolaan database backend. |
| ADR-009 | Neon PostgreSQL | Database cloud untuk sinkronisasi opsional. |
| ADR-010 | Modular Monolith | Memudahkan pengembangan dan pemeliharaan backend. |

---

# 13. Open Technical Decisions

| ID | Topik | Keputusan yang Dibutuhkan | Status |
|---|---|---|---|
| SDD-TBD-001 | Android SDK | Minimum Android version. | Open |
| SDD-TBD-002 | Rust Bridge | Versi dan konfigurasi final flutter_rust_bridge. | Open |
| SDD-TBD-003 | SQLite | Strategi pengelolaan koneksi dan transaksi. | Open |
| SDD-TBD-004 | Account Balance | Saldo disimpan sebagai cache atau dihitung dari ledger. | Open |
| SDD-TBD-005 | Transfer | Representasi final transfer dan biaya admin. | Open |
| SDD-TBD-006 | Pocket | Model alokasi, penarikan, dan perpindahan dana. | Open |
| SDD-TBD-007 | Goal | Model kontribusi dan relasi Pocket. | Open |
| SDD-TBD-008 | Budget | Periode, overlap, dan aturan reset. | Open |
| SDD-TBD-009 | Notification | Daftar provider dan strategi parser. | Open |
| SDD-TBD-010 | Encryption | Keputusan SQLCipher. | Open |
| SDD-TBD-011 | Cloud Auth | Provider autentikasi. | Open |
| SDD-TBD-012 | Sync Conflict | Strategi konflik lintas perangkat. | Open |
| SDD-TBD-013 | Backup | Strategi backup dan restore lokal. | Open |

---

# 14. Penutup

SDD CAWIS v1.0 menjadi pedoman awal implementasi teknis aplikasi.

Arsitektur yang digunakan memisahkan tanggung jawab Flutter, Kotlin, Rust, SQLite, dan backend cloud agar sistem lebih modular dan mudah diuji.

Keputusan teknis yang masih terbuka harus diselesaikan sebelum implementasi modul terkait dimulai.

**Status Dokumen: Draft — Menunggu Finalisasi Technical Decisions.**