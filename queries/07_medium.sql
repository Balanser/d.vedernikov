-- Запрос 7 (средний).
-- Программа лояльности: найти постоянных гостей, которые с 1 сентября 2026 года
-- потратили в клубах сети больше 40 000 ₽. Для каждого — ник, имя, число визитов,
-- сумма трат и средняя длительность сессии в часах. Самые щедрые — сверху.
select c.client_id,
       c.nickname,
       c.last_name || ' ' || c.first_name as full_name,
       count(*)                           as visits,
       sum(b.amount)                      as spent,
       round(avg(extract(epoch from upper(b.period) - lower(b.period))) / 3600, 1)
                                          as avg_hours
from client as c
join booking as b on b.client_id = c.client_id
where b.status = 'completed'
  and lower(b.period) >= timestamptz '2026-09-01 00:00+03'
group by c.client_id, c.nickname, c.last_name, c.first_name
having sum(b.amount) > 40000
order by spent desc, c.client_id;
