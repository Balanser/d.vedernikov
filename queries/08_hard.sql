-- Запрос 8 (сложный).
-- Определить самый популярный клуб (клубы) декабря 2026 года — с наибольшим
-- числом разных гостей, побывавших в нём (завершённые сессии с 1 по 17 декабря).
-- Если несколько клубов набрали одинаковое число гостей, выводятся все.
-- Дополнительно: сколько всего сессий было в клубе и какую долю гостей
-- всей сети (в процентах) он принял.
with visits as (
    select z.club_id,
           b.client_id
    from booking as b
    join workstation as w on w.workstation_id = b.workstation_id
    join zone as z on z.zone_id = w.zone_id
    where b.status = 'completed'
      and lower(b.period) >= timestamptz '2026-12-01 00:00+03'
      and lower(b.period) <  timestamptz '2026-12-18 00:00+03'
),
per_club as (
    select club_id,
           count(distinct client_id) as guests,
           count(*)                  as sessions,
           rank() over (order by count(distinct client_id) desc) as place
    from visits
    group by club_id
),
network as (
    select count(distinct client_id) as guests
    from visits
)
select c.name,
       c.city,
       p.guests,
       p.sessions,
       round(100.0 * p.guests / n.guests, 1) as guests_share_pct
from per_club as p
cross join network as n
join club as c on c.club_id = p.club_id
where p.place = 1
order by c.name;
