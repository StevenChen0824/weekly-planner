# WP-003：AppRouter 設定

> **EPIC：** EPIC-01 Foundation & Bootstrap
> **Story Points：** 2 | **Wave：** 3 | **前置依賴：** WP-002 | **狀態：** ⬜ Pending

## 摘要

使用 `go_router` 設定 7 條路由（PathStrategy，Web URL 不含 `#`），並建立各路由對應的 placeholder 頁面。

## 主要檔案

### Placeholder Pages
- `lib/features/calendar/presentation/pages/week_calendar_page.dart` — 週視圖首頁
- `lib/features/calendar/presentation/pages/event_form_page.dart` — 事件表單（接收 `eventId` 可選參數）
- `lib/features/statistics/presentation/pages/statistics_page.dart`
- `lib/features/settings/presentation/pages/settings_page.dart`
- `lib/features/settings/presentation/pages/categories_page.dart`
- `lib/features/settings/presentation/pages/unavailable_blocks_page.dart`

### Router Configuration
- `lib/app/router/app_router.dart` — go_router 設定，包含 AppRoutes 常數

## 路由定義（7 條）

| 路由 | 頁面 |
|------|------|
| `/` | WeekCalendarPage |
| `/event/new` | EventFormPage |
| `/event/:id/edit` | EventFormPage（帶 eventId） |
| `/statistics` | StatisticsPage |
| `/settings` | SettingsPage |
| `/settings/categories` | CategoriesPage |
| `/settings/unavailable-blocks` | UnavailableBlocksPage |

## 關鍵實作細節

```dart
final appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  debugLogDiagnostics: kDebugMode,
  routes: [
    GoRoute(path: AppRoutes.home, builder: ...),
    GoRoute(path: AppRoutes.eventEdit, builder: ...,
            onExit: (context) => true),  // 支援路由轉移
    // ... 其他 6 條
  ],
);
```

## Web 設定

- `web/index.html`：確認 `<base href="/">` 已設定
- 建立 `vercel.json`：
```json
{
  "rewrites": [
    { "source": "/(.*)", "destination": "/index.html" }
  ]
}
```

## 驗收標準

- [ ] 7 條路由全部定義完成
- [ ] `AppRoutes` 常數集中管理
- [ ] `flutter run -d chrome` 可透過 URL 直接進入各路由
- [ ] Web 直接刷新 `/statistics` 不會 404
- [ ] `vercel.json` 已建立 rewrite 規則

## 更新的檔案

- `lib/main.dart` — 改為 `MaterialApp.router(routerConfig: appRouter)`
- 新增所有 placeholder pages

詳見 `docs/epics/EPIC-01-IMPLEMENTATION-PLAN.md` 的 WP-003 章節。
