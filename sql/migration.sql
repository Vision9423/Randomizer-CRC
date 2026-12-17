-- установить postgres
-- sudo apt update
-- sudo apt install postgresql-client
-- psql --version

-- подключиться к бд через psql
-- psql 'postgres://connecting_string'

CREATE TEMP TABLE patients_stage (LIKE crc_randomizer.patients INCLUDING DEFAULTS);

-- проверить

SELECT pg_my_temp_schema()::regnamespace;

SELECT *
FROM patients_stage;

SELECT schemaname,
       tablename
FROM pg_tables
WHERE tablename = 'patients_stage';

-- импортировать
\copy patients_stage
FROM '.sandbox/data/patients_export.csv' WITH (FORMAT csv,
                                               HEADER true);

-- проверить
SELECT *
FROM patients_stage;

-- копировать из временной в постоянную
INSERT INTO crc_randomizer.patients OVERRIDING SYSTEM VALUE
SELECT *
FROM patients_stage;

-- сдвинуть последовательность id
SELECT setval(
  pg_get_serial_sequence('crc_randomizer.patients', 'id'),
  (SELECT COALESCE(MAX(id), 1) FROM crc_randomizer.patients)
);

-- проверка
SELECT pg_get_serial_sequence('crc_randomizer.patients', 'id');

SELECT last_value, is_called
FROM crc_randomizer.patients_id_seq;

-- удалить staging-таблицу
DROP TABLE patients_stage;

-- импорт credentials
CREATE TEMPORARY TABLE credentials_stage (LIKE crc_randomizer.credentials INCLUDING DEFAULTS);

select *
from credentials_stage;

select pg_my_temp_schema()::regnamespace;

select schemaname, tablename
from pg_tables
where tablename = 'credentials_stage';

\copy credentials_stage
FROM '.sandbox/data/credentials_export.csv' WITH (FORMAT csv,
                                               HEADER true);

select *
from credentials_stage;

insert into crc_randomizer.credentials
overriding system value
select *
from credentials_stage;

select setval(
    pg_get_serial_sequence('crc_randomizer.credentials', 'id'),
    (select coalesce(max(id), 1) from crc_randomizer.credentials)
);

select pg_get_serial_sequence('crc_randomizer.credentials', 'id');

select last_value, is_called
from crc_randomizer.credentials_id_seq;

drop table credentials_stage;

-- выход из psql
\q
