create schema if not exists crc_randomizer;

CREATE TABLE if not exists crc_randomizer.patients (
  id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name varchar(120) NOT NULL,
  sex smallint NOT NULL,
  date_birth date,
  center smallint NOT NULL,
  treatment smallint NOT NULL,
  mts_localization smallint NOT NULL,
  fong smallint NOT NULL,
  mts_interval smallint NOT NULL,
  node_status smallint NOT NULL,
  mts_num smallint NOT NULL,
  mts_size smallint NOT NULL,
  cea_preop smallint NOT NULL,
  mutation smallint NOT NULL,
  act_after_oper smallint NOT NULL,
  datetime_randomization timestamptz DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE if NOT EXISTS crc_randomizer.credentials (
    id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    login varchar(30) NOT NULL UNIQUE,
    password varchar(255) NOT NULL,
    role varchar(30) NOT NULL DEFAULT 'user',
    center SMALLINT NOT NULL
);
