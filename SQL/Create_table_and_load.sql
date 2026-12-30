CREATE DATABASE IF NOT EXISTS credit_risk;

USE credit_risk;
DROP TABLE clean_credit;

USE credit_risk;
SHOW GLOBAL VARIABLES LIKE 'local_infile';

SET GLOBAL local_infile = 1;

USE credit_risk;
CREATE TABLE clean_credit (
ID INT,
LIMIT_BAL DECIMAL(12,2),
SEX INT,
EDUCATION INT,
MARRIAGE INT,
AGE INT,
PAY_1 INT,
PAY_2 INT,
PAY_3 INT,
PAY_4 INT,
PAY_5 INT,
PAY_6 INT,
BILL_AMT1 DECIMAL(12,2),
BILL_AMT2 DECIMAL(12,2),
BILL_AMT3 DECIMAL(12,2),
BILL_AMT4 DECIMAL(12,2),
BILL_AMT5 DECIMAL(12,2),
BILL_AMT6 DECIMAL(12,2),
PAY_AMT1 DECIMAL(12,2),
PAY_AMT2 DECIMAL(12,2),
PAY_AMT3 DECIMAL(12,2),
PAY_AMT4 DECIMAL(12,2),
PAY_AMT5 DECIMAL(12,2),
PAY_AMT6 DECIMAL(12,2),
defaulted INT,
gender VARCHAR(16),
education_label VARCHAR(32),
marital_label VARCHAR(16),
age_band VARCHAR(16),
limit_band VARCHAR(16)
);

USE credit_risk;
LOAD DATA LOCAL INFILE 'C:/Users/Hp/Downloads/UCI_Credit_Card.csv/UCI_Credit_Card_Default(2).csv'
INTO TABLE clean_credit
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    -- Paste your exact CSV column list in order here, e.g.:
    ID, LIMIT_BAL, SEX, EDUCATION, MARRIAGE, AGE,
    PAY_1, PAY_2, PAY_3, PAY_4, PAY_5, PAY_6,
    BILL_AMT1, BILL_AMT2, BILL_AMT3, BILL_AMT4, BILL_AMT5, BILL_AMT6,
    PAY_AMT1, PAY_AMT2, PAY_AMT3, PAY_AMT4, PAY_AMT5, PAY_AMT6,
    defaulted, gender, education_label, marital_label, age_band, limit_band
);

SELECT * FROM clean_credit LIMIT 10;

-- Total rows
SELECT COUNT(*) FROM clean_credit;

-- Number of Distinct IDs
SELECT COUNT(DISTINCT ID) AS distinct_ids FROM clean_credit;

-- Average of defaulted (should be match with Python result 0.2212)
SELECT ROUND(AVG(defaulted), 4) AS avg_defaulted_rate
FROM clean_credit;

TRUNCATE TABLE clean_credit;

SELECT education_label, COUNT(*) AS cnt
FROM clean_credit
GROUP BY education_label
ORDER BY cnt DESC;

DROP TABLE clean_credit;

