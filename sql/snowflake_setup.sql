-- Day 6: Snowflake setup for the Florida Contractor License Pipeline

-- 1. Compute: a small warehouse that shuts off after 60 seconds idle
CREATE WAREHOUSE IF NOT EXISTS PIPELINE_WH
  WAREHOUSE_TYPE = 'STANDARD'
  WAREHOUSE_SIZE = 'XSMALL'
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE;

-- 2. Storage: database and Bronze schema
CREATE DATABASE IF NOT EXISTS BROWARD;
CREATE SCHEMA IF NOT EXISTS BROWARD.RAW;
USE SCHEMA BROWARD.RAW;

-- 3. How to read the DBPR files (no header row)
CREATE OR REPLACE FILE FORMAT dbpr_csv
  TYPE = CSV
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  SKIP_HEADER = 0
  NULL_IF = ('');

-- 4. Stage pointing at the raw/ prefix in S3
-- Uses a read-only IAM user (snowflake-stage-reader). Keys are set in Snowflake, never stored here.
-- Note: a role-based storage integration (s3_broward_int) is set up but blocked by the AWS free plan.
CREATE OR REPLACE STAGE raw_stage
  URL = 's3://sam-harris-broward-pipeline372/raw/'
  CREDENTIALS = (AWS_KEY_ID = '<set in Snowflake>' AWS_SECRET_KEY = '<set in Snowflake>')
  FILE_FORMAT = dbpr_csv;

LIST @raw_stage;

-- 5. Bronze table: all 22 columns as text, loaded exactly as they arrive
CREATE OR REPLACE TABLE BROWARD.RAW.CONSTRUCTION_LICENSES (
  board_number VARCHAR, occupation_code VARCHAR,
  licensee_name VARCHAR, dba_name VARCHAR,
  class_code VARCHAR, address_1 VARCHAR, address_2 VARCHAR,
  address_3 VARCHAR, city VARCHAR, state VARCHAR, zip VARCHAR,
  county_code VARCHAR, license_number VARCHAR, primary_status VARCHAR,
  secondary_status VARCHAR, original_licensure_date VARCHAR,
  effective_date VARCHAR, expiration_date VARCHAR, Blank VARCHAR,
  renewal_period VARCHAR, alternate_lic VARCHAR, extra VARCHAR
);

-- 6. Load and check (Dec 22 file: 266,086 rows)
COPY INTO BROWARD.RAW.CONSTRUCTION_LICENSES
FROM @raw_stage/2026-12-22/construction.csv;

SELECT COUNT(*) FROM BROWARD.RAW.CONSTRUCTION_LICENSES;

USE ROLE ACCOUNTADMIN;

-- Let dbt reload this one RAW table each week
GRANT INSERT, TRUNCATE ON TABLE BROWARD.RAW.CONSTRUCTION_LICENSES TO ROLE DBT_ROLE;

-- Let dbt read the S3 stage and the CSV format COPY INTO uses
GRANT USAGE ON STAGE BROWARD.RAW.RAW_STAGE TO ROLE DBT_ROLE;
GRANT USAGE ON FILE FORMAT BROWARD.RAW.DBPR_CSV TO ROLE DBT_ROLE;

USE ROLE ACCOUNTADMIN;
CREATE SCHEMA IF NOT EXISTS BROWARD.GOLD;

-- dbt builds Gold tables here
GRANT USAGE, CREATE TABLE, CREATE VIEW ON SCHEMA BROWARD.GOLD TO ROLE DBT_ROLE;

-- Power BI reads them
GRANT USAGE ON SCHEMA BROWARD.GOLD TO ROLE REPORTER_ROLE;
GRANT SELECT ON FUTURE TABLES IN SCHEMA BROWARD.GOLD TO ROLE REPORTER_ROLE;
GRANT SELECT ON FUTURE VIEWS IN SCHEMA BROWARD.GOLD TO ROLE REPORTER_ROLE;

USE ROLE ACCOUNTADMIN;

CREATE OR REPLACE RESOURCE MONITOR BROWARD_MONTHLY
  WITH CREDIT_QUOTA = 5
  FREQUENCY = MONTHLY
  START_TIMESTAMP = IMMEDIATELY
  TRIGGERS
    ON 75 PERCENT DO NOTIFY
    ON 100 PERCENT DO SUSPEND
    ON 110 PERCENT DO SUSPEND_IMMEDIATE;

ALTER WAREHOUSE PIPELINE_WH SET RESOURCE_MONITOR = BROWARD_MONTHLY;
ALTER WAREHOUSE COMPUTE_WH SET RESOURCE_MONITOR = BROWARD_MONTHLY;