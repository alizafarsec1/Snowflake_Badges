ALter database "THAT_REALLY_COOL_SAMPLE_STUFF"
RENAME TO snowflake_sample_data

DROP DATABASE SNOWFLAKE

--Check the range of values in the Market Segment Column
select distinct c_mktsegment
from snowflake_sample_data.tpch_sf1.customer;

--Find out which Market Segments have the most customers
select c_mktsegment, count(*)
from snowflake_sample_data.tpch_sf1.customer
group by c_mktsegment
order by count(*);



-- Nations Table
select n_nationkey, n_name, n_regionkey
from snowflake_sample_data.tpch_sf1.nation;


-- Regions Table
select r_regionkey, r_name
from snowflake_sample_data.tpch_sf1.region;


-- Join the Tables and Sort
select r_name as region, n_name as nation
from snowflake_sample_data.tpch_sf1.nation
join snowflake_sample_data.tpch_sf1.region
on n_regionkey = r_regionkey
order by r_name, n_name asc;

--Group and Count Rows Per Region
select r_name as region, count(n_name) as num_countries
from snowflake_sample_data.tpch_sf1.nation
join snowflake_sample_data.tpch_sf1.region
on n_regionkey = r_regionkey
group by r_name;

use role sysadmin

create database UTIL_DB

use role accountadmin;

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


grant usage
on function UTIL_DB.PUBLIC.GRADER(VARCHAR, BOOLEAN, NUMBER, NUMBER, VARCHAR)
to role SYSADMIN;


use role SYSADMIN;

create database INTL_DB;

use schema INTL_DB.PUBLIC;




use role SYSADMIN;

create warehouse INTL_WH 
with 
warehouse_size = 'XSMALL' 
warehouse_type = 'STANDARD' 
auto_suspend = 60 --600 seconds/10 mins
auto_resume = TRUE;

use warehouse INTL_WH;




 
create or replace table intl_db.public.INTl_STDS_ORG_3166 
(iso_country_name varchar(100), 
 country_name_official varchar(200), 
 sovreignty varchar(40), 
 alpha_code_2digit varchar(2), 
 alpha_code_3digit varchar(3), 
 numeric_country_code integer,
 iso_subdivision varchar(15), 
 internet_domain_code varchar(10)
);

create or replace file format util_db.public.PIPE_DBLQUOTE_HEADER_CR 
  type = 'CSV' --use CSV for any flat file
  compression = 'AUTO' 
  field_delimiter = '|' --pipe or vertical bar
  record_delimiter = '\r' --carriage return
  skip_header = 1  --1 header row
  field_optionally_enclosed_by = '\042'  --double quotes
  trim_space = FALSE;

USE ROLE SYSADMIN;

CREATE OR REPLACE STAGE util_db.public.aws_s3_bucket
  url = 's3://uni-cmcw';

  
  show stages in account; 

  list @util_db.public.aws_s3_bucket;
  
select $1, $2
from @util_db.public.aws_s3_bucket/ISO_Countries_UTF8_pipe.csv
(file_format => util_db.public.PIPE_DBLQUOTE_HEADER_CR )


copy into intl_db.public.intl_stds_org_3166 
from @util_db.public.aws_s3_bucket
files = ( 'ISO_Countries_UTF8_pipe.csv')
file_format = ( format_name= util_db.public.PIPE_DBLQUOTE_HEADER_CR );


select count(*) as found, '249' as expected 
from INTL_DB.PUBLIC.INTl_STDS_ORG_3166; 


select *
from INTL_DB.PUBLIC.INTl_STDS_ORG_3166


USE ROLE SYSADMIN;

ALTER TABLE intl_db.public.intl_stds_org_3166 
RENAME TO intl_db.public.int_stds_org_3166;
-- set your worksheet drop lists or write and run USE commands
-- YOU WILL NEED TO USE ACCOUNTADMIN ROLE on this test.

--DO NOT EDIT BELOW THIS LINE
select grader(step, (actual = expected), actual, expected, description) as graded_results from( 
 SELECT 'CMCW01' as step
 ,( select count(*) 
   from snowflake.account_usage.databases
   where database_name = 'INTL_DB' 
   and deleted is null) as actual
 , 1 as expected
 ,'Created INTL_DB' as description
 );


 select count(*) as found, '249' as expected 
from intl_db.public.INTl_STDS_ORG_3166; 


select count(*) as OBJECTS_FOUND
from INTL_DB.INFORMATION_SCHEMA.TABLES 
where table_schema='PUBLIC'
and table_name= 'INT_STDS_ORG_3166';


select row_count
from INTL_DB.INFORMATION_SCHEMA.TABLES 
where table_schema='PUBLIC'
and table_name= 'INT_STDS_ORG_3166';



-- set your worksheet drop lists to the location of your GRADER function
-- role can be set to either SYSADMIN or ACCOUNTADMIN for this check

--DO NOT EDIT BELOW THIS LINE
select grader(step, (actual = expected), actual, expected, description) as graded_results from(
SELECT 'CMCW02' as step
 ,( select count(*) 
   from INTL_DB.INFORMATION_SCHEMA.TABLES 
   where table_schema = 'PUBLIC' 
   and table_name = 'INT_STDS_ORG_3166') as actual
 , 1 as expected
 ,'ISO table created' as description
);



-- set your worksheet drop lists to the location of your GRADER function 
-- either role can be used

-- DO NOT EDIT BELOW THIS LINE 
select grader(step, (actual = expected), actual, expected, description) as graded_results from( 
SELECT 'CMCW03' as step 
 ,(select row_count 
   from INTL_DB.INFORMATION_SCHEMA.TABLES  
   where table_name = 'INT_STDS_ORG_3166') as actual 
 , 249 as expected 
 ,'ISO Table Loaded' as description 
); 


select  
     iso_country_name
    ,country_name_official,alpha_code_2digit
    ,r_name as region
from INTL_DB.PUBLIC.INT_STDS_ORG_3166 i
left join SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.NATION n
on upper(i.iso_country_name)= n.n_name
left join SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.REGION r
on n_regionkey = r_regionkey;


create view intl_db.public.NATIONS_SAMPLE_PLUS_ISO 
AS ( select iso_country_name
    ,country_name_official,alpha_code_2digit
    ,r_name as region
from INTL_DB.PUBLIC.INT_STDS_ORG_3166 i
left join SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.NATION n
on upper(i.iso_country_name)= n.n_name
left join SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.REGION r
on n_regionkey = r_regionkey
);


select
*
from intl_db.public.nations_sample_plus_iso


-- SET YOUR DROPLISTS PRIOR TO RUNNING THE CODE BELOW 

--DO NOT EDIT BELOW THIS LINE
select grader(step, (actual = expected), actual, expected, description) as graded_results from(
SELECT 'CMCW04' as step
 ,( select count(*) 
   from INTL_DB.PUBLIC.NATIONS_SAMPLE_PLUS_ISO) as actual
 , 249 as expected
 ,'Nations Sample Plus Iso' as description
);


create table intl_db.public.CURRENCIES (
  currency_ID integer, 
  currency_char_code varchar(3), 
  currency_symbol varchar(4), 
  currency_digital_code varchar(3), 
  currency_digital_name varchar(30)
)
  comment = 'Information about currencies including character codes, symbols, digital codes, etc.';


  create table intl_db.public.COUNTRY_CODE_TO_CURRENCY_CODE (
    country_char_code varchar(3), 
    country_numeric_code integer, 
    country_name varchar(100), 
    currency_name varchar(100), 
    currency_char_code varchar(3), 
    currency_numeric_code integer
  ) 
  comment = 'Mapping table currencies to countries';

create or replace file format util_db.public.csv_comma_lf_header
    type = 'CSV'
    field_delimiter = ','
    record_delimiter = '\n'
    skip_header = 1;

    select $1 
    from @util_db.public.aws_s3_bucket/currencies.csv
    (file_format => util_db.public.csv_comma_lf_header)

    select $1 
    from @util_db.public.aws_s3_bucket/country_code_to_currency_code.csv
    (file_format => util_db.public.csv_comma_lf_header)

    copy into currencies
    from @util_db.public.aws_s3_bucket 
    files = ('currencies.csv')
    file_format = (format_name = util_db.public.csv_comma_lf_header)


     copy into COUNTRY_CODE_TO_CURRENCY_CODE
    from @util_db.public.aws_s3_bucket 
    files = ('country_code_to_currency_code.csv')
    file_format = (format_name = util_db.public.csv_comma_lf_header)



    -- set your worksheet drop lists

--DO NOT EDIT BELOW THIS LINE
select grader(step, (actual = expected), actual, expected, description) as graded_results from(
SELECT 'CMCW05' as step
 ,(select row_count 
  from INTL_DB.INFORMATION_SCHEMA.TABLES 
  where table_schema = 'PUBLIC' 
  and table_name = 'COUNTRY_CODE_TO_CURRENCY_CODE') as actual
 , 265 as expected
 ,'CCTCC Table Loaded' as description
);


-- set your execution context (role, warehouse, database, schema)

--DO NOT EDIT BELOW THIS LINE
select grader(step, (actual = expected), actual, expected, description) as graded_results from(
SELECT 'CMCW06' as step
 ,(select row_count 
  from INTL_DB.INFORMATION_SCHEMA.TABLES 
  where table_schema = 'PUBLIC' 
  and table_name = 'CURRENCIES') as actual
 , 151 as expected
 ,'Currencies table loaded' as description
);

 

USE ROLE SYSADMIN;

CREATE OR REPLACE VIEW INTL_DB.PUBLIC.SIMPLE_CURRENCY AS
SELECT 
    country_char_code AS CTY_CODE,
    currency_char_code AS CUR_CODE
FROM INTL_DB.PUBLIC.COUNTRY_CODE_TO_CURRENCY_CODE;


-- don't forget your droplists

--DO NOT EDIT BELOW THIS LINE
select grader(step, (actual = expected), actual, expected, description) as graded_results from(
 SELECT 'CMCW07' as step 
,( select count(*) 
  from INTL_DB.PUBLIC.SIMPLE_CURRENCY ) as actual
, 265 as expected
,'Simple Currency Looks Good' as description
);

USE ROLE ACCOUNTADMIN;

-- 1. Database aur Schema ki ownership transfer karo
GRANT OWNERSHIP ON DATABASE INTL_DB TO ROLE SYSADMIN COPY CURRENT GRANTS;
GRANT OWNERSHIP ON SCHEMA INTL_DB.PUBLIC TO ROLE SYSADMIN COPY CURRENT GRANTS;

-- 2. Saari Tables ki ownership SYSADMIN ko do
GRANT OWNERSHIP ON ALL TABLES IN SCHEMA INTL_DB.PUBLIC TO ROLE SYSADMIN COPY CURRENT GRANTS;

-- 3. Saare Views ki ownership SYSADMIN ko do
GRANT OWNERSHIP ON ALL VIEWS IN SCHEMA INTL_DB.PUBLIC TO ROLE SYSADMIN COPY CURRENT GRANTS;


SHOW TABLES IN SCHEMA INTL_DB.PUBLIC;
SHOW VIEWS IN SCHEMA INTL_DB.PUBLIC;


USE ROLE ACCOUNTADMIN;

USE ROLE ORGADMIN;

-- Account name format mein test karo
SELECT SYSTEM$ENABLE_GLOBAL_DATA_SHARING_FOR_ACCOUNT('UMUNJMH.PSB77510');


SHOW DATABASES LIKE '%WEATHER%';
SHOW SCHEMAS IN DATABASE WEATHERSOURCE;

-- set your worksheet drop lists to the location of your GRADER function
--DO NOT EDIT ANYTHING BELOW THIS LINE
USE ROLE ACCOUNTADMIN;

CREATE RESOURCE MONITOR IF NOT EXISTS DEMO_RM
  WITH CREDIT_QUOTA = 50
  FREQUENCY = MONTHLY
  START_TIMESTAMP = IMMEDIATELY
  TRIGGERS
    ON 75 PERCENT DO NOTIFY
    ON 100 PERCENT DO SUSPEND
    ON 110 PERCENT DO SUSPEND_IMMEDIATE;
    SHOW RESOURCE MONITORS;

USE ROLE ACCOUNTADMIN;

CREATE OR REPLACE RESOURCE MONITOR DAILY_3_CREDIT_LIMIT
  WITH CREDIT_QUOTA = 3
  FREQUENCY = DAILY
  START_TIMESTAMP = IMMEDIATELY
  TRIGGERS
    ON 75 PERCENT DO NOTIFY
    ON 100 PERCENT DO SUSPEND;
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


 
 USE ROLE SYSADMIN;

SHOW VIEWS IN DATABASE WEATHERSOURCE;

SELECT
  "database_name" || '.' || "schema_name" || '.' || "name" AS full_object_name
FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()))
WHERE "name" ILIKE '%HISTORY%';



 SHOW SCHEMAS IN DATABASE WEATHERSOURCE;
SHOW VIEWS IN DATABASE WEATHERSOURCE;

 USE ROLE SYSADMIN;
SHOW SCHEMAS IN DATABASE MARKETING;
SHOW VIEWS IN SCHEMA MARKETING.MAILERS;
SHOW TABLES IN SCHEMA MARKETING.MAILERS;

USE ROLE SYSADMIN;

SELECT TABLE_SCHEMA, TABLE_NAME, TABLE_TYPE
FROM WEATHERSOURCE.INFORMATION_SCHEMA.TABLES
USE ROLE ORGADMIN;
ALTER ACCOUNT AUTO_DATA_UNLIMITED SET IS_ORG_ADMIN = TRUE;

SHOW ACCOUNTS LIKE 'AUTO_DATA_UNLIMITED';

USE ROLE ORGADMIN;
SELECT CURRENT_USER(), CURRENT_ROLE(), CURRENT_ACCOUNT();


-- RUN THIS DORA CHECK IN YOUR ORIGINAL TRIAL ACCOUNT (WDE)
select grader(step, (actual = expected), actual, expected, description) as graded_results from ( 
SELECT 'CMCW12' as step 
,( select count(*) 
   from SNOWFLAKE.ORGANIZATION_USAGE.ACCOUNTS 
   where account_name = 'ACME' 
   and region like 'GCP_%' 
   and deleted_on is null
  ) as actual 
, 1 as expected 
,'ACME Account Added on GCP Platform' as description 
); 


-- set the worksheet drop lists to match the location of your GRADER function
--DO NOT MAKE ANY CHANGES BELOW THIS LINE

--RUN THIS DORA CHECK IN YOUR ORIGINAL TRIAL ACCOUNT (WDE)

select grader(step, (actual = expected), actual, expected, description) as graded_results from (
SELECT 
  'CMCW13' as step
 ,( select count(*) 
   from SNOWFLAKE.ORGANIZATION_USAGE.ACCOUNTS 
   where account_name = 'AUTO_DATA_UNLIMITED' 
   and region like 'AZURE_%'
   and deleted_on is null) as actual
 , 1 as expected
 ,'ADU Account Added on AZURE' as description
); 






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