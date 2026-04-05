# 個人行事曆 App + 網站
# 週視圖互動狀態機文件
> Version: v1.0 | Status: Draft | Scope: MVP
> Platform: Flutter (iOS / Android / Web)
> 最後更新：2026-04-05

---

## 1. 文件目的

本文件定義「週視圖」的互動狀態機（Interaction State Machine），目的是在正式開發前，先明確規範以下內容：

1. 週視圖中每一種互動模式的狀態
2. 每個狀態可以接收哪些事件
3. 狀態之間如何轉換
4. 哪些互動只更新暫存 UI，哪些會觸發資料 mutation
5. 互動失敗、取消、衝突時應如何 rollback
6. App 與 Web 需要共用的邏輯，以及平台差異處理方式

本文件聚焦在「互動行為」，不是資料庫 schema，也不是產品 PRD。
它的用途是讓實作週視圖時，不需要邊做邊猜規則。

---

## 2. 文件範圍

本文件涵蓋 MVP 週視圖中的以下互動：

1. tap 空白時段建立事件
2. drag 空白時段建立事件
3. tap 事件開啟編輯
4. drag 事件移動時間
5. resize 事件調整開始 / 結束時間
6. 切換週別
7. 選取 / 取消選取事件
8. mutation 中 loading / success / failure 狀態
9. 互動衝突與取消處理

本文件不涵蓋：

- 月視圖 / 日視圖
- 外部日曆同步互動
- 鍵盤快捷鍵完整設計
- 多人協作衝突
- 離線同步衝突解決
- recurring event 的「只改這次 / 改整個系列」完整 UX 流程（MVP 先簡化，未來擴充）

---

## 3. 基本術語定義

### 3.1 Slot

週視圖中的最小時間格。MVP 以 **1 小時**為最小操作與顯示單位，所有互動（drag create、move、resize）均以 1 小時對齊（snap）。更細的時間粒度（30 / 15 分鐘）不在 MVP 範圍內，保留為未來擴充點。

### 3.2 Event Block

畫面上代表一個事件或某個 occurrence 的可視區塊。

### 3.3 Draft Event

使用者尚未完成建立、目前只存在於前端暫存互動層的事件草稿。

### 3.4 Preview Block

drag create / move / resize 過程中顯示的暫時區塊，不代表資料已寫入資料庫。

### 3.5 Mutation

對資料層產生實際改動的動作，例如：create event、update event、delete event。

### 3.6 Commit

互動完成後，確認要把目前變更正式送到資料層。

### 3.7 Cancel

中止當前互動，並清空暫存狀態，不寫入資料庫。

### 3.8 Truncation

drag 或 resize 超過 `visibleDayStartHour` / `visibleDayEndHour` 邊界時，自動將 preview 截斷至邊界，不拒絕操作。`DRAG_END` 後以截斷後的時間 commit mutation。

### 3.9 Rejection

互動結果不符合最低合法條件（例如 duration < 最小事件長度、或跨日拖曳），直接取消，不 commit，回到前一個狀態。

---

## 4. 設計原則

### 4.1 單一主互動狀態

同一時間週視圖只能有一個主互動狀態。不可同時進行兩個互動流程。

### 4.2 Preview 與 Persist 分離

drag 過程中只更新 preview state，不直接寫 DB。只有在 commit 時，才觸發 create / update mutation。

### 4.3 Interaction State 與 Data State 分離

互動暫存狀態不直接修改 repository data。真正資料更新後，重新由 provider / repository 回填畫面。

### 4.4 失敗可 rollback

所有會改動資料的互動都必須具備 rollback 能力：mutation 失敗時還原到互動前畫面、顯示錯誤提示、清掉 loading state。

### 4.5 等待後端確認才更新畫面

所有寫入操作（新增、編輯、刪除、移動、resize）皆等待後端確認後才更新畫面。操作進行中顯示 loading 狀態，不做樂觀更新（optimistic update）。

### 4.6 視覺回饋必須明確

任何狀態都要有對應畫面語意：selected、hover、dragging、resizing、saving、invalid、error、conflict。

---

## 5. 週視圖互動總覽

MVP 週視圖可抽象成以下主狀態：

```
Idle
├── Selecting
├── CreatingByTap
├── DragCreating
├── Editing
├── Moving
├── ResizingStart
├── ResizingEnd
├── WeekSwitching
└── Mutating
```

### 5.1 狀態說明

| 狀態 | 說明 |
|------|------|
| `Idle` | 沒有進行任何互動 |
| `Selecting` | 已選取某個事件，但尚未編輯 |
| `CreatingByTap` | 透過 tap 空白格進入建立流程 |
| `DragCreating` | 透過拖拉空白區建立事件 |
| `Editing` | 開啟事件表單 / panel / modal |
| `Moving` | 拖動事件區塊改變位置 |
| `ResizingStart` | 調整事件開始時間 |
| `ResizingEnd` | 調整事件結束時間 |
| `WeekSwitching` | 切換週別中 |
| `Mutating` | 送出建立 / 更新 / 刪除請求中 |

---

## 6. 主狀態機定義

### 6.1 Idle

**定義**
預設狀態。沒有 active drag、沒有 resize、沒有 mutation loading、沒有編輯面板中的草稿互動。

**可接收事件**

- `TAP_EMPTY_SLOT`
- `DRAG_START_ON_EMPTY_SLOT`
- `TAP_EVENT_BLOCK`
- `DRAG_START_ON_EVENT_BLOCK`
- `DRAG_START_ON_RESIZE_HANDLE_START`
- `DRAG_START_ON_RESIZE_HANDLE_END`
- `SWITCH_TO_PREV_WEEK`
- `SWITCH_TO_NEXT_WEEK`
- `SWITCH_TO_CURRENT_WEEK`

**狀態轉移**

| 事件 | 目標狀態 |
|------|---------|
| `TAP_EMPTY_SLOT` | `CreatingByTap` |
| `DRAG_START_ON_EMPTY_SLOT` | `DragCreating` |
| `TAP_EVENT_BLOCK` | `Selecting` |
| `DRAG_START_ON_EVENT_BLOCK` | `Moving` |
| `DRAG_START_ON_RESIZE_HANDLE_START` | `ResizingStart` |
| `DRAG_START_ON_RESIZE_HANDLE_END` | `ResizingEnd` |
| `SWITCH_*` | `WeekSwitching` |

---

### 6.2 Selecting

**定義**
使用者點選某個事件後，該事件進入 selected 狀態。可顯示選取框、操作選單、快速資訊。

**進入條件**
- 從 `Idle` 點擊事件
- mutation 完成後可選擇保留 selected event

**可接收事件**

- `TAP_SELECTED_EVENT`
- `TAP_OTHER_EVENT`
- `TAP_EMPTY_SLOT`
- `OPEN_EDIT_ACTION`
- `DELETE_ACTION`
- `DRAG_START_ON_EVENT_BLOCK`
- `DRAG_START_ON_RESIZE_HANDLE_START`
- `DRAG_START_ON_RESIZE_HANDLE_END`
- `ESCAPE`
- `SWITCH_*`

**狀態轉移**

| 事件 | 目標狀態 |
|------|---------|
| `TAP_SELECTED_EVENT` | `Editing` |
| `TAP_OTHER_EVENT` | `Selecting`（selected event 改變） |
| `TAP_EMPTY_SLOT` | `CreatingByTap` |
| `OPEN_EDIT_ACTION` | `Editing` |
| `DELETE_ACTION` | `Mutating` |
| `DRAG_START_ON_EVENT_BLOCK` | `Moving` |
| `DRAG_START_ON_RESIZE_HANDLE_START` | `ResizingStart` |
| `DRAG_START_ON_RESIZE_HANDLE_END` | `ResizingEnd` |
| `ESCAPE` | `Idle` |
| `SWITCH_*` | 不允許，需先返回 `Idle` |

---

### 6.3 CreatingByTap

**定義**
使用者 tap 空白 slot 後，系統以該 slot 作為預設時間建立 draft event，並開啟事件建立表單。

**進入時動作**

1. 建立 `draftEvent`
2. 預設：`startAt = tapped slot start`、`endAt = startAt + defaultEventDuration`
3. 設定 `draftSource = tap_create`
4. 開啟事件編輯 UI（modal / bottom sheet / side panel）

**可接收事件**

- `UPDATE_DRAFT_FIELD`
- `SUBMIT_CREATE`
- `CANCEL_CREATE`
- `DISMISS_EDITOR`

**狀態轉移**

| 事件 | 目標狀態 |
|------|---------|
| `UPDATE_DRAFT_FIELD` | `CreatingByTap` |
| `SUBMIT_CREATE` | `Mutating` |
| `CANCEL_CREATE` | `Idle` |
| `DISMISS_EDITOR` | `Idle` |

---

### 6.4 DragCreating

**定義**
使用者從空白區塊按下並拖曳，形成一個 preview event block。

**進入時動作**

1. 記錄 `dragAnchorSlot`
2. 初始化 `previewRange = anchorSlot`
3. 顯示 preview block
4. 鎖定目前 interaction mode，避免其他事件被選取

**可接收事件**

- `DRAG_MOVE`
- `DRAG_END`
- `CANCEL_INTERACTION`
- `POINTER_LEAVE_VIEWPORT`（Web，可選）

**內部規則**

- preview block 以 1 小時為最小 snap 單位
- 拖曳方向可向下或向上，需自動正規化：
  - `previewStart = min(anchor, current)`
  - `previewEnd = max(anchor, current)`
- **禁止跨日建立**：preview 不可延伸到當天 `visibleDayEndHour` 之後的隔天，操作到邊界自動截斷（truncation）
- 若截斷後 duration < 最小事件長度（1 小時）：rejection，回到 `Idle`

**狀態轉移**

| 事件 | 條件 | 目標狀態 |
|------|------|---------|
| `DRAG_MOVE` | — | `DragCreating` |
| `DRAG_END` | preview 合法 | `Editing`（mode=create） |
| `DRAG_END` | preview 無效（duration 不足） | `Idle` |
| `CANCEL_INTERACTION` | — | `Idle` |
| `POINTER_LEAVE_VIEWPORT` | — | `DragCreating` 或 `Idle`（依產品策略） |

**`DRAG_END` 後流程**

1. 將 preview block 轉成 `draftEvent`
2. 開啟建立表單
3. 進入 `Editing(mode=create)`

---

### 6.5 Editing

**定義**
使用者正在編輯事件資料。可能來源：tap create、drag create、tap existing event、edit action from selected event。

**子模式**：`create` / `edit`

**可接收事件**

- `UPDATE_DRAFT_FIELD`
- `SUBMIT_CREATE`
- `SUBMIT_UPDATE`
- `DELETE_ACTION`
- `CANCEL_EDIT`
- `DISMISS_EDITOR`

**狀態轉移**

| 事件 | 目標狀態 |
|------|---------|
| `UPDATE_DRAFT_FIELD` | `Editing` |
| `SUBMIT_CREATE` | `Mutating` |
| `SUBMIT_UPDATE` | `Mutating` |
| `DELETE_ACTION` | `Mutating` |
| `CANCEL_EDIT` | `Selecting`（edit mode）或 `Idle`（create mode） |
| `DISMISS_EDITOR` | `Selecting`（edit mode）或 `Idle`（create mode） |

---

### 6.6 Moving

**定義**
使用者按住 existing event block 後拖曳，移動到新的時間位置。

**進入時動作**

1. 記錄 `originalEvent`（用於 rollback）
2. 建立 `previewEvent`
3. 記錄 pointer anchor 與 event offset
4. 顯示 drag preview；原始 event block 進入半透明 / ghost 狀態

**可接收事件**

- `DRAG_MOVE`
- `DRAG_END`
- `CANCEL_INTERACTION`

**內部規則**

- duration 不改變，僅改變 start / end position
- 以 1 小時為 snap 單位
- **邊界截斷（Truncation）**：若拖曳超過 `visibleDayStartHour` 或 `visibleDayEndHour`，preview 自動截斷至邊界
- **禁止跨日拖曳（Rejection）**：`DRAG_END` 時若落點使事件跨越當天邊界，視為無效，回到 `Selecting`
- 截斷後若 duration < 最小事件長度：rejection，回到 `Selecting`
- 落點與原始位置相同：不觸發 mutation，回到 `Selecting`

**狀態轉移**

| 事件 | 條件 | 目標狀態 |
|------|------|---------|
| `DRAG_MOVE` | — | `Moving` |
| `DRAG_END` | 落點有效且有變化 | `Mutating` |
| `DRAG_END` | 落點有效但無變化 | `Selecting` |
| `DRAG_END` | 落點無效（跨日、duration 不足） | `Selecting` |
| `CANCEL_INTERACTION` | — | `Selecting` |

---

### 6.7 ResizingStart

**定義**
使用者拖曳事件上緣 / 開始端 handle，調整事件開始時間。

**進入時動作**

1. 記錄 `originalEvent`
2. 建立 `previewEvent`
3. 鎖定 `endAt`，只有 `startAt` 可變

**可接收事件**

- `DRAG_MOVE`
- `DRAG_END`
- `CANCEL_INTERACTION`

**規則**

- `previewStart < fixedEnd`
- duration 不可小於最小事件時長（1 小時）
- start 以 1 小時為 snap 單位
- start 不可早於 `visibleDayStartHour`（截斷）
- start 超過 `visibleDayStartHour` 以上：截斷至邊界

**狀態轉移**

| 事件 | 條件 | 目標狀態 |
|------|------|---------|
| `DRAG_MOVE` | — | `ResizingStart` |
| `DRAG_END` | 合法且有變化 | `Mutating` |
| `DRAG_END` | 合法但無變化 | `Selecting` |
| `DRAG_END` | 非法（duration 不足） | `Selecting` |
| `CANCEL_INTERACTION` | — | `Selecting` |

---

### 6.8 ResizingEnd

**定義**
使用者拖曳事件下緣 / 結束端 handle，調整事件結束時間。

**進入時動作**

1. 記錄 `originalEvent`
2. 建立 `previewEvent`
3. 鎖定 `startAt`，只有 `endAt` 可變

**可接收事件**

- `DRAG_MOVE`
- `DRAG_END`
- `CANCEL_INTERACTION`

**規則**

- `previewEnd > fixedStart`
- duration 不可小於最小事件時長（1 小時）
- end 以 1 小時為 snap 單位
- end 不可晚於 `visibleDayEndHour`（截斷）

**狀態轉移**

| 事件 | 條件 | 目標狀態 |
|------|------|---------|
| `DRAG_MOVE` | — | `ResizingEnd` |
| `DRAG_END` | 合法且有變化 | `Mutating` |
| `DRAG_END` | 合法但無變化 | `Selecting` |
| `DRAG_END` | 非法（duration 不足） | `Selecting` |
| `CANCEL_INTERACTION` | — | `Selecting` |

---

### 6.9 WeekSwitching

**定義**
使用者切換上一週 / 下一週 / 本週後，畫面進行資料更新與週範圍切換。

**限制：只能從 `Idle` 進入**
若目前狀態為 `Selecting`、`Editing`、`DragCreating`、`Moving`、`ResizingStart`、`ResizingEnd`，切週操作不允許，必須先完成或取消當前互動。

**進入時動作**

1. 更新 `selectedWeek`
2. 觸發該週資料查詢
3. 清除所有 transient interaction state（preview、hover、selected）

**可接收事件**

- `WEEK_LOAD_SUCCESS`
- `WEEK_LOAD_FAILURE`

**狀態轉移**

| 事件 | 目標狀態 |
|------|---------|
| `WEEK_LOAD_SUCCESS` | `Idle` |
| `WEEK_LOAD_FAILURE` | `Idle`（顯示 error toast） |

---

### 6.10 Mutating

**定義**
任何 create / update / delete 請求送出後，進入 mutation loading 狀態。

**子模式**：`creating` / `updating` / `deleting`

**進入時動作**

- 鎖定互動
- 顯示 loading / saving indicator
- 保留 rollback 所需的原始資料快照

**可接收事件**

- `MUTATION_SUCCESS`
- `MUTATION_FAILURE`

**狀態轉移**

| 事件 | 子模式 | 目標狀態 |
|------|--------|---------|
| `MUTATION_SUCCESS` | creating | `Idle` 或 `Selecting(newEvent)` |
| `MUTATION_SUCCESS` | updating | `Selecting(updatedEvent)` 或 `Idle` |
| `MUTATION_SUCCESS` | deleting | `Idle` |
| `MUTATION_FAILURE` | 任何 | `Idle` 或 `Selecting`（rollback）＋顯示錯誤 |

---

## 7. 子狀態與輔助視覺狀態

除主狀態機外，以下輔助狀態不應提升為主狀態，但需要存在以驅動 UI 視覺。

### 7.1 Hover State（Web 為主）

```
hoveredSlot
hoveredEventId
hoveredResizeHandle
```

用途：hover 高亮、tooltip、顯示 resize handle

### 7.2 Selection State

```
selectedEventId
```

用途：顯示選取框、操作面板定位

### 7.3 Draft State

```
draftEvent
draftMode (create | edit)
draftSource (tap_create | drag_create | edit_existing)
```

### 7.4 Preview State

```
previewStartAt
previewEndAt
previewEventId
isPreviewValid
previewType (create | move | resize_start | resize_end)
```

### 7.5 Conflict State

```
conflictingEventIds   // 與其他事件時間重疊的 event id 集合
```

用途：在有時間重疊的 event block 上顯示衝突警告標示（例如橘色邊框、衝突 icon）。MVP 允許重疊但需要明確視覺提示，不作為 invalid 阻擋 commit。

計算時機：每次 events 資料更新時（新增、修改、刪除後），重新計算哪些 event id 有時間重疊，更新 `conflictingEventIds`。

### 7.6 Loading / Error State

```
isWeekLoading
isMutationLoading
lastInteractionError
```

---

## 8. 互動事件清單（Event Catalog）

### 8.1 Pointer / Gesture 類

- `TAP_EMPTY_SLOT`
- `TAP_EVENT_BLOCK`
- `TAP_SELECTED_EVENT`
- `TAP_OTHER_EVENT`
- `DRAG_START_ON_EMPTY_SLOT`
- `DRAG_START_ON_EVENT_BLOCK`
- `DRAG_START_ON_RESIZE_HANDLE_START`
- `DRAG_START_ON_RESIZE_HANDLE_END`
- `DRAG_MOVE`
- `DRAG_END`
- `POINTER_LEAVE_VIEWPORT`

### 8.2 編輯器類

- `OPEN_EDIT_ACTION`
- `UPDATE_DRAFT_FIELD`
- `SUBMIT_CREATE`
- `SUBMIT_UPDATE`
- `DELETE_ACTION`
- `CANCEL_CREATE`
- `CANCEL_EDIT`
- `DISMISS_EDITOR`

### 8.3 導覽類

- `SWITCH_TO_PREV_WEEK`
- `SWITCH_TO_NEXT_WEEK`
- `SWITCH_TO_CURRENT_WEEK`

### 8.4 非同步結果類

- `WEEK_LOAD_SUCCESS`
- `WEEK_LOAD_FAILURE`
- `MUTATION_SUCCESS`
- `MUTATION_FAILURE`

### 8.5 系統類

- `ESCAPE`
- `CANCEL_INTERACTION`

---

## 9. 狀態轉換表（簡化版）

```
Idle
  TAP_EMPTY_SLOT                      -> CreatingByTap
  DRAG_START_ON_EMPTY_SLOT            -> DragCreating
  TAP_EVENT_BLOCK                     -> Selecting
  DRAG_START_ON_EVENT_BLOCK           -> Moving
  DRAG_START_ON_RESIZE_HANDLE_START   -> ResizingStart
  DRAG_START_ON_RESIZE_HANDLE_END     -> ResizingEnd
  SWITCH_*                            -> WeekSwitching

Selecting
  TAP_SELECTED_EVENT                  -> Editing
  TAP_OTHER_EVENT                     -> Selecting
  TAP_EMPTY_SLOT                      -> CreatingByTap
  OPEN_EDIT_ACTION                    -> Editing
  DELETE_ACTION                       -> Mutating
  DRAG_START_ON_EVENT_BLOCK           -> Moving
  DRAG_START_ON_RESIZE_HANDLE_START   -> ResizingStart
  DRAG_START_ON_RESIZE_HANDLE_END     -> ResizingEnd
  ESCAPE                              -> Idle
  SWITCH_*                            -> 禁止（需先回 Idle）

CreatingByTap
  UPDATE_DRAFT_FIELD                  -> CreatingByTap
  SUBMIT_CREATE                       -> Mutating
  CANCEL_CREATE                       -> Idle
  DISMISS_EDITOR                      -> Idle

DragCreating
  DRAG_MOVE                           -> DragCreating
  DRAG_END (合法)                     -> Editing (mode=create)
  DRAG_END (無效)                     -> Idle
  CANCEL_INTERACTION                  -> Idle

Editing
  UPDATE_DRAFT_FIELD                  -> Editing
  SUBMIT_CREATE                       -> Mutating
  SUBMIT_UPDATE                       -> Mutating
  DELETE_ACTION                       -> Mutating
  CANCEL_EDIT                         -> Selecting or Idle
  DISMISS_EDITOR                      -> Selecting or Idle

Moving
  DRAG_MOVE                           -> Moving
  DRAG_END (有效且有變化)             -> Mutating
  DRAG_END (有效無變化 / 無效)        -> Selecting
  CANCEL_INTERACTION                  -> Selecting

ResizingStart
  DRAG_MOVE                           -> ResizingStart
  DRAG_END (合法且有變化)             -> Mutating
  DRAG_END (合法無變化 / 非法)        -> Selecting
  CANCEL_INTERACTION                  -> Selecting

ResizingEnd
  DRAG_MOVE                           -> ResizingEnd
  DRAG_END (合法且有變化)             -> Mutating
  DRAG_END (合法無變化 / 非法)        -> Selecting
  CANCEL_INTERACTION                  -> Selecting

WeekSwitching
  WEEK_LOAD_SUCCESS                   -> Idle
  WEEK_LOAD_FAILURE                   -> Idle

Mutating
  MUTATION_SUCCESS                    -> Idle or Selecting
  MUTATION_FAILURE                    -> Idle or Selecting (rollback)
```

---

## 10. 建立事件流程規格

### 10.1 Tap Create Flow

1. 使用者點擊空白 slot
2. 狀態：`Idle → CreatingByTap`
3. 建立 draft event（預設時間 = tapped slot）
4. 開啟 editor
5. 使用者輸入欄位後按下儲存
6. 狀態：`CreatingByTap → Mutating`
7. 成功：`Mutating → Idle` 或 `Selecting(newEvent)`
8. 失敗：維持 `CreatingByTap`（editor 保持開啟）＋顯示錯誤

**驗收重點**：預設時間正確、editor 正常開啟、建立成功後週視圖立即刷新

### 10.2 Drag Create Flow

1. 使用者從空白區拖曳
2. 狀態：`Idle → DragCreating`
3. 顯示 preview block（含邊界截斷）
4. 放開 pointer
5. 若 preview 合法：轉成 draft event，進入 `Editing(mode=create)`
6. 若 preview 無效（duration 不足）：`DragCreating → Idle`
7. 使用者補充資料後 submit：`Editing → Mutating → Idle/Selecting`

**驗收重點**：preview 方向正確、起迄時間可正規化、截斷行為正確、無效拖曳不建立事件

---

## 11. 移動事件流程規格

1. 點住事件 block → `Moving`
2. 顯示 ghost + preview（含邊界截斷）
3. 拖到新位置後放開
4. 跨日落點 → rejection → `Selecting`
5. 位置合法且有改變 → `Mutating`
6. 成功：`Mutating → Selecting(updatedEvent)` 或 `Idle`
7. 失敗：rollback 到原始位置，顯示錯誤

**驗收重點**：duration 不變、snap 正確、邊界截斷正確、跨日 rejection 正確、rollback 正確

---

## 12. Resize 事件流程規格

### 12.1 Resize Start

1. 抓上方 handle → `ResizingStart`
2. 向上拖縮短事件 / 向下拖延長開始時間（start 往後移）
3. start 不可早於 `visibleDayStartHour`（截斷）
4. duration 不可小於最小事件長度（1 小時）
5. 放開後合法 → `Mutating`；非法 → `Selecting`

### 12.2 Resize End

1. 抓下方 handle → `ResizingEnd`
2. 向下拖延長 / 向上拖縮短結束時間
3. end 不可晚於 `visibleDayEndHour`（截斷）
4. duration 不可小於最小事件長度（1 小時）
5. 放開後合法 → `Mutating`；非法 → `Selecting`

**驗收重點**：不可出現負 duration、不可小於最小事件長度、preview invalid 時有視覺提示、截斷行為正確

---

## 13. 刪除事件流程規格

1. 使用者在 `Selecting` 或 `Editing` 觸發 `DELETE_ACTION`
2. 進入 `Mutating(deleting)`
3. 成功後回 `Idle`
4. 失敗後保留原本 selected / editing 狀態並顯示錯誤

> MVP 直接刪除，不跳確認 dialog（可視 UX 決策調整）。
> 未來 recurring event 需擴充「只刪這次 / 刪整個系列」分支。

---

## 14. 週切換流程規格

1. 使用者按上一週 / 下一週 / 本週
2. 只有在 `Idle` 狀態下才允許切週
3. 若目前狀態為 `Selecting`、`Editing`、`DragCreating`、`Moving`、`ResizingStart`、`ResizingEnd`：阻止切週，提示使用者先完成或取消當前操作
4. 進入 `WeekSwitching`：清除 transient state、觸發新週資料載入
5. 成功 → `Idle`
6. 失敗 → `Idle` + error toast

---

## 15. 錯誤與無效狀態處理

### 15.1 Rejection（拒絕 commit）

以下情況直接 rejection，不 commit：

- duration < 最小事件長度（1 小時）
- 跨日拖曳（drag move）
- start >= end

### 15.2 Truncation（截斷後 commit）

以下情況截斷 preview 後允許 commit：

- drag / resize 超過 `visibleDayEndHour`：截斷至 `visibleDayEndHour`
- drag / resize 超過 `visibleDayStartHour`：截斷至 `visibleDayStartHour`
- 截斷後若 duration < 最小值 → 改為 rejection

### 15.3 Overlap（允許但警告）

時間與其他事件重疊：允許 commit，更新 `conflictingEventIds`，在重疊 event block 上顯示衝突警告 UI。不阻擋操作。

### 15.4 Mutation 失敗

1. 停止 loading
2. 還原原始 event / selection 狀態
3. 顯示錯誤訊息
4. 不殘留 preview

### 15.5 資料過期

若 move / resize / edit 時事件已被更新或不存在：

- mutation failure
- 重新載入該週資料
- 清掉選取狀態
- 顯示提示：「事件已更新，請重新操作」

---

## 16. App / Web 平台差異規則

### 16.1 共用部分（必須完全共用）

- 狀態定義與轉換規則
- preview 計算與 snapping
- truncation / rejection 規則
- conflict 計算
- mutation commit / rollback 邏輯

### 16.2 Web 差異

- hover state（滑鼠懸停）
- mouse pointer cursor 改變
- pointer leave viewport 處理
- resize handle 常態顯示（不需長按）

### 16.3 Mobile 差異

- 長按後才進入 move / resize（避免與 scroll 衝突）
- hit area 要比 Web 更大
- bottom sheet 編輯比 modal 更自然
- resize handle 只在 selected 狀態顯示

### 16.4 MVP 建議

| 平台 | 觸發方式 |
|------|---------|
| Web | 直接 drag block / resize handle |
| Mobile | 先 tap 選取，再透過 handle 進入 move / resize |

底層 state machine 不變，只是觸發事件的手勢層做平台分流。

---

## 17. Riverpod 狀態建議對應

### 17.1 主互動狀態

```dart
// NotifierProvider
weekViewInteractionMode: WeekViewInteractionMode
  - idle
  - selecting
  - creatingByTap
  - dragCreating
  - editing
  - moving
  - resizingStart
  - resizingEnd
  - weekSwitching
  - mutating
```

### 17.2 互動上下文

```dart
// NotifierProvider（與 interactionMode 同一 controller）
interactionContext:
  - selectedEventId
  - draftEvent
  - draftMode
  - draftSource
  - previewStartAt
  - previewEndAt
  - previewType
  - isPreviewValid
  - dragAnchor
  - originalEventSnapshot  // 用於 rollback
  - mutationType
  - lastError
```

### 17.3 衝突狀態

```dart
// Provider（derived state，由 events 資料計算）
conflictingEventIds: Set<String>
```

### 17.4 遠端資料狀態（獨立 providers）

- `weekEventsProvider`（AsyncNotifierProvider）
- `categoriesProvider`
- `userSettingsProvider`
- `unavailableBlocksProvider`

避免把 interaction state 和 remote data state 混在一起。

---

## 18. 測試案例建議

### 18.1 單元測試

- slot snapping（1 小時對齊）
- preview range normalization（start/end 正規化）
- move duration preservation
- resize minimum duration validation
- invalid range rejection
- cross-day drag rejection
- boundary truncation（超出顯示範圍）
- conflict detection（時間重疊計算）

### 18.2 Widget / Interaction 測試

- tap empty slot 會開 editor
- drag create 會顯示 preview
- move event 成功後畫面更新
- resize invalid 時不送 mutation
- week switch 在非 Idle 狀態被阻止
- week switch 成功後清空 transient state

### 18.3 端對端流程測試

1. 建立事件（tap + drag）
2. 編輯事件
3. 移動事件
4. resize 事件
5. 切換週別
6. mutation failure rollback
7. 事件重疊顯示衝突警告

---

## 19. MVP 驗收清單

- [ ] 同一時間不會出現兩個主互動流程並存
- [ ] drag create / move / resize 全都有 preview
- [ ] preview 與 persisted data 分離
- [ ] 邊界操作（超出顯示範圍）正確截斷
- [ ] 跨日拖曳（move）正確 rejection
- [ ] 重疊事件顯示衝突警告，不阻擋 commit
- [ ] mutation 成功後畫面正確同步
- [ ] mutation 失敗可 rollback
- [ ] 切週時清除暫存互動狀態
- [ ] 非 Idle 狀態下切週被阻止
- [ ] 選取、編輯、拖曳、調整大小之間的切換不會互相污染
- [ ] App 與 Web 雖然手勢不同，但共用同一套核心狀態規則

---

## 20. 後續擴充點

以下互動狀態在 MVP 後可能需要加入：

| 擴充項目 | 觸發時機 |
|---------|---------|
| `EditingRecurringInstanceDecision` | 編輯 recurring event 時詢問「只改這次 / 改整個系列」 |
| `DuplicatingEvent` | 快速複製事件 |
| `MultiSelecting` | 多選區塊操作 |
| `ExternalSyncConflict` | 外部同步衝突解決 |
| `KeyboardInteractionMode` | Web 快捷鍵操作 |
| Sub-hour snapping | 30 / 15 分鐘粒度互動 |

---

## 21. 文件結論

本文件確立了週視圖在 MVP 階段的核心互動規則：

| 設計決策 | 內容 |
|---------|------|
| 主互動狀態 | 單一主狀態機，同時只能有一個 |
| 最小操作粒度 | 1 小時 snap |
| Preview 策略 | drag / resize / move 全部先走 preview，commit 後才寫入 |
| 邊界行為 | 超出顯示範圍 → 截斷；截斷後不足最小長度 → rejection |
| 跨日拖曳 | 不支援，rejection |
| 重疊事件 | 允許，顯示衝突警告 UI，不阻擋 commit |
| 切週限制 | 只能從 Idle 進入 |
| 錯誤處理 | 等後端確認，失敗可 rollback |
| 跨平台策略 | 共用狀態機邏輯，只在手勢觸發層做平台分流 |

**最重要的工程原則：**
> 不要讓手勢事件直接操作資料；要先進入互動狀態，再決定是否 commit。
