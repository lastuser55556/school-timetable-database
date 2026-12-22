BEGIN;
INSERT INTO timetable(name,starts_on,ends_on) VALUES('2026/2027 — осенний семестр','2026-09-01','2026-12-25');
INSERT INTO teacher(employee_no,last_name,first_name,middle_name,email) VALUES('T-001','Иванова','Мария','Сергеевна','ivanova@school.local'),('T-002','Петров','Алексей','Игоревич','petrov@school.local'),('T-003','Соколова','Елена','Владимировна','sokolova@school.local'),('T-004','Ким','Дмитрий','Андреевич','kim@school.local');
INSERT INTO school_class(name,grade,letter,student_count) VALUES('7А',7,'А',25),('7Б',7,'Б',22),('8А',8,'А',24),('9А',9,'А',26);
INSERT INTO classroom(building,room_no,capacity,room_type) VALUES('Главный корпус','101',30,'standard'),('Главный корпус','102',28,'standard'),('Главный корпус','203',26,'computer'),('Лабораторный корпус','12',30,'laboratory'),('Спортивный корпус','1',35,'sports');
INSERT INTO subject(code,name) VALUES('MATH','Математика'),('RUS','Русский язык'),('ENG','Английский язык'),('PHY','Физика'),('PE','Физическая культура');
INSERT INTO time_slot(slot_no,starts_at,ends_at) VALUES(1,'08:30','09:15'),(2,'09:25','10:10'),(3,'10:20','11:05'),(4,'11:20','12:05'),(5,'12:15','13:00'),(6,'13:10','13:55');
WITH p AS(SELECT id FROM timetable WHERE name='2026/2027 — осенний семестр'),mon AS(SELECT date '2026-09-07' d)
INSERT INTO lesson(timetable_id,lesson_date,slot_id,teacher_id,class_id,classroom_id,subject_id)
SELECT p.id,mon.d+v.day_offset,(SELECT id FROM time_slot WHERE slot_no=v.slot_no),t.id,sc.id,r.id,s.id
FROM p CROSS JOIN mon CROSS JOIN(VALUES(0,1,'T-001','7А','101','MATH'),(0,2,'T-002','7Б','102','RUS'),(0,3,'T-003','8А','203','ENG'),(1,1,'T-001','7Б','101','MATH'),(1,2,'T-004','9А','12','PHY'),(1,4,'T-003','7А','203','ENG'),(2,1,'T-002','8А','102','RUS'),(2,3,'T-001','9А','101','MATH'),(2,5,'T-004','7Б','1','PE'),(3,2,'T-003','8А','203','ENG'),(3,4,'T-002','7А','102','RUS'),(4,1,'T-001','9А','101','MATH'),(4,2,'T-004','8А','1','PE'))v(day_offset,slot_no,employee_no,class_name,room_no,subject_code)
JOIN teacher t ON t.employee_no=v.employee_no JOIN school_class sc ON sc.name=v.class_name JOIN classroom r ON r.room_no=v.room_no JOIN subject s ON s.code=v.subject_code;
COMMIT;
