# PostgreSQL и выполнение запросов

PostgreSQL хранит таблицы, индексы и ограничения. Запрос соединяет урок со справочниками.

~~~sql
SELECT c.building,c.room_no,c.capacity FROM classroom c WHERE c.is_available ORDER BY c.building,c.room_no;
~~~
