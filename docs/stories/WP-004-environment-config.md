# WP-004：環境設定

> **EPIC：** EPIC-01 Foundation & Bootstrap
> **Story Points：** 2 | **Wave：** 2 | **前置依賴：** WP-001 | **狀態：** ⬜ Pending

## 摘要

建立環境變數抽象層，透過 `--dart-define` 注入 Supabase URL / anon key，確保敏感資訊不寫死在程式碼中。

## 主要檔案

- `lib/app/config/env.dart` — 環境變數存取（Supabase URL/Key、環境名稱）
- `lib/app/config/constants.dart` — 應用全域常數（minEventDuration、timeSlotSnap、defaultCategoryColors）
- `.env.example` — 本地開發設定模板
- `.gitignore` — 排除 .env 相關檔案
- `docs/development/SETUP.md` — 啟動指令說明

## 關鍵實作細節

### Env 類別
```dart
static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
static const String environment = String.fromEnvironment('APP_ENV', defaultValue: 'dev');

static bool get isDev => environment == 'dev';
static bool get isProd => environment == 'prod';

static void validate() { /* 檢查必要環境變數 */ }
```

### AppConstants
```dart
static const int minEventDurationMinutes = 60;
static const int timeSlotSnapMinutes = 60;
static const List<String> defaultCategoryColors = ['#4F46E5', ...];
```

## 啟動指令

```bash
# Web (dev)
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://xxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyxxx \
  --dart-define=APP_ENV=dev \
  --web-renderer canvaskit
```

## 驗收標準

- [ ] `Env.supabaseUrl` / `Env.supabaseAnonKey` 透過 `--dart-define` 注入
- [ ] `Env.validate()` 在 dev mode 時提供明確錯誤訊息
- [ ] `.env` 相關檔案已加入 `.gitignore`
- [ ] `AppConstants` 定義完成
- [ ] `docs/development/SETUP.md` 記錄啟動指令

詳見 `docs/epics/EPIC-01-IMPLEMENTATION-PLAN.md` 的 WP-004 章節。
