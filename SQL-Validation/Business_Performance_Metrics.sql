-- ====================================================================
-- PROJECT: ENTERPRISE DATA ANALYTICS & REVENUE BI METRICS
-- PURPOSE: Advanced data aggregation scripts for operational insights,
--          KPI dashboards, and executive reporting tables.
-- ====================================================================

-- 1. MONTH-OVER-MONTH REVENUE GROWTH RATES (Business Intelligence)
-- Summarizes monthly operational performance metrics to feed trend line visuals.
SELECT 
    DATE_TRUNC('month', order_date) AS fiscal_month,
    SUM(total_amount) AS gross_revenue,
    COUNT(DISTINCT customer_id) AS active_buyer_volume,
    ROUND(SUM(total_amount) / COUNT(DISTINCT customer_id), 2) AS average_order_value
FROM sales_transaction_ledger
GROUP BY 1
ORDER BY 1 DESC;

-- 2. USER RETENTION ANOMALIES & COHORT ANALYSIS (Product Performance)
-- Tracks how long customers remain engaged after their initial lifecycle sign-up date.
SELECT 
    u.signup_cohort_month,
    COUNT(DISTINCT u.user_id) AS total_cohort_size,
    COUNT(DISTINCT a.user_id) AS retained_30_day_users,
    ROUND((COUNT(DISTINCT a.user_id)::NUMERIC / COUNT(DISTINCT u.user_id)::NUMERIC) * 100, 2) AS retention_percentage
FROM user_demographics_dim u
LEFT JOIN network_activity_fact a 
    ON u.user_id = a.user_id 
    AND a.activity_date BETWEEN u.signup_date AND u.signup_date + INTERVAL '30 days'
GROUP BY 1
ORDER BY 1 DESC;

-- 3. PARETO PRINCIPLE ANALYSIS: TOP 10% PERFORMING ASSETS (Inventory Strategy)
-- Identifies high-velocity inventory nodes contributing the most to gross platform margin.
SELECT 
    product_category,
    item_model_name,
    SUM(units_sold) AS inventory_velocity,
    SUM(margin_profit_usd) AS net_profit_contribution
FROM inventory_performance_fact
GROUP BY 1, 2
ORDER BY net_profit_contribution DESC
LIMIT 10;
