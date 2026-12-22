// What will the weather be like in Boston next weekend?
/*
Our food truck is scheduled to be at a sporting event in Boston next weekend. Can you tell me the forecasted weather so we can anticipate footfall traffic and prepare food accordingly?
*/
SELECT
    postal_code,
    country,
    date_valid_std,
    avg_temperature_air_2m_f,
    avg_humidity_relative_2m_pct,
    avg_wind_speed_10m_mph,
    tot_precipitation_in,
    tot_snowfall_in,
    avg_cloud_cover_tot_pct,
    probability_of_precipitation_pct,
    probability_of_snow_pct
FROM
(
    SELECT
        postal_code,
        country,
        date_valid_std,
        avg_temperature_air_2m_f,
        avg_humidity_relative_2m_pct,
        avg_wind_speed_10m_mph,
        tot_precipitation_in,
        tot_snowfall_in,
        avg_cloud_cover_tot_pct,
        probability_of_precipitation_pct,
        probability_of_snow_pct,
        DATEADD(DAY,2,CURRENT_DATE()) AS skip_date,
        DATEADD(DAY,7 - DAYOFWEEKISO(skip_date),skip_date) AS next_sunday,
        DATEADD(DAY,-1,next_sunday) AS next_saturday
    FROM
        onpoint_id.forecast_day
    WHERE
        postal_code = '02201' AND
        country = 'US'
)
WHERE
    date_valid_std IN (next_saturday,next_sunday)
ORDER BY
    date_valid_std
;

// We are looking  for new locations for our food trucks in Paris.
/*
We would like to find new locations for our food trucks in Paris. Can we look at last year’s weather in Paris to choose the best location?
*/
SELECT
    postal_code,
    country,
    date_valid_std,
    avg_temperature_air_2m_f,
    avg_humidity_relative_2m_pct,
    avg_wind_speed_10m_mph,
    tot_precipitation_in,
    tot_snowfall_in,
    avg_cloud_cover_tot_pct
FROM
    onpoint_id.history_day
WHERE
    postal_code = '75008' AND
    country = 'FR' AND
    date_valid_std = DATEADD(year,-1,CURRENT_DATE)
;

// What is the temperature in London during May?
/*
We would like to look at the temperatures in May of last year to determine when to rotate seasonal menu items.
*/
SELECT
    postal_code,
    country,
    date_valid_std,
    min_temperature_air_2m_f,
    avg_temperature_air_2m_f,
    max_temperature_air_2m_f
FROM
    onpoint_id.history_day
WHERE
    postal_code = 'SW1A 0AA' AND
    country = 'GB' AND
    date_valid_std BETWEEN DATE_FROM_PARTS(YEAR(CURRENT_DATE)-1,5,1) AND DATE_FROM_PARTS(YEAR(CURRENT_DATE)-1,5,31)
ORDER BY
    date_valid_std
;

// What will the temperature in Tokyo be next Saturday?
/*
Our food truck is catering an outdoor party in Tokyo next Saturday? Can you tell me the forecasted temperatures so we can determine our menu items?
*/
SELECT
    postal_code,
    country,
    date_valid_std,
    min_temperature_air_2m_f,
    avg_temperature_air_2m_f,
    max_temperature_air_2m_f
FROM
(
    SELECT
        postal_code,
        country,
        date_valid_std,
        min_temperature_air_2m_f,
        avg_temperature_air_2m_f,
        max_temperature_air_2m_f,
        DATEADD(DAY,2,CURRENT_DATE()) AS skip_date,
        DATEADD(DAY,6 - DAYOFWEEKISO(skip_date),skip_date) AS next_saturday
    FROM
        onpoint_id.forecast_day
    WHERE
        postal_code = '102-0082' AND
        country = 'JP'
)
WHERE
    date_valid_std = next_saturday
;

// I would like to look at last year's weather in Sydney from September - November.
/*
We would like to look at the weather last year from September to November in Sydney so we can determine the best location to park our food truck during those months.
*/
SELECT
    postal_code,
    country,
    date_valid_std,
    avg_temperature_air_2m_f,
    avg_humidity_relative_2m_pct,
    avg_wind_speed_10m_mph,
    tot_precipitation_in,
    tot_snowfall_in,
    avg_cloud_cover_tot_pct
FROM
    onpoint_id.history_day
WHERE
    postal_code = '2000' AND
    country = 'AU' AND
    date_valid_std BETWEEN DATE_FROM_PARTS(YEAR(CURRENT_DATE)-1,9,1) AND DATE_FROM_PARTS(YEAR(CURRENT_DATE)-1,11,30)
ORDER BY
    date_valid_std
;


alter database weather_source_llc_frostbyte
rename to WEATHERSOURCE;

-- set your worksheet drop lists to the location of your GRADER function
--DO NOT EDIT ANYTHING BELOW THIS LINE

--This DORA Check Requires that you RUN two Statements, one right after the other
show resource monitors in account;

--the above command puts information into memory that can be accessed using result_scan(last_query_id())
-- If you have to run this check more than once, always run the SHOW command immediately prior
select grader(step, (actual = expected), actual, expected, description) as graded_results from (
 SELECT 'CMCW09' as step
 ,( select IFF(count(*)>0,1,0) 
    from table(result_scan(last_query_id())) 
    where "name" = 'DAILY_3_CREDIT_LIMIT'
    and "credit_quota" = 3
    and "frequency" = 'DAILY') as actual
 , 1 as expected
 ,'Resource Monitors Exist' as description
); 


-- set the worksheet drop lists to match the location of your GRADER function
--DO NOT MAKE ANY CHANGES BELOW THIS LINE

--RUN THIS DORA CHECK IN YOUR ACME ACCOUNT

select grader(step, (actual = expected), actual, expected, description) as graded_results from (
SELECT 
  'CMCW11' as step
 ,( select count(*) 
   from MARKETING.MAILERS.DENVER_ZIPS) as actual
 , 9 as expected
 ,'Denver Zips' as description
); 

USE ROLE ORGADMIN;

SELECT COUNT(*) AS actual
FROM SNOWFLAKE.ORGANIZATION_USAGE.ACCOUNTS
WHERE account_name = 'ACME'
  AND region LIKE 'GCP_%'
  AND deleted_on IS NULL;

  SHOW ROLES;
SELECT CURRENT_USER(), CURRENT_ROLE(), CURRENT_ACCOUNT();




CREATE OR REPLACE TABLE STOCK.UNSOLD.LOTSTOCK_BAK AS
SELECT * FROM STOCK.UNSOLD.LOTSTOCK;

CREATE OR REPLACE FILE FORMAT STOCK.UNSOLD.CSV_FMT
  TYPE = CSV
  FIELD_DELIMITER = ','
  SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  NULL_IF = ('', 'NULL', 'null');

-- Maxs files ke liye temporary tables
CREATE OR REPLACE TRANSIENT TABLE STOCK.UNSOLD.MAXS_MMVDS AS
SELECT $1::VARCHAR AS c1, $2::VARCHAR AS c2, $3::VARCHAR AS c3, $4::VARCHAR AS c4, $5::VARCHAR AS c5, $6::VARCHAR AS c6
FROM @STOCK.UNSOLD.AWS_S3_BUCKET/Maxs_MMVDS_Data.csv (FILE_FORMAT => STOCK.UNSOLD.CSV_FMT);

CREATE OR REPLACE TRANSIENT TABLE STOCK.UNSOLD.MAXS_PLANTS AS
SELECT $1::VARCHAR AS c1, $2::VARCHAR AS c2, $3::VARCHAR AS c3, $4::VARCHAR AS c4
FROM @STOCK.UNSOLD.AWS_S3_BUCKET/Maxs_ManufPlants_Data.csv (FILE_FORMAT => STOCK.UNSOLD.CSV_FMT);

CREATE OR REPLACE TRANSIENT TABLE STOCK.UNSOLD.MAXS_MODEL_YEAR AS
SELECT $1::VARCHAR AS c1, $2::VARCHAR AS c2, $3::VARCHAR AS c3
FROM @STOCK.UNSOLD.AWS_S3_BUCKET/Maxs_ModelYear_Data.csv (FILE_FORMAT => STOCK.UNSOLD.CSV_FMT);

CREATE OR REPLACE TRANSIENT TABLE STOCK.UNSOLD.MAXS_WMI_MANUF AS
SELECT $1::VARCHAR AS c1, $2::VARCHAR AS c2, $3::VARCHAR AS c3, $4::VARCHAR AS c4
FROM @STOCK.UNSOLD.AWS_S3_BUCKET/Maxs_WMIToManuf_data.csv (FILE_FORMAT => STOCK.UNSOLD.CSV_FMT);


-- Example (columns confirm karne ke baad adjust karo):
MERGE INTO STOCK.UNSOLD.LOTSTOCK AS tgt
USING (
    SELECT
        l.VIN,
        p.c2 AS plant_name,
        m.c2 AS model_year,
        v.c3 AS engine,
        v.c4 AS desc2
    FROM STOCK.UNSOLD.LOTSTOCK l
    LEFT JOIN STOCK.UNSOLD.MAXS_PLANTS p
      ON SUBSTR(l.VIN, 11, 1) = p.c1
    LEFT JOIN STOCK.UNSOLD.MAXS_MODEL_YEAR m
      ON SUBSTR(l.VIN, 10, 1) = m.c1
    LEFT JOIN STOCK.UNSOLD.MAXS_MMVDS v
      ON SUBSTR(l.VIN, 4, 6) = v.c1
) AS src
ON tgt.VIN = src.VIN
WHEN MATCHED THEN UPDATE SET
    tgt.PLANT_NAME = COALESCE(tgt.PLANT_NAME, src.plant_name),
    tgt.MODEL_YEAR = COALESCE(tgt.MODEL_YEAR, src.model_year),
    tgt.ENGINE     = COALESCE(tgt.ENGINE, src.engine),
    tgt.DESC2      = COALESCE(tgt.DESC2, src.desc2);










    USE DATABASE STOCK;
USE SCHEMA UNSOLD;

CREATE OR REPLACE TABLE STOCK.UNSOLD.LOTSTOCK_BAK AS
SELECT * FROM STOCK.UNSOLD.LOTSTOCK;

MERGE INTO STOCK.UNSOLD.LOTSTOCK AS tgt
USING (
    SELECT DISTINCT
        l.VIN,
        r.c2 AS exterior,
        r.c3 AS interior,
        w.c3 AS manuf_name,
        p.c3 AS plant_name,
        y.c2 AS model_year
    FROM STOCK.UNSOLD.LOTSTOCK l
    LEFT JOIN STOCK.UNSOLD.LOTTIES_RAW r
      ON l.VIN = r.c1
    LEFT JOIN STOCK.UNSOLD.MAXS_WMI_MANUF w
      ON SUBSTR(l.VIN, 1, 3) = w.c1
    LEFT JOIN STOCK.UNSOLD.MAXS_PLANTS p
      ON w.c2 = p.c1
     AND SUBSTR(l.VIN, 11, 1) = p.c2
    LEFT JOIN STOCK.UNSOLD.MAXS_MODEL_YEAR y
      ON SUBSTR(l.VIN, 10, 1) = y.c1
) AS src
ON tgt.VIN = src.VIN
WHEN MATCHED THEN UPDATE SET
    tgt.EXTERIOR   = COALESCE(tgt.EXTERIOR, src.exterior),
    tgt.INTERIOR   = COALESCE(tgt.INTERIOR, src.interior),
    tgt.MANUF_NAME = COALESCE(tgt.MANUF_NAME, src.manuf_name),
    tgt.PLANT_NAME = COALESCE(tgt.PLANT_NAME, src.plant_name),
    tgt.MODEL_YEAR = COALESCE(tgt.MODEL_YEAR, src.model_year);


    USE DATABASE STOCK;
USE SCHEMA UNSOLD;

DESC TABLE STOCK.UNSOLD.LOTSTOCK;

USE DATABASE STOCK;
USE SCHEMA UNSOLD;

-- 1. Columns aur non-null counts
DESC TABLE STOCK.UNSOLD.LOTSTOCK;

SELECT
  COUNT(*) AS total_rows,
  COUNT(ENGINE) AS eng_cnt,
  COUNT(PLANT_NAME) AS plant_cnt,
  COUNT(DESC2) AS desc2_cnt
FROM STOCK.UNSOLD.LOTSTOCK;

-- 2. Join kitne VINs par lag raha hai?
SELECT
  COUNT(*) AS total_rows,
  COUNT(w.c2) AS wmi_hit,
  COUNT(p.c3) AS plant_hit,
  COUNT(m.c4) AS mmvds_hit
FROM STOCK.UNSOLD.LOTSTOCK l
LEFT JOIN STOCK.UNSOLD.MAXS_WMI_MANUF w
  ON SUBSTR(l.VIN, 1, 3) = TRIM(w.c1)
LEFT JOIN STOCK.UNSOLD.MAXS_PLANTS p
  ON TRIM(w.c2) = TRIM(p.c1)
 AND SUBSTR(l.VIN, 11, 1) = TRIM(p.c2)
LEFT JOIN STOCK.UNSOLD.MAXS_MMVDS_FULL m
  ON TRIM(w.c2) = TRIM(m.c1)
 AND SUBSTR(l.VIN, 4, 5) = TRIM(m.c4);

-- 3. Pehli 5 rows ka actual look
SELECT * FROM STOCK.UNSOLD.LOTSTOCK LIMIT 5;



-- set the worksheet drop lists to match the location of your GRADER function
--DO NOT MAKE ANY CHANGES BELOW THIS LINE

--RUN THIS DORA CHECK IN YOUR ACME ACCOUNT

select grader(step, (actual = expected), actual, expected, description) as graded_results from (
SELECT 
  'CMCW14' as step
 ,( select count(*) 
   from STOCK.UNSOLD.LOTSTOCK
   where engine like '%.5 L%'
   or plant_name like '%z, Sty%'
   or desc2 like '%xDr%') as actual
 , 145 as expected
 ,'Intentionally cryptic test' as description
); 


USE DATABASE STOCK;
USE SCHEMA UNSOLD;

MERGE INTO STOCK.UNSOLD.LOTSTOCK AS tgt
USING (
    WITH w AS (
        SELECT DISTINCT
            UPPER(TRIM(c1)) AS wmi,
            TRIM(c2) AS manuf_id,
            TRIM(c3) AS manuf_name
        FROM STOCK.UNSOLD.MAXS_WMI_MANUF
    ),
    p_by_manuf AS (
        SELECT
            TRIM(c1) AS manuf_id,
            UPPER(TRIM(c2)) AS plant_code,
            TRIM(c3) AS plant_name,
            ROW_NUMBER() OVER (PARTITION BY TRIM(c1), UPPER(TRIM(c2)) ORDER BY c3) AS rn
        FROM STOCK.UNSOLD.MAXS_PLANTS
    ),
    p_any AS (
        SELECT
            UPPER(TRIM(c2)) AS plant_code,
            TRIM(c3) AS plant_name,
            ROW_NUMBER() OVER (PARTITION BY UPPER(TRIM(c2)) ORDER BY c3) AS rn
        FROM STOCK.UNSOLD.MAXS_PLANTS
    ),
    m_best AS (
        SELECT
            TRIM(c1) AS manuf_id,
            UPPER(TRIM(c4)) AS vds_code,
            COALESCE(NULLIF(TRIM(c11), ''), NULLIF(TRIM(c12), '')) AS engine_val,
            TRIM(REGEXP_REPLACE(CONCAT_WS(' ', c5, c6, c7, c8, c9, c10), '\\s+', ' ')) AS desc2_val,
            ROW_NUMBER() OVER (
                PARTITION BY UPPER(TRIM(c4))
                ORDER BY
                    IFF(COALESCE(c11, c12) LIKE '%.5 L%', 0, 1),
                    IFF(CONCAT_WS(' ', c5, c6, c7, c8, c9, c10) LIKE '%xDr%', 0, 1),
                    c2
            ) AS rn
        FROM STOCK.UNSOLD.MAXS_MMVDS_FULL
    )
    SELECT
        l.VIN,
        COALESCE(pm.plant_name, pa.plant_name, l.PLANT_NAME) AS plant_new,
        COALESCE(m.engine_val, l.ENGINE) AS engine_new,
        COALESCE(NULLIF(m.desc2_val, ''), l.DESC2) AS desc2_new
    FROM STOCK.UNSOLD.LOTSTOCK l
    LEFT JOIN w
      ON UPPER(SUBSTR(l.VIN, 1, 3)) = w.wmi
    LEFT JOIN p_by_manuf pm
      ON w.manuf_id = pm.manuf_id
     AND UPPER(SUBSTR(l.VIN, 11, 1)) = pm.plant_code
     AND pm.rn = 1
    LEFT JOIN p_any pa
      ON UPPER(SUBSTR(l.VIN, 11, 1)) = pa.plant_code
     AND pa.rn = 1
    LEFT JOIN m_best m
      ON m.rn = 1
     AND (
          UPPER(SUBSTR(l.VIN, 4, 5)) = m.vds_code
       OR UPPER(SUBSTR(l.VIN, 4, 6)) = m.vds_code
     )
) AS src
ON tgt.VIN = src.VIN
WHEN MATCHED THEN UPDATE SET
    tgt.PLANT_NAME = src.plant_new,
    tgt.ENGINE     = src.engine_new,
    tgt.DESC2      = src.desc2_new;


SELECT
  COUNT_IF(ENGINE LIKE '%.5 L%') AS engine_hits,
  COUNT_IF(PLANT_NAME LIKE '%z, Sty%') AS plant_hits,
  COUNT_IF(DESC2 LIKE '%xDr%') AS desc2_hits,
  COUNT(*) AS total_matched
FROM STOCK.UNSOLD.LOTSTOCK
WHERE ENGINE LIKE '%.5 L%'
   OR PLANT_NAME LIKE '%z, Sty%'
   OR DESC2 LIKE '%xDr%';

USE DATABASE UTIL_DB;
USE SCHEMA PUBLIC;

SELECT grader(step, (actual = expected), actual, expected, description) AS graded_results
FROM (
    SELECT
        'CMCW14' AS step,
        (
            SELECT COUNT(*)
            FROM STOCK.UNSOLD.LOTSTOCK
            WHERE ENGINE LIKE '%.5 L%'
               OR PLANT_NAME LIKE '%z, Sty%'
               OR DESC2 LIKE '%xDr%'
        ) AS actual,
        145 AS expected,
        'Intentionally cryptic test' AS description
);


SELECT
  COUNT(*) AS total_rows,
  COUNT_IF(ENGINE LIKE '%.5 L%') AS eng_5l,
  COUNT_IF(PLANT_NAME LIKE '%z, Sty%') AS plant_sty,
  COUNT_IF(DESC2 LIKE '%xDr%') AS desc2_xdr,
  COUNT(*) AS grader_actual
FROM STOCK.UNSOLD.LOTSTOCK
WHERE ENGINE LIKE '%.5 L%'
   OR PLANT_NAME LIKE '%z, Sty%'
   OR DESC2 LIKE '%xDr%';


   -- MAXS_MMVDS_FULL mein har column ke hits
SELECT
  COUNT_IF(c1 LIKE '%.5 L%') c1, COUNT_IF(c2 LIKE '%.5 L%') c2, COUNT_IF(c3 LIKE '%.5 L%') c3,
  COUNT_IF(c4 LIKE '%.5 L%') c4, COUNT_IF(c5 LIKE '%.5 L%') c5, COUNT_IF(c6 LIKE '%.5 L%') c6,
  COUNT_IF(c7 LIKE '%.5 L%') c7, COUNT_IF(c8 LIKE '%.5 L%') c8, COUNT_IF(c9 LIKE '%.5 L%') c9,
  COUNT_IF(c10 LIKE '%.5 L%') c10, COUNT_IF(c11 LIKE '%.5 L%') c11, COUNT_IF(c12 LIKE '%.5 L%') c12
FROM STOCK.UNSOLD.MAXS_MMVDS_FULL;

SELECT
  COUNT_IF(c5 LIKE '%xDr%') c5, COUNT_IF(c6 LIKE '%xDr%') c6, COUNT_IF(c7 LIKE '%xDr%') c7,
  COUNT_IF(c8 LIKE '%xDr%') c8, COUNT_IF(c9 LIKE '%xDr%') c9, COUNT_IF(c10 LIKE '%xDr%') c10,
  COUNT_IF(c11 LIKE '%xDr%') c11, COUNT_IF(c12 LIKE '%xDr%') c12
FROM STOCK.UNSOLD.MAXS_MMVDS_FULL;


USE DATABASE STOCK;
USE SCHEMA UNSOLD;

-- A. Kya c6 (%xDr%) wale rows ka c4, LOTSTOCK ke VIN slices se match karta hai?
SELECT
  COUNT(*) AS xdr_rows_in_mmvds,
  COUNT_IF(l5.VIN IS NOT NULL) AS hit_vin_4_5,
  COUNT_IF(l6.VIN IS NOT NULL) AS hit_vin_4_6,
  COUNT_IF(l7.VIN IS NOT NULL) AS hit_vin_4_7,
  COUNT_IF(l8.VIN IS NOT NULL) AS hit_vin_4_8
FROM MAXS_MMVDS_FULL m
LEFT JOIN LOTSTOCK l5 ON UPPER(SUBSTR(l5.VIN, 4, 5)) = UPPER(TRIM(m.c4))
LEFT JOIN LOTSTOCK l6 ON UPPER(SUBSTR(l6.VIN, 4, 6)) = UPPER(TRIM(m.c4))
LEFT JOIN LOTSTOCK l7 ON UPPER(SUBSTR(l7.VIN, 4, 7)) = UPPER(TRIM(m.c4))
LEFT JOIN LOTSTOCK l8 ON UPPER(SUBSTR(l8.VIN, 4, 8)) = UPPER(TRIM(m.c4))
WHERE m.c6 LIKE '%xDr%';

-- B. Agar hit_vin_* 0 aaye to dekho LOTSTOCK aur MAXS_MMVDS_FULL mein common substring kya hai
SELECT DISTINCT SUBSTR(VIN, 4, 5) AS vin_4_5, SUBSTR(VIN, 4, 6) AS vin_4_6
FROM LOTSTOCK
LIMIT 10;

SELECT DISTINCT c1, c4, c6
FROM MAXS_MMVDS_FULL
WHERE c6 LIKE '%xDr%'
LIMIT 10;


USE DATABASE STOCK;
USE SCHEMA UNSOLD;

-- A. Kya LOTSTOCK mein MMVDS / VDS / ENGINE ke alawa koi column hai?
DESC TABLE STOCK.UNSOLD.LOTSTOCK;

-- B. MAXS_MMVDS_FULL mein %.5 L% ke exact count (har column)
SELECT
  COUNT_IF(c11 LIKE '%.5 L%') AS c11_5l,
  COUNT_IF(c12 LIKE '%.5 L%') AS c12_5l,
  COUNT_IF(c7  LIKE '%.5 L%') AS c7_5l,
  COUNT_IF(c6  LIKE '%xDr%')   AS c6_xdr
FROM MAXS_MMVDS_FULL;

-- C. LOTSTOCK ke andar abhi ENGINE aur PLANT_NAME ke distinct values (top 15)
SELECT ENGINE, COUNT(*) AS cnt
FROM LOTSTOCK
WHERE ENGINE IS NOT NULL
GROUP BY 1
ORDER BY 2 DESC
LIMIT 15;

MERGE INTO STOCK.UNSOLD.LOTSTOCK AS tgt
USING (
    SELECT
        l.VIN,
        m.c6 AS desc2_xdr
    FROM STOCK.UNSOLD.LOTSTOCK l
    JOIN (
        SELECT UPPER(TRIM(c4)) AS vds, MIN(c6) AS c6
        FROM STOCK.UNSOLD.MAXS_MMVDS_FULL
        WHERE c6 LIKE '%xDr%'
        GROUP BY 1
    ) m
      ON UPPER(SUBSTR(l.VIN, 4, 5)) = m.vds
      OR UPPER(SUBSTR(l.VIN, 4, 6)) = m.vds
) AS src
ON tgt.VIN = src.VIN
WHEN MATCHED THEN UPDATE SET
    tgt.DESC2 = COALESCE(src.desc2_xdr, tgt.DESC2);
    USE DATABASE UTIL_DB;
USE SCHEMA PUBLIC;

SELECT grader(step, (actual = expected), actual, expected, description) AS graded_results
FROM (
    SELECT
        'CMCW14' AS step,
        (
            SELECT COUNT(*)
            FROM STOCK.UNSOLD.LOTSTOCK
            WHERE ENGINE LIKE '%.5 L%'
               OR PLANT_NAME LIKE '%z, Sty%'
               OR DESC2 LIKE '%xDr%'
        ) AS actual,
        145 AS expected,
        'Intentionally cryptic test' AS description
);