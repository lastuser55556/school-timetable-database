# Этап 4. Физическая модель PostgreSQL

| Поле | Тип | Проверка |
| --- | --- | --- |
| id | bigint identity | PRIMARY KEY |
| employee_no, code, name | text | NOT NULL, UNIQUE |
| lesson_date | date | NOT NULL |
| starts_at, ends_at | time | CHECK: конец позже начала |
| grade, student_count, capacity | integer | CHECK положительного значения |
| FK-поля урока | bigint | FOREIGN KEY |

Триггер урока проверяет границы периода, вместимость кабинета и пересечения для трёх ресурсов.
