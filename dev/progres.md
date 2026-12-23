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
| 1 | `feat/phase-1-domain-data` | Belum | Entities/enums/contracts, Drift schema + seed kategori, repository impl, unit test aturan bisnis |
| 2 | `feat/phase-2-transactions` | Belum | Use case + UI Account, Category, Transaction (income/expense/transfer, riwayat/cari/filter) |
| 3 | `feat/phase-3-dashboard-pockets` | Belum | Dashboard, ringkasan laporan, Pocket + alokasi/pindah dana |
| 4 | `feat/phase-4-budgets-goals` | Belum | Budget (periode, progress, peringatan) & Financial Goals |
| 5 | `feat/phase-5-reports-security` | Belum | Onboarding (5 ilustrasi maskot), laporan/analitik, settings, hide balance, PIN/biometrik |
| 6 | `feat/phase-6-notification-tracking` | Belum | Kotlin notification listener + parser + duplicate detection + layar review |
| 7 | `feat/phase-7-cloud-sync` | Belum | Auth + sync push/pull sesuai `dev/ENDPOINTS.md` |
| 8 | `feat/phase-8-rust-core` (opsional) | Belum | Crate Rust `cawis_core` + `flutter_rust_bridge` |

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
