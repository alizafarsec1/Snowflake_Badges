// Find the Lowest, Highest and Mean Exchange Rate for Specific Currency
/*
We have used AED (UAE Dirham) as an example to demonstrate here
*/
select Description as Country_Currency, 
MIN(close) as Lowest_exchange_rate,
MAX(close) as Highest_exchange_rate, 
AVG(close ) as Mean_exchange_rate
   FROM INSIGHTS.FOREIGN_EXCHANGE_RATES_TRENDS 
    where Currency = 'AED' 
 GROUP BY Description ;

// Calculating Volatility for Each Currency Pair
/*
This query calculates the standard deviation of exchange rates for each currency pair over a specified date range, providing a measure of volatility
*/
SELECT
 BASE,
 CURRENCY,
 STDDEV(Close) AS VOLATILITY
FROM
 INSIGHTS.FOREIGN_EXCHANGE_RATES_TRENDS
WHERE
 Date BETWEEN '2024-01-01' AND '2024-01-31' 
GROUP BY
 BASE, CURRENCY
ORDER BY
 VOLATILITY DESC
LIMIT 5;

// Identifying Arbitrage Opportunities
/*
This query identifies potential arbitrage opportunities by comparing exchange rates between different currency pairs and markets.
*/
SELECT
 e1.Date,
 e1.CURRENCY AS CURRENCY1,
 e1.CLOSE AS CURRENCY1_RATE,
 e2.CURRENCY AS CURRENCY2,
 e2.CLOSE AS CURRENCY2_RATE,
 ABS(e1.CLOSE - e2.CLOSE) AS RATE_DIFFERENCE
FROM
 INSIGHTS.FOREIGN_EXCHANGE_RATES_TRENDS e1
JOIN
 INSIGHTS.FOREIGN_EXCHANGE_RATES_TRENDS e2 ON e1.Date = e2.Date
WHERE
 e1.CURRENCY != e2.CURRENCY
 AND ABS(e1.CLOSE - e2.CLOSE) > 0.05 
ORDER BY
 e1.Date, RATE_DIFFERENCE DESC;

// Identifying Strongest and Weakest Currencies
/*
This query identifies the strongest and weakest currencies based on their average closing rates over a specified period.
*/
SELECT
 BASE,
 CURRENCY,
 AVG(CLOSE) AS AVG_CLOSE_RATE
FROM
 INSIGHTS.FOREIGN_EXCHANGE_RATES_TRENDS
WHERE
 Date BETWEEN '2024-01-01' AND '2024-01-31' 
GROUP BY
 BASE, CURRENCY
HAVING
 AVG(Close) = (SELECT MAX(avg_close_rate) FROM (SELECT BASE, AVG(CLOSE) AS
avg_close_rate FROM INSIGHTS.FOREIGN_EXCHANGE_RATES_TRENDS WHERE DATE BETWEEN
'2024-01-01' AND '2024-01-31' GROUP BY BASE,CURRENCY) AS max_rates)
 OR
 AVG(Close) = (SELECT MIN(avg_close_rate) FROM (SELECT BASE, AVG(CLOSE) AS
avg_close_rate FROM INSIGHTS.FOREIGN_EXCHANGE_RATES_TRENDS WHERE DATE BETWEEN
'2024-01-01' AND '2024-01-31' GROUP BY BASE,CURRENCY) AS min_rates);
;

// Identifying Correlations Between Currency Pairs
/*
This query calculates the correlation coefficient between different currency pairs over a specified date range, helping to identify relationships between currency movements.
*/
SELECT
 e1.CURRENCY AS CURRENCY1,
 e2.CURRENCY AS CURRENCY2,
 CORR(e1.CLOSE, e2.CLOSE) AS correlation_coefficient
FROM
 INSIGHTS.FOREIGN_EXCHANGE_RATES_TRENDS e1
JOIN
 INSIGHTS.FOREIGN_EXCHANGE_RATES_TRENDS e2 ON e1.DATE = e2.DATE
WHERE
 e1.DATE BETWEEN '2024-01-01' AND '2024-01-31' -- Specify date range
 AND e1.CURRENCY != e2.CURRENCY
GROUP BY
 CURRENCY1, CURRENCY2
;

// Identifying Trends in Exchange Rates
/*
This query calculates the percentage change in exchange rates for each currency pair over a specified date range, allowing you to identify trends in currency movements.
*/
SELECT
 DATE,
 BASE,
 CURRENCY,
 OPEN,
 CLOSE,
 ((CLOSE - OPEN) / OPEN) * 100 AS PERCENTAGE_CHANGE
FROM
 INSIGHTS.FOREIGN_EXCHANGE_RATES_TRENDS
WHERE
 DATE = '2024-03-08'; ;

// How can I fetch the top 5 cryptocurrencies by the highest closing price in USD on the most recent date? 
WITH LatestData AS ( 

    SELECT CURRENCY, BASE, TIMESTAMP, CLOSE 

    FROM INSIGHTS.CRYPTO_CURRENCY_HISTORICAL_DATA 

    WHERE BASE = 'USD' AND TIMESTAMP = ( 

SELECT MAX(TIMESTAMP) 

FROM INSIGHTS.CRYPTO_CURRENCY_HISTORICAL_DATA 

)

) 

SELECT CURRENCY, CLOSE  

FROM LatestData 

ORDER BY CLOSE DESC 

LIMIT 5; 
;

