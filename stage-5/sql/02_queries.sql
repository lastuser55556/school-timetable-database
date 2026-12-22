-- 1. Расписание определённого класса.
SELECT l.lesson_date,ts.slot_no,ts.starts_at,ts.ends_at,s.name subject,concat_ws(' ',t.last_name,t.first_name) teacher,c.building||' '||c.room_no classroom
FROM lesson l JOIN school_class sc ON sc.id=l.class_id JOIN time_slot ts ON ts.id=l.slot_id JOIN subject s ON s.id=l.subject_id JOIN teacher t ON t.id=l.teacher_id JOIN classroom c ON c.id=l.classroom_id WHERE sc.name='7А' ORDER BY l.lesson_date,ts.slot_no;
-- 2. Расписание учителя.
SELECT l.lesson_date,ts.slot_no,sc.name class_name,s.name subject,c.room_no classroom FROM lesson l JOIN teacher t ON t.id=l.teacher_id JOIN school_class sc ON sc.id=l.class_id JOIN subject s ON s.id=l.subject_id JOIN classroom c ON c.id=l.classroom_id JOIN time_slot ts ON ts.id=l.slot_id WHERE t.employee_no='T-001' ORDER BY l.lesson_date,ts.slot_no;
-- 3. Конфликты учителей.
SELECT a.id first_lesson,b.id second_lesson,a.lesson_date,a.teacher_id FROM lesson a JOIN lesson b ON b.id>a.id AND b.lesson_date=a.lesson_date AND b.teacher_id=a.teacher_id JOIN time_slot sa ON sa.id=a.slot_id JOIN time_slot sb ON sb.id=b.slot_id WHERE tsrange(a.lesson_date+sa.starts_at,a.lesson_date+sa.ends_at,'[)')&&tsrange(b.lesson_date+sb.starts_at,b.lesson_date+sb.ends_at,'[)');
-- 4. Конфликты кабинетов.
SELECT a.id first_lesson,b.id second_lesson,a.lesson_date,a.classroom_id FROM lesson a JOIN lesson b ON b.id>a.id AND b.lesson_date=a.lesson_date AND b.classroom_id=a.classroom_id JOIN time_slot sa ON sa.id=a.slot_id JOIN time_slot sb ON sb.id=b.slot_id WHERE tsrange(a.lesson_date+sa.starts_at,a.lesson_date+sa.ends_at,'[)')&&tsrange(b.lesson_date+sb.starts_at,b.lesson_date+sb.ends_at,'[)');
-- 5. Конфликты классов.
SELECT a.id first_lesson,b.id second_lesson,a.lesson_date,a.class_id FROM lesson a JOIN lesson b ON b.id>a.id AND b.lesson_date=a.lesson_date AND b.class_id=a.class_id JOIN time_slot sa ON sa.id=a.slot_id JOIN time_slot sb ON sb.id=b.slot_id WHERE tsrange(a.lesson_date+sa.starts_at,a.lesson_date+sa.ends_at,'[)')&&tsrange(b.lesson_date+sb.starts_at,b.lesson_date+sb.ends_at,'[)');
-- 6. Свободные кабинеты.
SELECT * FROM find_free_classrooms('2026-09-07',(SELECT id FROM time_slot WHERE slot_no=1));
-- 7. Недельная нагрузка.
SELECT * FROM teacher_weekly_load((SELECT id FROM timetable WHERE name='2026/2027 — осенний семестр'));
-- 8. Учителя с максимальной нагрузкой.
WITH loads AS(SELECT * FROM teacher_weekly_load((SELECT id FROM timetable WHERE name='2026/2027 — осенний семестр'))) SELECT * FROM loads WHERE teaching_minutes=(SELECT max(teaching_minutes) FROM loads);
-- 9. Расписание на всю неделю.
SELECT l.lesson_date,ts.slot_no,sc.name class_name,s.name subject,concat_ws(' ',t.last_name,t.first_name) teacher,c.room_no FROM lesson l JOIN time_slot ts ON ts.id=l.slot_id JOIN school_class sc ON sc.id=l.class_id JOIN subject s ON s.id=l.subject_id JOIN teacher t ON t.id=l.teacher_id JOIN classroom c ON c.id=l.classroom_id ORDER BY l.lesson_date,ts.slot_no,sc.name;
-- 10. Количество уроков по предметам.
SELECT s.code,s.name,count(l.id) lesson_count FROM subject s LEFT JOIN lesson l ON l.subject_id=s.id GROUP BY s.id ORDER BY lesson_count DESC,s.name;
