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
