-- Schema en Volume creeeren zodat de tabellen aangemaakt kunnen worden in Databricks

CREATE SCHEMA IF NOT EXISTS workspace.personeel;
CREATE VOLUME IF NOT EXISTS workspace.personeel.bronbestanden;

-- tabellen inladen

CREATE OR REPLACE TABLE workspace.personeel.raw_medewerkers AS
SELECT *
FROM read_files(
  '/Volumes/workspace/personeel/bronbestanden/medewerkers.csv',
  format => 'csv',
  header => true,
  inferColumnTypes => false
);

SELECT *
FROM raw_medewerkers;

CREATE OR REPLACE TABLE workspace.personeel.raw_afdelingen AS
SELECT *
FROM read_files(
  '/Volumes/workspace/personeel/bronbestanden/afdelingen.csv',
  format => 'csv',
  header => true,
  inferColumnTypes => false
);

select *
FROM raw_afdelingen;

CREATE OR REPLACE TABLE workspace.personeel.raw_functies AS
SELECT *
FROM read_files(
  '/Volumes/workspace/personeel/bronbestanden/functies.csv',
  format => 'csv',
  header => true,
  inferColumnTypes => false
);

select *
FROM raw_functies;

CREATE OR REPLACE TABLE workspace.personeel.raw_locaties AS
SELECT *
FROM read_files(
  '/Volumes/workspace/personeel/bronbestanden/locaties.csv',
  format => 'csv',
  header => true,
  inferColumnTypes => false
);

SELECT *
FROM raw_locaties;

CREATE OR REPLACE TABLE workspace.personeel.raw_medewerker_project AS
SELECT *
FROM read_files(
  '/Volumes/workspace/personeel/bronbestanden/medewerker_project.csv',
  format => 'csv',
  header => true,
  inferColumnTypes => false
);

SELECT *
FROM raw_medewerker_project;

CREATE OR REPLACE TABLE workspace.personeel.raw_projecten AS
SELECT *
FROM read_files(
  '/Volumes/workspace/personeel/bronbestanden/projecten.csv',
  format => 'csv',
  header => true,
  inferColumnTypes => false
);

SELECT *
FROM raw_projecten;

CREATE OR REPLACE TABLE workspace.personeel.raw_verlof AS
SELECT *
FROM read_files(
  '/Volumes/workspace/personeel/bronbestanden/verlof.csv',
  format => 'csv',
  header => true,
  inferColumnTypes => false
);

SELECT *
FROM raw_verlof;
