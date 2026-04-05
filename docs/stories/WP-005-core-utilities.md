# WP-005：Core 工具建立

> **EPIC：** EPIC-01 Foundation & Bootstrap
> **Story Points：** 2 | **Wave：** 2 | **前置依賴：** WP-001 | **狀態：** ⬜ Pending

## 摘要

建立 `core/` 層的基礎工具，包含 Error 類型（AppException / Failure）、DateTime extensions、Duration utilities，為後續所有 feature 提供統一的工具基礎。

## 主要檔案

- `lib/core/error/app_exception.dart` — Sealed class 例外類型（NetworkException、DatabaseException、AuthException、ValidationException、NotFoundException）
- `lib/core/error/failure.dart` — Freezed Failure union（network、database、auth、validation、notFound、unknown）
- `lib/core/extensions/datetime_extensions.dart` — DateTime utilities（startOfDay、endOfDay、isSameDay、startOfWeek、snapTo）
- `lib/core/utils/color_utils.dart` — 色彩轉換工具（fromHex、toHex、contrastColor）
- `lib/core/core.dart` — Barrel export

## 關鍵實作細節

### AppException（Sealed Class）
```dart
sealed class AppException implements Exception {
  final String message;
  final String? code;
}

final class NetworkException extends AppException { }
final class DatabaseException extends AppException { }
```

### Failure（Freezed Union）
```dart
@freezed
class Failure with _$Failure {
  const factory Failure.network(...) = NetworkFailure;
  const factory Failure.database(...) = DatabaseFailure;
  // ...
}
```

### DateTimeX Extension
```dart
extension DateTimeX on DateTime {
  DateTime get startOfDay => DateTime(year, month, day);
  bool isSameDay(DateTime other) => ...
  DateTime startOfWeek({int weekStartsOn = 1}) => ...
  DateTime snapTo({int minutes = 60}) => ...
}
```

## 驗收標準

- [ ] `AppException` sealed class 定義完成（5 個子類型）
- [ ] `Failure` freezed union 定義完成並通過 codegen
- [ ] `DateTimeX` extension 所有方法有對應 unit test
- [ ] `ColorUtils.fromHex` / `toHex` 測試通過
- [ ] 所有 unit test 通過（`flutter test test/core/`）
- [ ] Codegen：`dart run build_runner build --delete-conflicting-outputs`

詳見 `docs/epics/EPIC-01-IMPLEMENTATION-PLAN.md` 的 WP-005 章節。
