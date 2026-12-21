-- Запрос 10 (сложный).
-- Для каждого города определить самую популярную игру по суммарному игровому
-- времени за всё время наблюдений. Если несколько игр набрали одинаковое время,
-- выводятся все. Показать часы в игре и долю (в %) от всего игрового времени
-- в клубах этого города.
with city_game as (
    select c.city,
           g.title,
           sum(bg.minutes_played) as minutes
    from booking_game as bg
    join game as g on g.game_id = bg.game_id
    join booking as b on b.booking_id = bg.booking_id
    join workstation as w on w.workstation_id = b.workstation_id
    join zone as z on z.zone_id = w.zone_id
    join club as c on c.club_id = z.club_id
    group by c.city, g.title
),
ranked as (
    select city,
           title,
           minutes,
           sum(minutes) over (partition by city)                  as city_minutes,
           rank()       over (partition by city order by minutes desc) as place
    from city_game
)
select city,
       title                                    as top_game,
       round(minutes / 60.0, 1)                 as hours,
       round(100.0 * minutes / city_minutes, 1) as share_pct
from ranked
where place = 1
order by hours desc, city, title;
