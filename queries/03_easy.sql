-- Запрос 3 (простой).
-- Для витрины в приложении: сколько игр каждого жанра есть в библиотеке клубов,
-- сколько из них бесплатных (free-to-play) и год выхода самой старой игры жанра.
-- Игры без даты релиза (ранний доступ) учитываются в количестве, но не в годе.
select genre,
       count(*)                          as games_total,
       count(*) filter (where is_free)   as free_games,
       min(release_year)                 as oldest_release
from game
group by genre
order by games_total desc, genre;
