USE credit_risk;
WITH metrics AS (
SELECT 
ID,
defaulted,
PAY_1,
( (PAY_1 >= 1) + (PAY_2 >= 1) + (PAY_3 >= 1) +
  (PAY_4 >= 1) + (PAY_5 >= 1) + (PAY_6 >= 1)
) AS months_late,
(BILL_AMT1 + BILL_AMT2 + BILL_AMT3 + BILL_AMT4 + BILL_AMT5 + BILL_AMT6) / 6.0 / LIMIT_BAL AS utilization_avg,
LEAST(
COALESCE(
(PAY_AMT1 + PAY_AMT2 + PAY_AMT3 + PAY_AMT4 + PAY_AMT5) / 
NULLIF(
GREATEST(BILL_AMT2, 0) + GREATEST(BILL_AMT3, 0) +
GREATEST(BILL_AMT4, 0) + GREATEST(BILL_AMT5, 0) +
GREATEST(BILL_AMT6, 0),
0
),
1.0
),
3.0
) AS payment_ratio
FROM clean_credit
),
scored AS (
SELECT ID, 
defaulted, 
months_late,
utilization_avg,
payment_ratio,
CASE
WHEN PAY_1 >= 2 THEN 3
WHEN PAY_1 = 1 THEN 1
ELSE 0
END AS pts_latest_delay,
CASE 
WHEN months_late >= 3 THEN 3
WHEN months_late >= 1 THEN 2
ELSE 0
END AS pts_months_late,
CASE 
WHEN utilization_avg >= 0.5 THEN 1
ELSE 0
END AS pts_utilization,
CASE
WHEN payment_ratio < 0.1 THEN 1
ELSE 0
END AS pts_payment_ratio
FROM metrics
), 
banded AS (
SELECT *,
(pts_latest_delay + pts_months_late + pts_utilization + pts_payment_ratio) AS risk_score,
CASE 
WHEN (pts_latest_delay + pts_months_late + pts_utilization + pts_payment_ratio) <= 2 THEN 'Low'
WHEN (pts_latest_delay + pts_months_late + pts_utilization + pts_payment_ratio) <= 5 THEN 'Medium'
ELSE 'High'
END AS risk_band
FROM scored 
)
SELECT risk_band, 
COUNT(*) AS customers,
SUM(defaulted) AS defaulters,
ROUND(100 * AVG(defaulted), 2) AS default_rate_pct,
ROUND(AVG(defaulted) / (SELECT AVG(defaulted) FROM clean_credit), 2) AS lift,
ROUND(100 * SUM(defaulted) / (SELECT SUM(defaulted) FROM clean_credit), 2) AS pct_of_defaulters
FROM banded
GROUP BY risk_band
ORDER BY FIELD(risk_band, 'Low', 'Medium', 'High');

DESCRIBE clean_credit;

SELECT SUM(LIMIT_BAL), 
SUM(BILL_AMT1), 
SUM(BILL_AMT6), 
SUM(PAY_AMT1), 
SUM(PAY_AMT5), 
SUM(PAY_1) 
FROM clean_credit;

USE credit_risk;

WITH metrics AS (
    SELECT
        ID,
        (
            (PAY_1 >= 1) + (PAY_2 >= 1) + (PAY_3 >= 1) +
            (PAY_4 >= 1) + (PAY_5 >= 1) + (PAY_6 >= 1)
        ) AS months_late,
        (BILL_AMT1 + BILL_AMT2 + BILL_AMT3 + BILL_AMT4 + BILL_AMT5 + BILL_AMT6) / 6.0 / LIMIT_BAL AS utilization_avg,
        LEAST(
            COALESCE(
                (PAY_AMT1 + PAY_AMT2 + PAY_AMT3 + PAY_AMT4 + PAY_AMT5) /
                NULLIF(
                    GREATEST(BILL_AMT2, 0) + GREATEST(BILL_AMT3, 0) +
                    GREATEST(BILL_AMT4, 0) + GREATEST(BILL_AMT5, 0) +
                    GREATEST(BILL_AMT6, 0),
                    0
                ),
                1.0
            ),
            3.0
        ) AS payment_ratio
    FROM clean_credit
)
SELECT ID, months_late, utilization_avg, payment_ratio
FROM metrics;

USE credit_risk;

SELECT
    SUM(PAY_1) AS sum_pay_1,
    SUM(PAY_2) AS sum_pay_2,
    SUM(PAY_3) AS sum_pay_3,
    SUM(PAY_4) AS sum_pay_4,
    SUM(PAY_5) AS sum_pay_5,
    SUM(PAY_6) AS sum_pay_6,
    SUM(PAY_AMT1) AS sum_pay_amt1,
    SUM(PAY_AMT2) AS sum_pay_amt2,
    SUM(PAY_AMT3) AS sum_pay_amt3,
    SUM(PAY_AMT4) AS sum_pay_amt4,
    SUM(PAY_AMT5) AS sum_pay_amt5
FROM clean_credit;

SELECT * FROM clean_credit LIMIT 10;

