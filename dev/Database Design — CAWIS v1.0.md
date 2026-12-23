# DATABASE DESIGN DOCUMENT
## CAWIS — Personal Finance Tracker

**Versi:** 1.0  
**Status:** Draft  
**Database:** SQLite  
**Acuan:** PRD v1.1, SRS v1.0, SDD v1.0

---

# 1. Database Design Overview

## 1.1 Tujuan

Dokumen ini menjelaskan rancangan database CAWIS yang mencakup:

- Entity Relationship Diagram.
- Struktur tabel.
- Relasi antartabel.
- Primary Key dan Foreign Key.
- Database constraints.
- Indexing.
- Transaction integrity.
- Migration strategy.

## 1.2 Database Principles

Database CAWIS menggunakan prinsip:

1. **Data Integrity:** setiap data memiliki relasi dan constraint yang jelas.
2. **Financial Accuracy:** nominal uang disimpan sebagai integer Rupiah.
3. **No Double Counting:** Account, Pocket, dan Goal tidak boleh menyebabkan aset dihitung lebih dari satu kali.
4. **Traceability:** perubahan keuangan dapat ditelusuri melalui riwayat transaksi.
5. **Local-first:** SQLite menjadi database utama.
6. **Extensibility:** struktur mendukung pengembangan Cloud Sync.

## 1.3 Konvensi Database

| Komponen | Standar |
|---|---|
| Table Name | snake_case, plural |
| Column Name | snake_case |
| Primary Key | UUID disimpan sebagai TEXT |
| Foreign Key | UUID TEXT |
| Monetary Value | INTEGER |
| Date | ISO 8601 TEXT |
| Boolean | INTEGER (0/1) |
| Nullable | Digunakan jika data bersifat opsional |
| Timestamp | UTC ISO 8601 |
| Soft Delete | deleted_at |

Contoh UUID:

`550e8400-e29b-41d4-a716-446655440000`

Contoh tanggal:

`2026-12-22T10:30:00Z`

---

# 2. Entity Relationship Diagram

## 2.1 Core Financial ERD

```text
┌──────────────────┐
│     accounts     │
├──────────────────┤
│ PK id            │
│    name          │
│    account_type  │
│    provider      │
│    initial_bal.  │
└────────┬─────────┘
         │
         │ 1:N
         ▼
┌──────────────────────┐
│     transactions     │
├──────────────────────┤
│ PK id                │
│ FK account_id        │
│ FK category_id       │
│ FK transfer_group_id │
│    type              │
│    amount            │
│    transaction_date  │
│    source            │
└──────────┬───────────┘
           │
           │ N:1
           ▼
    ┌──────────────┐
    │  categories  │
    ├──────────────┤
    │ PK id        │
    │    name      │
    │    type      │
    └──────────────┘


┌──────────────────────┐
│   transfer_groups    │
├──────────────────────┤
│ PK id                │
│ FK source_account_id │
│ FK dest_account_id   │
│    amount            │
│    transfer_date     │
└──────────────────────┘
```

## 2.2 Pocket ERD

```text
┌──────────────────┐
│     pockets      │
├──────────────────┤
│ PK id            │
│    name          │
│    description   │
│    status        │
└────────┬─────────┘
         │
         │ 1:N
         ▼
┌──────────────────────┐
│  pocket_transactions │
├──────────────────────┤
│ PK id                │
│ FK pocket_id         │
│    type              │
│    amount            │
│    reference_id      │
│    created_at        │
└──────────────────────┘
```

## 2.3 Budget ERD

```text
┌──────────────────┐
│    categories    │
├──────────────────┤
│ PK id            │
│    name          │
│    type          │
└────────┬─────────┘
         │
         │ 1:N
         ▼
┌──────────────────┐
│     budgets      │
├──────────────────┤
│ PK id            │
│ FK category_id   │
│    amount        │
│    start_date    │
│    end_date      │
└──────────────────┘
```

## 2.4 Financial Goal ERD

```text
┌──────────────────┐
│     pockets      │
├──────────────────┤
│ PK id            │
└────────┬─────────┘
         │
         │ 1:N (optional)
         ▼
┌──────────────────┐
│ financial_goals  │
├──────────────────┤
│ PK id            │
│ FK pocket_id     │
│    name          │
│    target_amount │
│    deadline      │
└────────┬─────────┘
         │
         │ 1:N
         ▼
┌──────────────────────┐
│  goal_contributions  │
├──────────────────────┤
│ PK id                │
│ FK goal_id           │
│    amount            │
│    reference_id      │
│    created_at        │
└──────────────────────┘
```

## 2.5 Supporting Tables

```text
notification_reviews
app_settings
sync_metadata
```

---

# 3. Table Specifications

## 3.1 accounts

Menyimpan rekening bank, e-wallet, atau akun keuangan lainnya.

| Column | Type | Constraint |
|---|---|---|
| id | TEXT | PK |
| name | TEXT | NOT NULL |
| account_type | TEXT | NOT NULL |
| provider | TEXT | NULL |
| initial_balance | INTEGER | NOT NULL |
| is_archived | INTEGER | NOT NULL DEFAULT 0 |
| created_at | TEXT | NOT NULL |
| updated_at | TEXT | NOT NULL |
| deleted_at | TEXT | NULL |

Contoh `account_type`:
- BANK
- E_WALLET
- CASH
- OTHER

Saldo akun dihitung berdasarkan saldo awal dan transaksi yang memengaruhi akun tersebut.

## 3.2 categories

Menyimpan kategori pemasukan dan pengeluaran.

| Column | Type | Constraint |
|---|---|---|
| id | TEXT | PK |
| name | TEXT | NOT NULL |
| type | TEXT | NOT NULL |
| icon | TEXT | NULL |
| color | TEXT | NULL |
| is_default | INTEGER | NOT NULL DEFAULT 0 |
| created_at | TEXT | NOT NULL |
| updated_at | TEXT | NOT NULL |
| deleted_at | TEXT | NULL |

Nilai `type`:
- INCOME
- EXPENSE

Kategori tidak digunakan untuk transfer internal.

## 3.3 transfer_groups

Menyimpan satu aktivitas transfer yang menghubungkan dua akun.

| Column | Type | Constraint |
|---|---|---|
| id | TEXT | PK |
| source_account_id | TEXT | FK |
| destination_account_id | TEXT | FK |
| amount | INTEGER | NOT NULL |
| transfer_date | TEXT | NOT NULL |
| note | TEXT | NULL |
| created_at | TEXT | NOT NULL |
| updated_at | TEXT | NOT NULL |
| deleted_at | TEXT | NULL |

Satu transfer memiliki:
- Akun sumber.
- Akun tujuan.
- Nominal.
- Tanggal.
- Catatan opsional.

Sistem memperbarui kedua saldo dalam satu database transaction agar tidak terjadi kondisi transfer hanya berhasil pada salah satu akun.

## 3.4 transactions

Menyimpan pemasukan dan pengeluaran. Transfer disimpan pada `transfer_groups` agar tidak bercampur dengan transaksi Income dan Expense.

| Column | Type | Constraint |
|---|---|---|
| id | TEXT | PK |
| account_id | TEXT | FK |
| category_id | TEXT | FK, NULL |
| type | TEXT | NOT NULL |
| amount | INTEGER | NOT NULL |
| description | TEXT | NULL |
| transaction_date | TEXT | NOT NULL |
| source | TEXT | NOT NULL |
| external_reference | TEXT | NULL |
| created_at | TEXT | NOT NULL |
| updated_at | TEXT | NOT NULL |
| deleted_at | TEXT | NULL |

Nilai `type`:
- INCOME
- EXPENSE

Nilai `source`:
- MANUAL
- NOTIFICATION

`external_reference` dapat digunakan untuk menyimpan identitas sumber transaksi apabila tersedia dan aman untuk disimpan.

## 3.5 pockets

Menyimpan alokasi dana pengguna.

| Column | Type | Constraint |
|---|---|---|
| id | TEXT | PK |
| name | TEXT | NOT NULL |
| description | TEXT | NULL |
| status | TEXT | NOT NULL |
| created_at | TEXT | NOT NULL |
| updated_at | TEXT | NOT NULL |
| deleted_at | TEXT | NULL |

Nilai `status`:
- ACTIVE
- ARCHIVED

Saldo Pocket dihitung dari aktivitas alokasinya, bukan dijumlahkan ke total aset.

## 3.6 pocket_transactions

Menyimpan perubahan alokasi dana.

| Column | Type | Constraint |
|---|---|---|
| id | TEXT | PK |
| pocket_id | TEXT | FK |
| type | TEXT | NOT NULL |
| amount | INTEGER | NOT NULL |
| reference_id | TEXT | NULL |
| created_at | TEXT | NOT NULL |

Nilai `type`:
- ALLOCATE
- WITHDRAW
- MOVE_IN
- MOVE_OUT

Perpindahan antar-Pocket harus menghasilkan dua catatan yang saling terhubung melalui `reference_id`.

## 3.7 budgets

Menyimpan anggaran pengeluaran.

| Column | Type | Constraint |
|---|---|---|
| id | TEXT | PK |
| category_id | TEXT | FK |
| name | TEXT | NULL |
| amount | INTEGER | NOT NULL |
| start_date | TEXT | NOT NULL |
| end_date | TEXT | NOT NULL |
| created_at | TEXT | NOT NULL |
| updated_at | TEXT | NOT NULL |
| deleted_at | TEXT | NULL |

Pengeluaran yang dihitung sebagai penggunaan budget berasal dari transaksi EXPENSE dengan kategori dan tanggal yang sesuai.

## 3.8 financial_goals

Menyimpan target keuangan pengguna.

| Column | Type | Constraint |
|---|---|---|
| id | TEXT | PK |
| pocket_id | TEXT | FK, NULL |
| name | TEXT | NOT NULL |
| description | TEXT | NULL |
| target_amount | INTEGER | NOT NULL |
| deadline | TEXT | NULL |
| status | TEXT | NOT NULL |
| created_at | TEXT | NOT NULL |
| updated_at | TEXT | NOT NULL |
| deleted_at | TEXT | NULL |

Nilai `status`:
- ACTIVE
- COMPLETED
- ARCHIVED

Goal dapat berdiri sendiri atau dihubungkan dengan satu Pocket.

## 3.9 goal_contributions

Menyimpan riwayat kontribusi terhadap Goal.

| Column | Type | Constraint |
|---|---|---|
| id | TEXT | PK |
| goal_id | TEXT | FK |
| amount | INTEGER | NOT NULL |
| reference_id | TEXT | NULL |
| created_at | TEXT | NOT NULL |

Jika Goal terhubung dengan Pocket, kontribusi yang berasal dari Pocket harus mereferensikan aktivitas alokasi yang relevan. Jangan menjumlahkan kontribusi tersebut sebagai aset baru.

## 3.10 notification_reviews

Menyimpan hasil deteksi notifikasi yang membutuhkan pemeriksaan pengguna.

| Column | Type | Constraint |
|---|---|---|
| id | TEXT | PK |
| package_name | TEXT | NOT NULL |
| parsed_amount | INTEGER | NULL |
| parsed_type | TEXT | NULL |
| parsed_account | TEXT | NULL |
| parsed_date | TEXT | NULL |
| review_status | TEXT | NOT NULL |
| error_reason | TEXT | NULL |
| created_at | TEXT | NOT NULL |
| updated_at | TEXT | NOT NULL |

Nilai `review_status`:
- PENDING
- ACCEPTED
- DISMISSED

Hindari menyimpan seluruh teks notifikasi jika informasi yang dibutuhkan sudah berhasil diekstrak.

## 3.11 sync_metadata

Menyimpan informasi sinkronisasi data.

| Column | Type | Constraint |
|---|---|---|
| id | TEXT | PK |
| entity_type | TEXT | NOT NULL |
| entity_id | TEXT | NOT NULL |
| sync_status | TEXT | NOT NULL |
| synced_at | TEXT | NULL |
| updated_at | TEXT | NOT NULL |

Nilai `sync_status`:
- LOCAL_ONLY
- PENDING_SYNC
- SYNCED
- SYNC_FAILED
- PENDING_DELETE

## 3.12 app_settings

Menyimpan preferensi aplikasi.

| Column | Type | Constraint |
|---|---|---|
| key | TEXT | PK |
| value | TEXT | NULL |
| updated_at | TEXT | NOT NULL |

Contoh pengaturan:
- onboarding_completed
- hide_balance
- biometric_enabled
- notification_tracking_enabled
- cloud_sync_enabled

Rahasia autentikasi dan PIN tidak boleh disimpan pada tabel pengaturan biasa.

---

# 4. Database Constraints

## 4.1 Nominal

Seluruh nominal keuangan harus:
- Menggunakan INTEGER.
- Bernilai lebih besar dari nol untuk aktivitas transaksi.
- Tidak menggunakan FLOAT atau REAL.

## 4.2 Transfer

Transfer harus memenuhi:

1. Akun sumber dan tujuan berbeda.
2. Nominal lebih besar dari nol.
3. Kedua akun harus tersedia.
4. Kedua perubahan saldo dilakukan secara atomik.
5. Transfer yang dihapus atau dibatalkan harus membalik dampak kedua sisi secara konsisten.

## 4.3 Pocket

1. Alokasi harus bernilai positif.
2. Penarikan tidak boleh melebihi saldo Pocket.
3. Perpindahan Pocket harus memiliki referensi yang sama pada kedua sisi.
4. Total aset tidak berubah akibat perpindahan alokasi.

## 4.4 Budget

1. Nominal harus lebih besar dari nol.
2. Tanggal akhir tidak boleh lebih awal daripada tanggal mulai.
3. Kategori harus bertipe EXPENSE.

## 4.5 Goal

1. Target nominal harus lebih besar dari nol.
2. Kontribusi harus bernilai positif.
3. Goal yang terhubung dengan Pocket harus menggunakan Pocket yang valid.

---

# 5. Indexing Strategy

Index diperlukan untuk meningkatkan performa query.

| Table | Index | Tujuan |
|---|---|---|
| transactions | account_id | Filter berdasarkan akun |
| transactions | category_id | Filter berdasarkan kategori |
| transactions | transaction_date | Urutan dan filter tanggal |
| transactions | type | Filter jenis transaksi |
| transfer_groups | source_account_id | Transfer keluar |
| transfer_groups | destination_account_id | Transfer masuk |
| pocket_transactions | pocket_id | Riwayat Pocket |
| budgets | category_id | Perhitungan Budget |
| financial_goals | pocket_id | Pencarian Goal berdasarkan Pocket |
| goal_contributions | goal_id | Riwayat kontribusi Goal |
| sync_metadata | sync_status | Proses sinkronisasi |

---

# 6. SQL Migration — Initial Schema

Berikut rancangan awal migration SQLite.

```sql
PRAGMA foreign_keys = ON;

CREATE TABLE accounts (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    account_type TEXT NOT NULL,
    provider TEXT,
    initial_balance INTEGER NOT NULL DEFAULT 0,
    is_archived INTEGER NOT NULL DEFAULT 0
        CHECK (is_archived IN (0, 1)),
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    deleted_at TEXT
);

CREATE TABLE categories (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    type TEXT NOT NULL
        CHECK (type IN ('INCOME', 'EXPENSE')),
    icon TEXT,
    color TEXT,
    is_default INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    deleted_at TEXT
);

CREATE TABLE transfer_groups (
    id TEXT PRIMARY KEY,
    source_account_id TEXT NOT NULL,
    destination_account_id TEXT NOT NULL,
    amount INTEGER NOT NULL CHECK (amount > 0),
    transfer_date TEXT NOT NULL,
    note TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    deleted_at TEXT,

    FOREIGN KEY (source_account_id)
        REFERENCES accounts(id),

    FOREIGN KEY (destination_account_id)
        REFERENCES accounts(id),

    CHECK (source_account_id <> destination_account_id)
);

CREATE TABLE transactions (
    id TEXT PRIMARY KEY,
    account_id TEXT NOT NULL,
    category_id TEXT,
    type TEXT NOT NULL
        CHECK (type IN ('INCOME', 'EXPENSE')),
    amount INTEGER NOT NULL CHECK (amount > 0),
    description TEXT,
    transaction_date TEXT NOT NULL,
    source TEXT NOT NULL
        CHECK (source IN ('MANUAL', 'NOTIFICATION')),
    external_reference TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    deleted_at TEXT,

    FOREIGN KEY (account_id)
        REFERENCES accounts(id),

    FOREIGN KEY (category_id)
        REFERENCES categories(id)
);

CREATE TABLE pockets (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    description TEXT,
    status TEXT NOT NULL DEFAULT 'ACTIVE'
        CHECK (status IN ('ACTIVE', 'ARCHIVED')),
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    deleted_at TEXT
);

CREATE TABLE pocket_transactions (
    id TEXT PRIMARY KEY,
    pocket_id TEXT NOT NULL,
    type TEXT NOT NULL
        CHECK (
            type IN (
                'ALLOCATE',
                'WITHDRAW',
                'MOVE_IN',
                'MOVE_OUT'
            )
        ),
    amount INTEGER NOT NULL CHECK (amount > 0),
    reference_id TEXT,
    created_at TEXT NOT NULL,

    FOREIGN KEY (pocket_id)
        REFERENCES pockets(id)
);

CREATE TABLE budgets (
    id TEXT PRIMARY KEY,
    category_id TEXT NOT NULL,
    name TEXT,
    amount INTEGER NOT NULL CHECK (amount > 0),
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    deleted_at TEXT,

    FOREIGN KEY (category_id)
        REFERENCES categories(id),

    CHECK (end_date >= start_date)
);

CREATE TABLE financial_goals (
    id TEXT PRIMARY KEY,
    pocket_id TEXT,
    name TEXT NOT NULL,
    description TEXT,
    target_amount INTEGER NOT NULL
        CHECK (target_amount > 0),
    deadline TEXT,
    status TEXT NOT NULL DEFAULT 'ACTIVE'
        CHECK (
            status IN (
                'ACTIVE',
                'COMPLETED',
                'ARCHIVED'
            )
        ),
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    deleted_at TEXT,

    FOREIGN KEY (pocket_id)
        REFERENCES pockets(id)
);

CREATE TABLE goal_contributions (
    id TEXT PRIMARY KEY,
    goal_id TEXT NOT NULL,
    amount INTEGER NOT NULL CHECK (amount > 0),
    reference_id TEXT,
    created_at TEXT NOT NULL,

    FOREIGN KEY (goal_id)
        REFERENCES financial_goals(id)
);

CREATE TABLE notification_reviews (
    id TEXT PRIMARY KEY,
    package_name TEXT NOT NULL,
    parsed_amount INTEGER,
    parsed_type TEXT,
    parsed_account TEXT,
    parsed_date TEXT,
    review_status TEXT NOT NULL DEFAULT 'PENDING'
        CHECK (
            review_status IN (
                'PENDING',
                'ACCEPTED',
                'DISMISSED'
            )
        ),
    error_reason TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE TABLE sync_metadata (
    id TEXT PRIMARY KEY,
    entity_type TEXT NOT NULL,
    entity_id TEXT NOT NULL,
    sync_status TEXT NOT NULL,
    synced_at TEXT,
    updated_at TEXT NOT NULL,

    UNIQUE(entity_type, entity_id)
);

CREATE TABLE app_settings (
    key TEXT PRIMARY KEY,
    value TEXT,
    updated_at TEXT NOT NULL
);
```

---

# 7. Query Strategy

## 7.1 Account Balance

Saldo akun dihitung dari saldo awal dan transaksi yang belum dihapus.

```sql
SELECT
    a.id,
    a.name,
    a.initial_balance
    + COALESCE(
        SUM(
            CASE
                WHEN t.type = 'INCOME'
                    THEN t.amount
                WHEN t.type = 'EXPENSE'
                    THEN -t.amount
                ELSE 0
            END
        ),
        0
    )
    + COALESCE(
        (
            SELECT SUM(tg.amount)
            FROM transfer_groups tg
            WHERE tg.destination_account_id = a.id
              AND tg.deleted_at IS NULL
        ),
        0
    )
    - COALESCE(
        (
            SELECT SUM(tg.amount)
            FROM transfer_groups tg
            WHERE tg.source_account_id = a.id
              AND tg.deleted_at IS NULL
        ),
        0
    ) AS current_balance

FROM accounts a

LEFT JOIN transactions t
    ON t.account_id = a.id
    AND t.deleted_at IS NULL

WHERE a.deleted_at IS NULL

GROUP BY a.id;
```

Catatan: query ini merupakan rancangan awal. Implementasi produksi perlu diuji terhadap konsistensi tanggal, saldo awal, penyesuaian saldo, dan performa query.

## 7.2 Total Assets

```sql
SELECT SUM(account_balance)
FROM account_balance_view;
```

`account_balance_view` merupakan view konseptual yang perlu dibuat berdasarkan perhitungan saldo akun.

Total aset tidak menambahkan saldo Pocket atau Goal.

## 7.3 Budget Usage

```sql
SELECT
    b.id,
    b.amount AS budget_amount,
    COALESCE(SUM(t.amount), 0) AS total_expense,
    b.amount - COALESCE(SUM(t.amount), 0)
        AS remaining_budget

FROM budgets b

LEFT JOIN transactions t
    ON t.category_id = b.category_id
    AND t.type = 'EXPENSE'
    AND t.transaction_date >= b.start_date
    AND t.transaction_date <= b.end_date
    AND t.deleted_at IS NULL

WHERE b.deleted_at IS NULL

GROUP BY b.id;
```

## 7.4 Pocket Balance

```sql
SELECT
    p.id,
    p.name,

    COALESCE(
        SUM(
            CASE
                WHEN pt.type IN ('ALLOCATE', 'MOVE_IN')
                    THEN pt.amount
                WHEN pt.type IN ('WITHDRAW', 'MOVE_OUT')
                    THEN -pt.amount
                ELSE 0
            END
        ),
        0
    ) AS pocket_balance

FROM pockets p

LEFT JOIN pocket_transactions pt
    ON pt.pocket_id = p.id

WHERE p.deleted_at IS NULL

GROUP BY p.id;
```

---

# 8. Migration Strategy

Migration harus dijalankan secara berurutan dan memiliki versi.

Struktur:

```text
database/
├── migrations/
│   ├── 001_create_accounts.sql
│   ├── 002_create_categories.sql
│   ├── 003_create_transactions.sql
│   ├── 004_create_transfer_groups.sql
│   ├── 005_create_pockets.sql
│   ├── 006_create_pocket_transactions.sql
│   ├── 007_create_budgets.sql
│   ├── 008_create_financial_goals.sql
│   ├── 009_create_goal_contributions.sql
│   ├── 010_create_notification_reviews.sql
│   ├── 011_create_sync_metadata.sql
│   └── 012_create_app_settings.sql
│
└── migration_runner.rs
```

Ketentuan:

1. Migration yang sudah diterapkan tidak boleh diedit sembarangan.
2. Perubahan schema dibuat melalui migration baru.
3. Migration harus diuji pada database kosong dan database versi sebelumnya.
4. Foreign key harus diaktifkan pada setiap koneksi SQLite.
5. Migration yang gagal harus ditangani secara atomik.
6. Backup diperlukan sebelum perubahan yang berisiko mengubah data pengguna.

---

# 9. Database Testing

Pengujian database harus mencakup:

| ID | Skenario | Expected Result |
|---|---|---|
| DB-001 | Membuat account | Data tersimpan |
| DB-002 | Membuat transaction | Data tersimpan |
| DB-003 | Nominal transaksi nol | Ditolak |
| DB-004 | Nominal transaksi negatif | Ditolak |
| DB-005 | Account ID tidak valid | Ditolak |
| DB-006 | Category ID tidak valid | Ditolak |
| DB-007 | Transfer dua akun | Kedua saldo berubah konsisten |
| DB-008 | Transfer akun sama | Ditolak |
| DB-009 | Menghapus transaksi | Perhitungan saldo diperbarui |
| DB-010 | Membuat Pocket | Data tersimpan |
| DB-011 | Alokasi Pocket | Saldo Pocket bertambah |
| DB-012 | Penarikan Pocket melebihi saldo | Ditolak |
| DB-013 | Membuat Budget | Data tersimpan |
| DB-014 | Pengeluaran sesuai kategori | Budget terpakai |
| DB-015 | Pengeluaran melebihi Budget | Tetap tersimpan |
| DB-016 | Membuat Goal | Data tersimpan |
| DB-017 | Goal tanpa Pocket | Dapat dibuat |
| DB-018 | Goal dengan Pocket | Relasi tersimpan |
| DB-019 | Penghitungan total aset | Pocket dan Goal tidak dihitung ganda |
| DB-020 | Migration | Struktur database sesuai versi |

---

# 10. Open Decisions

Beberapa hal perlu difinalisasi sebelum database dianggap siap untuk production.

| ID | Topik | Rekomendasi Awal |
|---|---|---|
| DB-TBD-001 | Saldo awal | Disimpan sebagai opening balance dan tidak dianggap transaksi Income. |
| DB-TBD-002 | Penyesuaian saldo | Menggunakan adjustment entry yang dapat diaudit. |
| DB-TBD-003 | Biaya transfer | Dicatat sebagai Expense terpisah pada akun sumber. |
| DB-TBD-004 | Pocket funding | Alokasi harus berasal dari dana akun yang tersedia. |
| DB-TBD-005 | Goal contribution | Jika Goal terhubung ke Pocket, kontribusi harus mereferensikan aktivitas Pocket. |
| DB-TBD-006 | Budget overlap | Perlu aturan apakah kategori yang sama boleh memiliki periode bertumpuk. |
| DB-TBD-007 | Negative balance | Rekomendasi awal: saldo negatif tidak diizinkan untuk transfer manual. |
| DB-TBD-008 | Duplicate notification | Menggunakan kombinasi sumber, nominal, tanggal, dan referensi yang tersedia. |
| DB-TBD-009 | Soft delete | Menggunakan deleted_at untuk data yang perlu disinkronkan. |
| DB-TBD-010 | Database encryption | Evaluasi SQLCipher berdasarkan kebutuhan keamanan dan kompleksitas. |

---

# 11. Kesimpulan

Database CAWIS dirancang menggunakan SQLite dengan struktur relasional dan pemisahan entitas berdasarkan domain.

Keputusan penting dalam desain ini adalah:

1. Transfer dipisahkan dari Income dan Expense.
2. Pocket menggunakan ledger alokasi tersendiri.
3. Goal dapat berdiri sendiri atau terhubung dengan Pocket.
4. Budget menghitung pengeluaran berdasarkan kategori dan periode.
5. Total aset hanya dihitung dari Account.
6. Cloud Sync menggunakan metadata terpisah dari data utama.

**Status: Draft — Menunggu Finalisasi Aturan Bisnis dan Validasi ERD.**