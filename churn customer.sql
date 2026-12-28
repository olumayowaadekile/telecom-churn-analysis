CREATE DATABASE churn_db;

USE churn_db;

CREATE TABLE customers_import (
    Customer_ID TEXT,
    Gender TEXT,
    Age TEXT,
    Region TEXT,
    Customer_Segment TEXT,
    Join_Date TEXT,
    Tenure_Months TEXT,
    Contract_Type TEXT,
    Internet_Service TEXT,
    Subscription_Plan TEXT,
    Monthly_Charges_GBP TEXT,
    Total_Charges_GBP TEXT,
    Payment_Method TEXT,
    Late_Payments_12M TEXT,
    Support_Tickets_12M TEXT,
    Avg_Resolution_Hours TEXT,
    Satisfaction_Score TEXT,
    Monthly_Data_Usage_GB TEXT,
    Last_Activity_Date TEXT,
    Auto_Renewal TEXT,
    Discount_Applied TEXT,
    Competitor_Offer TEXT,
    Churned TEXT,
    Churn_Date TEXT,
    Cancellation_Reason TEXT,
    Date_Check TEXT
);

USE churn_db;

SELECT COUNT(*) AS total_records
FROM customers_import;

CREATE TABLE customers_clean
LIKE customers_import;

USE churn_db;

CREATE TABLE IF NOT EXISTS customers_clean
LIKE customers_import;

INSERT INTO customers_clean
SELECT *
FROM customers_import;

SELECT COUNT(*) AS total_records
FROM customers_clean;

USE churn_db;

-- 1. Total Customers, Churned Customers, and Overall Churn Rate
SELECT 
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churned = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(100 * SUM(CASE WHEN Churned = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM customers_clean;

-- 2. Total Monthly Billing Base & Monthly Revenue Lost from Churned Customers
SELECT 
    ROUND(SUM(Monthly_Charges_GBP), 2) AS total_monthly_billing,
    ROUND(SUM(CASE WHEN Churned = 'Yes' THEN Monthly_Charges_GBP ELSE 0 END), 2) AS monthly_revenue_lost,
    ROUND(100 * SUM(CASE WHEN Churned = 'Yes' THEN Monthly_Charges_GBP ELSE 0 END) / SUM(Monthly_Charges_GBP), 2) AS pct_revenue_lost
FROM customers_clean;

-- 3. Churn Rate and Breakdown by Contract Type
SELECT 
    Contract_Type,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churned = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(100 * SUM(CASE WHEN Churned = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct,
    ROUND(SUM(CASE WHEN Churned = 'Yes' THEN Monthly_Charges_GBP ELSE 0 END), 2) AS monthly_revenue_lost
FROM customers_clean
GROUP BY Contract_Type
ORDER BY churn_rate_pct DESC;

-- 4. Churn Rate by Satisfaction Score
SELECT 
    Satisfaction_Score,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churned = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(100 * SUM(CASE WHEN Churned = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM customers_clean
GROUP BY Satisfaction_Score
ORDER BY Satisfaction_Score ASC;

-- 5. Churn Rate by Competitor Offer Presence
SELECT 
    Competitor_Offer,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churned = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(100 * SUM(CASE WHEN Churned = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM customers_clean
GROUP BY Competitor_Offer;

-- 6. Support Ticket Counts and Resolution Hours: Churned vs. Active
SELECT 
    Churned,
    COUNT(*) AS customer_count,
    ROUND(AVG(Support_Tickets_12M), 2) AS avg_support_tickets,
    ROUND(AVG(Avg_Resolution_Hours), 2) AS avg_resolution_hours,
    ROUND(AVG(Late_Payments_12M), 2) AS avg_late_payments
FROM customers_clean
GROUP BY Churned;

-- 7. Ranked Cancellation Reasons with Percentage Share
SELECT 
    COALESCE(NULLIF(TRIM(Cancellation_Reason), ''), 'Not recorded') AS reason,
    COUNT(*) AS churned_customers,
    ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM customers_clean WHERE Churned = 'Yes'), 1) AS pct_of_churned
FROM customers_clean 
WHERE Churned = 'Yes' 
GROUP BY reason 
ORDER BY churned_customers DESC;

-- 8. High-Risk Active Customers and Monthly Revenue at Risk
SELECT 
    COUNT(*) AS high_risk_customers,
    ROUND(SUM(Monthly_Charges_GBP), 2) AS monthly_revenue_at_risk
FROM customers_clean
WHERE Churned = 'No' 
  AND Contract_Type = 'Month-to-month'
  AND (Satisfaction_Score <= 3 OR Competitor_Offer = 'Yes');
  
  -- 9. Churn Rate and Revenue Lost by Contract Type
SELECT 
    Contract_Type,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churned = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(100 * SUM(CASE WHEN Churned = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct,
    ROUND(SUM(CASE WHEN Churned = 'Yes' THEN Monthly_Charges_GBP ELSE 0 END), 2) AS monthly_revenue_lost
FROM customers_clean
GROUP BY Contract_Type
ORDER BY churn_rate_pct DESC;

-- 10. Churn Rate by Satisfaction Score
SELECT 
    Satisfaction_Score,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churned = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(100 * SUM(CASE WHEN Churned = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM customers_clean
GROUP BY Satisfaction_Score
ORDER BY Satisfaction_Score ASC;

-- 11. Churn Rate by Competitor Offer Presence
SELECT 
    Competitor_Offer,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churned = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(100 * SUM(CASE WHEN Churned = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM customers_clean
GROUP BY Competitor_Offer;

-- 12. Support Ticket Counts and Resolution Hours: Churned vs. Active
SELECT 
    Churned,
    COUNT(*) AS customer_count,
    ROUND(AVG(Support_Tickets_12M), 2) AS avg_support_tickets,
    ROUND(AVG(Avg_Resolution_Hours), 2) AS avg_resolution_hours,
    ROUND(AVG(Late_Payments_12M), 2) AS avg_late_payments
FROM customers_clean
GROUP BY Churned;

