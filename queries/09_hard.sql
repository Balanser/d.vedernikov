-- Запрос 9 (сложный).
-- Загрузка игровых зон за ноябрь 2026 года: какую долю времени места зоны
-- были заняты. Сессии, пересекающие границу месяца, учитываются только той
-- частью, что попала в ноябрь (пересечение диапазонов). Отменённые брони не
-- учитываются, места в ремонте — тоже. Внутри каждого клуба зоны ранжируются
-- по загрузке; выводятся клубы и зоны с загрузкой и местом в рейтинге клуба.
with month as (
    select tstzrange(timestamptz '2026-11-01 00:00+03',
                     timestamptz '2026-12-01 00:00+03') as r
),
busy as (
    select w.zone_id,
           sum(upper(b.period * m.r) - lower(b.period * m.r)) as busy_time
    from booking as b
    join month as m on b.period && m.r
    join workstation as w on w.workstation_id = b.workstation_id and w.is_active
    where b.status <> 'cancelled'
    group by w.zone_id
),
capacity as (
    select w.zone_id,
           count(*) * (upper(m.r) - lower(m.r)) as total_time
    from workstation as w
    cross join month as m
    where w.is_active
    group by w.zone_id, m.r
),
load as (
    select z.club_id,
           z.zone_type,
           extract(epoch from coalesce(bs.busy_time, interval '0'))
             / extract(epoch from cp.total_time) as share
    from zone as z
    join capacity as cp on cp.zone_id = z.zone_id
    left join busy as bs on bs.zone_id = z.zone_id
)
select c.name                                   as club,
       l.zone_type,
       round(100 * l.share, 1)                  as load_pct,
       rank() over (partition by l.club_id
                    order by l.share desc)      as place_in_club
from load as l
join club as c on c.club_id = l.club_id
order by c.name, place_in_club, l.zone_type;
