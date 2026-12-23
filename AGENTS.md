# AGENTS.md — Cawis

CAWIS (personal finance tracker) — Flutter app, Android + web. Product specs live in
`dev/`; progress per phase is tracked in `dev/progres.md`.

## Workflow

- Work is split into phases, one branch per phase (list/status in `dev/progres.md`).
- **Never commit or merge.** The user handles all git commits/merges. Only edit files on
  the current branch and update `dev/progres.md` at the end of each phase.
- Update `dev/progres.md` (status, branch, date, decisions, files, analyze/test result)
  whenever a phase starts or finishes.

## Stack / conventions

- UI: **Forui** (`forui`) for widgets + `material_ui` for base/platform. Import
  `package:material_ui/material_ui.dart`, **not** `package:flutter/material.dart`.
  Wrap content in `FTheme` (see `lib/main.dart`); Forui localizations are configured
  in `MaterialApp.router`.
- State: `flutter_riverpod` (`ProviderScope` at root, `ConsumerWidget`).
- Routing: `go_router`, defined in `lib/core/router/app_router.dart`.
- Local DB (Fase 1+): SQLite via `drift` + `drift_dev`/`build_runner`. DateTime columns
  are stored as ISO 8601 TEXT (`build.yaml`); run `dart run build_runner build` after
  table changes and keep `app_database.g.dart` in sync.
- Domain business rules live in pure services (`lib/domain/services/`); repositories
  validate write constraints with `FinancialValidators`, and Drift enforces DB CHECK/FK
  constraints. Default categories are seeded on DB create (`infrastructure/database/seed.dart`).
- DI providers: `lib/core/di/providers.dart` (database + repository providers) and
  `lib/core/di/use_case_providers.dart` (application use cases).
- Presentation uses future providers in `lib/presentation/state_providers.dart`; after
  any write call `invalidateFinanceData(ref)` then navigate. UI text is English for now.
- Routes are centralized in `lib/core/router/app_router.dart`: shell tabs
  `/dashboard`, `/transactions`, `/accounts`, `/categories`; forms/details/pockets live
  outside the shell. Splash redirects to `/dashboard`.
- Dashboard summary lives in `lib/application/services/dashboard_summary.dart`; pocket
  balances are never added to total assets. Hide-balance preference is stored in
  `app_settings` under `hide_balance` (`lib/presentation/state_providers.dart`).
- Budget/goal progress helpers live in `lib/application/services/budget_summary.dart` and
  `goal_summary.dart`; budget periods are normalized to local day start/end UTC in
  `budget_use_cases.dart`. Dashboard links to `/budgets` and `/goals`.
- Clean architecture folders: `lib/domain` (entities/contracts, no Flutter/DB/network
  imports), `lib/application` (use cases/services/dto), `lib/infrastructure`
  (repositories, Drift, network, native), `lib/presentation` (pages/widgets/providers),
  `lib/core` (theme, router, assets, DI, errors). Business logic first in Dart; Rust
  core is a late optional phase.
- Dart SDK ^3.14.2: dot shorthands (`.fromSeed`, `.center`) are used. Follow existing style.

## Config / env

- Compile-time config only (`--dart-define-from-file`), no `flutter_dotenv`.
  `lib/core/config/app_config.dart` reads `APP_ENV`, `API_BASE_URL`, `ENABLE_SYNC`.
- Copy `env/development.example.json` to `env/development.json` (gitignored) and run
  `flutter run --dart-define-from-file=env/development.json`. Defaults target local
  `http://localhost:3000/api/v1`.
- Never put secrets (API keys, passwords, tokens) in env files or Dart defines — they
  can be extracted from the built app. Keep secrets on the backend; runtime tokens go
  in secure storage.

## Assets

- Registered in pubspec: `assets/ilustrasi/` (5 mascot images) and `assets/logo/`.
- Reference paths via `lib/core/assets.dart` (`Assets.*`), never raw strings.
- Logo (`Assets.logo`): splash screen + app icon only (`flutter_launcher_icons` config
  in pubspec; regenerate with `dart run flutter_launcher_icons`). Android splash uses
  `android/app/src/main/res/drawable/launch_logo.png` + `values-v31/styles.xml`.
- Mascot illustrations: onboarding pages + relevant empty/review/security screens.

## Commands

```bash
flutter pub get
dart run build_runner build       # after changing Drift tables/annotations
dart run flutter_launcher_icons    # after changing logo
flutter analyze
flutter test
flutter test test/widget_test.dart
flutter test --plain-name "splash renders logo"
flutter run -d chrome              # android/ and web/ are the only platforms
flutter run -d chrome --dart-define-from-file=env/development.json
```

`analysis_options.yaml` excludes `build/`, `android/`, `web/`. The repo may not have
committed history; don't rely on git log.

## Docs in `dev/`

Indonesian specs describe the target architecture (PRD, SRS, SDD, DB design) — not all
modules exist yet. Follow them for features, DB tables/constraints, and business rules.
`dev/ENDPOINTS.md` is the backend API contract (base
`https://cawis-backend-coral.vercel.app/api/v1`, local `http://localhost:3000`,
responses `{data, meta}` / `{error:{code,message,request_id,details}}`).
