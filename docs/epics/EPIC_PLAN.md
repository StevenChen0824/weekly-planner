# Weekly Planner — Epic Planning Document
> 版本：v1.0 | 狀態：Draft | 產生日期：2026-04-05
> 來源文件：PRD.md / MVP.md / TECH_ARCH.md / DB_SCHEMA.md / WEEK_VIEW_STATE_MACHINE.md

---

## 工作流程

```
EPIC_PLAN.md（你在這裡）
    ↓
/create-implementation-plan <epic-id>   → 為單一 Epic 產生 Implementation Plan
    ↓
/execute-ticket <ticket-id>             → 執行個別 Ticket
```

---

## Epic 總覽

| Epic | 標題 | Phase | 風險 | Ticket 數 | Implementation Plan |
|------|------|-------|------|-----------|---------------------|
| EPIC-01 | Foundation & Bootstrap | Phase 0 | Low | 8 | [Implementation Plan](EPIC-01-IMPLEMENTATION-PLAN.md) |
| EPIC-02 | Calendar Core | Phase 1 | Medium | 8 | — |
| EPIC-03 | Week View Interactions | Phase 2 | High | 7 | — |
| EPIC-04 | Availability & Statistics | Phase 3 | Medium | 6 | — |
| EPIC-05 | Recurrence Engine | Phase 4 | High | 5 | — |
| EPIC-06 | Polish & Production Readiness | Phase 5 | Low | 5 | — |

**總計：6 Epics / 39 Tickets**

---

---

# EPIC-01：Foundation & Bootstrap

## 1. Epic 概述

**目的：** 建立 Flutter 專案的骨架，確保所有後續開發有統一的基礎結構、主題系統、路由、環境設定與 Supabase 連線。

**使用者價值：** 無直接使用者可見功能，但決定整個 codebase 的一致性與可維護性。

**範圍：**
- 包含：專案 bootstrap、theme、router、env、core utilities、Supabase 連線、匿名 auth 初始化、feature folder scaffold
- 不包含：任何業務功能 UI、事件 CRUD、週視圖

## 2. 目標與成功指標

**主要目標：** `flutter run`、`flutter test`、`flutter analyze` 全部通過，專案可連上 Supabase dev 環境並完成匿名登入。

**成功指標：**
- 所有 package 安裝無衝突
- `flutter analyze` 零 warning
- 匿名 user 可建立並取得 `auth.uid()`
- Theme、Router、Env 可在所有 feature 中正確引用

## 3. 需求摘要

**功能性需求：**
- Flutter 3.x 專案，Dart 3.x，所有核心 package 已安裝（見 TECH_ARCH.md Section 4）
- `AppTheme`：colors、spacing、radius、typography、component tokens
- `AppRouter`：6 條路由定義（/、/event/new、/event/:id/edit、/statistics、/settings、/settings/categories、/settings/unavailable-blocks）
- 環境變數抽象（Supabase URL / anon key per env）
- `SupabaseService` 初始化封裝
- 匿名 auth 初始化：App 啟動時自動建立匿名 session
- Feature folder scaffold（auth / calendar / settings / statistics）

**非功能性需求：**
- 不把敏感資訊硬寫在程式碼中（使用 `--dart-define`）
- Web renderer: CanvasKit
- 不使用 `#` hash routing（PathStrategy）

**業務規則：**
- 匿名帳號就是 user lifecycle 的起點，不是暫存身份
- 所有路由均正常運作，不論 Web 直接刷新

## 4. 技術變更總覽

| 元件 | 類型 | 說明 | 風險 | 依賴 |
|------|------|------|------|------|
| `pubspec.yaml` | New | 定義所有 package 依賴 | Low | 無 |
| `app/theme/` | New | AppTheme, AppColors, AppTextStyles | Low | 無 |
| `app/router/app_router.dart` | New | go_router 路由定義 | Low | Theme |
| `app/config/env.dart` | New | 環境變數抽象 | Low | 無 |
| `core/services/supabase_service.dart` | New | Supabase 初始化 | Low | env.dart |
| `features/auth/` | New | 匿名 auth 初始化 + session 管理 | Medium | SupabaseService |
| Feature folder scaffold | New | auth/calendar/settings/statistics 空殼 | Low | 無 |
| `core/error/` | New | AppException, Failure | Low | 無 |

## 5. 測試策略

**Unit Test：**
- `env.dart` — 確認環境變數正確讀取
- `app_exception.dart` — error type mapping

**Widget Test：**
- `AppRouter` 路由跳轉基本驗證
- Theme token 在 Widget 中正確套用

## 6. 驗收標準

- [ ] `flutter pub get` 無衝突
- [ ] `flutter analyze` 零 warning
- [ ] `flutter test` 全通過
- [ ] `flutter run -d chrome` 可啟動並顯示空白首頁
- [ ] 匿名 auth 可取得 `auth.uid()`，對應 `profiles` 記錄已建立
- [ ] 6 條路由可正常 navigate
- [ ] Theme token 全域可用

## 7. 開放問題與風險

- **Assumption：** Supabase dev project 已建立，URL / anon key 已取得
- **Risk：** Web PathStrategy 需要 Vercel rewrite 規則，本地開發需用 `--web-renderer canvaskit` 啟動

---

## EPIC-01 Tickets

| Ticket | 標題 | Story Points |
|--------|------|--------------|
| WP-001 | Flutter 專案初始化與 pubspec.yaml 設定 | 2 |
| WP-002 | AppTheme 系統建立（colors / typography / spacing / tokens） | 3 |
| WP-003 | AppRouter 設定（go_router 7 條路由） | 2 |
| WP-004 | 環境設定（dart-define / env.dart / constants） | 2 |
| WP-005 | Core 工具建立（AppException / Failure / date_utils / extensions） | 2 |
| WP-006 | Supabase 連線初始化（SupabaseService） | 2 |
| WP-007 | 匿名 Auth 初始化（session bootstrap + profiles 建立） | 3 |
| WP-008 | Feature folder scaffold（空殼 + 基本 exports） | 1 |

**EPIC-01 總 Story Points：17**

---
---

# EPIC-02：Calendar Core

## 1. Epic 概述

**目的：** 建立行事曆的核心 domain model、repository、week range 邏輯與基礎週視圖 UI（靜態呈現，無互動）。

**使用者價值：** 使用者第一次能看到週視圖，並能用最基本的表單新增、編輯、刪除事件。

**範圍：**
- 包含：domain entities、CalendarRepository、週視圖靜態 UI、事件 CRUD、settings 基礎設定
- 不包含：drag/resize 互動（EPIC-03）、recurrence（EPIC-05）、可用時段計算（EPIC-04）

## 2. 目標與成功指標

**主要目標：** 使用者能在週視圖上看到本週事件，並能透過表單新增、編輯、刪除事件，事件正確對應至時間格。

**成功指標：**
- 週視圖正確顯示 7 天 + 時間軸
- 事件 CRUD 全部可用
- 事件在正確時段顯示
- 週切換功能正常

## 3. 需求摘要

**功能性需求：**
- Domain entities：`CalendarEvent`、`Category`、`WeekRange`、`TimeSlot`、`UnavailableBlock`（schema 定義）
- `CalendarRepository` interface + Supabase implementation
- `GetWeekEvents`、`CreateEvent`、`UpdateEvent`、`DeleteEvent` use cases
- 週視圖 UI：WeekGrid、TimeAxis、DayColumn、HourSlot、EventBlock
- 週切換（上週 / 下週 / 本週）
- Settings 基礎：`weekStartsOn`、`dayStartHour`/`dayEndHour`、`timezone` 讀寫
- Categories 基礎 CRUD

**非功能性需求：**
- 週視圖首次載入 < 2 秒
- 事件變更 UI 回應 < 300ms

**業務規則：**
- 時間欄位儲存 UTC，顯示時轉換本地時區
- 週起始日由 `user_settings.week_starts_on` 決定
- EventBlock 高度對應事件 duration，寬度對應 day column

**Edge Cases：**
- 跨日事件（startAt / endAt 不同日）
- 事件超出 dayStart/dayEnd 顯示範圍時截斷顯示
- 同一時段多個事件並排顯示

## 4. 技術變更總覽

| 元件 | 類型 | 說明 | 風險 | 依賴 |
|------|------|------|------|------|
| `features/calendar/domain/entities/` | New | CalendarEvent, Category, WeekRange, TimeSlot（freezed） | Low | EPIC-01 |
| `features/calendar/domain/repositories/calendar_repository.dart` | New | Repository interface | Low | entities |
| `features/calendar/domain/usecases/` | New | GetWeekEvents, CreateEvent, UpdateEvent, DeleteEvent, GetCategories | Low | repository interface |
| `features/calendar/data/` | New | models, datasource, repo impl, mappers | Medium | Supabase, entities |
| `features/calendar/application/providers/` | New | WeekCalendarProvider, SelectedWeekProvider | Medium | usecases |
| `features/calendar/presentation/` | New | WeekCalendarPage, WeekGrid, TimeAxis, DayColumn, EventBlock | Medium | providers |
| `features/settings/` | New | UserSettings CRUD, categories baseline | Low | Supabase |

## 5. 測試策略

**Unit Test（最優先）：**
- `WeekRange` — start/end of week 計算、week_starts_on 影響
- `CalendarEventMapper` — model ↔ entity 轉換正確
- `GetWeekEvents` use case — 正確過濾週範圍

**Widget Test：**
- `WeekGrid` — 7 天 column 正確渲染
- `EventBlock` — 位置、高度對應時間正確
- `TimeAxis` — 時間標籤正確顯示

**Integration Test：**
- Create event flow（form → repository → UI update）
- Delete event flow
- Week switch flow

## 6. 驗收標準

- [ ] 週視圖正確顯示 7 天（依 weekStartsOn 設定）
- [ ] 事件 CRUD 全部可透過表單操作
- [ ] 事件在正確 day column + 正確時間位置顯示
- [ ] 週切換後資料正確重新載入
- [ ] Settings（weekStartsOn, dayStart/End, timezone）可讀寫
- [ ] Domain unit test 全部通過

## 7. 開放問題與風險

- **Risk（Medium）：** EventBlock 在同一時段有多個事件時的並排算法需要設計
- **Risk（Medium）：** 跨日事件的視覺呈現方式需確認（截斷 or 拆成兩段）
- **Assumption：** DB Schema 已部署至 dev Supabase（需要先執行 migrations）

---

## EPIC-02 Tickets

| Ticket | 標題 | Story Points |
|--------|------|--------------|
| WP-009 | Domain entities（CalendarEvent, Category, WeekRange, TimeSlot）— freezed | 3 |
| WP-010 | CalendarRepository interface + Supabase implementation + mappers | 5 |
| WP-011 | Week range domain logic（start/end of week, date utils, week switch） | 3 |
| WP-012 | 週視圖靜態 UI（WeekGrid, TimeAxis, DayColumn, HourSlot） | 5 |
| WP-013 | EventBlock widget（位置計算、高度、顏色、多事件並排） | 5 |
| WP-014 | 事件 CRUD use cases + Riverpod providers + 表單 Modal | 5 |
| WP-015 | 當週事件載入流程（WeekCalendarProvider + loading/error states） | 3 |
| WP-016 | Settings baseline（UserSettings CRUD + Categories CRUD） | 3 |

**EPIC-02 總 Story Points：32**

---
---

# EPIC-03：Week View Interactions

## 1. Epic 概述

**目的：** 實作週視圖的完整拖拉互動體驗，包含 tap create、drag create、drag move、resize，以及完整的互動狀態機。

**使用者價值：** 使用者能用最直觀的方式（拖拉、點擊）快速建立與調整行程，核心產品體驗的關鍵差異點。

**範圍：**
- 包含：互動狀態機 controller、tap create、drag create、drag move、resize、validation、rollback、事件表單（sheet/modal）
- 不包含：recurrence 互動（EPIC-05）、多人衝突解決

## 2. 目標與成功指標

**主要目標：** 使用者能在週視圖用 drag 建立事件、移動事件、調整時間，所有操作在 300ms 內有視覺回饋，mutation 失敗後能正確 rollback。

**成功指標：**
- 所有 5 種互動（tap create、drag create、drag move、resize、tap edit）正常運作
- Web 與 Mobile 行為一致
- Mutation 失敗後畫面恢復至操作前狀態
- 無 pointer event 衝突

## 3. 需求摘要

**功能性需求：**

依據 `WEEK_VIEW_STATE_MACHINE.md` 定義：

- **互動狀態：** Idle → TapCreating → DragCreating → DragMoving → Resizing → MutationPending → MutationSuccess/Failure
- **Tap create：** 點擊空白 slot → 開啟事件表單（預填時間）
- **Drag create：** 拖拉空白 slots → preview draft block → 放開後開啟表單
- **Drag move：** 拖拉既有 event block → preview 移動位置 → 放開後 commit mutation
- **Resize：** 拖拉 event 上/下邊緣 → preview 調整時間 → 放開後 commit mutation
- **Tap edit：** 點擊既有 event → 開啟編輯表單
- **Rollback：** mutation 失敗後 UI 恢復至操作前狀態

**非功能性需求：**
- drag 過程不打 API（只更新 preview state）
- 每次 pointer move 不重算完整 widget tree
- Web / Mobile 使用共用互動邏輯，只在 gesture adapter 層分流
- 1 小時 snap 對齊

**業務規則：**
- 同一時間只能有一個主互動狀態
- Preview block 不直接更新資料庫
- drag 超出 dayStart/dayEnd 邊界時截斷（Truncation）
- duration < 1 小時的結果直接 Reject（不 commit）
- 不允許跨日 drag

## 4. 技術變更總覽

| 元件 | 類型 | 說明 | 風險 | 依賴 |
|------|------|------|------|------|
| `WeekViewInteractionController` | New | 互動狀態機 NotifierProvider，管理所有互動狀態轉換 | High | EPIC-02 |
| `WeekViewUiState` | New | 暫存互動 state（preview block, drag offset, active mode） | High | controller |
| `DragLayer` widget | New | 獨立繪製 drag preview block（不放在 grid widget tree 內）| High | WeekGrid |
| Gesture handling（GestureDetector） | New | tap / long press / pan handlers on HourSlot + EventBlock | High | DragLayer |
| Web pointer event adapter | New | 滑鼠 down/move/up 轉換為互動狀態事件 | Medium | gesture layer |
| Event form Modal/Sheet | New | 建立/編輯事件，自適應 web（side panel）/ mobile（bottom sheet）| Medium | EPIC-02 |
| Mutation rollback logic | New | async mutation 失敗後恢復 optimistic state | High | provider |

## 5. 測試策略

**Unit Test：**
- `WeekViewInteractionController` — 每個狀態轉換都要有 test case
- Truncation logic — drag 超界後截斷結果正確
- Rejection logic — duration < 1h 時不 commit
- Snap 計算 — 時間對齊到整點

**Widget Test：**
- `DragLayer` — preview block 在正確位置顯示
- Tap create → 表單開啟並預填正確時間
- 互動衝突：拖拉中點擊另一個事件不觸發新狀態

**Integration Test：**
- Drag create → 表單 → 儲存 → 週視圖更新
- Drag move → mutation 成功 → 事件位置更新
- Drag move → mutation 失敗 → 事件位置 rollback

## 6. 驗收標準

- [ ] Tap 空白 slot → 事件表單開啟（預填時間）
- [ ] Drag 空白 slots → preview block 顯示 → 放開 → 表單開啟
- [ ] Drag 事件 → preview 移動 → 放開 → mutation → UI 更新
- [ ] Resize 事件 → preview 調整 → 放開 → mutation → UI 更新
- [ ] Tap 事件 → 編輯表單開啟
- [ ] Mutation 失敗 → UI rollback 至操作前狀態
- [ ] Web / Mobile 行為一致
- [ ] Drag 超界自動截斷，不 crash
- [ ] Duration < 1h 的 drag 結果被 reject

## 7. 開放問題與風險

- **Risk（High）：** Flutter Web 的 pointer event 與 touch gesture 在 GestureDetector 上有已知衝突，需要測試後才知道最終解法
- **Risk（High）：** DragLayer 如果放在 widget tree 中可能造成 rebuild 效能問題，需使用 Overlay 或獨立 RepaintBoundary
- **Assumption：** Mobile 使用 Flutter 原生 GestureDetector + Draggable，Web 使用 MouseRegion + Listener

---

## EPIC-03 Tickets

| Ticket | 標題 | Story Points |
|--------|------|--------------|
| WP-017 | WeekViewInteractionController（狀態機完整實作，含所有狀態轉換） | 8 |
| WP-018 | DragLayer widget + preview block 渲染（獨立 layer，不影響 grid rebuild） | 5 |
| WP-019 | Tap create flow（tap slot → 預填表單 → 儲存 → 更新） | 3 |
| WP-020 | Drag create flow（drag empty slots → preview → 表單 → 儲存） | 5 |
| WP-021 | Drag move flow（drag event block → preview → commit → rollback on fail） | 5 |
| WP-022 | Resize flow（drag top/bottom handle → preview → commit → rollback） | 5 |
| WP-023 | Event form（建立/編輯，self-adaptive: bottom sheet / side panel） | 3 |

**EPIC-03 總 Story Points：34**

---
---

# EPIC-04：Availability & Statistics

## 1. Epic 概述

**目的：** 實作可用時段計算引擎與統計資訊頁面，讓使用者能看到本週已安排、可用時數與每日空檔。

**使用者價值：** 產品的核心差異化功能——使用者能快速知道「我這週還有多少時間可以用」。

**範圍：**
- 包含：UnavailableBlock CRUD、AvailabilityCalculationService、每日/週統計 providers、統計頁 UI
- 不包含：recurrence unavailable blocks（EPIC-05）

## 2. 目標與成功指標

**主要目標：** 可用時段計算結果正確，事件變更後統計 < 100ms 更新，使用者能在首頁直接看到本週剩餘時數。

**成功指標：**
- 可用時段 = 可規劃範圍 − unavailable blocks − 已安排事件（無重複扣除）
- 每日剩餘時數正確顯示
- 統計數字在事件 CRUD 後立即更新（< 100ms，local derived state）
- 最長連續可用時段正確計算

## 3. 需求摘要

**功能性需求：**
- `UnavailableBlock` CRUD（設定頁：固定不可用時段管理）
- `CalculateAvailabilityService`：以 domain service 實作
  - 輸入：weekRange + settings + events + unavailableBlocks
  - 輸出：weekly_scheduled_hours, weekly_available_hours, daily_available_hours, continuous_available_slots, category_breakdown
- `WeeklySummaryProvider`（Riverpod derived state）
- 週視圖首頁顯示：本週已安排 / 可用時數 summary card
- 統計頁：各類別時數分布、每日剩餘時數列表、最長空檔

**業務規則：**
- 可用時段 = dayStart–dayEnd 範圍 − unavailable blocks − events
- blocks 與 events 重疊時只扣一次（不重複計算）
- 統計計算全部是 derived state，不額外持久化到資料庫
- 所有統計由 weekCalendarProvider + unavailableBlocksProvider 組合計算

## 4. 技術變更總覽

| 元件 | 類型 | 說明 | 風險 | 依賴 |
|------|------|------|------|------|
| `UnavailableBlock` domain entity + repo + CRUD | Enhancement | 補完 domain model 與 Supabase CRUD | Low | EPIC-02 |
| `CalculateAvailabilityService` | New | 核心可用時段計算演算法 | Medium | domain entities |
| `WeeklySummaryProvider` | New | derived state provider，組合 events + blocks | Medium | CalendarProvider |
| Summary card widget | New | 首頁週摘要卡片 | Low | provider |
| Statistics page UI | New | 統計頁（類別分布、每日空檔、最長連續時段） | Low | provider |
| Unavailable blocks settings UI | New | 設定頁：固定不可用時段列表與新增 | Low | repo |

## 5. 測試策略

**Unit Test（最重要）：**
- `CalculateAvailabilityService` — 各種 overlap 情境
- 邊界條件：block 與 event 完全重疊、部分重疊、不重疊
- 連續可用時段計算正確性
- category breakdown 加總正確

**Widget Test：**
- Summary card 顯示數字正確
- 統計頁各區塊 render 正確

## 6. 驗收標準

- [ ] 固定不可用時段可在設定頁新增、編輯、刪除
- [ ] 週視圖顯示 unavailable block（視覺上有區別）
- [ ] 本週已安排時數、可用時數、每日剩餘時數正確計算
- [ ] 事件 CRUD 後統計立即更新（< 100ms）
- [ ] 統計頁正確顯示類別分布與每日空檔
- [ ] CalculateAvailabilityService unit test 全通過

---

## EPIC-04 Tickets

| Ticket | 標題 | Story Points |
|--------|------|--------------|
| WP-024 | UnavailableBlock CRUD（domain + Supabase + 設定頁 UI） | 3 |
| WP-025 | CalculateAvailabilityService（核心演算法 + 完整 unit test） | 5 |
| WP-026 | WeeklySummaryProvider（derived state：週統計 + 每日統計） | 3 |
| WP-027 | 週視圖首頁 Summary Card（已安排 / 可用 / 每日剩餘） | 2 |
| WP-028 | 統計頁 UI（類別分布、每日空檔、最長連續時段） | 3 |
| WP-029 | 週視圖顯示 UnavailableBlock 區塊（視覺樣式） | 2 |

**EPIC-04 總 Story Points：18**

---
---

# EPIC-05：Recurrence Engine

## 1. Epic 概述

**目的：** 實作重複事件邏輯，包含 recurrence rule 定義、週視圖展開、CRUD 操作（此次 / 整個系列），以及 unavailable block 的重複支援。

**使用者價值：** 使用者能建立每週固定的習慣事件（例如每週三健身），週視圖自動展開顯示，不需要手動重複建立。

**範圍：**
- 包含：RecurrenceRule domain model、ExpandRecurrenceService、recurring event CRUD（MVP 簡化版：改整個系列 or 刪整個系列）、UnavailableBlock recurrence
- 不包含：「只改這一次」的 exception occurrence 管理（MVP 先不做）、monthly recurrence（MVP 先只做 daily / weekly）

## 2. 目標與成功指標

**主要目標：** 使用者能建立 daily / weekly 重複事件，週視圖正確展開顯示，且 DB 中只存 rule 定義，不無限展開。

**成功指標：**
- 重複事件在週視圖中正確展開（每週只展開當週 occurrences）
- 可設定 weekly recurrence with specific weekday(s)
- 可設定 until date 或 count 限制
- 刪除重複事件時可選擇「刪除整個系列」

## 3. 需求摘要

**功能性需求：**
- `RecurrenceRule` domain entity：`frequency`（none/daily/weekly）、`interval`、`byWeekday`（List）、`until`、`count`
- `ExpandRecurrenceService`：給定 weekRange，將 recurring events 展開為當週 occurrences
- Recurring event CRUD：
  - 建立：設定 recurrence rule
  - 編輯：修改整個系列
  - 刪除：刪除整個系列（MVP 先不做 exception occurrence）
- `UnavailableBlock` 補完 recurrence 欄位支援
- Event form：加入 recurrence rule 設定 UI

**業務規則：**
- DB 儲存 rule definition，不預先展開
- 展開只在前端 application layer 做（`ExpandRecurrenceService`）
- 展開範圍只到當週可視範圍，不全量計算
- `until` 日期以使用者時區語意為準
- 每週展開時要考慮 `week_starts_on` 設定

## 4. 技術變更總覽

| 元件 | 類型 | 說明 | 風險 | 依賴 |
|------|------|------|------|------|
| `RecurrenceRule` entity（freezed） | New | frequency, interval, byWeekday, until, count | Medium | EPIC-02 |
| `event_recurrence_rules` DB schema activation | Enhancement | Phase 1 已預建 schema，Phase 4 啟用 | Low | DB Schema |
| `ExpandRecurrenceService` | New | 依 weekRange 展開 recurring events | High | RecurrenceRule |
| `CalendarRepositoryImpl` 更新 | Enhancement | 存取 recurrence_rules table | Medium | repo impl |
| Event form recurrence UI | Enhancement | 新增重複規則設定（頻率、週幾、結束條件） | Medium | Event form |
| Delete recurrence dialog | New | 確認刪除整個系列 | Low | EPIC-03 |

## 5. 測試策略

**Unit Test（最重要）：**
- `ExpandRecurrenceService` — daily / weekly / with byWeekday
- 邊界條件：`until` 在當週中間、`count` = 1、跨時區展開
- 週起始日影響展開結果
- `interval > 1` 的隔週展開

**Integration Test：**
- 建立 weekly recurring event → 下週 / 上週正確顯示
- 刪除系列 → 所有 occurrences 消失

## 6. 驗收標準

- [ ] 可在 Event form 設定 daily / weekly recurrence
- [ ] 週視圖正確展開當週 occurrences
- [ ] 下週切換後，recurring events 在正確日期展開
- [ ] 可設定 until date / count 限制重複次數
- [ ] 刪除系列後所有 occurrences 從週視圖消失
- [ ] ExpandRecurrenceService unit test 全通過（含邊界條件）
- [ ] DB 中只存 rule，不有展開記錄

## 7. 開放問題與風險

- **Risk（High）：** 時區 + 週起始日 + until date 三者組合的邊界條件複雜，需要詳細 unit test matrix
- **Risk（Medium）：** byWeekday + interval 組合（例如「每兩週的週一、週三」）的展開邏輯需要仔細驗證
- **Defer：** 「只改這一次」的 exception occurrence 留到 MVP 後版本

---

## EPIC-05 Tickets

| Ticket | 標題 | Story Points |
|--------|------|--------------|
| WP-030 | RecurrenceRule domain entity + DB schema activation | 2 |
| WP-031 | ExpandRecurrenceService（含完整 unit test matrix） | 8 |
| WP-032 | Recurring event CRUD（建立/編輯整個系列/刪除整個系列） | 5 |
| WP-033 | UnavailableBlock recurrence 支援 + 更新 AvailabilityService | 3 |
| WP-034 | Event form recurrence UI + 刪除確認 dialog | 3 |

**EPIC-05 總 Story Points：21**

---
---

# EPIC-06：Polish & Production Readiness

## 1. Epic 概述

**目的：** 補強 Web 響應式佈局、完善 loading/error states、強化測試覆蓋率、建立 CI/CD，並準備正式上線。

**使用者價值：** 提供更流暢、更完整的使用體驗，確保產品在真實環境穩定運作。

**範圍：**
- 包含：responsive web layout、loading/error states、測試補強、analytics/logging、GitHub Actions CI/CD、Vercel 部署設定
- 不包含：App Store / Google Play 上架流程（需另立計畫）

## 2. 目標與成功指標

**主要目標：** `flutter analyze` 零 warning、unit test 覆蓋率 > 80%（domain + application layer）、CI 在每次 push 自動執行、Flutter Web 部署至 Vercel。

## 3. 技術變更總覽

| 元件 | 類型 | 說明 | 風險 | 依賴 |
|------|------|------|------|------|
| Responsive breakpoints + adaptive layouts | Enhancement | Web side panel vs mobile bottom sheet | Low | EPIC-03 |
| Loading/error states 補完 | Enhancement | 所有 async provider 的 loading/error UI | Low | 所有 Epic |
| Test 補強 | Enhancement | 補齊 domain/application unit tests + 關鍵 widget tests | Low | 所有 Epic |
| Analytics event setup | New | 關鍵互動 logging（create/edit/delete/week switch） | Low | 無 |
| GitHub Actions CI | New | push 觸發 flutter analyze + flutter test | Low | 無 |
| Vercel 部署設定 | New | flutter build web + Vercel rewrite rules | Low | EPIC-01 |

## 4. 驗收標準

- [ ] Web 在 375px–1440px 全部 breakpoint 正常顯示
- [ ] 所有 async 流程都有 loading indicator 與 error 提示
- [ ] domain + application layer unit test 覆蓋率 > 80%
- [ ] `flutter analyze` 零 warning
- [ ] CI 在 push 後 < 5 分鐘完成 analyze + test
- [ ] Flutter Web 可在 Vercel 正常部署，URL 直接刷新不 404

---

## EPIC-06 Tickets

| Ticket | 標題 | Story Points |
|--------|------|--------------|
| WP-035 | Responsive web layout（breakpoints + adaptive modal/side panel） | 3 |
| WP-036 | Loading/error states 補完（所有 async provider + 離線提示） | 3 |
| WP-037 | Test 補強（domain unit tests + widget tests + integration tests） | 5 |
| WP-038 | Analytics & Logging（關鍵事件 logging + optional analytics） | 2 |
| WP-039 | GitHub Actions CI + Vercel 部署設定 | 3 |

**EPIC-06 總 Story Points：16**

---
---

# 風險矩陣評估

## 評估維度（每項 1–3 分，滿分 21）

| 維度 | Low(1) | Medium(2) | High(3) |
|------|--------|-----------|---------|
| Scope | ≤3 files | 4–10 files | 10+ files |
| Dependencies | 無前置依賴 | 部分前置需求 | 強依賴多 Epic |
| Blocking | 獨立 | 軟依賴 1–2 | 強 Blocker |
| Stability | 既有 pattern | 部分未知 | 全新方案 |
| UX Impact | 後端/內部 | 次要流程 | 核心使用者旅程 |
| Testing | 簡單斷言 | 需要新 mock | 複雜 E2E |
| Reversibility | 易還原 | 中等還原成本 | DB migration/breaking |

## Epic 風險評分

| Epic | Scope | Deps | Block | Stability | UX | Test | Revert | **總分** | **等級** |
|------|-------|------|-------|-----------|-----|------|--------|---------|---------|
| EPIC-01 Foundation | 1 | 1 | 1 | 1 | 1 | 1 | 1 | **7** | 🟢 Low |
| EPIC-02 Calendar Core | 2 | 2 | 2 | 2 | 2 | 2 | 2 | **14** | 🟡 Medium |
| EPIC-03 Interactions | 3 | 3 | 3 | 3 | 3 | 3 | 2 | **20** | 🔴 High |
| EPIC-04 Availability | 2 | 2 | 2 | 2 | 3 | 2 | 1 | **14** | 🟡 Medium |
| EPIC-05 Recurrence | 2 | 2 | 2 | 3 | 2 | 3 | 2 | **16** | 🟡 Medium |
| EPIC-06 Polish | 2 | 1 | 1 | 1 | 1 | 2 | 1 | **9** | 🟢 Low |

**高風險 Epic 處理建議：**
- **EPIC-03（20分）：** 建議先做 WP-017（InteractionController）的 spike/POC，確認 Flutter Web pointer event 方案後再全力開發
- **EPIC-05（16分）：** ExpandRecurrenceService 建議先寫完整 test matrix，再實作邏輯

---

# 全域 Ticket 清單

| Ticket | 標題 | Epic | Points | 前置條件 |
|--------|------|------|--------|---------|
| WP-001 | Flutter 專案初始化 + pubspec.yaml | EPIC-01 | 2 | — |
| WP-002 | AppTheme 系統 | EPIC-01 | 3 | WP-001 |
| WP-003 | AppRouter 設定 | EPIC-01 | 2 | WP-001 |
| WP-004 | 環境設定 | EPIC-01 | 2 | WP-001 |
| WP-005 | Core 工具建立 | EPIC-01 | 2 | WP-001 |
| WP-006 | Supabase 連線初始化 | EPIC-01 | 2 | WP-004 |
| WP-007 | 匿名 Auth 初始化 | EPIC-01 | 3 | WP-006 |
| WP-008 | Feature folder scaffold | EPIC-01 | 1 | WP-001 |
| WP-009 | Domain entities（freezed） | EPIC-02 | 3 | WP-008 |
| WP-010 | CalendarRepository + Supabase impl | EPIC-02 | 5 | WP-009, WP-006 |
| WP-011 | Week range domain logic | EPIC-02 | 3 | WP-009 |
| WP-012 | 週視圖靜態 UI | EPIC-02 | 5 | WP-011, WP-002 |
| WP-013 | EventBlock widget | EPIC-02 | 5 | WP-012 |
| WP-014 | 事件 CRUD use cases + providers + 表單 | EPIC-02 | 5 | WP-010, WP-013 |
| WP-015 | 當週事件載入流程 | EPIC-02 | 3 | WP-014 |
| WP-016 | Settings baseline | EPIC-02 | 3 | WP-010 |
| WP-017 | WeekViewInteractionController（狀態機） | EPIC-03 | 8 | WP-015 |
| WP-018 | DragLayer widget + preview rendering | EPIC-03 | 5 | WP-017 |
| WP-019 | Tap create flow | EPIC-03 | 3 | WP-018 |
| WP-020 | Drag create flow | EPIC-03 | 5 | WP-018 |
| WP-021 | Drag move flow | EPIC-03 | 5 | WP-018 |
| WP-022 | Resize flow | EPIC-03 | 5 | WP-018 |
| WP-023 | Event form（adaptive modal/sheet） | EPIC-03 | 3 | WP-014 |
| WP-024 | UnavailableBlock CRUD | EPIC-04 | 3 | WP-010 |
| WP-025 | CalculateAvailabilityService | EPIC-04 | 5 | WP-024, WP-015 |
| WP-026 | WeeklySummaryProvider | EPIC-04 | 3 | WP-025 |
| WP-027 | 週視圖 Summary Card | EPIC-04 | 2 | WP-026 |
| WP-028 | 統計頁 UI | EPIC-04 | 3 | WP-026 |
| WP-029 | 週視圖 UnavailableBlock 視覺 | EPIC-04 | 2 | WP-024, WP-012 |
| WP-030 | RecurrenceRule entity + DB activation | EPIC-05 | 2 | WP-009 |
| WP-031 | ExpandRecurrenceService + unit tests | EPIC-05 | 8 | WP-030 |
| WP-032 | Recurring event CRUD | EPIC-05 | 5 | WP-031, WP-014 |
| WP-033 | UnavailableBlock recurrence 支援 | EPIC-05 | 3 | WP-031, WP-024 |
| WP-034 | Event form recurrence UI | EPIC-05 | 3 | WP-032 |
| WP-035 | Responsive web layout | EPIC-06 | 3 | EPIC-03, EPIC-04 |
| WP-036 | Loading/error states 補完 | EPIC-06 | 3 | All Epics |
| WP-037 | Test 補強 | EPIC-06 | 5 | All Epics |
| WP-038 | Analytics & Logging | EPIC-06 | 2 | EPIC-03 |
| WP-039 | GitHub Actions CI + Vercel 部署 | EPIC-06 | 3 | EPIC-01 |

**總計：39 Tickets / 138 Story Points**

---

# 開放問題 & 全域假設

## 開放問題

1. **Supabase dev project 是否已建立？** — 需在 WP-006 前確認 URL / anon key
2. **DB Schema migrations 的執行方式？** — 是否用 Supabase CLI (`supabase db push`) 或手動 SQL？建議在 EPIC-01 就決定
3. **Flutter Web 的 pointer event 方案** — WP-017 前需要做 spike，確認 GestureDetector vs Listener vs MouseRegion 在 Web 的組合方式
4. **「只改這一次」的 recurring occurrence exception** — 已 defer 至 MVP 後，但 DB schema 是否需要預留 `exception_dates` 欄位？

## 全域假設

- 開發者使用 Flutter 3.x / Dart 3.x
- Supabase dev + prod project 各自獨立
- iOS / Android 開發使用 macOS（需要 Xcode for iOS build）
- Web 部署至 Vercel
- 版本控管使用 Git + GitHub
- MVP 使用者：單一使用者本人，無多人需求

---

# 下一步

執行 Implementation Plan 生成：

```
/create-implementation-plan EPIC-01
```

建議先從 EPIC-01 開始，完成後再進行 EPIC-02，依序執行。
