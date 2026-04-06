# WP-001：Flutter 專案初始化 + pubspec.yaml

> **EPIC：** EPIC-01 Foundation & Bootstrap
> **Overview Document：** `docs/epics/EPIC_PLAN.md`
> **Implementation Plan：** `docs/epics/EPIC-01-IMPLEMENTATION-PLAN.md`
>
> **Story Points：** 2 | **Wave：** 1 | **前置依賴：** 無 | **狀態：** ✅ Done

---

## 摘要

建立 Flutter 3.x 專案骨架，設定 `pubspec.yaml` 包含所有 MVP 核心套件，並確認 `flutter analyze` 和 `flutter pub get` 通過。

---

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
  sdk: '>=3.5.0 <4.0.0'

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

  # Testing
  mocktail: ^1.0.4

flutter:
  uses-material-design: true
```

### 3. 清理預設內容

清空 `lib/main.dart` 為乾淨起點：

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

清除預設 `test/widget_test.dart`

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
    - require_trailing_commas
    - avoid_unnecessary_containers
    - sized_box_for_whitespace
    - use_decorated_box
    - prefer_single_quotes
    - sort_child_properties_last

analyzer:
  errors:
    missing_return: error
    dead_code: warning
  exclude:
    - '**/*.g.dart'
    - '**/*.freezed.dart'
```

### 6. 驗證

```bash
flutter pub get
flutter analyze
```

---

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

---

## 驗收標準

- [ ] `flutter pub get` 執行無衝突
- [ ] `flutter analyze` 零 warning / error
- [ ] `flutter run -d chrome` 可啟動並顯示基本畫面
- [ ] 所有資料夾結構已建立
- [ ] `analysis_options.yaml` 已設定

---

## 註記

**WP-001 是 EPIC-01 的基礎，所有其他 tickets（WP-002 到 WP-008）都依賴此 ticket。**
