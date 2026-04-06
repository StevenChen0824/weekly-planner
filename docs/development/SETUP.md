# Development Setup Guide

## Prerequisites

- Flutter SDK `>=3.5.0` (check with `flutter --version`)
- Dart SDK `>=3.5.0`
- A Supabase project (dev environment)

---

## 1. Install Dependencies

```bash
flutter pub get
```

---

## 2. Code Generation

Run once after cloning, and any time you modify `@freezed` or `@riverpod` classes:

```bash
# One-time build
dart run build_runner build --delete-conflicting-outputs

# Watch mode (recommended during active development)
dart run build_runner watch --delete-conflicting-outputs
```

---

## 3. Running the App

All sensitive values are injected at build time via `--dart-define`. Never hard-code them.

### Web (Chrome)
```bash
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key \
  --dart-define=APP_ENV=dev
```

### iOS
```bash
flutter run -d ios \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key \
  --dart-define=APP_ENV=dev
```

### Android
```bash
flutter run -d android \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key \
  --dart-define=APP_ENV=dev
```

---

## 4. Running Tests

```bash
# All tests
flutter test

# With coverage report
flutter test --coverage

# Static analysis
flutter analyze
```

---

## 5. Web Production Build

```bash
flutter build web --release \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key \
  --dart-define=APP_ENV=prod
```

---

## Known Limitations

### Web: localStorage (not Secure Enclave)

On Flutter Web, `flutter_secure_storage` uses `window.localStorage` rather than
a native Keychain/Keystore. This means:

1. **Session tokens are stored in browser localStorage** — accessible by any JavaScript
   running on the same origin. An XSS vulnerability could expose the token.
   For this MVP (anonymous auth, no sensitive personal data beyond the schedule),
   this risk is acceptable.

2. **Clearing browser storage permanently loses anonymous data** — if a web user
   clears their browser's site data, their anonymous Supabase session is gone and
   their data cannot be recovered. There is no account to recover from.
   Consider prompting users to upgrade to a registered account to protect their data.

### Supabase Anon Key in Web Bundle

The `SUPABASE_ANON_KEY` is compiled into the JavaScript bundle and visible via
browser dev tools. This is by design — the anon key is a public identifier.
Actual data security is enforced by Supabase Row Level Security (RLS) policies
on the server side.

---

## Supabase Setup

Ensure the following is applied to your Supabase project (see `docs/architecture/DB_SCHEMA.md`):

1. Run the migration SQL in order (see DB_SCHEMA.md §24)
2. Enable Anonymous Auth in Supabase Dashboard → Authentication → Providers
3. Verify RLS is enabled on all tables
