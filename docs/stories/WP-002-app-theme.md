# WP-002：AppTheme 系統建立

> **EPIC：** EPIC-01 Foundation & Bootstrap
> **Story Points：** 3 | **Wave：** 2 | **前置依賴：** WP-001 | **狀態：** ⬜ Pending

## 摘要

建立全域 Theme 系統，包含色彩 tokens、排版、間距、圓角與元件 tokens，確保所有 Widget 透過 `Theme.of(context)` 統一取得樣式。

## 主要檔案

- `lib/app/theme/app_colors.dart` — 色彩定義（primary、surface、text、semantic、border、calendar-specific、category defaults）
- `lib/app/theme/app_text_styles.dart` — 字體 styles（displayLarge, titleLarge, bodyLarge, bodySmall, labelSmall, timeLabel, eventTitle）
- `lib/app/theme/app_spacing.dart` — 間距與圓角 tokens（xs~xxxl, sm~xl）
- `lib/app/theme/app_theme.dart` — AppTheme 類別，組合所有 tokens，建立 ThemeData
- `lib/app/theme/app_theme_extensions.dart` — CalendarTheme extension（hourRowHeight, timeAxisWidth, dayColumnMinWidth, eventMinHeight）
- `lib/app/theme/theme.dart` — Barrel export

## 關鍵實作細節

### AppColors（禁止在 Widget 中硬寫顏色）
```dart
static const Color primary = Color(0xFF4F46E5);
static const Color success = Color(0xFF10B981);
static const Color unavailableBlock = Color(0xFFF1F5F9);
static const Color dragPreview = Color(0x804F46E5); // 50% opacity
```

### AppTheme.light
- 使用 `Material3`
- ColorScheme from seed color
- 統一的 textTheme、appBarTheme、cardTheme、inputDecorationTheme
- elevatedButtonTheme 與 dividerTheme

### CalendarTheme Extension
用於週視圖專用的尺寸：
```dart
const CalendarTheme(
  hourRowHeight: 60.0,
  timeAxisWidth: 52.0,
  dayColumnMinWidth: 48.0,
  eventMinHeight: 28.0,
)
```

## 驗收標準

- [ ] `flutter analyze` 零 warning
- [ ] AppColors、AppTextStyles、AppSpacing、AppRadius 全部定義完成
- [ ] AppTheme.light 可在 MaterialApp 的 `theme:` 中套用
- [ ] CalendarTheme extension 定義完成
- [ ] Barrel export 正確（`import 'app/theme/theme.dart'` 可取得所有 tokens）
- [ ] Unit test 通過（AppColors、CalendarTheme）

## 參考檔案

詳見 `docs/epics/EPIC-01-IMPLEMENTATION-PLAN.md` 的 WP-002 章節有完整程式碼。
