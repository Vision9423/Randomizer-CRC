-- проверка БД
SELECT
current_database() AS database_name,
current_user AS current_user,
session_user AS session_user,
version() AS postgres_version;

SELECT
schemaname,
tablename,
tableowner
from pg_tables
where schemaname = 'crc_randomizer'
order by tablename;

-- посмотреть текущего владельца схемы
select
nspname AS schema_name,
pg_get_userbyid(nspowner) AS schema_owner
from pg_namespace
where nspname = 'crc_randomizer';

-- создать роль с правами доступа к данным
create role crc_app_rw
NOLOGIN
NOSUPERUSER
NOCREATEDB
NOCREATEROLE
NOREPLICATION
NOBYPASSRLS;

-- создать отдельного пользователя
create role crc_shiny_login
LOGIN
NOSUPERUSER
NOCREATEDB
NOCREATEROLE
NOREPLICATION
NOBYPASSRLS
INHERIT
CONNECTION LIMIT 10;

-- настроить пароль, например, через psql
\password crc_shiny_login

-- назначаем пользователю роль
GRANT crc_app_rw TO crc_shiny_login;

-- проверить членство
SELECT
member.rolname AS member,
granted.rolname AS granted_role
FROM pg_auth_members m
JOIN pg_roles granted
ON granted.oid = m.roleid
JOIN pg_roles member
ON member.oid = m.member
WHERE member.rolname = 'crc_shiny_login';

-- настроить права
-- доступ к БД
GRANT CONNECT ON DATABASE research
TO crc_app_rw;

-- достук к схеме
GRANT USAGE ON SCHEMA crc_randomizer
TO crc_app_rw;

-- права на таблицы
GRANT SELECT, INSERT, UPDATE, DELETE
ON TABLE
crc_randomizer.patients,
crc_randomizer.credentials
TO crc_app_rw;

-- права на последовательности
GRANT USAGE, SELECT
ON ALL SEQUENCES IN SCHEMA crc_randomizer
TO crc_app_rw;

-- default privileges для таблиц
ALTER DEFAULT PRIVILEGES
FOR ROLE avnadmin
IN SCHEMA crc_randomizer
GRANT SELECT, INSERT, UPDATE, DELETE
ON TABLES
TO crc_app_rw;

-- default privileges для последовательностей
ALTER DEFAULT PRIVILEGES
FOR ROLE avnadmin
IN SCHEMA crc_randomizer
GRANT USAGE, SELECT
ON SEQUENCES
TO crc_app_rw;

-- Проверка default privileges
SELECT
defaclrole::regrole AS creator_role,
defaclnamespace::regnamespace AS schema_name,
defaclobjtype AS default_type,
defaclacl AS default_acl
FROM pg_default_acl
WHERE defaclnamespace = 'crc_randomizer'::regnamespace;

-- установить search_path
ALTER ROLE crc_shiny_login
IN DATABASE research
SET search_path = pg_catalog, crc_randomizer;

-- проверка атрибутов пользователя
SELECT
rolname,
rolcanlogin,
rolsuper,
rolcreatedb,
rolcreaterole,
rolreplication,
rolbypassrls,
rolinherit,
rolconnlimit
FROM pg_roles
WHERE rolname IN (
    'crc_app_rw',
    'crc_shiny_login'
);

-- проверка прав на схему
SELECT
has_schema_privilege(
    'crc_shiny_login',
    'crc_randomizer',
    'USAGE'
) AS has_usage,
has_schema_privilege(
    'crc_shiny_login',
    'crc_randomizer',
    'CREATE'
) AS has_create;

-- проверка прав на таблицы
SELECT
    table_name,
    has_table_privilege(
        'crc_shiny_login',
        'crc_randomizer.' || table_name,
        'SELECT'
    ) AS can_select,
    has_table_privilege(
        'crc_shiny_login',
        'crc_randomizer.' || table_name,
        'INSERT'
    ) AS can_insert,
    has_table_privilege(
        'crc_shiny_login',
        'crc_randomizer.' || table_name,
        'UPDATE'
    ) AS can_update,
    has_table_privilege(
        'crc_shiny_login',
        'crc_randomizer.' || table_name,
        'DELETE'
    ) AS can_delete,
    has_table_privilege(
        'crc_shiny_login',
        'crc_randomizer.' || table_name,
        'TRUNCATE'
    ) AS can_truncate
FROM information_schema.tables
WHERE table_schema = 'crc_randomizer'
  AND table_name IN ('patients', 'credentials');

-- проверка владельца таблиц
SELECT
    schemaname,
    tablename,
    tableowner
FROM pg_tables
WHERE schemaname = 'crc_randomizer';

-- залогиниться через psql и проверить
SELECT
    current_user,
    session_user,
    current_database();

SELECT *
FROM crc_randomizer.patients
LIMIT 5;

SELECT *
FROM crc_randomizer.credentials
LIMIT 5;

-- проверить, что нет прав создавать таблицы
CREATE TABLE crc_randomizer.test_table (
    id INTEGER
);

-- убрать права для PUBLIC
-- для схемы
REVOKE CREATE ON SCHEMA crc_randomizer
FROM PUBLIC;

-- для таблицы
REVOKE ALL PRIVILEGES
ON ALL TABLES IN SCHEMA crc_randomizer
FROM PUBLIC;

-- для последовательностей
REVOKE ALL PRIVILEGES
ON ALL SEQUENCES IN SCHEMA crc_randomizer
FROM PUBLIC;
