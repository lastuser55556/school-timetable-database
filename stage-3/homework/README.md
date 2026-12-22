# Этап 3. Логическая модель

| Отношение | Ключи и атрибуты |
| --- | --- |
| TIMETABLE | PK id, name, starts_on, ends_on |
| TEACHER | PK id, UQ employee_no, ФИО, email |
| SCHOOL_CLASS | PK id, UQ name, grade, letter, student_count |
| CLASSROOM | PK id, UQ building + room_no, capacity |
| SUBJECT | PK id, UQ code, UQ name |
| TIME_SLOT | PK id, UQ slot_no, starts_at, ends_at |
| LESSON | PK id, FK справочников, lesson_date, weekday |

Все справочники связаны с `LESSON` по схеме 1:N. Нормализация хранит сведения об учителе, кабинете и предмете в одном месте.
