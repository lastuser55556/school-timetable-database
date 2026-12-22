-- Схема управления школьным расписанием. PostgreSQL 14+.
DROP TABLE IF EXISTS lesson CASCADE;
DROP TABLE IF EXISTS time_slot CASCADE;
DROP TABLE IF EXISTS subject CASCADE;
DROP TABLE IF EXISTS classroom CASCADE;
DROP TABLE IF EXISTS school_class CASCADE;
DROP TABLE IF EXISTS teacher CASCADE;
DROP TABLE IF EXISTS timetable CASCADE;
CREATE TABLE timetable (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,name text NOT NULL UNIQUE,starts_on date NOT NULL,ends_on date NOT NULL,is_active boolean NOT NULL DEFAULT true,CHECK (ends_on>=starts_on));
CREATE TABLE teacher (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,employee_no text NOT NULL UNIQUE,last_name text NOT NULL,first_name text NOT NULL,middle_name text,email text UNIQUE,is_active boolean NOT NULL DEFAULT true,CHECK(length(trim(employee_no))>0),CHECK(email IS NULL OR position('@' IN email)>1));
CREATE TABLE school_class (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,name text NOT NULL UNIQUE,grade smallint NOT NULL CHECK(grade BETWEEN 1 AND 11),letter char(1) NOT NULL CHECK(letter ~ '^[А-ЯA-Z]$'),student_count integer NOT NULL CHECK(student_count>0));
CREATE TABLE classroom (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,building text NOT NULL DEFAULT 'Главный корпус',room_no text NOT NULL,capacity integer NOT NULL CHECK(capacity>0),room_type text NOT NULL DEFAULT 'standard' CHECK(room_type IN('standard','computer','laboratory','sports','assembly')),is_available boolean NOT NULL DEFAULT true,UNIQUE(building,room_no));
CREATE TABLE subject (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,code text NOT NULL UNIQUE,name text NOT NULL UNIQUE,CHECK(length(trim(code))>0),CHECK(length(trim(name))>0));
CREATE TABLE time_slot (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,slot_no smallint NOT NULL UNIQUE CHECK(slot_no>0),starts_at time NOT NULL,ends_at time NOT NULL,CHECK(ends_at>starts_at));
CREATE TABLE lesson (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,timetable_id bigint NOT NULL REFERENCES timetable(id) ON UPDATE CASCADE ON DELETE RESTRICT,lesson_date date NOT NULL,weekday smallint GENERATED ALWAYS AS(extract(isodow FROM lesson_date)::smallint) STORED,slot_id bigint NOT NULL REFERENCES time_slot(id) ON UPDATE CASCADE ON DELETE RESTRICT,teacher_id bigint NOT NULL REFERENCES teacher(id) ON UPDATE CASCADE ON DELETE RESTRICT,class_id bigint NOT NULL REFERENCES school_class(id) ON UPDATE CASCADE ON DELETE RESTRICT,classroom_id bigint NOT NULL REFERENCES classroom(id) ON UPDATE CASCADE ON DELETE RESTRICT,subject_id bigint NOT NULL REFERENCES subject(id) ON UPDATE CASCADE ON DELETE RESTRICT,lesson_type text NOT NULL DEFAULT 'Урок' CHECK(lesson_type IN('Урок','Практика','Контрольная','Классный час')),notes text,created_at timestamptz NOT NULL DEFAULT now());
CREATE INDEX lesson_date_slot_idx ON lesson(lesson_date,slot_id); CREATE INDEX lesson_teacher_date_idx ON lesson(teacher_id,lesson_date); CREATE INDEX lesson_class_date_idx ON lesson(class_id,lesson_date); CREATE INDEX lesson_classroom_date_idx ON lesson(classroom_id,lesson_date);
CREATE OR REPLACE FUNCTION validate_lesson() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE new_slot time_slot%ROWTYPE; period timetable%ROWTYPE; class_size integer;
BEGIN
 SELECT * INTO STRICT new_slot FROM time_slot WHERE id=NEW.slot_id; SELECT * INTO STRICT period FROM timetable WHERE id=NEW.timetable_id;
 IF NEW.lesson_date<period.starts_on OR NEW.lesson_date>period.ends_on THEN RAISE EXCEPTION 'Дата урока вне учебного периода' USING ERRCODE='23514'; END IF;
 SELECT student_count INTO STRICT class_size FROM school_class WHERE id=NEW.class_id;
 IF NOT EXISTS(SELECT 1 FROM classroom WHERE id=NEW.classroom_id AND is_available) THEN RAISE EXCEPTION 'Кабинет недоступен' USING ERRCODE='23514'; END IF;
 IF (SELECT capacity FROM classroom WHERE id=NEW.classroom_id)<class_size THEN RAISE EXCEPTION 'Вместимость кабинета меньше численности класса' USING ERRCODE='23514'; END IF;
 IF EXISTS(SELECT 1 FROM lesson l JOIN time_slot old_slot ON old_slot.id=l.slot_id WHERE l.id<>COALESCE(NEW.id,0) AND l.lesson_date=NEW.lesson_date AND(l.teacher_id=NEW.teacher_id OR l.class_id=NEW.class_id OR l.classroom_id=NEW.classroom_id) AND tsrange(NEW.lesson_date+new_slot.starts_at,NEW.lesson_date+new_slot.ends_at,'[)') && tsrange(l.lesson_date+old_slot.starts_at,l.lesson_date+old_slot.ends_at,'[)')) THEN RAISE EXCEPTION 'Конфликт расписания: учитель, класс или кабинет уже занят' USING ERRCODE='23P01'; END IF;
 RETURN NEW;
END; $$;
CREATE TRIGGER lesson_validate BEFORE INSERT OR UPDATE ON lesson FOR EACH ROW EXECUTE FUNCTION validate_lesson();
CREATE OR REPLACE FUNCTION find_free_classrooms(p_day date,p_slot_id bigint) RETURNS TABLE(classroom_id bigint,building text,room_no text,capacity integer,room_type text) LANGUAGE sql STABLE AS $$ SELECT c.id,c.building,c.room_no,c.capacity,c.room_type FROM classroom c WHERE c.is_available AND NOT EXISTS(SELECT 1 FROM lesson l WHERE l.lesson_date=p_day AND l.classroom_id=c.id AND l.slot_id=p_slot_id) ORDER BY c.building,c.room_no $$;
CREATE OR REPLACE FUNCTION teacher_weekly_load(p_timetable_id bigint) RETURNS TABLE(teacher_id bigint,employee_no text,teacher_name text,lesson_count bigint,teaching_minutes numeric) LANGUAGE sql STABLE AS $$ SELECT t.id,t.employee_no,concat_ws(' ',t.last_name,t.first_name,t.middle_name),count(l.id),coalesce(sum(extract(epoch FROM(s.ends_at-s.starts_at))/60),0) FROM teacher t LEFT JOIN lesson l ON l.teacher_id=t.id AND l.timetable_id=p_timetable_id LEFT JOIN time_slot s ON s.id=l.slot_id GROUP BY t.id,t.employee_no,t.last_name,t.first_name,t.middle_name ORDER BY teaching_minutes DESC,teacher_name $$;
