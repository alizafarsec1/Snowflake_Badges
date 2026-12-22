USE ROLE ORGADMIN;

-- Pehle exact account name/locator verify kar lo
SHOW ACCOUNTS LIKE '%AUTO_DATA%';

-- Phir us account ke liye ORGADMIN enable karo
SELECT SYSTEM$ENABLE_ORGADMIN_FOR_ACCOUNT('<AUTO_DATA_UNLIMITED_ACCOUNT_NAME>');

USE ROLE ACCOUNTADMIN;

-- 1 credit/day resource monitor
CREATE OR REPLACE RESOURCE MONITOR ADU_DAILY_1
    WITH CREDIT_QUOTA = 1
    FREQUENCY = DAILY
    START_TIMESTAMP = IMMEDIATELY
    TRIGGERS ON 100 PERCENT DO SUSPEND;

ALTER ACCOUNT SET RESOURCE_MONITOR = ADU_DAILY_1;

-- XS Warehouse owned by SYSADMIN
CREATE OR REPLACE WAREHOUSE ADU_WH
    WAREHOUSE_SIZE = 'X-SMALL'
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE;

GRANT OWNERSHIP ON WAREHOUSE ADU_WH TO ROLE SYSADMIN COPY CURRENT GRANTS;

-- Database & Schema owned by SYSADMIN
USE ROLE SYSADMIN;
USE WAREHOUSE ADU_WH;

CREATE OR REPLACE DATABASE VIN;
DROP SCHEMA IF EXISTS VIN.PUBLIC;
CREATE OR REPLACE SCHEMA VIN.DECODE;

-- Decode tables
CREATE OR REPLACE TABLE vin.decode.wmi_to_manuf (
     wmi           varchar(6)
    ,manuf_id      number(6)
    ,manuf_name    varchar(50)
    ,country       varchar(50)
    ,vehicle_type  varchar(50)
);

CREATE OR REPLACE TABLE vin.decode.manuf_to_make (
     manuf_id   number(6)
    ,make_name  varchar(50)
    ,make_id    number(5)
);

CREATE OR REPLACE TABLE vin.decode.model_year (
     model_year_code  varchar(1)
    ,model_year_name  varchar(4)
);

CREATE OR REPLACE TABLE vin.decode.manuf_plants (
     make_id     number(5)
    ,plant_code  varchar(1)
    ,plant_name  varchar(75)
);

CREATE OR REPLACE TABLE vin.decode.make_model_vds (
     make_id       number(3)
    ,model_id      number(6)
    ,model_name    varchar(50)
    ,vds           varchar(5)
    ,desc1         varchar(25)
    ,desc2         varchar(25)
    ,desc3         varchar(50)
    ,desc4         varchar(25)
    ,desc5         varchar(25)
    ,body_style    varchar(25)
    ,engine        varchar(100)
    ,drive_type    varchar(50)
    ,transmission  varchar(50)
    ,mpg           varchar(25)
);

-- Verification
SHOW SCHEMAS IN DATABASE VIN;
SHOW TABLES IN SCHEMA VIN.DECODE;


========

USE ROLE SYSADMIN;
USE WAREHOUSE ADU_WH;
USE DATABASE VIN;
USE SCHEMA DECODE;

CREATE OR REPLACE FILE FORMAT vin.decode.comma_sep_oneheadrow
    TYPE = 'CSV'
    FIELD_DELIMITER = ','
    RECORD_DELIMITER = '\n'
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    TRIM_SPACE = TRUE;

CREATE OR REPLACE STAGE vin.decode.aws_s3_bucket
    URL = 's3://uni-cmcw/';

LIST @vin.decode.aws_s3_bucket;


USE ROLE SYSADMIN;
USE WAREHOUSE ADU_WH;
USE DATABASE VIN;
USE SCHEMA DECODE;

COPY INTO vin.decode.make_model_vds
FROM @vin.decode.aws_s3_bucket
FILES = ('Maxs_MMVDS_Data.csv')
FILE_FORMAT = (FORMAT_NAME = vin.decode.comma_sep_oneheadrow);

SELECT 'wmi_to_manuf' AS tbl, COUNT(*) AS rows_cnt FROM vin.decode.wmi_to_manuf
UNION ALL SELECT 'manuf_to_make', COUNT(*) FROM vin.decode.manuf_to_make
UNION ALL SELECT 'model_year', COUNT(*) FROM vin.decode.model_year
UNION ALL SELECT 'manuf_plants', COUNT(*) FROM vin.decode.manuf_plants
UNION ALL SELECT 'make_model_vds', COUNT(*) FROM vin.decode.make_model_vds;


USE ROLE SYSADMIN;
USE WAREHOUSE ADU_WH;
USE DATABASE VIN;
USE SCHEMA DECODE;

SET sample_vin = 'SAJAJ4FX8LCP55916';

SELECT $sample_vin;

SELECT $sample_vin AS VIN
     , LEFT($sample_vin, 3) AS WMI
     , SUBSTR($sample_vin, 4, 5) AS VDS
     , SUBSTR($sample_vin, 10, 1) AS model_year_code
     , SUBSTR($sample_vin, 11, 1) AS plant_code;

SELECT VIN
     , manuf_name
     , vehicle_type
     , make_name
     , plant_name
     , model_year_name AS model_year
     , model_name
     , desc1
     , desc2
     , desc3
     , desc4
     , desc5
     , engine
     , drive_type
     , transmission
     , mpg
FROM (
    SELECT $sample_vin AS VIN
         , LEFT($sample_vin, 3) AS WMI
         , SUBSTR($sample_vin, 4, 5) AS VDS
         , SUBSTR($sample_vin, 10, 1) AS model_year_code
         , SUBSTR($sample_vin, 11, 1) AS plant_code
) vin
JOIN vin.decode.wmi_to_manuf w
    ON vin.wmi = w.wmi
JOIN vin.decode.manuf_to_make m
    ON w.manuf_id = m.manuf_id
JOIN vin.decode.manuf_plants p
    ON vin.plant_code = p.plant_code
   AND m.make_id = p.make_id
JOIN vin.decode.model_year y
    ON vin.model_year_code = y.model_year_code
JOIN vin.decode.make_model_vds vds
    ON vds.vds = vin.vds
   AND vds.make_id = m.make_id;


   USE ROLE SYSADMIN;
USE WAREHOUSE ADU_WH;
USE DATABASE VIN;
USE SCHEMA DECODE;

CREATE OR REPLACE SECURE FUNCTION vin.decode.parse_and_enhance_vin(this_vin varchar(25))
RETURNS TABLE (
    VIN varchar(25)
    , manuf_name varchar(50)
    , vehicle_type varchar(50)
    , make_name varchar(50)
    , plant_name varchar(75)
    , model_year varchar(4)
    , model_name varchar(50)
    , desc1 varchar(25)
    , desc2 varchar(25)
    , desc3 varchar(50)
    , desc4 varchar(25)
    , desc5 varchar(25)
    , engine varchar(100)
    , drive_type varchar(50)
    , transmission varchar(50)
    , mpg varchar(25)
)
AS $$
    SELECT VIN
         , manuf_name
         , vehicle_type
         , make_name
         , plant_name
         , model_year_name AS model_year
         , model_name
         , desc1
         , desc2
         , desc3
         , desc4
         , desc5
         , engine
         , drive_type
         , transmission
         , mpg
    FROM (
        SELECT this_vin AS VIN
             , LEFT(this_vin, 3) AS WMI
             , SUBSTR(this_vin, 4, 5) AS VDS
             , SUBSTR(this_vin, 10, 1) AS model_year_code
             , SUBSTR(this_vin, 11, 1) AS plant_code
    ) vin
    JOIN vin.decode.wmi_to_manuf w
        ON vin.wmi = w.wmi
    JOIN vin.decode.manuf_to_make m
        ON w.manuf_id = m.manuf_id
    JOIN vin.decode.manuf_plants p
        ON vin.plant_code = p.plant_code
       AND m.make_id = p.make_id
    JOIN vin.decode.model_year y
        ON vin.model_year_code = y.model_year_code
    JOIN vin.decode.make_model_vds vds
        ON vds.vds = vin.vds
       AND vds.make_id = m.make_id
$$;


SELECT *
FROM TABLE(vin.decode.parse_and_enhance_vin('SAJAJ4FX8LCP55916'));





USE ROLE SYSADMIN;
USE WAREHOUSE ADU_WH;
USE DATABASE VIN;
USE SCHEMA DECODE;

SELECT *
FROM TABLE(vin.decode.PARSE_AND_ENHANCE_VIN('SAJAJ4FX8LCP55916'));

SELECT *
FROM TABLE(vin.decode.PARSE_AND_ENHANCE_VIN('19UUB2F34LA001631'));

SELECT *
FROM TABLE(vin.decode.PARSE_AND_ENHANCE_VIN('5UXCR6C0XL9C77256'));


USE ROLE SYSADMIN;
USE WAREHOUSE ADU_WH;
USE DATABASE VIN;
USE SCHEMA DECODE;

SELECT * FROM TABLE(vin.decode.PARSE_AND_ENHANCE_VIN('19UUB2F34LA001631'));

-- Fallback: sirf WMI (19U) se manufacturer/make check
SELECT w.wmi, w.manuf_name, m.make_name
FROM vin.decode.wmi_to_manuf w
LEFT JOIN vin.decode.manuf_to_make m
  ON w.manuf_id = m.manuf_id
WHERE w.wmi = LEFT('19UUB2F34LA001631', 3);


USE ROLE ACCOUNTADMIN;
SELECT SYSTEM$ENABLE_GLOBAL_DATA_SHARING_FOR_ACCOUNT('AUTO_DATA_UNLIMITED');


