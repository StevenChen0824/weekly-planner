# 個人行事曆 App + 網站
# Database Schema Document
> Version: v1.0 | Status: Draft | Scope: MVP
> Database: PostgreSQL | Backend: Supabase
> 最後更新：2026-04-05

---

## 1. 文件目的

本文件定義本專案在 MVP 階段的資料庫結構，目的是讓前端、後端與未來擴充功能在開發前先對以下內容達成一致：

1. 核心資料表與欄位設計
2. 各資料表之間的關聯
3. 匿名使用者與正式會員的帳號資料策略
4. 事件、重複排程、固定不可用時段的資料模型
5. 索引策略
6. Row Level Security（RLS）策略
7. recurrence 的展開策略
8. 未來外部日曆同步的預留欄位

本文件是資料層的實作基準，不處理 UI、互動狀態機、畫面流程等內容。

---

## 2. 設計前提

### 2.1 產品前提

本產品是一個以週視圖為核心的個人時間規劃工具，MVP 需要支援：

- 事件建立 / 編輯 / 刪除
- 週視圖顯示
- 重複排程（schema 預建，Phase 2 啟用）
- 固定不可用時段
- 可用時段計算
- 統計資訊
- 匿名登入
- 匿名升級為正式會員

### 2.2 資料設計原則

1. 所有個人資料都綁定 `user_id`
2. 匿名使用者與正式會員使用同一個 user identity，資料不中斷
3. 重複事件不直接無限展開存進主事件表
4. 可用時段是運算結果，不建立獨立持久化表
5. 週視圖顯示所需資料以 query + application/domain 計算得到
6. 資料庫結構預留未來 Google Calendar 等外部同步欄位

---

## 3. 匿名登入與會員升級策略

### 3.1 核心原則

MVP 支援兩種使用狀態：

1. 匿名登入（預設）
2. 正式會員登入（可升級）

資料模型不採用「匿名一套 user、正式會員另一套 user」的分裂方式。正確做法是：

- 使用者一開始就有一個 auth user（由 Supabase Anonymous Auth 產生）
- 該 auth user 一建立，系統就自動建立對應的 `profiles` 記錄，`account_type = 'anonymous'`
- 完成升級後，仍沿用同一個 `user_id`（`auth.uid()` 不變）
- 所有事件、分類、設定、不可用時段資料都不需要搬遷

### 3.2 設計結論

- 業務資料統一綁在 `profiles.id`（= `auth.uid()`）
- 匿名升級為正式會員時，只更新 `profiles.account_type` 與 auth identity 綁定方式
- 不新增新的 `profiles` 記錄，不搬遷任何資料

### 3.3 為什麼不用 guest_data + migrate

因為那樣會帶來：匿名資料搬遷流程複雜、所有資料都要 rebind、中途失敗容易造成資料不一致、未來同步與審計更麻煩。

**結論：匿名帳號就是正式 user lifecycle 的起點，而不是暫存身份。**

---

## 4. Schema 總覽

MVP 核心資料表：

1. `profiles`
2. `user_settings`
3. `calendar_categories`
4. `calendar_events`
5. `event_recurrence_rules`（schema 預建，Phase 2 啟用）
6. `unavailable_blocks`

可選預留表（MVP 不建）：

7. `calendar_sync_sources`
8. `event_sync_links`

---

## 5. Entity 關係概念

```
auth.users (Supabase Auth)
  └── profiles
        ├── user_settings
        ├── calendar_categories
        ├── calendar_events
        │     └── event_recurrence_rules
        └── unavailable_blocks
```

- `profiles` 是應用層主 user table
- `calendar_events` 是事件主表
- `event_recurrence_rules` 與事件一對一或零對一
- `unavailable_blocks` 表示固定不可用時段
- `calendar_categories` 是事件分類
- `user_settings` 是個人化設定（含時區、週起始日、顯示範圍等）

---

## 6. 命名與通用欄位規範

### 6.1 主鍵型別

所有主要表使用 `uuid` 作為主鍵，預設值：`gen_random_uuid()`

### 6.2 時間欄位規範

- 一律使用 `timestamptz`，儲存 UTC
- UI / domain 層再依 `user_settings.timezone` 做轉換

### 6.3 通用欄位

大多數業務表包含：`id`、`created_at`、`updated_at`，部分表補 `deleted_at`。

### 6.4 更新時間維護

建立統一 trigger 自動更新 `updated_at`（見 Section 16）。

---

## 7. DDL：profiles

`profiles` 為應用層 user 主表，與 Supabase 的 `auth.users` 一對一。

**角色：** 存放產品層 user 狀態、標記匿名 / 正式會員、保留升級時間。

```sql
create table public.profiles (
  id                          uuid        primary key references auth.users(id) on delete cascade,
  account_type                text        not null check (account_type in ('anonymous', 'registered')),
  display_name                text,
  locale                      text        not null default 'zh-TW',
  upgraded_to_registered_at   timestamptz,
  created_at                  timestamptz not null default now(),
  updated_at                  timestamptz not null default now()
);
```

**欄位說明：**
- `id`：直接對應 `auth.uid()`，無需另設 FK 欄位
- `account_type`：`'anonymous'` 或 `'registered'`
- `display_name`：升級後可填入，匿名時可為 null
- `locale`：UI 語系，與時區分開管理（時區在 `user_settings`）
- `upgraded_to_registered_at`：記錄匿名升級的時間點，匿名時為 null

---

## 8. DDL：user_settings

每位使用者一筆設定資料（含時區、週起始日、顯示範圍、空檔門檻）。

```sql
create table public.user_settings (
  id                              uuid      primary key default gen_random_uuid(),
  user_id                         uuid      not null unique references public.profiles(id) on delete cascade,
  week_starts_on                  smallint  not null default 1
                                            check (week_starts_on in (0, 1)),
  day_start_hour                  smallint  not null default 6
                                            check (day_start_hour between 0 and 23),
  day_end_hour                    smallint  not null default 24
                                            check (day_end_hour between 1 and 24),
  timezone                        text      not null default 'Asia/Taipei',
  default_event_duration_minutes  integer   not null default 60
                                            check (default_event_duration_minutes > 0),
  min_free_block_hours            smallint  not null default 2
                                            check (min_free_block_hours > 0),
  created_at                      timestamptz not null default now(),
  updated_at                      timestamptz not null default now(),
  check (day_end_hour > day_start_hour)
);
```

**欄位說明：**
- `week_starts_on`：`0` = Sunday，`1` = Monday
- `day_start_hour` / `day_end_hour`：控制週視圖顯示範圍，同時作為可規劃範圍的母數
- `timezone`：使用者本地時區，所有時間顯示轉換的依據
- `min_free_block_hours`：連續空檔判定門檻，用於「找出連續可用時段」功能

---

## 9. DDL：calendar_categories

事件分類表。

```sql
create table public.calendar_categories (
  id          uuid        primary key default gen_random_uuid(),
  user_id     uuid        not null references public.profiles(id) on delete cascade,
  name        text        not null,
  color       text        not null,
  sort_order  integer     not null default 0,
  is_default  boolean     not null default false,
  is_archived boolean     not null default false,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  unique (user_id, name)
);
```

**欄位說明：**
- `color`：存 hex string，例如 `#4F46E5`
- `is_default`：系統預設類別或預設選中類別
- `is_archived`：保留歷史資料但不再讓使用者選用（不建議 hard delete，見 Section 21）

---

## 10. DDL：calendar_events

事件主表。單次事件與重複事件都以此為主體，recurrence 規則放到 `event_recurrence_rules`。

```sql
create table public.calendar_events (
  id                    uuid        primary key default gen_random_uuid(),
  user_id               uuid        not null references public.profiles(id) on delete cascade,
  category_id           uuid        references public.calendar_categories(id) on delete set null,

  title                 text        not null,
  note                  text,

  start_at              timestamptz not null,
  end_at                timestamptz not null,
  is_all_day            boolean     not null default false,

  source_type           text        not null default 'manual'
                                    check (source_type in ('manual', 'google_calendar', 'apple_calendar', 'imported')),
  source_event_id       text,
  external_calendar_id  text,

  recurrence_type       text        not null default 'none'
                                    check (recurrence_type in ('none', 'recurring')),

  is_deleted            boolean     not null default false,
  deleted_at            timestamptz,

  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now(),

  check (end_at > start_at)
);
```

**欄位說明：**
- `note`：使用者備註，選填，對應 PRD / MVP 的「備註（選填）」
- `start_at` / `end_at`：完整的 timestamptz，含日期與時間
- `recurrence_type`：`'none'` 為單次事件；`'recurring'` 表示此事件有對應的 recurrence rule
- `source_type` / `source_event_id` / `external_calendar_id`：預留未來外部日曆同步用
- `is_deleted` / `deleted_at`：soft delete，保留審計與同步彈性

**不直接把 recurrence 細節放主表的原因：** recurrence 規則欄位（frequency、interval、by_weekday 等）一旦擴充就讓主表過胖，且並非每個事件都需要。

---

## 11. DDL：event_recurrence_rules

> **Phase 1 注意：** 此表在 MVP Phase 1 預建但不啟用。重複排程功能從 Phase 2 開始。

重複排程規則表，與 `calendar_events` 一對一或零對一。**只儲存 recurrence definition，不儲存所有 occurrence。**

```sql
create table public.event_recurrence_rules (
  id                uuid        primary key default gen_random_uuid(),
  event_id          uuid        not null unique references public.calendar_events(id) on delete cascade,

  frequency         text        not null
                                check (frequency in ('daily', 'weekly', 'monthly')),
  interval          integer     not null default 1 check (interval > 0),

  by_weekday        smallint[],
  by_monthday       smallint[],

  ends_mode         text        not null default 'never'
                                check (ends_mode in ('never', 'until', 'count')),
  until_at          timestamptz,
  occurrence_count  integer,

  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),

  check (
    (ends_mode = 'never'  and until_at is null     and occurrence_count is null) or
    (ends_mode = 'until'  and until_at is not null  and occurrence_count is null) or
    (ends_mode = 'count'  and until_at is null      and occurrence_count is not null and occurrence_count > 0)
  )
);
```

**欄位說明：**
- `frequency`：`daily`、`weekly`、`monthly`
- `interval`：每幾天 / 每幾週 / 每幾月重複一次
- `by_weekday`：週重複時使用，例如 `[1, 3, 5]` 表示週一、三、五
- `by_monthday`：月重複時使用，例如每月 15 號
- `ends_mode`：`'never'`、`'until'`（到某日止）、`'count'`（共幾次）

**MVP Phase 1 建議：** UI 先只開放 `daily` 與 `weekly`；`monthly` 保留 schema 但不在介面上提供選項，降低實作風險。

---

## 12. DDL：unavailable_blocks

固定不可用時段（睡眠、通勤、固定例行安排）。

與 `calendar_events` 語意不同：事件是「我安排了某件事」，unavailable block 是「這段時間不應被計入可安排時段」，因此獨立建表。

```sql
create table public.unavailable_blocks (
  id                    uuid        primary key default gen_random_uuid(),
  user_id               uuid        not null references public.profiles(id) on delete cascade,

  title                 text        not null,
  description           text,

  block_type            text        not null default 'routine'
                                    check (block_type in ('sleep', 'commute', 'routine', 'custom')),

  start_time_local      time        not null,
  end_time_local        time        not null,

  recurrence_frequency  text        not null default 'weekly'
                                    check (recurrence_frequency in ('daily', 'weekly')),
  by_weekday            smallint[],

  is_enabled            boolean     not null default true,

  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);
```

**欄位說明：**
- `start_time_local` / `end_time_local`：存本地時間模板，不存具體 timestamp，因為這是「規律性時段」的定義
- `by_weekday`：`recurrence_frequency = 'weekly'` 時使用；`'daily'` 時此欄位忽略
- `is_enabled`：可暫時關閉而不刪除

**跨午夜處理（application 層負責）：** 若 `end_time_local < start_time_local`（例如 23:00–07:00），代表跨午夜 block，schema 不做限制，由 domain 層解讀為「延伸至隔天」。

---

## 13. 可選預留表：calendar_sync_sources

MVP 不建此表，但文件先定義方向。

```sql
create table public.calendar_sync_sources (
  id                    uuid        primary key default gen_random_uuid(),
  user_id               uuid        not null references public.profiles(id) on delete cascade,
  provider              text        not null check (provider in ('google_calendar', 'apple_calendar')),
  external_account_id   text,
  external_calendar_id  text,
  sync_status           text        not null default 'active'
                                    check (sync_status in ('active', 'paused', 'error')),
  last_synced_at        timestamptz,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);
```

---

## 14. 不建立 occurrence 實體表的理由

### 14.1 原因

建立 `event_occurrences` 持久化表會遇到：recurrence 修改後要重建 occurrences、例外處理更複雜、同步成本高、寫入放大。

### 14.2 MVP 策略

- DB 儲存 recurrence definition（`event_recurrence_rules`）
- 查詢時抓週範圍內相關事件
- 在 application/domain 層展開當週 occurrences

### 14.3 何時才考慮 occurrence cache

只有在出現以下情況時再評估：使用者量明顯成長、重複事件數量很大、週/月查詢成本過高、需要複雜的 exception / detached occurrence 模型。

---

## 15. 索引策略

### profiles
```sql
create index idx_profiles_account_type on public.profiles(account_type);
```

### user_settings
```sql
create unique index idx_user_settings_user_id on public.user_settings(user_id);
```

### calendar_categories
```sql
create index idx_calendar_categories_user_id on public.calendar_categories(user_id);
create index idx_calendar_categories_user_id_archived on public.calendar_categories(user_id, is_archived);
```

### calendar_events（最重要）
```sql
create index idx_calendar_events_user_id             on public.calendar_events(user_id);
create index idx_calendar_events_user_id_start_at    on public.calendar_events(user_id, start_at);
create index idx_calendar_events_user_id_end_at      on public.calendar_events(user_id, end_at);
create index idx_calendar_events_user_id_deleted     on public.calendar_events(user_id, is_deleted);
create index idx_calendar_events_user_id_start_end   on public.calendar_events(user_id, start_at, end_at);
create index idx_calendar_events_category_id         on public.calendar_events(category_id);
```

### event_recurrence_rules
```sql
create unique index idx_event_recurrence_rules_event_id on public.event_recurrence_rules(event_id);
create index idx_event_recurrence_rules_frequency on public.event_recurrence_rules(frequency);
```

### unavailable_blocks
```sql
create index idx_unavailable_blocks_user_id         on public.unavailable_blocks(user_id);
create index idx_unavailable_blocks_user_id_enabled on public.unavailable_blocks(user_id, is_enabled);
```

---

## 16. updated_at trigger

```sql
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger trg_profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

create trigger trg_user_settings_set_updated_at
  before update on public.user_settings
  for each row execute function public.set_updated_at();

create trigger trg_calendar_categories_set_updated_at
  before update on public.calendar_categories
  for each row execute function public.set_updated_at();

create trigger trg_calendar_events_set_updated_at
  before update on public.calendar_events
  for each row execute function public.set_updated_at();

create trigger trg_event_recurrence_rules_set_updated_at
  before update on public.event_recurrence_rules
  for each row execute function public.set_updated_at();

create trigger trg_unavailable_blocks_set_updated_at
  before update on public.unavailable_blocks
  for each row execute function public.set_updated_at();
```

---

## 17. 建立 profile 的 trigger 策略

每個新 auth user 建立後，系統自動：
1. 插入一筆 `profiles`（`account_type = 'anonymous'`）
2. 插入一筆 `user_settings`（全部使用預設值）

```sql
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
as $$
begin
  insert into public.profiles (id, account_type, locale)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'account_type', 'anonymous'),
    'zh-TW'
  );

  insert into public.user_settings (user_id)
  values (new.id);

  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
```

### 17.1 匿名升級正式會員

升級時只需更新 `profiles`，所有業務資料原封不動：

```sql
update public.profiles
set
  account_type               = 'registered',
  upgraded_to_registered_at  = now()
where id = auth.uid();
```

---

## 18. RLS 設計

### 18.1 原則

- 所有業務資料只能由擁有者自己讀寫
- 不信任前端傳進來的 `user_id`
- 所有 query / mutation 都以 `auth.uid()` 驗證

### 18.2 profiles

```sql
alter table public.profiles enable row level security;

create policy "profiles_select_own" on public.profiles
  for select using (id = auth.uid());

create policy "profiles_insert_own" on public.profiles
  for insert with check (id = auth.uid());

create policy "profiles_update_own" on public.profiles
  for update using (id = auth.uid());
```

### 18.3 user_settings

```sql
alter table public.user_settings enable row level security;

create policy "user_settings_select_own" on public.user_settings
  for select using (user_id = auth.uid());

create policy "user_settings_insert_own" on public.user_settings
  for insert with check (user_id = auth.uid());

create policy "user_settings_update_own" on public.user_settings
  for update using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy "user_settings_delete_own" on public.user_settings
  for delete using (user_id = auth.uid());
```

### 18.4 calendar_categories

```sql
alter table public.calendar_categories enable row level security;

create policy "calendar_categories_select_own" on public.calendar_categories
  for select using (user_id = auth.uid());

create policy "calendar_categories_insert_own" on public.calendar_categories
  for insert with check (user_id = auth.uid());

create policy "calendar_categories_update_own" on public.calendar_categories
  for update using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy "calendar_categories_delete_own" on public.calendar_categories
  for delete using (user_id = auth.uid());
```

### 18.5 calendar_events

```sql
alter table public.calendar_events enable row level security;

create policy "calendar_events_select_own" on public.calendar_events
  for select using (user_id = auth.uid());

create policy "calendar_events_insert_own" on public.calendar_events
  for insert with check (user_id = auth.uid());

create policy "calendar_events_update_own" on public.calendar_events
  for update using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy "calendar_events_delete_own" on public.calendar_events
  for delete using (user_id = auth.uid());
```

### 18.6 event_recurrence_rules

此表無 `user_id`，透過 join `calendar_events` 驗證擁有者：

```sql
alter table public.event_recurrence_rules enable row level security;

create policy "event_recurrence_rules_select_own" on public.event_recurrence_rules
  for select using (
    exists (
      select 1 from public.calendar_events e
      where e.id = event_id and e.user_id = auth.uid()
    )
  );

create policy "event_recurrence_rules_insert_own" on public.event_recurrence_rules
  for insert with check (
    exists (
      select 1 from public.calendar_events e
      where e.id = event_id and e.user_id = auth.uid()
    )
  );

create policy "event_recurrence_rules_update_own" on public.event_recurrence_rules
  for update
  using (
    exists (select 1 from public.calendar_events e where e.id = event_id and e.user_id = auth.uid())
  )
  with check (
    exists (select 1 from public.calendar_events e where e.id = event_id and e.user_id = auth.uid())
  );

create policy "event_recurrence_rules_delete_own" on public.event_recurrence_rules
  for delete using (
    exists (
      select 1 from public.calendar_events e
      where e.id = event_id and e.user_id = auth.uid()
    )
  );
```

### 18.7 unavailable_blocks

```sql
alter table public.unavailable_blocks enable row level security;

create policy "unavailable_blocks_select_own" on public.unavailable_blocks
  for select using (user_id = auth.uid());

create policy "unavailable_blocks_insert_own" on public.unavailable_blocks
  for insert with check (user_id = auth.uid());

create policy "unavailable_blocks_update_own" on public.unavailable_blocks
  for update using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy "unavailable_blocks_delete_own" on public.unavailable_blocks
  for delete using (user_id = auth.uid());
```

---

## 19. recurrence 展開策略

### 19.1 MVP 策略

- DB 儲存 recurrence definition
- 查詢當前週範圍
- 在 application/domain 層展開當週 occurrence

### 19.2 週查詢思路

查詢某一週時：
1. 抓 `calendar_events`，條件：
   - 單次事件（`recurrence_type = 'none'`）且時間落在週範圍內
   - 或重複事件（`recurrence_type = 'recurring'`）且 `start_at < week_end`（recurrence 可能仍有效）
2. 再由 application 層根據 `event_recurrence_rules` 展開本週 occurrence

> 重要：recurring event 不可只查 `start_at between week_start and week_end`，因為 base event 可能建立於數週前。

---

## 20. 事件刪除與軟刪除策略

`calendar_events` 採 soft delete：

- `is_deleted = true`、`deleted_at = now()`
- 查詢時預設過濾 `is_deleted = false`
- 對應的 `event_recurrence_rules` 保留（cascade 在 hard delete 時才觸發）
- 不建議 hard delete event，除非明確執行資料清理任務

### 20.1 建議：建立 active_calendar_events View

**問題：** `calendar_events` 的 RLS select policy 沒有過濾 `is_deleted = false`，任何遺漏 where 條件的查詢都會靜默回傳已刪除事件。

**建議做法：** 建立 view 作為讀取層防護：

```sql
create view public.active_calendar_events as
  select * from public.calendar_events
  where is_deleted = false;
```

- **讀取操作**（週範圍查詢、recurrence 展開）使用 `active_calendar_events`
- **寫入操作**（insert、soft delete update）仍直接操作 `calendar_events` 主表
- View 會繼承主表的 RLS policy，不需要重新設定

> MVP 初期若不建 view，所有 datasource query 必須明確加上 `.eq('is_deleted', false)` filter。

---

## 21. 類別刪除策略

不建議 hard delete 類別，因為會影響歷史事件的分類參照。

- 建議設 `is_archived = true`
- 舊事件仍保留 `category_id`（FK 設為 `on delete set null`，作為最後一道保護）
- 新增 / 編輯事件時不再顯示 archived 類別

---

## 22. 初始種子資料策略

每位新 user 建立後，由 `handle_new_user()` trigger 自動建立：

- **user_settings**：一筆預設設定（`week_starts_on = 1`、`timezone = 'Asia/Taipei'`、`min_free_block_hours = 2`）

可選擇在 onboarding 流程中建立以下預設分類（不強制，由 app 層決定）：

| 名稱 | 預設顏色 |
|------|---------|
| 工作 | `#4F46E5` |
| 學習 | `#0891B2` |
| 運動 | `#16A34A` |
| 生活 | `#CA8A04` |
| 社交 | `#DB2777` |
| 休息 | `#9CA3AF` |

不建議強制建立預設 unavailable block，因為每個人習慣不同，建議在 onboarding 時讓使用者選擇。

---

## 23. 匿名帳號升級的資料一致性保證

### 升級前

匿名 user 已擁有：`user_settings`、`calendar_categories`、`calendar_events`、`event_recurrence_rules`、`unavailable_blocks`

### 升級時

不應發生：新建 registered user 再搬資料、舊 event 換 `user_id`、類別與設定被重建。

### 正確做法

升級正式會員時，只執行：

```sql
update public.profiles
set
  account_type               = 'registered',
  upgraded_to_registered_at  = now()
where id = auth.uid();
```

其餘資料全部原封不動。

---

## 24. Migration 順序

```
1.  extensions / helper functions
2.  set_updated_at function
3.  profiles
4.  user_settings
5.  calendar_categories
6.  calendar_events
7.  event_recurrence_rules
8.  unavailable_blocks
9.  indexes
10. updated_at triggers
11. RLS policies
12. handle_new_user function + trigger
13. seed data（預設 categories，可選）
```

---

## 25. Schema 結論

| 設計決策 | 內容 |
|---------|------|
| 使用者主表 | `profiles`（= `auth.uid()`，所有業務資料的 anchor） |
| 時區儲存位置 | `user_settings.timezone`（非 profiles） |
| 空檔門檻儲存位置 | `user_settings.min_free_block_hours` |
| 匿名升級策略 | 原地更新 `account_type`，不搬遷資料 |
| 事件備註欄位 | 單一 `note` 欄位，不設 `description` |
| recurrence 策略 | 儲存 definition，application 層展開，不持久化 occurrence |
| recurrence_type 值 | `'none'` / `'recurring'`（語意明確） |
| 軟刪除 | `calendar_events` 採 soft delete；`unavailable_blocks` 採 hard delete |
| 類別刪除 | archive（`is_archived = true`），不 hard delete |
| 可用時段計算 | 運算結果，不持久化 |
| RLS | 全表啟用，統一以 `auth.uid()` 做資料隔離 |
