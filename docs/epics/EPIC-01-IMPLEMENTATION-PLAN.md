# EPIC-01：Foundation & Bootstrap — Implementation Plan

> 版本：v2.1 | 狀態：✅ Completed | 產生日期：2026-04-05 | 完成日期：2026-04-06
>
> **Overview Document：** `docs/epics/EPIC_PLAN.md`
> **Story Files Location：** `docs/stories/WP-001-*.md` 到 `WP-008-*.md`

---

## 摘要

| 指標 | 值 |
|------|-----|
| Epic | EPIC-01 Foundation & Bootstrap |
| Tickets 總數 | 8 |
| Story Points 總計 | 17 pts |
| 整體複雜度 | 🟢 Low |
| 執行 Waves | 4 |
| 狀態 | ✅ Completed (2026-04-06) |

---

## Epic 概述

**目的：** 建立 Flutter 專案的骨架，確保所有後續開發有統一的基礎結構、主題系統、路由、環境設定與 Supabase 連線。

**目標：** `flutter run`、`flutter test`、`flutter analyze` 全部通過，專案可連上 Supabase dev 環境並完成匿名登入。

**成功指標：**
- 所有 package 安裝無衝突
- `flutter analyze` 零 warning
- 匿名 user 可建立並取得 `auth.uid()`
- Theme、Router、Env 可在所有 feature 中正確引用

---

## 執行狀態追蹤

| Ticket | 標題 | Points | 前置 | 狀態 |
|--------|------|--------|------|------|
| [WP-001](../stories/WP-001-flutter-init.md) | Flutter 專案初始化 + pubspec.yaml | 2 | — | ✅ |
| [WP-002](../stories/WP-002-app-theme.md) | AppTheme 系統建立 | 3 | WP-001 | ✅ |
| [WP-003](../stories/WP-003-app-router.md) | AppRouter 設定 | 2 | WP-002 | ✅ |
| [WP-004](../stories/WP-004-environment-config.md) | 環境設定 | 2 | WP-001 | ✅ |
| [WP-005](../stories/WP-005-core-utilities.md) | Core 工具建立 | 2 | WP-001 | ✅ |
| [WP-006](../stories/WP-006-supabase-init.md) | Supabase 連線初始化 | 2 | WP-004 | ✅ |
| [WP-007](../stories/WP-007-anonymous-auth.md) | 匿名 Auth 初始化 | 3 | WP-006 | ✅ |
| [WP-008](../stories/WP-008-feature-scaffold.md) | Feature Folder Scaffold | 1 | WP-001 | ✅ |

**進度更新方式：** 每完成一張 ticket，更新上方狀態欄（⬜ Pending → 🟦 In Progress → ✅ Done）

---

## 執行順序（依賴拓樸排序）

### Wave 1：Foundation（必須優先完成）
- **WP-001** — Flutter 專案初始化（所有其他 tickets 的基礎）

### Wave 2：Core Infrastructure（Wave 1 完成後，可全部平行執行）
- **WP-002** — AppTheme 系統
- **WP-004** — 環境設定
- **WP-005** — Core 工具
- **WP-008** — Feature Scaffold

### Wave 3：Services（Wave 2 對應依賴完成後平行執行）
- **WP-003** — AppRouter（依賴 WP-002）
- **WP-006** — Supabase 連線（依賴 WP-004）

### Wave 4：Auth（Wave 3 全部完成後執行）
- **WP-007** — 匿名 Auth（依賴 WP-006）

---

## 平行執行策略

```
Wave 1: [WP-001]
         ↓
Wave 2: [WP-002] [WP-004] [WP-005] [WP-008]  ← 全部平行
         ↓       ↓
Wave 3: [WP-003][WP-006]  ← 平行
         ↓
Wave 4: [WP-007]
```

**建議：**
- Wave 1：順序執行（WP-001 是基礎）
- Wave 2：分配給不同 agent 或同時執行
- Wave 3：兩個 ticket 可同時進行
- Wave 4：單獨執行

---

## Story 文件速查

所有實作細節已拆分成獨立的 Story 文件，位置：`docs/stories/`

| Story | 主要檔案 | 核心實作 |
|-------|---------|---------|
| [WP-001](../stories/WP-001-flutter-init.md) | pubspec.yaml、main.dart、分層結構 | 專案骨架、套件依賴 |
| [WP-002](../stories/WP-002-app-theme.md) | app/theme/* | Colors、TextStyles、Spacing、ThemeData、CalendarTheme |
| [WP-003](../stories/WP-003-app-router.md) | app/router/app_router.dart | 7 條路由、go_router 設定 |
| [WP-004](../stories/WP-004-environment-config.md) | app/config/{env,constants}.dart | 環境變數、全域常數 |
| [WP-005](../stories/WP-005-core-utilities.md) | core/{error,extensions,utils}/* | Exception、Failure、DateTimeX、ColorUtils |
| [WP-006](../stories/WP-006-supabase-init.md) | core/services/{supabase,logger}.dart | SupabaseService、AppLogger |
| [WP-007](../stories/WP-007-anonymous-auth.md) | features/auth/、AppUser、Riverpod providers | 匿名 auth、AuthGate |
| [WP-008](../stories/WP-008-feature-scaffold.md) | lib/features/{auth,calendar,settings,statistics}/ | 資料夾結構、barrel exports |

---

## 驗收清單

EPIC-01 完成後執行以下驗證：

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

---

## 檔案組織 Best Practice

此 Epic 建立的文件組織方式：

```
docs/
  epics/
    EPIC-01-IMPLEMENTATION-PLAN.md    ← 索引/摘要（指向 stories）
    EPIC-02-IMPLEMENTATION-PLAN.md    ← 同上
    ...
  stories/
    WP-001-flutter-init.md            ← 完整實作細節
    WP-002-app-theme.md
    ...
    WP-039-ci-cd-deployment.md
```

**優勢：**
1. 每個 story 獨立，易於在 Claude Code 引用
2. Implement Plan 只需維護索引，文件輕量
3. 39 個 stories 分散管理，不會產生巨大檔案
4. 符合真實 Jira workflow

---

## 參考資源

- **CLAUDE.md** — 項目記憶、架構原則、禁止事項
- **TECH_ARCH.md** — 完整技術架構設計
- **DB_SCHEMA.md** — 資料庫設計
- **WEEK_VIEW_STATE_MACHINE.md** — 週視圖互動設計
- **EPIC_PLAN.md** — 6 個 Epics 全景計劃

---

## 版本歷史

| 版本 | 日期 | 變更 |
|------|------|------|
| v2.0 | 2026-04-05 | 拆分 stories，改為索引頁面 |
| v1.0 | 2026-04-05 | 初版：所有 tickets 集中在一個檔案 |

