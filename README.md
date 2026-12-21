d.vedernikov — база данных сети компьютерных клубов COLIZEUM

Курсовая работа по дисциплине «Базы данных и сетевые технологии», СПбГУ.
Выполнил Ведерников Д., группа 25.Б02-пу.

Отчёт: docs/d.vedernikov.pdf


Развернуть базу из дампа (одна команда)

    psql -U postgres -v ON_ERROR_STOP=1 -f d.vedernikov.sql postgres

Дамп сам удаляет и заново создаёт базу d.vedernikov, затем создаёт таблицы, ограничения, индексы, представление и загружает данные. Проверка:

    psql -U postgres -d d.vedernikov -c "\dt"

Должно быть 7 таблиц: booking, booking_game, client, club, game, workstation, zone.


Собрать базу из исходников

    psql -U postgres -v ON_ERROR_STOP=1 -f db/schema.sql postgres
    psql -U postgres -v ON_ERROR_STOP=1 -d d.vedernikov -f db/seed.sql


Сделать дамп

    pg_dump -U postgres --no-owner --no-privileges --clean --if-exists --create -d d.vedernikov -f d.vedernikov.sql

Файл d.vedernikov.sql получен этой командой без ручной правки.


Где что лежит

    db/schema.sql      создание базы, таблиц, ограничений, индексов и представления
    db/seed.sql        данные
    queries/           10 запросов: 01_easy … 04_easy, 05_medium … 07_medium, 08_hard … 10_hard
    docs/er.mmd        ER-диаграмма (Mermaid)
    docs/d.vedernikov.pdf  отчёт
    d.vedernikov.sql   итоговый дамп

Запрос выполняется так:

    psql -U postgres -d d.vedernikov -f queries/05_medium.sql


Версии

Проверено на PostgreSQL 16.15. Нужно расширение btree_gist, оно входит в стандартную поставку. Дамп содержит команды \restrict, которые понимает psql версий 16.10, 17.6, 18 и новее.


Windows

Если psql не находится, добавьте папку C:\Program Files\PostgreSQL\<версия>\bin в переменную Path.
Чтобы русский текст в выводе читался, перед запуском psql в cmd выполните:

    chcp 1251
    set PGCLIENTENCODING=WIN1251

На загрузку дампа это не влияет: в нём задано client_encoding = 'UTF8'.
