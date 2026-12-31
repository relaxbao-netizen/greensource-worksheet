-- 依「工作內容(title)」關鍵字，將尚未分類(空白或「其他」)的工單自動歸類工作類型。
-- 已有類型的工單不會被更動。CASE 由上到下，先匹配者優先。
-- 用法：Supabase → SQL Editor → 貼上整段 → Run。可重複執行。

update ws_work_orders set type = case
  when title ~ '熱顯|熱像'                                   then '熱顯像檢測'
  when title ~ '高壓'                                        then '高壓檢'
  when title ~ '洗板|洗版|清洗|沖洗'                         then '洗板'
  when title ~ '緊急|故障|跳脫|停機|燒毀|起火|搶修'          then '緊急維修'
  when title ~ '半年檢|年檢|定期|保養'                       then '定期保養'
  when title ~ '點檢|巡檢|巡視|現勘|查修|檢查|檢測|檢修|監控|空拍|漏水|缺失|查線|報修|量測|會勘|場勘|勘查|測試|PR'
                                                            then '點檢'
  when title ~ '更換|維修|修剪|修補|修復|改善|校正|設定|砍樹|遮陰|移位|破片|跳接|優化器|推桿|報廢|清點|送電|安裝|固定|保護套|鋪設|補漆|除鏽|打平|斷開|拆除|修整|貼片|標籤|圍籬|清理|除草|鋸樹|矽利康|風扇|散熱|MPPT|修改|修正|調整'
                                                            then '更換維修'
  else '其他'
end
where type is null or type = '' or type = '其他';

-- 跑完確認分布：
-- select coalesce(nullif(type,''),'(空)') as 類型, count(*) from ws_work_orders group by 1 order by 2 desc;
