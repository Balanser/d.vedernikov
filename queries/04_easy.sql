-- Запрос 4 (простой).
-- Утренний обзвон: администраторы напоминают гостям о неоплаченных бронях,
-- которые начинаются завтра, 19 декабря 2026 года (по московскому времени).
-- Вывести бронь, гостя, место и время начала и окончания; по времени начала.
select booking_id,
       client_id,
       workstation_id,
       lower(period) as starts_at,
       upper(period) as ends_at
from booking
where status = 'reserved'
  and payment_method is null
  and lower(period) >= timestamptz '2026-12-19 00:00+03'
  and lower(period) <  timestamptz '2026-12-20 00:00+03'
order by starts_at, booking_id;
