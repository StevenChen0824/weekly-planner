# CLAUDE.md — Weekly Planner 專案快速上手指引
> 本文件是給 Claude Code 的專案基礎記憶，每次開發 session 開始前請先讀此文件，不需重新讀取所有文件。
> 最後更新：2026-04-06

---

## 0. Session 規則（每次開始前必讀）

> **這段是給每個 session 的行為指令，不是背景知識。**

### 開始動手前
1. 先確認目前在哪個 Phase（見 §7），再評估任務範圍。
2. 任何涉及 `calendar` feature 的修改，先讀 `docs/architecture/WEEK_VIEW_STATE_MACHINE.md`。
3. 任何涉及 recurrence / availability / timezone 的修改，必須先確認現有 domain test 有覆蓋，再動手。
4. 若任務橫跨多個 feature，先提出 plan，等確認後再實作。

### 實作中
5. 發現 widget 中有時間邏輯、統計計算、可用時段推導時，**不要順手修改，先指出來**，討論後再決定是否回收。
6. 修改 DB schema 或 RLS 政策時，必須同步更新 `docs/architecture/DB_SCHEMA.md`。
7. 新增或修改 domain rule 時，必須同步補 unit test，不允許 rule 無 test 覆蓋。
8. **實作過程中發現任何文件（stories、architecture、EPIC plan）與實際實作不一致時，必須在同一個 session 內更新對應文件**，不允許程式碼與文件長期不同步。影響範圍：
   - 架構決策改變 → 更新 `docs/architecture/` 相關文件
   - Story 流程或驗收標準改變 → 更新 `docs/stories/WP-XXX-*.md`
   - EPIC 進度或執行策略改變 → 更新 `docs/epics/EPIC-XX-IMPLEMENTATION-PLAN.md`

### 程式碼生成後
9. 執行 `flutter analyze` 確認無 warning，再交付。
10. 若新增了 freezed / riverpod 相關 class，提醒執行 `dart run build_runner build --delete-conflicting-outputs`。
11. **一張 Story 的所有驗收標準通過後，必須立即將以下三個地方的狀態標記為 ✅ Done，不需等使用者提醒：**
    - `docs/stories/WP-XXX-*.md` — header 中的 `**狀態：**` 欄位
    - `docs/epics/EPIC-XX-IMPLEMENTATION-PLAN.md` — 執行狀態追蹤表中對應 ticket 欄位
    - 若整個 Epic 的所有 tickets 皆完成，同步更新 Epic plan 的頂層 `狀態` 欄位

---

## 1. 專案概述

**產品名稱：** Weekly Schedule / 個人週行程規劃工具
**核心概念：** 以「週」為單位的個人時間規劃工具，幫助使用者掌握本週已安排、可用時段與生活結構。
**平台：** Flutter iOS / Android / Flutter Web（單一 codebase）
**後端：** Supabase（PostgreSQL + Auth）

---

## 2. 技術棧

| 層級 | 技術 |
|------|------|
| 前端 | Flutter + Dart |
| 狀態管理 | Riverpod + riverpod_generator |
| 路由 | go_router |
| 後端 | Supabase（BaaS） |
| 資料庫 | PostgreSQL（Supabase 管理） |
| 認證 | Supabase Anonymous Auth（可升級帳號） |
| Web 部署 | Vercel（CanvasKit renderer + PathStrategy routing） |
| 資料模型 | freezed + json_serializable |
| 本地儲存 | flutter_secure_storage（token）/ shared_preferences（UI 設定） |
| 時間處理 | timezone + intl package |

---

## 3. 架構原則

> **核心原則：把複雜度留在 domain / application，不要讓週視圖 widget 自己長出規則。**

- **架構風格：** Feature-first + Layered Architecture（UI → Application → Domain → Data）
- UI 不直接依賴 Supabase response schema
- Domain model 不直接等同 database table model
- 互動狀態（drag/resize）與資料狀態（event entity）**嚴格分離**
- 時間計算邏輯集中在 domain/application service，**禁止**在 widget 中散寫
- 所有統計由 grid state 統一推導，禁止各自計算

---

## 3a. Critical Rules — 絕對不能違反

> 這些是本專案最容易出錯的地方，每次 code review 前對照一次。

**架構邊界（DO NOT）：**
- ❌ 不能在 `presentation/` 層直接呼叫 Supabase client
- ❌ 不能在 widget 中散寫 `DateTime.now()`、時區轉換、週起始計算
- ❌ 不能讓 domain model 直接等同 DB table schema（必須經過 mapper）
- ❌ 不能在各自的 widget/provider 中獨立計算統計數字（必須統一由 grid state 推導）
- ❌ 不能在沒有 unit test 覆蓋的情況下修改 recurrence / availability / overlap 規則

**時間處理（MUST）：**
- ✅ 資料庫時間欄位一律存 UTC timestamp
- ✅ UI 顯示必須轉換為使用者時區（從 user_settings 取得）
- ✅ 週起始日必須從 user setting 讀取，不硬編 Monday/Sunday
- ✅ recurrence 展開語意以使用者時區為準
- ✅ start of week / overlap / availability 邏輯必須集中在 service 層

**資料安全：**
- ✅ 前端不做 client-side user_id filter（依賴 Supabase RLS）
- ❌ 不能在前端 bypass RLS 或假設資料已被過濾

---

## 4. Flutter 專案資料夾結構

```
lib/
  app/            # router, theme, config
  core/           # error, utils, extensions, services, shared widgets
  shared/         # models, enums, value_objects
  features/
    auth/         # 匿名登入 + 升級流程
    calendar/     # 核心模組：週視圖、CRUD、拖拉互動、recurrence、可用時段
    settings/     # weekStartsOn, dayStartHour, categories, unavailable blocks
    statistics/   # 本週統計、類別分布、空檔分析
main.dart
```

每個 feature 內部分層：`presentation/` → `application/` → `domain/` → `data/`

---

## 5. 核心 Feature：calendar

週視圖是最複雜的模組，包含：
- **Presentation：** `WeekCalendarPage`, `WeekGrid`, `EventBlock`, `DragLayer`, `CurrentTimeIndicator`
- **Application：** `WeekCalendarProvider`, `BuildWeekViewService`, `CalculateAvailabilityService`, `ExpandRecurrenceService`
- **Domain：** `CalendarEvent`, `RecurringRule`, `UnavailableBlock`, `WeekRange`, `TimeSlot` + rules（recurrence / overlap / availability）
- **Data：** `CalendarRepositoryImpl`, `CalendarRemoteDatasource`, mappers

互動狀態機（drag create / move / resize / tap）詳見 `docs/architecture/WEEK_VIEW_STATE_MACHINE.md`

---

## 6. 資料模型摘要

**核心資料表（PostgreSQL）：**
- `profiles` — 使用者資料（`account_type: anonymous | member`）
- `calendar_events` — 事件（含 recurrence_rule JSONB、soft delete）
- `categories` — 分類（name, color_hex）
- `unavailable_blocks` — 固定不可用時段（weekday + time range，支援 recurrence）
- `user_settings` — 個人化設定（weekStartsOn, dayStartHour, timezone 等）

所有資料表皆有 `user_id`，RLS 政策由 Supabase 層做資料隔離，前端不做 client-side filter。

**可用時段計算公式：**
```
可用時段 = 可規劃範圍（dayStart–dayEnd）- fixed unavailable blocks - 已安排事件
```

---

## 7. MVP 開發階段

| Phase | 內容 |
|-------|------|
| Phase 0 | Flutter bootstrap、theme/router/env、Supabase連線、匿名auth、feature scaffold |
| Phase 1 | Calendar Core：week range、週視圖UI、事件CRUD、settings baseline |
| Phase 2 | Interaction：tap create、drag create、drag move、resize、rollback |
| Phase 3 | Availability & Statistics：unavailable blocks、available hours、summary |
| Phase 4 | Recurrence：recurring rule model、weekly expansion、edge cases |
| Phase 5 | Polish：responsive web、loading/error states、測試、logging |

---

## 8. 時間處理規則（嚴格遵守）

> 執行摘要版本見 §3a Critical Rules。以下為完整說明。

1. 資料庫時間欄位一律存 **UTC timestamp**
2. UI 顯示時轉換為使用者時區（從 `user_settings.timezone` 取得，使用 `timezone` package）
3. 週起始日由 user setting 決定（不硬編），影響 week range 計算與 grid 顯示
4. recurrence 展開以使用者時區語意為準（例：每週一指的是使用者時區的週一）
5. **禁止**在 widget 中直接散寫 `DateTime.now()` 比對邏輯
6. start of week / overlap detection / availability calculation 必須集中在 service（`BuildWeekViewService` / `CalculateAvailabilityService`）

---

## 9. 路由

```
/                          → 週行程首頁
/event/new                 → 新增事件
/event/:id/edit            → 編輯事件
/statistics                → 統計頁
/settings                  → 設定頁
/settings/categories       → 分類管理
/settings/unavailable-blocks → 不可用時段設定
```

---

## 10. 測試優先順序

1. Domain rules unit test（recurrence, availability, overlap, week range）
2. Application service unit test
3. 關鍵 widget test（week grid, event block, summary card）
4. 核心流程 integration test（create / edit / week switch / settings update）

---

## 11. 重要文件索引

> 不需要每次都讀全部，根據任務類型選擇性讀取。

### 規劃文件

| 文件 | 路徑 | 何時讀 |
|------|------|--------|
| PRD（產品需求） | `docs/planning/PRD.md` | 討論功能邊界、不確定某需求是否在 scope 時 |
| MVP 定義 | `docs/planning/MVP.md` | 評估某功能是否屬於 MVP、phase 確認時 |

### 架構文件

| 文件 | 路徑 | 何時讀 |
|------|------|--------|
| 技術架構 | `docs/architecture/TECH_ARCH.md` | 新增 feature、決策技術方向、跨層溝通設計時 |
| 資料庫 Schema | `docs/architecture/DB_SCHEMA.md` | 修改 DB table、RLS 政策、新增欄位時（修改後也要更新此檔） |
| 週視圖狀態機 | `docs/architecture/WEEK_VIEW_STATE_MACHINE.md` | 任何 drag / resize / tap create / rollback 互動相關修改前 |

### Epic 與 Story 文件

| 文件 | 路徑 | 用途 |
|------|------|------|
| Epic 計畫（全景） | `docs/epics/EPIC_PLAN.md` | 6 個 Epics、39 Tickets 的完整規劃、風險評估、全局時程 |
| Epic Implementation Plan | `docs/epics/EPIC-XX-IMPLEMENTATION-PLAN.md` | 索引頁面，指向各個 Story；執行順序、平行策略、進度追蹤 |
| 單個 Story（完整細節） | `docs/stories/WP-XXX-*.md` | **執行 Ticket 時使用**。包含完整實作步驟、程式碼範例、驗收標準 |

**工作流程：**
1. 檢視 `docs/epics/EPIC_PLAN.md` → 了解全局計畫
2. 檢視 `docs/epics/EPIC-01-IMPLEMENTATION-PLAN.md` → 了解 Epic 執行策略
3. 執行時開啟 `docs/stories/WP-001-*.md` 等個別 Story 檔案
4. 完成後回到 Implementation Plan 更新進度

---

## 12. 常用指令

```bash
# 執行 Flutter
flutter run -d chrome                    # Web
flutter run -d ios                       # iOS
flutter run -d android                   # Android

# 程式碼生成（freezed / riverpod）
dart run build_runner build --delete-conflicting-outputs

# 測試
flutter test
flutter analyze

# Build Web
flutter build web --release
```

---

## 13. MVP 明確不做

- 多人協作 / 共享日曆
- Google Calendar 雙向同步（欄位已預留）
- 完整 offline-first sync engine
- AI 自動排程
- 月視圖 / 年視圖
- 複雜提醒通知系統
