-- Запрос 2 (простой).
-- Команда ищет места для киберспортивной тренировки: исправные ПК с монитором
-- не ниже 240 Гц и не менее 32 ГБ оперативной памяти.
-- Вывести 10 мест с самыми быстрыми мониторами; при равной частоте — по номеру места.
select workstation_id,
       zone_id,
       seat_number,
       cpu,
       gpu,
       ram_gb,
       monitor_hz
from workstation
where device_type = 'pc'
  and is_active
  and monitor_hz >= 240
  and ram_gb >= 32
order by monitor_hz desc, workstation_id
limit 10;
