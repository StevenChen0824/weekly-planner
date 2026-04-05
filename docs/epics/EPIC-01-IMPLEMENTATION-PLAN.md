# EPIC-01：Foundation & Bootstrap — Implementation Plan
> 版本：v1.0 | 狀態：Ready for Execution | 產生日期：2026-04-05
> Overview Document：`docs/epics/EPIC_PLAN.md`

---

## 摘要

| 指標 | 值 |
|------|-----|
| Epic | EPIC-01 Foundation & Bootstrap |
| Tickets 總數 | 8 |
| Story Points 總計 | 17 pts |
| 整體複雜度 | 🟢 Low |
| 執行 Waves | 4 |
| 關鍵依賴 | WP-001 → 其他所有 Tickets |

---

## 執行狀態追蹤

| Ticket | 標題 | Story Points | 狀態 | 完成日期 |
|--------|------|-------------|------|---------|
| WP-001 | Flutter 專案初始化 + pubspec.yaml | 2 | ⬜ Pending | - |
| WP-002 | AppTheme 系統建立 | 3 | ⬜ Pending | - |
| WP-003 | AppRouter 設定 | 2 | ⬜ Pending | - |
| WP-004 | 環境設定（dart-define / env） | 2 | ⬜ Pending | - |
| WP-005 | Core 工具建立 | 2 | ⬜ Pending | - |
| WP-006 | Supabase 連線初始化 | 2 | ⬜ Pending | - |
| WP-007 | 匿名 Auth 初始化 | 3 | ⬜ Pending | - |
| WP-008 | Feature folder scaffold | 1 | ⬜ Pending | - |

---

## 執行順序（依賴拓樸排序）

| # | Ticket | 摘要 | Points | 風險 | 前置依賴 |
|---|--------|------|--------|------|---------|
| 1 | WP-001 | Flutter 專案初始化 + pubspec.yaml | 2 | Low | 無 |
| 2 | WP-002 | AppTheme 系統建立 | 3 | Low | WP-001 |
| 3 | WP-004 | 環境設定 | 2 | Low | WP-001 |
| 4 | WP-005 | Core 工具建立 | 2 | Low | WP-001 |
| 5 | WP-008 | Feature folder scaffold | 1 | Low | WP-001 |
| 6 | WP-003 | AppRouter 設定 | 2 | Low | WP-002 |
| 7 | WP-006 | Supabase 連線初始化 | 2 | Low | WP-004 |
| 8 | WP-007 | 匿名 Auth 初始化 | 3 | Medium | WP-006 |

---

## 平行執行策略

### Wave 1：Foundation（2 pts）— 必須優先完成

| Ticket | 摘要 | Points |
|--------|------|--------|
| WP-001 | Flutter 專案初始化 + pubspec.yaml | 2 |

### Wave 2：Core Infrastructure（8 pts）— Wave 1 完成後，可全部平行執行

| Ticket | 摘要 | Points |
|--------|------|--------|
| WP-002 | AppTheme 系統建立 | 3 |
| WP-004 | 環境設定 | 2 |
| WP-005 | Core 工具建立 | 2 |
| WP-008 | Feature folder scaffold | 1 |

### Wave 3：Services（4 pts）— Wave 2 對應依賴完成後平行執行

| Ticket | 摘要 | Points | 前置 |
|--------|------|--------|------|
| WP-003 | AppRouter 設定 | 2 | WP-002 |
| WP-006 | Supabase 連線初始化 | 2 | WP-004 |

### Wave 4：Auth（3 pts）— Wave 3 全部完成後執行

| Ticket | 摘要 | Points |
|--------|------|--------|
| WP-007 | 匿名 Auth 初始化 | 3 |

---

## Agent 建議

| 工作類型 | 建議 Agent / Skill |
|---------|------------------|
| Flutter 專案設定、pubspec | `flutter-expert` |
| Theme 系統、Design System | `flutter-expert` |
| Routing（go_router） | `flutter-expert` |
| Supabase 連線 | `flutter-expert` + `secure-code-guardian` |
| 環境設定、CI/CD 前置 | `devops-engineer` |

---

---

# WP-001：Flutter 專案初始化 + pubspec.yaml

> **Overview Document：** `docs/epics/EPIC_PLAN.md`
> **Implementation Plan：** `docs/epics/EPIC-01-IMPLEMENTATION-PLAN.md`
> **Story Points：** 2 | **Wave：** 1 | **前置依賴：** 無

## 摘要

建立 Flutter 3.x 專案骨架，設定 `pubspec.yaml` 包含所有 MVP 核心套件，並確認 `flutter analyze` 和 `flutter pub get` 通過。

## 實作步驟

### 1. 建立 Flutter 專案

```bash
flutter create weekly_planner --org com.weeklyplanner --platforms ios,android,web
cd weekly_planner
```

### 2. 更新 `pubspec.yaml`

```yaml
name: weekly_planner
description: 個人週行程規劃工具 — 以週為核心的時間管理 App。
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.3.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter

  # 狀態管理
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5

  # 資料模型
  freezed_annotation: ^2.4.1
  json_annotation: ^4.9.0

  # 路由
  go_router: ^14.2.7

  # 後端
  supabase_flutter: ^2.5.6

  # 本地儲存
  shared_preferences: ^2.3.2
  flutter_secure_storage: ^9.2.2

  # 時間處理
  timezone: ^0.9.4
  intl: ^0.19.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0

  # Code Generation
  riverpod_generator: ^2.4.3
  build_runner: ^2.4.12
  freezed: ^2.5.2
  json_serializable: ^6.8.0

flutter:
  uses-material-design: true
```

### 3. 清理預設內容

```bash
# 清空 lib/main.dart 為乾淨起點
# 清除預設 test/widget_test.dart
```

`lib/main.dart`：

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Weekly Planner',
      home: Scaffold(body: Center(child: Text('Weekly Planner'))),
    );
  }
}
```

### 4. 建立基礎資料夾結構

```bash
mkdir -p lib/app/{router,theme,config}
mkdir -p lib/core/{error,utils,extensions,services,widgets}
mkdir -p lib/shared/{models,enums,value_objects}
mkdir -p lib/features/{auth,calendar,settings,statistics}
```

### 5. 設定 `analysis_options.yaml`

```yaml
include: package:flutter_lints/flutter.yaml

linter:
  rules:
    - always_use_package_imports
    - avoid_print
    - prefer_const_constructors
    - prefer_const_declarations

analyzer:
  errors:
    missing_return: error
    dead_code: warning
```

### 6. 驗證

```bash
flutter pub get
flutter analyze
```

## 建立/修改的檔案

| 檔案 | 動作 | 說明 |
|------|------|------|
| `pubspec.yaml` | 建立 | 所有核心套件依賴 |
| `lib/main.dart` | 建立 | 最小化起點 |
| `analysis_options.yaml` | 建立 | Lint 規則 |
| `lib/app/` | 建立目錄 | router, theme, config |
| `lib/core/` | 建立目錄 | 核心工具 |
| `lib/shared/` | 建立目錄 | 共用 model/enum |
| `lib/features/` | 建立目錄 | 功能模組 |

## 驗收標準

- [ ] `flutter pub get` 執行無衝突
- [ ] `flutter analyze` 零 warning / error
- [ ] `flutter run -d chrome` 可啟動並顯示基本畫面
- [ ] 所有資料夾結構已建立
- [ ] `analysis_options.yaml` 已設定

---

---

# WP-002：AppTheme 系統建立

> **Story Points：** 3 | **Wave：** 2 | **前置依賴：** WP-001

## 摘要

建立全域 Theme 系統，包含色彩 tokens、排版、間距、圓角與元件 tokens，確保所有 Widget 透過 `Theme.of(context)` 統一取得樣式，不允許在 Widget 中硬寫顏色或字體大小。

## 實作步驟

### 1. 建立 `lib/app/theme/app_colors.dart`

```dart
import 'package:flutter/material.dart';

/// 全域色彩 tokens。禁止在 Widget 中直接使用 Color literals。
abstract class AppColors {
  // Primary
  static const Color primary = Color(0xFF4F46E5);        // Indigo-600
  static const Color primaryLight = Color(0xFF818CF8);   // Indigo-400
  static const Color primaryDark = Color(0xFF3730A3);    // Indigo-800

  // Surface
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9); // Slate-100
  static const Color background = Color(0xFFF8FAFC);     // Slate-50

  // Text
  static const Color textPrimary = Color(0xFF0F172A);    // Slate-900
  static const Color textSecondary = Color(0xFF64748B);  // Slate-500
  static const Color textDisabled = Color(0xFFCBD5E1);   // Slate-300

  // Semantic
  static const Color success = Color(0xFF10B981);        // Emerald-500
  static const Color warning = Color(0xFFF59E0B);        // Amber-500
  static const Color error = Color(0xFFEF4444);          // Red-500
  static const Color info = Color(0xFF3B82F6);           // Blue-500

  // Border
  static const Color border = Color(0xFFE2E8F0);         // Slate-200
  static const Color borderFocus = Color(0xFF4F46E5);

  // Calendar-specific
  static const Color unavailableBlock = Color(0xFFF1F5F9);
  static const Color currentTimeIndicator = Color(0xFFEF4444);
  static const Color dragPreview = Color(0x804F46E5);    // Primary 50% opacity

  // Category defaults（可被使用者覆蓋）
  static const Color categoryWork = Color(0xFF4F46E5);
  static const Color categoryHealth = Color(0xFF10B981);
  static const Color categoryLearning = Color(0xFFF59E0B);
  static const Color categoryLife = Color(0xFF8B5CF6);
  static const Color categorySocial = Color(0xFFEC4899);
  static const Color categoryRest = Color(0xFF64748B);
}
```

### 2. 建立 `lib/app/theme/app_text_styles.dart`

```dart
import 'package:flutter/material.dart';
import 'app_colors.dart';

/// 全域字體 tokens。
abstract class AppTextStyles {
  static const String _fontFamily = 'SF Pro Text'; // fallback to system

  static const TextStyle displayLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  static const TextStyle titleLarge = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.textSecondary,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.2,
    color: AppColors.textSecondary,
    letterSpacing: 0.5,
  );

  /// 時間軸標籤（如 09:00）
  static const TextStyle timeLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Event block 標題
  static const TextStyle eventTitle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.surface,
    height: 1.3,
  );
}
```

### 3. 建立 `lib/app/theme/app_spacing.dart`

```dart
/// 間距與圓角 tokens（基於 4px grid）。
abstract class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double xxxl = 48.0;
}

abstract class AppRadius {
  static const double sm = 4.0;
  static const double md = 8.0;
  static const double lg = 12.0;
  static const double xl = 16.0;
  static const double full = 999.0;
}
```

### 4. 建立 `lib/app/theme/app_theme.dart`

```dart
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';
import 'app_spacing.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      surface: AppColors.surface,
      background: AppColors.background,
      error: AppColors.error,
    ),
    scaffoldBackgroundColor: AppColors.background,
    textTheme: const TextTheme(
      displayLarge: AppTextStyles.displayLarge,
      titleLarge: AppTextStyles.titleLarge,
      titleMedium: AppTextStyles.titleMedium,
      bodyLarge: AppTextStyles.bodyLarge,
      bodyMedium: AppTextStyles.bodyMedium,
      bodySmall: AppTextStyles.bodySmall,
      labelSmall: AppTextStyles.labelSmall,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      centerTitle: true,
    ),
    cardTheme: CardTheme(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceVariant,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.borderFocus, width: 2),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 1,
      space: 1,
    ),
  );
}
```

### 5. 建立 `lib/app/theme/app_theme_extensions.dart`

```dart
import 'package:flutter/material.dart';

/// Calendar-specific theme tokens（不適合放在標準 MaterialTheme 的值）。
class CalendarTheme extends ThemeExtension<CalendarTheme> {
  const CalendarTheme({
    required this.hourRowHeight,
    required this.timeAxisWidth,
    required this.dayColumnMinWidth,
    required this.eventMinHeight,
  });

  /// 週視圖每小時列高（px）
  final double hourRowHeight;

  /// 時間軸寬度（px）
  final double timeAxisWidth;

  /// 每個 day column 最小寬度（px）
  final double dayColumnMinWidth;

  /// EventBlock 最小高度（px）
  final double eventMinHeight;

  static const CalendarTheme defaults = CalendarTheme(
    hourRowHeight: 60.0,
    timeAxisWidth: 52.0,
    dayColumnMinWidth: 48.0,
    eventMinHeight: 28.0,
  );

  @override
  CalendarTheme copyWith({
    double? hourRowHeight,
    double? timeAxisWidth,
    double? dayColumnMinWidth,
    double? eventMinHeight,
  }) =>
      CalendarTheme(
        hourRowHeight: hourRowHeight ?? this.hourRowHeight,
        timeAxisWidth: timeAxisWidth ?? this.timeAxisWidth,
        dayColumnMinWidth: dayColumnMinWidth ?? this.dayColumnMinWidth,
        eventMinHeight: eventMinHeight ?? this.eventMinHeight,
      );

  @override
  CalendarTheme lerp(CalendarTheme? other, double t) {
    if (other == null) return this;
    return CalendarTheme(
      hourRowHeight: lerpDouble(hourRowHeight, other.hourRowHeight, t)!,
      timeAxisWidth: lerpDouble(timeAxisWidth, other.timeAxisWidth, t)!,
      dayColumnMinWidth: lerpDouble(dayColumnMinWidth, other.dayColumnMinWidth, t)!,
      eventMinHeight: lerpDouble(eventMinHeight, other.eventMinHeight, t)!,
    );
  }
}
```

### 6. 建立 barrel export `lib/app/theme/theme.dart`

```dart
export 'app_colors.dart';
export 'app_spacing.dart';
export 'app_text_styles.dart';
export 'app_theme.dart';
export 'app_theme_extensions.dart';
```

## 建立/修改的檔案

| 檔案 | 動作 |
|------|------|
| `lib/app/theme/app_colors.dart` | 建立 |
| `lib/app/theme/app_text_styles.dart` | 建立 |
| `lib/app/theme/app_spacing.dart` | 建立 |
| `lib/app/theme/app_theme.dart` | 建立 |
| `lib/app/theme/app_theme_extensions.dart` | 建立 |
| `lib/app/theme/theme.dart` | 建立（barrel export） |

## 測試

### `test/app/theme/app_colors_test.dart`

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:weekly_planner/app/theme/theme.dart';

void main() {
  group('AppColors', () {
    test('primary color is defined', () {
      expect(AppColors.primary.value, isNotNull);
    });

    test('all semantic colors are distinct', () {
      final colors = {
        AppColors.success,
        AppColors.warning,
        AppColors.error,
        AppColors.info,
      };
      expect(colors.length, 4); // 確保沒有重複值
    });
  });

  group('CalendarTheme', () {
    test('defaults have positive values', () {
      expect(CalendarTheme.defaults.hourRowHeight, greaterThan(0));
      expect(CalendarTheme.defaults.timeAxisWidth, greaterThan(0));
    });

    test('copyWith overrides values correctly', () {
      final theme = CalendarTheme.defaults.copyWith(hourRowHeight: 80.0);
      expect(theme.hourRowHeight, 80.0);
      expect(theme.timeAxisWidth, CalendarTheme.defaults.timeAxisWidth);
    });
  });
}
```

## 驗收標準

- [ ] `flutter analyze` 零 warning
- [ ] AppColors、AppTextStyles、AppSpacing、AppRadius 全部定義完成
- [ ] AppTheme.light 可在 MaterialApp 的 `theme:` 中套用
- [ ] CalendarTheme extension 定義完成
- [ ] Barrel export 正確（`import 'app/theme/theme.dart'` 可取得所有 tokens）
- [ ] Unit test 通過

---

---

# WP-003：AppRouter 設定

> **Story Points：** 2 | **Wave：** 3 | **前置依賴：** WP-002

## 摘要

使用 `go_router` 設定 7 條路由，採用 PathStrategy（Web URL 不含 `#`），並建立各路由對應的 placeholder 頁面。

## 實作步驟

### 1. 建立各 feature placeholder pages

各 feature 在 `presentation/pages/` 建立最小化 placeholder：

**`lib/features/calendar/presentation/pages/week_calendar_page.dart`**
```dart
import 'package:flutter/material.dart';

class WeekCalendarPage extends StatelessWidget {
  const WeekCalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('週行程')),
      body: const Center(child: Text('週視圖 - Coming soon')),
    );
  }
}
```

同樣方式建立：
- `lib/features/calendar/presentation/pages/event_form_page.dart`（接收 `eventId` 可選參數）
- `lib/features/statistics/presentation/pages/statistics_page.dart`
- `lib/features/settings/presentation/pages/settings_page.dart`
- `lib/features/settings/presentation/pages/categories_page.dart`
- `lib/features/settings/presentation/pages/unavailable_blocks_page.dart`

### 2. 建立 `lib/app/router/app_router.dart`

```dart
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

// Features pages
import '../../features/calendar/presentation/pages/week_calendar_page.dart';
import '../../features/calendar/presentation/pages/event_form_page.dart';
import '../../features/statistics/presentation/pages/statistics_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/settings/presentation/pages/categories_page.dart';
import '../../features/settings/presentation/pages/unavailable_blocks_page.dart';

/// 所有路由路徑常數，集中管理避免 typo。
abstract class AppRoutes {
  static const String home = '/';
  static const String eventNew = '/event/new';
  static const String eventEdit = '/event/:id/edit';
  static const String statistics = '/statistics';
  static const String settings = '/settings';
  static const String categories = '/settings/categories';
  static const String unavailableBlocks = '/settings/unavailable-blocks';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  debugLogDiagnostics: kDebugMode,
  routes: [
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const WeekCalendarPage(),
    ),
    GoRoute(
      path: AppRoutes.eventNew,
      builder: (context, state) => const EventFormPage(),
    ),
    GoRoute(
      path: AppRoutes.eventEdit,
      builder: (context, state) {
        final eventId = state.pathParameters['id']!;
        return EventFormPage(eventId: eventId);
      },
    ),
    GoRoute(
      path: AppRoutes.statistics,
      builder: (context, state) => const StatisticsPage(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsPage(),
    ),
    GoRoute(
      path: AppRoutes.categories,
      builder: (context, state) => const CategoriesPage(),
    ),
    GoRoute(
      path: AppRoutes.unavailableBlocks,
      builder: (context, state) => const UnavailableBlocksPage(),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(child: Text('Page not found: ${state.error}')),
  ),
);
```

### 3. 更新 `lib/main.dart` 套用 Router + Theme

```dart
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'app/router/app_router.dart';
import 'app/theme/theme.dart';

void main() {
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Weekly Planner',
      theme: AppTheme.light,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
```

### 4. Web PathStrategy 設定

`web/index.html` 確認 `<base href="/">` 已設定（flutter create 預設已有）。

Vercel 部署時需在 `vercel.json` 加入：

```json
{
  "rewrites": [
    { "source": "/(.*)", "destination": "/index.html" }
  ]
}
```

## 建立/修改的檔案

| 檔案 | 動作 |
|------|------|
| `lib/app/router/app_router.dart` | 建立 |
| `lib/main.dart` | 修改（套用 router + theme）|
| `lib/features/calendar/presentation/pages/week_calendar_page.dart` | 建立 |
| `lib/features/calendar/presentation/pages/event_form_page.dart` | 建立 |
| `lib/features/statistics/presentation/pages/statistics_page.dart` | 建立 |
| `lib/features/settings/presentation/pages/settings_page.dart` | 建立 |
| `lib/features/settings/presentation/pages/categories_page.dart` | 建立 |
| `lib/features/settings/presentation/pages/unavailable_blocks_page.dart` | 建立 |
| `vercel.json` | 建立（Web PathStrategy rewrite 規則）|

## 測試

### `test/app/router/app_router_test.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:weekly_planner/app/router/app_router.dart';

void main() {
  group('AppRouter', () {
    testWidgets('home route renders WeekCalendarPage', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(routerConfig: appRouter),
      );
      await tester.pumpAndSettle();
      expect(find.text('週行程'), findsOneWidget);
    });

    testWidgets('unknown route shows error page', (tester) async {
      final router = GoRouter(
        routes: appRouter.configuration.routes,
        errorBuilder: appRouter.configuration.errorBuilder,
        initialLocation: '/unknown-path',
      );
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.textContaining('not found'), findsOneWidget);
    });
  });
}
```

## 驗收標準

- [ ] 7 條路由全部定義完成
- [ ] `AppRoutes` 常數集中管理
- [ ] `flutter run -d chrome` 可透過 URL 直接進入各路由
- [ ] Web 直接刷新 `/statistics` 不會 404
- [ ] `vercel.json` 已建立 rewrite 規則

---

---

# WP-004：環境設定

> **Story Points：** 2 | **Wave：** 2 | **前置依賴：** WP-001

## 摘要

建立環境變數抽象層，透過 `--dart-define` 注入 Supabase URL / anon key，確保敏感資訊不寫死在程式碼中。

## 實作步驟

### 1. 建立 `lib/app/config/env.dart`

```dart
/// 環境變數存取抽象。
/// 透過 --dart-define=SUPABASE_URL=xxx 注入，不寫死在程式碼中。
abstract class Env {
  /// Supabase project URL（e.g., https://xxxx.supabase.co）
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  /// Supabase anonymous API key
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  /// 目前環境名稱（dev / staging / prod）
  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  static bool get isDev => environment == 'dev';
  static bool get isProd => environment == 'prod';

  /// 驗證必要的環境變數已被注入
  static void validate() {
    assert(
      supabaseUrl.isNotEmpty,
      'SUPABASE_URL is not set. '
      'Use: flutter run --dart-define=SUPABASE_URL=your_url',
    );
    assert(
      supabaseAnonKey.isNotEmpty,
      'SUPABASE_ANON_KEY is not set. '
      'Use: flutter run --dart-define=SUPABASE_ANON_KEY=your_key',
    );
  }
}
```

### 2. 建立 `lib/app/config/constants.dart`

```dart
/// 全域應用常數。
abstract class AppConstants {
  /// 最小事件長度（分鐘）
  static const int minEventDurationMinutes = 60;

  /// 時間格對齊單位（分鐘）
  static const int timeSlotSnapMinutes = 60;

  /// 週視圖顯示最大週數（前後）
  static const int maxWeekOffset = 52;

  /// 預設類別顏色列表
  static const List<String> defaultCategoryColors = [
    '#4F46E5', // Indigo
    '#10B981', // Emerald
    '#F59E0B', // Amber
    '#8B5CF6', // Violet
    '#EC4899', // Pink
    '#64748B', // Slate
    '#EF4444', // Red
    '#3B82F6', // Blue
  ];
}
```

### 3. 建立本地開發設定文件 `.env.example`（不加入 Git）

```
# 複製此檔案為 .env.local 並填入實際值
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key-here
APP_ENV=dev
```

### 4. 更新 `.gitignore`

```
# Environment
.env.local
.env.prod
*.env
```

### 5. 建立啟動腳本說明（放在 docs）

在 `docs/development/SETUP.md` 記錄啟動指令：

```bash
# Web (dev)
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://xxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyxxx \
  --dart-define=APP_ENV=dev \
  --web-renderer canvaskit

# iOS (dev)
flutter run -d ios \
  --dart-define=SUPABASE_URL=https://xxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyxxx
```

## 建立/修改的檔案

| 檔案 | 動作 |
|------|------|
| `lib/app/config/env.dart` | 建立 |
| `lib/app/config/constants.dart` | 建立 |
| `.env.example` | 建立（不入 Git） |
| `.gitignore` | 修改（加入 .env* 排除） |
| `docs/development/SETUP.md` | 建立 |

## 測試

### `test/app/config/env_test.dart`

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:weekly_planner/app/config/env.dart';

void main() {
  group('Env', () {
    test('isDev returns true when environment is dev', () {
      // 在 test 環境中 APP_ENV 沒設定，預設為 dev
      expect(Env.isDev, true);
      expect(Env.isProd, false);
    });

    test('AppConstants.minEventDurationMinutes is 60', () {
      expect(AppConstants.minEventDurationMinutes, 60);
    });

    test('AppConstants.defaultCategoryColors has at least 6 colors', () {
      expect(AppConstants.defaultCategoryColors.length, greaterThanOrEqualTo(6));
    });

    test('all defaultCategoryColors are valid hex format', () {
      for (final color in AppConstants.defaultCategoryColors) {
        expect(color, matches(RegExp(r'^#[0-9A-Fa-f]{6}$')));
      }
    });
  });
}
```

## 驗收標準

- [ ] `Env.supabaseUrl` / `Env.supabaseAnonKey` 透過 `--dart-define` 注入
- [ ] `Env.validate()` 在 dev mode 時提供明確錯誤訊息
- [ ] `.env` 相關檔案已加入 `.gitignore`
- [ ] `AppConstants` 定義完成
- [ ] `docs/development/SETUP.md` 記錄啟動指令

---

---

# WP-005：Core 工具建立

> **Story Points：** 2 | **Wave：** 2 | **前置依賴：** WP-001

## 摘要

建立 `core/` 層的基礎工具，包含 Error 類型（AppException / Failure）、DateTime extensions、Duration utilities，為後續所有 feature 提供統一的工具基礎。

## 實作步驟

### 1. 建立 `lib/core/error/app_exception.dart`

```dart
/// App 層統一例外類型。
/// datasource 捕捉底層例外後，轉換為此類型往上拋。
sealed class AppException implements Exception {
  const AppException({required this.message, this.code});

  final String message;
  final String? code;

  @override
  String toString() => 'AppException($runtimeType): $message';
}

/// 網路連線問題
final class NetworkException extends AppException {
  const NetworkException({super.message = 'Network connection error', super.code});
}

/// Supabase / 資料庫存取錯誤
final class DatabaseException extends AppException {
  const DatabaseException({required super.message, super.code});
}

/// 認證相關錯誤
final class AuthException extends AppException {
  const AuthException({required super.message, super.code});
}

/// 資料驗證錯誤（在 domain layer 使用）
final class ValidationException extends AppException {
  const ValidationException({required super.message, super.code});
}

/// 資料未找到
final class NotFoundException extends AppException {
  const NotFoundException({super.message = 'Resource not found', super.code});
}
```

### 2. 建立 `lib/core/error/failure.dart`

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

/// UI 層接收到的 Failure 類型（不包含 stack trace，適合展示）。
@freezed
class Failure with _$Failure {
  const factory Failure.network({
    @Default('網路連線問題，請檢查網路後重試。') String message,
  }) = NetworkFailure;

  const factory Failure.database({
    required String message,
    String? code,
  }) = DatabaseFailure;

  const factory Failure.auth({
    required String message,
  }) = AuthFailure;

  const factory Failure.validation({
    required String message,
    String? field,
  }) = ValidationFailure;

  const factory Failure.notFound({
    @Default('找不到指定資料。') String message,
  }) = NotFoundFailure;

  const factory Failure.unknown({
    @Default('發生未知錯誤，請稍後再試。') String message,
  }) = UnknownFailure;
}
```

### 3. 建立 `lib/core/extensions/datetime_extensions.dart`

```dart
/// DateTime 工具 extension。
/// 所有 DateTime 操作集中此處，禁止在 widget 中散寫。
extension DateTimeX on DateTime {
  /// 取得該日期的午夜（00:00:00.000）
  DateTime get startOfDay => DateTime(year, month, day);

  /// 取得該日期的最後一刻（23:59:59.999）
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);

  /// 是否為今天（以 local time 比較）
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// 是否在同一天（local time）
  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  /// 與另一 DateTime 是否在同一週（依 weekStartsOn 判斷）
  /// [weekStartsOn]：0 = Sunday, 1 = Monday
  bool isSameWeek(DateTime other, {int weekStartsOn = 1}) {
    final thisWeekStart = startOfWeek(weekStartsOn: weekStartsOn);
    final otherWeekStart = other.startOfWeek(weekStartsOn: weekStartsOn);
    return thisWeekStart == otherWeekStart;
  }

  /// 取得該週的起始日（依 weekStartsOn）
  DateTime startOfWeek({int weekStartsOn = 1}) {
    // weekday: 1=Mon, 7=Sun
    final dayOfWeek = weekStartsOn == 1 ? weekday : (weekday % 7);
    return subtract(Duration(days: dayOfWeek - 1)).startOfDay;
  }

  /// 取得該週的結束日（依 weekStartsOn）
  DateTime endOfWeek({int weekStartsOn = 1}) =>
      startOfWeek(weekStartsOn: weekStartsOn)
          .add(const Duration(days: 6))
          .endOfDay;

  /// 格式化為時間字串（HH:mm）
  String toTimeString() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  /// 將時間 snap 到最近的整點（或 n 分鐘倍數）
  DateTime snapTo({int minutes = 60}) {
    final totalMinutes = hour * 60 + minute;
    final snapped = (totalMinutes / minutes).round() * minutes;
    return DateTime(year, month, day, snapped ~/ 60, snapped % 60);
  }
}

extension DurationX on Duration {
  /// 轉換為可讀字串（例：1h 30m）
  String toReadableString() {
    final h = inHours;
    final m = inMinutes.remainder(60);
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }
}
```

### 4. 建立 `lib/core/utils/color_utils.dart`

```dart
import 'package:flutter/material.dart';

abstract class ColorUtils {
  /// 從 hex string（如 "#4F46E5"）轉換為 Color
  static Color fromHex(String hex) {
    final hexClean = hex.replaceFirst('#', '');
    return Color(int.parse('FF$hexClean', radix: 16));
  }

  /// Color → hex string（帶 # 前綴）
  static String toHex(Color color) =>
      '#${color.value.toRadixString(16).substring(2).toUpperCase()}';

  /// 依據背景色計算適合的前景文字顏色（黑或白）
  static Color contrastColor(Color background) {
    final luminance = background.computeLuminance();
    return luminance > 0.4 ? Colors.black : Colors.white;
  }
}
```

### 5. 建立 barrel export `lib/core/core.dart`

```dart
export 'error/app_exception.dart';
export 'error/failure.dart';
export 'extensions/datetime_extensions.dart';
export 'utils/color_utils.dart';
```

## 建立/修改的檔案

| 檔案 | 動作 |
|------|------|
| `lib/core/error/app_exception.dart` | 建立 |
| `lib/core/error/failure.dart` | 建立（需要 freezed codegen）|
| `lib/core/extensions/datetime_extensions.dart` | 建立 |
| `lib/core/utils/color_utils.dart` | 建立 |
| `lib/core/core.dart` | 建立（barrel export）|

> ⚠️ `failure.dart` 使用 freezed，完成後需執行：
> ```bash
> dart run build_runner build --delete-conflicting-outputs
> ```

## 測試

### `test/core/extensions/datetime_extensions_test.dart`

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:weekly_planner/core/core.dart';

void main() {
  group('DateTimeX', () {
    group('startOfWeek', () {
      test('Monday-start: Monday returns itself', () {
        final monday = DateTime(2026, 4, 6); // 週一
        expect(monday.startOfWeek(weekStartsOn: 1).weekday, DateTime.monday);
        expect(monday.startOfWeek(weekStartsOn: 1).day, 6);
      });

      test('Monday-start: Sunday returns previous Monday', () {
        final sunday = DateTime(2026, 4, 12); // 週日
        expect(sunday.startOfWeek(weekStartsOn: 1).day, 6); // 回到週一
      });

      test('Sunday-start: Sunday returns itself', () {
        final sunday = DateTime(2026, 4, 12);
        final result = sunday.startOfWeek(weekStartsOn: 0);
        expect(result.weekday, DateTime.sunday);
      });
    });

    group('isSameDay', () {
      test('same date returns true', () {
        final d1 = DateTime(2026, 4, 5, 10, 0);
        final d2 = DateTime(2026, 4, 5, 22, 30);
        expect(d1.isSameDay(d2), true);
      });

      test('different date returns false', () {
        final d1 = DateTime(2026, 4, 5);
        final d2 = DateTime(2026, 4, 6);
        expect(d1.isSameDay(d2), false);
      });
    });

    group('snapTo', () {
      test('snaps to nearest hour', () {
        final dt = DateTime(2026, 4, 5, 10, 35);
        expect(dt.snapTo().hour, 11);
        expect(dt.snapTo().minute, 0);
      });

      test('snaps down when below 30 min', () {
        final dt = DateTime(2026, 4, 5, 10, 25);
        expect(dt.snapTo().hour, 10);
      });
    });
  });

  group('ColorUtils', () {
    test('fromHex parses hex correctly', () {
      final color = ColorUtils.fromHex('#4F46E5');
      expect(color.red, 79);
      expect(color.green, 70);
      expect(color.blue, 229);
    });

    test('toHex and fromHex are inverse operations', () {
      const original = Color(0xFF4F46E5);
      final hex = ColorUtils.toHex(original);
      final roundtrip = ColorUtils.fromHex(hex);
      expect(roundtrip.value, original.value);
    });
  });
}
```

## 驗收標準

- [ ] `AppException` sealed class 定義完成（5 個子類型）
- [ ] `Failure` freezed union 定義完成並通過 codegen
- [ ] `DateTimeX` extension 所有方法有對應 unit test
- [ ] `ColorUtils.fromHex` / `toHex` 測試通過
- [ ] 所有 unit test 通過（`flutter test test/core/`）

---

---

# WP-006：Supabase 連線初始化

> **Story Points：** 2 | **Wave：** 3 | **前置依賴：** WP-004

## 摘要

封裝 Supabase 初始化邏輯，提供 `SupabaseService` 作為 Supabase client 的單一存取點，確保所有 datasource 透過此 service 取得 client，不直接呼叫 `Supabase.instance`。

## 實作步驟

### 1. 建立 `lib/core/services/supabase_service.dart`

```dart
import 'package:supabase_flutter/supabase_flutter.dart';
import '../error/app_exception.dart';

/// Supabase client 單一存取點。
/// 所有 datasource 透過此 service 取得 client，不直接呼叫 Supabase.instance。
class SupabaseService {
  SupabaseService._();

  static SupabaseClient get client => Supabase.instance.client;

  static SupabaseClient get _c => client;

  /// 取得目前登入的 user ID（auth.uid()）
  /// 若未登入則拋出 AuthException
  static String get currentUserId {
    final userId = _c.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException(message: 'User not authenticated');
    }
    return userId;
  }

  /// 目前是否已登入
  static bool get isAuthenticated => _c.auth.currentUser != null;

  /// 是否為匿名使用者
  static bool get isAnonymous =>
      _c.auth.currentUser?.isAnonymous ?? false;
}

/// Supabase 初始化函式（在 main() 中呼叫）
Future<void> initSupabase({
  required String supabaseUrl,
  required String supabaseAnonKey,
}) async {
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
      autoRefreshToken: true,
    ),
  );
}
```

### 2. 更新 `lib/main.dart` 加入初始化

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/router/app_router.dart';
import 'app/theme/theme.dart';
import 'app/config/env.dart';
import 'core/services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 在 debug mode 驗證必要環境變數
  Env.validate();

  // 初始化 Supabase
  await initSupabase(
    supabaseUrl: Env.supabaseUrl,
    supabaseAnonKey: Env.supabaseAnonKey,
  );

  runApp(
    const ProviderScope(
      child: App(),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Weekly Planner',
      theme: AppTheme.light,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
```

### 3. 建立 `lib/core/services/logger_service.dart`

```dart
import 'package:flutter/foundation.dart';
import '../../app/config/env.dart';

/// 簡易 logger，在 dev 環境輸出 debug logs，prod 環境靜音。
abstract class AppLogger {
  static void debug(String message, [Object? error, StackTrace? st]) {
    if (Env.isDev) debugPrint('[DEBUG] $message${error != null ? ' | $error' : ''}');
  }

  static void info(String message) {
    if (Env.isDev) debugPrint('[INFO] $message');
  }

  static void warning(String message, [Object? error]) {
    debugPrint('[WARNING] $message${error != null ? ' | $error' : ''}');
  }

  static void error(String message, [Object? error, StackTrace? st]) {
    debugPrint('[ERROR] $message${error != null ? ' | $error' : ''}');
    if (st != null && Env.isDev) debugPrint(st.toString());
  }
}
```

## 建立/修改的檔案

| 檔案 | 動作 |
|------|------|
| `lib/core/services/supabase_service.dart` | 建立 |
| `lib/core/services/logger_service.dart` | 建立 |
| `lib/main.dart` | 修改（加入 Supabase init + ProviderScope）|

## 驗收標準

- [ ] `SupabaseService.client` 在 app 啟動後可正常取得
- [ ] `SupabaseService.currentUserId` 在未登入時正確拋出 `AuthException`
- [ ] `ProviderScope` 已包裹整個 App（Riverpod 準備就緒）
- [ ] Logger 在 dev 環境有輸出，不影響 prod

---

---

# WP-007：匿名 Auth 初始化

> **Story Points：** 3 | **Wave：** 4 | **前置依賴：** WP-006

## 摘要

實作匿名 auth 啟動流程：App 啟動時若無有效 session，自動建立匿名 user 並在 `profiles` 表建立對應記錄。確保後續所有資料操作都有合法的 `auth.uid()`。

## 實作步驟

### 1. 建立 Auth domain 層

**`lib/features/auth/domain/repositories/auth_repository.dart`**
```dart
import '../entities/app_user.dart';

abstract interface class AuthRepository {
  /// 取得目前登入 user，如尚未登入則返回 null
  Future<AppUser?> getCurrentUser();

  /// 確保有有效的 anonymous session，若無則建立
  Future<AppUser> ensureAnonymousSession();

  /// 監聽 auth 狀態變化
  Stream<AppUser?> get authStateChanges;
}
```

**`lib/features/auth/domain/entities/app_user.dart`**
```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_user.freezed.dart';

/// App 層 user entity（不直接等同 Supabase User）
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

### 2. 建立 Auth data 層

**`lib/features/auth/data/datasources/auth_remote_datasource.dart`**
```dart
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/services/supabase_service.dart';

class AuthRemoteDatasource {
  final _client = SupabaseService.client;

  Future<User> ensureAnonymousSession() async {
    try {
      // 若已有 session 直接回傳
      final existing = _client.auth.currentUser;
      if (existing != null) return existing;

      // 建立匿名 session
      final response = await _client.auth.signInAnonymously();
      final user = response.user;
      if (user == null) {
        throw const AuthException(message: 'Failed to create anonymous session');
      }
      return user;
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(message: 'Auth error: $e');
    }
  }

  Future<void> ensureProfileExists(String userId) async {
    try {
      // upsert profile（第一次登入時建立）
      await _client.from('profiles').upsert({
        'id': userId,
        'account_type': 'anonymous',
      }, onConflict: 'id');
    } catch (e) {
      throw DatabaseException(message: 'Failed to create profile: $e');
    }
  }

  Stream<User?> get authStateChanges =>
      _client.auth.onAuthStateChange.map((data) => data.session?.user);
}
```

**`lib/features/auth/data/repositories/auth_repository_impl.dart`**
```dart
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._datasource);

  final AuthRemoteDatasource _datasource;

  @override
  Future<AppUser?> getCurrentUser() async {
    final user = await _datasource.ensureAnonymousSession();
    return AppUser(
      id: user.id,
      isAnonymous: user.isAnonymous,
      email: user.email,
    );
  }

  @override
  Future<AppUser> ensureAnonymousSession() async {
    final user = await _datasource.ensureAnonymousSession();
    await _datasource.ensureProfileExists(user.id);
    return AppUser(
      id: user.id,
      isAnonymous: user.isAnonymous,
      email: user.email,
    );
  }

  @override
  Stream<AppUser?> get authStateChanges =>
      _datasource.authStateChanges.map((user) => user == null
          ? null
          : AppUser(
              id: user.id,
              isAnonymous: user.isAnonymous,
              email: user.email,
            ));
}
```

### 3. 建立 Auth application 層（Riverpod providers）

**`lib/features/auth/application/providers/auth_providers.dart`**
```dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

part 'auth_providers.g.dart';

@riverpod
AuthRepository authRepository(AuthRepositoryRef ref) =>
    AuthRepositoryImpl(AuthRemoteDatasource());

@riverpod
Future<AppUser> currentUser(CurrentUserRef ref) async {
  final repo = ref.watch(authRepositoryProvider);
  return repo.ensureAnonymousSession();
}
```

### 4. 更新 App 啟動：Auth Gate

**`lib/app/app.dart`** — 新增 AuthGate（防止在 auth 完成前顯示主畫面）

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router/app_router.dart';
import 'theme/theme.dart';
import '../features/auth/application/providers/auth_providers.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(currentUserProvider);

    return authState.when(
      loading: () => const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      error: (err, _) => MaterialApp(
        home: Scaffold(
          body: Center(child: Text('初始化失敗：$err')),
        ),
      ),
      data: (_) => MaterialApp.router(
        title: 'Weekly Planner',
        theme: AppTheme.light,
        routerConfig: appRouter,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
```

### 5. 執行 codegen

```bash
dart run build_runner build --delete-conflicting-outputs
```

## 建立/修改的檔案

| 檔案 | 動作 |
|------|------|
| `lib/features/auth/domain/entities/app_user.dart` | 建立（freezed，需 codegen）|
| `lib/features/auth/domain/repositories/auth_repository.dart` | 建立 |
| `lib/features/auth/data/datasources/auth_remote_datasource.dart` | 建立 |
| `lib/features/auth/data/repositories/auth_repository_impl.dart` | 建立 |
| `lib/features/auth/application/providers/auth_providers.dart` | 建立（riverpod，需 codegen）|
| `lib/app/app.dart` | 建立（Auth Gate + App root）|
| `lib/main.dart` | 修改（改 import App from app.dart）|

## 驗收標準

- [ ] App 啟動時自動建立匿名 session（首次無 session 時）
- [ ] 重啟後沿用同一 anonymous user（session 持久化）
- [ ] `profiles` 表中有對應 `account_type = 'anonymous'` 的記錄
- [ ] `SupabaseService.currentUserId` 可正確取得 auth.uid()
- [ ] Auth gate：未完成初始化前顯示 loading，失敗顯示 error
- [ ] codegen 產生的檔案（*.g.dart, *.freezed.dart）無錯誤

---

---

# WP-008：Feature Folder Scaffold

> **Story Points：** 1 | **Wave：** 2 | **前置依賴：** WP-001

## 摘要

為 4 個 feature（auth、calendar、settings、statistics）建立完整的資料夾分層結構與空白 barrel export，確保後續開發時 import 路徑一致。

## 實作步驟

### 1. 建立各 feature 的資料夾結構

每個 feature 建立 4 層：`presentation/`、`application/`、`domain/`、`data/`

```bash
# calendar（最複雜）
mkdir -p lib/features/calendar/presentation/{pages,widgets,controllers,state}
mkdir -p lib/features/calendar/application/{providers,services}
mkdir -p lib/features/calendar/domain/{entities,value_objects,repositories,usecases,rules}
mkdir -p lib/features/calendar/data/{models,datasources,repositories,mappers}

# settings
mkdir -p lib/features/settings/presentation/{pages,widgets}
mkdir -p lib/features/settings/application/providers
mkdir -p lib/features/settings/domain/{entities,repositories}
mkdir -p lib/features/settings/data/{models,datasources,repositories}

# statistics
mkdir -p lib/features/statistics/presentation/{pages,widgets}
mkdir -p lib/features/statistics/application/providers
mkdir -p lib/features/statistics/domain/entities
mkdir -p lib/features/statistics/data/datasources

# auth（已在 WP-007 建立，只確認結構）
mkdir -p lib/features/auth/presentation/{pages,widgets}
```

### 2. 各 feature 建立 barrel export

**`lib/features/calendar/calendar.dart`**
```dart
// Calendar feature exports
// 開發中逐步加入 export
```

**`lib/features/settings/settings.dart`**（同上）

**`lib/features/statistics/statistics.dart`**（同上）

**`lib/features/auth/auth.dart`**（同上）

### 3. 最終資料夾結構確認

```
lib/
  app/
    config/   env.dart, constants.dart
    router/   app_router.dart
    theme/    app_colors.dart, app_text_styles.dart, app_spacing.dart,
              app_theme.dart, app_theme_extensions.dart, theme.dart
    app.dart
  core/
    error/    app_exception.dart, failure.dart, failure.freezed.dart
    extensions/ datetime_extensions.dart
    services/   supabase_service.dart, logger_service.dart
    utils/      color_utils.dart
    core.dart
  features/
    auth/
      application/providers/
      data/datasources/, repositories/
      domain/entities/, repositories/
      presentation/pages/, widgets/
      auth.dart
    calendar/
      application/providers/, services/
      data/datasources/, mappers/, models/, repositories/
      domain/entities/, repositories/, rules/, usecases/, value_objects/
      presentation/controllers/, pages/, state/, widgets/
      calendar.dart
    settings/
      application/providers/
      data/datasources/, models/, repositories/
      domain/entities/, repositories/
      presentation/pages/, widgets/
      settings.dart
    statistics/
      application/providers/
      data/datasources/
      domain/entities/
      presentation/pages/, widgets/
      statistics.dart
  main.dart
```

## 驗收標準

- [ ] 所有 feature 資料夾結構已建立
- [ ] 各 feature 有對應 barrel export 檔案
- [ ] `flutter analyze` 零 warning（空白 export 不應產生 warning）
- [ ] 資料夾結構與 `CLAUDE.md Section 4` 及 `TECH_ARCH.md Section 7` 一致

---

---

## EPIC-01 完成後的 Checklist

完成所有 8 個 tickets 後，執行最終驗收：

```bash
# 1. 確認所有套件
flutter pub get

# 2. 執行 codegen
dart run build_runner build --delete-conflicting-outputs

# 3. 靜態分析
flutter analyze

# 4. 執行所有測試
flutter test

# 5. 啟動 Web
flutter run -d chrome \
  --dart-define=SUPABASE_URL=your_url \
  --dart-define=SUPABASE_ANON_KEY=your_key \
  --web-renderer canvaskit

# 6. 驗證 Supabase 匿名登入
# -> 在 Supabase dashboard 確認 auth.users 有新增一筆 anonymous user
# -> 確認 profiles 表有對應記錄
```

**EPIC-01 完成後，繼續執行：**
```
/create-implementation-plan EPIC-02
```
