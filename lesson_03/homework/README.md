# Практика 3. Первые запросы

~~~sql
SELECT count(*) AS lesson_count FROM lesson;
SELECT name,starts_on,ends_on FROM timetable ORDER BY starts_on;
SELECT * FROM teacher_weekly_load((SELECT id FROM timetable LIMIT 1));
~~~
