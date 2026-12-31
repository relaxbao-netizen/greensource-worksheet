-- ═══════════════════════════════════════════════════════════
-- 綠源 人員週班表暨工單管理系統 — Supabase 建表 SQL
-- 在 Supabase 主控台 → SQL Editor 貼上執行一次即可。
-- 用的是戰情室同一個專案，資料表前綴 ws_（weekly schedule），不會和現有表撞。
-- ═══════════════════════════════════════════════════════════

create table if not exists public.ws_work_orders (
  id          text primary key,                 -- 前端產生的唯一 id
  order_no    text,                             -- 工單編號（顯示用，WO-YYMMDD-xxxx）
  person      text,                             -- 維運人員（技師）
  site        text,                             -- 案場 / 地點（可含 辦公室、休假）
  title       text,                             -- 工單名稱
  content     text,                             -- 工作內容
  work_date   date,                             -- 工作日期
  type        text,                             -- 工作類型
  status      text default 'pending',           -- pending=待執行 / done=已執行
  result      text,                             -- 執行備註 / 結果
  created_by  text,                             -- 建立者
  created_at  timestamptz default now(),
  updated_at  timestamptz default now()
);

create index if not exists ws_wo_date_idx   on public.ws_work_orders (work_date);
create index if not exists ws_wo_person_idx on public.ws_work_orders (person);
create index if not exists ws_wo_status_idx on public.ws_work_orders (status);

-- 開啟 RLS，並開放 anon（前端 anon key）讀寫。
-- ⚠️ 和你戰情室現況一致：前端 anon key 可讀寫此表。之後要收緊可改成需登入。
alter table public.ws_work_orders enable row level security;

drop policy if exists ws_wo_all on public.ws_work_orders;
create policy ws_wo_all on public.ws_work_orders
  for all using (true) with check (true);

-- 讓前端 25 秒輪詢之外也能用即時訂閱（可選）：
-- alter publication supabase_realtime add table public.ws_work_orders;


-- ═══════════════════════════════════════════════════════════
-- 工單狀態異動歷程（Work_Order_Logs）— 記錄誰在何時改了工單狀態
-- 已建過上面的表也沒關係，整份重跑一次即可（都是 if not exists）。
-- ═══════════════════════════════════════════════════════════
create table if not exists public.ws_wo_logs (
  id           text primary key,                 -- 前端產生的唯一 id
  order_id     text,                             -- 對應 ws_work_orders.id
  order_no     text,                             -- 工單編號（顯示用）
  site         text,                             -- 案場（當下）
  person       text,                             -- 維運人員（當下）
  action       text,                             -- create=建立 / status=狀態變更 / delete=刪除
  from_status  text,                             -- 原狀態（狀態變更時）
  to_status    text,                             -- 新狀態
  note         text,                             -- 備註（例：變更當下的執行結果）
  actor        text,                             -- 操作者（右上「我是」；未選則記 未指定／管理者）
  created_at   timestamptz default now()
);

create index if not exists ws_log_order_idx on public.ws_wo_logs (order_id);
create index if not exists ws_log_time_idx  on public.ws_wo_logs (created_at);

alter table public.ws_wo_logs enable row level security;

drop policy if exists ws_log_all on public.ws_wo_logs;
create policy ws_log_all on public.ws_wo_logs
  for all using (true) with check (true);


-- ═══════════════════════════════════════════════════════════
-- 使用者權限（Google 登入用）— 與工程戰情室同名同結構 app_users
-- 首次登入白名單管理員(BOOTSTRAP_ADMINS)會自動寫入一筆 is_admin=true。
-- ═══════════════════════════════════════════════════════════
create table if not exists public.app_users (
  email     text primary key,                 -- Google 帳號 Email（小寫）
  name      text,                             -- 顯示姓名（可設為技師名，登入後自動帶入「我是」）
  is_admin  boolean default false,            -- 是否管理員
  active    boolean default true,             -- 是否啟用（false=停用，無法登入編輯）
  perms     jsonb,                            -- 保留欄（細部權限，目前未用）
  updated   timestamptz default now()
);

alter table public.app_users enable row level security;

drop policy if exists app_users_all on public.app_users;
create policy app_users_all on public.app_users
  for all using (true) with check (true);


-- ═══════════════════════════════════════════════════════════
-- 案場主檔（案場管理區）
-- 第一次載入且此表為空時，網頁會自動種入內建 30 個案場
-- （名稱＋區域／客戶／容量／主負責人）。之後可在「案場管理」分頁維護。
-- ═══════════════════════════════════════════════════════════
create table if not exists public.ws_sites (
  id         text primary key,
  name       text not null,          -- 案場名稱（工單下拉顯示用）
  region     text,                   -- 區域（北部／南部…）
  customer   text,                   -- 客戶
  capacity   numeric,                -- 容量（kW）
  owner      text,                   -- 主負責人
  contract   text,                   -- 合約期間（來自各案收款明細）
  active     boolean default true,   -- 是否啟用（false＝停用，不出現在工單下拉）
  sort       int default 0,          -- 排序
  created_at timestamptz default now()
);

-- 既有資料表補欄（第一版沒有 contract 欄時）
alter table public.ws_sites add column if not exists contract text;

alter table public.ws_sites enable row level security;

drop policy if exists ws_sites_all on public.ws_sites;
create policy ws_sites_all on public.ws_sites
  for all using (true) with check (true);
