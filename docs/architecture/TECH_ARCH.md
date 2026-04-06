# 個人行事曆 App + 網站
# Technical Architecture Document
> Version: v1.0 | Status: Draft | Scope: MVP
> Platform: Flutter (iOS / Android / Web) + Supabase
> 最後更新：2026-04-05

---

## 1. 文件目的

本文件用於定義本專案在 MVP 階段的技術架構與實作準則，目的是在正式開發前，先對以下內容完成對齊：

1. 專案技術選型
2. Flutter 專案結構
3. App 與 Web 的程式碼共用策略
4. 狀態管理方案
5. 前端分層與模組設計
6. 後端與資料存取方式
7. 時間與行事曆領域模型設計原則
8. 測試策略
9. 部署與環境策略
10. MVP 階段的工程邊界與後續擴充方向

本文件的角色不是產品需求文件（PRD），而是提供工程實作時的共同基準，避免開發過程中反覆改架構。

---

## 2. 專案背景與技術前提

本產品是一個以「週」為核心的個人時間規劃工具，主要提供：

- 週視圖查看
- 事件新增 / 編輯 / 刪除
- 可用時段計算
- 固定不可用時段排除
- 重複排程
- 統計資訊呈現

目前已確認的技術與產品前提如下：

- 前端平台：Flutter
- 支援端：iOS / Android / Web
- 後端：Supabase
- 資料庫：PostgreSQL
- 驗證：Supabase Auth（匿名模式預設，可升級帳號）
- 未來可能串接：Google Calendar
- MVP 使用者：單一使用者為主
- 互動重點：週視圖、drag create、drag move、resize、tap edit
- 核心風險：時間模型正確性、互動複雜度、跨平台一致性

---

## 3. 技術選型定案

### 3.1 前端

- Framework: Flutter
- Language: Dart
- Target: iOS / Android / Web

### 3.2 後端

- BaaS: Supabase
- Database: PostgreSQL
- Auth: Supabase Auth
- API access: Supabase SDK + 必要時使用 RPC / Edge Functions

### 3.3 狀態管理

- 採用：Riverpod（搭配 riverpod_generator 使用 code generation）
- 不採用：BLoC、Provider 作為主體架構

### 3.4 本地儲存

- `flutter_secure_storage`：儲存 token 相關資訊
- `shared_preferences`：儲存輕量 UI 設定
- MVP 不先做完整離線優先架構

### 3.5 Routing

- 採用：go_router

### 3.6 日期與時間處理

- 使用 Dart `DateTime` 作為基礎
- 搭配 `timezone` package 處理時區轉換
- 搭配 `intl` package 處理本地化日期格式
- 週邏輯、可用時段計算、重複事件展開，透過 domain layer 封裝
- 不允許在 UI 層直接寫複雜時間計算邏輯

---

## 4. 主要 Flutter 套件

以下為 MVP 階段確認使用的核心 package，開發時以此為準，避免各自引入功能重複的替代套件：

| 類別 | Package | 用途 |
|------|---------|------|
| 狀態管理 | `flutter_riverpod` + `riverpod_annotation` | 狀態管理主體 |
| Code Generation | `riverpod_generator` + `build_runner` | Riverpod provider 自動生成 |
| 資料模型 | `freezed` + `freezed_annotation` | Immutable data class + union type |
| JSON | `json_serializable` | DTO 序列化 |
| 路由 | `go_router` | 頁面路由 |
| 後端 | `supabase_flutter` | Supabase SDK |
| 本地儲存 | `shared_preferences` | 輕量設定 |
| 安全儲存 | `flutter_secure_storage` | Token 儲存 |
| 時區 | `timezone` | 時區轉換 |
| 本地化格式 | `intl` | 日期格式顯示 |

**注意事項：**
- `freezed` 用於 domain entity、value object 與 union state，不強制用在所有 DTO
- 拖曳互動優先使用 Flutter 原生 `GestureDetector` + `Draggable`，若遇到跨平台問題再評估補充套件
- 圖示使用 Flutter 內建 `Icons` 或 `material_symbols_icons`，不引入大型 icon library

---

## 5. 為什麼選 Riverpod

本專案狀態管理選擇 Riverpod，原因如下：

### 5.1 相較 Provider

Provider 適合簡單專案，但本產品的核心互動包含：

- 週切換
- 事件資料查詢
- drag create / move / resize
- 本週統計
- recurrence 展開後的畫面資料投影
- Web / Mobile 共用狀態邏輯

這些需求已超出單純 ChangeNotifier 為主的簡單共享狀態情境。

### 5.2 相較 BLoC

BLoC 在事件驅動、狀態可追蹤性與大型團隊規範上有優勢，但本專案目前為個人或小型開發型態，BLoC 會帶來額外 boilerplate、較高的開發與維護成本，對快速調整互動細節較不靈活。

### 5.3 Riverpod 的適配性

Riverpod 能兼顧：狀態依賴關係清楚、容易做 async data flow、易測試、不綁定 widget tree、適合把 UI state 與 domain/application state 分開、可支援 feature module 漸進式擴充。

**結論：本專案以 Riverpod 作為主狀態管理方案。**

---

## 6. 架構總覽

本專案採用：

- Flutter 單一 codebase
- Feature-first + layered architecture
- UI / Application / Domain / Data 四層切分
- 將「時間規則、週視圖邏輯、recurrence 處理、可用時段計算」集中在 domain/application，而不是散落在 widget 中

### 6.1 架構原則

1. UI 不直接依賴 Supabase response schema
2. Domain model 不直接等同 database table model
3. 互動狀態與資料狀態分離
4. 時間計算邏輯集中管理
5. Flutter App 與 Web 儘量共用：domain、repository、application logic、most UI components、theme system
6. 平台差異只放在 platform adapter / presentation 細節層

---

## 7. 專案資料夾結構

```
lib/
  app/
    app.dart
    router/
      app_router.dart
    theme/
      app_theme.dart
      app_colors.dart
      app_text_styles.dart
    config/
      env.dart
      constants.dart

  core/
    error/
      app_exception.dart
      failure.dart
    utils/
      date_utils.dart
      duration_utils.dart
      color_utils.dart
    extensions/
      datetime_extensions.dart
      duration_extensions.dart
    services/
      supabase_service.dart
      logger_service.dart
    widgets/
      app_scaffold.dart
      loading_view.dart
      error_view.dart

  shared/
    models/
    enums/
    value_objects/

  features/
    auth/
      presentation/
      application/
      domain/
      data/

    calendar/
      presentation/
        pages/
          week_calendar_page.dart
        widgets/
          week_grid.dart
          time_axis.dart
          day_column.dart
          event_block.dart
          drag_layer.dart
          current_time_indicator.dart
        controllers/
          week_view_interaction_controller.dart
        state/
          selected_week_provider.dart
          week_view_ui_state.dart

      application/
        providers/
          week_calendar_provider.dart
          weekly_summary_provider.dart
        services/
          build_week_view_service.dart
          calculate_availability_service.dart
          expand_recurrence_service.dart

      domain/
        entities/
          calendar_event.dart
          recurring_rule.dart
          unavailable_block.dart
          calendar_category.dart
          week_range.dart
          time_slot.dart
        value_objects/
          event_id.dart
          category_id.dart
        repositories/
          calendar_repository.dart
        usecases/
          get_week_events.dart
          create_event.dart
          update_event.dart
          delete_event.dart
          get_week_summary.dart
          get_available_slots.dart
        rules/
          recurrence_rule_engine.dart
          overlap_rule.dart
          availability_rule.dart

      data/
        models/
          calendar_event_model.dart
          recurring_rule_model.dart
          unavailable_block_model.dart
          category_model.dart
        datasources/
          calendar_remote_datasource.dart
        repositories/
          calendar_repository_impl.dart
        mappers/
          calendar_event_mapper.dart

    settings/
      presentation/
      application/
      domain/
      data/

    statistics/
      presentation/
      application/
      domain/
      data/

main.dart
```

---

## 8. 分層責任定義

### 8.1 Presentation Layer

**負責：** 頁面、Widget、使用者互動、UI state、呼叫 provider / use case、顯示 loading / error / success

**不負責：** 直接寫 SQL、直接調 Supabase table schema、寫複雜 recurrence 計算、寫 availability 演算法核心

### 8.2 Application Layer

**負責：** 協調 use case、組裝 UI 所需資料、將 domain output 轉為畫面 view model、控制查詢週範圍、統計資料、拖拉後更新流程

### 8.3 Domain Layer

**負責：** 商業規則、事件與時間邏輯、recurrence 展開規則、可用時段計算規則、overlap / validation 規則

這一層必須盡量與 UI、Supabase 解耦，是專案中最需要穩定的部分。

### 8.4 Data Layer

**負責：** Supabase 存取、DTO / model mapping、repository implementation、remote datasource、後端錯誤轉換

---

## 9. Feature Module 設計

MVP 階段至少切成以下模組：

### 9.1 auth
處理登入、session、單使用者初始化、匿名 → 帳號升級流程。

### 9.2 calendar
核心模組，包含：週視圖、事件 CRUD、拖拉互動、recurrence 展開、可用時段計算。

### 9.3 settings
包含：weekStartsOn、dayStartHour / dayEndHour、default categories、fixed unavailable blocks。

### 9.4 statistics
包含：本週已安排時數、未安排時數、分類分布、每日剩餘時數。

---

## 10. App 與 Web 共用策略

### 10.1 共用原則

Flutter App 與 Flutter Web 共用以下內容：
- domain entities
- repository interfaces
- application services
- state management
- 大部分 presentation widgets
- theme system

### 10.2 可能有差異的部分

| 差異點 | Web | Mobile |
|--------|-----|--------|
| 拖曳手勢 | 滑鼠 / 觸控板事件 | Touch gesture |
| 捲動行為 | 需注意 nested scroll 與 pointer event | 注意手勢衝突與效能 |
| 鍵盤操作 | 未來可支援快捷鍵 | 先不強制 |
| 對話框版面 | side panel / dialog | bottom sheet / full screen form |

### 10.3 實作原則

- 不分開維護兩套 page logic
- 只在 layout 與 interaction adapter 層做條件分流
- 使用 responsive breakpoint 決定：modal vs side panel、compact vs expanded summary panel、drag handle UI 呈現方式

---

## 11. 路由設計

採用 `go_router`。

### 11.1 MVP 路由

```
/
  -> week calendar home

/event/new
/event/:id/edit

/statistics

/settings
/settings/categories
/settings/unavailable-blocks
```

### 11.2 路由原則

- 主要頁面維持淺路由
- 事件建立 / 編輯可用 modal route 或 adaptive route
- Web 要保留可直接刷新回到對應畫面的能力
- 不將 transient drag state 放進 URL

---

## 12. 狀態管理策略

### 12.1 狀態分類

**A. Remote/Data State** — 來自 Supabase / repository 的資料（當週事件列表、類別列表、使用者設定、不可用時段設定）。使用 Riverpod async provider 管理。

**B. Derived State** — 由資料計算而來（本週總安排時數、每日剩餘時數、分類統計、展開後的事件區塊、連續可用時段）。應透過 provider 組合與 domain/application service 計算，不手動同步維護。

**C. UI Interaction State** — 暫時性互動狀態（正在 drag create、正在 resize 哪個 event、hover slot、selected event、editing mode、current visible week）。不應直接寫回資料庫，且應與 repository 層分離。

### 12.2 Provider 類型建議

| Provider 類型 | 使用時機 |
|--------------|---------|
| `AsyncNotifierProvider` | 遠端資料抓取與 mutation 流程 |
| `NotifierProvider` | 複雜但非 async 的互動狀態 |
| `StateProvider` | 簡單 UI state |
| `Provider` | derived state / selector |

---

## 13. 行事曆核心領域模型

### 13.1 CalendarEvent

代表單一事件定義，不一定等於單一畫面 block。

```
id
userId
title
description
categoryId
startAt         // UTC timestamp
endAt           // UTC timestamp
isAllDay
recurrenceRule
sourceType      // internal / google（預留）
sourceEventId   // 外部來源預留
createdAt
updatedAt
deletedAt
```

### 13.2 RecurrenceRule

MVP 至少支援：none、daily、weekly、monthly（可選）、interval、byWeekday、until / count

> 注意：資料庫中儲存的是 recurrence definition，不是無限展開結果。

### 13.3 UnavailableBlock

固定不可用時段，例如：睡眠、通勤、固定會議、每週固定私人安排。這類資料是可用時段計算的重要輸入。

### 13.4 Category

事件分類，例如：工作、學習、運動、生活、社交、休息。

### 13.5 WeekRange / TimeSlot

作為 domain value object，避免到處直接傳 DateTime。

---

## 14. 時間處理原則

這是本專案最重要的工程規則之一。

### 14.1 統一原則

1. 資料庫時間欄位一律存 UTC timestamp
2. UI 顯示時轉換為使用者時區
3. 週起始日由 user setting 決定
4. 畫面格子以 local time 顯示
5. recurrence 展開時要以使用者時區語意為準，不可只用 naive UTC 運算

### 14.2 禁止事項

- 不能在 widget 中直接散寫 `DateTime.now()` 比對邏輯
- 不能每個畫面自己計算週範圍
- 不能混用 local time 與 UTC 而沒有明確 boundary

### 14.3 必須集中管理的計算

start of week / end of week、slot rounding、event duration、overlap detection、recurrence expansion、availability calculation

---

## 15. 可用時段計算策略

### 15.1 定義

```
可用時段 = 可規劃範圍 - 已安排事件 - 固定不可用時段
```

### 15.2 輸入

- user setting: dayStartHour / dayEndHour
- selected week range
- expanded events in current week
- unavailable blocks in current week

### 15.3 輸出

- weekly scheduled hours
- weekly available hours
- daily available hours
- continuous available slots
- category breakdown

### 15.4 實作位置

核心演算法放在 domain/application service，UI 只接結果，不重算商業邏輯。

---

## 16. 週視圖互動架構原則

週視圖是最複雜的互動區。互動狀態機（states & transitions）另見 `WEEK_VIEW_STATE_MACHINE.md`。

### 16.1 MVP 需要支援

- tap slot → create event
- drag on empty slots → create event
- drag existing block → move event
- drag handle → resize event
- tap event → open edit
- switch week

### 16.2 技術原則

- UI 中要有獨立 interaction controller / state
- drag 過程中的 preview block 不直接更新資料庫
- drop 完成後才觸發 mutation
- mutation 等待後端確認後才更新畫面
- 若 mutation 失敗，UI rollback 至操作前狀態

### 16.3 不建議做法

- 直接把 drag 狀態寫進 event entity
- 每次 pointer move 都打 API
- presentation 層直接決定所有 snapping / collision 規則

---

## 17. Repository 設計

### 17.1 Repository Interface 概念

```
CalendarRepository
- getEventsInRange(weekRange)
- createEvent(input)
- updateEvent(input)
- deleteEvent(eventId)
- getCategories()
- getUnavailableBlocks()
- getUserSettings()
- upsertUserSettings(input)
```

### 17.2 設計原則

- interface 放在 domain
- implementation 放在 data
- presentation / application 不知道 Supabase table 細節
- mapper 負責 model ↔ entity 轉換

---

## 18. Supabase 存取策略

### 18.1 優先方式

MVP 優先用：Supabase Dart SDK、table query、RPC（用於複雜統計或 recurrence 展開若需要）

### 18.2 何時用 RPC

當遇到以下情境可考慮：資料量變大前端展開 recurrence 成本高、統計查詢邏輯過重、要在 SQL 層處理某些 range filter / join 計算。

但 MVP 初期可先採前端抓取週範圍內原始資料，由 application/domain 進行展開與計算。先把規則定義清楚，比過早把邏輯塞進 SQL 更重要。

---

## 19. 認證策略與匿名升級流程

### 19.1 MVP 認證模式

採用 Supabase Anonymous Auth。使用者首次進入 App 時，Supabase 自動建立一個匿名 UUID（`auth.uid()`），無需任何輸入。所有資料以此 UUID 儲存，RLS 政策以 `auth.uid()` 做資料隔離。

### 19.2 帳號升級流程（可選）

使用者可選擇將匿名帳號升級為正式帳號（email / Google）。Supabase 支援 `linkIdentity()` 將匿名 session 與正式帳號綁定，升級後 `auth.uid()` 維持不變，所有現有資料自動繼承，不需要資料搬移。

**前端技術重點：**
- 匿名狀態下，`auth.currentUser?.isAnonymous == true`
- 升級後，`isAnonymous` 變為 `false`，`email` 欄位填入
- App 不需要感知底層 UUID 的存在，統一透過 `auth.currentUser` 取得身份
- `profiles` 與 `user_settings` 由 DB trigger（`handle_new_user`）在每個 auth user 建立時**自動**插入，包含匿名 user
- 前端**不**手動 upsert `profiles`，只呼叫 `signInAnonymously()` 後直接讀取 session

### 19.3 資料隔離原則

- 所有資料表皆有 `user_id` 欄位，對應 `auth.uid()`
- Supabase RLS policy 確保每位使用者只能讀寫自己的資料
- 前端不做 client-side user filter，完全依賴 RLS

---

## 20. Error Handling 策略

### 20.1 錯誤分層

| 層級 | 錯誤類型 |
|------|---------|
| Infra | network / auth / Supabase exception |
| Domain | 時間衝突、無效區間、結束時間早於開始時間 |
| UI | 表單欄位缺失、輸入格式不合法 |

### 20.2 錯誤處理原則

- datasource 捕捉 Supabase exception 並轉為 app-specific failure
- UI 不直接顯示底層錯誤字串
- 對 drag / move / resize 這類互動，要能 rollback

---

## 21. Testing 策略

### 21.1 測試分層

**A. Unit Test（最優先）**
- recurrence expansion
- availability calculation
- overlap rules
- week range calculation
- duration rounding
- mapper

**B. Widget Test**
- week grid rendering
- event block rendering
- summary card 顯示
- state changes 對 UI 的影響

**C. Integration Test**
- create event flow
- edit event flow
- week switch flow
- settings update flow

### 21.2 MVP 優先測試順序

1. Domain rules unit test
2. Application service unit test
3. 關鍵 widget test
4. 核心流程 integration test

---

## 22. 環境與設定管理

### 22.1 環境區分

| 環境 | 用途 |
|------|------|
| local | 本機開發，使用本地 / dev Supabase project |
| dev | CI 測試與 staging 驗證 |
| prod | 正式上線 |

### 22.2 管理內容

- Supabase URL / anon key（各環境分開）
- feature flags（若有）
- logging level

### 22.3 原則

- 不把敏感資訊硬寫在程式中，使用 `--dart-define` 或 `.env` 搭配 `flutter_dotenv`
- Web build 與 mobile build 使用同一套 env abstraction
- 本地與正式環境 Supabase project 完全分離

---

## 23. Build 與部署策略

### 23.1 Flutter Web

| 項目 | 決策 |
|------|------|
| 部署平台 | Vercel（靜態 hosting，搭配 `flutter build web`） |
| Build renderer | CanvasKit（效能較佳，適合週視圖複雜繪製） |
| 路由模式 | PathStrategy（URL 不帶 `#`，需 Vercel rewrite 規則） |

Vercel 需設定 rewrite rule：所有路徑導向 `index.html`，讓 go_router 處理路由。

### 23.2 iOS / Android

| 項目 | 說明 |
|------|------|
| iOS | Xcode build + TestFlight 測試，正式上架 App Store |
| Android | Gradle build + Google Play 內部測試軌道 |
| 簽名 / 憑證 | MVP 階段手動管理，不先做自動化 signing |

### 23.3 CI/CD（MVP 階段建議）

MVP 不強制 CI/CD，但建議至少設定：
- GitHub Actions：在 push 時執行 `flutter analyze` + `flutter test`
- Web build 可設定自動部署至 Vercel（git push 觸發）

### 23.4 環境變數注入

- Mobile：透過 `--dart-define` 在 build 指令中注入
- Web（Vercel）：透過 Vercel Environment Variables 設定，build 時由 CI 帶入

---

## 24. Logging 與觀測性

MVP 不需要完整 observability stack，但至少應有：
- API error logging
- mutation failure logging
- 關鍵互動事件 logging（create / update / delete event）
- optional analytics：week view opened、event created、week switched

若日後要分析使用者每週排程時數、空白時段使用率、最常使用的類別，analytics event naming 一開始就應保持穩定。

---

## 25. UI Theme 與 Design System 實作原則

### 25.1 Theme 集中管理

建立：colors、spacing、radius、typography、component tokens

### 25.2 禁止事項

- widget 內硬編顏色
- 不同頁面各自定義時間格尺寸規則
- 事件色彩與類別色彩沒有統一 token

### 25.3 週視圖共用元件

至少抽出：time axis、day header、hour slot、event block、drag overlay、summary card、category legend

---

## 26. 效能風險與對策

| 風險 | 對策 |
|------|------|
| 週視圖大量 widget rebuild | event block 使用 key 與局部 rebuild |
| drag 過程掉幀 | drag preview 使用獨立 layer |
| recurrence 展開過慢 | 只展開當前可視週範圍 |
| Web 捲動 + pointer event 卡頓 | 重計算集中在 service，不在 build 內做 |
| 統計重複計算 | 將 derived state 用 provider memoization |

---

## 27. 安全性與權限

### 27.1 MVP 前提

雖然目前為個人使用，但仍應維持基本使用者資料隔離設計。

### 27.2 原則

- 每筆 event / setting / category / unavailable block 都有 `user_id`
- 前端不信任 client-side user filter
- RLS 在 Supabase 層做資料隔離
- 未登入（含匿名初始化完成前）不可存取私人資料

---

## 28. 未來擴充預留

### 28.1 Google Calendar Sync

需預留欄位：`source_type`、`source_event_id`、`external_calendar_id`、`sync_status`、`last_synced_at`

### 28.2 通知提醒

未來可新增：reminder table、local notification / push integration

### 28.3 離線支援

MVP 不先做完整 offline-first，但 architecture 不應阻止未來加上：local cache、mutation queue、sync reconciliation

### 28.4 多人協作

目前不做，但資料模型不要假設所有內容都無法分享。未來若擴充共享 calendar，可再引入：calendar entity、membership、permissions

---

## 29. MVP 開發建議順序

### Phase 0：基礎架構
Flutter project bootstrap、theme / router / env / core setup、Supabase connection、auth baseline（匿名 auth 初始化）、feature folder scaffolding

### Phase 1：Calendar Core
week range logic、week grid UI、event CRUD、current week loading、settings baseline

### Phase 2：Interaction
tap create、drag create、drag move、resize、validation + rollback

### Phase 3：Availability & Statistics
unavailable blocks、available hours calculation、daily summary、category summary

### Phase 4：Recurrence
recurring rule model、weekly expansion、recurring event CRUD、edge case validation

### Phase 5：Polish
responsive web layout、loading / error states、test strengthening、analytics / logging

---

## 30. MVP 明確不做的工程範圍

以下不納入 MVP 主要架構目標：
- 複雜多人共享權限系統
- 雙向 Google Calendar 同步
- 完整 offline-first sync engine
- AI 自動排程
- 月視圖 / 年視圖的大型虛擬化渲染
- plugin architecture
- micro-frontend / monorepo 過度拆分

---

## 31. 架構結論

本專案 MVP 技術架構定案如下：

| 項目 | 決策 |
|------|------|
| 前端 | Flutter（iOS / Android / Web） |
| 狀態管理 | Riverpod + riverpod_generator |
| 路由 | go_router |
| 後端 | Supabase |
| 資料庫 | PostgreSQL |
| 架構風格 | Feature-first + layered architecture |
| 核心共用策略 | 單一 Flutter codebase，共用 domain / application / data / 多數 UI |
| Web 部署 | Vercel |
| 認證 | Supabase Anonymous Auth，可升級帳號 |

**最重要的架構原則只有一句話：**
> 把複雜度留在 domain / application，不要讓週視圖 widget 自己長出規則。
