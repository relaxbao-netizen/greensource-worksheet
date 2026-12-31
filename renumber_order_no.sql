-- 將既有工單的「工單編號」改成新格式：英文名-西元年月日-當日序號
--   例：Pailung-20261230-01
-- 當日序號 = 同一人、同一工作日期，依建立時間(created_at)先後 01、02、03…
-- 英文名對照與網頁 App 的 NAME_EN 相同；清單外的人員用 WO
-- 只更新有工作日期(work_date 不為空)的資料；work_date 為空者保留原編號
-- 執行方式：Supabase → SQL Editor → 貼上整段 → Run

with seq as (
  select
    id,
    row_number() over (
      partition by person, work_date
      order by created_at nulls last, id
    ) as n
  from ws_work_orders
  where work_date is not null
)
update ws_work_orders w
set order_no =
      (case w.person
         when '許白龍' then 'Pailung'
         when '葉祐君' then 'Mike'
         when '楊宗衛' then 'EricY'
         when '李汎鎧' then 'Danny'
         when '鍾璧堯' then 'Leon'
         when '張哲弦' then 'Ethan'
         else 'WO'
       end)
      || '-' || to_char(w.work_date::date, 'YYYYMMDD')
      || '-' || lpad(seq.n::text, 2, '0')
from seq
where seq.id = w.id;

-- 確認結果（可選）：
-- select order_no, person, work_date, title from ws_work_orders order by work_date, person, order_no limit 50;
