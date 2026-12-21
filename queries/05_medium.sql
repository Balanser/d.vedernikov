-- Запрос 5 (средний).
-- Отчёт для управляющего сетью: выручка каждого клуба за ноябрь 2026 года —
-- число завершённых сессий, сумма оплат и средний чек.
-- Клубы, где в ноябре не было ни одной сессии, тоже выводятся (с нулями).
select c.name,
       c.city,
       count(b.booking_id)                 as sessions,
       coalesce(sum(b.amount), 0)          as revenue,
       coalesce(round(avg(b.amount), 2), 0) as avg_check
from club as c
join zone as z on z.club_id = c.club_id
join workstation as w on w.zone_id = z.zone_id
left join booking as b
       on b.workstation_id = w.workstation_id
      and b.status = 'completed'
      and lower(b.period) >= timestamptz '2026-11-01 00:00+03'
      and lower(b.period) <  timestamptz '2026-12-01 00:00+03'
group by c.club_id, c.name, c.city
order by revenue desc, c.name;
