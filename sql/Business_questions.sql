-- Q1. What is the overall default rate? Show customers, defaulters and the rate as a %
SELECT COUNT(*) AS customers,
SUM(defaulted) AS defaulters,
ROUND(100 * AVG(defaulted), 2) AS defaulter_rate_pct
FROM clean_credit; 

-- Q2. Default rate by age_band, with the customer count.
SELECT age_band,
COUNT(*) AS customer_count,
SUM(defaulted) AS defaulters,
ROUND(100 * AVG(defaulted), 2) AS default_rate_pct
FROM clean_credit
GROUP BY age_band
ORDER BY FIELD(age_band, '<25', '25-34', '35-44', '45-54', '55+');

-- Q3. Default rate by limit_band, with the customer count.
SELECT limit_band,
COUNT(*) AS customer_count,
SUM(defaulted) AS defaulters,
ROUND(100 * AVG(defaulted), 2) AS default_rate_pct
FROM clean_credit
GROUP BY limit_band
ORDER BY FIELD(limit_band, '<50K', '50K-100K', '100K-200K', '200K-400K', '400K+');

-- Q4. Default rate for each value of PAY_1, with the customer count.
SELECT PAY_1,
COUNT(*) AS customer_count,
SUM(defaulted) AS defaulters,
ROUND(100 * AVG(defaulted), 2) AS default_rate_pct
FROM clean_credit
GROUP BY PAY_1
ORDER BY default_rate_pct DESC, PAY_1 DESC;

SELECT PAY_1,
CASE 
   WHEN PAY_1 = -2 THEN 'No use'
   WHEN PAY_1 = -1 THEN 'Paid in full'
   WHEN PAY_1 = 0 THEN 'Revolving'
   ELSE CONCAT(PAY_1, ' month(s) late')
   END AS status_meaning,
   COUNT(*) AS customer_count,
   SUM(defaulted) AS defaulters,
   ROUND(100 * AVG(defaulted), 2) AS default_rate_pct
FROM clean_credit
GROUP BY PAY_1, status_meaning
HAVING COUNT(*) >= 100
ORDER BY PAY_1;

-- Q5. Which age band X limit band segments hold the most defaulters and what % of all defaulters is each segment? Show the top 10?
WITH seg AS (
SELECT 
age_band, 
limit_band,
COUNT(*) AS customer_count,
SUM(defaulted) AS defaulters,
ROUND(100 * AVG(defaulted), 2) AS default_rate_pct
FROM clean_credit
GROUP BY age_band, limit_band
)
SELECT 
age_band, 
limit_band,
customer_count,
defaulters,
ROUND(100 * defaulters / SUM(defaulters) OVER(), 2) AS pct_of_all_defaulters,
default_rate_pct
FROM seg
ORDER BY defaulters DESC
LIMIT 10;

-- Q6. Among customers who were on time in months 6, 5 and 4 (PAY_6, PAY_5, PAY_4 all <= 0) but late in the latest month (PAY_1 >= 1), How many are there and what is their default rate?
SELECT 
COUNT(*) AS early_warning_customers,
SUM(defaulted) AS defaulters,
ROUND(100 * AVG(defaulted), 2) AS default_rate_pct,
ROUND(100 * AVG(defaulted) - (SELECT 100 * AVG(defaulted) FROM clean_credit), 2) AS diff_vs_overall_pct
FROM clean_credit
WHERE PAY_6 <= 0
AND PAY_5 <= 0
AND PAY_4 <= 0
AND PAY_1 >= 1;

