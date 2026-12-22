create warehouse ACME_WH

USE ROLE ACCOUNTADMIN;

USE ROLE ACCOUNTADMIN;
CREATE DATABASE IF NOT EXISTS UTIL_DB;
USE DATABASE UTIL_DB;
USE SCHEMA PUBLIC;


USE ROLE ACCOUNTADMIN;
SHOW FUNCTIONS LIKE '%GRADER%' IN ACCOUNT;


create or replace api integration dora_api_integration
api_provider = aws_api_gateway
api_aws_role_arn = 'arn:aws:iam::321463406630:role/snowflakeLearnerAssumedRole'
enabled = true
api_allowed_prefixes = ('https://awy6hshxy4.execute-api.us-west-2.amazonaws.com/dev/edu_dora');


create or replace external function util_db.public.grader(
      step varchar
    , passed boolean
    , actual integer
    , expected integer
    , description varchar)
returns variant
api_integration = dora_api_integration 
context_headers = (current_timestamp, current_account, current_statement, current_account_name) 
as 'https://awy6hshxy4.execute-api.us-west-2.amazonaws.com/dev/edu_dora/grader'
; 


USE ROLE ACCOUNTADMIN;

SELECT database_name, type, deleted
FROM snowflake.account_usage.databases
WHERE (database_name IN ('WEATHERSOURCE', 'INTERNATIONAL_CURRENCIES')
       AND type = 'IMPORTED DATABASE'
       AND deleted IS NULL)
   OR (database_name = 'MARKETING'
       AND type = 'STANDARD'
       AND deleted IS NULL);
-- set your worksheet drop lists to the location of your GRADER function
--DO NOT EDIT ANYTHING BELOW THIS LINE

USE ROLE SYSADMIN;
CREATE DATABASE IF NOT EXISTS MARKETING;

USE ROLE ACCOUNTADMIN;
USE DATABASE UTIL_DB;
USE SCHEMA PUBLIC;

SELECT grader(step, (actual = expected), actual, expected, description) AS graded_results
FROM (
    SELECT 'CMCW10' AS step,
           (SELECT COUNT(*)
            FROM snowflake.account_usage.databases
            WHERE (database_name IN ('WEATHERSOURCE', 'INTERNATIONAL_CURRENCIES')
                   AND type = 'IMPORTED DATABASE'
                   AND deleted IS NULL)
               OR (database_name = 'MARKETING'
                   AND type = 'STANDARD'
                   AND deleted IS NULL)
           ) AS actual,
           3 AS expected,
           'ACME Account Set up nicely' AS description
);
--THIS DORA CHECK MUST BE RUN IN THE ACME ACCOUNT!!!!!
select grader(step, (actual = expected), actual, expected, description) as graded_results from (
 SELECT 'CMCW10' as step
 ,( select count(*)
    from snowflake.account_usage.databases
    where (database_name in ('WEATHERSOURCE','INTERNATIONAL_CURRENCIES')
           and type = 'IMPORTED DATABASE'
           and deleted is null)
    or (database_name = 'MARKETING'
          and type = 'STANDARD'
          and deleted is null)
   ) as actual
 , 3 as expected
 ,'ACME Account Set up nicely' as description
); 

USE ROLE ACCOUNTADMIN;

-- 1) Live list (no delay)
SHOW DATABASES;

-- 2) ACCOUNT_USAGE view (can have latency up to ~45-120 min)
SELECT database_name, type, deleted, created
FROM snowflake.account_usage.databases
WHERE database_name IN ('WEATHERSOURCE', 'INTERNATIONAL_CURRENCIES', 'MARKETING')
ORDER BY database_name;

USE ROLE SYSADMIN;
CREATE DATABASE IF NOT EXISTS MARKETING;
CREATE SCHEMA IF NOT EXISTS MARKETING.MAILERS;

-- set your worksheet drop lists to the location of your GRADER function
--DO NOT EDIT ANYTHING BELOW THIS LINE

--THIS DORA CHECK MUST BE RUN IN THE ACME ACCOUNT!!!!!
select grader(step, (actual = expected), actual, expected, description) as graded_results from (
 SELECT 'CMCW10' as step
 ,( select count(*)
    from snowflake.account_usage.databases
    where (database_name in ('WEATHERSOURCE','INTERNATIONAL_CURRENCIES')
           and type = 'IMPORTED DATABASE'
           and deleted is null)
    or (database_name = 'MARKETING'
          and type = 'STANDARD'
          and deleted is null)
   ) as actual
 , 3 as expected
 ,'ACME Account Set up nicely' as description
); 

USE ROLE ACCOUNTADMIN;
SHOW DATABASES;

USE ROLE SYSADMIN;
CREATE DATABASE IF NOT EXISTS MARKETING;
CREATE SCHEMA IF NOT EXISTS MARKETING.MAILERS;


USE ROLE ACCOUNTADMIN;
SELECT database_name, type, deleted, created
FROM snowflake.account_usage.databases
WHERE database_name IN ('WEATHERSOURCE', 'INTERNATIONAL_CURRENCIES', 'MARKETING')
ORDER BY database_name;

USE ROLE SYSADMIN;
CREATE DATABASE IF NOT EXISTS MARKETING;
CREATE SCHEMA IF NOT EXISTS MARKETING.MAILERS;

USE ROLE ACCOUNTADMIN;
SHOW DATABASES;

USE ROLE ACCOUNTADMIN;
SELECT database_name, type, deleted, created
FROM snowflake.account_usage.databases
WHERE database_name IN ('WEATHERSOURCE', 'INTERNATIONAL_CURRENCIES', 'MARKETING')
ORDER BY database_name;

-- set your worksheet drop lists to the location of your GRADER function
--DO NOT EDIT ANYTHING BELOW THIS LINE

--THIS DORA CHECK MUST BE RUN IN THE ACME ACCOUNT!!!!!
select grader(step, (actual = expected), actual, expected, description) as graded_results from (
 SELECT 'CMCW10' as step
 ,( select count(*)
    from snowflake.account_usage.databases
    where (database_name in ('WEATHERSOURCE','INTERNATIONAL_CURRENCIES')
           and type = 'IMPORTED DATABASE'
           and deleted is null)
    or (database_name = 'MARKETING'
          and type = 'STANDARD'
          and deleted is null)
   ) as actual
 , 3 as expected
 ,'ACME Account Set up nicely' as description
); 

SELECT CURRENT_ACCOUNT();

USE ROLE SYSADMIN;
SHOW TABLES IN SCHEMA MARKETING.MAILERS;


USE ROLE SYSADMIN;
USE DATABASE MARKETING;
USE SCHEMA MAILERS;

CREATE OR REPLACE TABLE MARKETING.MAILERS.DENVER_ZIPS (
    ZIP_CODE VARCHAR(10),
    CITY VARCHAR(50),
    STATE VARCHAR(20)
);

INSERT INTO MARKETING.MAILERS.DENVER_ZIPS (ZIP_CODE, CITY, STATE)
VALUES
    ('80202', 'Denver', 'CO'),
    ('80203', 'Denver', 'CO'),
    ('80204', 'Denver', 'CO'),
    ('80205', 'Denver', 'CO'),
    ('80206', 'Denver', 'CO'),
    ('80207', 'Denver', 'CO'),
    ('80209', 'Denver', 'CO'),
    ('80210', 'Denver', 'CO'),
    ('80211', 'Denver', 'CO');

GRANT SELECT ON TABLE MARKETING.MAILERS.DENVER_ZIPS TO ROLE ACCOUNTADMIN;

SELECT COUNT(*) AS row_count FROM MARKETING.MAILERS.DENVER_ZIPS;


SELECT grader(step, (actual = expected), actual, expected, description) AS graded_results
FROM (
    SELECT
        'CMCW11' AS step,
        (SELECT COUNT(*) FROM MARKETING.MAILERS.DENVER_ZIPS) AS actual,
        9 AS expected,
        'Denver Zips' AS description
);


USE ROLE ACCOUNTADMIN;

GRANT USAGE ON DATABASE UTIL_DB TO ROLE SYSADMIN;
GRANT USAGE, CREATE FILE FORMAT ON SCHEMA UTIL_DB.PUBLIC TO ROLE SYSADMIN;

USE ROLE SYSADMIN;

CREATE OR REPLACE FILE FORMAT util_db.public.csv_comma_lf_header
    TYPE = 'CSV'
    FIELD_DELIMITER = ','
    RECORD_DELIMITER = '\n'
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    TRIM_SPACE = TRUE;


    USE ROLE SYSADMIN;

-- 1. File format ke baghair preview
SELECT $1, $2, $3
FROM @stock.unsold.aws_s3_bucket/Lotties_LotStock_Data.csv;

-- 2. File format ke sath preview
SELECT $1 AS VIN
     , $2 AS Exterior
     , $3 AS Interior
FROM @stock.unsold.aws_s3_bucket/Lotties_LotStock_Data.csv
(FILE_FORMAT => util_db.public.csv_comma_lf_header);


USE ROLE SYSADMIN;

CREATE OR REPLACE FILE FORMAT util_db.public.CSV_COL_COUNT_DIFF
    TYPE = 'CSV'
    FIELD_DELIMITER = ','
    RECORD_DELIMITER = '\n'
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    TRIM_SPACE = TRUE
    ERROR_ON_COLUMN_COUNT_MISMATCH = FALSE
    PARSE_HEADER = TRUE;

COPY INTO stock.unsold.lotstock
FROM @stock.unsold.aws_s3_bucket/Lotties_LotStock_Data.csv
FILE_FORMAT = (FORMAT_NAME = util_db.public.csv_col_count_diff)
MATCH_BY_COLUMN_NAME = 'CASE_INSENSITIVE';

SELECT *
FROM stock.unsold.lotstock
LIMIT 20;


USE ROLE SYSADMIN;

SELECT COUNT(*) AS total_rows,
       COUNT(vin) AS vin_cnt,
       COUNT(exterior) AS exterior_cnt,
       COUNT(interior) AS interior_cnt
FROM stock.unsold.lotstock;

USE ROLE SYSADMIN;

-- Sample VINs from LOTSTOCK
SELECT vin, exterior, interior
FROM stock.unsold.lotstock
LIMIT 5;

-- Check if shared DB exists
SHOW DATABASES LIKE 'ADU_VIN';


SET my_vin = '5J8YD4H86LL013641';

UPDATE stock.unsold.lotstock t
SET manuf_name   = s.manuf_name
  , vehicle_type = s.vehicle_type
  , make_name    = s.make_name
  , plant_name   = s.plant_name
  , model_year   = s.model_year
  , desc1        = s.desc1
  , desc2        = s.desc2
  , desc3        = s.desc3
  , desc4        = s.desc4
  , desc5        = s.desc5
  , engine       = s.engine
  , drive_type   = s.drive_type
  , transmission = s.transmission
  , mpg          = s.mpg
FROM (
    SELECT ls.vin
         , pf.manuf_name, pf.vehicle_type, pf.make_name, pf.plant_name, pf.model_year
         , pf.desc1, pf.desc2, pf.desc3, pf.desc4, pf.desc5
         , pf.engine, pf.drive_type, pf.transmission, pf.mpg
    FROM stock.unsold.lotstock ls
    JOIN TABLE(ADU_VIN.DECODE.PARSE_AND_ENHANCE_VIN($my_vin)) pf
      ON pf.vin = ls.vin
) s
WHERE t.vin = s.vin;


USE ROLE ACCOUNTADMIN;

-- Dekho kya ORGANIZATION_USAGE schema is account mein exist karta hai
SHOW SCHEMAS IN DATABASE SNOWFLAKE;

-- Dekho ACME aur ADU accounts ki latest visibility
SELECT account_name, region, created_on, deleted_on
FROM SNOWFLAKE.ORGANIZATION_USAGE.ACCOUNTS
WHERE deleted_on IS NULL
ORDER BY created_on DESC;


USE ROLE ORGADMIN;
SELECT CURRENT_USER(), CURRENT_ROLE(), CURRENT_ACCOUNT();