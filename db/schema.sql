-- Схема базы данных сети компьютерных клубов COLIZEUM.
-- Запуск: psql -v ON_ERROR_STOP=1 -f db/schema.sql postgres

set client_encoding = 'UTF8';

-- Пересоздание базы. Локаль C есть в любой ОС, поэтому дамп грузится и в Windows, и в Linux.
drop database if exists "d.vedernikov";
create database "d.vedernikov" encoding 'UTF8' locale 'C' template template0;
alter database "d.vedernikov" set timezone to 'Europe/Moscow';
\connect d.vedernikov
set client_encoding = 'UTF8';

-- Расширение для ограничения EXCLUDE: сравнение bigint через = в индексе GiST.
create extension if not exists btree_gist;

-- Клубы сети.
create table club (
    club_id  bigint generated always as identity,
    name     text not null,
    city     text not null,
    address  text not null,
    format   text not null,
    phone    text,

    constraint pk_club primary key (club_id),
    constraint uq_club_name unique (name),
    constraint uq_club_city_address unique (city, address),
    constraint ck_club_format check (format in ('standard', 'premium', 'camp')),
    constraint ck_club_phone check (phone ~ '^\+7 \d{3} \d{3}-\d{2}-\d{2}$'),
    constraint ck_club_name check (length(name) between 3 and 100),
    constraint ck_club_city check (length(city) between 2 and 60)
);

-- Игровые зоны клубов и их тарифы.
create table zone (
    zone_id      bigint generated always as identity,
    club_id      bigint not null,
    zone_type    text not null,
    price_day    numeric(8, 2) not null,
    price_night  numeric(8, 2) not null,

    constraint pk_zone primary key (zone_id),
    constraint uq_zone_club_type unique (club_id, zone_type),
    constraint ck_zone_type check (zone_type in
        ('STANDARD', 'STANDARD PRO', 'BOOTCAMP', 'BOOTCAMP+', 'SOLO', 'TV VIP')),
    constraint ck_zone_price_day check (price_day > 0),
    constraint ck_zone_price_night check (price_night >= price_day),
    constraint fk_zone_club foreign key (club_id)
        references club (club_id) on delete cascade on update cascade
);

-- Игровые места: ПК и PlayStation 5.
create table workstation (
    workstation_id bigint generated always as identity,
    zone_id        bigint   not null,
    seat_number    smallint not null,
    device_type    text     not null,
    cpu            text,
    gpu            text,
    ram_gb         smallint,
    monitor_hz     smallint not null,
    is_active      boolean  not null default true,

    constraint pk_workstation primary key (workstation_id),
    constraint uq_workstation_zone_seat unique (zone_id, seat_number),
    constraint ck_workstation_seat check (seat_number between 1 and 300),
    constraint ck_workstation_device check (device_type in ('pc', 'ps5')),
    constraint ck_workstation_pc_parts check (
        (device_type = 'pc'  and cpu is not null and gpu is not null and ram_gb is not null) or
        (device_type = 'ps5' and cpu is null     and gpu is null     and ram_gb is null)),
    constraint ck_workstation_ram check (ram_gb in (8, 16, 32, 64)),
    constraint ck_workstation_hz check (monitor_hz between 60 and 540),
    constraint fk_workstation_zone foreign key (zone_id)
        references zone (zone_id) on delete cascade on update cascade
);

-- Гости.
create table client (
    client_id      bigint generated always as identity,
    nickname       text        not null,
    last_name      text        not null,
    first_name     text        not null,
    phone          text        not null,
    email          text,
    birth_date     date        not null,
    registered_at  timestamptz not null default now(),
    bonus_balance  numeric(10, 2) not null default 0,

    constraint pk_client primary key (client_id),
    constraint uq_client_nickname unique (nickname),
    constraint uq_client_phone unique (phone),
    constraint uq_client_email unique (email),
    constraint ck_client_nickname check (nickname ~ '^[A-Za-z0-9_.-]{3,24}$'),
    constraint ck_client_phone check (phone ~ '^\+7 \d{3} \d{3}-\d{2}-\d{2}$'),
    constraint ck_client_email check (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
    constraint ck_client_birth check (birth_date >= date '1940-01-01'),
    constraint ck_client_age check (birth_date <= ((registered_at at time zone 'Europe/Moscow')::date - interval '14 years')),
    constraint ck_client_bonus check (bonus_balance >= 0)
);

-- Бронирования мест.
create table booking (
    booking_id      bigint generated always as identity,
    client_id       bigint        not null,
    workstation_id  bigint        not null,
    period          tstzrange     not null,
    status          text          not null default 'reserved',
    amount          numeric(10, 2) not null,
    payment_method  text,
    created_at      timestamptz   not null default now(),

    constraint pk_booking primary key (booking_id),
    constraint ck_booking_period check (
        not isempty(period) and lower_inc(period) and not upper_inc(period)
        and not lower_inf(period) and not upper_inf(period)),
    constraint ck_booking_duration check (
        upper(period) - lower(period) between interval '1 hour' and interval '12 hours'),
    constraint ck_booking_status check (status in ('reserved', 'completed', 'cancelled')),
    constraint ck_booking_amount check (amount >= 0),
    constraint ck_booking_cancelled_free check (status <> 'cancelled' or amount = 0),
    constraint ck_booking_payment check (payment_method in ('card', 'sbp', 'cash', 'bonus')),
    constraint ck_booking_completed_paid check (status <> 'completed' or payment_method is not null),
    constraint ck_booking_created check (created_at <= lower(period)),
    constraint ex_booking_no_overlap exclude using gist
        (workstation_id with =, period with &&) where (status <> 'cancelled'),
    constraint fk_booking_client foreign key (client_id)
        references client (client_id) on delete restrict on update cascade,
    constraint fk_booking_workstation foreign key (workstation_id)
        references workstation (workstation_id) on delete restrict on update cascade
);

-- Игры.
create table game (
    game_id       bigint generated always as identity,
    title         text     not null,
    genre         text     not null,
    developer     text     not null,
    release_year  smallint,
    is_free       boolean  not null,

    constraint pk_game primary key (game_id),
    constraint uq_game_title unique (title),
    constraint ck_game_genre check (genre in
        ('шутер', 'MOBA', 'королевская битва', 'выживание', 'песочница',
         'экшен', 'спортивный симулятор', 'файтинг')),
    constraint ck_game_year check (release_year between 1990 and 2100)
);

-- Игры, запущенные в сессии (связь M:N).
create table booking_game (
    booking_id      bigint   not null,
    game_id         bigint   not null,
    minutes_played  smallint not null,

    constraint pk_booking_game primary key (booking_id, game_id),
    constraint ck_booking_game_minutes check (minutes_played between 1 and 720),
    constraint fk_booking_game_booking foreign key (booking_id)
        references booking (booking_id) on delete cascade on update cascade,
    constraint fk_booking_game_game foreign key (game_id)
        references game (game_id) on delete restrict on update cascade
);

-- Индексы внешних ключей.
create index ix_booking_client_id      on booking (client_id);
create index ix_booking_workstation_id on booking (workstation_id);
create index ix_booking_game_game_id   on booking_game (game_id);

-- Представление v_session: бронирование вместе с клубом, зоной, местом и гостем.
create view v_session as
select b.booking_id,
       c.city,
       c.name                                   as club_name,
       z.zone_type,
       w.seat_number,
       w.device_type,
       b.client_id,
       cl.nickname,
       lower(b.period)                          as starts_at,
       upper(b.period)                          as ends_at,
       round(extract(epoch from upper(b.period) - lower(b.period)) / 3600, 2) as hours,
       b.status,
       b.amount,
       b.payment_method
from booking as b
join workstation as w  on w.workstation_id = b.workstation_id
join zone        as z  on z.zone_id        = w.zone_id
join club        as c  on c.club_id        = z.club_id
join client      as cl on cl.client_id     = b.client_id;

-- Индекс для запроса 4.
create index ix_booking_reserved_unpaid_start
    on booking (lower(period))
    where status = 'reserved' and payment_method is null;

-- Индекс для запросов 5 и 8.
create index ix_booking_completed_start
    on booking (lower(period)) include (workstation_id, client_id, amount)
    where status = 'completed';
