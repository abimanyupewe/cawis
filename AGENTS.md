# AGENTS.md — Cawis

Flutter app scaffold for CAWIS (personal finance tracker). Currently a fresh counter
app (`lib/main.dart`); the real product is specified in `dev/` and not yet implemented.

## Gotchas

- All UI/test imports use `package:material_ui/material_ui.dart`, **not**
  `package:flutter/material.dart`. The project depends on the `material_ui` package
  instead of `flutter/material`; keep this in new widgets and tests.
- Dart SDK ^3.14.2: dot shorthands are used (`.fromSeed(...)`, `MainAxisAlignment.center`
  written as `.center`). Keep the style consistent with `lib/main.dart`.
- `analysis_options.yaml` excludes `build/`, `android/`, and `web/` from analysis.
- The working directory has no `.git`; don't rely on git history.
- `test/widget_test.dart` smoke-tests the counter in `lib/main.dart`; update it if you
  replace the home screen.

## Commands

```bash
flutter pub get                                   # setup
flutter analyze                                   # lints (uses flutter_lints)
flutter test                                      # all tests
flutter test test/widget_test.dart                # single file
flutter test --plain-name "Counter increments"    # single test by name
flutter run -d chrome                             # web (android/ and web/ are the only platforms)
```

## Docs in `dev/`

Indonesian-language spec documents describe the intended architecture
(features, Flutter layers, Rust core engine, Kotlin notification parser, local DB,
sync protocol). Treat them as design target, not existing code — do not assume
those modules/directories exist yet.

- `dev/ENDPOINTS.md` — backend API contract: base URL `https://cawis-backend-coral.vercel.app/api/v1`
  (local `http://localhost:3000`), success `{data, meta:{request_id}}`, error
  `{error:{code,message,request_id,details}}`, endpoints for auth/users/sync push/pull.
- `dev/…PRD…`, `dev/…SRS…`, `dev/…SDD…`, `dev/Database Design…` — requirements,
  Flutter architecture, DB schema/tables/constraints.
