# WP-006：Supabase 連線初始化

> **EPIC：** EPIC-01 Foundation & Bootstrap
> **Story Points：** 2 | **Wave：** 3 | **前置依賴：** WP-004 | **狀態：** ⬜ Pending

## 摘要

封裝 Supabase 初始化邏輯，提供 `SupabaseService` 作為 Supabase client 的單一存取點，確保所有 datasource 透過此 service 取得 client。

## 主要檔案

- `lib/core/services/supabase_service.dart` — SupabaseService 類別、initSupabase() 函式
- `lib/core/services/logger_service.dart` — 簡易 logger（dev/prod 環境輸出差異）
- `lib/main.dart` — 修改：加入 Supabase 初始化、ProviderScope 包裝

## 關鍵實作細節

### SupabaseService（單一存取點）
```dart
class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;
  static String get currentUserId { /* 取得 auth.uid() 或拋 AuthException */ }
  static bool get isAuthenticated => _c.auth.currentUser != null;
  static bool get isAnonymous => _c.auth.currentUser?.isAnonymous ?? false;
}

Future<void> initSupabase({required String url, required String key}) async {
  await Supabase.initialize(
    url: url,
    anonKey: key,
    authOptions: const FlutterAuthClientOptions(authFlowType: AuthFlowType.pkce),
  );
}
```

### AppLogger
```dart
abstract class AppLogger {
  static void debug(String message, [Object? error]) { /* dev 環境輸出 */ }
  static void error(String message, [Object? error]) { /* 總是輸出 */ }
}
```

## 修改 main.dart

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Env.validate();
  await initSupabase(supabaseUrl: Env.supabaseUrl, supabaseAnonKey: Env.supabaseAnonKey);
  runApp(const ProviderScope(child: App())); // ← Riverpod 準備
}
```

## 驗收標準

- [ ] `SupabaseService.client` 在 app 啟動後可正常取得
- [ ] `SupabaseService.currentUserId` 在未登入時正確拋出 `AuthException`
- [ ] `ProviderScope` 已包裹整個 App（Riverpod 準備就緒）
- [ ] Logger 在 dev 環境有輸出，不影響 prod

詳見 `docs/epics/EPIC-01-IMPLEMENTATION-PLAN.md` 的 WP-006 章節。
