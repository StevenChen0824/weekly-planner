# WP-008：Feature Folder Scaffold

> **EPIC：** EPIC-01 Foundation & Bootstrap
> **Story Points：** 1 | **Wave：** 2 | **前置依賴：** WP-001 | **狀態：** ⬜ Pending

## 摘要

為 4 個 feature（auth、calendar、settings、statistics）建立完整的資料夾分層結構與空白 barrel export，確保後續開發時 import 路徑一致。

## 資料夾結構

每個 feature 建立 4 層 + barrel export：

### calendar（最複雜）
```
lib/features/calendar/
├── presentation/
│   ├── pages/
│   ├── widgets/
│   ├── controllers/
│   └── state/
├── application/
│   ├── providers/
│   └── services/
├── domain/
│   ├── entities/
│   ├── value_objects/
│   ├── repositories/
│   ├── usecases/
│   └── rules/
├── data/
│   ├── models/
│   ├── datasources/
│   ├── repositories/
│   └── mappers/
└── calendar.dart  ← barrel export
```

### settings
```
lib/features/settings/
├── presentation/{pages,widgets}
├── application/providers
├── domain/{entities,repositories}
├── data/{models,datasources,repositories}
└── settings.dart
```

### statistics
```
lib/features/statistics/
├── presentation/{pages,widgets}
├── application/providers
├── domain/entities
├── data/datasources
└── statistics.dart
```

### auth（WP-007 已建立結構）
確認同樣結構，補上 barrel export

## Barrel Export 模板

每個 feature 的 `xxx.dart`：

```dart
// Features: feature_name
// 開發中逐步加入 export

// export 'presentation/pages/...';
// export 'application/providers/...';
// export 'domain/entities/...';
```

## 建立指令

```bash
# calendar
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

# auth（補完）
mkdir -p lib/features/auth/presentation/{pages,widgets}
```

## Barrel Exports

建立各 feature 的 `xxx.dart` 空檔案（稍後開發時逐步加入 exports）

## 驗收標準

- [ ] 所有 feature 資料夾結構已建立
- [ ] 各 feature 有對應 barrel export 檔案
- [ ] `flutter analyze` 零 warning（空白 export 不應產生 warning）
- [ ] 資料夾結構與 `CLAUDE.md Section 4` 及 `TECH_ARCH.md Section 7` 一致

詳見 `docs/epics/EPIC-01-IMPLEMENTATION-PLAN.md` 的 WP-008 章節。
