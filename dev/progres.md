# Progres Pengembangan CAWIS

Catatan progres per fase. Satu fase = satu branch. Commit/merge dilakukan manual oleh pemilik repo.

## Keputusan teknis

- UI: Forui (`forui`) untuk widget utama + `material_ui` untuk kebutuhan dasar/platform.
- State management: `flutter_riverpod`.
- Routing: `go_router`.
- Database lokal: SQLite via `drift` (+ `drift_dev`, `build_runner`).
- Logika bisnis dulu di Dart (domain/application); Rust core ditunda ke fase opsional.
- Aset: `assets/ilustrasi/` (5 maskot, untuk onboarding & empty/review/security state) dan `assets/logo/Model 2@1x.png` (hanya splash & ikon aplikasi).
- Commit/merge tidak dilakukan otomatis oleh agent.

## Status fase

| Fase | Branch | Status | Ringkasan |
|---|---|---|---|
| 0 | `chore/phase-0-foundation` | Selesai (menunggu review/merge) | Fondasi clean architecture, dependency, tema Forui, router, splash, ikon, aset, progres.md |
| 1 | `feat/phase-1-domain-data` | Selesai (menunggu review/merge) | Entities/enums/contracts, Drift schema + seed kategori, repository impl, unit test aturan bisnis |
| 2 | `feat/phase-2-transactions` | Selesai (menunggu review/merge) | Use case + UI Account, Category, Transaction (income/expense/transfer, riwayat/cari/filter) |
| 3 | `feat/phase-3-dashboard-pockets` | Selesai (menunggu review/merge) | Dashboard (total saldo, income/expense per bulan, overview, pockets, recent transactions) + Pocket (alokasi/withdraw/move/riwayat) |
| 4 | `feat/phase-4-budgets-goals` | Selesai (menunggu review/merge) | Budget (periode, progress, peringatan, overbudget tetap boleh) & Financial Goals (target, deadline, pocket opsional, kontribusi, auto-complete) |
| 5 | `feat/phase-5-reports-security` | Selesai (menunggu review/merge) | Onboarding (5 ilustrasi maskot), laporan bulanan, Profile/settings, hide balance, PIN/biometrik |
| 6 | `feat/phase-6-notification-tracking` | Selesai (menunggu review/merge) | Android notification listener, Dart parser, deteksi duplikat, antrean aman, layar review |
| 7 | `feat/phase-7-cloud-sync` | Dalam pengerjaan | Login/register, secure token storage, Drift sync metadata, push/pull, cursor, konflik, dan kontrol Cloud Sync |
| 8 | `feat/phase-8-rust-core` (opsional) | Dalam pengerjaan | Crate Rust `cawis_core` + `flutter_rust_bridge`; migrasi kalkulasi keuangan ke Rust |

## Perbaikan Splash, Onboarding & Auth (`fix/onboarding-splash-auth`)

Tanggal: 2026-12-24

Yang dikerjakan:
- Splash manual Flutter (`lib/presentation/splash/splash_page.dart`) dan aset splash manual Android (`drawable/launch_logo.png`) dihapus.
- `flutter_native_splash` ditambahkan sebagai dependency dan dikonfigurasi di `pubspec.yaml` (putih + logo, termasuk Android 12, light/dark, dan web). `lib/main.dart` memanggil `FlutterNativeSplash.preserve`; `lib/presentation/splash/bootstrap_page.dart` membaca status onboarding/PIN lalu memanggil `FlutterNativeSplash.remove()` setelah route dipilih.
- Onboarding 5 slide kini auto-advance tiap 4 detik untuk slide 1–4, berhenti di slide terakhir, timer reset saat pindah manual, pause saat aplikasi background, dan dibatalkan saat dispose/Skip/Start Now.
- Auth Cloud Sync dirapikan: `lib/application/services/auth_validator.dart` (email, password 8–128, konfirmasi password), `FTextField.password` dengan toggle visibilitas, validasi sebelum request, pemetaan error 401/409, dan `CloudApiException` publik di `lib/core/errors/cloud_api_exception.dart`.
- Tests: `test/widget_test.dart` diperbarui untuk bootstrap tanpa splash Flutter + auto-advance onboarding; `test/application/auth_validator_test.dart` ditambahkan.

Verifikasi:
- `flutter analyze`: No issues found.
- `flutter test`: 47 test lulus.
- `flutter build apk --release --split-per-abi`: berhasil; `app-arm64-v8a-release.apk` ±25.7 MB, `armeabi-v7a` ±23.5 MB, `x86_64` ±27.2 MB (dibanding `app-debug.apk` 227 MB).

Catatan:
- Belum ada git commit/merge (dilakukan pemilik repo).
- `env/development.json` lokal masih `ENABLE_SYNC=false`; login/register Cloud Sync baru tampil setelah `ENABLE_SYNC=true` dan rebuild. Belum diuji terhadap backend live.
- PIN/biometrik tetap lokal dan tidak ikut Cloud Sync secara sengaja.

## Fase 4 — Budget & Financial Goals (`feat/phase-4-budgets-goals`)

Tanggal: 2026-12-23

Yang dikerjakan:
- Application use cases:
  - `lib/application/use_cases/budget_use_cases.dart`: Create/Update/Delete Budget; normalisasi periode start/end ke batas hari UTC; validasi nominal, rentang tanggal, kategori EXPENSE aktif (via repository).
  - `lib/application/use_cases/goal_use_cases.dart`: Create/Update/Archive/Delete Goal + AddGoalContribution; validasi nama/target/amount, tolak kontribusi untuk goal terarsip, auto-set status `COMPLETED` saat target tercapai.
- Pure service: `lib/application/services/budget_summary.dart` (`BudgetProgress`: remaining, usage, percent, health safe/warning ≥80%/exceeded) dan `goal_summary.dart` (`GoalProgress`: progress, remaining, achieved, effectiveStatus).
- Providers: `create/update/deleteBudgetProvider`, `create/update/archive/deleteGoalProvider`, `addGoalContributionProvider`; `budgetsProvider`, `budgetProgressProvider`, `goalsProvider`, `goalProgressProvider`; semua ikut di-invalidate di `invalidateFinanceData`.
- UI:
  - Budget (`lib/presentation/budgets/`): daftar budget dengan progress bar, sisa/over, persentase, indikator kesehatan; form create/edit (kategori expense, nominal, periode, hapus dengan konfirmasi).
  - Goals (`lib/presentation/goals/`): daftar goal + progress/status/deadline; detail dengan info target, kontribusi, sisa, pocket terhubung, progress bar; form create/edit (deadline opsional + clear, pocket opsional); form tambah kontribusi; archive & delete.
  - Dashboard: tambah section **Budgets** dan **Financial Goals** (maks 3 + See all) di `lib/presentation/dashboard/dashboard_page.dart`; total aset tetap hanya saldo akun.
- Router menambah `/budgets`, `/budgets/new`, `/budgets/:id/edit`, `/goals`, `/goals/new`, `/goals/:id`, `/goals/:id/edit`, `/goals/:id/contribute`.
- Tests: `test/application/budget_goal_use_cases_test.dart` (validasi budget, spent periode, overbudget tetap tercatat, health, goal kontribusi & auto-complete, archive/missing pocket), `test/presentation/budget_goal_form_test.dart`, seluruh test lama tetap lulus.

Verifikasi:
- `flutter analyze`: No issues found.
- `flutter test`: 38 test lulus.

Catatan:
- Belum ada `git commit`/`merge` (dilakukan pemilik repo).
- Notifikasi pencapaian goal (FR-GOL-007) belum ada; status `Completed` sudah dihitung otomatis, notifikasi menyusul di Fase 6.
- Goal yang terhubung pocket tidak menambah total aset; kontribusi goal belum memindahkan dana pocket secara otomatis.

## Fase 7 — Cloud Sync (`feat/phase-7-cloud-sync`)

Tanggal mulai: 2026-12-23

Ruang lingkup: autentikasi opsional, token di secure storage, sync push/pull dengan idempotency/cursor/revision sesuai dev/ENDPOINTS.md, serta metadata lokal dan status konflik.

Progress 2026-12-23:
- Secure storage untuk access/refresh token dan rotasi refresh; password tidak disimpan. Sign out menghapus sesi lokal walau request logout gagal.
- Cloud Sync page dengan login/register, enable/disable, sync manual, dan retry gagal yang secara eksplisit memakai nilai lokal.
- Metadata sync menyimpan server revision/error; migrasi schema v1 ke v2. Trigger menandai perubahan lokal pada sembilan entity contract dan menahan push ulang saat pull menerapkan remote.
- Push batch (maksimal 100) memakai operation ID dan idempotency key deterministik; pull menerapkan cursor per halaman dalam transaksi. Konflik/reject mempertahankan nilai lokal dan masuk SYNC_FAILED.
- Batas kontrak: payload API kategori tidak membawa icon/color, dan account tidak membawa archive state; field tersebut tidak ikut tersinkron.

Verifikasi: Drift codegen berhasil, `dart analyze` tanpa issue, dan `git diff --check` bersih. Belum ada tes integrasi terhadap backend.

## Fase 8 — Rust Core (`feat/phase-8-rust-core`)

Tanggal mulai: 2026-12-23

Ruang lingkup awal: Rust Core tertanam di aplikasi Flutter melalui `flutter_rust_bridge`. Flutter tetap menangani UI/orchestration; Rust menangani logic inti. Backend cloud tetap API terpisah.

Progress:
- Integrasi crate `rust/cawis_core` dan bridge FRB 2.13.0.
- Kalkulasi saldo akun, saldo pocket, pengeluaran budget, dan total aset dipindahkan ke Rust. Repository Drift dan dashboard memakai façade bridge.
- Validasi amount, budget, transfer, pocket withdrawal, goal target, referensi transaksi, serta normalisasi teks wajib/opsional dijalankan melalui Rust Core pada Android.
- Ada fallback Dart untuk web dan test tanpa runtime native Rust.
- CRUD/persistence Drift, validasi relasi lain, parser notifikasi, cloud sync, dan Web/WASM masih belum dipindahkan ke Rust.
- Build Android debug berhasil; `cargo check` dan `dart analyze` bersih.

## Fase 6 — Notification Tracking (`feat/phase-6-notification-tracking`)

Tanggal mulai: 2026-12-23

Yang dikerjakan:
- Android NotificationCaptureService menerima notifikasi melalui Notification Access; MainActivity menyediakan MethodChannel untuk status/Settings dan EventChannel untuk event.
- Notifikasi OTP, autentikasi, PIN, CVV, dan password difilter native sebelum diteruskan. Event transaksi yang menunggu Flutter dienkripsi AES-GCM dengan kunci Android Keystore, antrean dibatasi 100 event, lalu baru dihapus setelah Flutter selesai memprosesnya. Teks mentah tidak masuk database review.
- Parser Dart mengenali nominal IDR/Rupiah berlabel mata uang dan kata transaksi income/expense. Hasil dengan tipe/nominal tidak pasti, atau tanpa tepat satu account aktif, masuk notification_reviews.
- Transaksi yang cukup pasti dibuat lewat CreateTransaction, bertipe NOTIFICATION, dan membawa external reference fingerprint untuk mencegah pengulangan. Event diproses serial.
- Profile mendapat halaman Automatic Tracking untuk status/izin dan daftar review. Pengguna bisa mengisi amount, tipe, account, menyimpan sebagai transaksi, atau mengabaikan review.
- Repository NotificationReviewRepository, provider DI/state, rute /tracking, /tracking/reviews, dan /tracking/reviews/:id.
- Tests test/application/notification_tracking_test.dart: expense parsing, OTP ignored, auto-save, duplicate event, dan review item.

Verifikasi:
- flutter analyze: No issues found.
- flutter test: 43 test lulus.
- flutter build apk --debug: berhasil.
- git diff --check: bersih.

Catatan:
- Belum ada git commit/merge (dilakukan pemilik repo).
- Belum diuji pada perangkat Android fisik dengan Notification Access dan notifikasi bank/e-wallet nyata. Parser generik ini tidak menjamin kompatibilitas format provider tertentu; validasi perangkat dan provider perlu dilakukan.
- Sistem hanya auto-save jika ada tepat satu account aktif; kondisi lain masuk review. Kategori tidak ditebak otomatis.
- Antrean event native dibatasi 100 notifikasi; event lebih lama dibuang jika aplikasi lama tidak dibuka.

## Fase 5 — Reports & Security (`feat/phase-5-reports-security`)

Tanggal: 2026-12-23

Yang dikerjakan:
- Onboarding 5 halaman memakai ilustrasi maskot, navigasi next/skip, dan status selesai tersimpan di `app_settings`; splash mengarahkan pengguna baru ke onboarding.
- Laporan bulanan (`lib/application/services/report_calculator.dart`, `lib/presentation/reports/reports_page.dart`): income, expense, cashflow, distribusi expense per kategori, ringkasan 6 bulan, dan perbandingan bulan sebelumnya. Transfer internal dikecualikan; nominal mengikuti hide balance.
- Profile sebagai akses ke pengaturan hide balance, PIN, biometrik, accounts, categories, budgets, reports, dan informasi penyimpanan lokal/sync.
- PIN 4–6 digit memakai Argon2id (19 MiB, 2 iterasi, paralelisme 1); PIN/hash tidak pernah menyimpan plaintext. Hash SHA-256 lama tetap bisa diverifikasi dan otomatis di-upgrade setelah unlock berhasil. Layar lock muncul saat startup dan setelah aplikasi kembali dari background.
- Database Android dienkripsi dengan SQLite3MultipleCiphers. Kunci acak 256-bit disimpan melalui Android Keystore (`flutter_secure_storage`); database lama dienkripsi lewat salinan sementara dan baru dihapus setelah hasilnya diverifikasi.
- Biometric unlock memakai `local_auth`; opsi hanya aktif bila PIN sudah dibuat dan perangkat melaporkan dukungan. Android menggunakan `FlutterFragmentActivity` dan permission `USE_BIOMETRIC`.
- Router menjaga onboarding untuk pengguna baru serta mengarahkan pengguna dengan PIN ke lock sebelum halaman lain.
- Update `test/widget_test.dart` untuk menandai onboarding selesai pada skenario splash menuju dashboard.

Verifikasi:
- `flutter analyze`: No issues found.
- `flutter test`: 41 test lulus (termasuk verifikasi Argon2id, upgrade hash lama, dan migrasi database terenkripsi).
- `flutter build apk --debug`: berhasil.
- `git diff --check`: bersih.

Catatan:
- Belum ada `git commit`/`merge` (dilakukan pemilik repo).
- Argon2id memakai baseline OWASP; PIN 4–6 digit tetap memiliki ruang tebak kecil.
- Enkripsi database diterapkan pada build native Android. `flutter build web` gagal karena implementasi DB mengimpor `drift/native.dart`/`dart:ffi`; web tidak memiliki database terenkripsi dan sebelumnya juga belum dapat build dengan koneksi DB ini.
- Android Auto Backup dimatikan agar file DB dan kunci Keystore tidak dipulihkan secara terpisah; backup aplikasi perlu dirancang bersama cloud sync.
- Biometrik hanya menambah jalur unlock lokal; PIN tetap tersedia sebagai fallback.

## Fase 3 — Dashboard & Pocket (`feat/phase-3-dashboard-pockets`)

Tanggal: 2026-12-23

Yang dikerjakan:
- Application: `lib/application/use_cases/pocket_use_cases.dart` (Create/Update/Archive Pocket, Allocate, Withdraw, Move) dan `lib/application/services/dashboard_summary.dart` (`DashboardCalculator.incomeExpense`, `DashboardSummary`).
- Provider use case pocket di `lib/core/di/use_case_providers.dart`; provider baru di `lib/presentation/state_providers.dart`: `pocketsProvider`, `pocketBalancesProvider`, `pocketHistoryProvider`, `hideBalanceProvider`, `dashboardSummaryProvider`; `invalidateFinanceData` ikut meng-invalidate semua data pocket/dashboard.
- Dashboard (`lib/presentation/dashboard/dashboard_page.dart`): sapaan + tanggal, **Total Balance** akun aktif (Pocket tidak ditambahkan ke aset), **Income & Expense** per bulan dengan navigasi bulan + bar overview, **Financial Overview** (net bulan), **My Pockets** (maks 3 + lihat semua), **Recent Transactions** (gabungan transaksi & transfer, 5 terbaru), tombol hide/show saldo yang disimpan di `app_settings` key `hide_balance`.
- Pocket pages (`lib/presentation/pockets/`): daftar active/archived + saldo, detail + riwayat alokasi, form create/edit, arsipkan, aksi Allocate/Withdraw/Move dengan validasi saldo & pocket aktif.
- Shell bottom nav 4 tab: Dashboard, Transactions, Accounts, Categories (`lib/presentation/shell/app_shell.dart`); splash diarahkan ke `/dashboard`.
- Router menambah `/dashboard`, `/pockets`, `/pockets/new`, `/pockets/:id`, `/pockets/:id/edit`, `/pockets/:id/allocate`, `/pockets/:id/withdraw`, `/pockets/:id/move`.
- Tests: `test/application/pocket_use_cases_test.dart`, `test/application/dashboard_summary_test.dart` (kalkulasi periode, total aset tanpa akun arsip & pocket), `test/presentation/pocket_form_test.dart`, update `test/widget_test.dart` (splash → dashboard).

Verifikasi:
- `flutter analyze`: No issues found.
- `flutter test`: 33 test lulus.

Catatan:
- Belum ada `git commit`/`merge` (dilakukan pemilik repo).
- Financial Goals belum ditampilkan (belum ada data goal sampai Fase 4); Budget/Goals menyusul.
- Hide balance baru disimpan di settings lokal; dipakai penuh di Fase 5.

## Fase 2 — Transaksi & Akun (`feat/phase-2-transactions`)

Tanggal: 2026-12-23

Yang dikerjakan:
- Application use cases (`lib/application/use_cases/`): akun (create/update/archive), kategori (create/update/delete dengan guard kategori terpakai), transaksi (create/update/delete + validasi kategori harus sesuai tipe & akun aktif), transfer (create/update/delete + validasi akun aktif/beda akun).
- Provider use case di `lib/core/di/use_case_providers.dart`.
- Presentation (Forui + Riverpod):
  - Shell dengan bottom navigation: Transactions, Accounts, Categories (`lib/presentation/shell/app_shell.dart`).
  - Accounts: daftar + saldo, detail akun dengan riwayat transaksi/transfer, form create/edit, arsipkan (`lib/presentation/accounts/`).
  - Categories: daftar per tipe, form create/edit, hapus dengan konfirmasi & proteksi kategori terpakai (`lib/presentation/categories/`).
  - Transactions: riwayat gabungan transaksi + transfer, cari, filter tipe/akun/kategori/rentang tanggal, form income/expense create/edit/delete, form transfer create/edit/delete (`lib/presentation/transactions/`).
  - Splash auto-navigate ke `/transactions` setelah 800ms (nanti diganti cek onboarding di Fase 5).
  - Router `go_router` diperluas (`/transactions`, `/transactions/new`, `/transactions/:id/edit`, `/transfer/new`, `/transfer/:id/edit`, `/accounts`, `/accounts/new`, `/accounts/:id`, `/accounts/:id/edit`, `/categories`, `/categories/new`, `/categories/:id/edit`).
- Helper format Rupiah (`lib/core/utils/currency.dart`), dialog konfirmasi/pesan & label enum (`lib/presentation/widgets/`).
- Repository transfer `create` sekarang `insertOnConflictUpdate` agar update transfer dengan id sama berfungsi.
- Tests: `test/application/use_cases_test.dart`, `test/presentation/transaction_form_test.dart`, update `test/widget_test.dart` (navigasi splash ke shell transaksi).

Verifikasi:
- `flutter analyze`: No issues found.
- `flutter test`: 28 test lulus.

Catatan:
- Belum ada `git commit`/`merge` (dilakukan pemilik repo).
- Kategori default masih bisa dihapus bila belum dipakai transaksi (sesuai aturan PRD).
- Dashboard/Pocket/Budget/Goal belum ada (fase berikutnya); tab saat ini 3 (Transactions/Accounts/Categories).

## Fase 1 — Domain & Data (`feat/phase-1-domain-data`)

Tanggal: 2026-12-23

Yang dikerjakan:
- Dependency: `uuid` ditambahkan.
- Domain: entities (Account, Category, Transaction, TransferGroup, Pocket, PocketTransaction, Budget, FinancialGoal, GoalContribution, NotificationReview, SyncMetadata, AppSetting) dan enums di `lib/domain/enums/`.
- Contracts: `AccountRepository`, `CategoryRepository`, `TransactionRepository`, `TransferRepository`, `PocketRepository`, `BudgetRepository`, `FinancialGoalRepository`, `AppSettingsRepository` di `lib/domain/contracts/`.
- Pure services: `FinanceCalculator` (saldo akun, total aset, saldo pocket, pemakaian budget, progress goal) dan `FinancialValidators` (nominal, transfer, withdraw pocket, budget, target goal).
- Infrastructure Drift: 12 tabel sesuai Database Design (`lib/infrastructure/database/tables.dart`), constraint CHECK/FK/index, `build.yaml` (`store_date_time_values_as_text: true`), `AppDatabase` (file & memory), seed 13 kategori default (8 expense, 5 income).
- Repository implementations Drift di `lib/infrastructure/repositories/` + mapper, dan provider DI di `lib/core/di/providers.dart`.
- Tests: `test/domain/finance_calculator_test.dart`, `test/domain/financial_validators_test.dart`, `test/infrastructure/database_test.dart` (seed, saldo/transfer/soft delete, pocket move, budget, goal, settings, constraint DB).
- Codegen: `dart run build_runner build` menghasilkan `lib/infrastructure/database/app_database.g.dart`.
- `AGENTS.md` ditambah catatan Drift/build_runner & DI.

Verifikasi:
- `flutter analyze`: No issues found.
- `flutter test`: 21 test lulus.

Catatan:
- Belum ada `git commit`/`merge` (dilakukan pemilik repo).
- `NotificationReview` & `SyncMetadata` baru entity + tabel; repository-nya menyusul di Fase 6/7.
- `sqlite3_flutter_libs` masih versi `0.6.0+eol`; pertimbangkan pengganti sebelum build Android final.

## Fase 0 — Fondasi (`chore/phase-0-foundation`)

Tanggal: 2026-12-23

Yang dikerjakan:
- Dependency ditambahkan di `pubspec.yaml`: `forui`, `flutter_riverpod`, `go_router`, `drift`, `sqlite3_flutter_libs`, `path_provider`, `path`; dev: `drift_dev`, `build_runner`, `flutter_launcher_icons`.
- Struktur clean architecture: `lib/core/` (assets, theme, router), `lib/domain/`, `lib/application/`, `lib/infrastructure/`, `lib/presentation/`.
- `lib/main.dart`: `ProviderScope` + `CawisApp` dengan `MaterialApp.router`, `FTheme`, dan `FLocalizations`.
- Splash screen logo (`lib/presentation/splash/splash_page.dart`) di route `/`.
- Aset didaftarkan di pubspec (`assets/ilustrasi/`, `assets/logo/`) dan konstanta path di `lib/core/assets.dart`.
- Logo dipakai untuk ikon Android & web via `flutter_launcher_icons`; splash native Android memakai logo (`launch_logo.png`, `launch_background.xml`, `values-v31/styles.xml`).
- `test/widget_test.dart` diubah menjadi smoke test splash (logo tampil).
- Konfigurasi env compile-time: `lib/core/config/app_config.dart` (`APP_ENV`, `API_BASE_URL`, `ENABLE_SYNC` via `String/bool.fromEnvironment`), `env/development.example.json`, `test/core/config/app_config_test.dart`; file `env/*.json` asli di-ignore `.gitignore`. Tanpa `flutter_dotenv`.
- `AGENTS.md` diperbarui dengan stack & workflow baru.

Verifikasi:
- `flutter analyze`: No issues found.
- `flutter test`: 2 test lulus.
- `dart run flutter_launcher_icons`: sukses generate ikon Android & web.

Catatan:
- `sqlite3_flutter_libs` versi yang terpasang `0.6.0+eol` (dirilis sebagai EOL); evaluasi pengganti sebelum Fase 1 jika perlu.
- Belum ada `git commit`/`merge` (dilakukan pemilik repo).
- Nama file aset mengandung spasi dan `@`; path dirujuk lewat `Assets.*` agar konsisten.
