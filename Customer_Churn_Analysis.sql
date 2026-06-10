-- ============================================================================
-- CUSTOMER CHURN ANALYSIS - SQL QUERIES
-- ============================================================================

-- ============================================================================
-- 1. EXECUTIVE SUMMARY
-- ============================================================================

-- Overall Churn Metrics
SELECT 
    COUNT(*) as total_customers,
    SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) as churned_customers,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) as churn_rate_pct,
    COUNT(*) - SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) as retained_customers,
    ROUND(AVG(tenure), 2) as avg_tenure_months,
    ROUND(AVG(total_spend), 2) as avg_total_spend,
    ROUND(AVG(support_calls), 2) as avg_support_calls,
    ROUND(AVG(payment_delay), 2) as avg_payment_delay_days
FROM customer_churn;


-- ============================================================================
-- 2. CHURN BREAKDOWN BY SEGMENTS
-- ============================================================================

-- Churn by Subscription Type
SELECT 
    subscription_type,
    COUNT(*) as total_customers,
    SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) as churned_count,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) as churn_rate_pct,
    ROUND(AVG(total_spend), 2) as avg_spend,
    ROUND(AVG(tenure), 2) as avg_tenure
FROM customer_churn
GROUP BY subscription_type
ORDER BY churn_rate_pct DESC;


-- Churn by Contract Length
SELECT 
    contract_length,
    COUNT(*) as total_customers,
    SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) as churned_count,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) as churn_rate_pct,
    ROUND(AVG(total_spend), 2) as avg_spend,
    ROUND(AVG(tenure), 2) as avg_tenure
FROM customer_churn
GROUP BY contract_length
ORDER BY churn_rate_pct DESC;


-- Churn by Gender
SELECT 
    gender,
    COUNT(*) as total_customers,
    SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) as churned_count,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) as churn_rate_pct,
    ROUND(AVG(age), 2) as avg_age,
    ROUND(AVG(total_spend), 2) as avg_spend
FROM customer_churn
GROUP BY gender
ORDER BY churn_rate_pct DESC;


-- Churn by Age Groups
SELECT 
    CASE 
        WHEN age < 25 THEN '18-24'
        WHEN age < 35 THEN '25-34'
        WHEN age < 45 THEN '35-44'
        WHEN age < 55 THEN '45-54'
        ELSE '55+'
    END as age_group,
    COUNT(*) as total_customers,
    SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) as churned_count,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) as churn_rate_pct
FROM customer_churn
GROUP BY age_group
ORDER BY churn_rate_pct DESC;


-- ============================================================================
-- 3. RISK FACTOR ANALYSIS
-- ============================================================================

-- Compare Metrics: Churned vs Retained
SELECT 
    'Age' as metric,
    ROUND(AVG(CASE WHEN churn = 0 THEN age END), 2) as retained_avg,
    ROUND(AVG(CASE WHEN churn = 1 THEN age END), 2) as churned_avg,
    ROUND(AVG(CASE WHEN churn = 1 THEN age END) - AVG(CASE WHEN churn = 0 THEN age END), 2) as difference
FROM customer_churn
UNION ALL
SELECT 
    'Tenure (months)',
    ROUND(AVG(CASE WHEN churn = 0 THEN tenure END), 2),
    ROUND(AVG(CASE WHEN churn = 1 THEN tenure END), 2),
    ROUND(AVG(CASE WHEN churn = 1 THEN tenure END) - AVG(CASE WHEN churn = 0 THEN tenure END), 2)
FROM customer_churn
UNION ALL
SELECT 
    'Usage Frequency',
    ROUND(AVG(CASE WHEN churn = 0 THEN usage_frequency END), 2),
    ROUND(AVG(CASE WHEN churn = 1 THEN usage_frequency END), 2),
    ROUND(AVG(CASE WHEN churn = 1 THEN usage_frequency END) - AVG(CASE WHEN churn = 0 THEN usage_frequency END), 2)
FROM customer_churn
UNION ALL
SELECT 
    'Support Calls',
    ROUND(AVG(CASE WHEN churn = 0 THEN support_calls END), 2),
    ROUND(AVG(CASE WHEN churn = 1 THEN support_calls END), 2),
    ROUND(AVG(CASE WHEN churn = 1 THEN support_calls END) - AVG(CASE WHEN churn = 0 THEN support_calls END), 2)
FROM customer_churn
UNION ALL
SELECT 
    'Payment Delay (days)',
    ROUND(AVG(CASE WHEN churn = 0 THEN payment_delay END), 2),
    ROUND(AVG(CASE WHEN churn = 1 THEN payment_delay END), 2),
    ROUND(AVG(CASE WHEN churn = 1 THEN payment_delay END) - AVG(CASE WHEN churn = 0 THEN payment_delay END), 2)
FROM customer_churn
UNION ALL
SELECT 
    'Total Spend ($)',
    ROUND(AVG(CASE WHEN churn = 0 THEN total_spend END), 2),
    ROUND(AVG(CASE WHEN churn = 1 THEN total_spend END), 2),
    ROUND(AVG(CASE WHEN churn = 1 THEN total_spend END) - AVG(CASE WHEN churn = 0 THEN total_spend END), 2)
FROM customer_churn
UNION ALL
SELECT 
    'Last Interaction (days ago)',
    ROUND(AVG(CASE WHEN churn = 0 THEN last_interaction END), 2),
    ROUND(AVG(CASE WHEN churn = 1 THEN last_interaction END), 2),
    ROUND(AVG(CASE WHEN churn = 1 THEN last_interaction END) - AVG(CASE WHEN churn = 0 THEN last_interaction END), 2)
FROM customer_churn;


-- ============================================================================
-- 4. HIGH-RISK CUSTOMER IDENTIFICATION
-- ============================================================================

-- Customers with Multiple Risk Factors
SELECT 
    customer_id,
    age,
    tenure,
    subscription_type,
    contract_length,
    total_spend,
    support_calls,
    payment_delay,
    last_interaction,
    churn,
    CASE 
        WHEN tenure < 12 AND support_calls > 6 AND payment_delay > 10 THEN 'CRITICAL'
        WHEN tenure < 24 AND support_calls > 5 THEN 'HIGH'
        WHEN payment_delay > 20 OR support_calls > 8 THEN 'HIGH'
        WHEN tenure < 6 THEN 'MEDIUM'
        ELSE 'LOW'
    END as risk_level,
    CASE 
        WHEN tenure < 12 AND support_calls > 6 AND payment_delay > 10 THEN 3
        WHEN tenure < 24 AND support_calls > 5 THEN 2.5
        WHEN payment_delay > 20 OR support_calls > 8 THEN 2.5
        WHEN tenure < 6 THEN 1.5
        ELSE 1
    END as risk_score
FROM customer_churn
WHERE (tenure < 12 AND support_calls > 6)
   OR (tenure < 24 AND support_calls > 5)
   OR (payment_delay > 20)
   OR (support_calls > 8)
ORDER BY risk_score DESC
LIMIT 1000;


-- Summary of Risk Levels
SELECT 
    CASE 
        WHEN tenure < 12 AND support_calls > 6 AND payment_delay > 10 THEN 'CRITICAL'
        WHEN tenure < 24 AND support_calls > 5 THEN 'HIGH'
        WHEN payment_delay > 20 OR support_calls > 8 THEN 'HIGH'
        WHEN tenure < 6 THEN 'MEDIUM'
        ELSE 'LOW'
    END as risk_level,
    COUNT(*) as customer_count,
    SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) as churned_count,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) as churn_rate_pct,
    ROUND(AVG(total_spend), 2) as avg_spend
FROM customer_churn
GROUP BY risk_level
ORDER BY churn_rate_pct DESC;


-- ============================================================================
-- 5. COHORT ANALYSIS - Tenure Cohorts
-- ============================================================================

SELECT 
    CASE 
        WHEN tenure = 0 THEN '0 months'
        WHEN tenure BETWEEN 1 AND 6 THEN '1-6 months'
        WHEN tenure BETWEEN 7 AND 12 THEN '7-12 months'
        WHEN tenure BETWEEN 13 AND 24 THEN '13-24 months'
        WHEN tenure BETWEEN 25 AND 36 THEN '25-36 months'
        WHEN tenure BETWEEN 37 AND 48 THEN '37-48 months'
        ELSE '49+ months'
    END as tenure_cohort,
    COUNT(*) as customer_count,
    SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) as churned_count,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) as churn_rate_pct,
    ROUND(AVG(support_calls), 2) as avg_support_calls,
    ROUND(AVG(payment_delay), 2) as avg_payment_delay
FROM customer_churn
GROUP BY tenure_cohort
ORDER BY CASE 
    WHEN tenure_cohort = '0 months' THEN 1
    WHEN tenure_cohort = '1-6 months' THEN 2
    WHEN tenure_cohort = '7-12 months' THEN 3
    WHEN tenure_cohort = '13-24 months' THEN 4
    WHEN tenure_cohort = '25-36 months' THEN 5
    WHEN tenure_cohort = '37-48 months' THEN 6
    ELSE 7
END;


-- ============================================================================
-- 6. FINANCIAL IMPACT ANALYSIS
-- ============================================================================

-- Revenue Impact of Churn
SELECT 
    SUM(total_spend) as total_revenue,
    SUM(CASE WHEN churn = 0 THEN total_spend ELSE 0 END) as retained_revenue,
    SUM(CASE WHEN churn = 1 THEN total_spend ELSE 0 END) as churned_revenue,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN total_spend ELSE 0 END) / SUM(total_spend), 2) as churned_revenue_pct,
    ROUND(AVG(CASE WHEN churn = 0 THEN total_spend END), 2) as avg_retained_spend,
    ROUND(AVG(CASE WHEN churn = 1 THEN total_spend END), 2) as avg_churned_spend
FROM customer_churn;


-- Revenue at Risk by Segment
SELECT 
    subscription_type,
    SUM(CASE WHEN churn = 1 THEN total_spend ELSE 0 END) as at_risk_revenue,
    SUM(total_spend) as total_segment_revenue,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN total_spend ELSE 0 END) / SUM(total_spend), 2) as pct_revenue_at_risk,
    SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) as churned_customers
FROM customer_churn
GROUP BY subscription_type
ORDER BY at_risk_revenue DESC;


-- ============================================================================
-- 7. CUSTOMER LIFETIME VALUE & CHURN CORRELATION
-- ============================================================================

-- CLV Analysis by Subscription Type
SELECT 
    subscription_type,
    COUNT(*) as customers,
    ROUND(AVG(tenure), 1) as avg_months_as_customer,
    ROUND(AVG(total_spend), 2) as avg_total_spend,
    ROUND(AVG(total_spend) / AVG(GREATEST(tenure, 1)), 2) as avg_monthly_spend,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) as churn_rate_pct,
    ROUND(AVG(total_spend) * AVG(GREATEST(tenure, 1)) * (1 - SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END)::float / COUNT(*)), 2) as estimated_remaining_value
FROM customer_churn
GROUP BY subscription_type
ORDER BY estimated_remaining_value DESC;


-- ============================================================================
-- 8. SUPPORT & SATISFACTION INDICATORS
-- ============================================================================

-- Support Pattern Analysis
SELECT 
    CASE 
        WHEN support_calls = 0 THEN 'No Support'
        WHEN support_calls BETWEEN 1 AND 3 THEN 'Low Support (1-3)'
        WHEN support_calls BETWEEN 4 AND 7 THEN 'Medium Support (4-7)'
        ELSE 'High Support (8+)'
    END as support_level,
    COUNT(*) as customers,
    SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) as churned,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) as churn_rate_pct,
    ROUND(AVG(total_spend), 2) as avg_spend,
    ROUND(AVG(tenure), 2) as avg_tenure
FROM customer_churn
GROUP BY support_level
ORDER BY churn_rate_pct DESC;


-- Last Interaction Recency Analysis
SELECT 
    CASE 
        WHEN last_interaction <= 7 THEN 'Last week'
        WHEN last_interaction <= 30 THEN 'Last month'
        WHEN last_interaction <= 90 THEN 'Last quarter'
        WHEN last_interaction <= 180 THEN 'Last 6 months'
        ELSE 'Inactive (6+ months)'
    END as recency,
    COUNT(*) as customers,
    SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) as churned,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) as churn_rate_pct
FROM customer_churn
GROUP BY recency
ORDER BY churn_rate_pct DESC;


-- ============================================================================
-- 9. PAYMENT BEHAVIOR ANALYSIS
-- ============================================================================

-- Payment Delay Impact
SELECT 
    CASE 
        WHEN payment_delay = 0 THEN 'On-Time'
        WHEN payment_delay BETWEEN 1 AND 7 THEN 'Minor Delay (1-7 days)'
        WHEN payment_delay BETWEEN 8 AND 15 THEN 'Moderate Delay (8-15 days)'
        WHEN payment_delay BETWEEN 16 AND 30 THEN 'Significant Delay (16-30 days)'
        ELSE 'Severe Delay (30+ days)'
    END as delay_category,
    COUNT(*) as customers,
    SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) as churned,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) as churn_rate_pct,
    ROUND(AVG(total_spend), 2) as avg_spend
FROM customer_churn
GROUP BY delay_category
ORDER BY churn_rate_pct DESC;


-- ============================================================================
-- 10. RETENTION RECOMMENDATIONS
-- ============================================================================

-- Customers to Prioritize for Retention (High Value + At Risk)
SELECT 
    customer_id,
    subscription_type,
    contract_length,
    total_spend,
    tenure,
    support_calls,
    payment_delay,
    churn,
    ROUND(total_spend / GREATEST(tenure, 1), 2) as monthly_value,
    CASE 
        WHEN tenure < 12 AND support_calls > 5 THEN 'Early Churn Risk'
        WHEN payment_delay > 15 THEN 'Payment Risk'
        WHEN last_interaction > 30 THEN 'Disengagement Risk'
        WHEN support_calls > 8 THEN 'Satisfaction Issue'
        ELSE 'Other'
    END as risk_reason
FROM customer_churn
WHERE (tenure < 12 AND support_calls > 5)
   OR (payment_delay > 15)
   OR (last_interaction > 30)
   OR (support_calls > 8)
ORDER BY total_spend DESC
LIMIT 100;
