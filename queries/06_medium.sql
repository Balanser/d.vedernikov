-- Запрос 6 (средний).
-- Какие игры держать в библиотеке: для каждой игры — сколько часов в неё
-- сыграли за осень (сентябрь–ноябрь 2026), сколько разных гостей в неё играли
-- и в скольких клубах. Игры, которые за осень никто не запускал, тоже выводятся.
select g.title,
       g.genre,
       round(coalesce(sum(bg.minutes_played), 0) / 60.0, 1) as hours_played,
       count(distinct b.client_id)                         as players,
       count(distinct z.club_id)                           as clubs
from game as g
left join (booking_game as bg
           join booking as b
             on b.booking_id = bg.booking_id
            and lower(b.period) >= timestamptz '2026-09-01 00:00+03'
            and lower(b.period) <  timestamptz '2026-12-01 00:00+03'
           join workstation as w on w.workstation_id = b.workstation_id
           join zone as z on z.zone_id = w.zone_id)
       on bg.game_id = g.game_id
group by g.game_id, g.title, g.genre
order by hours_played desc, g.title;
