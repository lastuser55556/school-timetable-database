<div align="center">

![Школьное расписание](assets/timetable-flow.svg)

# Управление школьным расписанием

Учебный проект PostgreSQL по проектированию базы данных, запросам, проверкам целостности и веб-просмотру расписания.

</div>

## Что входит в проект

- Учёт учителей, школьных классов, кабинетов, предметов и временных слотов.
- Создание, изменение и удаление уроков.
- Проверка пересечений учителя, кабинета и класса на уровне базы данных.
- Расписание по дням, классам и учителям с подсветкой конфликтов.
- Поиск свободных кабинетов и отчёты о недельной нагрузке.

## Этапы

| Этап | Результат | Материалы |
| --- | --- | --- |
| 1 | Требования, роли, правила и объёмы | [Документ](stage-1/homework/README.md) |
| 2 | Сущности, связи и жизненный цикл | [Концептуальная модель](stage-2/homework/README.md) |
| 3 | Отношения, ключи и нормализация | [Логическая модель](stage-3/homework/README.md) |
| 4 | Типы PostgreSQL, индексы и ограничения | [Физическая модель](stage-4/homework/README.md) |
| 5 | SQL-схема, данные, запросы и проверки | [Реализация](stage-5/homework/README.md) |

## Модель данных

~~~mermaid
erDiagram
    TIMETABLE ||--o{ LESSON : содержит
    TIME_SLOT ||--o{ LESSON : задаёт
    TEACHER ||--o{ LESSON : проводит
    SCHOOL_CLASS ||--o{ LESSON : посещает
    CLASSROOM ||--o{ LESSON : проходит
    SUBJECT ||--o{ LESSON : имеет
~~~

Каждый урок связан с учителем, классом, кабинетом, предметом, датой и временным слотом. Триггер базы данных запрещает пересечение активных уроков для одного ресурса.

## Быстрый запуск

Нужны PostgreSQL 14+ и пустая база `school_timetable`.

~~~text
psql -v ON_ERROR_STOP=1 -d school_timetable -f stage-5/sql/00_schema.sql
psql -v ON_ERROR_STOP=1 -d school_timetable -f stage-5/sql/01_seed.sql
psql -v ON_ERROR_STOP=1 -d school_timetable -f stage-5/sql/02_queries.sql
psql -v ON_ERROR_STOP=1 -d school_timetable -f stage-5/sql/03_checks.sql
~~~

## Веб-интерфейс

Откройте [`web/index.html`](web/index.html) в браузере. Это автономный демонстрационный интерфейс с недельной сеткой, фильтрами класса и учителя, поиском свободного кабинета и подсветкой конфликтов.

## Практические занятия

| № | Тема | Практика |
| --- | --- | --- |
| 1 | [Качество данных](lesson_01/class/README.md) | [Проверка таблицы](lesson_01/homework/README.md) |
| 2 | [Реляционная модель](lesson_02/class/README.md) | [Сущности и ключи](lesson_02/homework/README.md) |
| 3 | [PostgreSQL](lesson_03/class/README.md) | [Первые запросы](lesson_03/homework/README.md) |
| 4 | [Связи](lesson_04/class/README.md) | [Связи школы](lesson_04/homework/README.md) |

## Структура

~~~text
assets/              Иллюстрация проекта
web/                 Веб-интерфейс
lesson_01–lesson_04/  Конспекты и практические задания
stage-1/             Требования
stage-2/             Концептуальная модель
stage-3/             Логическая модель
stage-4/             Физическая модель
stage-5/sql/         SQL-схема, данные, запросы, проверки и операции
~~~
