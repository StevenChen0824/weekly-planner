# WP-007：匿名 Auth 初始化

> **EPIC：** EPIC-01 Foundation & Bootstrap
> **Story Points：** 3 | **Wave：** 4 | **前置依賴：** WP-006 | **狀態：** ✅ Done

## 摘要

實作匿名 auth 啟動流程：App 啟動時若無有效 session，自動建立匿名 user。確保後續所有資料操作都有合法的 `auth.uid()`。

> **重要決策（ADR-001）：** `profiles` 與 `user_settings` 的建立由 DB trigger（`handle_new_user`）自動處理，前端**不**手動 upsert。詳見 `docs/architecture/DB_SCHEMA.md §17`。

## 主要檔案

- `lib/features/auth/domain/entities/app_user.dart` — AppUser 實體（freezed）
- `lib/features/auth/domain/repositories/auth_repository.dart` — Repository interface
- `lib/features/auth/data/datasources/auth_remote_datasource.dart` — Supabase 存取層
- `lib/features/auth/data/repositories/auth_repository_impl.dart` — Repository 實作
- `lib/features/auth/application/providers/auth_providers.dart` — Riverpod providers（codegen）
- `lib/app/app.dart` — Auth Gate：監聽 currentUserProvider，控制主畫面載入

## 核心流程

1. App 啟動 → 呼叫 `currentUserProvider`
2. Provider 呼叫 `ensureAnonymousSession()`
3. Auth datasource：
   - 若已有 session，使用現有 user
   - 若無，呼叫 `auth.signInAnonymously()` 建立新 user
   - **不** upsert `profiles`（DB trigger `handle_new_user` 自動處理）
4. 後續所有 datasource 透過 `SupabaseService.currentUserId` 取得 user_id

## 關鍵實作細節

### AppUser（Freezed）
```dart
@freezed
class AppUser with _$AppUser {
  const factory AppUser({
    required String id,
    required bool isAnonymous,
    String? email,
    String? displayName,
  }) = _AppUser;
}
```

### Auth Gate
```dart
class App extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(currentUserProvider);
    return authState.when(
      loading: () => const LoadingPage(),
      error: (err, _) => const ErrorPage(),
      data: (_) => MaterialApp.router(...), // 主應用
    );
  }
}
```

## Codegen

執行：
```bash
dart run build_runner build --delete-conflicting-outputs
```

產生：
- `app_user.freezed.dart`
- `auth_providers.g.dart`

## 驗收標準

- [ ] App 啟動時自動建立匿名 session（首次無 session 時）
- [ ] 重啟後沿用同一 anonymous user（session 持久化）
- [ ] `profiles` 表中有對應 `account_type = 'anonymous'` 的記錄（由 DB trigger 建立，非前端）
- [ ] `SupabaseService.currentUserId` 可正確取得 auth.uid()
- [ ] Auth gate：未完成初始化前顯示 loading，失敗顯示 error
- [ ] Codegen 產生的檔案無錯誤

詳見 `docs/epics/EPIC-01-IMPLEMENTATION-PLAN.md` 的 WP-007 章節。
