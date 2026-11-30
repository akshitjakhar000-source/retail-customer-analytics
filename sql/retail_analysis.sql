-- =====================================================================
-- Retail Analytics: Customer Purchase Behaviour
-- SQL Tasks (MySQL 8.0)
-- Dataset: marketing_campaign.csv (2,240 customers, 30 columns)
-- =====================================================================


-- ---------------------------------------------------------------------
-- 2. DATA LOADING
-- ---------------------------------------------------------------------

-- Create the schema and make it the default
CREATE SCHEMA IF NOT EXISTS retail_data;
USE retail_data;

-- Table to store the customer / transaction data
DROP TABLE IF EXISTS marketing_campaign;
CREATE TABLE marketing_campaign (
    ID                   INT PRIMARY KEY,
    Year_Birth           INT,
    Education            VARCHAR(20),
    Marital_Status       VARCHAR(20),
    Income               DECIMAL(12,2) NULL,   -- 24 customers have no income recorded
    Kidhome              INT,
    Teenhome             INT,
    Dt_Customer          DATE,                 -- date the customer enrolled
    Recency              INT,                  -- days since last purchase
    MntWines             INT,
    MntFruits            INT,
    MntMeatProducts      INT,
    MntFishProducts      INT,
    MntSweetProducts     INT,
    MntGoldProds         INT,
    NumDealsPurchases    INT,
    NumWebPurchases      INT,
    NumCatalogPurchases  INT,
    NumStorePurchases    INT,
    NumWebVisitsMonth    INT,
    AcceptedCmp3         TINYINT,
    AcceptedCmp4         TINYINT,
    AcceptedCmp5         TINYINT,
    AcceptedCmp1         TINYINT,
    AcceptedCmp2         TINYINT,
    Complain             TINYINT,
    Z_CostContact        INT,
    Z_Revenue            INT,
    Response             TINYINT,              -- 1 = accepted the last campaign
    Age                  INT
);

-- Load the CSV. Dt_Customer is stored as dd-mm-yyyy in the file,
-- so it is converted to a proper DATE with STR_TO_DATE.
-- (Run SET GLOBAL local_infile = 1; once if LOCAL loading is disabled.)
LOAD DATA LOCAL INFILE 'marketing_campaign.csv'
INTO TABLE marketing_campaign
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(ID, Year_Birth, Education, Marital_Status, @income, Kidhome, Teenhome, @dt,
 Recency, MntWines, MntFruits, MntMeatProducts, MntFishProducts, MntSweetProducts,
 MntGoldProds, NumDealsPurchases, NumWebPurchases, NumCatalogPurchases,
 NumStorePurchases, NumWebVisitsMonth, AcceptedCmp3, AcceptedCmp4, AcceptedCmp5,
 AcceptedCmp1, AcceptedCmp2, Complain, Z_CostContact, Z_Revenue, Response, Age)
SET Income      = NULLIF(@income, ''),
    Dt_Customer = STR_TO_DATE(@dt, '%d-%m-%Y');

-- Quick check
SELECT COUNT(*) AS rows_loaded FROM marketing_campaign;      -- expected: 2240


-- ---------------------------------------------------------------------
-- 3. DATA PREPROCESSING & ANALYSIS
-- ---------------------------------------------------------------------

-- 3.1 Total number of customer encounters in the campaign dataset
SELECT COUNT(*) AS total_customer_encounters
FROM marketing_campaign;                                       -- 2240

-- 3.2 Most purchased product categories (total amount spent)
--     The dataset has 6 product categories, so all of them are ranked.
SELECT product, total_spent
FROM (
    SELECT 'Wines'          AS product, SUM(MntWines)         AS total_spent FROM marketing_campaign
    UNION ALL SELECT 'Meat Products',  SUM(MntMeatProducts)   FROM marketing_campaign
    UNION ALL SELECT 'Gold Products',  SUM(MntGoldProds)      FROM marketing_campaign
    UNION ALL SELECT 'Fish Products',  SUM(MntFishProducts)   FROM marketing_campaign
    UNION ALL SELECT 'Sweet Products', SUM(MntSweetProducts)  FROM marketing_campaign
    UNION ALL SELECT 'Fruits',         SUM(MntFruits)         FROM marketing_campaign
) AS p
ORDER BY total_spent DESC
LIMIT 10;

-- 3.3 Count of response values
SELECT Response, COUNT(*) AS customers
FROM marketing_campaign
GROUP BY Response;                                             -- 0: 1906, 1: 334

-- 3.4 Distribution of customers by education level and marital status
SELECT Education, Marital_Status, COUNT(*) AS customers
FROM marketing_campaign
GROUP BY Education, Marital_Status
ORDER BY Education, customers DESC;

-- 3.5 Average income of customers who participated in (accepted) the campaign
SELECT ROUND(AVG(Income), 2) AS avg_income_responders
FROM marketing_campaign
WHERE Response = 1;

--     For comparison: responders vs non-responders
SELECT Response, ROUND(AVG(Income), 2) AS avg_income
FROM marketing_campaign
GROUP BY Response;

-- 3.6 Total promotions accepted in each campaign
SELECT
    SUM(AcceptedCmp1) AS campaign_1,
    SUM(AcceptedCmp2) AS campaign_2,
    SUM(AcceptedCmp3) AS campaign_3,
    SUM(AcceptedCmp4) AS campaign_4,
    SUM(AcceptedCmp5) AS campaign_5,
    SUM(Response)     AS last_campaign
FROM marketing_campaign;

-- 3.7 Distribution of responses to the last campaign (with %)
SELECT
    CASE WHEN Response = 1 THEN 'Accepted' ELSE 'Not accepted' END AS last_campaign,
    COUNT(*) AS customers,
    ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM marketing_campaign), 2) AS pct
FROM marketing_campaign
GROUP BY Response;

-- 3.8 Average number of children and teenagers per household
SELECT
    ROUND(AVG(Kidhome), 2)  AS avg_kids,
    ROUND(AVG(Teenhome), 2) AS avg_teens
FROM marketing_campaign;

-- 3.9 Age column = current year - Year_Birth
--     (The CSV already has an Age column; here it is recalculated as the task asks.)
ALTER TABLE marketing_campaign ADD COLUMN Age_Calc INT;
UPDATE marketing_campaign
SET Age_Calc = YEAR(CURDATE()) - Year_Birth;

-- 3.10 Age_Group column
ALTER TABLE marketing_campaign ADD COLUMN Age_Group VARCHAR(10);
UPDATE marketing_campaign
SET Age_Group = CASE
    WHEN Age_Calc BETWEEN 18 AND 25 THEN '18-25'
    WHEN Age_Calc BETWEEN 26 AND 35 THEN '26-35'
    WHEN Age_Calc BETWEEN 36 AND 45 THEN '36-45'
    WHEN Age_Calc BETWEEN 46 AND 55 THEN '46-55'
    ELSE '56+'
END;

-- 3.11 Average web visits per month for each age group
SELECT Age_Group,
       COUNT(*)                          AS customers,
       ROUND(AVG(NumWebVisitsMonth), 2)  AS avg_visits_per_month
FROM marketing_campaign
GROUP BY Age_Group
ORDER BY Age_Group;
