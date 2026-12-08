-- QueryPulse | Phase 2: Advanced SQL Intelligence
-- Compatible with MySQL 8.0+ (tested design target: MySQL 8.4).
-- Run after database/schema.sql and database/seed.sql.
-- All calculations use synthetic data only.

USE querypulse;

-- Set a stable reporting date so results are reproducible.
SET @analysis_date = '2026-12-08';

-- ---------------------------------------------------------------------------
-- 1. CUSTOMER LIFETIME REVENUE
-- Paid transactions only. Failed and refunded transactions are excluded.
-- ---------------------------------------------------------------------------
WITH customer_revenue AS (
    SELECT
        c.customer_id,
        c.customer_code,
        c.full_name,
        COUNT(CASE WHEN p.payment_status = 'paid' THEN 1 END) AS paid_payment_count,
        COALESCE(SUM(CASE WHEN p.payment_status = 'paid' THEN p.amount END), 0) AS lifetime_revenue
    FROM customers c
    LEFT JOIN subscriptions s ON s.customer_id = c.customer_id
    LEFT JOIN payments p ON p.subscription_id = s.subscription_id
    GROUP BY c.customer_id, c.customer_code, c.full_name
)
SELECT
    customer_code,
    full_name,
    paid_payment_count,
    lifetime_revenue,
    DENSE_RANK() OVER (ORDER BY lifetime_revenue DESC) AS revenue_rank
FROM customer_revenue
ORDER BY lifetime_revenue DESC, customer_code;

-- ---------------------------------------------------------------------------
-- 2. MONTHLY RECURRING REVENUE (MRR)
-- Current-state snapshot. Annual plans are divided by 12.
-- This is subscription run-rate, not collected cash revenue.
-- ---------------------------------------------------------------------------
SELECT
    ROUND(SUM(
        CASE
            WHEN pl.billing_cycle = 'monthly' THEN pl.price
            WHEN pl.billing_cycle = 'annual' THEN pl.price / 12
        END
    ), 2) AS current_mrr
FROM subscriptions s
JOIN plans pl ON pl.plan_id = s.plan_id
WHERE s.subscription_status = 'active'
  AND s.start_date <= @analysis_date
  AND (s.end_date IS NULL OR s.end_date > @analysis_date);

-- MRR contribution by plan.
SELECT
    pl.plan_name,
    COUNT(*) AS active_subscriptions,
    ROUND(SUM(
        CASE
            WHEN pl.billing_cycle = 'monthly' THEN pl.price
            WHEN pl.billing_cycle = 'annual' THEN pl.price / 12
        END
    ), 2) AS plan_mrr
FROM subscriptions s
JOIN plans pl ON pl.plan_id = s.plan_id
WHERE s.subscription_status = 'active'
  AND s.start_date <= @analysis_date
  AND (s.end_date IS NULL OR s.end_date > @analysis_date)
GROUP BY pl.plan_id, pl.plan_name
ORDER BY plan_mrr DESC;

-- ---------------------------------------------------------------------------
-- 3. MONTHLY CHURN
-- Subscription churn rate = cancellations during month / active subscriptions
-- at the beginning of that month. This query reports calendar months.
-- ---------------------------------------------------------------------------
WITH RECURSIVE months AS (
    SELECT DATE('2025-01-01') AS month_start
    UNION ALL
    SELECT DATE_ADD(month_start, INTERVAL 1 MONTH)
    FROM months
    WHERE month_start < DATE('2025-12-01')
),
monthly_base AS (
    SELECT
        m.month_start,
        COUNT(s.subscription_id) AS opening_subscriptions
    FROM months m
    LEFT JOIN subscriptions s
      ON s.start_date < m.month_start
     AND (s.end_date IS NULL OR s.end_date >= m.month_start)
    GROUP BY m.month_start
),
monthly_cancellations AS (
    SELECT
        STR_TO_DATE(DATE_FORMAT(end_date, '%Y-%m-01'), '%Y-%m-%d') AS month_start,
        COUNT(*) AS cancelled_subscriptions
    FROM subscriptions
    WHERE subscription_status = 'cancelled'
      AND end_date IS NOT NULL
    GROUP BY STR_TO_DATE(DATE_FORMAT(end_date, '%Y-%m-01'), '%Y-%m-%d')
)
SELECT
    mb.month_start,
    mb.opening_subscriptions,
    COALESCE(mc.cancelled_subscriptions, 0) AS cancelled_subscriptions,
    ROUND(
        100.0 * COALESCE(mc.cancelled_subscriptions, 0)
        / NULLIF(mb.opening_subscriptions, 0),
        2
    ) AS churn_rate_pct
FROM monthly_base mb
LEFT JOIN monthly_cancellations mc ON mc.month_start = mb.month_start
ORDER BY mb.month_start;

-- ---------------------------------------------------------------------------
-- 4. COHORT RETENTION
-- Cohort = month of first subscription. A customer is retained in a month
-- when at least one of their subscriptions overlaps that calendar month.
-- ---------------------------------------------------------------------------
WITH first_subscription AS (
    SELECT
        customer_id,
        MIN(start_date) AS first_start_date
    FROM subscriptions
    GROUP BY customer_id
),
customer_cohorts AS (
    SELECT
        customer_id,
        DATE_FORMAT(first_start_date, '%Y-%m-01') AS cohort_month
    FROM first_subscription
),
cohort_sizes AS (
    SELECT cohort_month, COUNT(*) AS cohort_size
    FROM customer_cohorts
    GROUP BY cohort_month
),
customer_activity AS (
    SELECT DISTINCT
        s.customer_id,
        DATE_FORMAT(calendar.month_start, '%Y-%m-01') AS activity_month
    FROM subscriptions s
    JOIN (
        SELECT DATE('2025-01-01') AS month_start
        UNION ALL SELECT DATE('2025-02-01')
        UNION ALL SELECT DATE('2025-03-01')
        UNION ALL SELECT DATE('2025-04-01')
        UNION ALL SELECT DATE('2025-05-01')
        UNION ALL SELECT DATE('2025-06-01')
        UNION ALL SELECT DATE('2025-07-01')
        UNION ALL SELECT DATE('2025-08-01')
        UNION ALL SELECT DATE('2025-09-01')
        UNION ALL SELECT DATE('2025-10-01')
        UNION ALL SELECT DATE('2025-11-01')
        UNION ALL SELECT DATE('2025-12-01')
    ) calendar
      ON s.start_date < DATE_ADD(calendar.month_start, INTERVAL 1 MONTH)
     AND (s.end_date IS NULL OR s.end_date >= calendar.month_start)
),
retention AS (
    SELECT
        cc.cohort_month,
        ca.activity_month,
        TIMESTAMPDIFF(MONTH, cc.cohort_month, ca.activity_month) AS month_number,
        COUNT(DISTINCT cc.customer_id) AS retained_customers
    FROM customer_cohorts cc
    JOIN customer_activity ca ON ca.customer_id = cc.customer_id
    WHERE ca.activity_month >= cc.cohort_month
    GROUP BY cc.cohort_month, ca.activity_month
)
SELECT
    r.cohort_month,
    r.month_number,
    cs.cohort_size,
    r.retained_customers,
    ROUND(100.0 * r.retained_customers / cs.cohort_size, 2) AS retention_rate_pct
FROM retention r
JOIN cohort_sizes cs ON cs.cohort_month = r.cohort_month
ORDER BY r.cohort_month, r.month_number;

-- ---------------------------------------------------------------------------
-- 5. RFM SEGMENTATION
-- Recency = days since last paid purchase; Frequency = paid transaction count;
-- Monetary = total paid value. NTILE assigns relative scores within this data.
-- ---------------------------------------------------------------------------
WITH customer_rfm AS (
    SELECT
        c.customer_id,
        c.customer_code,
        c.full_name,
        DATEDIFF(
            @analysis_date,
            MAX(CASE WHEN p.payment_status = 'paid' THEN p.payment_date END)
        ) AS recency_days,
        COUNT(CASE WHEN p.payment_status = 'paid' THEN p.payment_id END) AS frequency,
        COALESCE(SUM(CASE WHEN p.payment_status = 'paid' THEN p.amount END), 0) AS monetary
    FROM customers c
    LEFT JOIN subscriptions s ON s.customer_id = c.customer_id
    LEFT JOIN payments p ON p.subscription_id = s.subscription_id
    GROUP BY c.customer_id, c.customer_code, c.full_name
),
rfm_scores AS (
    SELECT
        *,
        5 - NTILE(5) OVER (ORDER BY recency_days DESC, customer_id) AS r_score,
        NTILE(5) OVER (ORDER BY frequency, customer_id) AS f_score,
        NTILE(5) OVER (ORDER BY monetary, customer_id) AS m_score
    FROM customer_rfm
)
SELECT
    customer_code,
    full_name,
    recency_days,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal Customers'
        WHEN r_score >= 4 AND f_score <= 2 THEN 'Recent Customers'
        WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
        WHEN r_score <= 2 AND f_score <= 2 THEN 'Needs Attention'
        ELSE 'Developing'
    END AS customer_segment
FROM rfm_scores
ORDER BY r_score DESC, f_score DESC, m_score DESC;

-- ---------------------------------------------------------------------------
-- 6. REVENUE BY ACQUISITION CHANNEL
-- Shows paid revenue and unique customers per acquisition channel.
-- ---------------------------------------------------------------------------
SELECT
    c.acquisition_channel,
    COUNT(DISTINCT c.customer_id) AS customers,
    COUNT(CASE WHEN p.payment_status = 'paid' THEN p.payment_id END) AS paid_transactions,
    ROUND(SUM(CASE WHEN p.payment_status = 'paid' THEN p.amount ELSE 0 END), 2) AS collected_revenue
FROM customers c
LEFT JOIN subscriptions s ON s.customer_id = c.customer_id
LEFT JOIN payments p ON p.subscription_id = s.subscription_id
GROUP BY c.acquisition_channel
ORDER BY collected_revenue DESC;
